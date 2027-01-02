#!/usr/bin/env python3
"""Draws the rooms of the Old Gym: the showers, the juice bar and the Doc's office.

Same pictures as draw_rooms.py makes: closed, and below that with everything
open. The places of the pieces are also in scripts/combat/room.gd.
"""
import random

from PIL import Image

from draw_rooms import (BRASS, CEILING, HEIGHT, INK, OUT, STEEL, STEEL_DARK, WALL_BOTTOM, WIDTH,
                        WOOD, WOOD_DARK, WOOD_LIGHT, Room, cupboard, drawers)
from draw_street import FONT

RED, RED_LIGHT, CREAM = (186, 48, 54), (236, 110, 100), (236, 226, 200)
SICK = (120, 255, 130)
FONT.setdefault("J", "001001001101111")
FONT.setdefault("V", "101101101101010")
TILE, GROUT = (150, 184, 186), (112, 146, 156)


def tiles(room, x, w, top=CEILING + 1, colour=TILE, grout=GROUT):
    room.box(x, top, w, WALL_BOTTOM - 2 - top, colour)
    for y in range(top + 5, WALL_BOTTOM - 2, 6):
        room.box(x, y, w, 1, grout)
    for at in range(x + 5, x + w, 6):
        room.box(at, top, 1, WALL_BOTTOM - 2 - top, grout)


def towel(room, x, y, colour, tall=14):
    room.frame(x, y, 9, tall, colour)
    room.box(x, y + tall - 4, 9, 1, CREAM)
    room.box(x + 4, y + 1, 1, tall - 6, tuple(c * 3 // 4 for c in colour))


def showers(is_open):
    room = Room((104, 132, 138), (92, 118, 126), (70, 100, 112), (200, 220, 216), ((98, 122, 134), (82, 104, 120)), 51)
    tiles(room, -16, WIDTH)
    room.street_door(14)
    # His old locker row.
    for i, x in enumerate((46, 62)):
        room.frame(x, WALL_BOTTOM - 40, 13, 40, (72, 104, 122))
        room.box(x, WALL_BOTTOM - 40, 1, 40, (116, 150, 164))
        for y in (87, 90, 93):
            room.box(x + 3, y, 7, 1, (40, 62, 80))
        room.box(x + 10, 106, 1, 4, BRASS)
    cupboard(room, 79, 16, 40, (150, 62, 58), (98, 40, 48), (214, 110, 98), is_open)
    room.text(82, 77, "KO", CREAM)
    # Three shower stalls. One still runs.
    for i, x in enumerate((112, 140, 168)):
        room.frame(x, 68, 26, 56, (58, 86, 102))
        for y in range(74, 122, 6):
            room.box(x, y, 26, 1, (46, 70, 88))
        room.box(x + 11, 70, 2, 6, STEEL)
        room.box(x + 8, 76, 8, 2, STEEL)
        room.box(x + 12, 98, 3, 3, BRASS)
        if i == 1:
            for _ in range(46):
                room.box(x + random.randint(5, 19), random.randint(79, 120), 1, 3, (170, 220, 246))
            room.box(x + 2, 121, 22, 2, (150, 206, 236), True)
        elif i == 0:  # a curtain, half closed
            for at in range(x, x + 15):
                room.box(at, 72, 1, 48, (200 - at % 4 * 14, 190 - at % 4 * 14, 160 - at % 4 * 12))
        room.box(x, 71, 26, 1, STEEL)
    room.light(153, 104, 52, (0.5, 0.85, 1.0), 0.7)
    room.sign(139, 54, "SHOWERS", (120, 230, 255))
    # Sinks and a broken mirror.
    room.frame(206, 76, 44, 22, (96, 122, 150))
    for i in range(10):
        room.box(212 + i, 94 - i, 3, 1, (150, 176, 200))
    for dx, dy in ((0, 0), (4, -4), (8, -7), (-4, 4), (5, 5), (10, 8), (-7, -3)):
        room.box(232 + dx, 87 + dy, 3, 1, (226, 240, 248))
    for x in (209, 232):
        room.frame(x, 106, 15, 5, (226, 232, 238))
        room.box(x + 6, 111, 3, 13, (190, 200, 212))
        room.box(x + 6, 101, 2, 5, STEEL)
    room.frame(214, 114, 32, 10, INK if is_open else (190, 196, 206))
    if is_open:
        room.frame(210, 114, 4, 10, (150, 158, 176))
        room.box(222, 119, 6, 4, (96, 150, 214))
    else:
        room.box(229, 115, 1, 8, STEEL_DARK)
        room.box(226, 118, 1, 2, INK)
        room.box(232, 118, 1, 2, INK)
    # A basket of towels, and two that hang.
    for x, colour in ((262, RED), (275, (70, 104, 190)), (288, CREAM)):
        towel(room, x, 72, colour)
    room.box(258, 71, 44, 1, STEEL)
    room.frame(286, 113, 21, 13, (210, 176, 112))
    for x in range(288, 306, 3):
        room.box(x, 115, 1, 10, (156, 120, 80))
    if is_open:
        room.box(287, 113, 19, 2, INK)
        room.box(280, 125, 6, 2, CREAM)
        room.box(308, 124, 6, 3, RED)
    else:
        room.box(288, 109, 8, 4, CREAM)
        room.box(295, 108, 9, 5, RED)
    room.lamp(70)
    room.lamp(228)
    room.lamp(288)
    return room


def juice(is_open):
    room = Room((118, 142, 84), (104, 128, 76), (84, 78, 62), (236, 206, 130), ((138, 116, 84), (120, 98, 76)), 62, (34, 36, 40))
    room.street_door(14)
    # Tubs of powder, stacked.
    for i, (x, y) in enumerate(((46, 115), (58, 115), (52, 105))):
        room.frame(x, y, 10, 9, ((52, 54, 74), (150, 62, 58), (52, 54, 74))[i])
        room.box(x, y + 3, 10, 3, CREAM)
        if not (is_open and i == 2):
            room.box(x - 1, y - 2, 12, 2, (226, 226, 232))
    if is_open:
        room.box(53, 105, 8, 2, INK)
        room.box(68, 124, 12, 2, (226, 226, 232))
    room.frame(46, 66, 24, 26, CREAM)  # a poster: an arm
    room.box(48, 68, 20, 22, (226, 140, 70))
    room.box(51, 80, 12, 5, (226, 180, 140))
    room.box(54, 76, 6, 5, (226, 180, 140))
    room.box(60, 71, 4, 11, (226, 180, 140))
    # The bar, with blenders and fruit.
    room.frame(92, 72, 84, 32, (58, 48, 50))
    for y in (82, 92, 102):
        room.goods(94, 80, y, 0.85, "bottles")
        room.box(92, y, 84, 1, WOOD_LIGHT)
    room.light(134, 86, 66, (1.0, 0.8, 0.4), 0.8)
    room.counter(84, 100, (226, 132, 62), (176, 92, 50), (246, 232, 200), 17)
    for x, juice_colour in ((96, (226, 80, 80)), (110, (120, 210, 100)), (124, (250, 190, 70))):
        room.frame(x, 95, 6, 8, juice_colour)
        room.box(x, 95, 6, 2, (220, 236, 244))
        room.frame(x, 103, 6, 3, STEEL_DARK)
    for x, colour in ((140, (250, 170, 60)), (144, (250, 170, 60)), (142, (226, 70, 60)), (148, (120, 200, 90))):
        room.box(x, 103, 4, 4, colour)
    room.box(138, 106, 16, 2, WOOD_DARK)
    drawers(room, 158, 112, is_open, (226, 132, 62), (176, 92, 50), (250, 190, 120))
    room.sign(116, 56, "JUICE", (255, 206, 84))
    for x in (92, 112, 132, 190):
        room.box(x, 115, 9, 1, INK)
        room.box(x, 116, 9, 2, (72, 150, 92))
        room.box(x + 4, 118, 1, 9, STEEL)
        room.box(x + 2, 127, 5, 1, STEEL_DARK)
    # The menu. The Doc's vitamins are on it.
    room.frame(196, 66, 46, 30, (36, 48, 44))
    room.text(200, 69, "TODAY", (255, 206, 84))
    for y, w in ((78, 26), (82, 22)):
        room.box(200, y, w, 1, (226, 226, 210))
        room.box(233, y, 6, 1, (255, 206, 84))
    room.text(200, 87, "VITAMINS", SICK, True)
    # A cold drinks fridge.
    room.frame(278, 80, 26, 44, (206, 214, 226))
    room.box(281, 84, 18, 36, (120, 170, 200), True)
    for y in (93, 102, 111, 119):
        room.goods(281, 18, y, 0.8, "bottles")
        room.box(281, y, 18, 1, (216, 236, 244))
    if is_open:
        room.frame(273, 82, 5, 40, (150, 176, 206))
    else:
        room.box(300, 96, 1, 9, INK)
    room.light(290, 100, 46, (0.6, 0.85, 1.0), 0.8)
    room.lamp(72)
    room.lamp(230)
    return room


def office(is_open):
    room = Room((74, 92, 84), (64, 80, 76), (70, 54, 50), (176, 130, 84), ((104, 82, 70), (88, 68, 62)), 73, (26, 30, 36))
    room.street_door(14)
    # Filing cabinet.
    room.frame(46, 88, 20, 36, STEEL_DARK)
    for i, y in enumerate((89, 101, 113)):
        room.box(47, y, 18, 10, STEEL)
        room.box(53, y + 3, 6, 2, INK)
    if is_open:
        room.box(47, 101, 18, 4, INK)
        room.frame(44, 104, 24, 9, STEEL)
        room.box(53, 107, 6, 2, INK)
        for x in (48, 53, 58):
            room.box(x, 99, 4, 5, CREAM)
    # Photos of his fighters. Most are crossed out.
    for i in range(8):
        x, y = 78 + i % 4 * 15, 62 + i // 4 * 17
        room.frame(x, y, 11, 13, (210, 196, 160))
        room.box(x + 4, y + 2, 4, 4, (226, 180, 140))
        room.box(x + 4, y + 1, 4, 2, (62, 44, 42) if i != 2 else (236, 200, 90))
        room.box(x + 3, y + 7, 6, 5, (70, 104, 190) if i == 2 else RED if i % 2 else (72, 70, 82))
        if i != 5:
            for d in range(9):
                room.box(x + 1 + d, y + 2 + d, 1, 1, (255, 60, 60))
                room.box(x + 9 - d, y + 2 + d, 1, 1, (255, 60, 60))
    room.light(106, 78, 40, (1.0, 0.8, 0.5), 0.6)
    # The desk, a lamp and the vials.
    room.counter(78, 66, WOOD, WOOD_DARK, WOOD_LIGHT, 16)
    drawers(room, 122, 113, is_open)
    room.box(86, 100, 1, 8, BRASS)
    room.box(83, 97, 8, 3, (90, 220, 150), True)
    room.box(98, 106, 12, 2, CREAM)
    for x in (114, 118, 122):
        room.box(x, 103, 2, 5, SICK, True)
        room.box(x, 102, 2, 1, CREAM)
    # The bed he examined them on.
    room.frame(160, 108, 44, 5, (206, 214, 222))
    room.box(160, 105, 10, 3, CREAM)
    for x in (163, 198):
        room.box(x, 113, 2, 13, STEEL)
    room.box(178, 109, 3, 4, WOOD_DARK)
    room.box(190, 109, 3, 4, WOOD_DARK)
    room.box(208, 76, 1, 50, STEEL)  # a drip
    room.box(204, 126, 9, 1, STEEL_DARK)
    room.frame(205, 78, 6, 10, SICK)
    room.frame(166, 66, 26, 28, CREAM)  # eye chart
    for i, w in enumerate((1, 3, 5, 7)):
        for j in range(w):
            room.box(179 - w * 3 // 2 + j * 3, 70 + i * 6, 2, 3 if i < 2 else 2, INK)
    room.light(208, 84, 40, (0.2, 1.0, 0.4), 0.8)
    # The locked fridge with his vitamins.
    room.frame(276, 82, 27, 42, (190, 200, 206))
    room.box(279, 86, 19, 24, (26, 56, 44), True)
    for y in (93, 101, 109):
        room.box(279, y, 19, 1, STEEL)
        for x in range(281, 297, 4):
            if random.random() < 0.75:
                room.box(x, y - 4, 2, 4, SICK, True)
    if is_open:
        room.frame(271, 84, 5, 38, (150, 160, 170))
    else:
        room.frame(286, 113, 7, 6, BRASS)
        room.box(289, 115, 1, 2, INK)
    room.light(289, 98, 62, (0.2, 1.0, 0.4), 1.0)
    room.sign(277, 57, "VITAMINS", SICK)
    room.lamp(112)
    room.lamp(190)
    return room


def main():
    for room in (showers, juice, office):
        both = Image.new("RGB", (WIDTH, HEIGHT * 2))
        for i, is_open in enumerate((False, True)):
            both.paste(room(is_open).lit_picture(), (0, HEIGHT * i))
        both.save(OUT / f"{room.__name__}.png")


if __name__ == "__main__":
    main()
