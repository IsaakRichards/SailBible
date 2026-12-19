#!/usr/bin/env python3
"""Draws the SailBible launcher icon at the sizes Sailfish OS uses.

    pip install cairocffi && python3 tools/make_icons.py
"""
import math
import os

import cairocffi as cairo

SIZES = [86, 108, 128, 172, 256]
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def draw(ctx, s):
    c = s / 2
    # Deep blue disc.
    grad = cairo.LinearGradient(0, 0, 0, s)
    grad.add_color_stop_rgb(0, 0.16, 0.30, 0.52)
    grad.add_color_stop_rgb(1, 0.07, 0.14, 0.29)
    ctx.arc(c, c, s * 0.48, 0, 2 * math.pi)
    ctx.set_source(grad)
    ctx.fill()

    # Open book: two pages meeting at a spine.
    top, bottom = s * 0.30, s * 0.70
    left, right = s * 0.17, s * 0.83
    sag = s * 0.05
    for side in (-1, 1):
        outer = left if side < 0 else right
        ctx.move_to(c, top + sag)
        ctx.curve_to(c + side * s * 0.12, top - sag, outer - side * s * 0.08, top - sag, outer, top)
        ctx.line_to(outer, bottom)
        ctx.curve_to(outer - side * s * 0.08, bottom - sag * 1.6, c + side * s * 0.12, bottom - sag * 1.6, c, bottom + sag * 0.4)
        ctx.close_path()
        ctx.set_source_rgb(0.98, 0.96, 0.90)
        ctx.fill_preserve()
        ctx.set_source_rgba(0.55, 0.45, 0.30, 0.6)
        ctx.set_line_width(max(1.0, s * 0.008))
        ctx.stroke()
        # Lines of text.
        ctx.set_source_rgba(0.35, 0.35, 0.40, 0.55)
        ctx.set_line_width(max(1.0, s * 0.012))
        for i in range(5):
            y = top + s * 0.06 + i * s * 0.055
            a, b = c + side * s * 0.05, outer - side * s * 0.05
            ctx.move_to(min(a, b), y)
            ctx.line_to(max(a, b), y)
            ctx.stroke()

    # Gold ribbon from the spine.
    ctx.set_source_rgb(0.93, 0.72, 0.22)
    w = s * 0.05
    ctx.move_to(c - w / 2, top + sag)
    ctx.line_to(c + w / 2, top + sag)
    ctx.line_to(c + w / 2, s * 0.84)
    ctx.line_to(c, s * 0.80)
    ctx.line_to(c - w / 2, s * 0.84)
    ctx.close_path()
    ctx.fill()


def main():
    for s in SIZES:
        surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, s, s)
        ctx = cairo.Context(surface)
        draw(ctx, s)
        out = os.path.join(ROOT, "icons", "%dx%d" % (s, s))
        os.makedirs(out, exist_ok=True)
        surface.write_to_png(os.path.join(out, "harbour-sailbible.png"))
    print("icons written")


if __name__ == "__main__":
    main()
