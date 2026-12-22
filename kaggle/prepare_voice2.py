"""Prepare the voice_v2 training audio (far, quiet, varied) on a Kaggle CPU session, so the GPU session only trains.

Writes one .tar of 48 kHz mono 16-bit FLAC clips per group into --out, plus rirs.npy (measured impulse responses),
val.tar (held-out clips, never trained on) and report.json. Sources and licences:

  voice/speech_en   LibriSpeech, test sets excluded (attached)                               CC BY 4.0
  voice/speech_ar   Arabic Speech Corpus (Hugging Face)                                      CC BY 4.0
  voice/speech_x    FLEURS train split: Arabic, Urdu, French (Hugging Face)                  CC BY 4.0
  voice/singing     VocalSet (Hugging Face mirror)                                           CC BY 4.0
  voice/recitation  Diverse Quran Reciters (attached)                       rights belong to the reciters
  far/adhan         Freesound recordings, models/voice/adhan_train.tsv                       CC0 / CC BY
  music/slakh       Slakh2100 subset (Hugging Face)                                          CC BY 4.0
  music/musan       MUSAN tracks marked "no vocals", models/voice/musan_instrumental.tsv     CC BY / public domain
  music/synth       testset/build_testset.synth_music                                        ours
  noise/musan       MUSAN noise (attached)                                                   CC BY 4.0
  rirs.npy          OpenSLR 28, real room responses                                          Apache 2.0

Clips, reciters and recordists of our test sets are left out (testset/fetch_sources.py, testset/build_music_check.py).
"""
import argparse, csv, glob, io, json, os, random, re, shutil, subprocess, sys, tarfile, time, zipfile
from concurrent.futures import ProcessPoolExecutor

import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "testset"))
import prepare_data as P  # noqa: E402

SR = 48000
CLIP_S = 20
LISTS = os.path.join(ROOT, "models", "voice")
FLEURS = "https://huggingface.co/datasets/google/fleurs/resolve/main/data/{}/audio/train.tar.gz"
RIRS = "https://www.openslr.org/resources/28/rirs_noises.zip"
# reciters of the test sets, as spelled in the Kaggle folder names
TEST_RECITERS = re.compile(r"banna|shur[ae]i?[ym]|muaiq|ma[ah]?her|jibr[ei]*l|tablaw", re.I)


def write_clips(x, out_dir, stem):
    """Like prepare_data.write_clips, as FLAC (half the size)."""
    x = P.trim(x)
    if len(x) < SR:
        return 0.0
    os.makedirs(out_dir, exist_ok=True)
    total = 0.0
    for k, s in enumerate(range(0, len(x), CLIP_S * SR)):
        c = x[s:s + CLIP_S * SR]
        if len(c) < SR or np.max(np.abs(c)) < 1e-4:
            continue
        c = c / (np.max(np.abs(c)) + 1e-9) * 0.9
        sf.write(os.path.join(out_dir, f"{stem}_{k}.flac"), c, SR, subtype="PCM_16")
        total += len(c) / SR
    return total


P.write_clips = write_clips


def job_bytes(a):
    name, data, out_dir, stem = a
    return write_clips(P.decode(name, data), out_dir, stem)


def job_synth(a):
    from build_testset import synth_music
    seed, out_dir = a
    return write_clips(synth_music(10.0, seed, lead=seed % 5 < 3).mean(1).astype(np.float32), out_dir, f"syn{seed}")


def job_rir(a):
    name, data = a
    x, sr = sf.read(io.BytesIO(data), dtype="float32", always_2d=True)
    x = x[:, 0]
    if sr != SR:
        import torch, torchaudio
        x = torchaudio.functional.resample(torch.from_numpy(x.copy()), sr, SR).numpy()
    i = int(np.argmax(np.abs(x)))
    h = x[i:i + int(2.5 * SR)]
    h = np.pad(h, (0, int(2.5 * SR) - len(h)))
    return h / (np.sqrt((h ** 2).sum()) + 1e-9)


def fleurs(lang, out_dir, val_dir, budget_s, ex, n_val=25):
    """Streams one language's training archive and stops when there is enough."""
    p = subprocess.Popen(["curl", "-sSfL", "--retry", "5", "--retry-delay", "10", FLEURS.format(lang)], stdout=subprocess.PIPE)
    done, n, batch = 0.0, 0, []
    try:
        with tarfile.open(fileobj=p.stdout, mode="r|gz") as t:
            for m in t:
                if not m.name.endswith(".wav"):
                    continue
                data = t.extractfile(m).read()
                n += 1
                if n <= n_val:
                    write_clips(P.decode("x.wav", data), val_dir, f"{lang}{n}")
                    continue
                batch.append(("x.wav", data, out_dir, f"{lang}{n}"))
                if len(batch) == 32:
                    done += sum(ex.map(job_bytes, batch))
                    batch = []
                    if done >= budget_s:
                        break
    finally:
        p.kill()
    return done


def convolve(x, h):
    n = 1 << (len(x) + len(h) - 1).bit_length()
    y = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(h, n), n)[: len(x)]
    return (y / (np.max(np.abs(y)) + 1e-9)).astype(np.float32)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", default="/kaggle/working/voice2")
    ap.add_argument("--tmp", default="/kaggle/tmp/voice2")
    ap.add_argument("--hours", default="speech_en=10,speech_ar=3.5,speech_x=3,singing=8,recitation=9,slakh=10,musan=14,"
                                       "synth=2.5,noise=5")
    ap.add_argument("--langs", default="ar_eg,ur_pk,fr_fr")
    args = ap.parse_args()
    H = {k: float(v) * 3600 for k, v in (kv.split("=") for kv in args.hours.split(","))}
    T, O, rng, rep, t0 = args.tmp, args.out, random.Random(2), {}, time.time()
    val = f"{T}/val"
    W = os.cpu_count() or 4
    os.makedirs(O, exist_ok=True)
    os.makedirs(T, exist_ok=True)

    def pack(group):
        """Moves a finished group into its .tar (one file per group: Kaggle copes badly with thousands of outputs)."""
        src = f"{T}/{group}"
        n = sum(len(f) for _, _, f in os.walk(src))
        with tarfile.open(f"{O}/{group.replace('/', '_')}.tar", "w") as t:
            t.add(src, arcname=group)
        shutil.rmtree(src)
        print(f"{group}: {rep.get(group, 0) / 3600:.2f} h, {n} clips, {time.time() - t0:.0f} s", flush=True)

    with ProcessPoolExecutor(W) as ex:
        # --- real far recordings: the adhan as people hear it, split by recordist
        rep["far/adhan"] = 0.0
        for r in csv.DictReader(open(f"{LISTS}/adhan_train.tsv"), delimiter="\t"):
            g = subprocess.run(["curl", "-sSfL", "--retry", "5", "--retry-delay", "5", r["url"]], capture_output=True)
            if g.returncode:
                print("  adhan download failed:", r["id"], g.stderr.decode()[-100:], flush=True)
                continue
            s = job_bytes(("x.mp3", g.stdout, f"{val}/adhan" if r["split"] == "val" else f"{T}/far/adhan", "fs" + r["id"]))
            rep["far/adhan"] += s if r["split"] == "train" else 0
        pack("far/adhan")

        libri = [f for f in P.find("*.flac", "librispeech") if "/test-" not in f]
        rep["voice/speech_en"] = P.from_files(libri, f"{T}/voice/speech_en", H["speech_en"], W, rng, "ls")
        pack("voice/speech_en")
        rep["voice/speech_ar"] = P.from_hf_parquet("tunis-ai/arabic_speech_corpus", f"{T}/voice/speech_ar",
                                                   H["speech_ar"], P.EXCLUDE["speech_ar"], rng)
        pack("voice/speech_ar")
        rep["voice/speech_x"] = sum(fleurs(g, f"{T}/voice/speech_x", f"{val}/speech", H["speech_x"], ex)
                                    for g in args.langs.split(","))
        pack("voice/speech_x")
        rep["voice/singing"] = P.from_hf_parquet("Bill13579/vocalset-mirror", f"{T}/voice/singing", H["singing"],
                                                 P.EXCLUDE["singing"], rng)
        pack("voice/singing")

        quran = P.find("*.mp3", "quran")
        used = [f for f in quran if not TEST_RECITERS.search(f)]
        rep["test_reciters_left_out"] = len(quran) - len(used)
        rng.shuffle(used)
        for i, f in enumerate(used[:30]):
            write_clips(P.decode(f)[: 12 * SR], f"{val}/recitation", f"v{i}")
        rep["voice/recitation"] = P.from_files(used[30:], f"{T}/voice/recitation", H["recitation"], W, rng, "q")
        pack("voice/recitation")

        rep["music/slakh"] = P.from_hf_parquet("tvergho/slakh", f"{T}/music/slakh", H["slakh"], set(), rng,
                                               split_hint="test", columns=("audio", "stem_mix"))
        pack("music/slakh")
        ok = {r["id"] for r in csv.DictReader(open(f"{LISTS}/musan_instrumental.tsv"), delimiter="\t")}
        wavs = P.find("*.wav", "musan")
        tracks = [f for f in wavs if os.path.basename(f)[:-4] in ok]
        rng.shuffle(tracks)
        for i, f in enumerate(tracks[:30]):
            write_clips(P.decode(f)[20 * SR:32 * SR], f"{val}/music", f"m{i}")
        rep["music/musan"] = P.from_files(tracks[30:], f"{T}/music/musan", H["musan"], W, rng, "mu")
        pack("music/musan")
        rep["noise/musan"] = P.from_files([f for f in wavs if "/noise/" in f], f"{T}/noise/musan", H["noise"], W, rng, "n")
        pack("noise/musan")
        n = int(H["synth"] / 10)
        rep["music/synth"] = sum(ex.map(job_synth, [(7000 + i, f"{T}/music/synth") for i in range(n)], chunksize=4))
        pack("music/synth")

        # --- measured rooms: real ones only (the synthetic ones are made on the GPU)
        z = f"{T}/rirs.zip"
        subprocess.run(["curl", "-sSfL", "--retry", "5", "--retry-delay", "10", "-C", "-", "-o", z, RIRS], check=True)
        with zipfile.ZipFile(z) as f:
            names = sorted(x for x in f.namelist() if "/real_rirs" in x and x.endswith(".wav") and "noise" not in os.path.basename(x))
            hs = list(ex.map(job_rir, [(x, f.read(x)) for x in names], chunksize=4))
        os.remove(z)
        rng.shuffle(hs)
        np.save(f"{O}/rirs.npy", np.stack(hs[12:]).astype(np.float32))
        rep["rirs"] = len(hs) - 12

    # --- held-out clips for the scores printed while training: near, far, quiet; music loud and quiet
    def derive(src, dst, fn):
        os.makedirs(f"{val}/{dst}", exist_ok=True)
        for i, f in enumerate(sorted(glob.glob(f"{val}/{src}/*.flac"))):
            x = sf.read(f, dtype="float32")[0][: 12 * SR]
            if len(x) >= 4 * SR:
                sf.write(f"{val}/{dst}/{os.path.basename(f)}", fn(x, i), SR, subtype="PCM_24")

    derive("speech", "speech_far", lambda x, i: 0.3 * convolve(x, hs[i % 12]))
    derive("speech", "speech_quiet", lambda x, i: x * 10 ** (-45 / 20))
    derive("recitation", "recitation_far", lambda x, i: 0.3 * convolve(x, hs[(i + 5) % 12]))
    derive("music", "music_quiet", lambda x, i: x * 10 ** (-40 / 20))
    for f in glob.glob(f"{val}/*/*.flac"):  # the scorer drops the first second
        if sf.info(f).frames < 4 * SR:
            os.remove(f)
    rep["val"] = {d: len(os.listdir(f"{val}/{d}")) for d in sorted(os.listdir(val))}
    with tarfile.open(f"{O}/val.tar", "w") as t:
        t.add(val, arcname="val")
    json.dump(rep, open(f"{O}/report.json", "w"), indent=1)
    print(json.dumps(rep, indent=1))
    small = [k for k, v in rep.items() if "/" in k and v < 1200]
    if small or not rep["rirs"]:
        sys.exit(f"too little data for: {small}")
    print("DATA OK", flush=True)


if __name__ == "__main__":
    main()
