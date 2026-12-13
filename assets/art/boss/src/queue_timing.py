from functools import lru_cache
from math import cos, radians, sin
from pathlib import Path
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / "fx" / "src"))
from queue_freight import ease, ellipse, group, path, previews, render, star


INK = "#211e24"
BLUE = "#355877"
SHADE = "#223b55"
LIT = "#4b6b88"
PAPER = "#f3e4c5"
CREAM = "#fff4dc"
GOLD = "#e2a749"
SNOW = "#f6f0e9"
RED = "#bb443f"
W, H = 832, 680


def stroke(d, color=INK, width=5):
    return path(d, "none", color, width)


def paint(d, color, width=5):
    return path(d, color, INK, width)


def between(a, b, t):
    return a+(b-a)*t


def ramp(i, a, b):
    return ease((i-a)/(b-a))


def register(art, x, y, rot=0, size=1):
    return group(art, f"translate({x:.3f} {y:.3f}) rotate({rot:.3f}) scale({size:.4f})")


def label(word, size, x, y):
    return ''.join(f'<text x="{x}" y="{y+1.02*size*j}" text-anchor="middle" '
                   f'font-family="DejaVu Sans" font-size="{size}" font-weight="bold" '
                   f'letter-spacing="-1.65" fill="{SHADE}">{line}</text>'
                   for j, line in enumerate(word.split()))


def rivet(x, y, s=1):
    part = ellipse(0, 0, 11, 12, GOLD, INK, 4)
    part += stroke("M-5 1 Q-5-6 1-7", "#f8cd76", 2.8) + stroke("M4-3 Q7 2 2 6", "#9e642e", 2)
    return register(part, x, y, 9, s)


def snow():
    return paint("M-50-15 Q-45-32-27-28 Q-17-43-4-34 Q12-46 23-34 Q35-35 42-25 "
                 "Q57-24 60-13 Q63-4 52-3 Q38-5 33-8 Q21-4 15-9 Q7-6-2-10 "
                 "Q-16-6-24-13 Q-40-9-50-15Z", SNOW, 4.6) + stroke(
                     "M-34-19 Q-25-22-19-20 M8-15 Q15-17 21-14 M34-16 L45-11", "#d5dae0", 3)


@lru_cache
def car(tail, variant):
    art = paint("M-82-99 Q-69-140-33-148 Q4-156 51-137 Q75-128 80-98 "
                "C82-55 76 12 75 38 Q74 60 62 69 C46 81-13 77-43 79 Q-77 76-82 48Z", BLUE)
    art += paint("M-82-92 Q-7-72 79-92 L75 43 Q6 60-80 43Z", PAPER, 4.5)
    art += path("M-80 34 Q3 51 75 35 L75 43 Q4 59-80 43Z", "#d6bfa0", "none")
    art += path("M-74-115 Q-51-145-15-142 Q25-145 57-125 L72-113 "
                "Q-8-101-74-115Z", LIT, "none")
    art += stroke("M-81-96 Q-7-80 78-97 M-72 57 Q-51 68-21 65", SHADE, 6)
    art += path("M-67-113 Q-57-131-44-130 Q-54-125-67-113Z "
                "M44 59 Q62 56 67 47 Q66 60 44 59Z", "#7390a3", "none")
    art += path("M-62 62 Q-35 76 12 74 Q-24 82-53 73Z", SHADE, "none")
    art += stroke("M69-104 Q83-65 74 44 Q72 60 63 68", INK, 5)
    art += stroke("M-75-109 Q-69-93-68-68 L-69 38", "#b2977e", 2.4)
    art += register(snow(), -variant*8, -131, variant*7-4, .95-variant*.075)
    art += rivet(-55, 56, .67) + rivet(53, 53, .72)
    if tail:
        art += paint("M-38-59 L52-61 49 22 Q6 36-39 28Z", CREAM, 3.6)
        art += stroke("M-35 21 L46 16 M-33-53 L45-55", "#b09778", 2)
        art += register(label("FIRST OUT", 24, 3, -23), 0, 0, -4)
    else:
        art += paint("M-37-55 Q-4-70 36-57 L35 18 Q-1 30-39 22Z", SHADE, 4)
        art += path("M-33-50 Q-7-61 27-54 L24 16 Q-8 24-33 18Z", BLUE, "none")
        art += stroke("M-28-40 L-29 12 M-21-49 Q-14-52-4-51", "#587792", 2.8)
    return art


@lru_cache
def engine():
    art = paint("M-67-102 C-58-150-18-176 45-171 Q109-161 176-127 Q201-108 200-73 "
                "C204-23 194 23 197 50 Q194 76 170 88 C126 104 64 91 30 87 Q-46 80-71 50Z", BLUE, 5)
    art += paint("M-67-90 Q83-66 199-63 L197 55 Q86 65-63 38Z", PAPER)
    art += path("M-24 28 Q102 64 193 42 L193 53 Q96 65-31 42Z", "#d7bf9e", "none")
    art += path("M20-149 Q72-174 174-122 L191-100 Q111-111 38-133Z", LIT, "none")
    art += path("M3-114 Q73-105 191-86 L191-79 Q112-91 3-114Z "
                "M181-119 C211-89 207 35 187 73 C195 25 205-77 181-119Z", SHADE, "none")
    art += path("M133-134 Q151-136 170-117 Q150-128 133-134Z "
                "M37 68 Q60 71 88 76 Q63 81 37 68Z", "#7390a3", "none")
    art += path("M-49 61 Q7 85 106 90 Q31 92-27 75Z", SHADE, "none")
    art += register(snow(), 116, -149, 13)
    art += paint("M34-60 L137-40 137 46 34 29Z", CREAM, 4.2)
    art += stroke("M42-55 L130-38 M41 26 L128 40", "#ae8d66", 2.1)
    art += group(label("FIRST IN", 32, 84, -20), "rotate(9 84 -20)")
    art += paint("M161-42 Q180-46 187-35 L183 37 Q174 44 157 42Z", SHADE, 3.5)
    art += stroke("M166-36 L162 33", "#5c7b91", 2.8)
    art += rivet(42, 60) + rivet(161, 66, .84)
    return art


def eye(x, y, h, w):
    lid = path(f"M{x-1} {y-h} c{w*.76} {-h*.12} {w+1} {h*.61} {w+1} {h} "
               f"c0 {h*.6} {-w*.5} {h*1.04} {-w-2} {h} "
               f"c{-w*.64} {-h*.05} {-w*.86} {-h*.55} {-w+2} {-h} "
               f"q0 {-h*.92} {w-1} {-h}Z", INK, "none")
    if h > 9:
        lid += path(f"M{x-w-.5} {y-4} l{w*.71} 6 -{w*.69} 8Z", CREAM, "none")
    return lid


def blink_eye(x, y, w, h, lid, glance):
    if lid == "closed":
        return stroke(f"M{x-w} {y+3} q{w} -10 {2*w} -1", INK, 4.2)
    if lid == "opening":
        return paint(f"M{x-w} {y-17} q{w} -15 {2*w} -5 q0 37 {-w} 36 q{-w} 0 {-w} -31Z", INK, 2)
    if lid == "closing":
        return paint(f"M{x-w} {y-12} q{w} -10 {2*w} -3 q0 29 {-w} 28 q{-w} 0 {-w} -25Z", INK, 2)
    return eye(x+glance, y, h, w)


def face(expression, lid, glance):
    art = paint("M-73-199 C-47-210-20-197 3-169 Q36-132 29-78 Q22-22-30 6 "
                "C-61 20-105 17-128-23 Q-155-57-129-107 Q-122-171-73-199Z", PAPER, 4.6)
    art += path("M-122-72 Q-127-4-69 6 Q-15 12 11-33 Q29-72 23-102 "
                "Q24-29-42-8 Q-100 12-122-72Z", "#e6cba3", "none")
    art += path("M-136-90 Q-151-45-122-15 Q-99 14-67 14 Q-109 16-132-24 Q-154-61-136-90Z", INK, "none")
    art += path("M-111-125 Q-109-155-80-174 Q-102-154-111-125Z "
                "M-27-187 Q-4-183 4-151 Q-9-176-27-187Z", CREAM, "none")
    if expression == "shock":
        art += eye(-108, -117, 14, 8) + eye(-57, -125, 16, 11)
        art += path("M-122-143 Q-114-163-97-153 Q-109-155-122-143Z "
                    "M-78-155 Q-59-180-38-162 Q-58-170-78-155Z", INK, "none")
        art += paint("M-104-51 Q-101-76-76-78 Q-50-84-33-66 Q-28-48-46-43 "
                     "Q-65-46-79-36 Q-102-33-104-51Z", INK, 4)
        art += path("M-95-63 Q-78-81-51-75 L-52-65 Q-78-65-97-55Z", CREAM, "none")
    elif expression == "down":
        art += stroke("M-107-138 Q-98-153-83-143 M-55-155 Q-42-172-25-154", INK, 4)
        art += path("M-114-119 Q-104-120-82-81 L-88-77 Q-103-101-114-119Z "
                    "M-83-122 Q-92-99-113-76 L-116-81 Q-98-107-83-122Z "
                    "M-58-130 Q-48-129-21-89 L-28-84 Q-49-112-58-130Z "
                    "M-24-133 Q-31-111-57-84 L-60-90 Q-42-116-24-133Z", INK, "none")
        art += paint("M-95-42 Q-84-78-56-70 Q-32-65-23-39 Q-32-30-47-39 Q-75-51-95-42Z", INK, 4)
        art += path("M-68-46 Q-57-61-45-56 Q-34-52-31-42 Q-42-37-55-44Z", RED, "none")
    elif expression == "hurt":
        art += stroke("M-108-131 L-83-114 -109-84 M-27-145 L-56-121 -23-98", INK, 8)
        art += paint("M-119-65 Q-87-37-19-67 Q-37-31-70-25 Q-102-23-119-65Z", CREAM, 4)
        art += stroke("M-95-52 L-93-31 M-72-49 L-68-26 M-48-52 L-44-38", INK, 3)
    elif expression in ("look", "call"):
        if expression == "call":
            art += stroke("M-117-125 L-98-111 -116-94 M-38-150 L-65-120 -37-104", INK, 9)
        else:
            art += eye(-107, -115, 25, 11) + eye(-54, -123, 30, 17)
            art += stroke("M-118-150 Q-112-165-95-154 M-73-163 Q-56-188-39-171", INK, 4)
        art += paint("M-119-72 Q-88-49-41-82 Q-56-42-53-22 Q-68 3-86-13 Q-109-31-119-72Z", INK, 5)
        art += path("M-96-23 Q-92-47-69-41 Q-56-24-75-14 Q-86-14-96-23Z", RED, "none")
        art += path("M-115-66 Q-87-52-46-77 L-54-62 Q-81-44-109-52Z", CREAM, "none")
    else:
        art += blink_eye(-107, -119, 11, 29, lid, glance) + blink_eye(-56, -129, 17, 38, lid, glance)
        art += path("M-118-149 Q-110-170-96-153 Q-107-159-118-149Z "
                    "M-77-169 Q-58-192-33-166 Q-57-181-77-169Z", INK, "none")
        art += paint("M-120-76 Q-90-46-38-76 Q-22-87-16-66 Q-24-27-70-21 Q-112-20-120-76Z", CREAM, 4.7)
        art += stroke("M-102-62 L-101-37 M-83-60 L-79-24 M-58-64 L-52-27 M-35-72 L-26-45", INK, 3.7)
        art += stroke("M-128-71 Q-128-80-118-80 M-22-80 Q-8-81-10-67", INK, 3.8)
    art += paint("M-119-84 Q-129-98-137-88 Q-146-73-132-67 Q-124-67-119-73", PAPER, 3.5)
    return art


@lru_cache
def hat():
    art = paint("M-47-28 Q-50-76-6-81 Q23-83 42-59 L52-11 Q7 0-47-28Z", BLUE, 5)
    art += path("M-44-52 Q-35-81-7-77 Q17-75 32-60 Q7-67-14-64Z", LIT, "none")
    art += paint("M-45-42 Q4-37 49-23 L52-11 Q11-13-46-27Z", GOLD, 4.3)
    art += paint("M-46-28 Q-74-41-84-25 Q-93-11-63-3 Q-15 0 34 15 Q59 21 56 4 "
                 "Q47-11 16-15Z", SHADE, 5.2)
    art += stroke("M-79-22 Q-51-20-22-9 M7-2 L25 3", "#607f97", 3)
    art += paint("M44-38 Q41-62 48-68 L47-78 Q64-66 65-61 Q76-67 78-59 "
                 "L91-57 Q78-49 76-43 Q62-39 52-29Z", "#407457", 3.7)
    art += stroke("M49-42 Q64-53 78-54 M53-46 L54-60", "#8aa174", 2.2)
    for x, y in ((43,-37),(51,-45),(55,-32)):
        art += ellipse(x, y, 6.1, 6.3, RED, INK, 2.3)
        art += ellipse(x-1.4, y-2, 1.4, 1.4, "#ee8274")
    return art


def tie():
    return (paint("M-2-9 Q-31-33-46-22 Q-54-10-44 15 Q-37 23-5 9 "
                  "Q8 19 28 18 Q45 18 43-3 Q44-26 30-24 Q12-21-2-9Z", RED, 4.4)
            + stroke("M-14-4 L-34-13 M-17 6 L-35 12 M12-4 L30-11", "#813631", 3)
            + paint("M-9-11 Q3-15 10-9 L9 11 Q-2 15-11 8Z", "#c95045", 3.6))


def rubber(d, width=24):
    return stroke(d, INK, width) + stroke(d, "#39313a", width*.27)


def boot(x, floor, rot=0, size=1):
    art = paint("M-14-45 Q-42-48-52-25 Q-66-3-33 3 Q-5 10 27 1 "
                "Q49-8 34-31 Q25-44 6-42 Q-1-35-14-45Z", PAPER, 5)
    art += path("M-55-15 Q-45-4-19-4 Q17 2 37-10 L36-2 Q-2 13-37 2Z", INK, "none")
    art += stroke("M-47-24 Q-37-38-22-38", CREAM, 4) + stroke("M-11-45 Q1-33 16-39", "#967454", 4)
    return register(art, x, floor, rot, size)


@lru_cache
def fist(opened=False):
    if opened:
        art = paint("M20-34 Q24-59 10-62 Q-3-64-8-43 Q-15-57-31-49 Q-40-43-33-30 "
                    "Q-51-32-53-21 Q-57-9-41-2 Q-48 12-37 24 Q-25 36 4 26 Q25 14 20-34Z", CREAM, 5)
        art += stroke("M-33-30 Q-25-24-17-28 M-42-2 Q-31-4-26 2 M-9-40 Q-9-28 2-24", "#92785f", 3.3)
    else:
        art = paint("M25-28 Q3-53-20-43 Q-44-40-50-15 Q-59 8-37 27 Q-23 37-9 28 "
                    "Q6 35 20 21 Q32 19 37 1 Q40-10 25-28Z", CREAM, 5)
        art += stroke("M-31 16 Q-20 2-5 7 M-14 26 Q-10 17 0 14 M8 24 Q16 17 16 8 "
                      "M-13-10 Q1-12 11-5", "#92785f", 3.3)
    return art


def glove(x, y, angle, s=1, opened=False):
    return register(fist(opened), x, y, angle, s)


def paint_train(head, wagons, feet, *, expression="grin", lid="open", glance=0, hands=None,
                loose_hat=None, props="", front_open=False):
    x, y, angle = head
    ax, ay, bx, by = hands or (x-110, y+49, x+90, y+96)
    art = ""
    for (cx, cy, cr, size), (fx, fy, fa) in reversed(list(zip(wagons, feet[2:]))):
        art += rubber(f"M{cx} {cy+35} Q{fx-13} {fy-70} {fx} {fy-30}", 23*size)
        art += boot(fx, fy, fa, .83*size)
    art += rubber(f"M{x+56} {y+47} Q{x+83} {y+79} {bx} {by}", 22)
    for (fx, fy, fa), hx in zip(feet[:2], (x-48, x+93)):
        art += rubber(f"M{hx} {y+52} Q{fx-15} {(fy+y)/2+37} {fx} {fy-29}", 25)
        art += boot(fx, fy, fa, 1.02)
    for j, (cx, cy, cr, s) in reversed(list(enumerate(wagons))):
        art += register(car(j == 2, j), cx, cy, cr, s)
    unit = engine()
    if loose_hat is None:
        unit += register(hat(), -14, -192)
    unit += face(expression, lid, glance)
    unit += register(tie(), -39, 22, 6)
    art += register(unit, x, y, angle)
    art += rubber(f"M{x-65} {y+36} Q{x-114} {(y+ay)/2+44} {ax} {ay}", 27)
    art += glove(bx, by, 14, .86) + glove(ax, ay, -15, .91, front_open)
    if loose_hat:
        art += register(hat(), *loose_hat)
    return art + props


def base_feet():
    return [(168, 617, -5), (318, 625, 5), (444, 608, -3), (551, 593, -5), (657, 573, -9)]


def idle(i):
    wagons = [(451,454,-2,1), (552,443,-2,.94), (648,431,-2,.88)]
    lid = {8:"closing", 9:"closed", 10:"opening"}.get(i, "open")
    glance = (0, -1, -2, -4, -6, -7, -8, -9, 0, 0, 0, 5, 4, 3, 2, 1)[i]
    return paint_train((249,430,0), wagons, base_feet(), lid=lid, glance=glance,
                       hands=(140,492,333,535))


def active(load, shove=0, tail=0, hit=0, step=0, look=False, grip=0):
    x = 249+19*load-39*shove+24*hit
    y = 430+28*load-8*shove+17*hit
    wagons = [(cx+dx*load-21*shove+14*hit, cy+dy*load-32*tail*(j/2)**2-8*hit*j,
               r+dr*load-29*tail*(j/2)**2, s)
              for j, (cx,cy,r,s,dx,dy,dr) in enumerate(((451,454,-2,1,6,15,5), (552,443,-2,.94,-5,30,-3),
                                                       (648,431,-2,.88,-32,31,-12)))]
    feet = base_feet()
    feet[0] = (168+57*load-55*shove-22*step, 617-27*load-14*step, -5+16*load-18*step)
    feet[1] = (318+14*load+16*hit, 625, 5)
    expression = "hurt" if hit > .18 else "call" if look or shove > .25 or load > .79 else "look" if load > .3 else "grin"
    return paint_train((x,y,14*load-12*shove+12*hit),
                       wagons, feet, expression=expression,
                       hands=(140+51*load-65*shove+16*hit+4*grip, 492-94*load+21*shove-35*hit-7*grip,
                              333+16*load-23*shove, 535-29*load+32*shove-22*hit),
                       front_open=shove > .13 or (look and load > .70))


def telegraph(i):
    return active([0,.09,.24,.43,.64,.82,.95,1][i], look=i >= 6)


def release(i):
    if i in (0, 6):
        return telegraph(7)
    if i < 6:
        return active(1, look=True, grip=(.24,.65,1,.72,.26)[i-1])
    if i == 11:
        return idle(0)
    load, shove, tail, step = (
        (.73,.30,.12,.28),
        (.29,.77,.52,.74),
        (.04,.60,.76,.57),
        (0,.20,.32,.20),
    )[i-7]
    return active(load, shove, tail, step=step, look=i < 10)


def hurt(i):
    return active(0, shove=(0,0,0,0,.035,.01)[i], tail=(.17,.34,.26,.12,.04,0)[i],
                  hit=(.54,1,.81,.55,.28,.08)[i])


def transition(i):
    if i == 11:
        return idle(0)
    s = ramp(i,0,11)
    drop = ramp(i,1,10)
    head = (between(409,249,s), between(284,430,drop), between(8,0,s))
    wagons = [(between(a,b,ramp(i,j,10+j*.32)), between(c,d,ramp(i,j,10+j*.32)),
               between(rot,-2,ramp(i,j,10+j*.32)), size)
              for j,(a,b,c,d,rot,size) in enumerate(((419,451,386,454,7,1),
                   (425,552,495,443,-3,.94),(471,648,536,431,-9,.88)))]
    start = [(367,400,-22),(486,407,20),(340,512,-25),(401,626,7),(506,631,-6)]
    feet = [(between(a,d,s), between(b,e,drop), between(c,f,drop))
            for (a,b,c),(d,e,f) in zip(start,base_feet())]
    hands = (between(305,140,s), between(279,492,drop), between(530,333,s), between(266,535,drop))
    return paint_train(head, wagons, feet, hands=hands, front_open=i < 5)


def at(i, knots):
    for (a, start), (b, end) in zip(knots, knots[1:]):
        if i <= b:
            return between(start, end, ramp(i, a, b))
    return knots[-1][1]


def loose_ticket(i, delay, start, end, turn):
    if i <= delay:
        return ""
    t = min(1, (i-delay)/(34-delay))
    x = between(start[0], end[0], t)
    y = between(start[1], end[1], t*t) - 110*t*(1-t)
    angle = between(-18, turn, t)
    art = paint("M-20-10 Q-7-8 18-13 L20 11 Q1 6-17 14Z", CREAM, 2.8)
    art += stroke("M-11-4 Q0-4 9-7 M-9 3 Q-3 4 3 1 M12-4 L13 4", "#bc8151", 1.7)
    return register(art, x, y, angle)


def knockout(i):
    snap = at(i, [(0,.13),(3,1),(6,.44),(10,0)])
    sink = at(i, [(0,0),(5,0),(12,.57),(19,1)])
    head = (249+23*snap-13*sink, 430+12*snap+108*sink, 14*snap-24*sink)
    feet = base_feet()
    wagons = []
    for j, (cx, cy, fx, fy, size, final_x, final_y, final_r) in enumerate((
            (451,454,444,608,1,419,499,22), (552,443,551,593,.94,515,516,-23),
            (648,431,657,573,.88,628,536,16))):
        delay = 3*j
        buckle = at(i-delay, [(0,0),(5,0),(9,.57),(16,1)])
        lift = at(i-delay, [(0,0),(4,0),(10,1),(16,0)])
        kick = at(i-delay, [(0,0),(5,0),(11,1),(16,.18),(20,.08),(24,0)])
        wagons.append((between(cx, final_x, buckle)+14*snap*(1-j*.25),
                       between(cy, final_y, buckle)-28*lift, -2+final_r*buckle+26*lift*(-1)**j, size))
        feet[j+2] = (fx+(8+5*j)*buckle+23*kick, between(fy,621,buckle)-56*kick, -4+22*buckle+41*kick)
    feet[0] = (168-24*sink+29*snap, between(617,623,sink)-21*snap, -5-19*snap+5*sink)
    feet[1] = (318+25*sink, 625-19*snap, 5+29*sink)
    ax, ay = 140+21*snap-21*sink, 491-56*snap+103*sink
    bx, by = 333+24*snap+5*sink, 535-26*snap+64*sink
    hat_t = max(0, min(1, (i-3)/20))
    loose_hat = None
    if i >= 3:
        r = radians(14)
        hat_x = 272-14*cos(r)+192*sin(r)
        hat_y = 442-14*sin(r)-192*cos(r)
        hx = between(hat_x, 110, 1-(1-hat_t)**2)
        hy = between(hat_y, 604, hat_t**2) - 415*hat_t*(1-hat_t)
        spin = 14-398*hat_t
        if i >= 23:
            hx = at(i, [(23,110),(31,104),(35,102)])
            hy = at(i, [(23,604),(26,580),(32,604)])
            spin = at(i, [(23,-384),(32,-393),(35,-394)])
        loose_hat = (hx,hy,spin)
    props = loose_ticket(i, 9, (337,443), (199,612), -391)
    props += loose_ticket(i, 11, (497,420), (552,624), 394)
    props += loose_ticket(i, 13, (616,387), (725,613), 376)
    if 2 <= i < 12:
        t = (i-2)/10
        props += group(star(157-22*t,319-19*t,13, "#ffe39a")
                       + star(131-15*t,351+15*t,7, "#efbe71"), alpha=1-t)
    expression = "shock" if i < 2 else "down"
    return paint_train(head, wagons, feet, expression=expression, front_open=5 <= i < 20,
                       hands=(ax,ay,bx,by), loose_hat=loose_hat, props=props)


CLIPS = {
    "transition": (transition, [1]*12, False),
    "idle": (idle, [1]*16, True),
    "telegraph": (telegraph, [1, 1, 1, 1, 1, 1, 2, 6], False),
    "attack_enqueue": (release, [1]*12, False),
    "hurt": (hurt, [1]*6, False),
    "boss_knockout": (knockout, [1]*35 + [7], False),
}


def main():
    preview_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else None
    names = sys.argv[2:] or CLIPS
    manifest = ROOT / "manifest.json"
    data = json.loads(manifest.read_text())
    for key in names:
        make, holds, loop = CLIPS[key]
        frames, images = [], []
        for i, hold in enumerate(holds):
            relative = f"queue/{key}_{i+1:04d}.png"
            im = render(W, H, make(i), 2)
            im.save(ROOT / relative, optimize=True)
            images.append(im)
            frames.append({"file": relative, "pose": f"{key} {i+1:02d}", "hold": hold})
        data["phases"]["queue"]["animations"][key] = {
            "frame_size": [W, H], "frame_count": len(holds), "fps": 24, "pivot": [416, 630],
            "loop": loop, "source": "src/queue_timing.py", "frames": frames,
        }
        if preview_dir:
            previews(preview_dir, f"queue_{key}", images, holds, loop, (252, 206))
    manifest.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
