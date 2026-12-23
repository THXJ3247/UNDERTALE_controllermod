# -*- coding: utf-8 -*-
"""Generate pixel-art gamepad button icons (14x14) as GML data scripts.

Outputs:
  build/gen/utgp_icon_matrix.gml   -> utgp_icon_matrix(style, idx)
  build/gen/utgp_pal_color.gml     -> utgp_pal_color(style, ci)
  build/gen/icons_preview.png      -> contact sheet for visual inspection
"""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
GEN = os.path.join(ROOT, "build", "gen")
os.makedirs(GEN, exist_ok=True)

W = H = 14

# ----------------------------------------------------------------------------
# palettes: style 1..5, index 0..15 -> (r,g,b) ; index 0 = dark outline
# ----------------------------------------------------------------------------
PALETTES = {
    1: {0:(20,20,24), 1:(255,255,255), 2:(235,235,235), 3:(99,184,59), 4:(224,80,80),
        5:(63,140,230), 6:(240,196,47), 7:(58,58,68), 8:(38,38,46), 9:(208,208,214),
        10:(140,142,150), 11:(70,72,80), 12:(255,255,255), 13:(255,255,255),
        14:(255,255,255), 15:(0,0,0)},
    2: {0:(18,18,24), 1:(255,255,255), 2:(230,230,235), 3:(77,182,255), 4:(255,90,90),
        5:(255,138,196), 6:(98,221,148), 7:(43,43,53), 8:(30,30,38), 9:(208,208,216),
        10:(143,143,160), 11:(70,70,84), 12:(255,255,255), 13:(255,255,255),
        14:(255,255,255), 15:(0,0,0)},
    3: {0:(12,12,12), 1:(255,255,255), 2:(235,235,235), 3:(255,90,90), 4:(255,90,90),
        5:(255,90,90), 6:(255,90,90), 7:(46,46,51), 8:(36,36,41), 9:(216,216,224),
        10:(150,150,160), 11:(80,80,90), 12:(255,255,255), 13:(255,255,255),
        14:(255,255,255), 15:(0,0,0)},
    4: {0:(8,12,18), 1:(232,240,248), 2:(210,220,232), 3:(61,143,232), 4:(224,80,80),
        5:(63,140,230), 6:(240,196,47), 7:(38,43,51), 8:(30,34,41), 9:(200,210,222),
        10:(136,150,166), 11:(66,78,94), 12:(232,240,248), 13:(255,255,255),
        14:(255,255,255), 15:(0,0,0)},
    5: {0:(24,26,32), 1:(255,255,255), 2:(232,232,232), 3:(123,127,138), 4:(123,127,138),
        5:(123,127,138), 6:(123,127,138), 7:(73,77,87), 8:(86,90,100), 9:(214,214,220),
        10:(150,152,160), 11:(84,88,98), 12:(255,255,255), 13:(255,255,255),
        14:(255,255,255), 15:(0,0,0)},
}

CHARS = "0123456789abcdef"

FONT5 = {
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    "L": ["#....", "#....", "#....", "#....", "#....", "#....", "#####"],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    "1": ["..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###."],
    "2": [".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####"],
    "3": ["####.", "....#", "....#", ".###.", "....#", "....#", "####."],
    "4": ["#..#.", "#..#.", "#..#.", "#####", "...#.", "...#.", "...#."],
}

FONT3 = {
    "L": ["#..", "#..", "#..", "#..", "###"],
    "R": ["##.", "#.#", "##.", "#.#", "#.#"],
    "B": ["##.", "#.#", "##.", "#.#", "##."],
    "T": ["###", ".#.", ".#.", ".#.", ".#."],
    "Z": ["###", "..#", ".#.", "#..", "###"],
    "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["##.", "..#", ".#.", "#..", "###"],
    "3": ["###", "..#", ".#.", "..#", "###"],
    "4": ["#.#", "#.#", "###", "..#", "..#"],
}


class Canvas:
    def __init__(self):
        self.px = [["."] * W for _ in range(H)]

    def put(self, x, y, c):
        if 0 <= x < W and 0 <= y < H:
            self.px[y][x] = CHARS[c]

    def get(self, x, y):
        if 0 <= x < W and 0 <= y < H:
            return self.px[y][x]
        return "."

    def circle(self, cx, cy, r_in, r_out, c):
        for y in range(H):
            for x in range(W):
                d = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
                if r_in <= d <= r_out:
                    self.put(x, y, c)

    def disc(self, cx, cy, r, c):
        for y in range(H):
            for x in range(W):
                d = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
                if d <= r:
                    self.put(x, y, c)

    def rect(self, x1, y1, x2, y2, c, fill=True):
        for y in range(y1, y2 + 1):
            for x in range(x1, x2 + 1):
                if fill or x == x1 or x == x2 or y == y1 or y == y2:
                    self.put(x, y, c)

    def glyph(self, font, text, x, y, c):
        cur = x
        for ch in text:
            g = font.get(ch)
            if g:
                for r, row in enumerate(g):
                    for q, v in enumerate(row):
                        if v == "#":
                            self.put(cur + q, y + r, c)
            cur += len(g[0]) + 1 if g else 3

    def glyph_w(self, font, text):
        w = 0
        for ch in text:
            g = font.get(ch)
            w += (len(g[0]) + 1) if g else 3
        return max(0, w - 1)

    def rows(self):
        return "|".join("".join(r) for r in self.px)


def center_text(cv, font, text, y, c):
    w = cv.glyph_w(font, text)
    x = (W - w) // 2
    cv.glyph(font, text, x, y, c)


def pt_in_tri(px, py, a, b, c):
    def sign(p1, p2, p3):
        return (p1[0] - p3[0]) * (p2[1] - p3[1]) - (p2[0] - p3[0]) * (p1[1] - p3[1])
    d1 = sign((px, py), a, b)
    d2 = sign((px, py), b, c)
    d3 = sign((px, py), c, a)
    neg = (d1 < 0) or (d2 < 0) or (d3 < 0)
    pos = (d1 > 0) or (d2 > 0) or (d3 > 0)
    return not (neg and pos)


def shrink_tri(a, b, c, k):
    cx = (a[0] + b[0] + c[0]) / 3.0
    cy = (a[1] + b[1] + c[1]) / 3.0
    return tuple((cx + (p[0] - cx) * k, cy + (p[1] - cy) * k) for p in (a, b, c))


def draw_tri_arrow(cv, direction, outline_c, fill_c):
    # base triangle pointing up in a 14x14 box
    a = (6.5, 2.6)
    b = (2.2, 10.4)
    c = (10.8, 10.4)
    inner = shrink_tri(a, b, c, 0.58)
    for y in range(H):
        for x in range(W):
            px = (x + 0.5, y + 0.5)
            if pt_in_tri(px[0], px[1], a, b, c):
                if pt_in_tri(px[0], px[1], *inner):
                    tx, ty = x, y
                    if direction == "down":
                        ty = H - 1 - y
                    elif direction == "left":
                        tx, ty = y, H - 1 - x
                    elif direction == "right":
                        tx, ty = H - 1 - y, x
                    cv.put(tx, ty, fill_c)
                else:
                    tx, ty = x, y
                    if direction == "down":
                        ty = H - 1 - y
                    elif direction == "left":
                        tx, ty = y, H - 1 - x
                    elif direction == "right":
                        tx, ty = H - 1 - y, x
                    cv.put(tx, ty, outline_c)


def face_button(style, idx):
    cv = Canvas()
    cv.disc(6.5, 6.5, 6.9, 0)        # outline
    cv.disc(6.5, 6.5, 5.8, 8 if style >= 2 else 3)  # placeholder, fixed below
    # redo cleanly
    cv = Canvas()
    cv.disc(6.5, 6.5, 6.9, 0)
    if style == 1:
        fill = [3, 4, 5, 6][idx]
        cv.disc(6.5, 6.5, 5.8, fill)
        center_text(cv, FONT5, "ABXY"[idx], 3, 1)
    elif style == 2:
        cv.disc(6.5, 6.5, 5.8, 8)
        gx = [3, 4, 5, 6][idx]
        if idx == 0:        # cross
            for t in range(0, 7):
                for ox in (0, 1):
                    for oy in (0, 1):
                        cv.put(4 + t + ox, 4 + t + oy, gx)
                        cv.put(10 - t - ox, 4 + t + oy, gx)
            # trim corners outside circle a bit
        elif idx == 1:      # circle ring
            cv.circle(6.5, 6.5, 2.0, 3.7, gx)
        elif idx == 2:      # square ring
            for y in range(3, 11):
                for x in range(3, 11):
                    if x <= 4 or x >= 9 or y <= 4 or y >= 9:
                        cv.put(x, y, gx)
        else:               # triangle ring
            a, b, c = (6.5, 2.8), (2.8, 10.6), (10.2, 10.6)
            inn = shrink_tri(a, b, c, 0.50)
            for y in range(H):
                for x in range(W):
                    px = (x + 0.5, y + 0.5)
                    if pt_in_tri(px[0], px[1], a, b, c) and not pt_in_tri(px[0], px[1], *inn):
                        cv.put(x, y, gx)
    elif style == 3:
        cv.disc(6.5, 6.5, 5.8, 8)
        center_text(cv, FONT5, ["B", "A", "Y", "X"][idx], 3, 1)
    elif style == 4:
        cv.disc(6.5, 6.5, 5.8, 8)
        center_text(cv, FONT5, "ABXY"[idx], 3, 1)
    else:
        cv.disc(6.5, 6.5, 5.8, 8)
        center_text(cv, FONT5, ["1", "2", "3", "4"][idx], 3, 1)
    return cv


SHOULDER_LABELS = {
    1: ["LB", "LT", "RB", "RT"],
    2: ["L1", "L2", "R1", "R2"],
    3: ["L", "ZL", "R", "ZR"],
    4: ["L1", "L2", "R1", "R2"],
    5: ["L1", "L2", "R1", "R2"],
}


def pill_base():
    cv = Canvas()
    # rounded rectangle outline x1..12, y3..10
    for y in range(3, 11):
        for x in range(1, 13):
            corner = (x == 1 or x == 12) and (y == 3 or y == 10)
            if corner:
                continue
            if x == 1 or x == 12 or y == 3 or y == 10:
                cv.put(x, y, 0)
            else:
                cv.put(x, y, 7)
    # soften corners
    for (x, y) in ((2, 3), (2, 10), (11, 3), (11, 10)):
        cv.put(x, y, 7)
    for (x, y) in ((1, 4), (1, 9), (12, 4), (12, 9)):
        cv.put(x, y, 7)
    # outline on rounded corners
    cv.put(1, 3, 0); cv.put(12, 3, 0); cv.put(1, 10, 0); cv.put(12, 10, 0)
    for (x, y) in ((1, 4), (2, 3), (1, 9), (2, 10), (12, 4), (11, 3), (12, 9), (11, 10)):
        cv.put(x, y, 0)
    for (x, y) in ((2, 4), (2, 9), (11, 4), (11, 9)):
        cv.put(x, y, 7)
    return cv


def shoulder_button(style, idx):
    cv = pill_base()
    label = SHOULDER_LABELS[style][idx]
    if len(label) == 1:
        center_text(cv, FONT3, label, 5, 1)
    else:
        center_text(cv, FONT3, label, 4, 1)
    return cv


def stick_button(idx):
    cv = Canvas()
    cv.disc(6.5, 6.5, 6.9, 0)
    cv.disc(6.5, 6.5, 5.8, 7)
    center_text(cv, FONT5, "LR"[idx], 3, 1)
    return cv


def sys_button(style, idx):
    # idx 0 = select/back/view, idx 1 = start/menu/options
    cv = Canvas()
    if style == 3:
        cv.disc(6.5, 6.5, 6.9, 0)
        cv.disc(6.5, 6.5, 5.8, 8)
        if idx == 0:
            cv.rect(3, 6, 10, 7, 1)
        else:
            cv.rect(3, 6, 10, 7, 1)
            cv.rect(6, 3, 7, 10, 1)
        return cv
    cv = pill_base()
    if idx == 0:
        # two little windows
        cv.rect(2, 4, 5, 9, 9, fill=False)
        cv.rect(8, 4, 11, 9, 9, fill=False)
    else:
        for y in (4, 6, 8):
            cv.rect(3, y, 10, y, 9)
    return cv


def build_icon(style, idx):
    if idx < 4:
        return face_button(style, idx)
    if idx < 8:
        return shoulder_button(style, idx - 4)
    if idx == 8:
        return sys_button(style, 0)
    if idx == 9:
        return sys_button(style, 1)
    if idx == 10:
        return stick_button(0)
    if idx == 11:
        return stick_button(1)
    cv = Canvas()
    dirs = ["up", "down", "left", "right"]
    draw_tri_arrow(cv, dirs[idx - 12], 0, 9)
    return cv


def main():
    lines = []
    lines.append('var st = argument0;')
    lines.append('var ix = argument1;')
    lines.append('switch (st * 100 + ix)')
    lines.append('{')
    sheet = []
    for style in range(1, 6):
        for idx in range(16):
            cv = build_icon(style, idx)
            lines.append('    case %d:' % (style * 100 + idx))
            lines.append('        return "%s";' % cv.rows())
            sheet.append((style, idx, cv))
    lines.append('}')
    lines.append('return "";')
    with open(os.path.join(GEN, "utgp_icon_matrix.gml"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines) + "\n")

    # palette script
    pl = []
    pl.append('var st = argument0;')
    pl.append('var ci = argument1;')
    pl.append('switch (st * 16 + ci)')
    pl.append('{')
    for style in range(1, 6):
        for ci in range(16):
            r, g, b = PALETTES[style][ci]
            pl.append('    case %d: return make_color_rgb(%d, %d, %d);' % (style * 16 + ci, r, g, b))
    pl.append('}')
    pl.append('return c_white;')
    with open(os.path.join(GEN, "utgp_pal_color.gml"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(pl) + "\n")

    # preview PNG
    try:
        from PIL import Image, ImageDraw
        scale = 6
        pad = 4
        gw = 16 * (W + pad) + pad
        gh = 5 * (H + pad) + pad
        im = Image.new("RGB", (gw * scale, gh * scale), (60, 60, 70))
        dr = ImageDraw.Draw(im)
        for style, idx, cv in sheet:
            ox = pad + idx * (W + pad)
            oy = pad + (style - 1) * (H + pad)
            for y in range(H):
                for x in range(W):
                    c = cv.get(x, y)
                    if c == ".":
                        continue
                    ci = CHARS.index(c)
                    col = PALETTES[style][ci]
                    dr.rectangle([(ox + x) * scale, (oy + y) * scale,
                                  (ox + x + 1) * scale - 1, (oy + y + 1) * scale - 1], fill=col)
        out = os.path.join(GEN, "icons_preview.png")
        im.save(out)
        print("preview", out)
    except Exception as e:
        print("preview skipped", e)
    print("generated icons ok")


if __name__ == "__main__":
    main()
