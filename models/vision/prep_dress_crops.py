"""Crops of people in modest dress for the woman/man classifier, from Open Images V7 train photos.

The ordinary training crops hold few women in hijab, niqab or abaya and few men in a thobe with a head cover, and the
classifier is asked to be 99.9% sure before it leaves anyone clear. Open Images has human-verified image labels for
such dress (WOMEN, MEN below; photos listed as CC BY 2.0).

  - a photo with Woman / Man / Girl / Boy boxes: every such box is cut, with the annotator's label;
  - a photo without them: only when the app's person detector finds exactly one clear, large person, who then gets the
    side of the dress label. Photos whose other labels name the other side, or likenesses of people, are skipped;
  - --machinelabels: few photos have a checked dress label (about 390 of women), so photos where only the machine saw
    such dress are used too, but only with Woman / Man / Girl / Boy boxes drawn by people: the machine finds the dress,
    it never says who is a woman.

    python models/vision/prep_dress_crops.py --boxes BOXES.csv --imagelabels LABELS.csv --classes classes.csv \
        --detector person_yolox_nano.onnx --out DIR [--max-minutes 40]

--boxes, --imagelabels, --classes: as prep_other_crops.py; --machinelabels: ImageID,LabelName,Confidence rows. Writes <out>/index_dress.csv (index.csv columns and the
photo's dhash, so that training can leave out photos of the test set: train_gender_v4.py --exclude) and the crops
under <out>/dress/.
"""
import argparse
import csv
import os
import random
import re
import time
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from multiprocessing import Pool

import numpy as np
import onnxruntime as ort
from PIL import Image

from prep_other_crops import detect
from prep_train_crops import LABELS, cut, fetch, frame, is_holdout

WOMEN = {"Abaya", "Burqa", "Hijab", "Headscarf"}
MEN = {"Keffiyeh", "Taqiyah", "Imam", "Sheikh", "Turban"}
SAYS_WOMAN = re.compile(r"(?i)\b(woman|women|girl|girls|lady|bride|female|actress|abaya|burqa|hijab|headscarf|niqab)\b")
SAYS_MAN = re.compile(r"(?i)\b(man|men|boy|boys|gentleman|groom|male|actor|beard|moustache|facial hair|imam|sheikh|"
                      r"keffiyeh|taqiyah)\b")
LIKENESS = re.compile(r"(?i)\b(doll|mannequin|sculpture|statue|toy|poster|painting|drawing|illustration|cartoon|"
                      r"anime|comics|figurine|costume|cosplay)\b")
SCORE, MIN_H = 0.6, 0.35  # one person standing out: detector score, share of the frame's height
MACHINE_MIN = 0.6         # machine label confidence
CROWD = 8                 # more boxes than this: mostly bystanders
SECOND = 0.25             # anyone else the detector is this sure about: more than one person, skip


def names(path):
    with open(path, newline="") as f:
        return {r[0]: r[1] for r in csv.reader(f) if len(r) >= 2}


def dhash(im):
    x = np.asarray(im.convert("L").resize((9, 8), Image.BILINEAR), np.int16)
    return int("".join("1" if b else "0" for b in (x[:, 1:] > x[:, :-1]).ravel()), 2)


def pick(boxes_csv, labels_csv, cls, machine_csv="", seed=0):
    """[(image id, boxes or None, side)]: side "woman" / "man" for the photos without person boxes."""
    said = defaultdict(set)
    with open(labels_csv, newline="") as f:
        for row in csv.reader(f):
            if len(row) >= 2 and cls.get(row[1]) in WOMEN | MEN:
                said[row[0]].add(cls[row[1]])
    print("photos by label:", dict(Counter(n for s in said.values() for n in s)), flush=True)
    seen = defaultdict(set)  # dress only the machine saw
    if machine_csv:
        with open(machine_csv, newline="") as f:
            for i, label, conf in csv.reader(f):
                if i not in said and cls.get(label) in WOMEN | MEN and float(conf) >= MACHINE_MIN:
                    seen[i].add(cls[label])
        print("photos by machine label:", dict(Counter(n for s in seen.values() for n in s)), flush=True)
    other, people = defaultdict(list), defaultdict(list)
    with open(labels_csv, newline="") as f:
        for row in csv.reader(f):
            if len(row) >= 2 and (row[0] in said or row[0] in seen):
                other[row[0]].append(cls.get(row[1], ""))
    with open(boxes_csv, newline="") as f:
        for row in csv.reader(f):
            if row and (row[0] in said or row[0] in seen):
                if row[1] in LABELS:
                    x0, x1, y0, y1 = map(float, row[2:6])
                    people[row[0]].append((LABELS[row[1]], x0, y0, x1, y1, row[6] == "0"))
                other[row[0]].append(cls.get(row[1], ""))
    jobs, why = [], Counter()
    for i in sorted(said):
        text = " , ".join(other[i])
        if LIKENESS.search(text):
            why["likeness"] += 1
        elif people[i]:
            b = [p[:5] for p in people[i] if p[5]]
            if b:
                jobs.append((i, b, None))
            why["boxed" if b else "groups only"] += 1
        else:
            w, m = said[i] & WOMEN, said[i] & MEN
            if (w and SAYS_MAN.search(text)) or (m and SAYS_WOMAN.search(text)) or (w and m):
                why["both sides named"] += 1
            else:
                jobs.append((i, None, "woman" if w else "man"))
                why["to detect"] += 1
    for i in sorted(seen):
        b = [p[:5] for p in people[i] if p[5]]
        if not b or len(b) > CROWD:
            why["machine label, no boxes" if not b else "machine label, crowd"] += 1
        elif LIKENESS.search(" , ".join(other[i])):
            why["likeness"] += 1
        else:
            jobs.append((i, b, None))
            why["machine label, boxed"] += 1
    print("photos:", dict(why), flush=True)
    random.Random(seed).shuffle(jobs)
    return jobs


_G = {}


def _init(out, split, detector, threads):
    o = ort.SessionOptions()
    o.intra_op_num_threads = o.inter_op_num_threads = 1
    _G.update(out=out, split=split, pool=ThreadPoolExecutor(threads),
              sess=ort.InferenceSession(detector, o, providers=["CPUExecutionProvider"]))


def alone(sess, im):
    """The box of the one person of a photo, or None."""
    boxes = detect(sess, im, SECOND)
    if len(boxes) != 1 or boxes[0][3] - boxes[0][1] < MIN_H or not detect(sess, im, SCORE):
        return None
    return boxes[0]


def one(job):
    image_id, boxes, side = job
    data = fetch(_G["split"], image_id)
    im = frame(data, image_id) if data is not None else None
    if im is None:
        return []
    if boxes is None:
        b = alone(_G["sess"], im)
        boxes = [(side,) + tuple(b)] if b else []
    h = f"{dhash(im):016x}"
    return [r + [h] for r in cut(im, image_id, boxes, is_holdout(image_id), _G["out"], folder="dress")]


def batch(jobs):
    return [r for rows in _G["pool"].map(one, jobs) for r in rows]


def main():
    ap = argparse.ArgumentParser()
    for k in ("boxes", "imagelabels", "classes", "detector", "out"):
        ap.add_argument("--" + k, required=True)
    ap.add_argument("--machinelabels", default="")
    ap.add_argument("--split", default="train")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--max-minutes", type=float, default=0)
    ap.add_argument("--procs", type=int, default=0)
    ap.add_argument("--threads", type=int, default=12)
    a = ap.parse_args()
    ort.InferenceSession(a.detector, providers=["CPUExecutionProvider"])  # a bad path fails here, not in a worker
    jobs = pick(a.boxes, a.imagelabels, names(a.classes), a.machinelabels)
    jobs = jobs[: a.limit] if a.limit else jobs
    os.makedirs(os.path.join(a.out, "dress"), exist_ok=True)
    t0, counts, done = time.time(), Counter(), 0
    chunks = [jobs[k:k + 48] for k in range(0, len(jobs), 48)]
    with open(os.path.join(a.out, "index_dress.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["image", "label", "holdout", "bx0", "by0", "bx1", "by1", "h_frame", "crop", "dhash"])
        pool = Pool(a.procs or 2 * os.cpu_count(), _init, (a.out, a.split, a.detector, a.threads))
        try:
            for rows in pool.imap(batch, chunks):
                w.writerows(rows)
                counts.update((r[1], r[2]) for r in rows)
                done += 48
                if done % 4800 < 48:
                    print(f"{min(done, len(jobs))}/{len(jobs)} photos, {sum(counts.values())} crops, "
                          f"{time.time() - t0:.0f} s", flush=True)
                if a.max_minutes and time.time() - t0 > a.max_minutes * 60:
                    print("time limit: stopping the fetch", flush=True)
                    break
        finally:
            pool.terminate()
    print(f"dress crops (label, holdout): {dict(counts)}; {time.time() - t0:.0f} s", flush=True)


if __name__ == "__main__":
    main()
