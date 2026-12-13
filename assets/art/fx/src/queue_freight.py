from ctypes import CDLL, c_char_p, c_double, c_int, c_size_t, c_void_p, string_at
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
    art += path("M26 29 C34 25 47 27 53 29 Q64 27 75 28 Q79 30 78 35 C76 51 78 69 75 91 "
                "Q75 96 70 97 C56 99 37 99 24 102 Q18 102 19 96 Q18 75 22 37 Q22 31 26 29Z", RED, INK, 2.2)
    art += path("M20 78 Q19 93 23 99 Q37 99 49 98 Q36 101 23 103 Q16 102 20 78Z", INK, "none")
    art += path("M25 91 Q45 94 72 87 L72 95 24 100Z", "#a43935", "none")
    art += path("M24 44 Q24 33 29 32 Q46 29 72 32 Q46 32 29 34 Q26 36 24 44Z "
                "M82 39 Q82 70 78 86 Q79 62 82 39Z", "#eb8b70", "none")
    art += path("M31 43 Q48 39 66 43 L65 79 Q48 84 28 78Z", "#ead7a9", INK, 2)
    art += path("M31 46 L62 44 M29 75 Q47 79 63 76", "none", "#a27c52", 1)
    for x in (36, 52):
        if blink:
            art += path(f"M{x-5} 57 q5 -4 10 0", "none", INK, 1.6)
        else:
            art += path(f"M{x} 47 c3 -.5 6 3 5.5 8 q-.2 9 -5.8 10 c-3 0 -5-4 -5-8.5 q-.2-8 5.3-9.5Z",
                        INK, "none")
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
    reach = recoil = body_x = body_y = tilt = 0
    if mode == "walk":
        swing = (-5, -3, 0, 3, 5, 3, 0, -3)[i]
        lift = (0, 2, 3, 2, 0, -2, -3, -2)[i]
    else:
        swing = lift = 0
        reach = ease(i/13) if mode == "charge" else (1,.83,.61,.43,.27,.14,.045,0)[i]
        recoil = (0,1,.82,.57,.32,.16,.05,0)[i] if mode == "recoil" else 0
        body_x, body_y, tilt = -3*reach+8*recoil, 3*reach-5*recoil, -7*reach+12*recoil
    art = ""
    for back, hip in ((True, 62), (False, 42)):
        dx, raise_ft, angle = 0, 0, 0
        if mode == "walk":
            dx, raise_ft, angle = ((-12,0,0),(-6,0,0),(0,0,0),(6,0,0),
                                   (12,0,0),(9,7,12),(0,12,2),(-9,7,-10))[(i+4*back)%8]
        x, y = hip+dx, 125-raise_ft
        art += limb(f"M{hip+body_x} {93+body_y} Q{(hip+x)/2+4} {111-raise_ft/2} {x} {y}", back)
        art += shoe(x, y, angle, back)
    rx, ry = 80 - swing*.5 + body_x*.6, 81 - lift + body_y
    art += limb(f"M70 {65+body_y} Q82 {68+body_y} {rx} {ry}", True)
    art += glove(rx, ry, -38, True)
    art += group(porter_body(mode == "recoil" and i in (1,2), reach),
                 f"translate({body_x} {body_y}) rotate({tilt} 50 96)")
    ax, ay = 24+swing-3*reach+body_x*.25, 89+lift-34*reach-4*recoil
    art += limb(f"M{26+body_x} {79+body_y} Q{12+body_x} {94-23*reach} {ax} {ay}")
    art += glove(ax, ay, -24-23*reach)
    if mode == "charge" and i >= 7:
        marks = path("M13 40 l-4 -3 M18 35 l-1 -5 M24 33 l2 -4", "none", GOLD, 1.8)
        art += group(marks, f"translate({ax-21} {ay-54})", (i-6)/7)
    return art


def freight(i):
    art = path("M13 47 Q32 48 53 47 L102 47 Q103 52 97 54 L23 54 Q16 54 13 47Z", "#54434a")
    for j, x in enumerate((74, 89)):
        t = (i + 4*j) % 8
        if t < 4:
            art += group(path("M0 0 l3 -2 M5 0 l1 -1", "none", GOLD, 1.6),
                         f"translate({x+4*t} {57-t})", 1-.2*t)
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
    return art + body


def parcel(i, pink):
    bright, dark, light = (PINK, "#b83878", "#ffb4d6") if pink else ("#dc653f", "#983631", "#f5a365")
    package = path("M20 25 L46 22 54 28 53 48 29 52 21 46Z", dark, INK, 2.8)
    package += path("M20 25 L46 22 54 28 30 32Z", light, INK, 1.8)
    package += path("M30 32 L54 28 53 48 29 52Z", bright, INK, 2)
    package += path("M35 34 L47 32 47 42 35 44Z", CREAM, INK, 1.1)
    package += path("M37 39 l3 -2 M40 40 l4 -2 M23 27 L27 28 M49 45 L51 44", "none", dark, 1)
    package += path("M21 40 L29 44 53 40 M39 24 L46 30 45 49", "none", "#74483d", 1.5)
    package += ellipse(44.9, 41.6, 2.4, 2.1, "#ffe2a1", INK, 1)
    if pink:
        package += path("M37 26 C27 25 19 21 20 14 Q27 9 34 16 L38 22 "
                        "C40 14 51 7 55 14 Q59 20 43 26 L50 33 44 32 40 35 38 27 "
                        "L32 33 27 31Z", light, INK, 2)
        package += path("M24 15 Q29 13 35 22 Q27 20 24 15Z "
                        "M42 22 Q46 15 52 14 Q50 19 42 22Z", dark, "none")
        package += ellipse(38.5, 23.5, 4.2, 3.5, CREAM, INK, 1.5)
    return group(package, f"translate(36 36) rotate({60*i-12}) translate(-38 -36)")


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
