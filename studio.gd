extends Node2D

const INK := Color("#21172c")
const SHADOW := Color("#34233e")
const PAPER := Color("#f9dfb6")
const LIGHT := Color("#fff0ce")
const GOLD := Color("#ffcc72")
const RED := Color("#e85751")
const DARK_RED := Color("#9b384c")
const PINK := Color("#ff5fa8")
const MINT := Color("#83d3b4")
const SLATE := Color("#635573")
const DISPLAY := preload("res://assets/fonts/Silkscreen-Regular.ttf")
const BODY := preload("res://assets/fonts/PixelifySans.ttf")
const ART := "res://assets/art/"
const CAMPUS := preload("res://assets/pixel/campus.png")
const HALL := preload("res://assets/pixel/hall.png")
const BOOTSY := preload("res://assets/pixel/bootsy.png")
const BOSSES := [preload("res://assets/pixel/stack.png"), preload("res://assets/pixel/queue.png"),
	preload("res://assets/pixel/binary_tree.png")]
const BOSS_KEYS := ["stack", "queue", "binary_tree"]
const PLAY := Rect2(66, 370, 366, 50)
const LOADOUT := [Rect2(66, 288, 366, 32), Rect2(66, 326, 366, 32)]
const PRIMARY := Rect2(270, 372, 204, 48)
const SECONDARY := Rect2(486, 372, 204, 48)

var game: Node2D
var art := {}
var snow := PackedVector2Array()
var pointer := Vector2.ZERO
var camera_offset := Vector2.ZERO


func _ready() -> void:
	scale = Vector2(0.5, 0.5)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for key in ["arena", "campus", "hall", "bootsy", "stack", "queue", "binary_tree", "title", "paper"]:
		for folder in ["pixel/", ""]:
			var path: String = ART + folder + key + ".png"
			if ResourceLoader.exists(path, "Texture2D"):
				art[key] = load(path)
				break
	var rng := RandomNumberGenerator.new()
	rng.seed = 451
	for i in 106:
		snow.append(Vector2(rng.randi_range(0, 480) * 2, rng.randi_range(0, 230) * 2))


func click(p: Vector2) -> void:
	match game.state:
		"title":
			if PLAY.has_point(p):
				game.start_fight()
			for i in LOADOUT.size():
				if LOADOUT[i].has_point(p):
					game.edit_slot = i
					game.cycle_weapon(i, -1 if p.x < LOADOUT[i].get_center().x else 1)
		"pause", "dead", "grade":
			if PRIMARY.has_point(p):
				if game.state == "pause":
					game.state = "fight"
				else:
					game.start_fight()
			if SECONDARY.has_point(p):
				game.state = "title"


func _draw() -> void:
	pointer = get_local_mouse_position()
	var title_screen: bool = game.state == "title"
	camera_offset = Vector2.ZERO if title_screen else snapped_pixel(Vector2(sin(game.clock * 93), cos(game.clock * 78)) * game.shake)
	background()
	if title_screen:
		title()
	else:
		draw_set_transform(camera_offset)
		fight()
		draw_set_transform(Vector2.ZERO)
		hud()
		if game.state in ["pause", "dead", "grade"]:
			dialog()


func background() -> void:
	if art.has("arena"):
		sprite(art.arena, Rect2(0, 0, 960, 540))
	else:
		var drift := snapped_pixel(Vector2((game.position_in_arena.x - 480) * -0.018, 0))
		var far: Texture2D = art.get("campus", CAMPUS)
		sprite(far, Rect2(Vector2(-24, 0) + drift, Vector2(1008, 540)))
		snowfall(false)
		sprite(art.get("hall", HALL), Rect2(0, 0, 960, 540))
	snowfall(true)


func snowfall(front: bool) -> void:
	for i in range(80 if front else 0, snow.size() if front else 80):
		var offset: Vector2 = snow[i]
		var speed := float(14 + (i % 5) * 6) * (1.35 if front else 1.0)
		var p := snapped_pixel(Vector2(fposmod(offset.x + game.clock * (7 + i % 9), 960),
			fposmod(offset.y + game.clock * speed, 469 if front else 392)))
		var c := Color(0.92, 0.88, 0.91, 0.75 if front else 0.57)
		block(Rect2(p, Vector2(4, 4) if i % 13 == 0 else Vector2(2, 2)), c)


func title() -> void:
	block(Rect2(0, 0, 960, 540), Color(0.08, 0.05, 0.12, 0.25))
	card(Rect2(42, 34, 500, 443), INK, SHADOW, SLATE)
	block(Rect2(62, 62, 460, 136), Color("#3b2a46"))
	block(Rect2(62, 62, 460, 2), SLATE)
	text_at("ELTE ARCADE    /    WINTER TERM", Vector2(68, 57), 16, MINT, true)
	if art.has("title"):
		sprite(art.title, Rect2(66, 70, 446, 121))
	else:
		text_at("Crunch Before", Vector2(72, 116), 51, DARK_RED)
		text_at("Crunch Before", Vector2(70, 112), 51, LIGHT)
		text_at("Christmas", Vector2(71, 178), 76, DARK_RED)
		text_at("Christmas", Vector2(69, 174), 76, GOLD)
	text_at("01", Vector2(68, 240), 40, RED, true)
	block(Rect2(130, 212, 2, 35), SLATE)
	text_at("DATA STRUCTURES", Vector2(145, 227), 24, LIGHT, true)
	text_at("THREE-PART BOSS EXAM", Vector2(147, 247), 14, MINT, true)
	text_at("EQUIP TWO WEAPONS", Vector2(68, 278), 16, PAPER, true)
	for i in LOADOUT.size():
		var r: Rect2 = LOADOUT[i]
		var active: bool = game.edit_slot == i
		card(r, SHADOW, INK, GOLD if active else SLATE, false)
		text_at("‹", r.position + Vector2(11, 22), 23, GOLD)
		text_at("›", r.position + Vector2(341, 22), 23, GOLD)
		text_at(str(i + 1), r.position + Vector2(44, 22), 18, MINT, true)
		text_at(game.WEAPONS[game.loadout[i]], r.position + Vector2(78, 23), 23, LIGHT)
	button(PLAY, "START EXAM", true)
	text_at("ENTER / A TO START   •   ARROWS TO EQUIP", Vector2(68, 450), 15, MINT)
	shadow(Vector2(741, 449), 104)
	boot(Vector2(741, 449), 1.0, 3.0, true)
	card(Rect2(622, 444, 246, 46), INK, SHADOW, SLATE)
	text_center("BOOTSY", Vector2(745, 466), 24, GOLD, true)
	text_center("CS STUDENT  /  v1.0", Vector2(745, 483), 14, MINT, true)
	block(Rect2(0, 503, 960, 37), INK)
	text_center("MOVE WASD / ARROWS   •   JUMP / PARRY Z   •   SHOOT X   •   DASH C   •   AIM SHIFT   •   SWAP Q   •   EX V",
		Vector2(480, 527), 17, PAPER)


func fight() -> void:
	shadow(Vector2(game.position_in_arena.x, 450), 32)
	boss()
	for item in game.tower:
		var p := Vector2(657, 430 - item.tier * 32)
		hazard(p, 13, item.pink, "block")
		text_center(str(item.tier + 1), p + Vector2(0, 5), 14, INK, true)
	for e in game.enemies:
		var p: Vector2 = e.p
		if e.kind == "node":
			var shift := 2 * (int(e.age * 12) % 2)
			block(Rect2(p.x - 12 + shift, p.y + 13, 8, 10), INK)
			block(Rect2(p.x + 4 - shift, p.y + 13, 8, 10), INK)
		hazard(p, e.radius, e.pink, e.kind)
	for shot in game.shots:
		shot_art(shot)
	if game.invulnerable <= 0 or int(game.clock * 20) % 2 == 0:
		boot(game.position_in_arena, game.facing, 1.0, false)
	for effect in game.effects:
		var color: Color = effect.color
		color.a = minf(1.0, effect.life * 7)
		var size := 4.0 if effect.r > 3.8 and effect.life > 0.11 else 2.0
		block(Rect2(effect.p, Vector2(size, size)), color)
	if game.muzzle > 0:
		var p: Vector2 = game.position_in_arena - Vector2(0, 47) + game.aim * 29.0
		spark(p, 7 if game.muzzle > 0.037 else 4, GOLD)
	if game.intro > 0 and game.state == "fight":
		if game.phase == 0:
			ribbon("READY?", "EXAM 01  /  DATA STRUCTURES") if game.intro > 0.66 else ribbon("EXAM START!", "PART 1 OF 3  /  STACK")
		else:
			ribbon("NEXT QUESTION!", "PART %d OF 3  /  %s" % [game.phase + 1, game.PHASES[game.phase]])
	if game.state == "knockout":
		ribbon("KNOCKOUT!", "DATA STRUCTURES  /  CLEARED")


func boot(p: Vector2, direction: float, magnification: float, portrait: bool) -> void:
	var step := int(game.clock * 12) % 6
	var index := step
	if not portrait:
		if game.invulnerable > 0.32:
			index = 16
		elif game.dash > 0:
			index = 13
		elif not game.grounded:
			index = 12
		elif game.muzzle > 0.025:
			index = 15
		elif absf(game.motion.x) > 35:
			index = 6 + step
	var target := Rect2(snapped_pixel(p), Vector2(120, 116) * magnification)
	target.position -= Vector2(58, 106) * magnification
	var texture: Texture2D = art.get("bootsy", BOOTSY)
	draw_set_transform(snapped_pixel(p) + (Vector2.ZERO if portrait else camera_offset), 0, Vector2(direction, 1))
	target.position -= snapped_pixel(p)
	if texture.get_size() == BOOTSY.get_size():
		draw_texture_rect_region(texture, target, Rect2(index * 60, 0, 60, 58))
	else:
		sprite(texture, target)
	draw_set_transform(Vector2.ZERO if portrait else camera_offset)


func boss() -> void:
	var p: Vector2 = game.BOSS
	shadow(Vector2(p.x, 450), 216)
	var index := int(game.clock * 4) % 2
	if game.state == "knockout" or game.state == "grade":
		index = 4
	elif game.flash > 0:
		index = 3
	elif game.attack_time > 0.13 and game.attack_time < (0.52 if game.phase == 1 else 0.76):
		index = 2
	var rect := Rect2(snapped_pixel(p - Vector2(128, 158)), Vector2(260, 300))
	var base: Texture2D = BOSSES[game.phase]
	var texture: Texture2D = art.get(BOSS_KEYS[game.phase], base)
	if texture.get_size() == base.get_size():
		draw_texture_rect_region(texture, rect, Rect2(index * 130, 0, 130, 150))
	else:
		draw_texture_rect(texture, rect, false, LIGHT if index == 3 else Color.WHITE)
	if index == 2:
		spark(p + Vector2(-109, -35), 8, GOLD)


func hazard(p: Vector2, radius: float, pink: bool, kind: String) -> void:
	var high := PINK if pink else RED
	var low := Color("#b83879") if pink else DARK_RED
	var half := Vector2.ONE * (floorf(radius / 2) * 2)
	if kind == "block" or kind == "node":
		var r := Rect2(p - half, half * 2)
		card(r, low, high, high.lightened(0.25), false)
		if kind == "node":
			block(Rect2(p + Vector2(-8, -5), Vector2(6, 6)), LIGHT)
			block(Rect2(p + Vector2(2, -5), Vector2(6, 6)), LIGHT)
			block(Rect2(p + Vector2(-5, 5), Vector2(10, 2)), INK)
	else:
		var q := snapped_pixel(p)
		var rr := maxf(4.0, half.x)
		draw_colored_polygon(PackedVector2Array([q + Vector2(0, -rr), q + Vector2(rr, 0),
			q + Vector2(0, rr), q + Vector2(-rr, 0)]), INK)
		spark(q, int(rr) - 2, high)
		block(Rect2(q - Vector2(4, 4), Vector2(4, 4)), LIGHT)


func shot_art(shot: Dictionary) -> void:
	var p: Vector2 = snapped_pixel(shot.p)
	var color: Color = game.COLORS[shot.weapon]
	var r: float = maxf(3, shot.radius)
	var heading: Vector2 = shot.v.normalized()
	if shot.weapon == 1:
		block(Rect2(p - Vector2(r, r), Vector2(2 * r, 2 * r)), INK)
		block(Rect2(p - Vector2(r - 2, r - 2), Vector2(2 * r - 4, 2 * r - 4)), PAPER)
		block(Rect2(p, Vector2(2, 2)), SLATE)
	elif shot.weapon == 3:
		card(Rect2(p - Vector2(r + 4, r), Vector2(2 * r + 8, 2 * r)), SHADOW, color, LIGHT, false)
	else:
		var back := snapped_pixel(p - heading * r * 2.0)
		draw_line(back, p, color.darkened(0.30), 4)
		spark(p, int(r), color)
		block(Rect2(p - Vector2(2, 2), Vector2(4, 4)), LIGHT)


func hud() -> void:
	card(Rect2(23, 18, 213, 63), INK, SHADOW, SLATE)
	text_at("HP", Vector2(39, 44), 18, LIGHT, true)
	for i in 3:
		heart(Vector2(79 + i * 28, 29), RED if i < game.hp else SLATE)
	text_at(game.WEAPONS[game.loadout[game.selected]], Vector2(39, 69), 17, GOLD)
	card(Rect2(298, 18, 364, 63), INK, SHADOW, SLATE)
	text_center("1–1  /  " + game.PHASES[game.phase], Vector2(480, 45), 22, LIGHT, true)
	for i in 3:
		var progress := clampf(game.progress() * 3.0 - i, 0.0, 1.0)
		block(Rect2(324 + 105 * i, 58, 100, 9), SLATE)
		block(Rect2(324 + 105 * i, 58, 100 * progress, 9), GOLD if i < game.phase else RED)
	card(Rect2(732, 18, 205, 63), INK, SHADOW, SLATE)
	for i in 5:
		var fill := i < floori(game.cards)
		card(Rect2(745 + i * 28, 29, 23, 36), SHADOW, GOLD if fill else SLATE, LIGHT if fill else SLATE, false)
		text_center("A", Vector2(756 + i * 28, 53), 16, INK, true)
	text_at("EX", Vector2(894, 53), 16, LIGHT, true)
	text_center("ELTE UNIVERSITY    /    WINTER EXAMINATIONS", Vector2(480, 518), 15, LIGHT, true)


func dialog() -> void:
	block(Rect2(0, 0, 960, 540), Color(0.06, 0.04, 0.11, 0.71))
	var r := Rect2(224, 105, 512, 348)
	if art.has("paper"):
		sprite(art.paper, r)
	else:
		card(r, Color("#a6786f"), PAPER, LIGHT)
		for y in range(151, 441, 24):
			block(Rect2(237, y, 486, 2), Color("#e7c4a2"))
		block(Rect2(260, 119, 2, 319), Color("#d6998d"))
	text_center("ELTE  /  ENDTERM EXAM", Vector2(480, 149), 20, DARK_RED, true)
	match game.state:
		"pause":
			text_center("Intermission", Vector2(480, 224), 60, INK)
			text_center("The exam clock is paused.", Vector2(480, 274), 24, SHADOW)
			button(PRIMARY, "RESUME", true)
			button(SECONDARY, "TITLE", false)
		"dead":
			text_center("See Me After Class", Vector2(480, 224), 49, INK)
			text_center("EXAM PROGRESS  /  %d%%" % int(game.progress() * 100), Vector2(480, 277), 21, SHADOW, true)
			block(Rect2(303, 298, 354, 14), INK)
			block(Rect2(306, 301, 348 * game.progress(), 8), RED)
			button(PRIMARY, "RETRY", true)
			button(SECONDARY, "TITLE", false)
		"grade":
			text_center("Exam Results", Vector2(480, 218), 55, INK)
			text_center("TIME %.1fs   /   HITS %d   /   PARRIES %d" % [game.elapsed, 3 - game.hp, game.parries],
				Vector2(480, 252), 22, SHADOW)
			text_center(game.grade(), Vector2(480, 352), 101, DARK_RED)
			button(PRIMARY, "RETRY", false)
			button(SECONDARY, "CONTINUE", true)


func ribbon(value: String, sub: String) -> void:
	card(Rect2(215, 167, 530, 116), INK, SHADOW, GOLD)
	spark(Vector2(234, 224), 10, GOLD)
	spark(Vector2(725, 224), 10, GOLD)
	text_center(value, Vector2(480, 230), 58 if value.length() < 12 else 46, GOLD)
	text_center(sub, Vector2(480, 259), 16, LIGHT, true)


func button(r: Rect2, value: String, primary: bool) -> void:
	var hot := r.has_point(pointer)
	card(r, DARK_RED if primary else INK, (RED if primary else SLATE).lightened(0.12 if hot else 0.0),
		GOLD if hot else (Color("#ff9981") if primary else MINT))
	text_center(value, r.get_center() + Vector2(0, 7), 20, LIGHT, true)


func card(r: Rect2, edge: Color, fill: Color, trim: Color, shadowed: bool = true) -> void:
	var a := snapped_pixel(r.position)
	var b := snapped_pixel(r.end)
	var n := 4.0 if r.size.y >= 20.0 else 2.0
	if shadowed:
		block(Rect2(a + Vector2(6, 6), b - a), Color(0.07, 0.05, 0.1, 0.76))
	block(Rect2(a + Vector2(n, 0), Vector2(b.x - a.x - n * 2, b.y - a.y)), edge)
	block(Rect2(a + Vector2(0, n), Vector2(b.x - a.x, b.y - a.y - n * 2)), edge)
	block(Rect2(a + Vector2(2, n), b - a - Vector2(4, n * 2)), fill)
	block(Rect2(a + Vector2(n, 2), b - a - Vector2(n * 2, 4)), fill)
	block(Rect2(a + Vector2(n + 2, 2), Vector2(b.x - a.x - n * 2 - 4, 2)), trim)
	if r.size.y > 30:
		block(Rect2(a + Vector2(2, n + 2), Vector2(2, 8)), trim)
		block(Rect2(b - Vector2(n + 9, 4), Vector2(7, 2)), trim)


func heart(p: Vector2, color: Color) -> void:
	const ROWS := [0b0110110, 0b1111111, 0b1111111, 0b0111110, 0b0011100, 0b0001000]
	for y in ROWS.size():
		for x in 7:
			if ROWS[y] & (1 << x):
				block(Rect2(p + Vector2(x, y) * 2, Vector2(2, 2)), color)


func shadow(p: Vector2, width: float) -> void:
	var color := Color(0.10, 0.06, 0.12, 0.55)
	block(Rect2(p.x - width * 0.5, p.y - 2, width, 4), color)
	block(Rect2(p.x - width * 0.42, p.y - 4, width * 0.84, 8), color)


func spark(p: Vector2, radius: int, color: Color) -> void:
	var side := maxf(2.0, floorf(radius * 0.45) * 2)
	block(Rect2(p - Vector2(side / 2, radius), Vector2(side, radius * 2)), color)
	block(Rect2(p - Vector2(radius, side / 2), Vector2(radius * 2, side)), color)


func snapped_pixel(p: Vector2) -> Vector2:
	return p.snapped(Vector2(2, 2))


func block(r: Rect2, color: Color) -> void:
	var a := snapped_pixel(r.position)
	var b := snapped_pixel(r.end)
	if b.x > a.x and b.y > a.y:
		draw_rect(Rect2(a, b - a), color)


func sprite(texture: Texture2D, rect: Rect2) -> void:
	draw_texture_rect(texture, rect, false)


func text_at(value: String, p: Vector2, size: int, color: Color, headline: bool = false) -> void:
	var font := DISPLAY if headline else BODY
	var font_size := maxi(6, roundi(size / 2.0))
	draw_set_transform(Vector2.ZERO, 0, Vector2(2, 2))
	draw_string(font, (p / 2).round(), value, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
	draw_set_transform(Vector2.ZERO)


func text_center(value: String, p: Vector2, size: int, color: Color, headline: bool = false) -> void:
	var font := DISPLAY if headline else BODY
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(size / 2.0)).x
	text_at(value, p - Vector2(width, 0), size, color, headline)
