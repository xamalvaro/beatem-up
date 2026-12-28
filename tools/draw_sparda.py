#!/usr/bin/env python3
"""Draws Sparda's Sword: every attack with the sword, the scythe and the whip, and the
sword on his back. Shapes are worked out pixel by pixel, so any angle stays sharp.

Writes to assets/sparda:
  blade_moves.png   128x128 cells, one row per move, with him in the drawing
  whip_moves.png    256x256 cells, the same for the whip
  on_back.png       96x96 cells: hanging on his back, and flat when he lies down
The game places FLOOR pixels of each cell below his feet. Needs Pillow.
"""
import math
import random

from PIL import Image, ImageDraw

from draw_dante import ASSETS, cell, dress, outlined

OUT = ASSETS / "sparda"
FLOOR = 20
BIG, HUGE, BACK = 128, 256, 96

PALE, PALE_SHADE = (226, 216, 176, 255), (172, 158, 116, 255)
BONE = (214, 204, 182, 255)
MEAT, MEAT_LIGHT = (62, 22, 26, 255), (118, 40, 36, 255)
IRON, GOLD = (88, 74, 74, 255), (206, 164, 66, 255)
GRIP, GRIP_SHADE = (140, 100, 72, 255), (104, 72, 54, 255)
GEM, GEM_LIGHT = (255, 58, 50, 255), (255, 190, 150, 255)
AXE_COLORS = ((188, 27, 27, 255), (94, 57, 17, 255))
TRAIL_WIDTH = 22
TRAIL_COLORS = ((.72, (255, 246, 226, 255)), (.5, (255, 150, 96, 245)), (.28, (236, 38, 48, 225)),
                (.12, (150, 12, 40, 180)), (0, (70, 4, 34, 110)))
SCALE = 1.2
# The middle of the two hands on the grip, along the sword.
HANDS = -6

# Points (along, across) of the real sword's outline: a long pale edge from below the
# pommel to the tip, dark flesh behind it, and a bone spine down the back.
EDGE_OUT = [(-14, 2.2), (-9, 4.2), (-4, 5.6), (2, 6.6), (12, 7.2), (20, 6.2), (28, 2.8), (33, -.6), (37.5, -4.2)]
EDGE_IN = [(-14, 2), (-9, 3.2), (-4, 3.9), (2, 3.4), (5, 4.4), (12, 4.8), (20, 3.8), (28, .6), (33, -1.8), (37.5, -4.2)]
SPINE = [(2, -1.2), (27, -1.2), (33, -3), (37.5, -4.6)]


def follow(points, along):
    if not points[0][0] <= along <= points[-1][0]:
        return None
    for (a, start), (b, end) in zip(points, points[1:]):
        if along <= b:
            return start + (end - start) * (along - a) / (b - a)


def hilt(u, v):
    if -12 <= u < -10:
        return IRON if abs(v) <= 1.6 else None
    if -10 <= u < 0:
        return (GRIP if int(u - v * .8) % 3 else GRIP_SHADE) if abs(v) <= 1.1 else None
    if 0 <= u < 4:
        if abs(v) <= 1.2:
            return GOLD
        if abs(abs(v) - (1.2 + (4 - u) * .9)) <= 1.1:
            return IRON
    if 0 <= u < 6 and 4.2 <= abs(v) <= 5.4 and u < 6 - (abs(v) - 4.2):
        return IRON
    return None


def sword(u, v):
    if (u - 9.5) ** 2 / 6.5 + (v - 1.7) ** 2 / 3.2 <= 1:
        return GEM_LIGHT if (u - 10.3) ** 2 + (v - 1.1) ** 2 < .8 else GEM
    if u < 4 and hilt(u, v):
        return hilt(u, v)
    outer, inner, spine = follow(EDGE_OUT, u), follow(EDGE_IN, u), follow(SPINE, u)
    if outer is not None and inner <= v <= outer + .35:
        return PALE if v > outer - 1.6 else PALE_SHADE
    if spine is not None and v <= inner:
        if u <= 28 and spine - 1.6 <= v < spine:
            return BONE if int(u) % 7 else PALE_SHADE
        if spine <= v:
            return MEAT_LIGHT if int(u * .7 + v * 1.7) % 4 == 0 else MEAT
    return None


def scythe(u, v):
    if (u - 30) ** 2 + v * v <= 5:
        return GEM
    if u < 4 and hilt(u, v):
        return hilt(u, v)
    if 4 <= u <= 30 and abs(v) <= 1.2:
        return BONE if v < -.4 else MEAT_LIGHT if int(u) % 3 == 0 else MEAT
    outer = (u - 8) ** 2 + (v - 1) ** 2
    if v > 0 and u > 9 and outer <= 26 ** 2 and (u - 2) ** 2 + v * v >= 25.5 ** 2:
        if outer > 23.7 ** 2:
            return PALE
        return PALE_SHADE if outer > 22.6 ** 2 or v > 14 else MEAT
    if v < 0 and (u - 24) ** 2 + v * v <= 100 and (u - 20) ** 2 + v * v >= 9.4 ** 2:
        return PALE_SHADE
    return None


def whip_grip(u, v):
    if (u - 6) ** 2 + v * v <= 4.4:
        return GEM_LIGHT if (u - 6.6) ** 2 + (v + .6) ** 2 < .8 else GEM
    return hilt(u, v)


def draw_weapon(canvas, shape, hand, angle, flip=False, scale=SCALE):
    """`angle` is where it points: 0 forward, 90 up. The edge is below, or above with `flip`."""
    turn = math.radians(angle)
    layer = Image.new("RGBA", canvas.size)
    data = layer.load()
    reach = int(60 * scale)
    for y in range(max(0, int(hand[1]) - reach), min(canvas.height, int(hand[1]) + reach)):
        for x in range(max(0, int(hand[0]) - reach), min(canvas.width, int(hand[0]) + reach)):
            dx, dy = (x - hand[0]) / scale, (hand[1] - y) / scale
            along = dx * math.cos(turn) + dy * math.sin(turn) + HANDS
            across = dx * math.sin(turn) - dy * math.cos(turn)
            color = shape(along, -across if flip else across)
            if color:
                data[x, y] = color
    canvas.alpha_composite(outlined(layer))


def tip_of(hand, angle, along=6):
    length = (along - HANDS) * SCALE
    return (hand[0] + length * math.cos(math.radians(angle)), hand[1] - length * math.sin(math.radians(angle)))


def curve(points):
    path = []
    for i in range(len(points) - 1):
        a, b, c, d = points[max(i - 1, 0)], points[i], points[i + 1], points[min(i + 2, len(points) - 1)]
        for step in range(24):
            t = step / 24
            path.append(tuple(.5 * (2 * q + (r - p) * t + (2 * p - 5 * q + 4 * r - s) * t * t + (3 * q - p - 3 * r + s) * t ** 3)
                              for p, q, r, s in zip(a, b, c, d)))
    return path + [points[-1]]


def draw_whip(canvas, points):
    """A cord of flesh set with bone blades, through the points."""
    layer = Image.new("RGBA", canvas.size)
    draw = ImageDraw.Draw(layer)
    path = curve(points)
    draw.line(path, fill=MEAT_LIGHT, width=2)
    since = 0.0
    for last, spot in zip(path, path[1:]):
        step = math.dist(last, spot) or 1.0
        since += step
        if since >= 5:
            since = 0.0
            blade(draw, spot, (spot[0] - last[0]) / step, (spot[1] - last[1]) / step, 2, 2, 3)
    step = math.dist(path[-6], path[-1]) or 1.0
    blade(draw, path[-1], (path[-1][0] - path[-6][0]) / step, (path[-1][1] - path[-6][1]) / step, 7, 0, 3)
    canvas.alpha_composite(outlined(layer))


def blade(draw, at, x, y, front, back, wide):
    draw.polygon([(at[0] + x * front, at[1] + y * front),
                  (at[0] - x * back - y * wide, at[1] - y * back + x * wide),
                  (at[0] - x * back + y * wide, at[1] - y * back - x * wide)], fill=PALE)


def draw_trail(canvas, hand, radius, start, end):
    """A crescent of light behind the blade, from one angle to where it is now.
    White-hot at the rim and near the blade, then red, then nearly black."""
    layer = Image.new("RGBA", canvas.size)
    data = layer.load()
    low, high = min(start, end), max(start, end)
    for y in range(canvas.height):
        for x in range(canvas.width):
            dx, dy = x - hand[0], hand[1] - y
            distance = math.hypot(dx, dy)
            if not radius - TRAIL_WIDTH < distance <= radius:
                continue
            angle = math.degrees(math.atan2(dy, dx))
            for turned in (angle, angle + 360, angle - 360):
                if low <= turned <= high:
                    share = abs(turned - start) / (high - low)
                    wide = TRAIL_WIDTH * share ** .7
                    if distance > radius - wide:
                        heat = share * (1 - (radius - distance) / wide)
                        data[x, y] = next(color for least, color in TRAIL_COLORS if heat >= least)
    canvas.alpha_composite(layer)


def bodies():
    """The hero's poses as Dante, each with the spot between his hands."""
    animations = ASSETS / "Don's sprite animation"
    sheets = {
        "swings.png": (animations / "Swing_Animations.png", 36), "hero_moves.png": (ASSETS / "hero/hero_moves.png", 32),
        "aim.png": (ASSETS / "hero/aim.png", 32), "falling_chop.png": (ASSETS / "axe/source/falling_chop.png", 64),
        "axe_whirlwind.png": (ASSETS / "axe/source/axe_whirlwind.png", 64),
    }

    def pose(sheet, row, column, hands):
        path, size = sheets[sheet]
        layers = [cell(Image.open(p).convert("RGBA"), row, column, size)
                  for p in (path, ASSETS / "armor/jacket" / sheet, ASSETS / "armor/pants" / sheet)]
        if size == 64:
            layers[0] = without_axe(layers[0])
        return dress(*layers), hands, 16 if size == 36 else size // 2

    poses = {
        "back": pose("swings.png", 4, 3, (11, 21)), "top": pose("swings.png", 4, 4, (7, 13)),
        "over": pose("swings.png", 5, 0, (9, 8)), "forward": pose("swings.png", 5, 2, (22, 20)),
        "low": pose("swings.png", 5, 3, (21, 21)), "down": pose("swings.png", 4, 2, (14, 22)),
        "lunge": pose("hero_moves.png", 1, 3, (28, 10)), "thrust": pose("aim.png", 0, 4, (24, 9)),
        "pull": pose("hero_moves.png", 3, 3, (22, 13)), "kneel": pose("falling_chop.png", 0, 3, (38, 50)),
    }
    for eighth, hands in enumerate(((41, 41), (42, 40), (33, 34), (22, 40), (21, 42), (22, 47), (32, 47), (43, 47))):
        poses[f"turn{eighth}"] = pose("axe_whirlwind.png", 0, eighth, hands)
    return poses


def without_axe(drawing):
    """Takes the axe, its streaks and its dust out, and keeps his gray shoes."""
    result = drawing.copy()
    data = result.load()
    for y in range(result.height):
        for x in range(result.width):
            if data[x, y] in AXE_COLORS or data[x, y] == (187, 187, 187, 255) and y < 59:
                data[x, y] = (0, 0, 0, 0)
    # What is left of the axe's outline is no longer joined to him.
    keep, stack = set(), [(32, 48)]
    while stack:
        x, y = stack.pop()
        if (x, y) in keep or not (0 <= x < 64 and 0 <= y < 64) or (data[x, y][3] == 0 and (x, y) != (32, 48)):
            continue
        keep.add((x, y))
        stack += [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]
    for y in range(64):
        for x in range(64):
            if (x, y) not in keep:
                data[x, y] = (0, 0, 0, 0)
    return result


class Frame:
    def __init__(self, pose, shape, angle, flip=False, trail=None, scale=SCALE, under=False, whip=None, extra=None):
        self.pose, self.shape, self.angle, self.flip, self.trail = pose, shape, angle, flip, trail
        self.scale, self.under, self.whip, self.extra = scale, under, whip, extra


def render(frame, poses, size):
    canvas = Image.new("RGBA", (size, size))
    body, hands, middle = poses[frame.pose]
    left, top = size // 2 - middle, size - FLOOR - body.height
    hand = (left + hands[0], top + hands[1])
    feet = (size // 2, size - FLOOR)
    if frame.trail:
        draw_trail(canvas, hand, *frame.trail)
    if frame.whip:
        # Points are measured from his feet, except the first one: the hilt.
        spots = [(feet[0] + x, feet[1] - y) for x, y in frame.whip]
        draw_whip(canvas, [tip_of(hand, frame.angle, 7)] + spots)
    if frame.under:
        draw_weapon(canvas, frame.shape, hand, frame.angle, frame.flip, frame.scale)
    canvas.alpha_composite(body, (left, top))
    if not frame.under:
        draw_weapon(canvas, frame.shape, hand, frame.angle, frame.flip, frame.scale)
    if frame.extra:
        frame.extra(canvas, feet)
    return canvas


def cracked_floor(height):
    def draw_on(canvas, feet):
        luck = random.Random(3)
        draw = ImageDraw.Draw(canvas)
        colors = ((255, 120, 50, 255), (150, 40, 50, 255), (90, 80, 110, 255))
        for i in range(8):
            x = feet[0] + 20 + i * 5
            tall = luck.randint(3, height)
            draw.polygon([(x, feet[1] + 1), (x + 5, feet[1] + 1), (x + 3, feet[1] - tall)], fill=luck.choice(colors))
    return draw_on


def ring(turned):
    """The blur of the spinning scythe: a flat circle around him that follows the blade."""
    def draw_on(canvas, feet):
        layer = Image.new("RGBA", canvas.size)
        draw = ImageDraw.Draw(layer)
        for i in range(10):
            box = (feet[0] - 62 + i, feet[1] - 36 + i // 2, feet[0] + 62 - i, feet[1] - 2 - i // 2)
            draw.arc(box, -turned, -turned + 230 - i * 20, fill=TRAIL_COLORS[min(i // 2, 4)][1])
        canvas.alpha_composite(layer)
    return draw_on


def blade_moves():
    r = 48
    return [
        # Sword 1: a wide cut from the shoulder.
        [Frame("over", sword, 160), Frame("over", sword, 125), Frame("forward", sword, 45, trail=(r, 140, 45)),
         Frame("forward", sword, 5, trail=(r, 125, 5)), Frame("low", sword, -14)],
        # Sword 2: back up the other way.
        [Frame("low", sword, -24, True), Frame("low", sword, 20, True, (r, -30, 20)),
         Frame("forward", sword, 62, True, (r, -25, 62)), Frame("over", sword, 105, True)],
        # Sword 3: straight down with both hands.
        [Frame("over", sword, 135), Frame("top", sword, 100), Frame("forward", sword, 20, trail=(r + 2, 130, 20)),
         Frame("low", sword, -22, trail=(r + 2, 110, -22)), Frame("low", sword, -12)],
        # Scythe 1: hooks from far away.
        [Frame("back", scythe, 168), Frame("over", scythe, 125), Frame("forward", scythe, 55, trail=(r + 4, 140, 55)),
         Frame("forward", scythe, 18, trail=(r + 4, 125, 18)), Frame("low", scythe, 10)],
        # Scythe 2: over his head and down behind him.
        [Frame("forward", scythe, 50, True), Frame("top", scythe, 92, True, (r + 4, 20, 92)),
         Frame("over", scythe, 128, True, (r + 4, 30, 128)), Frame("back", scythe, 160, True, (r + 4, 60, 160)),
         Frame("back", scythe, 165, True)],
        # Scythe 3: from low behind, up in front.
        [Frame("back", scythe, 172, True), Frame("low", scythe, 0, True, (r + 4, -30, 0)),
         Frame("forward", scythe, 45, True, (r + 4, -30, 45)), Frame("top", scythe, 86, True, (r + 4, -5, 86)),
         Frame("over", scythe, 105, True)],
        # Greatsword slam.
        [Frame("over", sword, 160, scale=1.3), Frame("over", sword, 118, scale=1.35), Frame("top", sword, 95, scale=1.4),
         Frame("kneel", sword, -8, trail=(56, 140, -8), scale=1.4, extra=cracked_floor(18)),
         Frame("kneel", sword, -8, scale=1.4, extra=cracked_floor(9)), Frame("kneel", sword, -8, scale=1.3),
         Frame("low", sword, -14)],
        # Spinning scythe: the wind-up, then one full turn.
        [Frame("turn7", scythe, -4, scale=1.1)] + [
            Frame(f"turn{i}", scythe, angle, i in (3, 4, 5), scale=scale, under=i in (1, 2, 3), extra=ring(i * 45))
            for i, (angle, scale) in enumerate(((2, 1.3), (30, 1.15), (90, .95), (150, 1.15), (178, 1.3), (190, 1.2), (262, .5), (-10, 1.2)))
        ] + [Frame("low", scythe, 0)],
        # Ready for the next swing, then lifted over the shoulder.
        [Frame("low", sword, 28), Frame("over", sword, 125), Frame("over", sword, 160)],
    ]


def whip_moves():
    straight = [(40, 26), (70, 22), (98, 25), (116, 21)]
    return [
        # The blade breaks into a whip, flies out, and catches.
        [Frame("over", whip_grip, 140, whip=[(-34, 40), (-46, 22), (-30, 8), (-14, 4)]),
         Frame("over", whip_grip, 100, whip=[(-24, 58), (-44, 48), (-52, 30)]),
         Frame("thrust", whip_grip, 14, whip=[(32, 38), (52, 32), (62, 20)]),
         Frame("thrust", whip_grip, 3, whip=[(36, 33), (62, 15), (90, 28), (114, 20)]),
         Frame("thrust", whip_grip, 0, whip=straight)],
        # A hard pull, and it is a sword again for the cut.
        [Frame("pull", whip_grip, 8, whip=[(30, 24), (52, 22), (70, 24)]),
         Frame("back", sword, 172), Frame("over", sword, 125), Frame("forward", sword, 40, trail=(50, 160, 40)),
         Frame("low", sword, -10, trail=(50, 120, -10)), Frame("low", sword, -14)],
        # Devil's leash: around everyone, and over his head.
        [Frame("over", whip_grip, 150, whip=[(-34, 40), (-50, 24), (-34, 8), (-12, 5)]),
         Frame("over", whip_grip, 95, whip=[(-20, 62), (8, 72), (34, 62), (50, 44)]),
         Frame("lunge", whip_grip, 4, whip=[(44, 34), (72, 44), (104, 34), (116, 20), (100, 8), (66, 6), (44, 16)]),
         Frame("pull", whip_grip, 40, whip=[(30, 44), (52, 50), (66, 40), (60, 26), (44, 28)]),
         Frame("top", whip_grip, 95, whip=[(4, 62), (-14, 74), (-40, 70), (-58, 52), (-50, 38)]),
         Frame("back", whip_grip, 170, whip=[(-38, 22), (-60, 18), (-80, 8), (-96, 4)]),
         Frame("back", sword, 172)],
    ]


def draw_sheet(rows, size, poses):
    sheet = Image.new("RGBA", (size * max(map(len, rows)), size * len(rows)))
    for row, frames in enumerate(rows):
        for column, frame in enumerate(frames):
            sheet.paste(render(frame, poses, size), (column * size, row * size))
    return sheet


def draw_on_back():
    sheet = Image.new("RGBA", (BACK * 2, BACK))
    for column, (hand, angle, flip) in enumerate((((55, 60), 236, False), ((38, 82), 0, True))):
        drawing = Image.new("RGBA", (BACK, BACK))
        draw_weapon(drawing, sword, hand, angle, flip, .92)
        sheet.paste(drawing, (column * BACK, 0))
    return sheet


def main():
    OUT.mkdir(exist_ok=True)
    poses = bodies()
    draw_sheet(blade_moves(), BIG, poses).save(OUT / "blade_moves.png")
    draw_sheet(whip_moves(), HUGE, poses).save(OUT / "whip_moves.png")
    draw_on_back().save(OUT / "on_back.png")


if __name__ == "__main__":
    main()
