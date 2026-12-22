"""Crops of people in modest dress from free Wikimedia Commons photos, each labelled by looking at the photo.

Open Images holds almost no niqab and little hijab (prep_dress_crops.py), so dress_commons.tsv lists photos with a CC BY,
CC0 or public-domain licence: one row per person, with the box the app's person detector gave and the side (woman / man).
An AI assistant gave the side, person by person, from the photo; everyone gender_v3 disagreed with was looked at twice.
Nobody whose side could not be told is listed. Photos and photographers of our modest-dress test set are left out.

    python models/vision/prep_commons_crops.py --out DIR [--photos DIR]

--photos: where the photos are kept or downloaded to, one every 3 s as Wikimedia asks. Writes <out>/index_free.csv
(columns of index_dress.csv) and the crops under <out>/free/.
"""
import argparse
import csv
import os
import time
import urllib.request
from collections import Counter

from prep_dress_crops import dhash
from prep_train_crops import cut, frame, is_holdout

HERE = os.path.dirname(os.path.abspath(__file__))
AGENT = {"User-Agent": "waaiya-train/1.0 (open-source screen blur, photo download)"}


def photo(url, path):
    if not os.path.exists(path):
        time.sleep(3)
        data = urllib.request.urlopen(urllib.request.Request(url, headers=AGENT), timeout=40).read()
        with open(path + ".part", "wb") as f:
            f.write(data)
        os.replace(path + ".part", path)
    with open(path, "rb") as f:
        return f.read()


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--list", default=os.path.join(HERE, "dress_commons.tsv"))
    ap.add_argument("--out", required=True)
    ap.add_argument("--photos", default="")
    a = ap.parse_args()
    photos = a.photos or os.path.join(a.out, "photos")
    os.makedirs(photos, exist_ok=True)
    os.makedirs(os.path.join(a.out, "free"), exist_ok=True)
    people = {}
    with open(a.list, newline="", encoding="utf-8") as f:
        for r in csv.DictReader(f, delimiter="\t"):
            people.setdefault(r["id"], []).append(r)
    counts, missing = Counter(), 0
    with open(os.path.join(a.out, "index_free.csv"), "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["image", "label", "holdout", "bx0", "by0", "bx1", "by1", "h_frame", "crop", "dhash"])
        for i, rows in people.items():
            try:
                im = frame(photo(rows[0]["url"], os.path.join(photos, i + ".jpg")), i)
            except OSError as e:
                print("skip", i, e, flush=True)
                im = None
            if im is None:
                missing += 1
                continue
            boxes = [(r["label"],) + tuple(float(r[k]) for k in ("x0", "y0", "x1", "y1")) for r in rows]
            for c in cut(im, i, boxes, is_holdout(i), a.out, folder="free"):
                w.writerow(c + [f"{dhash(im):016x}"])
                counts[c[1], c[2]] += 1
    print(f"{len(people) - missing} photos ({missing} missing), crops (label, holdout): {dict(counts)}", flush=True)


if __name__ == "__main__":
    main()
