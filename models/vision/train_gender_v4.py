"""Woman/man classifier v4: a large model checks the labels, then the app's small model learns from both.

The blur leaves a person clear only at p >= male_clear (0.999), so what holds the small model back is not telling men
from women on average but being sure: one wrong label among a few hundred, or crops where nobody could tell, keep it
from ever being that sure. Three changes against train_gender_v2.py (same backbone and size, so the app is as fast):

  1. teachers: two large networks, each trained on half of the *images* and asked about the other half. A label the
     teacher finds nearly impossible (--drop, --drop-women) is left out; for the rest the small model learns the mean of the label
     and the teacher's opinion (--soft).
  2. more crops, and people in modest dress (prep_dress_crops.py, prep_commons_crops.py) with a fixed share of each
     batch (--dress-share). They keep their label as it is: a teacher that has seen few niqabs may take one for a man.
  3. parts of people (--parts): the detector also boxes a torso or a pair of legs, and those boxes are covered or left
     clear on their own.

    python models/vision/train_gender_v4.py teacher --data DIR --out OUT --fold 0 --minutes 80      (one per GPU)
    python models/vision/train_gender_v4.py teacher --data DIR --out OUT --fold 1 --minutes 80
    python models/vision/train_gender_v4.py student --data DIR --out OUT --minutes 130 --name gender_v4

DIR: index.csv, index_other.csv, index_dress.csv, index_free.csv. The student is saved like train_gender_v2.py's models (input of
export_vision.py gender). The best checkpoint is chosen on the holdout: men left clear when at most 0.5% of women are.
"""
import argparse
import copy
import csv
import hashlib
import json
import math
import os
import random
import time

import numpy as np
import torch
import torch.nn.functional as F
from torch.utils.data import DataLoader, WeightedRandomSampler

from train_gender_v2 import FEMALE, LABELS, OTHER, Crops, build, male_logit, metrics, predict, to_input

ARCH = {"teacher": ("convnext_tiny", "in12k_ft_in1k", 256, 192, 4e-4, 96),
        "student": ("mobilenetv3_large_100", "miil_in21k_ft_in1k", 192, 128, 1.5e-3, 256)}
SOURCES = ("index.csv", "index_other.csv", "index_dress.csv", "index_free.csv")
DRESS, CHECKED = 2, 3  # sources from here on: modest dress; labels checked by eye
NEAR = 6


def fold_of(image):
    return int(hashlib.md5(("fold" + image).encode()).hexdigest(), 16) % 2


def read(root, exclude=()):
    """[(path, label, box, h_frame)], image ids, source number, holdout flag. exclude: dhashes of test photos; a photo
    within NEAR bits of one is the same photo resized or compressed again."""
    items, image, source, hold, skipped = [], [], [], [], set()
    for s, name in enumerate(SOURCES):
        p = os.path.join(root, name)
        if not os.path.exists(p):
            print("no", name, flush=True)
            continue
        with open(p, newline="") as f:
            for r in csv.DictReader(f):
                if r.get("dhash") and any(bin(int(r["dhash"], 16) ^ b).count("1") <= NEAR for b in exclude):
                    skipped.add(r["image"])
                    continue
                items.append((os.path.join(root, r["crop"]), LABELS.index(r["label"]),
                              tuple(float(r[k]) for k in ("bx0", "by0", "bx1", "by1")), float(r["h_frame"])))
                image.append(r["image"])
                source.append(s)
                hold.append(r["holdout"] == "1")
    print("photos left out because the test set has them:", len(skipped), flush=True)
    return items, image, np.array(source), np.array(hold)


class Soft(Crops):
    """Crops of train_gender_v2.py, sometimes only a part of the person, with the teacher's p(clear) (-1 = none)."""

    def __init__(self, items, size, mode, soft=None, parts=0.0):
        super().__init__(items, size, mode)
        self.soft, self.parts, self.whole = soft, parts, items

    def __getitem__(self, i):
        if self.parts and random.random() < self.parts and self.whole[i][1] != OTHER:
            path, y, (x0, y0, x1, y1), h = self.whole[i]
            w, t = random.uniform(0.5, 1), random.uniform(0.35, 0.8)
            u, v = random.uniform(0, 1 - w), random.uniform(0, 1 - t)
            bw, bh = x1 - x0, y1 - y0
            part = (path, y, (x0 + u * bw, y0 + v * bh, x0 + (u + w) * bw, y0 + (v + t) * bh), h * t)
            x, y = Crops([part], self.size, self.mode)[0]
            return x, y, -1.0  # the teacher judged the whole person, not this part
        x, y = super().__getitem__(i)
        return x, y, -1.0 if self.soft is None else float(self.soft[i])


def loaders(a, items, idx, size, soft, weights):
    kw = dict(num_workers=a.workers, pin_memory=a.device == "cuda", persistent_workers=a.workers > 0)
    ds = Soft([items[i] for i in idx], size, "train", None if soft is None else soft[idx], a.parts)
    n = a.epoch_size or 200000
    return DataLoader(ds, batch_size=a.batch, sampler=WeightedRandomSampler(weights, n, replacement=True), drop_last=True, **kw)


def sampling(y, source, a):
    """Equal weight to women and men; fixed shares for animals and for each side of the modest-dress crops."""
    side = np.where(y == OTHER, 2, np.where(np.isin(y, FEMALE), 0, 1))
    w = np.zeros(len(y))
    rest = 1.0 - (a.other_share if (side == 2).any() else 0)
    dress = source >= DRESS
    for s in (0, 1):
        d, g = dress & (side == s), ~dress & (side == s)
        ds = a.dress_share / 2 if d.any() else 0
        if d.any():
            w[d] = min(ds, 20 * rest / 2 * d.sum() / max(1, g.sum())) / d.sum()  # few photos: at most 20 times as often
        w[g] = (rest / 2 - w[d].sum()) / max(1, g.sum())
    if (side == 2).any():
        w[side == 2] = a.other_share / (side == 2).sum()
    return w


def train(a, items, y, source, idx, hold_idx, soft, name):
    arch, tag, H, W, lr, batch = ARCH[a.mode]
    a.batch, a.lr = a.batch or batch, a.lr or lr
    size = (a.height or H, a.width or W)
    dev, amp = torch.device(a.device), a.device == "cuda"
    net, mean_l, std_l = build(arch, "" if a.scratch else tag, 5)
    net = net.to(dev).to(memory_format=torch.channels_last)
    ema = copy.deepcopy(net).eval()
    mean = torch.tensor(mean_l, device=dev).view(1, 3, 1, 1)
    std = torch.tensor(std_l, device=dev).view(1, 3, 1, 1)
    groups = [[p for p in net.parameters() if (p.ndim <= 1) == k] for k in (False, True)]
    opt = torch.optim.AdamW([{"params": groups[0], "weight_decay": 0.05}, {"params": groups[1], "weight_decay": 0}], lr=a.lr)
    scaler = torch.cuda.amp.GradScaler(enabled=amp)
    tl = loaders(a, items, idx, size, soft, sampling(y[idx], source[idx], a))
    kw = dict(num_workers=a.workers, pin_memory=amp)
    hold = {"photo": hold_idx[source[hold_idx] < DRESS], "dress": hold_idx[source[hold_idx] >= DRESS]}
    val = {k: DataLoader(Crops([items[i] for i in v], size, "eval"), batch_size=256, **kw) for k, v in hold.items() if len(v)}
    meta = {"labels": LABELS, "size": list(size), "mean": mean_l, "std": std_l, "arch": arch}
    budget, t0, step, ep, best, hist, done = a.minutes * 60, time.time(), 0, 0, None, [], False
    print(f"{name}: {arch} {size}, {len(idx)} crops, batch {a.batch}, lr {a.lr}", flush=True)
    while not done:
        net.train()
        tot = n = 0
        for x, yb, q in tl:
            frac = (time.time() - t0) / budget
            k = frac / 0.03 if frac < 0.03 else 0.5 * (1 + math.cos(math.pi * min(1.0, (frac - 0.03) / 0.97)))
            for g in opt.param_groups:
                g["lr"] = a.lr * max(0.0, k) + 1e-6
            x = to_input(x.to(dev, non_blocking=True), mean, std, True).contiguous(memory_format=torch.channels_last)
            yb, q = yb.to(dev, non_blocking=True), q.to(dev, non_blocking=True).float()
            hard = ((yb % 2 == 1) | (yb == OTHER)).float()
            goal = torch.where(q >= 0, (1 - a.soft) * hard + a.soft * q, hard)
            with torch.autocast("cuda", dtype=torch.float16, enabled=amp):
                logits = net(x)
            logits = logits.float()
            loss = F.binary_cross_entropy_with_logits(male_logit(logits), goal) + 0.2 * F.cross_entropy(logits, yb)
            opt.zero_grad(set_to_none=True)
            scaler.scale(loss).backward()
            scaler.unscale_(opt)
            torch.nn.utils.clip_grad_norm_(net.parameters(), 5.0)
            scaler.step(opt)
            scaler.update()
            step += 1
            d = min(0.9995, (1 + step) / (10 + step))
            with torch.no_grad():
                for pe, p in zip(ema.parameters(), net.parameters()):
                    pe.mul_(d).add_(p.detach(), alpha=1 - d)
                for be, b in zip(ema.buffers(), net.buffers()):
                    be.copy_(b)
            tot += loss.item() * len(yb)
            n += len(yb)
            if step % 200 == 0:
                print(f"{name} ep {ep} step {step} loss {tot / n:.4f} {time.time() - t0:.0f} s", flush=True)
            if time.time() - t0 > budget or (a.max_steps and step >= a.max_steps):
                done = True
                break
        torch.save({"state_dict": ema.state_dict(), **meta}, os.path.join(a.out, f"{name}_last.pt"))
        rep = {"epoch": ep, "step": step, "minutes": round((time.time() - t0) / 60, 1), "loss": tot / max(1, n)}
        for k_, l in val.items():
            rep[k_] = metrics(*predict(ema, l, mean, std, dev, amp))
        hist.append(rep)
        m = rep["photo"]
        print(name, json.dumps({"epoch": ep, "auc": round(m["auc"], 4), "men clear at 0.5% women": round(m["at_women_clear"]["0.005"]["men_left_clear"], 4),
                                "at 0.999": m["thresholds"]["0.999"], "dress at 0.999": rep.get("dress", {}).get("thresholds", {}).get("0.999")}), flush=True)
        score = m["at_women_clear"]["0.005"]["men_left_clear"]
        if best is None or score > best:
            best = score
            torch.save({"state_dict": ema.state_dict(), **meta}, os.path.join(a.out, f"{name}.pt"))
        json.dump({"best": best, "args": vars(a), "history": hist}, open(os.path.join(a.out, f"{name}_eval.json"), "w"), indent=1)
        ep += 1
    return ema, size, mean, std, dev, amp


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("mode", choices=["teacher", "student"])
    ap.add_argument("--data", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--exclude", default="", help="file of dhashes (16 hex digits): photos of the test set")
    ap.add_argument("--fold", type=int, default=0, help="teacher: the half it is trained on")
    ap.add_argument("--name", default="")
    ap.add_argument("--minutes", type=float, default=80)
    ap.add_argument("--max-steps", type=int, default=0)
    ap.add_argument("--epoch-size", type=int, default=0)
    ap.add_argument("--batch", type=int, default=0)
    ap.add_argument("--lr", type=float, default=0)
    ap.add_argument("--height", type=int, default=0)
    ap.add_argument("--width", type=int, default=0)
    ap.add_argument("--parts", type=float, default=0.15)
    ap.add_argument("--soft", type=float, default=0.5, help="student: weight of the teacher's opinion")
    ap.add_argument("--drop", type=float, default=0.02, help="student: leave out man/boy/other labels the teacher gives less than this")
    ap.add_argument("--drop-women", type=float, default=0.001, help="the same for woman/girl labels: a woman the teacher "
                    "takes for a man is what the small model most needs to learn to cover")
    ap.add_argument("--dress-share", type=float, default=0.1)
    ap.add_argument("--other-share", type=float, default=0.15)
    ap.add_argument("--workers", type=int, default=2)
    ap.add_argument("--no-soft", action="store_true", help="student: labels only, no teacher (a control, tests)")
    ap.add_argument("--scratch", action="store_true", help="no pretrained weights (tests)")
    ap.add_argument("--device", default="cuda" if torch.cuda.is_available() else "cpu")
    a = ap.parse_args()
    random.seed(a.fold)
    torch.manual_seed(a.fold)
    os.makedirs(a.out, exist_ok=True)
    items, image, source, hold = read(a.data, [int(x, 16) for x in open(a.exclude).read().split()] if a.exclude else [])
    y = np.array([i[1] for i in items])
    print("crops (source, label):", {f"{SOURCES[s]} {LABELS[k]}": int(((source == s) & (y == k) & ~hold).sum())
                                     for s in range(len(SOURCES)) for k in range(5) if ((source == s) & (y == k)).any()},
          "holdout", int(hold.sum()), flush=True)
    hold_idx, train_idx = np.where(hold)[0], np.where(~hold)[0]
    folds = np.array([fold_of(i) for i in image])

    if a.mode == "teacher":
        mine, theirs = train_idx[folds[train_idx] == a.fold], train_idx[folds[train_idx] != a.fold]
        net, size, mean, std, dev, amp = train(a, items, y, source, mine, hold_idx, None, f"teacher{a.fold}")
        theirs = theirs[:500] if a.max_steps else theirs  # a trial run
        t0 = time.time()
        l = DataLoader(Crops([items[i] for i in theirs], size, "eval"), batch_size=256, num_workers=a.workers)
        p, _ = predict(net, l, mean, std, dev, amp)
        np.savez(os.path.join(a.out, f"probs{a.fold}.npz"), idx=theirs, p=p.astype(np.float32), n=len(items))
        print(f"teacher{a.fold}: asked about {len(theirs)} crops, {time.time() - t0:.0f} s", flush=True)
        return

    if a.no_soft:
        train(a, items, y, source, train_idx, hold_idx, None, a.name or "gender_v4")
        return
    soft = np.full(len(items), -1.0, np.float32)
    for k in (0, 1):
        z = np.load(os.path.join(a.out, f"probs{k}.npz"))
        assert int(z["n"]) == len(items), "the teachers saw another data set"
        soft[z["idx"]] = z["p"]
    assert (soft[train_idx] >= 0).all(), "crops without a teacher's opinion"
    right = np.where((y % 2 == 1) | (y == OTHER), soft, 1 - soft)  # the teacher's p of the label
    out = right[train_idx] < np.where(np.isin(y[train_idx], FEMALE), a.drop_women, a.drop)
    out &= source[train_idx] < CHECKED
    soft[source >= DRESS] = -1  # the label alone
    print("labels left out:", {LABELS[k]: f"{int(out[y[train_idx] == k].sum())} of {int((y[train_idx] == k).sum())}" for k in range(5)}, flush=True)
    train(a, items, y, source, train_idx[~out], hold_idx, soft, a.name or "gender_v4")


if __name__ == "__main__":
    main()
