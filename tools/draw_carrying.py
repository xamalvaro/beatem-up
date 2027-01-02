#!/usr/bin/env python3
"""Draws the hero carrying a weight plate: walking, standing, picking it up, hanging it.

He leans back against the weight, with one hand under it and one around its far
edge. Uses the joints of draw_boxing.py. The lower half of each sheet has only
his near arm, which goes over the plate. Prints where the plate and his weapons
belong, for hero_moves.gd, body_places.gd and back_axe.gd. Needs Pillow.
"""
import math

from PIL import Image

import draw_boxing as boxing
from draw_boxing import ARM, ASSETS, CELL, between, pose
from draw_dante import dress

SIZE, GLOVE_SIZE = 1.5, 2.1
# `plate` is the middle of the lower edge of the plate.
HOLD = pose(hip=(0, -12.3), chest=(-2, -18.8), head=(-1.5, -25.4), ff=(5.5, -9.2), bf=(13, -15), ft=(4.5, 0), bt=(-4, 0), plate=(7, -8))
BREATH = pose(HOLD, hip=(0, -11.3), chest=(-2, -17.8), head=(-1.5, -24.4), ff=(5.5, -8.2), bf=(13, -14), plate=(7, -7))
GRAB = pose(HOLD, hip=(-5, -6.5), chest=(0, -11.5), head=(3, -17.5), ff=(6, -2), bf=(13, -6), ft=(4, 0), bt=(-5, 0), plate=(8, 0))
HEAVE = pose(HOLD, hip=(-3, -9), chest=(-1, -15), head=(0.5, -21.5), ff=(6, -5.5), bf=(13, -10), plate=(7.5, -4))
UP = pose(HOLD, hip=(1, -13), chest=(1, -20), head=(0.5, -26.5), ff=(7.5, -23), bf=(10, -25), plate=(9, -22))
DONE = pose(HOLD, hip=(0, -13.3), chest=(0, -20), head=(0.5, -26.5), ff=(7, -17), bf=(6, -16), plate=(7, -8))
STRIDE, STEPS = 7.0, 8


def step(i):
    """Short and flat: a foot glides back on the ground, then is set ahead again."""
    joints = {}
    for side, at in (("ft", i / STEPS), ("bt", (i / STEPS + 0.5) % 1)):
        if at < 0.5:
            joints[side] = (STRIDE - 4 * STRIDE * at, 0)
        else:
            swing = (at - 0.5) * 2
            joints[side] = (-STRIDE + 2 * STRIDE * swing, -2.6 * math.sin(math.pi * swing))
    # Lowest when both feet are on the ground, and the plate follows a little late.
    low = 0.8 * math.cos(4 * math.pi * i / STEPS)
    late = 0.8 * math.cos(4 * math.pi * (i - 1) / STEPS)
    moved = {name: (HOLD[name][0], HOLD[name][1] + low) for name in ("hip", "chest", "head")}
    moved |= {name: (HOLD[name][0], HOLD[name][1] + late) for name in ("ff", "bf", "plate")}
    return pose(HOLD, **moved, **joints)


ROWS = [[step(i) for i in range(STEPS)], [HOLD, BREATH, GRAB, HEAVE, UP, between(UP, DONE, 0.6), DONE]]


def hand_arm(p, size):
    c = boxing.Canvas()
    cx, cy = p["chest"]
    boxing.arm(c, (cx + 1.5, cy), p["ff"], 1, size)
    return c


def drawn(size):
    """The whole of him, and below that only his near arm."""
    def fists(c, shoulder, hand, side, _size):
        arm(c, shoulder, hand, side, size)
    arm, boxing.arm = boxing.arm, fists
    whole = [[(boxing.draw(p), p) for p in line] for line in ROWS]
    boxing.arm = arm
    return whole + [[(hand_arm(p, size), p) for p in line] for line in ROWS]


def skin(kind, x, y, p):
    return boxing.SKIN if kind in ("glove", "shine") else boxing.body(kind, x, y, p)


def strapped(kind, x, y, p):
    return boxing.SKIN if kind in ("glove", "shine") else boxing.strapped(kind, x, y, p)


def gloves(kind, x, y, p):
    return {"glove": boxing.GLOVE, "shine": boxing.SHINE}.get(kind)


def sheet_of(rows, colour):
    image = Image.new("RGBA", (STEPS * CELL, len(rows) * CELL))
    for row, line in enumerate(rows):
        for column, (c, p) in enumerate(line):
            for (x, y), kind in c.kind.items():
                if 0 <= x < CELL and 0 <= y < CELL:
                    shown = colour(kind, x - boxing.MIDDLE, y - CELL, p)
                    if shown:
                        image.putpixel((column * CELL + x, row * CELL + y), (*shown, 255))
    return image


def dante(body, jacket, pants):
    """His arm alone has no hair to find, so it is cut out of the whole drawing."""
    result = Image.new("RGBA", body.size)
    half = body.height // 2
    for y in range(0, half, CELL):
        for x in range(0, body.width, CELL):
            box = (x, y, x + CELL, y + CELL)
            dressed = dress(*(sheet.crop(box) for sheet in (body, jacket, pants)))
            result.paste(dressed, box)
            arm = body.crop((x, y + half, x + CELL, y + half + CELL))
            result.paste(dressed, (x, y + half), arm)
    return result


def main():
    bare, gloved = drawn(SIZE), drawn(GLOVE_SIZE)
    body, jacket, pants = sheet_of(bare, skin), sheet_of(bare, boxing.jacket), sheet_of(bare, boxing.pants)
    for out, sheet in (("hero", body), ("armor/pants", pants), ("armor/jacket", jacket), ("dante", dante(body, jacket, pants)),
                       ("armor/jacket_with_strap", sheet_of(bare, boxing.open_jacket)), ("armor/gloves", sheet_of(gloved, gloves))):
        sheet.save(ASSETS / out / "carrying.png")
    sheet_of(bare, strapped).save(ASSETS / "axe/carrying_strap.png")
    for row, line in enumerate(ROWS):
        for column, p in enumerate(line):
            dx, dy = round(p["hip"][0] + 1), round(p["hip"][1] + 13.5)
            bx, by = (dx + round(p["chest"][0])) // 2, (dy + round(p["chest"][1] + 20)) // 2
            print(f"{row} {column} | plate {round(p['plate'][0])}, {round(p['plate'][1])} | places [0, {5 + dx}, {dy - 4}, 0, {13 + dx}, {dy - 4}, 0, {1 + bx}, {by - 3}, 0] | axe {1 + bx}, {by - 3}")


if __name__ == "__main__":
    main()
