#!/usr/bin/env python3
"""Draws the pizza trader's room visit: him with his cart, the demon who delivers the giant
pizza, and the hero in both scenes that end with Sparda's Sword.

Writes to assets/trader, all in 128x128 cells that go FLOOR pixels below the ground:
  hero.png   the hero, then Dante, one drawing after the other
  cast.png   rows: the trader, his cart, the demon, and the swords in the air
Run it again after changing the hero's sheets, draw_dante.py or draw_sparda.py. Needs Pillow.
"""
from PIL import Image, ImageDraw

from draw_dante import ASSETS, BLACK, GREY, SHIRT, SKIN, cell, dress, outlined
from draw_sparda import BIG, FLOOR, bodies, draw_weapon, hilt, sword

OUT = ASSETS / "trader"
MIDDLE, GROUND = BIG // 2, BIG - FLOOR
HERO = 32
RUST, STEEL, STEEL_LIGHT = (140, 82, 48, 255), (124, 118, 116, 255), (168, 150, 140, 255)
AXE_HANDLE = (94, 57, 17, 255)
RED_EYE = (255, 40, 40, 255)
WOOL, WOOL_DARK, BEARD = (150, 62, 46, 255), (110, 42, 34, 255), (168, 164, 158, 255)
COAT, COAT_DARK = (98, 92, 60, 255), (70, 64, 44, 255)
CRUST, CHEESE, PEPPERONI = (196, 122, 52, 255), (255, 204, 84, 255), (206, 48, 40, 255)
CARD, CARD_DARK, LABEL = (206, 164, 108, 255), (160, 116, 70, 255), (200, 44, 44, 255)
DEVIL, UNIFORM, CAP = (196, 52, 48, 255), (236, 176, 52, 255), (60, 120, 70, 255)
RED, RED_DARK = (210, 44, 52, 255), (150, 26, 40, 255)
SLICE = (".cccccc.", "cyyyyyyc", ".yryyyy.", ".yyyyry.", "..yyyy..", "..yryy..", "...yy...", "...yy...")


def rusty_sword(along, across):
    """The Force Edge: the same hilt, with a plain blade eaten by rust."""
    if along < 4 and hilt(along, across):
        return hilt(along, across)
    if 2 <= along <= 28:
        wide = 2.2 if along < 23 else 2.2 * (28.5 - along) / 5.5
        if abs(across) <= wide:
            if (int(along * 3) + int(across * 5)) % 7 == 0:
                return RUST
            return STEEL if across < 0 else STEEL_LIGHT
    return None


class Source:
    """The hero's drawings, with the layers that turn him into Dante."""

    def __init__(self):
        body = "Player_Concept_3.png"
        paths = {"body": (ASSETS / "Don's sprite animation" / body, body), "new": (ASSETS / "hero/hero_moves.png", "hero_moves.png"),
                 "aim": (ASSETS / "hero/aim.png", "aim.png")}
        self.sheets = {name: [Image.open(p).convert("RGBA") for p in (path, ASSETS / "armor/jacket" / layer, ASSETS / "armor/pants" / layer)]
                       for name, (path, layer) in paths.items()}

    def hero(self, sheet, row, column):
        return cell(self.sheets[sheet][0], row, column)

    def dante(self, sheet, row, column):
        return dress(*(cell(layer, row, column) for layer in self.sheets[sheet]))


def recolored(image, colors):
    result = image.copy()
    data = result.load()
    for y in range(result.height):
        for x in range(result.width):
            data[x, y] = colors.get(data[x, y], data[x, y])
    return result


def mirrored(image):
    return image.transpose(Image.Transpose.FLIP_LEFT_RIGHT)


def canvas():
    return Image.new("RGBA", (BIG, BIG))


def stand(onto, image, x=0, up=0, middle=None):
    """Puts a drawing on the ground, `x` from the middle of the cell."""
    middle = image.width // 2 if middle is None else middle
    onto.alpha_composite(image, (MIDDLE + x - middle, GROUND + up - image.height))
    return onto


def slice_of_pizza(bitten=False):
    colors = {"c": CRUST, "y": CHEESE, "r": PEPPERONI}
    image = Image.new("RGBA", (10, 10))
    for y, row in enumerate(SLICE):
        for x, letter in enumerate(row):
            if letter in colors and not (bitten and (y > 4 or x < 2 and y > 2)):
                image.putpixel((x + 1, y + 1), colors[letter])
    return outlined(image)


def with_red_eyes(image, x=15, y=5):
    result = image.copy()
    result.putpixel((x, y), RED_EYE)
    result.putpixel((x + 1, y), RED_EYE)
    return result


def hero_scene():
    source = Source()
    holding = source.hero("body", 7, 1)
    frames = []

    def add(body, pizza=None, bitten=False, weapon=None, behind=True, middle=HERO // 2):
        image = canvas()
        if weapon and behind:
            weapon(image)
        stand(image, body, middle=middle)
        if weapon and not behind:
            weapon(image)
        if pizza:
            image.alpha_composite(slice_of_pizza(bitten), (MIDDLE - middle + pizza[0], GROUND - body.height + pizza[1]))
        frames.append(image)

    def blade(shape, x, up, angle, scale, flip=False):
        return lambda image: draw_weapon(image, shape, (MIDDLE + x, GROUND - up), angle, flip, scale)

    def in_the_floor(shape, x, up, scale):
        def draw(image):
            layer = canvas()
            draw_weapon(layer, shape, (MIDDLE + x, GROUND - up), 270, False, scale)
            image.alpha_composite(layer.crop((0, 0, BIG, GROUND)))
        return draw

    # 0-4: takes the slice, eats, and something is wrong with the pizza.
    add(holding, (18, 9))
    add(holding, (17, 4))
    add(holding, (17, 5), True)
    add(with_red_eyes(holding), (17, 5), True)
    add(with_red_eyes(holding))
    # 5-7: the rusty sword in the floor, over his head, and what it becomes.
    add(with_red_eyes(holding), weapon=in_the_floor(rusty_sword, 7, 20, 1.1), behind=False)
    raised = source.hero("aim", 0, 8)
    add(raised, weapon=blade(rusty_sword, 2, 30, 88, 1.15))
    add(raised, weapon=blade(sword, 2, 30, 88, 1.25))
    # 8-11: his clothes burn away from the feet up.
    after, hands, middle = bodies()["low"]
    swings = Image.open(ASSETS / "Don's sprite animation/Swing_Animations.png").convert("RGBA")
    before = recolored(cell(swings, 5, 3, after.width), {AXE_HANDLE: SHIRT})
    in_hands = (hands[0] - middle, after.height - hands[1])
    for burned in (0, 11, 21, after.height):
        body = before.copy()
        body.paste(after.crop((0, after.height - burned, after.width, after.height)), (0, after.height - burned))
        add(body, weapon=blade(sword, *in_hands, 60, 1.25), middle=middle)
    # 12-14: Dante, the sword on his shoulder, and the last of the slice.
    dante = source.dante("body", 7, 1)
    shoulder = blade(sword, -4, 20, 148, 1.25, True)
    add(dante, (18, 5), weapon=shoulder)
    add(dante, (17, 5), True, weapon=shoulder)
    add(dante, weapon=shoulder)
    # 15: opens the box.
    add(source.hero("body", 0, 7))
    # 16-19: run through. He faces the box, so the point comes out of his back.
    for column in (1, 2):
        def through(image):
            draw_weapon(image, lambda u, v: sword(u, v) if u > 20 else None, (MIDDLE + 24, GROUND - 17), 180, False, 1.25)
        add(source.hero("new", 5, column), weapon=through)
        draw_weapon(frames[-1], lambda u, v: sword(u, v) if u < 12 else None, (MIDDLE + 24, GROUND - 17), 180, False, 1.25)
    add(source.hero("new", 6, 1), weapon=blade(sword, 6, 24, 205, 1.2))
    add(source.hero("new", 6, 3), weapon=in_the_floor(sword, 0, 34, 1.2))
    # 20: back up, as Dante. 21: the slice is gone and nothing happened.
    add(after, weapon=blade(sword, *in_hands, 74, 1.35), middle=middle)
    add(holding)
    return [frames]


def trader(source):
    image = recolored(source.hero("body", 7, 1), {SHIRT: COAT, GREY: (86, 64, 52, 255)})
    draw = ImageDraw.Draw(image)
    draw.polygon([(9, 16), (20, 16), (22, 27), (8, 27)], fill=COAT)
    draw.line([(8, 28), (22, 28)], fill=BLACK)
    draw.line([(8, 17), (7, 28)], fill=BLACK)
    draw.line([(20, 17), (23, 28)], fill=BLACK)
    for fold in ([(15, 17), (15, 27)], [(11, 20), (11, 26)], [(18, 18), (19, 26)]):
        draw.line(fold, fill=COAT_DARK)
    draw.rectangle((11, 22, 12, 24), fill=(150, 120, 70, 255))
    draw.rectangle((9, 17, 20, 17), fill=(120, 84, 48, 255))
    draw.rectangle((12, 1, 17, 3), fill=WOOL)
    draw.rectangle((12, 3, 17, 3), fill=WOOL_DARK)
    draw.point([(14, 0), (15, 0)], fill=WOOL)
    draw.point([(x, 6) for x in range(12, 18)] + [(12, 5)] + [(x, 7) for x in range(13, 17)] + [(14, 8), (15, 8), (16, 8), (15, 9)], fill=BEARD)
    draw.point((16, 4), fill=BLACK)
    return mirrored(outlined(image))


def laughing(image):
    """Head and shoulders up, and his mouth open."""
    result = Image.new("RGBA", (image.width, image.height + 1))
    result.alpha_composite(image, (0, 1))
    top = image.crop((0, 0, image.width, 15))
    result.paste((0, 0, 0, 0), (0, 0, image.width, 15))
    result.alpha_composite(top)
    result.paste(image.crop((0, 14, image.width, 15)), (0, 15))
    ImageDraw.Draw(result).rectangle((15, 7, 16, 8), fill=(60, 12, 16, 255))
    return result


def horned_shadow(image):
    """What he really is, on the wall behind him."""
    shape = image.split()[3].resize((image.width * 2, image.height * 2 + 4), Image.Resampling.NEAREST)
    result = canvas()
    dark = (12, 4, 18, 205)
    shade = Image.new("RGBA", shape.size, dark)
    shade.putalpha(shape.point(lambda a: 205 if a else 0))
    top = GROUND - 10 - shape.height
    result.paste(shade, (MIDDLE - 32, top))
    draw = ImageDraw.Draw(result)
    for side in (-1, 1):
        draw.polygon([(MIDDLE + side * 4, top + 5), (MIDDLE + side * 12, top - 2), (MIDDLE + side * 13, top - 12),
                      (MIDDLE + side * 7, top - 3), (MIDDLE, top + 2)], fill=dark)
    draw.rectangle((MIDDLE - 6, top + 10, MIDDLE - 4, top + 11), fill=RED_EYE)
    draw.rectangle((MIDDLE - 1, top + 10, MIDDLE + 1, top + 11), fill=RED_EYE)
    return result


def cart(is_full):
    image = Image.new("RGBA", (36, 44))
    draw = ImageDraw.Draw(image)
    metal, metal_dark = (150, 156, 170, 255), (96, 100, 116, 255)
    if is_full:
        # The hero's things on top: the jacket, and an axe that sticks out.
        draw.line([(12, 22), (20, 3)], fill=(94, 57, 17, 255), width=2)
        draw.polygon([(18, 2), (25, 4), (24, 10), (17, 7)], fill=(188, 27, 27, 255))
        draw.line([(25, 4), (24, 10)], fill=GREY)
    draw.polygon([(4, 22), (29, 22), (26, 34), (8, 34)], outline=metal, fill=(52, 56, 72, 255))
    for x in range(7, 28, 4):
        draw.line([(x, 23), (x + (1 if x < 16 else -1), 33)], fill=metal_dark)
    for y in (26, 30):
        draw.line([(6, y), (28, y)], fill=metal_dark)
    for line in ([(29, 22), (33, 20)], [(8, 34), (9, 39)], [(26, 34), (25, 39)], [(8, 38), (26, 38)]):
        draw.line(line, fill=metal)
    for x in (9, 25):
        draw.ellipse((x - 1, 40, x + 2, 43), fill=(40, 40, 48, 255))
    draw.ellipse((7, 15, 16, 23), fill=(70, 86, 78, 255))
    draw.ellipse((15, 17, 24, 24), fill=(120, 96, 64, 255))
    draw.rectangle((21, 15, 26, 21), fill=(70, 90, 140, 255))
    draw.line([(10, 15), (12, 13)], fill=(50, 62, 56, 255))
    if is_full:
        draw.rectangle((8, 14, 18, 21), fill=(196, 154, 84, 255))
        draw.line([(8, 17), (18, 17)], fill=(236, 232, 96, 255))
    return outlined(image)


def demon(source, row, column):
    body = recolored(source.hero("body", row, column), {SKIN: DEVIL, SHIRT: UNIFORM})
    image = Image.new("RGBA", (HERO, 38))
    image.alpha_composite(body, (0, 6))
    data = image.load()
    top = image.getbbox()[1]
    row_below = [x for x in range(HERO) if data[x, top + 1][3]]
    left, right = min(row_below), max(row_below)
    draw = ImageDraw.Draw(image)
    draw.rectangle((left, top, right, top + 2), fill=CAP)
    draw.line([(right, top + 3), (right + 3, top + 3)], fill=(40, 86, 52, 255))
    horn = (240, 226, 196, 255)
    draw.line([(left, top), (left - 2, top - 2), (left - 2, top - 4)], fill=horn)
    draw.line([(right - 1, top - 1), (right + 1, top - 3), (right + 1, top - 5)], fill=horn)
    return outlined(image)


def pizza_box(is_open):
    image = Image.new("RGBA", (34, 24))
    draw = ImageDraw.Draw(image)
    draw.rectangle((2, 17, 31, 21), fill=CARD)
    draw.line([(2, 21), (31, 21)], fill=CARD_DARK)
    draw.rectangle((12, 18, 19, 20), fill=LABEL)
    if is_open:
        # The lid is up on his side, and what is inside lights it.
        draw.polygon([(2, 16), (0, 3), (5, 1), (8, 16)], fill=CARD_DARK)
        draw.polygon([(6, 16), (30, 16), (27, 13), (8, 13)], fill=(255, 226, 130, 255))
    return outlined(image)


def scooter():
    image = Image.new("RGBA", (46, 30))
    draw = ImageDraw.Draw(image)
    rubber, chrome = (34, 34, 42, 255), (170, 170, 184, 255)
    for x in (8, 37):
        draw.ellipse((x - 5, 19, x + 5, 29), fill=rubber)
        draw.ellipse((x - 2, 22, x + 2, 26), fill=chrome)
    draw.polygon([(3, 14), (17, 12), (20, 20), (32, 20), (35, 6), (38, 6), (40, 20), (34, 24), (12, 24), (4, 20)], fill=RED)
    draw.line([(20, 22), (33, 22)], fill=RED_DARK)
    draw.rectangle((6, 10, 18, 12), fill=(54, 40, 40, 255))
    draw.line([(35, 6), (33, 2)], fill=chrome)
    draw.line([(33, 2), (30, 3)], fill=rubber)
    draw.rectangle((38, 8, 40, 11), fill=(255, 232, 150, 255))
    draw.polygon([(33, 17), (42, 17), (43, 20), (33, 20)], fill=RED_DARK)
    return outlined(image)


def rider(source, with_box):
    image = Image.new("RGBA", (60, 50))
    image.alpha_composite(scooter(), (7, 20))
    image.alpha_composite(demon(source, 0, 7).crop((0, 0, 32, 24)), (6, 6))
    draw = ImageDraw.Draw(image)
    draw.line([(20, 30), (29, 33)], fill=UNIFORM, width=4)
    draw.line([(29, 33), (29, 40)], fill=UNIFORM, width=3)
    draw.rectangle((28, 40, 33, 42), fill=GREY)
    if with_box:
        image.alpha_composite(pizza_box(False).crop((0, 15, 34, 24)), (2, 22))
    return image


def the_bill():
    image = Image.new("RGBA", (12, 20))
    draw = ImageDraw.Draw(image)
    draw.rectangle((1, 1, 10, 18), fill=(244, 240, 226, 255), outline=BLACK)
    for y in range(4, 16, 3):
        draw.line([(3, y), (8, y)], fill=(120, 110, 110, 255))
    return image


def cast():
    source = Source()
    man = trader(source)
    offering, pulling = stand(canvas(), man), canvas()
    offering.alpha_composite(slice_of_pizza(), (MIDDLE - 18, GROUND - 24))
    draw_weapon(pulling, rusty_sword, (MIDDLE - 8, GROUND - 18), 125, False, 1.15)
    stand(pulling, man)
    breathing = Image.new("RGBA", man.size)
    breathing.alpha_composite(man.crop((0, 0, HERO, 16)), (0, 1))
    breathing.alpha_composite(man.crop((0, 17, HERO, HERO)), (0, 17))

    # The demon looks right, at the hero. He is taller than the hero's cells.
    waiting, handing = demon(source, 0, 0), demon(source, 0, 7)
    closed, opened, billing = canvas(), canvas(), canvas()
    for image, is_open in ((closed, False), (opened, True)):
        stand(image, handing)
        image.alpha_composite(pizza_box(is_open), (MIDDLE + 8, GROUND - 34))
    stand(billing, handing)
    billing.alpha_composite(the_bill(), (MIDDLE + 13, GROUND - 26))

    flying = []
    for eighth in range(8):
        image = canvas()
        draw_weapon(image, rusty_sword, (MIDDLE, MIDDLE), eighth * 45, False, 1.1)
        flying.append(image)
    return [
        [stand(canvas(), man), stand(canvas(), breathing), offering, stand(canvas(), laughing(man)), pulling, horned_shadow(man)],
        [stand(canvas(), cart(False)), stand(canvas(), cart(True))],
        [stand(canvas(), waiting), closed, opened, stand(canvas(), handing), billing,
         stand(canvas(), rider(source, True)), stand(canvas(), scooter())],
        flying,
    ]


def save(rows, name):
    sheet = Image.new("RGBA", (BIG * max(map(len, rows)), BIG * len(rows)))
    for y, row in enumerate(rows):
        for x, image in enumerate(row):
            sheet.paste(image, (x * BIG, y * BIG))
    sheet.save(OUT / name)


def main():
    OUT.mkdir(exist_ok=True)
    save(hero_scene(), "hero.png")
    save(cast(), "cast.png")


if __name__ == "__main__":
    main()
