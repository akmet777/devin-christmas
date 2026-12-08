from pathlib import Path
from random import Random

from PIL import Image, ImageDraw


OUT = Path(__file__).resolve().parents[1] / "assets" / "pixel"
INK = "#21172c"
CREAM = "#fff0ce"
GOLD = "#ffcc72"
RED = "#e85751"
COOL = "#7ad5b6"


def box(draw, xy, fill, edge=INK):
    x, y, w, h = xy
    draw.polygon(
        [(x + 2, y), (x + w - 3, y), (x + w - 1, y + 2),
         (x + w - 1, y + h - 3), (x + w - 3, y + h - 1),
         (x + 2, y + h - 1), (x, y + h - 3), (x, y + 2)],
        fill=fill, outline=edge,
    )


def landscape():
    image = Image.new("RGBA", (480, 270))
    d = ImageDraw.Draw(image)
    for y, color in [(0, "#273853"), (68, "#384e72"), (111, "#496992"),
                     (133, "#687fa1"), (146, "#8295b0")]:
        d.rectangle((0, y, 479, 269), fill=color)
    rng = Random(917)
    for _ in range(90):
        x, y = rng.randrange(480), rng.randrange(115)
        d.point((x, y), rng.choice(["#6d819e", "#a7adbd", "#566f95"]))
    d.ellipse((338, 60, 354, 76), fill="#f1d4b1")
    d.ellipse((345, 58, 356, 69), fill="#273853")
    for offset, roof, wall in [(4, "#344c71", "#4b6286"), (-5, "#303b58", "#45546e")]:
        for x in range(offset, 480, 16 if offset > 0 else 27):
            y = rng.randrange(128, 169) + (10 if offset < 0 else 0)
            w = rng.randrange(13, 26)
            d.rectangle((x, y, x + w, 228), fill=wall)
            d.polygon([(x - 3, y), (x + 3, y - 3), (x + 6, y - 9),
                       (x + w - 5, y - 10), (x + w + 3, y)], fill=roof)
            d.line((x - 2, y - 1, x + 6, y - 9, x + w - 6, y - 10), fill="#b6b8cb")
            for wx in range(x + 3, x + w - 1, 6):
                for wy in range(y + 4, 184, 9):
                    if rng.random() < 0.53:
                        d.rectangle((wx, wy, wx + 1, wy + 2), fill=rng.choice(["#ddb079", "#937fa0"]))
    image.save(OUT / "campus.png")


def hall():
    image = Image.new("RGBA", (480, 270))
    d = ImageDraw.Draw(image)
    d.rectangle((0, 0, 479, 269), fill="#3a2c46")
    rng = Random(273)
    for row, y in enumerate(range(30, 206, 9)):
        d.line((0, y, 479, y), fill="#32283e")
        for x in range(-10 + 13 * (row % 2), 480, 26):
            d.line((x, y, x, y + 8), fill="#32283e")
            if rng.random() < 0.55:
                d.line((x + 2, y + 1, x + rng.randrange(5, 18), y + 1), fill="#44324c")
    d.rectangle((0, 0, 480, 8), fill=INK)
    for yy, c in [(8, "#674557"), (10, "#895564"), (12, "#51364c"), (19, "#2b2137"), (22, "#4b354b")]:
        d.line((0, yy, 479, yy), fill=c, width=2)
    for cx in [62, 176, 300, 414]:
        for i, color in [(0, "#271e35"), (3, "#714f64"), (4, "#986777"), (6, "#533d56"), (8, "#00000000")]:
            cy = 50 + i
            d.polygon([(cx-34+i, 192-i), (cx-34+i, cy+20), (cx-29+i, cy+11),
                       (cx-20+i, cy+4), (cx-8+i, cy), (cx+8-i, cy),
                       (cx+20-i, cy+4), (cx+29-i, cy+11),
                       (cx+34-i, cy+20), (cx+34-i, 192-i)], fill=color)
        d.rectangle((cx - 2, 58, cx + 1, 190), fill="#2c2339")
        d.line((cx + 1, 60, cx + 1, 187), fill="#6f5368")
        for y in [87, 120, 155]:
            d.rectangle((cx - 26, y, cx + 26, y + 2), fill="#34273b")
            d.line((cx - 25, y + 2, cx + 25, y + 2), fill="#685064")
        d.rectangle((cx - 37, 188, cx + 37, 195), fill="#6a4a56")
        d.line((cx - 37, 188, cx + 37, 188), fill="#ab7a76")
        for j in range(-35, 35):
            if rng.random() < 0.78:
                d.line((cx + j, 187, cx + j, 188 + (j % 3 == 0)), fill="#a4acc4")
    for x in [119, 240, 357]:
        d.rectangle((x-5, 35, x+5, 201), fill="#2d2438")
        d.line((x-4, 39, x-4, 197), fill="#77546b")
        d.line((x+2, 39, x+2, 197), fill="#53384e")
        for y in [37, 45, 189, 198]:
            d.rectangle((x-7, y, x+7, y+3), fill="#6d4b61")
            d.line((x-6, y, x+6, y), fill="#906474")
        d.polygon([(x-7, 108),(x-23, 150),(x-19, 159),(x+19,159),(x+22,150),(x+7,108)], fill="#443044")
        box(d, (x-7, 106, 14, 20), "#553644")
        d.rectangle((x-4, 110, x+4, 121), fill="#bb6b63")
        d.rectangle((x-2, 109, x+2, 120), fill=GOLD)
        d.line((x, 111, x, 116), fill=CREAM)
    for x in range(479):
        y = 31 + (17 * (x % 117) * (117 - x % 117)) // 3422
        d.line((x, y, x, y + 2), fill="#234344")
        if x % 9 in (0, 1, 2):
            d.point((x, y), fill="#4a7867")
        if x % 23 == 8:
            d.rectangle((x, y + 3, x + 2, y + 5), fill=GOLD if x % 2 else RED)
            d.point((x, y + 3), fill=CREAM)
    d.rectangle((0, 202, 479, 224), fill="#543649")
    for y, c in [(201, "#bb7f70"), (203, "#78525d"), (207, "#34263c"), (222, "#291f33")]:
        d.line((0, y, 479, y), fill=c, width=2)
    for x in range(8, 480, 34):
        d.rectangle((x, 211, x + 24, 219), outline="#694456")
        d.line((x + 1, 212, x + 23, 212), fill="#3d2c40")
    for x in [25, 454]:
        d.rectangle((x-3, 201, x+3, 222), fill="#683947")
        for y in range(161, 211, 8):
            w = (y-148)//3
            d.polygon([(x, y-16), (x-w, y+5), (x-w+5, y+8), (x+w, y+6)], fill="#24283c")
            d.polygon([(x, y-13), (x-w+2, y+4), (x+w-3, y+5)], fill="#345257")
            d.line((x-w+3, y+2, x, y, x+w-3, y+3), fill="#507472")
            d.point((x+w//2, y+2), fill=GOLD)
            d.point((x-w//2, y+3), fill=RED)
        d.point((x, 143), fill=GOLD)
    for y, c in [(225, "#b38375"), (227, "#8a5c60"), (234, "#784d56"),
                 (246, "#67434f"), (259, "#5c3e50")]:
        d.rectangle((0, y, 479, 270), fill=c)
        d.line((0, y, 479, y), fill="#4a3547")
    for x in range(-30, 520, 25):
        d.line((x, 226, x * 1.6 - 144, 270), fill="#4d3749")
    for _ in range(220):
        x, y = rng.randrange(480), rng.randrange(227, 270)
        d.line((x, y, x + rng.randrange(1, 7), y), fill=rng.choice(["#8c6166", "#6b4854", "#9b6b6b"]))
    image.save(OUT / "hall.png")


def bootsy(frame, pose):
    im = Image.new("RGBA", (60, 58))
    d = ImageDraw.Draw(im)
    step = [-6, -3, 2, 6, 3, -2][frame % 6] if pose == "run" else 0
    bounce = [0, 1, 2, 1, 0, -1][frame % 6] if pose in ("idle", "run") else 0
    stretch = 3 if pose == "jump" else (-4 if pose in ("dash", "land") else 0)
    y = bounce - stretch
    tail = frame % 3 - 1
    d.line([(25, 39), (15, 44), (8, 43), (5, 37 + tail)], fill=INK, width=3)
    d.point((9, 42), fill="#785578")
    box(d, (1, 31 + tail, 8, 8), "#455a79")
    d.line((2, 30 + tail, 5, 30 + tail), fill="#b4bbc9")
    for k in [1, -1]:
        x = 28 + k * 5 + k * step
        foot = 54 - (5 if pose == "jump" else max(0, k * step // 2))
        d.line([(28 + k*4, 41 + y), (25 + k * 6, 46), (x, foot - 3)], fill=INK, width=5)
        box(d, (x-3, foot-5, 11, 6), "#a9bdd3" if k == 1 else CREAM)
        d.line((x-2, foot-1, x+6, foot-1), fill="#506882")
    box(d, (18, 32 + y, 20, 16), "#547fb0")
    d.polygon([(20, 37+y), (24, 44+y), (35, 46+y), (36, 38+y)], fill="#395779")
    d.line([(22, 38+y), (17, 43+y), (13, 40+y)], fill=INK, width=4)
    box(d, (10, 37+y, 8, 7), "#bfcbd1")
    d.line([(32, 39+y), (37, 42+y), (43, 36+y)], fill=INK, width=5)
    box(d, (39, 33+y, 9, 8), CREAM)
    d.polygon([(44, 34+y),(50,32+y),(56,32+y),(59,34+y),
               (55,37+y),(45,38+y)], fill=GOLD, outline=INK)
    d.line((49, 34+y, 55, 34+y), fill=CREAM)
    box(d, (13, 12 + y, 30, 25), "#dcae86")
    d.polygon([(37,14+y), (42,16+y), (42,32+y), (38,35+y), (36,33+y)], fill="#7c5a65")
    box(d, (15, 15 + y, 23, 18), "#426b6c")
    d.rectangle((17, 17+y, 35, 22+y), fill="#4d897b")
    d.line((19, 17+y, 30, 17+y), fill="#84b8a1")
    for x in [23, 30]:
        if pose == "hurt":
            d.line((x, 22+y, x + 3, 25+y), fill=GOLD)
            d.line((x, 25+y, x + 3, 22+y), fill=GOLD)
        elif frame == 5 and pose == "idle":
            d.line((x, 25+y, x+3, 25+y), fill=COOL)
        else:
            d.rectangle((x, 21+y, x+3, 26+y), fill=COOL)
            d.point((x+3, 22+y), fill="#426b6c")
    if pose == "shoot":
        d.rectangle((27, 28+y, 29, 30+y), fill=COOL)
    else:
        d.line([(25, 28+y), (27, 29+y), (29, 29+y), (31, 27+y)], fill=COOL)
    d.line((17, 34+y, 35, 34+y), fill=CREAM)
    d.polygon([(15,14+y),(17,8+y),(21,5+y),(30,5+y),(35,7+y),(39,12+y),
               (39,16+y),(14,16+y)], fill=RED, outline=INK)
    d.polygon([(16,12+y),(21,6+y),(26,6+y),(23,12+y)], fill="#fa886c")
    for x in [24, 28, 32, 36]:
        d.line((x, 9+y, x+1, 12+y), fill="#ac424d")
    box(d, (13,12+y,27,6), "#f06a59")
    box(d, (19, y+1, 8, 7), CREAM)
    d.point((24, 4+y), fill="#a29fb1")
    d.polygon([(16,34+y),(35,34+y),(34,40+y),(24,41+y),(16,39+y),
               (10,42+y+tail),(4,40+y+tail),(5,36+y+tail),(13,37+y+tail)], fill=RED, outline=INK)
    d.line((19,36+y,32,36+y), fill="#fe9973")
    return im


def boss(phase, pose):
    image = Image.new("RGBA", (130, 150))
    d = ImageDraw.Draw(image)
    y = [0, -2, 4, 0, 7][pose]
    raise_fist = bool(pose == 2)
    base, shade, light = [
        ("#a46050", "#753f48", "#dd9870"),
        ("#47759a", "#3a456f", "#81b2bd"),
        ("#519079", "#305963", "#92ba83"),
    ][phase]
    if pose == 3:
        base, shade, light = "#e7bc9f", base, CREAM
    for k in [1,-1]:
        x = 64+k*30
        fist = (64+k*51, 78 if raise_fist else 102)
        d.line([(x,111+y),(x+k*3,130),(x+k*9,139)], fill=INK, width=10)
        d.line([(x,115+y),(x+k*4,129),(x+k*8,135)], fill=shade, width=3)
        box(d, (x+k*10-13,135,27,12), "#a97a76" if k == 1 else "#c2917d")
        d.line((x+k*10-8,138,x+k*10+6,138), fill=CREAM)
        d.line([(64+k*32,83+y),(64+k*40,100+y), (fist[0],fist[1])], fill=INK, width=10)
        d.line([(64+k*32,84+y),(64+k*41,99+y), (fist[0],fist[1])], fill=shade, width=4)
        box(d, (fist[0]-8,fist[1]-8,17,16), CREAM)
        for t in [3,6,9]:
            d.line((fist[0]+t-8,fist[1]-5,fist[0]+t-8,fist[1]-2), fill="#b38d88")
    if phase == 0:
        for t in range(3):
            x, by, w = 22 + t * 5, 99 - t * 25 + y, 85 - t*10
            box(d, (x,by,w,30), shade)
            box(d, (x,by,w-7,26), base)
            d.line((x+4,by+2,x+w-11,by+2),fill=light)
            d.rectangle((x+5,by+19,x+w-13,by+22),fill="#dba57e")
            d.line((x+6,by+21,x+w-18,by+21),fill="#a36f61")
            d.line((x+6,by+7,x+6,by+15),fill=light)
    elif phase == 1:
        box(d, (19,53+y,92,70), shade)
        box(d, (22,47+y,80,65), base)
        d.line((27,50+y,94,50+y),fill=light,width=2)
        box(d, (28,57+y,61,42), "#2f3654")
        for x in [31, 87]:
            box(d, (x,103+y,10,15), light)
            d.rectangle((x+2,111+y,x+7,115+y), fill=base)
        for x in range(30,100,7):
            d.line((x,120+y,x+2,120+y),fill=light)
        box(d, (99,61+y,16,15), GOLD)
        d.line((107,65+y,111,68+y,107,71+y), fill=shade)
        box(d, (13,61+y,13,15), light)
    else:
        box(d, (50,77+y,29,55), "#a06a57")
        d.line((56,122+y,58,105+y,51,91+y),fill="#703f4c",width=3)
        for x,t,w,h in [(20,56,44,45),(60,52,45,49),(39,35,48,62),(52,21,28,30)]:
            box(d,(x,t+y,w,h),shade)
            box(d,(x+2,t+y,w-7,h-7),base)
            d.line((x+5,t+2+y,x+w-11,t+2+y),fill=light)
        for x,t in [(27,69),(34,59),(92,63),(80,42),(53,45),(72,30),(31,85)]:
            d.line((x,t+y,x+3,t+2+y),fill=light,width=2)
    face_y = 58+y if phase == 0 else 63+y
    for k in [-1,1]:
        x = 62+k*11
        if not raise_fist:
            box(d,(x-6,face_y,13,17),CREAM)
            d.rectangle((x-3,face_y+5,x+2,face_y+14),fill=INK)
            d.point((x-3,face_y+5),fill=GOLD)
        else:
            d.polygon([(x-8,face_y+1-k*4),(x+7,face_y+1+k*4),(x+5,face_y+11),
                       (x-5,face_y+11)],fill=GOLD,outline=INK)
            d.rectangle((x-2,face_y+6,x+3,face_y+11),fill=INK)
        d.line((x-7,face_y-4-k*(4 if raise_fist else -2),x+6,face_y-4+k*(4 if raise_fist else -2)),fill=INK,width=2)
    box(d, (54,face_y+21,18,10 if raise_fist else 7), INK)
    d.line((57,face_y+23,68,face_y+23),fill=CREAM,width=2)
    d.line((60,face_y+27,65,face_y+27),fill=RED)
    return image


def sheet(name, frames):
    w, h = frames[0].size
    image = Image.new("RGBA", (w * len(frames), h))
    for i, frame in enumerate(frames):
        image.paste(frame, (w*i, 0))
    image.save(OUT / (name + ".png"))


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    landscape()
    hall()
    sheet("bootsy", [bootsy(f, p) for p in ("idle", "run") for f in range(6)]
          + [bootsy(0, p) for p in ("jump", "dash", "land", "shoot", "hurt")])
    for i, name in enumerate(("stack", "queue", "binary_tree")):
        sheet(name, [boss(i, pose) for pose in range(5)])
