#!/usr/bin/env python3
"""Draws the secret coach of the gym, and the boxer he turns the hero into.

The boxer's own moves are posed from joints with draw_boxing.py. His other
drawings are the hero's, dressed again: the jacket, pants and glove layers say
which pixels are shirt, legs and hands. Writes assets/coach. Needs Pillow.
"""
import math
from pathlib import Path

from PIL import Image

import draw_boxing as boxing
from draw_boxing import GUARD, Canvas, arc, between, fists, pose

ASSETS = Path(__file__).resolve().parent.parent / "assets"
OUT = ASSETS / "coach"
CELL, WIDE = boxing.CELL, 12
INK, SKIN = boxing.INK, boxing.SKIN
TANK, TANK_SHADE = (232, 232, 224), (176, 180, 184)
SHORTS, STRIPE, BOOT = (34, 36, 58), (70, 196, 96), (150, 36, 52)
GLOVE, GLOVE_SHINE, GLOVE_DARK = (44, 168, 76), (150, 240, 150), (20, 96, 54)
SMEAR, PALE = (96, 214, 110), (222, 255, 196)
GOLD, HOT = (255, 196, 58), (255, 244, 176)
RED_TO_GREEN = {(204, 38, 44): GLOVE, (246, 120, 108): GLOVE_SHINE, (138, 20, 38): GLOVE_DARK}
# The sheet, its layers, and the size of one drawing.
SHEETS = {
    "Player_Concept_3.png": "Don's sprite animation/Player_Concept_3.png", "hero_moves.png": "hero/hero_moves.png",
    "spinning_sweep.png": "hero/spinning_sweep.png", "parry.png": "hero/parry.png",
    "bandaging.png": "hero/bandaging.png", "special_kills.png": "hero/special_kills.png"}
# From the jacket's edge: how far shorts reach down his legs, in pixels.
SHORTS_REACH = 6
# And from the middle of his hips.
SHORTS_LONG = 7.2

# Light on his feet: his gloves and knees never stop.
STANCE = pose(GUARD, hip=(-1, -13), chest=(0.5, -19.5), head=(2, -26), ff=(8, -22), bf=(4.5, -22), ft=(4, 0), bt=(-5.5, 0))
UP = pose(STANCE, hip=(-1, -14), chest=(0.5, -20.5), head=(2, -27), ff=(8.5, -23.5), bf=(4.5, -22.5), ft=(4, -1), bt=(-5, -1))
LOW = pose(STANCE, hip=(-1, -12), chest=(1, -18.5), head=(2.5, -25), ff=(7.5, -21), bf=(5, -20.5))
PUSH = pose(STANCE, hip=(0, -13), chest=(2, -19.5), head=(3.5, -26), ft=(7, -1.5), bt=(-7, 0), ff=(9, -22.5), bf=(5.5, -21.5))
GATHER = pose(STANCE, hip=(0, -14), chest=(1.5, -20.5), head=(3, -27), ft=(3, 0), bt=(-2, -1.5), ff=(8.5, -23), bf=(5, -22))
# The jab goes out straight from his chin and comes back along the same line.
JAB = pose(STANCE, hip=(1, -12.5), chest=(3.5, -19.5), head=(4, -26), ff=(15.5, -23), bf=(4, -22), ft=(7, 0), bt=(-6, 0))
JAB_SNAP = pose(JAB, over=[fists((16, -23, 2.3, 8))])
CROSS_LOAD = pose(STANCE, hip=(-2, -12.5), chest=(-1, -19), head=(1, -25.5), ff=(7, -22), bf=(-5, -20), bs=-1, near_back=True)
CROSS = pose(STANCE, hip=(2.5, -12), chest=(5, -18.5), head=(5, -24.5), ff=(3, -20), bf=(17, -22), ft=(7.5, 0), bt=(-8, 0), near_back=True)
CROSS_SNAP = pose(CROSS, over=[fists((17.5, -22, 2.5, 11))])
# Ends S, S, S: he dips and comes up under the chin.
DIP = pose(STANCE, hip=(0, -9), chest=(2, -14.5), head=(5, -20), ff=(8, -18), bf=(-3, -8), bs=1, ft=(6.5, 0), bt=(-6, 0), near_back=True)
RIP = pose(STANCE, hip=(3, -14), chest=(5, -21), head=(3.5, -27.5), ff=(3, -19), bf=(11, -31), bs=-1, ft=(6, 0), bt=(-5, -1), near_back=True)
RIP_SNAP = pose(RIP, over=[arc((3, -19), 14, 115, -55, 5)])
# Hooks to the body, one from each side.
HOOK_LOAD = pose(STANCE, hip=(-1, -10.5), chest=(-1, -16.5), head=(1.5, -22.5), ff=(-5, -14), fs=1, bf=(5, -19), ft=(6, 0), bt=(-7, 0))
HOOK = pose(STANCE, hip=(2, -10.5), chest=(4, -16.5), head=(4.5, -22.5), ff=(14, -14), fs=-1, bf=(3, -19), ft=(7, 0), bt=(-7, 0))
HOOK_SNAP = pose(HOOK, over=[arc((3, -14), 13, 165, -5, 5)])
TURN_LOAD = pose(HOOK_LOAD, chest=(1, -16.5), head=(3, -22.5), ff=(7, -19), bf=(-7, -13), fs=1, bs=-1, near_back=True)
TURN = pose(HOOK, chest=(5, -17), head=(5.5, -23), ff=(2, -19), fs=1, bf=(15, -16), bs=-1, near_back=True)
TURN_SNAP = pose(TURN, over=[arc((3, -15), 14, 190, -10, 5)])
# Ends D, D, D: a hammer over the top.
HAMMER_LOAD = pose(STANCE, hip=(-2, -13.5), chest=(-3, -20), head=(-1.5, -26.5), ff=(7, -22), bf=(-8, -29), bs=1, ft=(7, -2), bt=(-6, 0), near_back=True)
HAMMER = pose(STANCE, hip=(3, -10), chest=(7, -16), head=(8, -21.5), ff=(1, -17), bf=(16, -12), bs=-1, ft=(8, 0), bt=(-8, 0), near_back=True)
HAMMER_SNAP = pose(HAMMER, over=[arc((3, -18), 17, -170, 20, 6)])
# Down and S: a straight to the belt. Down and D: a scoop that takes the legs.
GUT = pose(STANCE, hip=(1, -8.5), chest=(5, -13), head=(6.5, -19), ff=(17, -12), bf=(5, -16), ft=(8, 0), bt=(-8, 0))
GUT_SNAP = pose(GUT, over=[fists((17.5, -12, 2.4, 9))])
CROUCHED = pose(STANCE, hip=(-1, -8), chest=(1, -13.5), head=(3.5, -19.5), ff=(8, -16), bf=(4, -15), ft=(6, 0), bt=(-6.5, 0))
SCOOP_LOAD = pose(CROUCHED, chest=(-1, -12.5), head=(1, -18.5), bf=(-8, -6), bs=1, ff=(6, -16), near_back=True)
SCOOP = pose(CROUCHED, hip=(1, -8), chest=(5, -13), head=(5.5, -19), ff=(3, -15), bf=(16, -6), bs=1, near_back=True, over=[arc((3, -11), 15, 150, 15, 5)])
# In the air: straight down on top of them.
AIR_LOAD = pose(STANCE, hip=(-1, -12), chest=(0, -18.5), head=(1.5, -25), ff=(7, -20), bf=(-7, -26), bs=1, ft=(3, -5), bt=(-4, -3), near_back=True)
AIR_HIT = pose(AIR_LOAD, hip=(-1, -13), chest=(3, -18), head=(5, -23.5), ff=(1, -17), bf=(13, -9), bs=-1, near_back=True, over=[arc((2, -17), 14, -140, 40, 5)])
# The charging straight runs behind one stiff arm.
CHARGE = pose(STANCE, hip=(0, -10), chest=(5, -15), head=(6.5, -21), ff=(1, -15), bf=(19, -17), ft=(9, -1), bt=(-10, 0), near_back=True)


def charging(stride, size=2.3, kind="smear"):
    """Long steps, with the glove far ahead and its light behind it."""
    step = pose(CHARGE, ft=(9 - stride * 10, -3 * (stride % 1 > 0)), bt=(-10 + stride * 11, -2), big="b", size=size)
    return pose(step, under=[streak(18, -17, size, 26, kind)])


def streak(x, y, size, tail, kind):
    def paint(c):
        for i, (rise, share) in enumerate(((-size - 1, 0.8), (1, 1.5), (size + 2, 1.1))):
            c.limb((x - size - 1 - tail * share, y + rise), (x - size - 1, y + rise), 0.5, 0.9, "hot" if kind == "gold" and i == 1 else kind, False)
    return paint


# The haymaker takes a full second, and nothing stops it.
def winding(lean, size):
    turn = math.radians(160 + lean * 90)
    return pose(STANCE, hip=(-3 - lean, -11.5), chest=(-4 - 2 * lean, -17.5), head=(-2.5 - 2 * lean, -24), ff=(6, -21),
                bf=(-4 - 2 * lean + 9 * math.cos(turn), -18 + 9 * math.sin(turn)), bs=1, big="b", size=size, ft=(7, 0), bt=(-9, 0), near_back=True)


def swung(size, kind):
    over = pose(STANCE, hip=(4, -10), chest=(8, -16.5), head=(8, -22.5), ff=(0, -17), bf=(19, -19), bs=-1, big="b", size=size, ft=(10, 0), bt=(-9, 0),
                near_back=True, over=[arc((5, -17), 15 + size / 2, -200, -10, 5 + size, kind)])
    through = pose(over, hip=(5, -9), chest=(10, -14.5), head=(10, -20), bf=(17, -9), over=[arc((6, -15), 14 + size / 2, -90, 40, 3 + size, kind)])
    spent = pose(over, hip=(3, -8), chest=(7, -12), head=(10, -17), ff=(1, -10), bf=(7, -4), bs=1, over=[])
    return [over, through, spent]


def knockout_uppercut():
    """Down to the floor, a twist, and up with his whole body behind it."""
    crouch = pose(STANCE, hip=(-1, -7), chest=(-1, -12), head=(2, -17.5), ff=(6, -15), bf=(-8, -4), bs=1, big="b", size=3.2, ft=(6, 0), bt=(-7, 0), near_back=True)
    deep = pose(crouch, hip=(-1, -6.5), chest=(-2, -11), head=(1, -16.5), bf=(-10, -3), size=4.0)
    up = pose(STANCE, hip=(3, -15), chest=(5, -22), head=(2.5, -28), ff=(0, -19), bf=(10, -34), bs=-1, big="b", size=4.2, ft=(6, -2), bt=(0, 0), near_back=True,
              over=[arc((1, -19), 19, 120, -58, 8, "gold")])
    high = pose(up, hip=(2, -17), chest=(4, -24), head=(1, -30), bf=(8, -38), ft=(5, -5), bt=(-2, -3), over=[arc((1, -22), 18, 60, -65, 6, "gold")])
    hang = pose(high, over=[])
    return [crouch, deep, up, high, hang]


ROWS = [
    [STANCE, UP, STANCE, LOW],
    [PUSH, between(PUSH, GATHER, 0.5), GATHER, UP],
    [between(STANCE, JAB, 0.3), JAB_SNAP, JAB, between(JAB, STANCE, 0.6)],
    [CROSS_LOAD, CROSS_SNAP, CROSS, between(CROSS, STANCE, 0.6)],
    [DIP, RIP_SNAP, RIP, between(RIP, STANCE, 0.5), STANCE],
    [HOOK_LOAD, HOOK_SNAP, HOOK, between(HOOK, STANCE, 0.5)],
    [TURN_LOAD, TURN_SNAP, TURN, between(TURN, STANCE, 0.5)],
    [HAMMER_LOAD, between(HAMMER_LOAD, HAMMER, 0.35), HAMMER_SNAP, HAMMER, between(HAMMER, STANCE, 0.5)],
    [CROUCHED, GUT_SNAP, GUT, CROUCHED],
    [SCOOP_LOAD, SCOOP, pose(SCOOP, over=[]), CROUCHED],
    [AIR_LOAD, AIR_HIT, pose(AIR_HIT, over=[])],
    [CROSS_LOAD, charging(0), charging(0.5), charging(1.0), pose(CHARGE, bf=(18, -17)), between(CHARGE, STANCE, 0.5)],
    [winding(0.3, 2.6), winding(0.7, 2.8), winding(1.0, 3.0), winding(1.15, 3.1)] + swung(3.0, "smear"),
    knockout_uppercut(),
    [pose(CROSS_LOAD, big="b", size=3.6)] + [charging(stride, 4.0, "gold") for stride in (0, 0.5, 1.0)] + [pose(CHARGE, big="b", size=3.6)],
    [winding(0.3, 3.4), winding(0.7, 4.2), winding(1.0, 5.0), winding(1.15, 5.4)] + swung(5.2, "gold"),
]
# For the scene: he looks at the gloves, and raises them.
ROWS.append([
    pose(STANCE, hip=(0, -14), chest=(0, -20.5), head=(1, -27), ff=(7, -17), bf=(5, -16), ft=(3, 0), bt=(-3, 0)),
    pose(STANCE, hip=(0, -14), chest=(0, -20.5), head=(0, -27.5), ff=(7, -32), bf=(-7, -32), fs=-1, bs=1, ft=(4, 0), bt=(-4, 0)),
    pose(STANCE, hip=(0, -13), chest=(1, -19.5), head=(2, -26), ff=(5.5, -19), bf=(4, -19), fs=1, over=[])])


def boxer(kind, x, y, p):
    if kind[1:] in ("thigh", "shin"):
        hx, hy = p["hip"]
        if math.hypot(x + 0.5 - hx, y + 0.5 - hy) > SHORTS_LONG:
            return SKIN
        return STRIPE if kind[0] == "f" and round(x + 0.5 - hx - 2.5) == 0 else SHORTS
    return {"ink": INK, "skin": SKIN, "shirt": TANK, "sleeve": SKIN, "shoe": BOOT, "glove": GLOVE, "shine": GLOVE_SHINE,
            "smear": SMEAR, "pale": PALE, "gold": GOLD, "hot": HOT}[kind]


def draw_moves():
    sheet = Image.new("RGBA", (WIDE * CELL, len(ROWS) * CELL))
    for row, line in enumerate(ROWS):
        for column, p in enumerate(line):
            for (x, y), kind in boxing.draw(p).kind.items():
                if 0 <= x < CELL and 0 <= y < CELL:
                    sheet.putpixel((column * CELL + x, row * CELL + y), (*boxer(kind, x - boxing.MIDDLE, y - CELL, p), 255))
    sheet.save(OUT / "moves.png")


def dress(hero, jacket, pants, gloves, size):
    """One of the hero's drawings in tank top, shorts, boots and green gloves."""
    out = hero.copy()
    spots = [(x, y) for x in range(size) for y in range(size)]
    coat = [s for s in spots if jacket.getpixel(s)[3]]
    for s in spots:
        pixel = hero.getpixel(s)[:3]
        if gloves and gloves.getpixel(s)[3]:
            out.putpixel(s, (*RED_TO_GREEN.get(gloves.getpixel(s)[:3], gloves.getpixel(s)[:3]), 255))
        elif jacket.getpixel(s)[3] and pixel != INK:
            out.putpixel(s, (*(SKIN if is_sleeve(s, coat, hero, size) else TANK), 255))
        elif pants.getpixel(s)[3] and pixel != INK:
            far = min((math.hypot(s[0] - x, s[1] - y) for x, y in coat), default=0)
            out.putpixel(s, (*(SHORTS if far <= SHORTS_REACH else SKIN), 255))
        elif pixel == (187, 187, 187):
            out.putpixel(s, (*BOOT, 255))
    return out


def is_sleeve(spot, coat, hero, size):
    """Sleeves are the thin parts of the shirt: little of it lies around them."""
    x, y = spot
    around = sum(1 for a, b in coat if abs(a - x) <= 2 and abs(b - y) <= 2 and hero.getpixel((a, b))[:3] != INK)
    return around < 13


def dress_sheet(hero, jacket, pants, gloves, size):
    layers = [Image.open(path).convert("RGBA") if path else None for path in (hero, jacket, pants, gloves)]
    sheet = Image.new("RGBA", layers[0].size)
    for top in range(0, sheet.height - size + 1, size):
        for left in range(0, sheet.width - size + 1, size):
            cells = [layer.crop((left, top, left + size, top + size)) if layer else None for layer in layers]
            # Drawings the game never shows have no jacket.
            if cells[1].getbbox():
                sheet.paste(dress(*cells, size), (left, top))
    return sheet


# The coach: big, old and round, with a flat cap, a grey sweater and a towel.
CAP, CAP_SHADE, SWEATER, SWEATER_SHADE = (96, 72, 54), (66, 48, 40), (150, 154, 166), (112, 116, 134)
TRACK, WHITE, MOUSTACHE, FACE = (40, 74, 58), (238, 238, 230), (214, 214, 214), (176, 124, 92)
WRAPPER, CHOCOLATE, WOOD, WOOD_DARK = (196, 52, 60), (88, 48, 30), (146, 96, 58), (98, 60, 40)
COACH_COLOURS = {"ink": INK, "cap": CAP, "cap_shade": CAP_SHADE, "sweater": SWEATER, "sweater_shade": SWEATER_SHADE, "track": TRACK, "white": WHITE,
                 "moustache": MOUSTACHE, "face": FACE, "wrapper": WRAPPER, "chocolate": CHOCOLATE, "wood": WOOD, "wood_dark": WOOD_DARK, "shoe": WHITE,
                 "glove": GLOVE, "shine": GLOVE_SHINE}


def box(c, left, top, right, bottom, kind):
    c.paint({(x + boxing.MIDDLE, y + CELL) for x in range(left, right) for y in range(top, bottom)}, kind)


def coach(near, far, mouth=0, bob=0.0, gloves=False, bar=False, looks_up=False):
    """He sits on his bench and faces left. `near` and `far` are his hands."""
    c = Canvas()
    box(c, -13, -9, 15, -6, "wood")
    for x in (-10, 10):
        box(c, x, -6, x + 3, 0, "wood_dark")
    for shift in (2, 0):
        c.limb((3 + shift, -11), (-5 + shift, -11), 2.9, 2.6, "track")
        c.limb((-5 + shift, -11), (-6 + shift, -3), 2.4, 1.9, "track")
        c.limb((-8.5 + shift, -1), (-5 + shift, -1), 1.1, 1.3, "shoe")
    upper(c, 0, -22.5 + bob, near, far, mouth, bar, looks_up)
    if gloves:
        for dx, dy in ((-2, 2), (1, 3)):
            c.limb((near[0] + dx, near[1] + dy), (near[0] + dx, near[1] + dy + 1), 2.2, 2.5, "glove")
            c.dots([(near[0] + dx - 1, near[1] + dy - 1)], "shine")
    return c


def upper(c, at, top, near, far, mouth=0, bar=False, looks_up=False):
    """From his hips up. `at` is the middle of them, and `top` his shoulders."""
    limb(c, (at + 1, top + 1), far, "sweater_shade")
    c.limb((at + 3, top + 10), (at + 1.5, top), 5.4, 4.6, "sweater")
    c.limb((at - 1, top - 1), (at + 4, top - 1.5), 1.2, 1.4, "white")
    c.limb((at - 2.3, top), (at - 2.5, top + 7), 1.0, 1.1, "white")
    x, y = at - 0.5, top - 7 - (1 if looks_up else 0)
    c.limb((x, y), (x + 0.3, y + 1.5), 3.2, 3.2, "face")
    c.dots([(x - 2.5, y - 0.6)], "ink")
    c.dots([(x - 3.6 + i, y + 1.6 + (mouth if i else 0) * 0) for i in range(4)], "moustache")
    if mouth:
        c.dots([(x - 2.6, y + 2.7), (x - 1.6, y + 2.7)], "ink")
    c.limb((x - 1.5, y - 3), (x + 2.2, y - 2.8), 1.5, 1.9, "cap")
    c.limb((x - 4.6, y - 2), (x - 2, y - 2.2), 0.6, 0.8, "cap_shade")
    limb(c, (at + 3, top + 2), near, "sweater")
    if bar:
        nx, ny = near
        box(c, round(nx) - 3, round(ny) - 4, round(nx), round(ny) - 1, "chocolate")
        box(c, round(nx) - 3, round(ny) - 1, round(nx), round(ny) + 2, "wrapper")


def limb(c, shoulder, hand, kind):
    elbow = boxing.bend(shoulder, hand, (5.6, 5.8), -1)
    c.limb(shoulder, elbow, 2.3, 2.0, kind)
    c.limb(elbow, hand, 1.9, 1.5, kind)
    c.limb(hand, (hand[0] - 0.4, hand[1]), 1.5, 1.5, "face")


REST = (-5, -14)
COACH = [
    coach((-5, -23), REST, bar=True), coach((-5.5, -25.5), REST, mouth=1, bar=True), coach((-6, -18), REST, mouth=1, bar=True, bob=0.5),
    coach((-9, -25), REST, mouth=1), coach((-9, -24), REST), coach((-5, -13), (-8, -15), gloves=True), coach((-11, -26), REST, mouth=1),
    coach((-8, -29), REST, mouth=1, looks_up=True), coach((-3, -15), REST)]


def draw_coach():
    sheet = Image.new("RGBA", (len(COACH) * CELL, CELL))
    for column, canvas in enumerate(COACH):
        for (x, y), kind in canvas.kind.items():
            if 0 <= x < CELL and 0 <= y < CELL:
                sheet.putpixel((column * CELL + x, y), (*COACH_COLOURS[kind], 255))
    sheet.save(OUT / "coach.png")
    pair = Canvas()
    for dx in (-3, 3):
        pair.limb((dx, -5), (dx + 0.5, -4), 2.6, 2.8, "glove")
        pair.dots([(dx - 1, -6), (dx, -6)], "shine")
        pair.limb((dx - 0.5, -1.3), (dx + 1, -1.3), 1.0, 1.0, "white")
    image = Image.new("RGBA", (16, 12))
    for (x, y), kind in pair.kind.items():
        at = (x - boxing.MIDDLE + 8, y - CELL + 11)
        if 0 <= at[0] < 16 and 0 <= at[1] < 12:
            image.putpixel(at, (*COACH_COLOURS[kind], 255))
    image.save(OUT / "gloves.png")


def main():
    OUT.mkdir(exist_ok=True)
    draw_moves()
    draw_coach()
    for name, path in SHEETS.items():
        armor = ASSETS / "armor"
        dress_sheet(ASSETS / path, armor / "jacket" / name, armor / "pants" / name, armor / "gloves" / name, 32).save(OUT / name)
    finish = ASSETS / "chief/finish"
    dress_sheet(finish / "hero.png", finish / "jacket.png", finish / "pants.png", None, 64).save(OUT / "chief_kill.png")


if __name__ == "__main__":
    main()
