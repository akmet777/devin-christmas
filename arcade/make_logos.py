#!/usr/bin/env python3
"""Build the three logo options in arcade/logo_options/ from the game's own art."""
import math, os, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "arcade", "logo_options")
INK = (26, 20, 35); CREAM = (246, 236, 212); GOLD = (255, 217, 122); RED = (178, 44, 46)
NAVY = (24, 32, 66); S = 1024


def cutout_sipu() -> Image.Image:
    sheet = Image.open(os.path.join(ROOT, "assets/art/hero/concept.png")).convert("RGB")
    crop = sheet.crop((20, 100, 380, 560))  # front view: beanie to backpack
    marker = (255, 0, 255)
    work = crop.copy()
    for seed in [(1, 1), (crop.width - 2, 1), (1, crop.height - 2), (crop.width - 2, crop.height - 2)]:
        ImageDraw.floodfill(work, seed, marker, thresh=60)
    alpha = Image.eval(ImageChops.difference(work, Image.new("RGB", work.size, marker)).convert("L"),
                       lambda v: 255 if v > 30 else 0)
    alpha = alpha.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.7))
    sprite = crop.convert("RGBA"); sprite.putalpha(alpha)
    bbox = alpha.getbbox()
    return sprite.crop(bbox)


def sticker(sprite: Image.Image, cream: int, ink: int) -> Image.Image:
    pad = cream + ink + 4
    base = Image.new("RGBA", (sprite.width + pad * 2, sprite.height + pad * 2), (0, 0, 0, 0))
    base.alpha_composite(sprite, (pad, pad))
    a = base.getchannel("A")
    outer = a.filter(ImageFilter.MaxFilter(2 * (cream + ink) + 1)).filter(ImageFilter.GaussianBlur(1))
    inner = a.filter(ImageFilter.MaxFilter(2 * cream + 1)).filter(ImageFilter.GaussianBlur(1))
    out = Image.new("RGBA", base.size, INK + (0,)); out.putalpha(outer)
    cr = Image.new("RGBA", base.size, CREAM + (0,)); cr.putalpha(inner)
    out.alpha_composite(cr); out.alpha_composite(base)
    return out


def fit(img: Image.Image, height: int) -> Image.Image:
    return img.resize((round(img.width * height / img.height), height), Image.LANCZOS)


def radial(size, inner, outer) -> Image.Image:
    img = Image.new("RGB", (size, size))
    px = img.load(); c = size / 2
    for y in range(size):
        for x in range(size):
            t = min(1.0, math.hypot(x - c, y - c) / (size * 0.72))
            px[x, y] = tuple(round(inner[i] + (outer[i] - inner[i]) * t) for i in range(3))
    return img.convert("RGBA")


def snow(img, count, seed, color=(255, 255, 255)):
    rng = random.Random(seed); d = ImageDraw.Draw(img)
    for _ in range(count):
        x, y, r = rng.uniform(0, S), rng.uniform(0, S), rng.uniform(2, 7)
        d.ellipse((x - r, y - r, x + r, y + r), fill=color + (rng.randint(90, 220),))


def grain(img, seed=3, amount=10):
    rng = random.Random(seed); noise = Image.new("L", img.size)
    noise.putdata([128 + rng.randint(-amount, amount) for _ in range(img.width * img.height)])
    return Image.composite(img, img, noise) if False else Image.blend(img, Image.merge("RGBA", [noise, noise, noise, Image.new("L", img.size, 255)]), 0.06)


def popout(img, s, pos, circle):
    """Paste sprite so it pokes out above the circle's centre line and is clipped by it below."""
    cx, cy, r = circle
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0)); layer.alpha_composite(s, pos)
    mask = Image.new("L", img.size, 0); md = ImageDraw.Draw(mask)
    md.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255); md.rectangle((0, 0, img.width, cy), fill=255)
    img.alpha_composite(Image.composite(layer, Image.new("RGBA", img.size, (0, 0, 0, 0)), mask))


def option_a(head):  # Night badge
    img = radial(S, (52, 66, 120), NAVY); snow(img, 140, 1)
    d = ImageDraw.Draw(img)
    for r, w, col in [(430, 26, GOLD), (402, 8, INK), (390, 0, RED)]:
        d.ellipse((S/2 - r, S/2 - r, S/2 + r, S/2 + r), outline=INK if w else None, width=w + 6 if w else 0, fill=col if not w else None)
        if w: d.ellipse((S/2 - r + 3, S/2 - r + 3, S/2 + r - 3, S/2 + r - 3), outline=col, width=w)
    rays = Image.new("RGBA", (S, S), (0, 0, 0, 0)); rd = ImageDraw.Draw(rays)
    for i in range(24):
        a0, a1 = math.tau * i / 24, math.tau * (i + 0.5) / 24
        rd.polygon([(S/2, S/2), (S/2 + math.cos(a0) * 600, S/2 + math.sin(a0) * 600), (S/2 + math.cos(a1) * 600, S/2 + math.sin(a1) * 600)], fill=(255, 217, 122, 38))
    mask = Image.new("L", (S, S), 0); ImageDraw.Draw(mask).ellipse((S/2 - 388, S/2 - 388, S/2 + 388, S/2 + 388), fill=255)
    img.paste(rays, (0, 0), ImageChops.multiply(rays.getchannel("A"), mask))
    d.ellipse((S/2 - 392, S/2 - 392, S/2 + 392, S/2 + 392), outline=INK, width=8)
    s = fit(sticker(head, 10, 9), 820); popout(img, s, ((S - s.width) // 2, 70), (S / 2, S / 2, 388))
    return grain(img)


def option_b(head):  # Vintage sunburst
    img = Image.new("RGBA", (S, S), CREAM + (255,)); d = ImageDraw.Draw(img)
    for i in range(32):
        a0, a1 = math.tau * i / 32, math.tau * (i + 0.5) / 32
        d.polygon([(S/2, S*0.56), (S/2 + math.cos(a0) * 900, S*0.56 + math.sin(a0) * 900), (S/2 + math.cos(a1) * 900, S*0.56 + math.sin(a1) * 900)], fill=(244, 196, 104, 255))
    d.ellipse((S/2 - 330, S*0.56 - 330, S/2 + 330, S*0.56 + 330), fill=RED, outline=INK, width=14)
    d.rectangle((0, 0, S - 1, S - 1), outline=INK, width=36); d.rectangle((44, 44, S - 45, S - 45), outline=RED, width=8)
    d.ellipse((S/2 - 336, S*0.56 - 336, S/2 + 336, S*0.56 + 336), outline=INK, width=14)
    s = fit(sticker(head, 12, 10), 860); popout(img, s, ((S - s.width) // 2, 40), (S / 2, S * 0.56, 330))
    return grain(img)


def option_c(head):  # Title lockup (has lettering: a logo, not the app icon)
    img = radial(S, (150, 40, 44), (70, 18, 26)); snow(img, 90, 7, CREAM)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((26, 26, S - 27, S - 27), 70, outline=GOLD, width=10)
    d.rounded_rectangle((48, 48, S - 49, S - 49), 54, outline=(255, 217, 122, 120), width=3)
    s = fit(sticker(head, 9, 8), 600); img.alpha_composite(s, ((S - s.width) // 2, 60))
    logo = Image.open(os.path.join(ROOT, "assets/art/ui/title_logo.png")).convert("RGBA")
    logo = logo.resize((860, round(logo.height * 860 / logo.width)), Image.LANCZOS)
    img.alpha_composite(logo, ((S - logo.width) // 2, S - logo.height - 60))
    return grain(img)


def main():
    os.makedirs(OUT, exist_ok=True)
    head = cutout_sipu()
    for name, build in [("A_night_badge", option_a), ("B_vintage_sunburst", option_b), ("C_title_lockup", option_c)]:
        art = build(head).convert("RGB")
        art.save(os.path.join(OUT, name + ".png"), optimize=True)
        print("wrote", name)


if __name__ == "__main__":
    main()
