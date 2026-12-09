#!/usr/bin/env python3
"""Compose the prologue comic pages from the Gemini panels.

    python3 art_requests/prologue/build_pages.py

Keeps the page frame, header and title card of the current pages, pastes each
panel image (cover-cropped around a focus line) into its bordered slot, then
letters the captions, panel numbers and sound effects so the text is crisp.
Writes assets/art/intro/page_1.png and page_2.png (1920x1080).
"""
import os

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
DROP = os.path.join(HERE, "drop_results_here")
INTRO = os.path.join(ROOT, "assets", "art", "intro")
# Frame-only copies of the original pages; created once so reruns start clean.
BASE = os.path.join(HERE, "base")
SERIF = "/System/Library/Fonts/Supplemental/Georgia Bold Italic.ttf"
DISPLAY = os.path.join(ROOT, "assets", "fonts", "Limelight-Regular.ttf")
INK = (26, 20, 35)
CREAM = (246, 236, 212)
RED = (190, 52, 48)

# Panel image, page, inner rect (x0, y0, x1, y1) inside the inked border,
# vertical focus 0..1 (where to centre the crop), number badge corner.
PANELS = [
    ("panel_1", 1, (57, 80, 1864, 531), 0.58, "left"),
    ("panel_2", 1, (57, 564, 941, 999), 0.45, "right"),
    ("panel_3", 1, (976, 563, 1864, 999), 0.40, "right"),
    ("panel_4", 2, (56, 80, 942, 563), 0.5, "right"),
    ("panel_5", 2, (976, 80, 1864, 563), 0.45, "right"),
]
CAPTIONS = {
    "panel_1": ("December at ELTE. Sipu slept clear through finals week.", "bottom-left"),
    "panel_2": ("Then a notice slid under the door:\nhand it in before Christmas, or no winter break.", "top-left"),
    "panel_4": ("Bag in hand, he blasted\ninto the snowstorm.", "top-left"),
    "panel_5": ("But the subjects came alive to stop him.\nData Structures was first in line.", "top-left"),
}
BURSTS = {
    "panel_3": ("OH, CRUMBS!", (0.76, 0.84), 40, -5),
    "panel_4": ("BLAM!", (0.17, 0.50), 44, -12),
}


def cover(image: Image.Image, size: tuple, focus: float) -> Image.Image:
    width, height = size
    scale = max(width / image.width, height / image.height)
    resized = image.resize((round(image.width * scale), round(image.height * scale)), Image.LANCZOS)
    left = (resized.width - width) // 2
    top = round((resized.height - height) * focus)
    top = max(0, min(resized.height - height, top))
    return resized.crop((left, top, left + width, top + height))


def caption(draw: ImageDraw.ImageDraw, rect: tuple, text: str, where: str) -> None:
    font = ImageFont.truetype(SERIF, 30)
    box = draw.multiline_textbbox((0, 0), text, font=font, spacing=8)
    width, height = box[2] - box[0] + 44, box[3] - box[1] + 30
    x0, y0, x1, y1 = rect
    x = x0 + 18
    y = y0 + 18 if where.startswith("top") else y1 - height - 22
    draw.rectangle((x + 6, y + 6, x + width + 6, y + height + 6), fill=(26, 20, 35, 90))
    draw.rectangle((x, y, x + width, y + height), fill=CREAM, outline=INK, width=4)
    draw.multiline_text((x + 22, y + 13 - box[1]), text, font=font, fill=INK, spacing=8)


def badge(draw: ImageDraw.ImageDraw, rect: tuple, number: int, corner: str) -> None:
    x0, y0, x1, _ = rect
    cx = x0 + 34 if corner == "left" else x1 - 34
    cy = y0 + 34
    draw.ellipse((cx - 19, cy - 19, cx + 19, cy + 19), fill=INK, outline=CREAM, width=3)
    font = ImageFont.truetype(SERIF, 24)
    draw.text((cx, cy), str(number), font=font, fill=CREAM, anchor="mm")


def burst(page: Image.Image, rect: tuple, text: str, where: tuple, size: int, tilt: float) -> None:
    import math
    font = ImageFont.truetype(DISPLAY, size)
    probe = ImageDraw.Draw(page).textbbox((0, 0), text, font=font)
    tw, th = probe[2] - probe[0], probe[3] - probe[1]
    rx, ry = tw * 0.72 + 40, th * 1.25 + 34
    layer = Image.new("RGBA", (int(rx * 2 + 40), int(ry * 2 + 40)), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    cx, cy = layer.width / 2, layer.height / 2
    points = []
    for i in range(28):
        angle = math.tau * i / 28
        reach = 1.0 if i % 2 == 0 else 0.80 + 0.06 * ((i * 7) % 3)
        points.append((cx + math.cos(angle) * rx * reach, cy + math.sin(angle) * ry * reach))
    draw.polygon([(x + 6, y + 6) for x, y in points], fill=(26, 20, 35, 110))
    draw.polygon(points, fill=CREAM, outline=INK, width=5)
    draw.text((cx, cy), text, font=font, fill=RED, anchor="mm", stroke_width=2, stroke_fill=INK)
    layer = layer.rotate(tilt, resample=Image.BICUBIC, expand=True)
    x0, y0, x1, y1 = rect
    px = int(x0 + (x1 - x0) * where[0] - layer.width / 2)
    py = int(y0 + (y1 - y0) * where[1] - layer.height / 2)
    px = max(x0 + 4, min(x1 - layer.width - 4, px))
    py = max(y0 + 4, min(y1 - layer.height - 4, py))
    page.alpha_composite(layer, (px, py))


def main() -> None:
    os.makedirs(BASE, exist_ok=True)
    pages = {}
    for number in (1, 2):
        base = os.path.join(BASE, f"page_{number}.png")
        if not os.path.exists(base):
            Image.open(os.path.join(INTRO, f"page_{number}.png")).save(base)
        pages[number] = Image.open(base).convert("RGBA")
    for index, (name, number, rect, focus, corner) in enumerate(PANELS, start=1):
        source = next((os.path.join(DROP, f) for f in sorted(os.listdir(DROP))
                       if os.path.splitext(f)[0] == name), None)
        if source is None:
            print(f"skip {name}: no image in drop_results_here/")
            continue
        art = cover(Image.open(source).convert("RGBA"), (rect[2] - rect[0], rect[3] - rect[1]), focus)
        page = pages[number]
        page.alpha_composite(art, (rect[0], rect[1]))
        if name in BURSTS:
            burst(page, rect, *BURSTS[name])
        draw = ImageDraw.Draw(page)
        if name in CAPTIONS:
            caption(draw, rect, *CAPTIONS[name])
        badge(draw, rect, index, corner)
    for number, page in pages.items():
        out = os.path.join(INTRO, f"page_{number}.png")
        page.convert("RGB").save(out, optimize=True)
        print("wrote", out)


if __name__ == "__main__":
    main()
