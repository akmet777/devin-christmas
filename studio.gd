extends Node2D

const INK := Color("#1a1423")
const CREAM := Color("#f4ead5")
const GOLD := Color("#ffd97a")
const RED := Color("#d9433f")
const PINK := Color("#ff5fa8")
const NAVY := Color("#22305a")
const GREEN := Color("#3d6b4f")
const BLUE := Color("#3f5f9c")
const ART := "res://assets/art/"
const PLAY := Rect2(93, 364, 271, 49)
const LOADOUT := [Rect2(93, 285, 218, 29), Rect2(93, 322, 218, 29)]
const PRIMARY := Rect2(284, 374, 188, 46)
const SECONDARY := Rect2(488, 374, 188, 46)

var game: Node2D
var art := {}
var snow := PackedVector2Array()
var display_font: Font


func _ready() -> void:
	scale = Vector2(2, 2)
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Georgia", "Liberation Serif", "DejaVu Serif"])
	font.font_weight = 800
	display_font = font
	for key in ["arena", "bootsy", "stack", "queue", "binary_tree", "title", "paper"]:
		var path: String = ART + key + ".png"
		if ResourceLoader.exists(path, "Texture2D"):
			art[key] = load(path)
	var rng := RandomNumberGenerator.new()
	rng.seed = 451
	for i in 94:
		snow.append(Vector2(rng.randf_range(0, 960), rng.randf_range(0, 450)))


func click(p: Vector2) -> void:
	match game.state:
		"title":
			if PLAY.has_point(p):
				game.start_fight()
			for i in LOADOUT.size():
				if LOADOUT[i].has_point(p):
					game.edit_slot = i
					game.cycle_weapon(i, -1 if p.x < LOADOUT[i].position.x + 28 else 1)
		"pause", "dead", "grade":
			if PRIMARY.has_point(p):
				if game.state == "pause":
					game.state = "fight"
				else:
					game.start_fight()
			if SECONDARY.has_point(p):
				game.state = "title"


func _draw() -> void:
	var title_screen: bool = game.state == "title"
	background()
	if title_screen:
		hero(Vector2(671, 452), 1, 3.6, true)
		title()
	else:
		var jitter: Vector2 = Vector2(sin(game.clock * 93), cos(game.clock * 78)) * game.shake
		draw_set_transform(jitter)
		fight()
		draw_set_transform(Vector2.ZERO)
		hud()
		if game.state in ["pause", "dead", "grade"]:
			dialog()


func background() -> void:
	if art.has("arena"):
		draw_texture_rect(art.arena, Rect2(0, 0, 960, 540), false)
	else:
		draw_rect(Rect2(0, 0, 960, 540), Color("#262b46"))
		for i in 15:
			draw_rect(Rect2(0, i * 30, 960, 31), Color("#283148").lerp(Color("#754e47"), float(i) / 14))
		for x in [100, 316, 532, 748]:
			draw_arc(Vector2(x + 56, 158), 64, PI, TAU, 50, Color("#4d353d"), 17, true)
			draw_circle(Vector2(x + 56, 158), 55, Color("#97aac9"))
			draw_rect(Rect2(x, 157, 112, 233), Color("#4d353d"))
			draw_rect(Rect2(x + 5, 156, 102, 225), Color("#97aac9"))
			draw_circle(Vector2(x + 57, 150), 43, Color("#b5c9dc"))
			draw_circle(Vector2(x + 65, 116), 17, Color("#ebe2bb"))
			for j in 5:
				var w: float = 18 + (j % 3) * 5
				var h: float = 25 + (j * 23) % 49
				var b := Vector2(x + 5 + j * 20, 346)
				draw_rect(Rect2(b - Vector2(0, h), Vector2(w, h + 35)), Color("#60748f"))
				draw_colored_polygon(PackedVector2Array([b - Vector2(1, h), b + Vector2(w * 0.5, -h - 14), b + Vector2(w + 1, -h)]), Color("#dbe6f0"))
				for k in 3:
					draw_rect(Rect2(b + Vector2(6, -h + 9 + k * 12), Vector2(4, 6)), Color("#e8c984"))
			draw_line(Vector2(x + 56, 104), Vector2(x + 56, 384), Color("#57444e"), 7, true)
			draw_line(Vector2(x + 4, 200), Vector2(x + 108, 200), Color("#57444e"), 6, true)
			draw_line(Vector2(x + 4, 294), Vector2(x + 108, 294), Color("#57444e"), 6, true)
		for i in 96:
			var x := float(i * 10)
			var y := 20 + sin(x / 69.0) * 12
			draw_line(Vector2(x, y), Vector2(x + 10, 20 + sin((x + 10) / 69) * 12), GREEN, 7, true)
			if i % 2 == 0:
				draw_circle(Vector2(x, y + 4), 2.4, GOLD if i % 4 == 0 else RED)
		draw_rect(Rect2(0, 399, 960, 51), Color("#50333b"))
		draw_line(Vector2(0, 405), Vector2(960, 405), Color("#ae7652"), 5)
		draw_rect(Rect2(0, 450, 960, 90), Color("#855e50"))
		draw_line(Vector2(0, 450), Vector2(960, 450), INK, 5)
		for i in 17:
			var x := float(i * 64)
			draw_line(Vector2(x, 452), Vector2((x - 480) * 1.65 + 480, 540), Color("#674245"), 2)
		draw_line(Vector2(0, 473), Vector2(960, 473), Color("#ad7960"), 2)
		draw_line(Vector2(0, 502), Vector2(960, 502), Color("#674245"), 2)
	for i in snow.size():
		var p := Vector2(fposmod(snow[i].x + sin(game.clock * 0.6 + i) * 17, 960),
			fposmod(snow[i].y + game.clock * (12 + (i % 5) * 4), 448))
		draw_circle(p, 0.7 + (i % 7) * 0.25, Color(0.91, 0.94, 1.0, 0.36 + (i % 4) * 0.08))


func title() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.055, 0.044, 0.09, 0.24))
	plate(Rect2(52, 56, 498, 413), CREAM, 9)
	draw_rect(Rect2(67, 70, 467, 386), Color("#b68c67"), false, 1.0)
	if art.has("title"):
		draw_texture_rect(art.title, Rect2(82, 91, 435, 153), false)
	else:
		label("E L T E   •   W I N T E R   T E R M   P I C T U R E S", Vector2(93, 105), 13, RED)
		label("Crunch Before", Vector2(88, 167), 60, INK, true)
		label("Christmas", Vector2(90, 226), 72, INK, true)
	label("01   /   DATA STRUCTURES", Vector2(94, 256), 17, RED)
	for i in LOADOUT.size():
		var r: Rect2 = LOADOUT[i]
		plate(r, GOLD if game.edit_slot == i else Color("#e1d1b7"), 2)
		label("‹   %s   ›" % game.WEAPONS[game.loadout[i]], r.position + Vector2(12, 20), 15, INK)
	button(PLAY, "START EXAM", RED)
	label("ENTER / A   •   SELECT", Vector2(95, 438), 12, NAVY)
	plate(Rect2(592, 461, 279, 32), NAVY, 3)
	label("B O O T S Y   •   C S   S T U D E N T", Vector2(613, 482), 13, CREAM)
	center("MOVE  WASD / ↑↓←→       JUMP / PARRY  Z       SHOOT  X       DASH  C       AIM LOCK  SHIFT       SWAP  Q       EX  V", Vector2(480, 522), 13, CREAM)


func fight() -> void:
	oval(Vector2(game.position_in_arena.x, 451), Vector2(25, 5), Color(0.09, 0.05, 0.1, 0.45))
	boss()
	for item in game.tower:
		var p := Vector2(664, 430 - item.tier * 32)
		plate(Rect2(p - Vector2(16, 14), Vector2(32, 28)), PINK if item.pink else RED, 3)
		center(str(item.tier + 1), p + Vector2(0, 5), 15, INK)
	for e in game.enemies:
		var c := PINK if e.pink else RED
		if e.kind in ["block", "node"]:
			var half := Vector2(e.radius, e.radius)
			plate(Rect2(e.p - half, half * 2), c, 3)
			draw_circle(e.p + Vector2(-7, -3), 3, CREAM)
			draw_circle(e.p + Vector2(2, -3), 3, CREAM)
			if e.kind == "node":
				for k in [-1, 1]:
					var tilt: float = sin(e.age * 19 + k) * 7
					draw_line(e.p + Vector2(k * 8, 15), e.p + Vector2(k * 8 + tilt, 24), INK, 4, true)
		else:
			draw_line(e.p, e.p - e.v.normalized() * 21.0, c.darkened(0.2), 7, true)
			token(e.p, e.radius, c)
			draw_circle(e.p - Vector2(4, 4), e.radius * 0.25, CREAM)
	for s in game.shots:
		var c: Color = game.COLORS[s.weapon]
		draw_line(s.p - s.v.normalized() * s.radius * 2.4, s.p, c, 3, true)
		token(s.p, s.radius, c)
	if game.invulnerable <= 0 or int(game.clock * 19) % 2 == 0:
		hero(game.position_in_arena, game.facing, 1.0, false)
	for e in game.effects:
		var c: Color = e.color
		c.a = minf(1.0, e.life * 6)
		draw_circle(e.p, e.r * minf(1.0, e.life * 10), c)
	if game.muzzle > 0:
		var point: Vector2 = game.position_in_arena - Vector2(0, 47) + game.aim * 29.0
		star(point, 18 * game.muzzle / 0.085, GOLD)
	if game.intro > 0 and game.state == "fight":
		ribbon("READY?" if game.phase == 0 and game.intro > 0.66 else ("EXAM START!" if game.phase == 0 else "NEXT QUESTION!"))
	if game.state == "knockout":
		ribbon("KNOCKOUT!")


func hero(p: Vector2, direction: float, size: float, pose: bool) -> void:
	var t := floorf(game.clock * 12) / 12
	var gait := sin(t * 22) * clampf(absf(game.motion.x) / 285.0, 0.0, 1.0)
	var bounce := sin(t * 8) * 2.4
	var sx := 1.22 if game.dash > 0 and not pose else 1.0
	draw_set_transform(p + Vector2(0, bounce), 0, Vector2(direction * size * sx, size / sx))
	if art.has("bootsy"):
		draw_texture_rect(art.bootsy, Rect2(-58, -101, 116, 104), false)
		draw_set_transform(Vector2.ZERO)
		return
	curve(PackedVector2Array([Vector2(-15, -31), Vector2(-26, -23), Vector2(-41, -26 + gait * 5), Vector2(-47, -37 + bounce)]), 5, INK)
	plate(Rect2(-53, -41 + bounce, 11, 8), BLUE, 2)
	for k in [-1, 1]:
		var foot := Vector2(k * 9 + gait * k * 12, -4 - absf(gait) * (4 if k * gait > 0 else 0))
		curve(PackedVector2Array([Vector2(k * 7, -29), Vector2(k * 5 - gait * 4, -15), foot]), 6, INK)
		oval(foot + Vector2(4, 0), Vector2(11, 5.6), INK)
		oval(foot + Vector2(5, -1), Vector2(8.5, 3.4), CREAM)
	token(Vector2(0, -34), 17, BLUE)
	curve(PackedVector2Array([Vector2(-12, -39), Vector2(-21, -29 + gait * 4), Vector2(-25, -33 + gait * 5)]), 6, INK)
	token(Vector2(-25, -33 + gait * 5), 6.8, CREAM)
	var glove := Vector2(23, -43 if pose else -43 + game.aim.y * 11)
	curve(PackedVector2Array([Vector2(12, -39), Vector2(16, -30), glove]), 7, INK)
	token(glove, 8, CREAM)
	draw_line(glove, glove + Vector2(16, -4 if pose else game.aim.y * 10), INK, 7, true)
	draw_line(glove + Vector2(3, 0), glove + Vector2(15, -4 if pose else game.aim.y * 10), GOLD, 3, true)
	plate(Rect2(-22, -78, 45, 37), CREAM, 3)
	plate(Rect2(-18, -74, 34, 27), Color("#487665"), 2)
	for k in [-1, 1]:
		var e := Vector2(1 + k * 7, -62)
		oval(e, Vector2(4.4, 7), CREAM)
		draw_colored_polygon(PackedVector2Array([e, e + Vector2(5, -4), e + Vector2(6, 1)]), Color("#487665"))
	draw_arc(Vector2(3, -58), 7, 0.18, PI - 0.08, 10, INK, 1.8, true)
	oval(Vector2(-6, -81), Vector2(21, 13), INK)
	oval(Vector2(-6, -82), Vector2(18, 10), RED)
	draw_line(Vector2(-25, -78), Vector2(14, -80), INK, 7, true)
	draw_line(Vector2(-23, -79), Vector2(13, -81), Color("#f08a61"), 3, true)
	token(Vector2(-14, -95), 6, CREAM)
	draw_line(Vector2(-20, -42), Vector2(10, -40), INK, 9, true)
	draw_line(Vector2(-20, -42), Vector2(10, -40), RED, 5, true)
	draw_line(Vector2(-13, -42), Vector2(-31, -45 + gait * 6), RED, 5, true)
	draw_set_transform(Vector2.ZERO)


func boss() -> void:
	var p: Vector2 = game.BOSS + Vector2(0, sin(game.clock * 5) * 5)
	var key: String = ["stack", "queue", "binary_tree"][game.phase]
	if art.has(key):
		draw_texture_rect(art[key], Rect2(p - Vector2(133, 162), Vector2(266, 290)), false, CREAM if game.flash > 0 else Color.WHITE)
		return
	var color: Color = [Color("#ae724f"), BLUE, GREEN][game.phase]
	if game.flash > 0:
		color = color.lerp(CREAM, 0.69)
	var anticipation: bool = game.attack_time > 0.19 and game.attack_time < (0.52 if game.phase == 1 else 0.76)
	oval(p + Vector2(8, 134), Vector2(103, 10), Color(0.08, 0.04, 0.08, 0.48))
	for k in [-1, 1]:
		curve(PackedVector2Array([p + Vector2(k * 45, 46), p + Vector2(k * 45, 90), p + Vector2(k * 71, 122)]), 15, INK)
		oval(p + Vector2(k * 69, 125), Vector2(31, 14), INK)
		oval(p + Vector2(k * 69, 121), Vector2(24, 8), CREAM)
		curve(PackedVector2Array([p + Vector2(k * 58, 4), p + Vector2(k * 111, 45), p + Vector2(k * 115, -10 if anticipation else 35)]), 14, INK)
		token(p + Vector2(k * 115, -10 if anticipation else 35), 17, CREAM)
	if game.phase == 0:
		for i in 3:
			plate(Rect2(p + Vector2(-75 + i * 7, 26 - i * 51), Vector2(150 - i * 14, 53)), color.lightened(i * 0.065), 6)
			draw_line(p + Vector2(-55 + i * 7, 66 - i * 51), p + Vector2(55 - i * 7, 66 - i * 51), CREAM.darkened(0.26), 3)
	elif game.phase == 1:
		plate(Rect2(p - Vector2(82, 80), Vector2(164, 154)), color, 9)
		for k in [-1, 1]:
			token(p + Vector2(k * 90, -39), 19, GOLD)
		draw_line(p + Vector2(-61, 52), p + Vector2(60, 52), GOLD, 9, true)
	else:
		plate(Rect2(p - Vector2(27, 25), Vector2(54, 119)), Color("#79513e"), 6)
		for k in [-1, 1]:
			token(p + Vector2(k * 47, -39), 52, color)
		token(p + Vector2(0, -72), 61, color)
	for k in [-1, 1]:
		var e := p + Vector2(k * 23, -43)
		oval(e, Vector2(17, 23), INK)
		oval(e, Vector2(14, 20), CREAM)
		oval(e - Vector2(5, -2), Vector2(6, 12), INK)
		draw_line(e + Vector2(-14, -23), e + Vector2(14, -23 + k * (8 if anticipation else -5)), INK, 5, true)
	oval(p + Vector2(0, 3), Vector2(29, 7 if anticipation else 14), INK)
	draw_line(p + Vector2(-18, 0), p + Vector2(18, 0), CREAM, 6, true)
	if anticipation:
		star(p + Vector2(-112, -38), 15, GOLD)


func hud() -> void:
	plate(Rect2(24, 24, 198, 59), NAVY, 4)
	label("H P", Vector2(40, 48), 14, CREAM)
	for i in 3:
		star(Vector2(92 + i * 25, 45), 10, RED if i < game.hp else Color("#6f647d"))
	label(game.WEAPONS[game.loadout[game.selected]], Vector2(40, 69), 14, GOLD)
	plate(Rect2(322, 24, 316, 63), CREAM, 4)
	center("1–1   /   " + game.PHASES[game.phase], Vector2(480, 49), 19, NAVY)
	draw_rect(Rect2(344, 61, 272, 10), INK)
	draw_rect(Rect2(346, 63, 268 * game.progress(), 6), RED)
	plate(Rect2(752, 24, 184, 59), NAVY, 4)
	for i in 5:
		plate(Rect2(766 + i * 26, 35, 20, 34), GOLD if i < floori(game.cards) else Color("#6f647d"), 2)
		center("A", Vector2(776 + i * 26, 58), 15, INK, true)
	label("EX", Vector2(903, 55), 14, CREAM)
	center("E L T E   U N I V E R S I T Y    •    W I N T E R   E X A M I N A T I O N S", Vector2(480, 515), 13, CREAM)


func dialog() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.05, 0.04, 0.08, 0.70))
	if art.has("paper"):
		draw_texture_rect(art.paper, Rect2(244, 110, 472, 338), false)
	else:
		plate(Rect2(244, 110, 472, 338), CREAM, 10)
		draw_rect(Rect2(259, 125, 442, 307), Color("#b68c67"), false)
	center("E L T E   •   E N D T E R M   E X A M", Vector2(480, 158), 14, RED)
	match game.state:
		"pause":
			center("Intermission", Vector2(480, 234), 60, INK, true)
			center("The exam clock is paused.", Vector2(480, 285), 19, NAVY)
			button(PRIMARY, "RESUME", RED)
			button(SECONDARY, "TITLE", NAVY)
		"dead":
			center("See Me After Class", Vector2(480, 233), 52, INK, true)
			center("EXAM PROGRESS  •  %d%%" % int(game.progress() * 100), Vector2(480, 276), 16, NAVY)
			draw_rect(Rect2(314, 293, 332, 15), INK)
			draw_rect(Rect2(317, 296, 326 * game.progress(), 9), RED)
			button(PRIMARY, "RETRY", RED)
			button(SECONDARY, "TITLE", NAVY)
		"grade":
			center("Exam Results", Vector2(480, 217), 55, INK, true)
			center("TIME %.1fs    •    HITS %d    •    PARRIES %d" % [game.elapsed, 3 - game.hp, game.parries], Vector2(480, 255), 16, NAVY)
			center(game.grade(), Vector2(480, 343), 83, RED, true)
			button(PRIMARY, "RETRY", NAVY)
			button(SECONDARY, "CONTINUE", RED)


func ribbon(value: String) -> void:
	plate(Rect2(270, 170, 420, 100), NAVY, 8)
	center(value, Vector2(480, 238), 62, GOLD, true)


func button(r: Rect2, value: String, color: Color) -> void:
	plate(r, color.lightened(0.14) if r.has_point(get_local_mouse_position()) else color, 4)
	center(value, r.get_center() + Vector2(0, 6), 19, CREAM)


func plate(r: Rect2, color: Color, width: float) -> void:
	var a := r.position
	var b := r.end
	var n := minf(r.size.y * 0.18, 8.0)
	var points := PackedVector2Array([a + Vector2(n, 0), Vector2(b.x - n, a.y + 0.5),
		Vector2(b.x, a.y + n), b - Vector2(0, n), b - Vector2(n, 0),
		Vector2(a.x + n * 0.7, b.y - 0.5), Vector2(a.x, b.y - n), a + Vector2(0, n)])
	draw_colored_polygon(points, color)
	points.append(points[0])
	draw_polyline(points, INK, width, true)


func token(p: Vector2, radius: float, color: Color) -> void:
	draw_circle(p, radius + 2.0, INK, true, -1, true)
	draw_circle(p, radius, color, true, -1, true)


func oval(p: Vector2, radii: Vector2, color: Color) -> void:
	draw_ellipse(p, radii.x, radii.y, color, true, -1.0, true)


func curve(points: PackedVector2Array, width: float, color: Color) -> void:
	draw_polyline(points, color, width, true)
	for p in points:
		draw_circle(p, width * 0.5, color, true, -1, true)


func star(p: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(p + Vector2.from_angle(-PI / 2 + TAU * i / 10) * radius * (1.0 if i % 2 == 0 else 0.46))
	draw_colored_polygon(points, color)


func label(value: String, p: Vector2, size: int, color: Color, display: bool = false) -> void:
	draw_string(display_font if display else ThemeDB.fallback_font, p, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func center(value: String, p: Vector2, size: int, color: Color, display: bool = false) -> void:
	var font := display_font if display else ThemeDB.fallback_font
	label(value, p - Vector2(font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5, 0), size, color, display)
