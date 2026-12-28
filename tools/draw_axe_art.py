#!/usr/bin/env python3
"""Draws the axe's black outline and the strap that holds it on the hero's back.

Reads the original hero and axe sheets, which stay as they are, and writes to assets/axe:
  swings.png                the axe swings, outlined and strapped
  hero_strap.png, hero_moves_strap.png, spinning_sweep_strap.png, parry_strap.png
                            the hero's sheets with the strap across the chest
  axe_parts.png             36x36 cells: on the back, flat with the blade left, two upward
                            swing trails, flat with the blade right, the thrown axe
  axe_whirlwind.png, falling_chop.png    from assets/axe/source, outlined and strapped
Run it again after changing a sheet. Needs Pillow.
"""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/axe"
HERO = ROOT / "assets/hero"
ORIGINALS = ROOT / "assets/Don's sprite animation"

RED, GREY, WOOD = (188, 27, 27, 255), (187, 187, 187, 255), (94, 57, 17, 255)
SHIRT, SKIN, BLACK = (47, 88, 128, 255), (201, 161, 130, 255), (0, 0, 0, 255)
SWING = 36
BIG = 64

# Cells of Player_Concept_3.png, (row, column), where the hero lies on his back: strap ends.
LYING = {
    (2, 7): ((10, 9), (17, 15)), (2, 8): ((9, 18), (15, 13)), (2, 9): ((10, 17), (16, 12)),
    (2, 10): ((9, 17), (15, 12)), (3, 0): ((9, 17), (15, 12)), (3, 1): ((9, 18), (15, 13)),
}
FACE_DOWN = {(3, column) for column in range(2, 9)}
KNOCKED_OUT = {(6, 1), (6, 2), (6, 3)}


def load(path):
    return Image.open(path).convert("RGBA")


def cell(sheet, row, column, size):
    return sheet.crop((column * size, row * size, (column + 1) * size, (row + 1) * size))


def pixels(image, *colors):
    data = image.load()
    return [(x, y) for x in range(image.width) for y in range(image.height)
            if (data[x, y] in colors if colors else data[x, y][3])]


def line_points(start, end):
    steps = max(abs(end[0] - start[0]), abs(end[1] - start[1]))
    return [(round(start[0] + (end[0] - start[0]) * i / steps),
             round(start[1] + (end[1] - start[1]) * i / steps)) for i in range(steps + 1)]


def outline(axe, body=None, solid=None):
    """Black around the axe, except over the hero's hands."""
    solid = set(solid or pixels(axe))
    hands = set(pixels(body or axe, SKIN))
    result = axe.copy()
    for x, y in solid:
        for spot in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            inside = 0 <= spot[0] < axe.width and 0 <= spot[1] < axe.height
            if inside and spot not in solid and spot not in hands:
                result.putpixel(spot, BLACK)
    return result


def with_handle(axe, start, end):
    """Fills the gap the hands leave in the handle."""
    axe = axe.copy()
    for spot in line_points(start, end):
        if axe.getpixel(spot)[3] == 0:
            axe.putpixel(spot, WOOD)
    return axe


def with_trail(axe, start, bend, end, mirrored=False):
    """Streaks behind an axe moving along a curve, in the style of the original swings."""
    streaks = Image.new("RGBA", axe.size)
    lanes = ((0, RED, 0), (1, GREY, .15), (-2, RED, .25), (-3, RED, .45), (-1, GREY, .5))
    for lane, (offset, color, begins) in enumerate(lanes):
        for i in range(60):
            t = i / 59
            if t < begins or (i // 4 + lane) % 5 == 4:
                continue
            x, y = (round((1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c + shift)
                    for a, b, c, shift in zip(start, bend, end, (offset, 0)))
            x = 31 - x if mirrored else x
            if 0 <= x < axe.width and 0 <= y < axe.height:
                streaks.putpixel((x, y), color)
    streaks.alpha_composite(axe)
    return streaks


def outline_held_axe(drawing):
    """For drawings with hero and axe in one: finds the handle and the blade at its far end."""
    red = pixels(drawing, RED)
    if not red:
        return drawing
    wood = pixels(drawing, WOOD)
    hands = pixels(drawing, SKIN) or pixels(drawing, SHIRT)
    near = red
    if wood:
        tip = max(wood, key=lambda w: min((w[0] - x) ** 2 + (w[1] - y) ** 2 for x, y in hands))
        near = [r for r in red if abs(r[0] - tip[0]) <= 5 and abs(r[1] - tip[1]) <= 5] or red
    middle = max(near, key=lambda r: sum(abs(r[0] - x) <= 2 and abs(r[1] - y) <= 2 for x, y in near))
    blade = [p for p in pixels(drawing, RED, GREY)
             if p[1] < 60 and abs(p[0] - middle[0]) <= 3 and abs(p[1] - middle[1]) <= 3]
    return outline(drawing, solid=wood + blade)


def find_belt(drawing):
    data = drawing.load()
    for y in range(drawing.height // 3 if drawing.height < BIG else 36, drawing.height - 6):
        run = [x for x in range(1, drawing.width - 1)
               if data[x, y] == BLACK and data[x, y - 1] in (SHIRT, SKIN) and data[x, y + 1] in (SHIRT, BLACK)]
        if len(run) >= 6 and run[-1] - run[0] <= 13:
            return y, run[0], run[-1]
    return None


def strap_ends(drawing):
    belt = find_belt(drawing)
    if belt:
        y, left, right = belt
        return (left, y - 9), (right, y - 1)
    shirt = pixels(drawing, SHIRT)
    top = min((y for _, y in shirt), default=drawing.height)
    if top > drawing.height - 14:
        return None
    shoulders = [x for x, y in shirt if y <= top + 3]
    left = min(shoulders)
    return (left + 2, top), (max(max(shoulders), left + 8), top + 8)


def with_strap(drawing, ends=None):
    ends = ends or strap_ends(drawing)
    if ends is None:
        return drawing
    drawing = drawing.copy()
    data = drawing.load()
    for i, (x, y) in enumerate(line_points(*ends)):
        if not (0 <= x < drawing.width - 1 and 0 <= y < drawing.height):
            continue
        if i >= 5 and data[x, y] == BLACK and data[x + 1, y] == BLACK:
            break
        for spot in ((x, y), (x + 1, y)):
            if data[spot] == SHIRT:
                data[spot] = WOOD
    return drawing


def each_cell(sheet, size, change, first_row=0):
    result = sheet.copy()
    for row in range(first_row, sheet.height // size):
        for column in range(sheet.width // size):
            result.paste(change(cell(sheet, row, column, size), row, column), (column * size, row * size))
    return result


def draw_swings(sheet):
    """Returns the finished sheet and the plain axe of every frame."""
    axes = [cell(sheet, frame // 5, frame % 5, SWING) for frame in range(10)]
    # The last frame has no body of its own and shares the one before it.
    bodies = [cell(sheet, 4 + min(frame, 8) // 5, min(frame, 8) % 5, SWING) for frame in range(10)]
    outlined = [outline(axe, body) for axe, body in zip(axes, bodies)]
    # In the two blurred frames, only the axe at the end of the blur gets an outline.
    for blurred, end in ((6, 7), (8, 9)):
        outlined[blurred] = axes[blurred].copy()
        outlined[blurred].alpha_composite(outline(axes[end], bodies[blurred]))
    result = each_cell(sheet, SWING, lambda body, _row, _column: with_strap(body), first_row=4)
    for frame, axe in enumerate(outlined):
        result.paste(axe, (frame % 5 * SWING, frame // 5 * SWING))
    return result, axes, outlined


def draw_parts(axes, outlined):
    flat = with_handle(axes[0], (8, 22), (13, 22))
    parts = [
        outline(with_handle(axes[3], (9, 18), (12, 23))),
        outline(flat.transpose(Image.Transpose.FLIP_LEFT_RIGHT)),
        with_trail(outlined[7], (22, 34), (36, 26), (30, 15)),
        with_trail(outlined[4], (23, 33), (37, 19), (26, 4), mirrored=True),
        outline(flat),
        outline(axes[7]),
    ]
    sheet = Image.new("RGBA", (SWING * len(parts), SWING))
    for column, part in enumerate(parts):
        sheet.paste(part, (column * SWING, 0))
    return sheet


def strap_hero(drawing, row, column):
    return drawing if (row, column) in FACE_DOWN else with_strap(drawing, LYING.get((row, column)))


def main():
    swings, axes, outlined = draw_swings(load(ORIGINALS / "Swing_Animations.png"))
    swings.save(OUT / "swings.png")
    draw_parts(axes, outlined).save(OUT / "axe_parts.png")
    each_cell(load(ORIGINALS / "Player_Concept_3.png"), 32, strap_hero).save(OUT / "hero_strap.png")
    each_cell(load(HERO / "hero_moves.png"), 32, lambda drawing, row, column:
              drawing if (row, column) in KNOCKED_OUT else with_strap(drawing)).save(OUT / "hero_moves_strap.png")
    each_cell(load(HERO / "spinning_sweep.png"), 32, lambda drawing, _row, _column:
              with_strap(drawing)).save(OUT / "spinning_sweep_strap.png")
    each_cell(load(HERO / "parry.png"), 32, lambda drawing, _row, _column:
              with_strap(drawing)).save(OUT / "parry_strap.png")
    for name in ("axe_whirlwind", "falling_chop"):
        each_cell(load(OUT / "source" / f"{name}.png"), BIG, lambda drawing, _row, _column:
                  with_strap(outline_held_axe(drawing))).save(OUT / f"{name}.png")


if __name__ == "__main__":
    main()
