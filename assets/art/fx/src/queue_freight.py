from ctypes import CDLL, c_char_p, c_double, c_int, c_size_t, c_void_p, string_at
from math import cos, pi, sin
from pathlib import Path
import json
import sys

from PIL import Image, ImageDraw


INK = "#28232b"
CREAM = "#fff0cc"
GOLD = "#f6bc64"
RED = "#c7483f"
NAVY = "#324d69"
PINK = "#ff5fa8"
ROOT = Path(__file__).resolve().parents[1]


def api(dll, name, result, *args):
    fn = getattr(dll, name)
    fn.restype, fn.argtypes = result, args
    return fn


rsvg = CDLL("librsvg-2.so.2")
cairo = CDLL("libcairo.so.2")
gobject = CDLL("libgobject-2.0.so.0")
new_svg = api(rsvg, "rsvg_handle_new_from_data", c_void_p, c_char_p, c_size_t, c_void_p)
draw_svg = api(rsvg, "rsvg_handle_render_cairo", c_int, c_void_p, c_void_p)
unref = api(gobject, "g_object_unref", None, c_void_p)
surface = api(cairo, "cairo_image_surface_create", c_void_p, c_int, c_int, c_int)
context = api(cairo, "cairo_create", c_void_p, c_void_p)
scale = api(cairo, "cairo_scale", None, c_void_p, c_double, c_double)
flush = api(cairo, "cairo_surface_flush", None, c_void_p)
pixels = api(cairo, "cairo_image_surface_get_data", c_void_p, c_void_p)
destroy = api(cairo, "cairo_destroy", None, c_void_p)
free = api(cairo, "cairo_surface_destroy", None, c_void_p)


def render(width, height, art, ss=3):
    svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
           f'viewBox="0 0 {width} {height}" stroke-linecap="round" stroke-linejoin="round">'
           f'{art}</svg>').encode()
    handle = new_svg(svg, len(svg), None)
    if not handle:
        raise ValueError("Invalid SVG artwork")
    w, h = width * ss, height * ss
    image = surface(0, w, h)
    cr = context(image)
    scale(cr, ss, ss)
    ok = draw_svg(handle, cr)
    flush(image)
    rgba = Image.frombytes("RGBa", (w, h), string_at(pixels(image), w*h*4), "raw", "BGRa")
    destroy(cr)
    free(image)
    unref(handle)
    if not ok:
        raise ValueError("Failed to render SVG artwork")
    return rgba.convert("RGBA").resize((width, height), Image.Resampling.LANCZOS)


def path(d, fill="none", stroke=INK, width=2.7):
    return f'<path d="{d}" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>'


def ellipse(x, y, rx, ry, fill=INK, stroke="none", width=2.7):
    return (f'<ellipse cx="{x:.3f}" cy="{y:.3f}" rx="{rx:.3f}" ry="{ry:.3f}" '
            f'fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>')


def group(art, transform="", alpha=1):
    return f'<g transform="{transform}" opacity="{alpha:.3f}">{art}</g>'


def star(x, y, s, color):
    return group(path("M0 -1 Q.17 -.2 .78 0 Q.13 .17 0 1 Q-.15 .14 -.8 0 Q-.16 -.2 0 -1Z",
                      color, "none"), f"translate({x} {y}) scale({s})")


def ease(x):
    x = min(1, max(0, x))
    return x*x*(3-2*x)


def shoe(x, y, angle, back):
    color = "#bcb192" if back else CREAM
    return group(path("M-3-5 Q-12-7-16-2 C-21 4-14 7-4 6 Q6 6 7 1 L6-5Z", color)
                 + path("M-14 1 Q-11-2-7-1", "none", "#fff6db", 1.5),
                 f"translate({x} {y}) rotate({angle})")


def limb(d, back=False):
    return path(d, "none", INK, 7) + path(d, "none", "#63554d" if back else "#58414a", 2)


def glove(x, y, angle, back=False):
    color = "#c7b897" if back else CREAM
    return group(path("M7-5 L5 6 Q2 8-1 5 C-9 8-14 0-10-4 Q-9-6-5-5 Q-5-10-1-9 Q3-9 4-5Z", color)
                 + path("M-7-2 Q-5-3-3-1 M-6 1 Q-4 0-2 2", "none", "#826d5c", 1.25),
                 f"translate({x} {y}) rotate({angle})")


def porter_body(blink, charge):
    art = path("M31 32 L76 29 87 38 83 91 Q79 96 73 96 L31 101Z", "#813433")
    art += path("M26 29 Q42 26 53 29 L75 28 Q79 30 78 35 L75 91 Q75 96 70 97 L24 102 Q18 102 19 96 L22 37 Q22 31 26 29Z", RED)
    art += path("M25 91 Q45 94 72 87 L72 95 24 100Z", "#a43935", "none")
    art += path("M25 38 L27 33 72 32 M81 41 L78 86", "none", "#db7560", 1.4)
    art += path("M31 43 Q48 39 66 43 L65 79 Q48 84 28 78Z", "#ead7a9", INK, 2)
    art += path("M31 46 L62 44 M29 75 Q47 79 63 76", "none", "#a27c52", 1)
    for x in (36, 52):
        art += ellipse(x, 56, 5.5, max(0.8, 9*blink))
        if blink > .5:
            art += path(f"M{x-5} 54 l4 2 -4 4Z", CREAM, "none")
    art += path("M34 68 Q45 72 56 64 Q52 77 44 76 Q38 75 34 68Z", INK, INK, 1.1)
    art += path("M37 69 Q46 71 53 67 L50 71 Q43 74 37 69", "#fff5dd", "none")
    art += path("M26 62 Q31 57 35 62 Q36 67 29 67", "#fff0cc", INK, 1.5)
    art += path("M30 28 Q32 21 42 20 L61 23 Q69 26 66 32 Q60 38 38 35 Q23 34 25 31Z", NAVY)
    art += path("M36 26 L35 17 Q40 10 57 14 Q64 16 64 25 Q49 29 36 26Z", NAVY)
    art += path("M36 23 Q46 25 62 21 L62 25 Q49 28 36 26Z", GOLD, INK, 1.1)
    art += path("M41 17 Q48 15 55 17 M70 82 L69 86 M24 83 L24 87", "none", "#f0aa83", 1.15)
    for j in range(5):
        art += path(f"M{30+8*j} 90 l3 -1", "none", "#ee916d", .85)
    if charge > .1:
        art += path("M31 48 Q35 47 39 49 M47 48 Q52 45 56 47", "none", INK, 1.6)
    return art


def porter(mode, i):
    if mode == "walk":
        a = i*pi/4
        reach, body_x = 0, sin(a)*1.8
        body_y, tilt = -2.5 + 2.5*cos(2*a), 4*sin(a)
        blink = .2 if i == 6 else 1
    else:
        a = 0
        t = (i / 13 if mode == "charge" else 1-i/7)
        reach = ease(t*1.33)
        recoil = sin(pi*i/7) * (1-i/7) if mode == "recoil" else 0
        body_x, body_y, tilt = -5*reach+19*recoil, 5*reach-18*recoil, -8*reach+21*recoil
        blink = .45 if mode == "recoil" and i in (1,2) else 1
    art = ""
    for back, hip in ((True, 62), (False, 42)):
        stride = a + (pi if back else 0)
        x = hip + (14*sin(stride) if mode == "walk" else (4 if back else -5)*reach)
        lift = 7*max(0, cos(stride)) if mode == "walk" else 0
        y = 125-lift
        art += limb(f"M{hip+body_x} {93+body_y} Q{(hip+x)/2+5} {111-lift/2} {x} {y}", back)
        art += shoe(x, y, 12*lift/7, back)
    rx, ry = 79 + 3*cos(a) + body_x*.6, 80 + 9*sin(a) + body_y
    art += limb(f"M70 {65+body_y} Q86 {65+body_y} {rx} {ry}", True)
    art += glove(rx, ry, -38, True)
    art += group(porter_body(blink, reach),
                 f"translate({body_x} {body_y}) rotate({tilt} 50 96)")
    ax = 20 - (5*reach if mode != "walk" else 7*sin(a))
    ay = 89 - (34*reach if mode != "walk" else 9*sin(a))
    art += limb(f"M{26+body_x} {79+body_y} Q{11-3*reach} {94-23*reach} {ax} {ay}")
    art += glove(ax, ay, -24-26*reach)
    if mode == "charge" and i >= 4:
        u = (i-4)/9
        for j in range(3):
            phase = i*.49 + j*2*pi/3
            art += star(14+9*cos(phase), 50+11*sin(phase), (2+3*u)*(1+.2*sin(phase)), GOLD)
        art += group(path("M6 48 Q9 43 16 44 M4 57 Q6 59 10 59", "none", CREAM, 1.8),
                     alpha=.35+.65*u)
    if mode == "recoil" and i < 4:
        art += group(path("M5 48 Q12 46 18 48 M3 55 L12 54", "none", GOLD, 2),
                     f"translate({-i} {-i})", 1-i/4)
    return group(art, "translate(52 132) scale(.93 1) translate(-52 -132)")


def freight(i):
    t = i*pi/4
    art = ""
    for j, (x, y) in enumerate(((96, 54), (106, 48), (101, 58), (108, 54))):
        u = (i+2*j) % 8 / 8
        art += group(path("M-6 1 Q-2-5 3-3 Q8-1 5 2 Q-1 4-6 1Z", "#dec49d", "none"),
                     f"translate({x+5*u} {y-6*u}) scale({.55+.65*u})", 1-u)
    art += path("M13 47 Q32 48 53 47 L102 47 Q103 52 97 54 L23 54 Q16 54 13 47Z", "#54434a")
    art += path("M10 48 Q13 55 30 57 L81 57 M47 60 L69 60", "none", "#fff2ce", 1.9)
    body = path("M17 28 Q21 12 31 11 L81 9 Q95 9 101 22 L99 44 Q98 49 91 50 L28 51 Q19 50 17 43Z", RED, INK, 3.2)
    body += path("M17 28 Q21 12 31 11 L81 9 Q95 9 101 22 L94 31 L24 32Z", "#ea7050", INK, 2.6)
    body += path("M92 28 L101 22 99 44 Q98 48 91 50Z", "#8d2f33", INK, 2.2)
    body += path("M21 37 Q50 42 92 36 L91 48 28 50 Q20 50 21 37Z", "#ad3939", "none")
    for x in (32, 76):
        body += group(path("M-5 12 L2 11 Q-4 21-4 29 L-5 50 L-12 50 L-11 30 Q-11 18-5 12Z",
                           "#7f4641", INK, 1.6), f"translate({x} 0)")
    body += path("M47 22 Q48 16 53 16 L62 16 Q68 16 69 22 L65 23 Q65 20 61 20 L54 20 Q51 20 51 23Z",
                 "#714945", INK, 1.6)
    body += path("M43 29 Q53 31 63 29 L62 38 Q53 41 43 39Z", GOLD, INK, 1.5)
    body += path("M49 35 h7 M24 26 Q25 19 32 16 M85 15 Q91 16 93 21 M27 44 L33 46 M81 44 L86 43",
                 "none", "#ffd195", 1.25)
    for x, y in ((28,37), (74,36), (27,44), (72,44), (94,43)):
        body += ellipse(x, y, 1.1, 1.2, GOLD)
    art += group(body, f"rotate({1.9*sin(t)} 60 50) translate(0 {-abs(cos(t))*.8})")
    u = (i % 4)/4
    art += group(star(16-4*u, 52, 5-2*u, GOLD), alpha=1-u)
    return art


def parcel(i, pink):
    t = i*pi/3
    bright, dark, light = (PINK, "#b83878", "#ffb4d6") if pink else ("#dc653f", "#983631", "#f5a365")
    art = group(path("M37 29 Q53 27 64 30 M38 34 Q54 37 66 36 M39 40 Q51 43 62 43",
                     "none", bright, 2), f"translate({2*cos(t)} {2*sin(t)})", .70)
    package = path("M20 25 L46 22 54 28 53 48 29 52 21 46Z", dark, INK, 2.8)
    package += path("M20 25 L46 22 54 28 30 32Z", light, INK, 1.8)
    package += path("M30 32 L54 28 53 48 29 52Z", bright, INK, 2)
    package += path("M35 34 L47 32 47 42 35 44Z", CREAM, INK, 1.1)
    package += path("M37 39 l3 -2 M40 40 l4 -2 M23 27 L27 28 M49 45 L51 44", "none", dark, 1)
    package += path("M21 40 L29 44 53 40 M39 24 L46 30 45 49", "none", "#74483d", 1.5)
    package += ellipse(44.9, 41.6, 2.4, 2.1, "#ffe2a1", INK, 1)
    art += group(package, f"translate(38 36) rotate({60*i-12}) scale(1 {1+.06*cos(t)}) translate(-38 -36)")
    for x, y, s in ((15, 19, 5), (12, 44, 4)):
        art += group(star(x, y+2*sin(t), s, light), alpha=.57+.36*cos(t+x))
    return art


CLIPS = {
    "queue_porter_walk": (104, 150, (52, 132), 8, True, False, lambda i: porter("walk", i)),
    "queue_porter_charge": (104, 150, (52, 132), 14, False, False, lambda i: porter("charge", i)),
    "queue_porter_recoil": (104, 150, (52, 132), 8, False, False, lambda i: porter("recoil", i)),
    "queue_low_freight": (120, 64, (60, 54), 8, True, False, freight),
    "queue_priority_parcel": (72, 72, (36, 36), 6, True, False, lambda i: parcel(i, False)),
    "queue_priority_parcel_pink": (72, 72, (36, 36), 6, True, True, lambda i: parcel(i, True)),
}


def previews(out, key, images, holds, loop, size):
    tile_w, tile_h = size
    tiles = Image.new("RGB", (tile_w*4, (tile_h+19)*((len(images)+3)//4)), "#ddd1bd")
    draw = ImageDraw.Draw(tiles)
    thumbs = []
    for i, frame in enumerate(images):
        x, y = i%4*tile_w, i//4*(tile_h+19)
        im = frame.copy()
        im.thumbnail(size, Image.Resampling.LANCZOS)
        ox, oy = (tile_w-im.width)//2, (tile_h-im.height)//2
        tiles.paste(im, (x+ox, y+oy), im)
        draw.text((x+5, y+tile_h+1), f"{i+1:02d}", fill=INK)
        flat = Image.new("RGB", (tile_w, tile_h), "#ddd1bd")
        flat.paste(im, (ox,oy), im)
        thumbs.append(flat)
    tiles.save(out / f"{key}_contact.png")
    durations = []
    start = 0
    for hold in holds:
        durations.append(10*(round((start+hold)*100/24)-round(start*100/24)))
        start += hold
    if not loop:
        durations[-1] += 370
    thumbs[0].save(out / f"{key}.gif", save_all=True, append_images=thumbs[1:],
                   duration=durations, loop=0, disposal=2)


def main():
    preview_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else None
    manifest = ROOT / "manifest.json"
    data = json.loads(manifest.read_text())
    for key, (w, h, pivot, count, loop, pink, fn) in CLIPS.items():
        frames, images = [], []
        for i in range(count):
            relative = f"sprites/{key}_{i+1:04d}.png"
            im = render(w, h, fn(i))
            im.save(ROOT / relative, optimize=True)
            images.append(im)
            frames.append({"file": relative, "pose": f"{key} {i+1:02d}", "hold": 1})
        data["animations"][key] = {
            "frame_size": [w, h], "frame_count": count, "fps": 24, "pivot": list(pivot),
            "kind": "effect" if key.startswith("queue_porter") else "enemy_projectile",
            "parryable": pink, "loop": loop, "source": "src/queue_freight.py",
            "display_scale": 1, "frames": frames,
        }
        if preview_dir:
            previews(preview_dir, key, images, [1]*count, loop, (max(w, 100), max(h, 90)))
    manifest.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
