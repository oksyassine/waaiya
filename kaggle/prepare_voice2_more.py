"""More music and natural noise to remove, for voice_v2: a Kaggle CPU session, next to prepare_voice2.py.

The first two trainings knew music from 260 MUSAN tracks and Slakh, and noise from MUSAN's (mostly small technical
sounds). They kept far voices well and then took wind, rain, waves, a crowd, harsh electronic music and metal for one
more far voice full of echo (eval/results/voice_v2.md). Here:

  music/fma   Free Music Archive tracks under CC BY, CC0 or the public domain mark, 30 s each     per track
  music/fsd   instrument recordings of FSD50K (Freesound) under CC BY or CC0                      per clip
  noise/fsd   FSD50K clips under CC BY or CC0 that are neither music nor a human voice            per clip

Nothing with a voice may get in, or the model learns to remove singing: every clip goes through an AudioSet tagger
(EfficientAT mn10, MIT), and a track is left out when any 5 s of it look like a voice. On our own clips the cut of 0.055 let
none of 42 songs, a cappella and duff nasheed through, and a third of the instrumentals. FSD50K's labels come from
people, so there the cut is looser.

Artists and recordists of our test sets are left out (models/voice/test_people.txt). Writes one .tar of 48 kHz mono FLAC
per group, val_more.tar (held-out artists and recordists), and credits.tsv: every clip used, with author and licence.
"""
import argparse, csv, hashlib, io, json, os, random, re, shutil, sys, tarfile, time, urllib.request, zipfile
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor

import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path[:0] = [HERE, os.path.join(ROOT, "models", "detector")]
import prepare_data as P  # noqa: E402

SR = 48000
FMA = "https://os.unil.cloud.switch.ch/fma/"
FSD = "https://huggingface.co/datasets/Fhrozen/FSD50k/resolve/main/"
VOICES = [i for i in range(51) if i not in (9, 10, 40)] + [66, 68, 69, 70, 71, 238, 254, 255]  # AudioSet: speech .. whistling, crowds, vocal music
HUMAN = re.compile(r"(?i)voice|speech|sing|human|laugh|shout|yell|scream|crowd|chatter|conversation|cry|cough|breath|sneez|sigh|whisper|cheer|"
                   r"child|male|gasp|burp|respir|chew|fart")
MUSIC = re.compile(r"(?i)music|instrument|bell|chime")
# long, even sounds that look like echo: all of them; the rest (doors, dishes, dogs...) fills up
EVEN = re.compile(r"(?i)rain|wind|ocean|wave|water|stream|traffic|engine|vehicle|mechanism|thunder|fire|insect|cricket|crackle|boiling|fan|"
                  r"train|rail|aircraft|motor|applause|hiss|static|frying|subway|boat|drill|saw|tools")
OPEN = re.compile(r"(?i)^(attribution|creative commons attribution|cc0|public domain)")
CLOSED = re.compile(r"(?i)non-?commercial|share|deriv|sampling")


def get(url, tries=4, headers=None):
    for k in range(tries):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0", **(headers or {})}), timeout=60) as r:
                return r.read()
        except Exception as e:  # noqa: BLE001 - network: try again, then leave this one out
            if k == tries - 1:
                print("  failed:", url[-60:], str(e)[:80], flush=True)
                return None
            time.sleep(2 + 3 * k)


class Remote(io.RawIOBase):
    """A file on a web server, read in pieces: a few thousand tracks out of a 100 GB archive."""

    def __init__(self, url):
        self.url, self.at = url, 0
        with urllib.request.urlopen(urllib.request.Request(url, method="HEAD"), timeout=60) as r:
            self.size = int(r.headers["Content-Length"])

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.at

    def seek(self, o, whence=0):
        self.at = (0, self.at, self.size)[whence] + o
        return self.at

    def readinto(self, b):
        n = min(len(b), self.size - self.at)
        if n <= 0:
            return 0
        d = get(self.url, headers={"Range": f"bytes={self.at}-{self.at + n - 1}"})
        if d is None:
            raise OSError("range request failed")
        b[: len(d)] = d
        self.at += len(d)
        return len(d)


_T = {}


def tagger(weights):
    import torch
    from mobilenet import MelFrontEnd, load_pretrained
    torch.set_num_threads(1)
    _T.update(net=load_pretrained(weights, 1.0), mel=MelFrontEnd(32000, 1024, 800, 320, center=True), torch=torch)


def voice(x):
    """The most voice-like 5 s of a clip: 0 (none) .. 1."""
    import torchaudio.functional as AF
    torch = _T["torch"]
    n = 160000
    y = AF.resample(torch.from_numpy(x / (np.abs(x).max() + 1e-6)), SR, 32000)
    w = torch.stack([torch.nn.functional.pad(y[i:i + n], (0, max(0, n - len(y[i:i + n])))) for i in range(0, max(1, len(y) - n // 2), n)])
    with torch.no_grad():
        return float(torch.sigmoid(_T["net"](_T["mel"](w)))[:, VOICES].max())


def job(a):
    """(seconds written, voice score) of one downloaded clip."""
    name, data, out_dir, stem, cut, longest = a
    try:
        x = P.decode(name, data)[: longest * SR]
        if len(x) < SR or np.abs(x).max() < 1e-3:
            return 0.0, -1.0
        v = voice(x)
        if v >= cut:
            return 0.0, v
        x = P.trim(x)
        if len(x) < SR:
            return 0.0, -1.0
        while len(x) < 4 * SR:  # a single hit or a short gust: again and again
            x = np.concatenate([x, x])
        os.makedirs(out_dir, exist_ok=True)
        total = 0.0
        for k, s in enumerate(range(0, len(x), 20 * SR)):
            c = x[s:s + 20 * SR]
            if len(c) >= 4 * SR and np.abs(c).max() > 1e-3:
                sf.write(os.path.join(out_dir, f"{stem}_{k}.flac"), c / np.abs(c).max() * 0.9, SR, subtype="PCM_16")
                total += len(c) / SR
        return total, v
    except Exception as e:  # noqa: BLE001 - a broken file: leave it out
        print("  broken:", stem, str(e)[:80], flush=True)
        return 0.0, -1.0


def held(author):
    return int(hashlib.md5(author.lower().encode()).hexdigest(), 16) % 25 == 0


def fma_list(people):
    z = zipfile.ZipFile(io.BufferedReader(Remote(FMA + "fma_metadata.zip"), 8 << 20))
    csv.field_size_limit(10 ** 9)
    f = csv.reader(io.TextIOWrapper(z.open("fma_metadata/tracks.csv"), encoding="utf-8"))
    a, b = next(f), next(f)
    next(f)
    at = {k: i for i, k in enumerate(zip(a, b))}
    out = []
    for r in f:
        g = lambda *k: r[at[k]]  # noqa: E731
        lic, artist = g("track", "license"), g("artist", "name")
        if not OPEN.search(lic) or CLOSED.search(lic) or artist.lower() in people or g("track", "genre_top") in ("Spoken", "Hip-Hop"):
            continue
        out.append(dict(id=int(r[0]), author=artist, title=g("track", "title"), licence=lic, page=f"https://freemusicarchive.org/track/{r[0]}"))
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", default="/kaggle/working/voice2more")
    ap.add_argument("--tmp", default="/kaggle/tmp/voice2more")
    ap.add_argument("--tagger", required=True, help="mn10_as_mAP_471.pt")
    ap.add_argument("--hours", default="fma=24,instr=5,noise=22")
    ap.add_argument("--limit", type=int, default=0, help="clips per source, for a test")
    ap.add_argument("--only", default="", help="one group, for a test")
    ap.add_argument("--procs", type=int, default=os.cpu_count())
    a = ap.parse_args()
    H = {k: float(v) * 3600 for k, v in (x.split("=") for x in a.hours.split(","))}
    rng, t0, credits, rep = random.Random(4), time.time(), [], {}
    people = {x.strip().lower() for x in open(os.path.join(ROOT, "models", "voice", "test_people.txt")) if x.strip() and x[0] != "#"}
    assert len(people) > 100
    os.makedirs(a.out, exist_ok=True)
    os.makedirs(f"{a.tmp}/val", exist_ok=True)

    def collect(group, items, fetch, cut, budget, longest, ex, web):
        """items: dicts with id, author, title, licence, page. Downloads, filters and writes until the budget is full."""
        if a.only not in ("", group):
            return
        rng.shuffle(items)
        items = items[: a.limit] if a.limit else items
        done, tags, val_n, per = 0.0, Counter(), 0, defaultdict(float)
        for s in range(0, len(items), 64):
            part = []
            for it in items[s:s + 64]:
                if per[it["author"]] < budget / 25:  # no author may fill more than 4%
                    part.append((it, f"{a.tmp}/val/{group.replace('/', '_')}" if held(it["author"]) else f"{a.tmp}/{group}"))
            blobs = list(web.map(lambda p: fetch(p[0]), part))
            ok = [(p, d) for p, d in zip(part, blobs) if d]
            for (it, d), (sec, v) in zip([p for p, _ in ok], ex.map(job, [(p[0]["file"], d, p[1], p[0]["stem"], cut, longest) for p, d in ok])):
                tags["kept" if sec else "voice" if v >= cut else "empty"] += 1
                per[it["author"]] += sec
                if sec:
                    val = d.startswith(f"{a.tmp}/val")
                    val_n += val
                    done += 0 if val else sec
                    credits.append([group, it["id"], it["author"], it["title"], it["licence"], it["page"], int(val)])
            if s % 1280 == 0:
                print(f"  {group}: {s + len(part)}/{len(items)} looked at, {done / 3600:.2f} h, {dict(tags)}, {time.time() - t0:.0f} s", flush=True)
            if done >= budget:
                break
        rep[group] = done
        print(f"{group}: {done / 3600:.2f} h, {dict(tags)}, held out {val_n}, authors {sum(v > 0 for v in per.values())}, {time.time() - t0:.0f} s", flush=True)
        with tarfile.open(f"{a.out}/{group.replace('/', '_')}.tar", "w") as t:
            t.add(f"{a.tmp}/{group}", arcname=group)
        shutil.rmtree(f"{a.tmp}/{group}")

    tagger(a.tagger)  # a missing model must fail here, not in every worker
    with ProcessPoolExecutor(a.procs, initializer=tagger, initargs=(a.tagger,)) as ex, ThreadPoolExecutor(24) as web:
        info = json.loads(get(FSD + "metadata/dev_clips_info_FSD50K.json"))
        labels = {r["fname"]: r["labels"] for r in csv.DictReader(io.StringIO(get(FSD + "labels/dev.csv").decode()))}
        instr, even, rest = [], [], []
        for k, v in info.items():
            lab = labels.get(k, "")
            if not lab or not ("/by/" in v["license"] or "/zero/" in v["license"]) or HUMAN.search(lab) or v["uploader"].lower() in people:
                continue
            it = dict(id=k, author=v["uploader"], title=v["title"], licence=v["license"], page=f"https://freesound.org/s/{k}", file=k + ".wav", stem="fsd" + k)
            (instr if MUSIC.search(lab) else even if EVEN.search(lab) else rest).append(it)
        print(f"FSD50K: {len(instr)} instruments, {len(even)} even sounds, {len(rest)} others", flush=True)
        wav = lambda it: get(f"{FSD}clips/dev/{it['id']}.wav")  # noqa: E731
        collect("noise/even", even, wav, 0.3, H["noise"] * 0.65, 30, ex, web)
        collect("noise/other", rest, wav, 0.3, H["noise"] * 0.35, 20, ex, web)
        collect("music/fsd", instr, wav, 0.12, H["instr"], 20, ex, web)

        tracks = fma_list(people)
        z = zipfile.ZipFile(io.BufferedReader(Remote(FMA + "fma_large.zip"), 1 << 20))
        where = {int(i.filename[-10:-4]): i for i in z.infolist() if i.filename.endswith(".mp3")}
        tracks = [dict(t, file="x.mp3", stem=f"fma{t['id']}") for t in tracks if t["id"] in where]
        print(f"FMA: {len(tracks)} open tracks", flush=True)

        def mp3(it):
            i = where[it["id"]]
            d = get(FMA + "fma_large.zip", headers={"Range": f"bytes={i.header_offset}-{i.header_offset + i.compress_size + 1024}"})
            if d is None:
                return None
            one = io.BytesIO(d)  # the local header, the name, then the packed track
            import bz2, struct, zlib
            n, e = struct.unpack("<HH", d[26:30])
            raw = one.getbuffer()[30 + n + e: 30 + n + e + i.compress_size]
            return bytes(raw) if i.compress_type == 0 else bz2.decompress(raw) if i.compress_type == 12 else zlib.decompress(raw, -15)
        collect("music/fma", tracks, mp3, 0.055, H["fma"], 30, ex, web)

    for f in [os.path.join(d, x) for d, _, fs in os.walk(f"{a.tmp}/val") for x in fs]:  # for the scores printed while training
        x = sf.read(f, dtype="float32")[0][: 12 * SR]
        sf.write(f, x, SR, subtype="PCM_16")
    with tarfile.open(f"{a.out}/val_more.tar", "w") as t:
        t.add(f"{a.tmp}/val", arcname="val")
    with open(f"{a.out}/credits.tsv", "w", newline="") as f:
        w = csv.writer(f, delimiter="\t")
        w.writerow(["group", "id", "author", "title", "licence", "page", "held_out"])
        w.writerows(credits)
    rep["val"] = {d: len(os.listdir(f"{a.tmp}/val/{d}")) for d in sorted(os.listdir(f"{a.tmp}/val"))}
    print(json.dumps(rep, indent=1), len(credits), "credits", flush=True)
    if not a.limit and min(rep[g] for g in ("noise/even", "noise/other", "music/fsd", "music/fma")) < 3600:
        sys.exit("too little data")
    print("DATA OK", flush=True)


if __name__ == "__main__":
    main()
