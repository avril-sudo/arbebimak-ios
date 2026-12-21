"""Render a 1024x1024 opaque app icon from a transparent chibi PNG.

Usage:
    python scripts/make_icon.py <chibi.png> <out.png> [art_height]

The icon keeps the loader palette: #0D0D0D background and a soft
#9E8CFF glow behind the character.
"""

import math
import sys

from PIL import Image

SIZE = 1024
BACKGROUND = (13, 13, 13)
ACCENT = (158, 140, 255)


def build_icon(source: str, out_path: str, art_height: int = 820, glow: float = 0.20) -> None:
    art = Image.open(source).convert("RGBA")
    bbox = art.getbbox()
    if bbox:
        art = art.crop(bbox)
    scale = art_height / art.height
    art = art.resize(
        (max(1, round(art.width * scale)), art_height), Image.LANCZOS
    )

    canvas = Image.new("RGB", (SIZE, SIZE), BACKGROUND)

    glow_layer = Image.new("RGB", (SIZE, SIZE), ACCENT)
    mask = Image.new("L", (64, 64), 0)
    pixels = mask.load()
    for y in range(64):
        for x in range(64):
            d = math.hypot((x - 32) / 64, (y - 30) / 64) / 0.62
            v = max(0.0, 1.0 - d)
            pixels[x, y] = int(255 * (v ** 2.2) * glow)
    mask = mask.resize((SIZE, SIZE), Image.BICUBIC)
    canvas = Image.composite(glow_layer, canvas, mask)

    x = (SIZE - art.width) // 2
    y = (SIZE - art.height) // 2 + 6
    canvas.paste(art, (x, y), art)
    canvas.save(out_path, "PNG")
    print(f"saved {out_path} ({canvas.width}x{canvas.height})")


if __name__ == "__main__":
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    height = int(sys.argv[3]) if len(sys.argv) > 3 else 820
    build_icon(sys.argv[1], sys.argv[2], height)
