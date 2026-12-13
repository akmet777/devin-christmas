"""Export the Stack puppet reels. Requires Pillow and NumPy."""

import argparse
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter


SRC = Path(__file__).resolve().parent
BOSS = SRC.parent
SIZE = (832, 680)
PIVOT = (416, 630)
FPS = 24
INK = (17, 17, 18, 255)
PALE = (255, 249, 229, 255)
GOLD = (247, 192, 108, 255)
LANCZOS = Image.Resampling.LANCZOS
BICUBIC = Image.Resampling.BICUBIC


def source(name):
    return Image.open(SRC / f"stack_{name}_reference.png").convert("RGBA")


def canvas():
    return Image.new("RGBA", SIZE)


def patch(im, points):
    mask = Image.new("L", SIZE)
    ImageDraw.Draw(mask).polygon(points, fill=255)
    out = canvas()
    out.paste(im, mask=mask)
    return out


def onto(out, sprite, axis, target, tilt=0, sx=1, sy=1, finish=False, floor=None):
    x, y = axis
    a = math.radians(tilt)
    c, s = math.cos(a), math.sin(a)
    a, b, d, e = c / sx, s / sx, -s / sy, c / sy
    u, v = target
    box = sprite.getbbox()
    if box is None:
        return
    corners = [(u + c * (px-x) * sx - s * (py-y) * sy,
                v + s * (px-x) * sx + c * (py-y) * sy)
               for px in box[::2] for py in box[1::2]]
    x0, y0 = (max(0, math.floor(min(p[i] for p in corners)) - 2)
              for i in (0, 1))
    x1, y1 = (min(SIZE[i], math.ceil(max(p[i] for p in corners)) + 2)
              for i in (0, 1))
    if x0 >= x1 or y0 >= y1:
        return
    m = (a, b, x + a * (x0-u) + b * (y0-v),
         d, e, y + d * (x0-u) + e * (y0-v))
    part = sprite.transform((x1-x0, y1-y0), Image.Transform.AFFINE, m, BICUBIC)
    if finish:
        part = finish_ink(part)
    if floor is not None:
        bounds = part.getbbox()
        if bounds:
            y0 -= max(0, y0+bounds[3]-1-floor)
    out.alpha_composite(part, (x0, y0))


def finish_ink(part):
    alpha = part.getchannel("A")
    contour = np.asarray(alpha, dtype=float) - np.asarray(alpha.filter(ImageFilter.MinFilter(5)), dtype=float)
    pixels = np.array(part)
    rgb = pixels[:,:,:3]
    weight = (contour / 255 * .65)[:,:,None]
    rgb[:] = rgb*(1-weight) + np.array((34,25,32))*weight
    return Image.fromarray(pixels)


def shade(im):
    data = np.array(im)
    rgb = data[:,:,:3].astype(float)
    r, g, b = rgb.transpose(2,0,1)
    y, x = np.indices(r.shape)
    blue = (b-r>23) & (b>60) & (r<102)
    cream = (r>176) & (r-b>17) & (r-b<70) & (r-g<34)
    height = np.interp(y, [190,290,350,392,445,453,510,518,570,581,630],
                       [.8,-.8,.75,-.7,.72,-.65,.72,-.7,.72,-.7,.45])
    light = np.clip((423-x)/155 + height*.6, -1, 1)
    rgb += (blue*light)[:,:,None]*[12,16,20]
    rgb += (cream*light)[:,:,None]*[7,12,17]
    data[:,:,:3] = np.clip(rgb,0,255).round()
    return Image.fromarray(data)


def curve(im, points, width, color=INK):
    xs, ys = np.array(points).T
    t = np.linspace(0, 1, 36)
    weights = np.array([(1-t)**3, 3*t*(1-t)**2, 3*t*t*(1-t), t**3])
    coords = list(zip(xs @ weights, ys @ weights))
    draw = ImageDraw.Draw(im)
    draw.line(coords, color, width, joint="curve")
    r = width * .5
    for x, y in (coords[0], coords[-1]):
        draw.ellipse((x-r, y-r, x+r, y+r), color)


RIG = shade(source("rig"))
RELEASE = source("release")
COLLAPSE = source("collapse")
LEFT_HAND = patch(RIG, [(198,346),(249,346),(280,365),(302,412),(291,457),(192,459)])
RIGHT_HAND = patch(RIG, [(529,386),(562,376),(583,376),(636,413),(631,487),(515,491),(513,407)])
OPEN_HAND = patch(RELEASE, [(204,235),(322,235),(322,294),(308,331),(302,387),(208,383)])
CORE = patch(RIG, [(289,632),(286,579),(307,529),(305,501),(315,481),(309,447),(314,382),
                   (320,345),(300,331),(300,280),(315,275),(318,207),(321,123),(511,120),
                   (510,269),(522,294),(609,293),(607,366),(538,365),(501,348),(498,395),
                   (508,405),(506,481),(519,546),(528,598),(529,636)])


def arm(out, shoulder, wrist, side, roll, opened):
    x, y = shoulder
    u, v = wrist
    length = math.hypot(u-x, v-y)
    angle = math.degrees(math.atan2(v-y, u-x))
    onto(out, ARM_INK[side], (360,340), shoulder, angle, max(length,1)/120)
    if side == -1:
        onto(out, OPEN_HAND if opened else LEFT_HAND,
             (302,316) if opened else (253,367), wrist, roll,
             .96 if opened else 1, .96 if opened else 1)
    else:
        onto(out, RIGHT_HAND, (550,398), wrist, roll)


def face_dead():
    im = CORE.copy()
    draw = ImageDraw.Draw(im)
    # Patch the old expression on the original cream-painted face.
    draw.polygon([(341,196),(486,202),(485,279),(459,293),(347,291)],
                 (247,231,200,255))
    for x, y in ((369,226),(438,228)):
        curve(im, ((x-12,y-12),(x-4,y-4),(x+4,y+4),(x+12,y+12)), 10)
        curve(im, ((x-12,y+12),(x-4,y+4),(x+4,y-4),(x+12,y-12)), 10)
    draw.ellipse((374,250,439,286), INK)
    draw.ellipse((386,270,430,283), (182,64,50,255))
    return im


DAZED = shade(face_dead())
HEAD_CUT = [(0,0),(831,0),(831,383),(508,398),(310,394),(0,383)]
UPPER = {False: patch(CORE, HEAD_CUT), True: patch(DAZED, HEAD_CUT)}
FALLEN_UPPER = UPPER[True].copy()
TAIL_SEAM = [(515,298),(609,291),(609,369),(540,366),(516,351),(500,334)]
SCARF_TAIL = patch(UPPER[False], TAIL_SEAM)
for part in UPPER.values():
    ImageDraw.Draw(part).polygon(TAIL_SEAM, fill=(0,0,0,0))
STACK_CUT = [(0,383),(310,391),(508,395),(831,383),(831,679),(0,679)]
STACK = patch(CORE, STACK_CUT)
ARM_INK = {-1: canvas(), 1: canvas()}
for side, part in ARM_INK.items():
    curve(part, ((360,340),(397,340+side*21),(443,340+side*19),(480,340)), 25)


def chest_pose(lean, compression):
    pivot = (408, 393)
    target = (408 + lean*.34, 393 + compression*.19)
    tilt = -lean*.15
    angle = math.radians(tilt)
    c, s = math.cos(angle), math.sin(angle)

    def point(x, y):
        x, y = x-pivot[0], y-pivot[1]
        return (target[0] + c*x-s*y, target[1] + s*x+c*y)

    return pivot, target, tilt, point


def body(lean, compression, face, scarf):
    pivot, target, tilt, point = chest_pose(lean, compression)
    out = canvas()
    onto(out, STACK, PIVOT, PIVOT, 0, 1, (PIVOT[1]-target[1]+9)/(PIVOT[1]-pivot[1]+9),
         finish=True, floor=PIVOT[1])
    onto(out, SCARF_TAIL, (502,321), point(502,321), tilt+scarf)
    onto(out, UPPER[face], pivot, target, tilt)
    return out, point


BOOKS = [
    ([(306,382),(397,389),(501,392),(507,446),(497,455),(316,448),(308,436)], (407,419)),
    ([(315,447),(498,451),(505,479),(503,507),(316,505),(308,487)], (407,479)),
    ([(311,504),(504,509),(515,542),(508,568),(304,562),(298,541)], (405,535)),
]
BOOK_PARTS = [(patch(RIG, outline), origin) for outline, origin in BOOKS]
BASE = patch(RIG, [(283,559),(400,562),(525,566),(544,649),(280,649)])


def detached_book(points):
    piece = patch(COLLAPSE, points)
    x, y, u, v = piece.getbbox()
    return piece, ((x+u)/2, (y+v)/2)


FALLING_BOOKS = [
    detached_book([(165,360),(305,366),(307,424),(291,468),(253,513),(174,526),(158,468)]),
]


def book(out, center, angle, mode):
    if mode == "card":
        fill, pale, bounds = (196,75,122), (246,155,189), (46,30)
    elif mode == "bookend":
        fill, pale, bounds = (111,47,35), (232,126,71), (55,49)
    else:
        fill, pale, bounds = (169,68,51), (235,135,85), (56,32)
    dx, dy = bounds
    temp = canvas()
    x, y = PIVOT
    d = ImageDraw.Draw(temp)
    if mode == "bookend":
        d.polygon([(x-52,y+19),(x+39,y+19),(x+53,y+30),(x+52,y+45),(x-52,y+45),
                   (x-60,y+32)], fill, INK, 5)
        d.polygon([(x-46,y+22),(x-39,y-38),(x-16,y-47),(x+11,y+21)], pale, INK, 5)
        d.polygon([(x-16,y-47),(x+1,y-37),(x+27,y+18),(x+11,y+21)], fill, INK, 4)
        d.line((x-38,y+31,x+40,y+31), pale, 5)
    else:
        d.rounded_rectangle((x-dx,y-dy,x+dx,y+dy), 12, fill, INK, 5)
        d.rounded_rectangle((x-dx+9,y-dy+9,x+dx-11,y+dy-10), 7, pale, INK, 3)
        d.line((x-dx+17, y+11, x+dx-19, y+11), fill, 4)
    if mode == "card":
        d.rounded_rectangle((x+12,y-38,x+35,y-23), 4, fill, INK, 3)
    elif mode == "binder":
        d.line((x-dx+8,y-21,x-dx+8,y+20),INK,4)
    onto(out,temp,PIVOT,center,angle)


def puppet(lean, compression, left, right,
           prop=None, opened=False, face=False, scarf=0):
    core, point = body(lean, compression, face, scarf)
    out = canvas()
    lx, ly, la = left
    rx, ry, ra = right
    start_l, start_r = point(341,334), point(494,343)
    end_l, end_r = (start_l[0]+lx, start_l[1]+ly), (start_r[0]+rx, start_r[1]+ry)
    arm(out,start_r,end_r,1,ra,False)
    arm(out,start_l,end_l,-1,la,opened)
    out.alpha_composite(core)
    if prop is not None:
        mode, x, y, angle = prop
        book(out, (x, y), angle, mode)
        onto(out, OPEN_HAND if opened else LEFT_HAND, (302,316) if opened else (253,367),
             end_l, la)
        onto(out, RIGHT_HAND, (550,398), end_r, ra)
    return out


REST_L, REST_R = (-89,33,0), (57,52,0)
HIGH_RELEASE = (222,174)


def pose(lean=0, squish=0, left=REST_L, right=REST_R, prop=None,
         opened=False, face=False, scarf=0):
    return puppet(lean,squish,left,right,prop,opened,face,scarf)


def idle(i):
    breath = [0,1.1,3.8,7.9,13,18.1,22.2,24.9,26,24.9,22.2,18.1,13,7.9,3.8,1.1]
    glove = breath[(i-1)%16]
    scarf = breath[(i-2)%16]
    return pose(0, breath[i], (-89,33+glove*.16,-glove*.05),
                (57,52+glove*.12,glove*.05), scarf=scarf*.085)


def blend_pose(rest, loaded, amount):
    return tuple(a+(b-a)*amount for a,b in zip(rest,loaded))


def push(i):
    if i == 0:
        return idle(0)
    if i == 5:
        return idle(0)
    bob, lift, flare = [
        (12, .05,0), (19,.23,2), (10,.62,3), (-11,1,4), (3,.92,2), (9,.75,1)
    ][i]
    y = 352 - lift*239
    x = 318 + lift*105
    _, _, _, point = chest_pose(4*flare, bob)
    l, r = point(341,334), point(494,343)
    return pose(4*flare,bob,(x-54-l[0],y+13-l[1],-57*lift),
                (x+56-r[0],y+12-r[1],55*lift), None if i >= 4 else ("binder",x,y,4-9*lift))


def load_throw(i, high):
    if high:
        load = [0,.12,.31,.53,.73,.89,.97,1][i]
        lean, squish = -4+32*load, 9-22*load
        x, y = blend_pose((286,363),HIGH_RELEASE,load)
        angles = (-28*load, 33*load)
    else:
        load = [0,.12,.27,.43,.59,.73,.84,.93,.98,1][i]
        lean, squish = -67*load, 13+124*load
        x, y = 293-35*load, 357+203*load
        angles = (8*load, 4*load)
    mode = "card" if high else "binder"
    _, _, _, point = chest_pose(lean,squish)
    l,r = point(341,334),point(494,343)
    offset = 43 if high else 51
    reach = [0,.55,1][min(i,2)]
    left = blend_pose(REST_L,(x-offset-l[0],y+13-l[1],angles[0]),reach)
    right = blend_pose(REST_R,(x+offset-r[0],y+13-r[1],angles[1]),reach)
    return lean*reach,squish*reach,left,right,(mode,x,y,-8*load) if i>=2 else None


def hold_throw(i, high):
    if i == 0:
        return idle(0)
    return pose(*load_throw(i, high))


def throw(i, high):
    lean0, squash0, left0, right0, _ = load_throw(7 if high else 9, high)
    if i == 0:
        return pose(lean0,squash0,left0,right0,opened=True)
    if high:
        lean = [lean0,-4,-36,-40,-28,-15,-5,0][i]
        squash = [squash0,-21,-22,-13,-2,7,8,5][i]
        left = [left0,(-208,-139,-32),(-210,-101,-23),(-181,-56,-14),
                (-146,-16,-6),(-121,11,0),(-104,27,0),(-95,33,0)][i]
        right = [right0,(-210,-95,27),(-181,-38,20),(-148,28,13),
                 (-43,61,9),(37,58,6),(62,53,3),(61,52,0)][i]
    else:
        lean = [lean0,-96,-98,-72,-50,-28,-10,0][i]
        squash = [squash0,132,108,77,49,26,12,5][i]
        left = [left0,(-183,191,-3),(-169,164,9),(-145,134,13),
                (-124,101,14),(-107,71,11),(-95,47,6),REST_L][i]
        right = [right0,(-134,184,9),(-88,155,17),(-36,125,23),
                 (7,96,22),(35,74,14),(51,58,7),REST_R][i]
    return pose(lean,squash,left,right,
                opened=i < 4)


def overflow(i):
    if i == 0:
        return idle(0)
    lean = [0,7,16,24,28,31,29,21,2,-31,-48,-33,-14,0][i]
    squish = [6,20,39,68,86,68,47,20,-13,13,58,38,15,5][i]
    if i < 9:
        x = [300,308,320,325,314,293,264,242,233][i]
        y = [394,385,360,327,291,244,202,170,158][i]
        _, _, _, point = chest_pose(lean,squish)
        l,r = point(341,334),point(494,343)
        return pose(lean,squish,(x-49-l[0],y+20-l[1],-6-6*i),
                    (x+46-r[0],y+19-r[1],6+7*i),("bookend",x,y,i*3-17))
    left = [(-161,-159,-51),(-198,-82,-25),(-160,0,3),(-115,47,7),REST_L][i-9]
    right = [(-211,-156,54),(-183,-69,33),(-87,28,14),(37,61,10),REST_R][i-9]
    if i == 9:
        return pose(2,-13,left,right,opened=True)
    return pose(lean,squish,left,right,opened=i < 12)


def hurt(i):
    return pose(*[(35,33),(46,14),(20,-8),(0,5)][i],
                [(-102,8,-16),(-116,24,-23),(-99,40,-12),REST_L][i],
                [(82,20,-15),(102,33,-22),(78,60,-11),REST_R][i])


def paper_scraps(out, i):
    d = ImageDraw.Draw(out)
    age = i-7
    for x, y, dx, dy, size in [(306,553,-19,-17,11),(490,557,24,-11,12),
                                (392,484,-11,-24,10),(525,585,24,-7,7),
                                (277,534,-23,-9,8),(473,475,14,-22,10)]:
        x += dx*age
        y += dy*age+4*age**2
        a = (dx*.008+age*.52)
        if y >= 627:
            continue
        corners = [(x + u*math.cos(a)-v*math.sin(a), y+u*math.sin(a)+v*math.cos(a))
                   for u,v in [(-size,-4),(size,-4),(size+2,4),(-size+2,5)]]
        drop = max(0,max(v for _,v in corners)-PIVOT[1]+1)
        corners = [(u,v-drop) for u,v in corners]
        d.polygon(corners,PALE,INK,2)
    for j in range(5):
        x = 200+j*86+(age*6 if j>2 else -age*6)
        y = 619 - (j%2)*7 - age*3
        r = max(2, (12-j%3*2) - age)
        d.ellipse((x-r,y-r,x+r,y+r), (227,204,171,max(0,182-age*32)))


def knockout(i):
    if i < 5:
        lean, squish = [(29,32),(56,22),(35,-2),(1,-10),(-51,13)][i]
        return pose(lean,squish,(-98-i*7,21-i*10,-13+i*4),
                    (86+i*6,27-i*12,18+i*4),face=i>1)

    upper = FALLEN_UPPER
    pivot = (414, 338)
    # Chest leads the fall, then rebounds once while lower volumes lag.
    x, y, tilt, sx, sy = [
        (350,365,-20,1.02,1.02),(329,395,-31,1,1),(302,443,-47,1.01,.99),
        (283,515,-64,1.03,.95),(253,562,-77,.99,.84),(253,538,-65,1,1.03),
        (253,558,-74,1,.93),(253,553,-72,1.01,.98),(253,556,-73,1.01,.97)
    ][i-5]
    out = canvas()
    onto(out,BASE,PIVOT,PIVOT,0,1+(.16 if i==9 else .045), .82 if i==9 else .93,
         finish=True, floor=PIVOT[1])
    feet = [
        [(377,414,-10),(404,471,1),(410,535,7)],
        [(382,419,-15),(417,481,13),(439,530,15)],
        [(405,433,-21),(445,496,31),(477,529,23)],
        [(438,458,-28),(493,504,50),(518,536,28)],
        [(477,518,-40),(545,552,59),(570,582,14)],
        [(492,497,-26),(573,544,48),(588,594,7)],
        [(510,534,-15),(600,564,31),(608,593,1)],
        [(521,545,-13),(612,570,22),(615,595,-2)],
        [(523,547,-12),(616,575,20),(619,595,-3)]
    ][i-5]
    for j,(bx,by,bt) in enumerate(feet):
        im, center = BOOK_PARTS[j]
        onto(out,im,center,(bx,by),bt,.96,.94,finish=True,floor=PIVOT[1])
    if i >= 8:
        offset = [(193,487,-8),(169,525,-13),(147,560,-45),(127,576,-67),
                  (131,572,-65),(130,575,-65)][i-8]
        im, center = FALLING_BOOKS[0]
        onto(out,im,center,offset[:2],offset[2],.78,.78,finish=True,floor=PIVOT[1])
        paper_scraps(out,i)
    wrist_l = [(231,335),(214,403),(189,462),(186,521),(164,526),(172,514),
               (176,525),(178,525),(181,525)][i-5]
    wrist_r = [(485,303),(458,329),(437,368),(417,441),(395,526),(399,507),
               (397,526),(399,526),(401,526)][i-5]
    angle = math.radians(tilt)
    head = canvas()
    onto(head,upper,pivot,(x,y),tilt,sx,sy)
    lift = max(0, head.getbbox()[3]-1-PIVOT[1])

    def shoulder(px,py):
        return (x + math.cos(angle)*(px-pivot[0])*sx - math.sin(angle)*(py-pivot[1])*sy,
                min(PIVOT[1]-18, y - lift + math.sin(angle)*(px-pivot[0])*sx
                    + math.cos(angle)*(py-pivot[1])*sy))

    arm(out,shoulder(501,342),wrist_r,1,-tilt*.66,False)
    arm(out,shoulder(342,339),wrist_l,-1,tilt*.43,False)
    out.alpha_composite(head, (0,-lift))
    return out


REELS = {
    "idle": (idle, [1]*16, True),
    "attack_push": (push, [1]*6, False),
    "telegraph_low": (lambda i:hold_throw(i,False), [1]*8+[2,4], False),
    "telegraph_high": (lambda i:hold_throw(i,True), [1]*8, False),
    "attack_throw_low": (lambda i:throw(i,False), [1]*8, False),
    "attack_throw_high": (lambda i:throw(i,True), [1]*8, False),
    "attack_overflow": (overflow, [1]*7+[2,2]+[1]*5, False),
    "hurt": (hurt, [1]*4, False),
    "boss_knockout": (knockout, [2,2,2,2,2,2,2,2,2,2,2,2,4,8], False),
}


def previews(path, name, frames, holds):
    # GIF delay is rounded to centiseconds with a running error, not per cel.
    thumb = (312,255)
    rendered = []
    background = Image.open(BOSS.parent / "bg" / "bg_mid.png").convert("RGBA")
    background = background.crop((900,120,1732,800)).resize(thumb,LANCZOS)
    for frame in frames:
        preview = Image.new("RGBA",thumb,(64,54,69))
        preview.alpha_composite(background)
        preview.alpha_composite(frame.resize(thumb,LANCZOS))
        rendered.append(preview.convert("RGB"))
    font = ImageFont.load_default()
    sheet = Image.new("RGB",(4*thumb[0],math.ceil(len(frames)/4)*(thumb[1]+20)),(39,32,43))
    draw = ImageDraw.Draw(sheet)
    for i, (im, hold) in enumerate(zip(rendered,holds)):
        x = i%4*thumb[0]
        y = i//4*(thumb[1]+20)
        sheet.paste(im,(x,y))
        draw.text((x+6,y+thumb[1]+3), f"{name}  /  {i+1:02}  /  {hold}t", (251,239,216), font=font)
    sheet.save(path / f"stack-{name}-sheet.png")
    ends = np.rint(np.cumsum([0]+holds)*100/FPS).astype(int)
    rendered[0].save(path / f"stack-{name}.gif", save_all=True,
                     append_images=rendered[1:], duration=list(map(int,np.diff(ends)*10)),
                     loop=0, disposal=2)


def export(preview_dir):
    manifest_path = BOSS / "manifest.json"
    manifest = json.loads(manifest_path.read_text())
    clips = manifest["phases"]["stack"]["animations"]
    for name, (draw,holds,loop) in REELS.items():
        frames = []
        entries = []
        for i, hold in enumerate(holds):
            frame = draw(i)
            path = f"stack/{name}_{i+1:04}.png"
            frame.save(BOSS / path,optimize=True)
            frames.append(frame)
            entries.append({"file":path,"pose":name,"hold":hold})
        clips[name] = {"frame_size":SIZE,"frame_count":len(frames),"fps":FPS,"pivot":PIVOT,
                       "loop":loop,"source":"src/animate_stack.py","frames":entries}
        if preview_dir:
            previews(preview_dir,name,frames,holds)
        print(f"{name}: {len(frames)} cels, {sum(holds)} ticks")
    manifest_path.write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--previews", type=Path)
    export(parser.parse_args().previews)
