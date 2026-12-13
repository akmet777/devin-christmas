"""Export Stack's combat effects using Pillow."""

import argparse
import json
import math
from pathlib import Path

from PIL import Image, ImageDraw


FX = Path(__file__).resolve().parents[1]
SCALE = 4
INK = "#211722"
CREAM = "#fff0ca"
GOLD = "#ffc368"
RUST = "#ac4132"
VERMILION = "#e87540"
PINK = "#ff5fa8"


class Cel:
    def __init__(self, size):
        self.size = size
        self.image = Image.new("RGBA", tuple(n*SCALE for n in size))
        self.draw = ImageDraw.Draw(self.image)

    @staticmethod
    def scaled(points):
        return [(round(x*SCALE), round(y*SCALE)) for x, y in points]

    def poly(self, points, fill, outline=None, width=2):
        self.draw.polygon(self.scaled(points), fill, outline, round(width*SCALE))

    def line(self, points, fill, width=2):
        self.draw.line(self.scaled(points), fill, round(width*SCALE), joint="curve")

    def ellipse(self, box, fill, outline=None, width=2):
        self.draw.ellipse(tuple(round(v*SCALE) for v in box), fill, outline, round(width*SCALE))

    def finish(self):
        return self.image.resize(self.size, Image.Resampling.LANCZOS)


def binder(c, i):
    vibration = [0, -1, -2, -1, 0, -1, 0, 1][i]
    y = 20 + vibration

    def row(points):
        return [(x, y+dy) for x, dy in points]

    c.poly(row([(10,8),(17,0),(68,0),(80,5),(82,16),(75,24),(17,26),(8,21)]), RUST, INK, 3)
    c.poly(row([(13,8),(22,3),(67,3),(77,7),(71,13),(17,15)]), VERMILION, INK, 2)
    c.poly(row([(18,16),(74,13),(76,19),(18,23),(13,20)]), CREAM, INK, 1.8)
    c.line(row([(23,18),(68,16)]), "#c09368", 1.2)
    c.poly(row([(37,6),(56,5),(62,8),(55,11),(34,12)]), GOLD, INK, 1.5)
    c.ellipse((16,y+6,21,y+11), CREAM, INK, 1)
    c.ellipse((25,y+6,30,y+11), CREAM, INK, 1)
    for j, (ox, oy) in enumerate([(71,45),(77,47),(80,42)]):
        t = ((i + 3*j)%8)/7
        x = ox + 11*t
        color = [GOLD, "#f18e4e", CREAM][j]
        c.poly([(x,oy),(x+3,oy-5*t-1),(x+6-2*t,oy-5*t-2),(x+2,oy+1)], color)


def card(c, i):
    p = math.tau*i/6
    roll = .15*math.sin(p)
    squash = .83 + .17*math.cos(p)

    def plane(points):
        return [(40+u*math.cos(roll)-v*squash*math.sin(roll),
                 39+u*math.sin(roll)+v*squash*math.cos(roll)+2*math.sin(p))
                for u,v in points]

    c.poly(plane([(-30,-13),(-22,-20),(3,-20),(7,-26),(22,-26),(24,-20),(31,-19),
                  (34,-13),(31,16),(25,20),(-29,23),(-34,16),(-34,-8)]), "#963454", INK, 3)
    c.poly(plane([(-30,-11),(-21,-17),(4,-17),(9,-23),(19,-23),(21,-17),(31,-15),
                  (28,10),(22,15),(-28,19),(-32,13)]), PINK, INK, 2)
    c.line(plane([(-25,13),(-6,11),(23,9)]), "#ffccde", 3)
    c.poly(plane([(-23,-10),(-13,-10),(-12,0),(-22,1)]), "#ffe0ea", "#b14166", 1)
    c.poly(plane([(21,-14),(28,-13),(27,-5)]), "#ffe0ea")
    for j,(cx,cy) in enumerate([(69,60),(9,13)]):
        r = 2.5 + 2*math.cos(p+j*2.5)
        c.poly([(cx-r,cy),(cx-1,cy-1),(cx,cy-r),(cx+1,cy-1),
                (cx+r,cy),(cx+1,cy+1),(cx,cy+r),(cx-1,cy+1)], "#ffc2db")


def launch(c, i):
    t = i/5
    for j,(y,w) in enumerate([(22,19),(32,28),(44,16)]):
        x = 65 - t*(21+j*3)
        y += (j-1)*10*t
        a = round(240*(1-.89*t))
        c.poly([(x-w-15*t,y+1),(x-3,y-4+2*t),(x+11*(1-t),y-1),
                (x-3,y+3)], (64,31,24,a))
        c.poly([(x-w-11*t,y+1),(x-3,y-2+t),(x+7*(1-t),y-1),(x-3,y+1)],
               (255,193,100,a))
    if i < 4:
        x,y = 74+8*t,32+4*t
        r = 9-10*t
        c.poly([(x-r,y),(x-2,y-2),(x,y-r),(x+2,y-2),(x+r,y),
                (x+2,y+2),(x,y+r),(x-2,y+2)], CREAM, INK, 1.3)


def bookend(c, i):
    angle = math.tau*i/8
    ca, sa = math.cos(angle), math.sin(angle)

    def face(points):
        return [(40 + x*ca-y*sa, 40 + x*sa+y*ca) for x,y in points]

    c.poly(face([(-28,9),(18,9),(27,14),(27,24),(-27,24),(-32,17)]), "#92412e", INK, 2.8)
    c.poly(face([(-25,11),(-20,-23),(-7,-28),(7,10)]), VERMILION, INK, 2.8)
    c.poly(face([(-7,-28),(1,-22),(16,8),(7,10)]), "#994733", INK, 2)
    c.line(face([(-22,16),(20,16)]), GOLD, 2.6)
    c.line(face([(-20,5),(-16,-16),(-9,-20)]), CREAM, 2)
    c.poly(face([(-17,-4),(-13,-9),(-10,-3),(-14,1)]), "#944531", INK, 1.3)


def marker(c, _):
    c.ellipse((6,36,114,67), (34,19,27,185), INK, 3)
    c.ellipse((9,39,111,64), (255,159,61,55), GOLD, 2.8)
    for x,sgn in [(14,1),(106,-1)]:
        c.poly([(x,45),(x+sgn*13,49),(x+sgn*13,55),(x,58)], VERMILION, INK, 1.6)
    for x in (42,78):
        c.line([(x,40),(x,46)], CREAM, 2)
        c.line([(x,58),(x,62)], CREAM, 2)
    c.poly([(50,44),(70,44),(60,59)], GOLD, INK, 2.5)
    c.poly([(47,19),(54,19),(54,10),(66,10),(66,19),(73,19),(60,34)], VERMILION, INK, 3)
    c.line([(56,14),(63,14)], CREAM, 2)


def burst(c, i):
    t = i/7
    for j,(vx,vy,s) in enumerate([(-51,57,8),(-36,76,9),(-23,54,7),(12,83,10),
                                  (50,50,8),(27,61,10),(40,73,7)]):
        a = math.tau*j/7 + t*(3+(-1)**j)
        x,y = 72+vx*(.22+.78*t), 90-vy*math.sin(t*2.33+.24) + t*12
        alpha = int(255*(1-t**2*.70))
        points = [(x+u*math.cos(a)-v*math.sin(a), y+u*math.sin(a)+v*math.cos(a))
                  for u,v in [(-s,-4),(s-3,-5),(s,-2),(s,4),(-s+1,5)]]
        c.poly(points,(255,237,199,alpha),(61,40,34,alpha),1.4)
        c.line(points[:2],(202,150,102,alpha),1)
    for j in range(6):
        x = 47 + j*10 + (j-2.5)*t*7.5
        y = 91 - 8*math.sin(t*2.3) - (j%2)*6
        r = 4+6*t
        c.ellipse((x-r,y-r,x+r,y+r),(235,173,106,round(166*(1-t)**1.4)))
    if i < 4:
        a = round(228*(1-t))
        c.poly([(38-30*t,95),(67,87),(97+35*t,95),(72,98)], (255,191,102,a))
        c.poly([(65,88),(62,74+13*t),(70,80),(81,68+18*t),(77,89)], (255,238,191,a))


CLIPS = {
    "stack_floor_binder": (binder, (96,56), (48,46), 8, True, "enemy_projectile", False),
    "stack_pink_card": (card, (80,78), (40,39), 6, True, "enemy_projectile", True),
    "stack_launch_accent": (launch, (124,65), (62,32), 6, False, "effect", False),
    "stack_bookend": (bookend, (80,80), (40,40), 8, True, "enemy_projectile", False),
    "stack_overflow_marker": (marker, (120,74), (60,52), 1, False, "effect", False),
    "stack_overflow_burst": (burst, (144,112), (72,95), 8, False, "effect", False),
}


def preview(path, key, frames):
    tiles = []
    for im in frames:
        tile = Image.new("RGBA",(144,112),"#514559")
        tile.alpha_composite(im,((144-im.width)//2,(112-im.height)//2))
        tiles.append(tile.convert("RGB"))
    sheet = Image.new("RGB",(144*min(4,len(tiles)),112*math.ceil(len(tiles)/4)))
    for i,tile in enumerate(tiles):
        sheet.paste(tile,(i%4*144,i//4*112))
    sheet.save(path/f"{key}-sheet.png")
    if len(tiles) > 1:
        durations = [(round((i+1)*100/24)-round(i*100/24))*10 for i in range(len(tiles))]
        tiles[0].save(path/f"{key}.gif",save_all=True,append_images=tiles[1:],duration=durations,loop=0)


def export(preview_dir):
    path = FX/"manifest.json"
    m = json.loads(path.read_text())
    for key,(draw,size,pivot,n,loop,kind,pink) in CLIPS.items():
        data = dict(frame_size=size,pivot=pivot,kind=kind,parryable=pink,
                    source="src/animate_stack_fx.py",display_scale=1)
        images, frames = [], []
        for i in range(n):
            cel = Cel(size)
            draw(cel,i)
            im = cel.finish()
            file = f"sprites/{key}_{i+1:04d}.png" if n > 1 else f"sprites/{key}.png"
            im.save(FX/file,optimize=True)
            frames.append(dict(file=file,pose=f"{key} {i+1:02d}",hold=1))
            images.append(im)
        if n > 1:
            m["animations"][key] = dict(data,frame_count=n,fps=24,loop=loop,frames=frames)
        else:
            m["sprites"][key] = dict(file=file,**data)
        if preview_dir:
            preview(preview_dir,key,images)
        print(f"{key}: {size[0]}x{size[1]}, pivot {pivot}, {n} cel(s)")
    path.write_text(json.dumps(m,ensure_ascii=False,indent=2)+"\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--previews",type=Path)
    export(parser.parse_args().previews)
