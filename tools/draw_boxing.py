#!/usr/bin/env python3
"""Draws the hero's boxing moves from joints: weave, hook, flurry and haymaker.

He wears old red gloves in them. A move is a few key poses with in-betweens, in
the flat colours and thin black edge of his other drawings. The strap, pants and
jacket come from the same poses, so they always fit. Needs Pillow.
"""
import math
from pathlib import Path

from PIL import Image

ASSETS = Path(__file__).resolve().parent.parent / "assets"
CELL, MIDDLE, WIDE = 64, 32, 10
INK, SKIN, SHIRT, PANTS, SHOE = (0, 0, 0), (201, 161, 130), (47, 88, 128), (47, 88, 129), (187, 187, 187)
GLOVE, SHINE, SMEAR, PALE = (204, 38, 44), (246, 120, 108), (232, 70, 60), (255, 176, 140)
OLIVE, OLIVE_DARK, YELLOW = (84, 92, 70), (58, 64, 48), (236, 232, 96)
TAN, LEATHER = (196, 154, 84), (94, 57, 17)
ARM, LEG = (4.6, 4.8), (5.9, 5.8)
JOINTS = ("hip", "chest", "head", "ff", "bf", "ft", "bt")


class Canvas:
    """What each pixel is made of, and for the strap, where on his chest it is."""

    def __init__(self):
        self.kind = {}

    def paint(self, spots, kind, edge=True):
        spots = {s for s in spots if 0 <= s[0] < CELL and 0 <= s[1] < CELL}
        if edge:
            for x, y in spots:
                for near in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if near not in spots:
                        self.kind[near] = "ink"
        for spot in spots:
            self.kind[spot] = kind

    def limb(self, a, b, r1, r2, kind, edge=True):
        spots = set()
        (ax, ay), (bx, by) = a, b
        dx, dy = bx - ax, by - ay
        long = max(dx * dx + dy * dy, 0.01)
        for px in range(CELL):
            for py in range(CELL):
                x, y = px - MIDDLE + 0.5, py - CELL + 0.5
                t = min(max(((x - ax) * dx + (y - ay) * dy) / long, 0), 1)
                if math.hypot(x - ax - t * dx, y - ay - t * dy) <= r1 + (r2 - r1) * t:
                    spots.add((px, py))
        self.paint(spots, kind, edge)

    def dots(self, points, kind):
        for x, y in points:
            self.kind[math.floor(x) + MIDDLE, math.floor(y) + CELL] = kind


def bend(start, end, lengths, side):
    (ax, ay), (bx, by) = start, end
    dx, dy = bx - ax, by - ay
    far = max(math.hypot(dx, dy), 0.01)
    upper, lower = lengths
    along = min(max((far * far + upper * upper - lower * lower) / (2 * far), -upper), upper)
    out = math.sqrt(max(upper * upper - along * along, 0)) * side
    return ax + (dx * along - dy * out) / far, ay + (dy * along + dx * out) / far


def pose(base=None, **joints):
    return dict(base or {}) | joints


def between(a, b, share):
    mixed = {n: tuple(p + (q - p) * share for p, q in zip(a[n], b[n])) for n in JOINTS}
    return dict(b) | mixed


def draw(p):
    """Back to front: far arm, far leg, near leg, body, head, near arm."""
    c = Canvas()
    hx, hy = p["hip"]
    cx, cy = p["chest"]
    size = p.get("size", 2.3)
    for smear in p.get("under", ()):
        smear(c)
    arm(c, (cx - 2, cy), p["bf"], p.get("bs", 1), size if p.get("big") == "b" else 2.3) if not p.get("near_back") else None
    for side, at in (("b", hx - 1.5), ("f", hx + 1.5)):
        fx, fy = p[side + "t"]
        knee = bend((at, hy), (fx, fy - 2), LEG, -1)
        c.limb((at, hy), knee, 2.0, 1.8, side + "thigh")
        c.limb(knee, (fx, fy - 3), 1.8, 1.5, side + "shin")
        c.limb((fx - 0.3, fy - 0.8), (fx + 2, fy - 0.6), 1.2, 1.0, "shoe")
    c.limb((hx, hy), (cx, cy + 0.5), 2.6, 3.3, "shirt")
    x, y = p["head"]
    c.limb((cx + (x - cx) * 0.3, cy - 3), (cx + (x - cx) * 0.6, y + 3), 1.0, 1.0, "skin")
    c.limb((x, y - 0.4), (x, y + 0.6), 2.5, 2.3, "skin")
    look = p.get("look", 1)
    hair = [(x + i, y + j) for i in range(-3, 3) for j in (-3, -2)] + [(x + i * look - (look < 0), y + j) for i, j in ((-3, -1), (-2, -1), (-3, 0), (-2, 0), (-3, 1), (-1, -1))]
    c.dots(hair, "ink")
    if p.get("near_back"):
        arm(c, (cx - 1, cy), p["bf"], p.get("bs", 1), size if p.get("big") == "b" else 2.3)
    arm(c, (cx + 1.5, cy), p["ff"], p.get("fs", 1), 2.3)
    for smear in p.get("over", ()):
        smear(c)
    return c


def arm(c, shoulder, hand, side, size):
    elbow = bend(shoulder, hand, ARM, side)
    c.limb(shoulder, elbow, 1.6, 1.4, "sleeve")
    c.limb(elbow, hand, 1.3, 1.2, "skin")
    c.limb(hand, (hand[0] + 0.4, hand[1]), size, size, "glove")
    c.dots([(hand[0] - size * 0.4, hand[1] - size * 0.55), (hand[0] - size * 0.4 + 1, hand[1] - size * 0.55)], "shine")


def arc(middle, radius, start, end, thick, kind="smear"):
    """Where a fist came along, thin at its tail. 0 is ahead, 90 is down."""
    def paint(c):
        for i in range(121):
            share = i / 120
            angle = math.radians(start + (end - start) * share)
            for layer in range(max(1, round(thick * share)) * 2):
                r = radius - layer / 2
                at = (math.floor(middle[0] + math.cos(angle) * r) + MIDDLE, math.floor(middle[1] + math.sin(angle) * r) + CELL)
                if at not in c.kind and 0 <= at[0] < CELL and 0 <= at[1] < CELL:
                    c.kind[at] = "pale" if layer == 0 and share > 0.35 else kind
    return paint


def fists(*spots):
    """Gloves too fast to follow: each one is a streak with a bright front."""
    def paint(c):
        for x, y, size, tail in spots:
            c.limb((x - tail, y), (x - 1, y), size * 0.5, size * 0.8, "smear", False)
            c.limb((x, y), (x + 0.5, y), size, size, "glove")
            c.dots([(x - 1, y - size * 0.5), (x, y - size * 0.5)], "shine")
    return paint


GUARD = pose(hip=(-1, -13.5), chest=(0, -20), head=(1, -26.5), ff=(7, -22.5), bf=(4, -21), ft=(3.5, 0), bt=(-5, 0))
# Weave: down, all the way under the blow, and up with his back foot leading.
DIP = pose(GUARD, hip=(-2, -9), chest=(1, -14.5), head=(3.5, -20.5), ff=(7.5, -18), bf=(5, -16), ft=(5, 0), bt=(-7, 0))
UNDER = pose(DIP, hip=(-3, -7.5), chest=(4, -10.5), head=(9, -14.5), ff=(12, -11), bf=(8, -9), ft=(7, 0), bt=(-10, 0))
GLIDE = pose(UNDER, hip=(0, -7), chest=(6, -11.5), head=(10, -16.5), ff=(12, -13), bf=(9, -10), ft=(9, 0), bt=(-7, 0))
RISE = pose(GUARD, hip=(1, -10.5), chest=(4, -17), head=(6, -23), ff=(10, -20), bf=(7, -18), ft=(6, 0), bt=(-4, 0))
# The hook that follows: his whole body whips round with the fist.
COIL = pose(GUARD, hip=(-1, -11), chest=(-2, -17.5), head=(0, -23.5), ff=(5, -21), bf=(-8, -14), bs=-1, ft=(5, 0), bt=(-6, 0), near_back=True)
WHIP = pose(GUARD, hip=(1, -11.5), chest=(3, -18.5), head=(4, -25), ff=(0, -19), fs=1, bf=(11, -24), bs=-1, ft=(6, 0), bt=(-7, 0), near_back=True,
            over=[arc((2, -18), 13, 170, -20, 5)])
HOOKED = pose(WHIP, chest=(4, -18.5), head=(4, -25), bf=(12, -26), over=[arc((2, -19), 14, 110, -45, 3)])
AROUND = pose(GUARD, hip=(1, -12.5), chest=(3, -19.5), head=(3, -26), ff=(-2, -18), bf=(3, -28), bs=-1, ft=(5, 0), bt=(-5, 0), near_back=True)
# Flurry: dug in with his head down, and a fist every few ticks.
DUG_IN = pose(GUARD, hip=(-2, -9.5), chest=(3, -15.5), head=(5, -21), ff=(9, -15), bf=(4, -13), ft=(6, 0), bt=(-9, 0), near_back=True)
LEFT = pose(DUG_IN, chest=(4, -15.5), ff=(14, -14), bf=(1, -13), over=[fists((16, -17, 2.0, 6), (13, -10, 1.8, 5))])
RIGHT = pose(DUG_IN, chest=(3.5, -15), head=(6, -20.5), ff=(5, -15), bf=(14, -13), over=[fists((14, -17.5, 1.8, 5), (16, -10.5, 2.0, 6))])
DIG_LOAD = pose(DUG_IN, hip=(-3, -8), chest=(-1, -13.5), head=(2, -19), ff=(6, -17), bf=(-9, -8), bs=-1)
DIG = pose(DUG_IN, hip=(2, -12), chest=(6, -18.5), head=(6, -24.5), ff=(3, -18), bf=(14, -21), bs=-1, bt=(-8, 0), over=[arc((4, -17), 13, 130, -10, 5)])
DIG_HELD = pose(DIG, bf=(13, -23), over=[])


def cocked(size, turn):
    """Winding his arm like a windmill. Every turn of it makes the glove bigger."""
    angle = math.radians(turn)
    reach = 8.6
    shoulder = (-3, -20)
    hand = (shoulder[0] + math.cos(angle) * reach, shoulder[1] + math.sin(angle) * reach)
    lift = 1 if -180 < turn % 360 - 360 < -60 else 0
    return pose(GUARD, hip=(-2, -12.5 - lift), chest=(-3, -19 - lift), head=(-3, -25.5 - lift), ff=(6, -23 - lift), bf=hand, bs=1, big="b", size=size,
                ft=(5, -1.5 * lift), bt=(-6, 0), near_back=True, under=[arc((shoulder[0], shoulder[1]), reach + size, turn - 130, turn - 15, 2 + size / 2)])


def thrown(size):
    """Over the top, through the zombie, and so hard that it spins him round."""
    step = pose(GUARD, hip=(-1, -12), chest=(-4, -19), head=(-3, -25.5), ff=(7, -22), bf=(-11, -25), bs=1, big="b", size=size, ft=(9, -3), bt=(-7, 0), near_back=True)
    over = pose(GUARD, hip=(3, -11), chest=(6, -18), head=(7, -24), ff=(-1, -18), bf=(15, -23), bs=-1, big="b", size=size, ft=(10, 0), bt=(-9, 0), near_back=True,
                over=[arc((4, -18), 14 + size / 2, -190, -30, 4 + size)])
    landed = pose(over, hip=(4, -9.5), chest=(9, -15.5), head=(10, -21.5), bf=(18, -16), over=[arc((5, -16), 14 + size / 2, -110, 0, 2 + size)])
    low = pose(over, hip=(3, -7.5), chest=(8, -11.5), head=(11, -16.5), ff=(0, -10), bf=(6, -4), bs=1, over=[], ft=(10, 0), bt=(-8, 0))
    turned = pose(low, hip=(3, -11), chest=(3, -17.5), head=(2, -23.5), look=-1, ff=(-4, -14), bf=(-5, -17), bs=-1, ft=(6, 0), bt=(-2, 0))
    return [step, over, landed, low, turned]


SIZES = (2.6, 3.5, 4.6)
ROWS = [
    [between(GUARD, DIP, 0.6), DIP, UNDER, GLIDE, between(GLIDE, RISE, 0.5), RISE, between(RISE, GUARD, 0.6)],
    [COIL, WHIP, HOOKED, AROUND, between(AROUND, GUARD, 0.6), GUARD],
    [DUG_IN, LEFT, RIGHT, DIG_LOAD, DIG, DIG_HELD, between(DIG_HELD, GUARD, 0.6)],
] + [[cocked(size, -200 + 60 * i) for i in range(6)] for size in SIZES] + [thrown(size) for size in SIZES]


def sheet_of(canvases, colour):
    image = Image.new("RGBA", (WIDE * CELL, len(ROWS) * CELL))
    for (row, column), (c, p) in canvases.items():
        for (x, y), kind in c.kind.items():
            if 0 <= x < CELL and 0 <= y < CELL:
                shown = colour(kind, x - MIDDLE, y - CELL, p)
                if shown:
                    image.putpixel((column * CELL + x, row * CELL + y), (*shown, 255))
    return image


def body(kind, _x, _y, _p):
    return {"ink": INK, "skin": SKIN, "shirt": SHIRT, "sleeve": SHIRT, "shoe": SHOE, "glove": GLOVE, "shine": SHINE, "smear": SMEAR, "pale": PALE}.get(kind, SHIRT)


def on_strap(x, y, p):
    """A belt from his far shoulder to his near hip."""
    (hx, hy), (cx, cy) = p["hip"], p["chest"]
    ax, ay, bx, by = cx - 3, cy - 3, hx + 3, hy
    t = ((x + 0.5 - ax) * (bx - ax) + (y + 0.5 - ay) * (by - ay)) / ((bx - ax) ** 2 + (by - ay) ** 2)
    return math.hypot(x + 0.5 - ax - t * (bx - ax), y + 0.5 - ay - t * (by - ay)) < 1.0


def strapped(kind, x, y, p):
    return LEATHER if kind == "shirt" and on_strap(x, y, p) else body(kind, x, y, p)


def pants(kind, _x, y, p):
    if kind[1:] not in ("thigh", "shin"):
        return None
    ground = p[kind[0] + "t"][1]
    return YELLOW if -6 <= y - ground < -4 else OLIVE_DARK if kind == "bthigh" else OLIVE


def jacket(kind, x, y, p):
    if kind not in ("shirt", "sleeve"):
        return None
    hx, hy = p["hip"]
    cx, cy = p["chest"]
    share = ((x - hx) * (cx - hx) + (y + 0.5 - hy) * (cy - hy)) / max((cx - hx) ** 2 + (cy - hy) ** 2, 1)
    return YELLOW if kind == "shirt" and 0.1 < share < 0.36 else TAN


def open_jacket(kind, x, y, p):
    return None if kind == "shirt" and on_strap(x, y, p) else jacket(kind, x, y, p)


def places():
    """Where things hang on him, for body_places.gd and back_axe.gd."""
    upright = (-1, -13.5), (0, -20)
    for (row, column) in [(r, c) for r, line in enumerate(ROWS) for c in range(len(line))]:
        p = ROWS[row][column]
        dx, dy = round(p["hip"][0] - upright[0][0]), round(p["hip"][1] - upright[0][1])
        bx, by = round(p["chest"][0] - upright[1][0]), round(p["chest"][1] - upright[1][1])
        yield row, column, dx, dy, (dx + bx) // 2, (dy + by) // 2


def main():
    canvases = {(r, c): (draw(p), p) for r, line in enumerate(ROWS) for c, p in enumerate(line)}
    for out, colour in (("hero/boxing.png", body), ("axe/boxing_strap.png", strapped), ("armor/pants/boxing.png", pants),
                        ("armor/jacket/boxing.png", jacket), ("armor/jacket_with_strap/boxing.png", open_jacket)):
        sheet_of(canvases, colour).save(ASSETS / out)


if __name__ == "__main__":
    main()
