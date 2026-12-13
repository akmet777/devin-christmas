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
const BOSS_MANIFEST := ART + "boss/manifest.json"
const FX_MANIFEST := ART + "fx/manifest.json"
const BG_MANIFEST := ART + "bg/manifest.json"
const UI_MANIFEST := ART + "ui/manifest.json"
const BOSS_KEYS := ["stack", "queue", "binary_tree"]
const SHOT_KEYS := ["pen_shot", "paper_spread", "highlighter_homing", "eraser_lob"]
const IMPACT_KEYS := ["pen_impact", "paper_impact", "highlighter_impact", "eraser_impact"]
const Reel := preload("res://hero_reel.gd")
const DISPLAY := preload("res://assets/fonts/Limelight-Regular.ttf")
const BODY := preload("res://assets/fonts/AlegreyaSans-Medium.ttf")
const FILM := preload("res://film.gdshader")

const CAMPUS := preload("res://assets/art/bg/bg_far.png")
const LOADOUT_PORTRAIT := "loadout_sipu"
const BALL_CENTER := Vector2(0, -62)
const MENU_PLAY := Rect2(377, 415, 206, 111)
const BOSS_CARDS := [Rect2(70, 94, 260, 360), Rect2(350, 94, 260, 360), Rect2(630, 94, 260, 360)]
const BOSS_CARD_KEYS := ["boss_select/boss_card_stack", "boss_select/boss_card_queue", "boss_select/boss_card_tree"]
const BOSS_BACK := Rect2(44, 478, 142, 42)
const START_EXAM := Rect2(93, 364, 271, 49)
const STORY := Rect2(375, 364, 139, 49)
## Weapon cards: each shows the bullet's real art flying its real pattern.
const LOADOUT := [Rect2(93, 220, 205, 136), Rect2(309, 220, 205, 136)]
const LOADOUT_ARROW := 30.0
const WEAPON_TAGLINES := ["Fast • straight", "Fan • mid range", "Curves onto target", "Arcs • bounces"]
const PREVIEW_LOOP := 1.4
const PRIMARY := Rect2(284, 374, 188, 46)
const SECONDARY := Rect2(488, 374, 188, 46)
const DEFEAT_ACTIONS := [Rect2(300, 373, 128, 41), Rect2(532, 373, 128, 41)]
const VOLUME_CONTROLS := [Rect2(305, 307, 163, 38), Rect2(492, 307, 163, 38)]
const PAUSE_OPTIONS := [Rect2(287, 278, 122, 30), Rect2(419, 278, 122, 30), Rect2(551, 278, 122, 30)]
const CONTROLS_BACK := Rect2(386, 374, 188, 46)
const COMIC_PAGE := Rect2(60, 9, 840, 472.5)
const COMIC_PANELS := [
	[Rect2(23, 34, 914, 233), Rect2(23, 278, 453, 228), Rect2(482, 278, 455, 228)],
	[Rect2(23, 34, 453, 253), Rect2(482, 34, 455, 253), Rect2(23, 294, 914, 212)],
]
const CAPTIONS := [
	"December at ELTE. %s sleeps through finals week." % Reel.HERO.name,
	"ENDTERM DUE BEFORE CHRISTMAS.\nNO SUBMISSION, NO WINTER BREAK.\n– The Dean",
	"23:59.",
	"%s grabs his backpack and heads into the storm." % Reel.HERO.name,
	"But every subject on campus stands in his way. First up: Data Structures!",
	"CRUNCH BEFORE CHRISTMAS",
]

var game: Node2D
var art := {}
var snow := PackedVector2Array()
var reel: RefCounted
var boss_reels := {}
var next_boss_key := ""
var next_boss_reel: RefCounted
var next_boss_ready := false
var reel_tick := 0
var fx := {}
var fx_reel: RefCounted
var button_ink_left: Dictionary = {}
var low_detail := false
var slow_frames_for := 0.0
var view_update_pending := false
var fight_overlay_key := []
var last_world_state := ""
var ui := {}
var ui_slices := {}
var menu_backdrop: Texture2D = CAMPUS
var menu_backdrop_origin := Vector2(-48, -27)
var menu_backdrop_scale := Reel.ART_SCALE
var menu_tint := Color8(26, 18, 44, 48)
var menu_logo := Rect2(228, 36, 504, 275)
var menu_name := Rect2(354, 318, 252, 100)
var menu_play := MENU_PLAY
var arena: Node2D
var arena_layers: Array[Dictionary] = []
var arena_floor_shift := 0.0
var camera_x := 0.0
var painted_arena := false
var world_view := false
var world: Node2D
var film: ColorRect
var arena_cache: Sprite2D
var display_font := DISPLAY
var loadout_portrait: Texture2D
var loadout_portrait_pivot := Vector2.ZERO
var loadout_portrait_path := ""
var screen_textures := {}


func _ready() -> void:
	if world_view:
		return
	scale = Vector2(2, 2)
	reel = Reel.new()
	fx_reel = Reel.new(FX_MANIFEST)
	var sprites: Dictionary = Reel.read_manifest(FX_MANIFEST).get("sprites", {})
	for key in sprites:
		var entry: Dictionary = sprites[key]
		var path := FX_MANIFEST.get_base_dir().path_join(entry.file)
		if ResourceLoader.exists(path, "Texture2D"):
			fx[key] = {"texture": load(path), "pivot": Vector2(entry.pivot[0], entry.pivot[1]),
				"parryable": entry.get("parryable", false)}
	var ui_manifest := Reel.read_manifest(UI_MANIFEST)
	var cards: Dictionary = ui_manifest.get("sprites", {})
	for key in cards:
		var path := UI_MANIFEST.get_base_dir().path_join(cards[key].file)
		if key == LOADOUT_PORTRAIT:
			loadout_portrait_path = path
			loadout_portrait_pivot = Vector2(cards[key].pivot[0], cards[key].pivot[1])
			continue
		if key == "blank_panel" or key == "endterm_results" or key == "comic_skip_footer_textless" or key.begins_with("grade_") or key.begins_with("loadout_weapon_card_") or key.begins_with("modal_") or key.begins_with("defeat_button_frame_"):
			screen_textures[key] = path
			continue
		if ResourceLoader.exists(path, "Texture2D"):
			ui[key] = load(path)
			if cards[key].has("nine_slice"):
				ui_slices[key] = cards[key].nine_slice
			if key.begins_with("buttons/") and key.ends_with("_hover"):
				var pixels: Image = ui[key].get_image()
				button_ink_left[key] = pixels.get_used_rect().position.x
	load_title_layout(ui_manifest.get("title_screen", {}))
	for key in ["arena", "title", "paper", "intro/page_1", "intro/page_2"]:
		var path: String = ART + key + ".png"
		if ResourceLoader.exists(path, "Texture2D"):
			art[key] = load(path)
	var rng := RandomNumberGenerator.new()
	rng.seed = 451
	for i in 94:
		snow.append(Vector2(rng.randf_range(0, 960), rng.randf_range(0, 450)))
	world = get_script().new()
	world.world_view = true
	world.z_index = -2
	world.show_behind_parent = true
	world.game = game
	world.art = art
	world.snow = snow
	world.reel = reel
	world.boss_reels = boss_reels
	world.fx = fx
	world.fx_reel = fx_reel
	world.ui = ui
	add_child(world)
	load_arena()
	film = ColorRect.new()
	film.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material_for_film := ShaderMaterial.new()
	material_for_film.shader = FILM
	film.material = material_for_film
	film.z_index = -1
	film.size = Vector2(960, 540)
	add_child(film)


func load_title_layout(layout: Dictionary) -> void:
	for layer in layout.get("layers", []):
		var position_in_frame := Vector2(layer.position[0], layer.position[1]) * Reel.ART_SCALE
		var sprite_scale := float(layer.get("scale", 1.0)) * Reel.ART_SCALE
		if layer.has("source_rect"):
			var path := UI_MANIFEST.get_base_dir().path_join(layer.file).simplify_path()
			if ResourceLoader.exists(path, "Texture2D"):
				menu_backdrop = load(path)
				menu_backdrop_scale = sprite_scale
				menu_backdrop_origin = position_in_frame - Vector2(layer.source_rect[0], layer.source_rect[1]) * sprite_scale
		elif layer.has("color_rgba"):
			var rgba: Array = layer.color_rgba
			menu_tint = Color8(rgba[0], rgba[1], rgba[2], rgba[3])
		elif ui.has(layer.get("sprite", "")):
			var texture: Texture2D = ui[layer.sprite]
			var bounds := Rect2(position_in_frame, texture.get_size() * sprite_scale)
			match layer.sprite:
				"title_logo":
					menu_logo = bounds
				"name_card_sipu":
					menu_name = bounds
				"buttons/play_normal":
					menu_play = bounds


func load_arena() -> void:
	var data := Reel.read_manifest(BG_MANIFEST)
	if not data.has("layers"):
		return
	arena_floor_shift = float(data.floor_y) * Reel.ART_SCALE - game.GROUND
	arena = Node2D.new()
	arena.show_behind_parent = true
	world.add_child(arena)
	for key in ["bg_far", "bg_mid"]:
		if data.layers.has(key):
			add_arena_layer(data.layers[key], float(data.layers[key].parallax), true)
	for key in ["garland", "snowy_papers", "corner_books", "tree"]:
		if data.get("props", {}).has(key):
			var prop: Dictionary = data.props[key]
			add_arena_layer(prop, 1.1, false)
	painted_arena = not arena_layers.is_empty()
	world.painted_arena = painted_arena


func add_arena_layer(entry: Dictionary, parallax: float, fills_view: bool) -> void:
	var path := BG_MANIFEST.get_base_dir().path_join(entry.file)
	if not ResourceLoader.exists(path, "Texture2D"):
		return
	var texture: Texture2D = load(path)
	var point := Vector2(entry.position[0], entry.position[1]) * Reel.ART_SCALE
	var size := texture.get_size() * Reel.ART_SCALE
	if fills_view:
		point.x -= 40
		size.x += 80
	var layer := Node2D.new()
	layer.draw.connect(func() -> void:
		layer.draw_texture_rect(texture, Rect2(point, size), false, Color(0.82, 0.84, 0.89)))
	arena.add_child(layer)
	arena_layers.append({"node": layer, "parallax": parallax})


func request_view_update() -> void:
	if not view_update_pending:
		view_update_pending = true
		update_view.call_deferred()


func update_view() -> void:
	view_update_pending = false
	if game.state != "loadout":
		loadout_portrait = null
	if game.state != last_world_state:
		for key in screen_textures:
			ui.erase(key)
	var weight: float = game.shake * game.shake / maxf(1.0, game.shake + 2.0)
	var cross: Vector2 = game.shake_axis.orthogonal()
	world.position = (game.shake_axis * cos(game.clock * 143.0) + cross * sin(game.clock * 171.0) * 0.35) * weight
	world.visible = game.state not in ["title", "story", "boss_select"]
	if game.state in ["story", "title", "loadout", "pause", "dying", "dead", "grade", "quit_confirm", "demo_end"]:
		world.position = Vector2.ZERO
	if painted_arena:
		var target: float = clampf((game.position_in_arena.x - 320.0) * 0.065, -22, 22)
		if game.state != "dying":
			camera_x = lerpf(camera_x, target, 0.13) if world.visible and game.state != "loadout" and not low_detail else 0.0
		world.position.y += arena_floor_shift
		if arena_cache == null:
			arena.position.y = -arena_floor_shift
			for layer in arena_layers:
				if not is_zero_approx(layer.node.position.x - -camera_x * layer.parallax):
					layer.node.position.x = -camera_x * layer.parallax
	film.visible = game.film_enabled and world.visible and game.state != "dying" and not low_detail
	if world.visible and (game.state in ["fight", "boss_knockout", "victory", "dying"] or last_world_state != game.state):
		world.queue_redraw()
	last_world_state = game.state
	if game.state == "fight":
		var key := [game.phase, game.hp, game.selected, game.boss_hp, game.cards, game.using_pad,
			ceili(game.exam_remaining), game.swap_pulse > 0.0, game.super_bar_left,
			maxf(0.0, game.need_card_hint - 1.25), fight_banner(),
			fight_hint(), game.need_card_hint > 0.0, game.pad_debug_visible, game.last_pad_button]
		if key != fight_overlay_key:
			fight_overlay_key = key
			queue_redraw()
	else:
		fight_overlay_key.clear()
		queue_redraw()


func _process(dt: float) -> void:
	if world_view:
		return
	var now := Time.get_ticks_usec()
	var wall_frame := now - reel_tick if reel_tick > 0 else 16667
	reel_tick = now
	_prepare_boss_reel(clampi(wall_frame / 4, 8000, 32000))
	if not low_detail:
		_update_render_budget(dt, Engine.get_frames_per_second())


func _arrival_clips(phase: int) -> Array:
	match phase:
		0: return ["intro", "idle", "telegraph_low"]
		1: return ["transition", "idle", "telegraph"]
		_: return ["intro", "idle", "telegraph"]


func _new_boss_reel(phase: int) -> RefCounted:
	var order := _arrival_clips(phase)
	order.append_array([["attack_throw_low", "attack_push", "hurt"],
		["attack_enqueue", "hurt"], ["attack_nodes", "attack_root", "hurt"]][phase])
	return Reel.new(BOSS_MANIFEST, BOSS_KEYS[phase], true, order)


func _prepare_boss_reel(budget: int = 8000) -> void:
	var phase: int = game.phase
	var upcoming := ""
	var arrival_only := false
	match game.state:
		"title", "story", "boss_select", "loadout":
			boss_reels.clear()
			if game.state == "loadout":
				phase = game.starting_phase
				upcoming = BOSS_KEYS[phase]
		"fight":
			var key: String = BOSS_KEYS[phase]
			if boss_reels.has(key):
				if not boss_reels[key].load_frames(budget):
					return
				if phase + 1 < BOSS_KEYS.size() and game.boss_hp <= game.PHASE_HP[phase] * 0.30:
					phase += 1
					upcoming = BOSS_KEYS[phase]
					budget = mini(budget, 6000)
					arrival_only = true
				else:
					return
			else:
				upcoming = key
		"boss_knockout":
			var outgoing: RefCounted = boss_reels.get(BOSS_KEYS[phase])
			if outgoing != null:
				outgoing.retain_clips(["idle", "boss_knockout"])
			phase += 1
			upcoming = BOSS_KEYS[phase]
			arrival_only = true
		"victory", "dying", "dead", "timeout":
			upcoming = ""
		_:
			return
	if upcoming != next_boss_key:
		next_boss_key = upcoming
		next_boss_ready = false
		next_boss_reel = _new_boss_reel(phase) if not upcoming.is_empty() else null
	if next_boss_reel != null:
		var priority := _arrival_clips(phase)
		next_boss_reel.load_frames(budget, priority if arrival_only else [])
		next_boss_ready = next_boss_reel.clips_ready(priority)


func finish_boss_arrival(phase: int) -> void:
	var key: String = BOSS_KEYS[phase]
	if key != next_boss_key:
		next_boss_key = key
		next_boss_reel = _new_boss_reel(phase)
	next_boss_reel.load_frames(-1, _arrival_clips(phase))
	next_boss_ready = true


func boss_reel_ready(phase: int) -> bool:
	if world_view:
		return game.studio.boss_reel_ready(phase)
	var key: String = BOSS_KEYS[phase]
	return boss_reels.has(key) or (key == next_boss_key and next_boss_ready)


func boss_reel(key: String) -> RefCounted:
	if world_view:
		return game.studio.boss_reel(key)
	if not boss_reels.has(key):
		boss_reels.clear()
		if key == next_boss_key and next_boss_ready:
			boss_reels[key] = next_boss_reel
		else:
			boss_reels[key] = Reel.new(BOSS_MANIFEST, key)
		next_boss_key = ""
		next_boss_reel = null
		next_boss_ready = false
	return boss_reels[key]


func _update_render_budget(dt: float, fps: float) -> void:
	if game.state == "fight" and fps < 40.0:
		slow_frames_for += dt
		if slow_frames_for >= 1.25:
			low_detail = true
			world.low_detail = true
			if painted_arena and DisplayServer.get_name() != "headless":
				_cache_arena()
	else:
		slow_frames_for = 0.0


func _cache_arena() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1024, 604)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(viewport)
	arena.reparent(viewport, false)
	arena.position = Vector2(32, 32)
	for layer in arena_layers:
		layer.node.position.x = 0.0
	arena_cache = Sprite2D.new()
	arena_cache.centered = false
	arena_cache.position = Vector2(-32, -32 - arena_floor_shift)
	arena_cache.texture = viewport.get_texture()
	arena_cache.show_behind_parent = true
	world.add_child(arena_cache)
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func click(p: Vector2) -> void:
	match game.state:
		"title":
			if menu_play.has_point(p):
				game.open_boss_select()
		"boss_select":
			if BOSS_BACK.has_point(p):
				game._show_title()
			else:
				for i in BOSS_CARDS.size():
					if BOSS_CARDS[i].has_point(p):
						game.choose_boss(i)
						break
		"loadout":
			if not game.loadout_armed:
				return
			if START_EXAM.has_point(p):
				game.loadout_focus = 2
				game.choose_loadout_action()
			elif STORY.has_point(p):
				game.loadout_focus = 3
				game.choose_loadout_action()
			for i in LOADOUT.size():
				if LOADOUT[i].has_point(p):
					game.loadout_focus = i
					if p.x - LOADOUT[i].position.x < LOADOUT_ARROW:
						game.cycle_weapon(i, -1)
					elif LOADOUT[i].end.x - p.x < LOADOUT_ARROW:
						game.cycle_weapon(i, 1)
		"dead":
			for i in DEFEAT_ACTIONS.size():
				if DEFEAT_ACTIONS[i].has_point(p):
					game.menu_choose(i)
		"pause", "grade", "quit_confirm":
			if game.state == "pause":
				if game.pause_controls:
					if CONTROLS_BACK.has_point(p):
						game.menu_choose(4)
					return
				for i in PAUSE_OPTIONS.size():
					if PAUSE_OPTIONS[i].has_point(p):
						game.menu_choose(i + 4)
						return
			if PRIMARY.has_point(p):
				game.menu_choose(0)
			elif SECONDARY.has_point(p):
				game.menu_choose(1)
		"demo_end":
			if Rect2(386, 374, 188, 46).has_point(p):
				game.menu_choose(0)


func _draw() -> void:
	var title_screen: bool = game.state == "title"
	if world_view:
		background()
		if game.state not in ["title", "story", "boss_select", "loadout"]:
			if game.state == "dying":
				boss()
				draw_rect(Rect2(-32, -32, 1024, 604), Color(0, 0, 0, 0.30))
				draw_sipu_death()
			else:
				fight()
		return
	if game.state == "dying":
		return
	if game.state == "story":
		book()
	elif title_screen:
		title()
		if game.title_wipe > 0.0:
			var radius: float = maxf(0.1, 570.0 * ease(1.0 - game.title_wipe / game.TITLE_WIPE, -2.0))
			var opening := Vector2(480, 270)
			var mask := PackedVector2Array()
			for i in 96:
				var direction := Vector2.from_angle(TAU * i / 96.0)
				draw_colored_polygon(PackedVector2Array([opening + direction * radius,
					opening + direction * 1120.0,
					opening + Vector2.from_angle(TAU * (i + 1) / 96.0) * 1120.0,
					opening + Vector2.from_angle(TAU * (i + 1) / 96.0) * radius]), INK)
	elif game.state == "boss_select":
		boss_select_screen()
	elif game.state == "loadout":
		loadout_screen()
	else:
		if game.state not in ["grade", "demo_end"]:
			hud()
		if game.state == "fight":
			var banner := fight_banner()
			if not banner.is_empty():
				ribbon(banner)
			fight_hints()
		if game.state == "victory":
			ribbon("KNOCKOUT!")
		if game.state == "timeout":
			ribbon("TIME'S UP!")
		if game.state in ["pause", "dead", "grade", "quit_confirm", "demo_end"]:
			dialog()
	if game.pad_debug_enabled and game.pad_debug_visible:
		hint("Controller • Last button: " + game.last_pad_button, Vector2(480, 479))


func background() -> void:
	if painted_arena:
		pass
	elif art.has("arena"):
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
	if low_detail:
		return
	for i in snow.size():
		var p := Vector2(fposmod(snow[i].x + sin(game.clock * 0.6 + i) * 17, 960),
			fposmod(snow[i].y + game.clock * (12 + (i % 5) * 4), 448) - (42 if painted_arena else 0))
		draw_circle(p, 0.7 + (i % 7) * 0.25, Color(0.91, 0.94, 1.0, 0.36 + (i % 4) * 0.08))


func title() -> void:
	var backdrop: Texture2D = ui.get("title_bg", menu_backdrop)
	var size := backdrop.get_size() * menu_backdrop_scale
	var origin := menu_backdrop_origin
	if backdrop != menu_backdrop:
		size *= maxf(1056.0 / size.x, 594.0 / size.y)
		origin = Vector2(480, 270) - size * 0.5
	var drift := Vector2(sin(game.clock * 0.34) * 4, sin(game.clock * 0.23) * 2)
	draw_texture_rect(backdrop, Rect2(origin + drift, size), false)
	draw_rect(Rect2(0, 0, 960, 540), menu_tint)
	for i in snow.size():
		var p := Vector2(fposmod(snow[i].x + sin(game.clock * 0.7 + i) * 20, 960),
			fposmod(snow[i].y + game.clock * (12 + (i % 5) * 5), 540))
		draw_circle(p, 0.8 + (i % 5) * 0.32, Color(0.95, 0.94, 1.0, 0.26 + (i % 4) * 0.09), true, -1.0, true)
	if not draw_ui("title_logo", menu_logo):
		center("Crunch Before", Vector2(480, 151), 70, CREAM, true)
		center("Christmas", Vector2(480, 248), 85, CREAM, true)
	if not draw_ui("name_card_sipu", menu_name):
		plate(Rect2(354, 332, 252, 71), CREAM, 3)
		center("SIPU  •  CS STUDENT", Vector2(480, 376), 24, INK, true)
	button(menu_play, "play", game.title_armed and not game.using_pointer, false)


func boss_select_screen() -> void:
	draw_ui("boss_select/boss_select_bg", Rect2(0, 0, 960, 540))
	draw_ui("boss_select/boss_select_title", Rect2(330, 20, 300, 55))
	var mouse := get_local_mouse_position()
	for i in BOSS_CARDS.size():
		var r: Rect2 = BOSS_CARDS[i]
		var hover: bool = r.has_point(mouse) if game.using_pointer else game.boss_focus == i
		var pressed: bool = hover and game.menu_mouse_state == "boss_select" and r.has_point(game.menu_mouse_origin)
		var pose := "pressed" if pressed else ("hover" if hover else "normal")
		draw_ui(BOSS_CARD_KEYS[i], r)
		draw_ui("boss_select/boss_card_frame_" + pose, r)
		center("Full exam" if i == 0 else "Start at phase %d" % (i + 1), Vector2(r.get_center().x, 473), 19, CREAM)
	button(BOSS_BACK, "back", false)
	center("A: Confirm  •  B: Back" if game.using_pad else ("Click a boss to confirm" if game.using_pointer else
		"Enter: Confirm  •  Esc: Back"), Vector2(480, 510), 18, CREAM)


func loadout_screen() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.055, 0.044, 0.09, 0.24))
	if loadout_portrait == null and not loadout_portrait_path.is_empty():
		loadout_portrait = load(loadout_portrait_path)
	if loadout_portrait != null:
		var origin := Vector2(730, 456) - loadout_portrait_pivot * Reel.ART_SCALE
		draw_texture_rect(loadout_portrait, Rect2(origin, loadout_portrait.get_size() * Reel.ART_SCALE), false)
	draw_ui("loadout_panel", Rect2(52, 56, 498, 413))
	center("Loadout", Vector2(303, 154), 42, INK, true)
	center("Start at " + game.PHASES[game.starting_phase].capitalize(), Vector2(303, 192), 21, RED)
	var mouse := get_local_mouse_position()
	for i in LOADOUT.size():
		weapon_card(i, LOADOUT[i], LOADOUT[i].has_point(mouse) if game.using_pointer else game.loadout_focus == i)
	button(START_EXAM, "start", game.loadout_focus == 2)
	button(STORY, "prologue", game.loadout_focus == 3)
	center("A: Confirm  •  B: Back  •  Y: Prologue" if game.using_pad else
		("Click arrows to change weapons" if game.using_pointer else "Enter: Confirm  •  Esc: Back  •  R: Prologue"),
		Vector2(303, 440), 16, NAVY)


func weapon_card(slot: int, r: Rect2, focused: bool) -> void:
	var weapon: int = game.loadout[slot]
	draw_ui("loadout_weapon_card_focused" if focused else "loadout_weapon_card_normal", r)
	label("STARTING" if slot == 0 else "BACKUP", r.position + Vector2(13, 20), 13, RED, true)
	label(game.WEAPONS[weapon], r.position + Vector2(12, 39), 18, INK)
	var lane := Rect2(r.position + Vector2(LOADOUT_ARROW, 48), Vector2(r.size.x - LOADOUT_ARROW * 2.0, 58))
	draw_weapon_preview(weapon, lane)
	center(WEAPON_TAGLINES[weapon], Vector2(r.get_center().x, r.end.y - 14), 14, NAVY)


## Loops a few shots of `weapon` across `lane` using the same art and the same
## pattern (fan, homing curve, lob and bounce) the weapon has in a fight.
func draw_weapon_preview(weapon: int, lane: Rect2) -> void:
	var muzzle := Vector2(lane.position.x + 10, lane.get_center().y + (12.0 if weapon == 3 else 0.0))
	var target := Vector2(lane.end.x - 15, lane.position.y + 29)
	# Dotted guide of the pattern, so a still frame still shows fan / curve / lob.
	if weapon != 0:
		for k in (5 if weapon == 1 else 1):
			var guide_age := 0.0
			while guide_age < PREVIEW_LOOP:
				var guide := preview_shot(weapon, guide_age, muzzle, target, k)
				if guide.is_empty():
					break
				if lane.grow(-3).has_point(guide.p):
					draw_circle(guide.p, 1.3, Color(INK, 0.32))
				guide_age += 0.035
	var shots: int = [4, 2, 3, 2][weapon]
	var shot_scale: float = [0.42, 0.34, 0.4, 0.36][weapon]
	for n in shots:
		var age := fposmod(game.clock - n * PREVIEW_LOOP / shots, PREVIEW_LOOP)
		var pellets := 5 if weapon == 1 else 1
		for k in pellets:
			var pose := preview_shot(weapon, age, muzzle, target, k)
			if pose.is_empty():
				continue
			var point: Vector2 = pose.p
			if not lane.grow(-2).has_point(point):
				continue
			var art_key: String = SHOT_KEYS[weapon]
			if not draw_projectile(art_key, point, pose.angle, "pen_shot_loop" if weapon == 0 else "", age, pose.alpha, shot_scale):
				token(point, 3, game.COLORS[weapon])
			if pose.get("hit", false):
				ink_star(target, 10.0, game.COLORS[weapon], float(n))
	ink_star(muzzle, 5.0 + 2.0 * absf(sin(game.clock * 9.0)), game.COLORS[weapon], 3.0)


func preview_shot(weapon: int, age: float, muzzle: Vector2, target: Vector2, pellet: int) -> Dictionary:
	var span := target.x - muzzle.x
	match weapon:
		0:
			var p := muzzle + Vector2(age * 300.0, 0)
			if p.x > target.x:
				return {}
			return {"p": p, "angle": 0.0, "alpha": 1.0, "hit": p.x > target.x - 8}
		1:
			var reach := span * 0.72
			var travel := age * 330.0
			if travel > reach:
				return {}
			var angle: float = (pellet - 2) * game.SPREAD_STEP * 2.2
			return {"p": muzzle + Vector2.from_angle(angle) * travel, "angle": angle,
				"alpha": clampf((reach - travel) / 30.0, 0.0, 1.0)}
		2:
			var t := age / 0.8
			if t > 1.0:
				return {}
			var control := Vector2(muzzle.x + span * 0.45, muzzle.y + 34.0)
			var p := muzzle.lerp(control, t).lerp(control.lerp(target, t), t)
			var tangent := (control - muzzle).lerp(target - control, t)
			return {"p": p, "angle": tangent.angle(), "alpha": 1.0, "hit": t > 0.93}
		_:
			# Lob: rise, land, hop twice, matching the fight's bounce damping.
			var floor_y := muzzle.y + 8.0
			var p := muzzle
			var v := Vector2(span / 0.95, -150.0)
			var g := 620.0
			var step := 1.0 / 120.0
			var t := 0.0
			var hops := 0
			while t < age:
				v.y += g * step
				p += v * step
				if p.y > floor_y:
					p.y = floor_y
					hops += 1
					if hops > 2:
						return {}
					v.y = -absf(v.y) * 0.62
				t += step
			if p.x > target.x:
				return {}
			return {"p": p, "angle": -age * 9.0, "alpha": 1.0, "hit": p.x > target.x - 10}


func book() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color("#332738"))
	var page := 1 if game.story_step < 3 else 2
	var panel: int = game.story_step % 3
	var reveal: float = ease(clampf(game.story_time / game.STORY_REVEAL, 0.0, 1.0), 0.65)
	var art_key := "intro/page_%d" % page
	if art.has(art_key):
		draw_texture_rect(art[art_key], COMIC_PAGE, false)
		for i in range(panel, 3):
			var cover_alpha := 1.0 - reveal if i == panel else 1.0
			if cover_alpha > 0.0:
				var panel_rect: Rect2 = COMIC_PANELS[page - 1][i]
				var r := Rect2(COMIC_PAGE.position + panel_rect.position * 0.875, panel_rect.size * 0.875)
				var cover: Texture2D = ui.get("comic_panel_cover_wide" if panel_rect.size.x > 500.0 else "comic_panel_cover")
				if cover:
					draw_texture_rect(cover, r, false, Color(1, 1, 1, cover_alpha))
				else:
					plate(r, Color("#c0a47d", cover_alpha), 0.0 if i == panel else 2.0)
		if game.story_turn > 0.0 and art.has("intro/page_1"):
			draw_page_turn(art["intro/page_1"])
		book_controls()
		return
	plate(Rect2(30, 32, 900, 464), CREAM, 7)
	center("An Endterm Story", Vector2(480, 85), 37, INK, true)
	for i in 3:
		var r := Rect2(52 + 290 * i, 106, 276, 351)
		plate(r, Color("#e6ccb0") if i > panel else [NAVY, Color("#5b3e55"), GREEN][i], 4)
		if i <= panel:
			draw_book_panel((page - 1) * 3 + i, r)
			if i == panel and reveal < 1.0:
				draw_rect(r.grow(-3), Color(CREAM, 0.9 * (1.0 - reveal)))
			var caption_box := Rect2(r.position + Vector2(11, 267), Vector2(254, 74))
			plate(caption_box, CREAM, 3)
			var index := (page - 1) * 3 + i
			var caption: String = CAPTIONS[index]
			var lines := wrap_caption(caption, 227, 18)
			for line in lines.size():
				center(lines[line], Vector2(r.get_center().x, caption_box.position.y + 24 + line * 19), 18, INK, index == 5)
	book_controls()


func draw_page_turn(previous: Texture2D) -> void:
	var t: float = ease(1.0 - game.story_turn / game.STORY_TURN, -2.0)
	var fold := COMIC_PAGE.position.x + COMIC_PAGE.size.x * (1.0 - t)
	var curl := 72.0 * sin(PI * t)
	var a := COMIC_PAGE.position
	var b := COMIC_PAGE.end
	var corners := PackedVector2Array([a, Vector2(fold, a.y + curl * 0.26),
		Vector2(maxf(a.x, fold - curl), b.y - curl * 0.22), Vector2(a.x, b.y)])
	var uv := PackedVector2Array([Vector2.ZERO, Vector2(1, 0), Vector2.ONE, Vector2(0, 1)])
	draw_polygon(corners, PackedColorArray([Color.WHITE]), uv, previous)
	if curl > 0.0:
		draw_colored_polygon(PackedVector2Array([corners[1], corners[2],
			corners[2] + Vector2(curl * 0.66, 0), corners[1] + Vector2(curl * 0.42, 0)]), Color("#b19370"))


func book_controls() -> void:
	var r := Rect2(255, 486, 450, 25)
	draw_ui("comic_skip_footer_textless", r)
	if game.story_hold > 0.0:
		var width: float = (r.size.x - 10.0) * clampf(game.story_hold / game.STORY_SKIP, 0.0, 1.0)
		draw_rect(Rect2(r.position + Vector2(5, 22), Vector2(width, 2)), GOLD)
	var controls := "A: Next  •  B or hold A: Skip" if game.using_pad else (
		"Click: Next  •  Hold click: Skip" if game.using_pointer else "Space: Next  •  Esc or hold Space: Skip")
	center(controls, Vector2(480, 503), 18, INK)


func wrap_caption(value: String, width: float, size: int) -> Array[String]:
	var lines: Array[String] = []
	for block_line in value.split("\n"):
		var line := ""
		for word in block_line.split(" "):
			var next := word if line.is_empty() else line + " " + word
			if not line.is_empty() and text_width(BODY, next, size) > width:
				lines.append(line)
				line = word
			else:
				line = next
		lines.append(line)
	return lines


func draw_book_panel(index: int, r: Rect2) -> void:
	var center_point := r.position + Vector2(138, 130)
	for i in 22:
		var p := r.position + Vector2(14 + (i * 97) % 241, 14 + (i * 53) % 235)
		draw_circle(p, 0.8 + i % 3 * 0.53, Color(CREAM, 0.34))
	match index:
		0:
			draw_arc(center_point - Vector2(0, 27), 79, PI, TAU, 40, CREAM, 6, true)
			draw_line(center_point + Vector2(0, -107), center_point + Vector2(0, 79), CREAM, 3, true)
			draw_line(center_point + Vector2(-76, -30), center_point + Vector2(76, -30), CREAM, 3, true)
			hero(center_point + Vector2(-18, 117), 1, 1.55, true)
			label("z z z", center_point + Vector2(40, 2), 24, GOLD, true)
		1:
			plate(Rect2(center_point - Vector2(92, 93), Vector2(184, 191)), CREAM, 6)
			center("NOTICE", center_point - Vector2(0, 37), 27, RED, true)
			for i in 4:
				draw_line(center_point + Vector2(-62, -12 + i * 19), center_point + Vector2(43 - (i % 2) * 15, -12 + i * 19), INK, 2, true)
			star(center_point + Vector2(54, 66), 17, RED)
		2:
			token(center_point, 90, GOLD)
			token(center_point, 79, CREAM)
			for i in 12:
				var direction := Vector2.from_angle(TAU * i / 12.0)
				draw_line(center_point + direction * 66, center_point + direction * 72, INK, 3, true)
			draw_line(center_point, center_point - Vector2(4, 59), RED, 5, true)
			draw_line(center_point, center_point - Vector2(13, 39), INK, 6, true)
		3:
			draw_arc(center_point - Vector2(0, 24), 79, PI, TAU, 30, CREAM, 6, true)
			plate(Rect2(center_point - Vector2(79, 26), Vector2(158, 130)), Color("#617e9c"), 5)
			for i in 14:
				var p := center_point + Vector2(-78 + (i * 31) % 150, -30 + (i * 23) % 133)
				draw_line(p, p + Vector2(17, -6), CREAM, 2, true)
			hero(center_point + Vector2(12, 118), 1, 1.63, true)
		4:
			for i in 3:
				plate(Rect2(center_point + Vector2(-85 + i * 9, 49 - i * 53), Vector2(170 - i * 18, 55)), Color("#ae724f"), 6)
			for x in [-23, 23]:
				oval(center_point + Vector2(x, -32), Vector2(16, 21), CREAM)
				oval(center_point + Vector2(x - 4, -27), Vector2(6, 12), INK)
			center("01", center_point + Vector2(0, 81), 29, INK, true)
		5:
			star(center_point, 119, GOLD)
			center("Crunch", center_point - Vector2(0, 13), 42, INK, true)
			center("Before", center_point + Vector2(0, 29), 38, INK, true)
			center("Christmas", center_point + Vector2(0, 72), 36, INK, true)


func fight() -> void:
	var limit: float = game.ARENA_END + 15.0
	draw_line(Vector2(limit - 16, 452), Vector2(limit + 22, 452), INK, 5, true)
	for i in 4:
		var mark := Vector2(limit - 13 + i * 9, 451)
		draw_line(mark, mark + Vector2(5, -4), GOLD.darkened(0.31), 2, true)
	oval(Vector2(game.position_in_arena.x, 451), Vector2(25, 5), Color(0.09, 0.05, 0.1, 0.45))
	boss()
	if game.phase == 2 and game.tree_rebalanced and game.state == "fight":
		var age: float = fposmod(game.attack_time, 4.0)
		var leaf := Vector2(574.0 - age * 12.0, 180.0 + age * 62.0)
		if not draw_fx("tree_rebalance_leaf", leaf, 0.0, 0.0, 0.7):
			oval(leaf, Vector2(5, 3), GREEN.lightened(0.42))
	if game.phase == 1:
		for side in [Vector2(game.QUEUE_GATE, 455), Vector2(game.QUEUE_ENTRY.x, 455)]:
			draw_line(side - Vector2(20, 0), side + Vector2(20, 0), GOLD, 2, true)
		queue_lane_label("OUT", Vector2(maxf(70, game.QUEUE_GATE), 397))
		queue_lane_label("IN", Vector2(game.QUEUE_ENTRY.x, 376))
	if game.phase == 2 and game.attack_windup() > 0.0:
		var origin: Vector2 = game.tree_socket(game.attack_index)
		draw_arc(origin, 8 + game.attack_windup() * 9, 0, TAU, 25, GOLD, 3, true)
		star(origin, 4 + game.attack_windup() * 8, CREAM)
	draw_combat_layers()


func draw_stack_tower(pink: bool) -> void:
	for item in game.tower:
		var top: bool = item == game.tower.back() and game.attack_windup() > 0
		var p: Vector2 = game.stack_position(item.tier, top)
		if item.pink != pink or item.get("parried", false):
			continue
		if top and item.pink and stack_card_is_held():
			continue
		if top:
			draw_arc(p, 21, 0, TAU, 24, GOLD, 3.0, true)
		draw_stack_block("stack_block", p, item.tier, item.pink)
		if item.pink:
			star(p + Vector2(22, 0), 6, GOLD)


func stack_card_is_held() -> bool:
	return game.phase == 0 and game.attack_index == 4 and game.attack_windup() > 0.0 \
		and not _stack_tell_frame(boss_reel("stack"), game.attack_index, game.attack_time).is_empty()


func draw_combat_layers() -> void:
	draw_stack_tower(false)
	for s in game.shots:
		if s.delay <= 0.0:
			draw_shot(s)
	draw_muzzle()
	draw_feedback()
	for e in game.enemies:
		if not e.pink and e.kind not in ["node", "orb", "seed", "freight", "sweep"] and not e.get("floor_sweep", false):
			draw_enemy(e)
	draw_fight_tells()
	draw_fighter_effects()
	draw_tree_sweep_tell()
	for e in game.enemies:
		if e.kind == "node" and not e.pink:
			draw_enemy(e)
			if e.orb_caster and not e.fired:
				queue_orb_tell(e)
		elif (e.kind in ["orb", "seed", "freight", "sweep"] or e.get("floor_sweep", false)) and not e.pink:
			draw_enemy(e)
	if game.queue_opening_warning():
		queue_entry_tell()
	for mark in game.floor_marks:
		if mark.age >= 0.0:
			draw_floor_mark(mark)
	draw_stack_tower(true)
	for e in game.enemies:
		if e.pink:
			draw_enemy(e)


func draw_tree_sweep_tell() -> void:
	var sweep_tell: int = game.tree_sweep_warning()
	if sweep_tell != game.TreeSweepTell.NONE:
		var badge := Vector2(game.position_in_arena.x + 88.0, game.QUEUE_ENTRY.y)
		var jump_now: bool = sweep_tell == game.TreeSweepTell.JUMP
		draw_lane_arrow(badge, not jump_now)
		var paper := GOLD.lerp(CREAM, 0.3 + 0.3 * sin(game.clock * 24.0)) if jump_now else CREAM
		draw_lane_action(badge, "JUMP" if jump_now else "WAIT", paper)


func draw_floor_mark(mark: Dictionary) -> void:
	var p := Vector2(mark.x, game.GROUND)
	var active: bool = mark.age >= mark.tell
	var age: float = mark.age - mark.tell if active else mark.age
	var width: float = mark.width + 12.0
	if not active:
		var footprint := p + Vector2(0, 5.0 if mark.kind == "root" else 0.0)
		draw_line(footprint - Vector2(width, 0), footprint + Vector2(width, 0), INK, 10, true)
		draw_line(footprint - Vector2(width, 0), footprint + Vector2(width, 0), GOLD, 5, true)
		match mark.kind:
			"overflow":
				draw_fx("stack_overflow_marker", p)
				var release := overflow_release_age(mark.tell)
				if age >= release:
					var drop := p - Vector2(0, 200.0 * (1.0 - inverse_lerp(release, mark.tell, age)))
					if not draw_projectile("", drop, (age - release) * 5.0, "stack_bookend", age - release):
						plate(Rect2(drop - Vector2(18, 24), Vector2(36, 48)), RED, 4)
						draw_line(drop + Vector2(-9, 10), drop + Vector2(8, -12), GOLD, 4, true)
			"root":
				if not draw_projectile("", p, 0.0, "tree_root_crack", age):
					draw_root_crack(p, width, age / mark.tell)
			"stomp":
				draw_rect(Rect2(p - Vector2(width, 30), Vector2(width * 2.0, 30)), Color(RED, 0.28))
		if mark.kind != "seed_landing":
			var label_pos := Vector2(clampf(p.x, 35.0, 925.0), p.y - 10.0 if mark.kind == "root" else p.y + 12.0)
			draw_lane_action(label_pos, "MOVE")
		return
	var inked := false
	match mark.kind:
		"overflow":
			inked = draw_projectile("", p, 0.0, "stack_overflow_burst", age)
		"root":
			inked = draw_projectile("", p, 0.0, "tree_root_eruption", age)
		"stomp":
			inked = draw_projectile("", p, 0.0, "tree_stomp_shockwave", age)
	if not inked:
		var lift := sin(clampf(age * 3.0, 0.0, 1.0) * PI)
		var height := (58.0 if mark.kind == "root" else 24.0) * lift
		draw_colored_polygon(PackedVector2Array([p - Vector2(width, 0), p - Vector2(width * 0.35, height * 0.7), p - Vector2(0, height), p + Vector2(width, 0)]), RED)
		draw_line(p - Vector2(width, 0), p + Vector2(width, 0), INK, 4, true)


func draw_root_crack(p: Vector2, width: float, progress: float) -> void:
	var seam := PackedVector2Array([p + Vector2(-width, -3), p + Vector2(-width * 0.57, -10),
		p + Vector2(-width * 0.23, -3), p + Vector2(width * 0.14, -13),
		p + Vector2(width * 0.50, -6), p + Vector2(width, -11)])
	var glow := GOLD.lerp(CREAM, clampf(progress, 0.0, 1.0))
	draw_polyline(seam, INK, 9.0, true)
	for branch in [[1, Vector2(9, -11)], [2, Vector2(-7, 13)], [3, Vector2(-6, -10)], [4, Vector2(8, 12)]]:
		var joint: Vector2 = seam[branch[0]]
		draw_line(joint, joint + branch[1], INK, 7.0, true)
		draw_line(joint, joint + branch[1], glow, 2.5, true)
	draw_polyline(seam, glow, 3.0, true)


func draw_fight_tells() -> void:
	if game.phase == 0 and game.attack_windup() > 0.0:
		if not game.tower.is_empty():
			var top: Dictionary = game.tower.back()
			if top.pink and not top.get("parried", false):
				stack_lane_tell(top)
	if game.phase == 2:
		for e in game.enemies:
			if e.kind == "seed" and e.stage < 2 and e.age >= e.split_after - 0.30:
				tree_split_tell(e)


func draw_fighter_effects() -> void:
	if game.dash > 0.0:
		draw_fx("dash_streak", game.position_in_arena - Vector2(game.dash_dir * 37, 31), 95, 0.0 if game.dash_dir > 0.0 else PI, 0.8)
		for i in [3, 2, 1]:
			hero(game.position_in_arena - Vector2(game.dash_dir * 16 * i, 0), game.dash_dir, 1.0, false, 0.22 / i)
	if game.hurt_stun > 0.0 or game.dash > 0.0 or game.super_charge > 0.0 or game.super_beam > 0.0 or game.state == "dead" or game.invulnerable < 0.22 or int(game.clock * 19) % 2 == 0:
		hero(game.position_in_arena, game.facing, 1.0, false)
	for i in range(0, game.effects.size(), 4 if low_detail else 1):
		draw_ink_particle(game.effects[i])
	if game.super_charge > 0.0 or game.super_beam > 0.0:
		draw_ultimate()


func death_body_position() -> Vector2:
	var age: float = game.defeat_time * 24.0
	var fall := smoothstep(2.0, 13.0, age)
	return Vector2(game.death_origin.x, lerpf(game.death_origin.y, game.GROUND, fall))


func draw_sipu_death() -> void:
	var tick: float = game.defeat_time * 24.0
	var body := death_body_position()
	var direction: float = game.facing
	var frame: Dictionary = reel.frame("defeat", maxf(0.0, tick - 2.0) / 24.0)
	if reel.clips.get("defeat", {}).get("frames", []).size() < 2 and tick < 13.0:
		frame = reel.frame("hurt", maxf(0.0, tick - 2.0) / 24.0)
	reel_pose(frame, body, direction, Vector2.ONE, 1.0, 1.0)
	if tick < 2.0:
		star(body - Vector2(-direction * 17.0, 43), 17, CREAM)
	if tick < 16.0 or tick >= 48.0:
		return
	var socket: Vector2 = body + Vector2(3.0 * direction, -50.0) * reel.sprite_scale
	var travel := smoothstep(22.0, 45.0, tick)
	var rise := Vector2(lerpf(socket.x, clampf(socket.x, 62.0, 898.0), travel), maxf(75.0, socket.y - 145.0 * travel))
	var clip := "death" if tick < 22.0 else ("death_rise" if tick < 38.0 else "death_exit")
	var age := (tick - (16.0 if tick < 22.0 else (22.0 if tick < 38.0 else 38.0))) / 24.0
	var ghost: Dictionary = reel.frame(clip, age)
	if clip == "death" and reel.clips.get("death", {}).get("frames", []).size() == 1:
		ghost = {}
	if not ghost.is_empty():
		reel_pose(ghost, rise, direction, Vector2.ONE, 1.0, 1.0)
	elif tick >= 38.0:
		var fade := 1.0 - (tick - 38.0) / 10.0
		star(rise + Vector2(-16, -9) * (2.0 - fade), 12 * fade, Color("#87e3ec", fade))
		star(rise + Vector2(15, 5) * (2.0 - fade), 8 * fade, Color(CREAM, fade))
	else:
		rise.x += sin(tick * 0.52) * 3.0 * travel
		var fallback: Dictionary = reel.frame("death", 0.0)
		if not fallback.is_empty():
			reel_pose(fallback, rise + Vector2(0, 58), direction, Vector2.ONE, 1.0, 1.0)
		draw_arc(rise - Vector2(0, 22), 15, PI, TAU, 20, CREAM, 2.5, true)


## Pseudo-random 0..1 that changes 12 times a second: the "line boil" of
## hand-inked animation, so particles look redrawn each drawing, not vector-smooth.
func boil(seed: float, i: int) -> float:
	var drawing := floorf(game.clock * 12.0)
	return fposmod(sin(seed * 12.9898 + i * 78.233 + drawing * 37.719) * 43758.5453, 1.0)


func draw_ink_particle(e: Dictionary) -> void:
	var fade := minf(1.0, e.life * 6) * (0.55 if game.phase == 0 and e.p.y >= 406.0 else 1.0)
	var grow := minf(1.0, e.life * 10)
	var fill: Color = e.color
	fill.a = fade
	var ink := Color(INK, fade)
	var kind: int = e.get("kind", 0)
	var seed: float = e.get("seed", 0.0)
	if kind == game.Ink.STREAK:
		var length: float = e.r * 6.0 * clampf(e.life / maxf(0.01, e.get("max_life", 0.2)), 0.2, 1.0)
		var tail: Vector2 = e.p - e.v.normalized() * length
		draw_line(tail, e.p, ink, e.r * 0.9 + 1.6)
		draw_line(tail.lerp(e.p, 0.25), e.p, fill, maxf(1.0, e.r * 0.45))
		return
	if kind == game.Ink.ZAP:
		# Hand-inked lightning: a zigzag that re-draws itself every 1/24 s.
		var points := PackedVector2Array([e.p])
		var heading: float = e.rot
		var length: float = e.r * (0.6 + 0.4 * clampf(e.life / maxf(0.01, e.get("max_life", 0.1)), 0.0, 1.0))
		var crackle := floorf(game.clock * 24.0)
		for k in 4:
			var swing := fposmod(sin(seed * 3.1 + k * 17.3 + crackle * 5.7) * 9137.1, 1.0) - 0.5
			points.append(points[k] + Vector2.from_angle(heading + swing * 1.4) * length / 4.0)
		draw_polyline(points, ink, 5.0)
		draw_polyline(points, Color(CREAM, fade), 2.2)
		draw_circle(points[points.size() - 1], 2.2, fill)
		return
	var radius: float = e.r * 1.5 * grow
	if kind == game.Ink.DROP:
		var wobble := 1.0 + (boil(seed, 0) - 0.5) * 0.25
		draw_circle(e.p, radius * wobble + 1.4, ink)
		draw_circle(e.p, radius * wobble, fill)
		draw_circle(e.p - Vector2(radius, radius) * 0.35, maxf(0.6, radius * 0.28), Color(CREAM, fade * 0.8))
		return
	if radius < 1.0:
		return
	var points := PackedVector2Array()
	for k in 5:
		var angle: float = e.get("rot", 0.0) + TAU * k / 5.0 + (boil(seed, k) - 0.5) * 0.5
		points.append(e.p + Vector2.from_angle(angle) * radius * (0.7 + boil(seed, k + 5) * 0.45))
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, ink, 1.4)


func draw_enemy(e: Dictionary) -> void:
	var c := PINK if e.pink else RED
	if e.pink or e.kind == "node" or (e.kind == "block" and not game.stack_lane_is_high(e.p.y)):
		var outline: float = e.radius * 1.25 + 4.0
		draw_arc(e.p, outline, 0, TAU, 24, INK, 6, true)
		draw_arc(e.p, outline, 0, TAU, 24, PINK.lightened(0.5) if e.pink else GOLD, 3, true)
	if e.kind in ["block", "practice"]:
		var clip := "stack_pink_card" if e.pink else "stack_floor_binder"
		var origin: Vector2 = e.p if e.pink else Vector2(e.p.x, game.GROUND)
		if not draw_projectile("", origin, 0.0, clip, e.age):
			draw_stack_block("stack_throw_block", e.p, e.stage, e.pink)
		else:
			center(str(e.stage + 1), e.p + Vector2(0, 4), 12, CREAM, true)
		if e.age < 0.25 and e.kind != "practice":
			draw_projectile("", e.p, 0.0, "stack_launch_accent", e.age)
		if e.kind == "practice":
			draw_arc(e.p, 21 + sin(game.clock * 9.0) * 3.0, 0, TAU, 28, PINK, 2.5, true)
	elif e.kind == "node":
		var ticket := Rect2(e.p + game.QUEUE_WALK_TICKET.position, game.QUEUE_WALK_TICKET.size)
		var lit: bool = e.flash > 0.0
		plate(ticket, CREAM if lit else Color("#bc453d"), 3.5)
		var meter := Rect2(ticket.position + Vector2(5, 7), Vector2(ticket.size.x - 10, 5))
		draw_rect(meter, INK)
		meter.size.x *= e.health / e.max_health
		draw_rect(meter, GOLD)
		for stripe in [20, 25, 30]:
			draw_line(ticket.position + Vector2(9, stripe), ticket.position + Vector2(ticket.size.x - 9, stripe), CREAM, 1.5, true)
		var charging: bool = e.kind == "node" and e.charged and not e.fired
		if charging:
			var charge := inverse_lerp(game.QUEUE_ORB_CHARGE_AGE, game.QUEUE_ORB_FIRE_AGE, e.age)
			draw_circle(e.p, e.radius + 7.0 + charge * 5.0, Color(GOLD, 0.30 + charge * 0.35), true, -1.0, true)
		var half := Vector2(e.radius, e.radius)
		var clip := "queue_porter_walk"
		var age: float = e.age
		if charging:
			clip = "queue_porter_charge"
			age -= game.QUEUE_ORB_CHARGE_AGE
		elif e.fired and e.age < game.QUEUE_ORB_FIRE_AGE + maxf(game.QUEUE_ORB_RECOVERY, projectile_clip_duration("queue_porter_recoil")):
			clip = "queue_porter_recoil"
			age -= game.QUEUE_ORB_FIRE_AGE
		var drawn := draw_projectile("", Vector2(e.p.x, game.GROUND), 0.0, clip, age)
		if not drawn and not draw_fx("queue_red_box", e.p, e.radius * 2.5):
			plate(Rect2(e.p - half, half * 2), c, 3)
		var badge: Vector2 = e.p + Vector2(0, 1)
		var leaving: bool = e.p.x - game.QUEUE_GATE < 44.0
		draw_circle(badge, 11, GOLD if leaving or e.orb_caster else CREAM, true, -1, true)
		draw_circle(badge, 9, INK, true, -1, true)
		center(str(e.stage + 1), badge + Vector2(0, 5), 16, GOLD if leaving or e.orb_caster else CREAM, true)
		if not drawn:
			for k in [-1, 1]:
				var tilt: float = sin(e.age * 19 + k) * 7
				draw_line(e.p + Vector2(k * 8, 15), e.p + Vector2(k * 8 + tilt, 24), INK, 4, true)
	elif e.kind == "seed":
		var sprite := "tree_parry_node" if e.pink else "tree_red_node"
		var drawn := draw_projectile("", e.p, e.v.angle(), "tree_seed_spin_pink" if e.pink else "tree_seed_spin", e.age) if e.stage == 0 else \
			draw_fx("tree_child_seed_pink" if e.pink else "tree_child_seed", e.p, 0.0, e.v.angle(), 1.0, e.pink)
		if not drawn and not draw_fx(sprite, e.p, 0.0, e.v.angle(), 1.0, e.pink):
			draw_line(e.p, e.p - e.v.normalized() * 21.0, c.darkened(0.2), 7, true)
			token(e.p, e.radius + 2.0, GOLD)
			token(e.p, e.radius, c)
		if e.stage == 0:
			tree_seed_heading(e)
	elif e.kind == "orb":
		var tail: Vector2 = e.p - e.v.normalized() * 22.0
		var warm := PINK if e.pink else Color("#e96a37")
		draw_line(tail, e.p, INK, 8, true)
		draw_line(tail, e.p, warm, 4, true)
		var parcel := "queue_priority_parcel_pink" if e.pink else "queue_priority_parcel"
		var drawn := draw_projectile("", e.p, 0.0, parcel, e.age)
		if not drawn and (not e.pink or not draw_fx("queue_parry_box", e.p, e.radius * 2.45, 0.0, 1.0, true)):
			token(e.p, e.radius, warm)
			draw_circle(e.p, e.radius * 0.48, CREAM, true, -1, true)
	elif e.kind == "freight" or e.kind == "sweep":
		var p := Vector2(e.p.x, game.GROUND)
		var clip := "queue_low_freight" if e.kind == "freight" else "tree_sweep_trail"
		if not draw_projectile("", p, 0.0, clip, e.age):
			if e.kind == "freight":
				plate(Rect2(p - Vector2(27, 31), Vector2(54, 29)), RED, 5)
				for x in [-13, 13]:
					draw_line(p + Vector2(x, -29), p + Vector2(x, -3), GOLD, 4, true)
			else:
				for i in 3:
					var q := p + Vector2(i * 18, -10 - i * 6)
					draw_line(p - Vector2(23, 11), q, INK, 12 - i * 2, true)
					draw_line(p - Vector2(23, 11), q, GREEN.lightened(0.35), 7 - i, true)
				token(p - Vector2(19, 13), 10, GOLD)


func draw_stack_block(key: String, p: Vector2, tier: int, pink: bool) -> void:
	if not draw_fx("enemy_parry_box" if pink else key, p, 0.0, 0.0, 1.0, pink):
		plate(Rect2(p - Vector2(16, 14), Vector2(32, 28)), PINK if pink else RED, 3)
	if not draw_fx("stack_number_badge", p):
		draw_circle(p, 8, INK)
	center(str(tier + 1), p + Vector2(0, 4), 12, CREAM, true)


func draw_muzzle() -> void:
	if game.muzzle > 0.0 or game.muzzle_fx_left > 0.0:
		var point: Vector2 = game.muzzle_point
		var tint: Color = game.COLORS[game.muzzle_weapon]
		var strength: float = game.muzzle / 0.115
		var angle: float = game.muzzle_aim.angle()
		if game.muzzle_fx_left > 0.0:
			var age: float = projectile_clip_duration("pen_muzzle_anim") - game.muzzle_fx_left
			draw_projectile("pen_muzzle", point, angle, "pen_muzzle_anim", age, shot_ink_alpha(point))
		elif game.muzzle_weapon == 1 and game.muzzle_special and draw_projectile("paper_ex", point, angle, "", 0.0, minf(1.0, strength) * shot_ink_alpha(point)):
			pass
		elif game.muzzle_weapon != 0 or not draw_projectile("pen_muzzle", point, angle, "", 0.0, minf(1.0, strength)):
			ink_star(point, (23 if game.muzzle_special else 15) * strength + 3, tint, 7.0)
			draw_circle(point, 3.0 if game.muzzle_special else 2.0, CREAM)


func stack_lane_tell(item: Dictionary) -> void:
	var lane: Vector2 = game.stack_lane(item.tier)
	var badge := lane - Vector2(92, 0)
	var color := PINK if item.pink else GOLD
	draw_line(badge, lane, INK, 8, true)
	draw_line(badge, lane, color, 3, true)
	draw_fx("lane_warning", badge + Vector2(54, 0), 60.0)
	plate(Rect2(badge - Vector2(19, 18), Vector2(38, 36)), color, 4)
	center("#" + str(item.tier + 1), badge + Vector2(0, 7), 20, INK, true)
	draw_lane_action(badge, "DUCK" if lane.y < 410.0 else ("JUMP" if game.jump_lesson >= 0.0 and game.jump_lesson < game.STACK_JUMP_LAUNCH else "WAIT"))


func draw_lane_action(badge: Vector2, action: String, paper: Color = CREAM) -> void:
	var key := "cue_badge_movement"
	if action == "PARRY":
		key = "cue_badge_parry"
	elif action == "WAIT":
		key = "cue_badge_timing"
	var box := Rect2(badge + Vector2(-32, -44), Vector2(64, 23))
	if draw_ui(key, box):
		center(action, badge + Vector2(7, -28), 13, INK if key == "cue_badge_movement" else CREAM, true)
	else:
		plate(box, paper, 2.5)
		center(action, badge + Vector2(0, -27), 15, INK, true)


func tree_split_tell(e: Dictionary) -> void:
	var ticks := ceilf(maxf(0.0, e.split_after - e.age) * Engine.physics_ticks_per_second - 0.0001)
	var split: Vector2 = game.tree_seed_split_point(e) if e.get("lob_seed", false) else e.p + e.v * ticks / Engine.physics_ticks_per_second
	for branch in [-1, 1]:
		var velocity: Vector2 = game.tree_seed_child_velocity(e, branch)
		var origin: Vector2 = game.tree_branch_origin(e, split, branch)
		var end := origin + velocity.normalized() * 69.0
		var color := PINK if e.pink and branch == 1 else GOLD
		draw_line(origin, end, INK, 6, true)
		draw_line(origin, end, color, 2.5, true)
		draw_arc(end, 6.0, 0, TAU, 16, color, 2.5, true)
		if velocity.y > 0.0 and origin.y < game.GROUND:
			var flight: float = (game.GROUND - origin.y) / velocity.y
			var floor_point := origin + velocity * flight
			if flight <= 1.2 and floor_point.x >= 32.0:
				draw_line(floor_point - Vector2(10, 0), floor_point + Vector2(10, 0), INK, 7, true)
				draw_line(floor_point - Vector2(8, 0), floor_point + Vector2(8, 0), color, 3, true)


func tree_seed_heading(e: Dictionary) -> void:
	var direction: Vector2 = e.v.normalized()
	var tip: Vector2 = e.p + direction * (e.radius + 19.0)
	for side in [-1, 1]:
		var arm: Vector2 = tip - direction * 10.0 + direction.orthogonal() * (side * 6.0)
		draw_line(arm, tip, INK, 6, true)
		draw_line(arm, tip, CREAM, 2.5, true)


func queue_entry_tell() -> void:
	draw_lane_arrow(game.QUEUE_ENTRY - Vector2(42, 0))


func draw_lane_arrow(point: Vector2, neutral: bool = false) -> void:
	if neutral or not draw_fx("lane_warning", point, 60):
		var tail := point + Vector2(24, 0)
		var tip := point - Vector2(24, 0)
		var color := CREAM if neutral else GOLD
		draw_line(tail, tip, INK, 10, true)
		draw_line(tail, tip, color, 5, true)
		for side in [-1, 1]:
			draw_line(tip, tip + Vector2(13, side * 10), INK, 10, true)
			draw_line(tip, tip + Vector2(13, side * 10), color, 5, true)


func queue_orb_tell(e: Dictionary) -> void:
	draw_arc(e.p, e.radius + 4.0, 0, TAU, 32, GOLD, 3.5, true)
	if not e.charged:
		var tip: Vector2 = e.p - Vector2(0, 24)
		for side in [-1, 1]:
			draw_line(tip, tip + Vector2(side * 8, -8), INK, 6, true)
			draw_line(tip, tip + Vector2(side * 8, -8), GOLD, 3, true)
		return
	var charge := inverse_lerp(game.QUEUE_ORB_CHARGE_AGE, game.QUEUE_ORB_FIRE_AGE, e.age)
	var socket: Vector2 = e.p - game.QUEUE_ORB_OFFSET
	draw_line(e.p - Vector2(8, 12), socket, Color(GOLD, 0.65), 3, true)
	var lane := PINK if e.stage % 2 == 1 else GOLD
	draw_lane_action(socket - Vector2(54, 0), "PARRY" if e.stage % 2 == 1 else "DUCK", lane)
	for i in 3:
		var tip := socket - Vector2(27 + i * 16, 0)
		for side in [-1, 1]:
			draw_line(tip, tip + Vector2(6, side * 5), INK, 5, true)
			draw_line(tip, tip + Vector2(6, side * 5), lane, 2, true)
	draw_circle(socket, 9.0 + charge * 9.0, Color(GOLD, 0.25 + charge * 0.4), true, -1.0, true)
	draw_arc(socket, 8.0 + charge * 7.0, 0, TAU, 24, GOLD, 3, true)
	star(socket, 5.0 + charge * 8.0, CREAM)


func draw_feedback() -> void:
	if game.aim_locked and game.state == "fight":
		var target: Vector2 = weapon_muzzle(game.aim, false) + game.aim * 39
		draw_arc(target, 9, 0, TAU, 30, GOLD, 2, true)
		draw_circle(target, 2, CREAM)
	if game.parry_window > 0.0:
		var glove: Vector2 = game.position_in_arena + Vector2(game.facing * 26, -48)
		draw_fx("parry_smear", glove, 48, 0.0 if game.facing > 0.0 else PI, game.parry_window / game.PARRY_WINDOW_TIME)
		draw_arc(glove, 12, 0, TAU, 18, PINK, 4, true)
		star(glove, 7, CREAM)
	if game.parry_confirm > 0.0:
		var t: float = 1.0 - game.parry_confirm / 0.125
		draw_arc(game.parry_point, 12 + 39 * t, 0, TAU, 33, Color(PINK, 1.0 - t), 5, true)
		if not draw_fx("parry_burst", game.parry_point, 37.0 + 24.0 * t, 0.0, 1.0 - t):
			star(game.parry_point, 25 * (1.0 - t) + 4, Color(CREAM, 1.0 - t * 0.7))
	for impact in game.impacts:
		if impact.has("clip"):
			draw_projectile("", impact.p, 0.0, impact.clip, impact.duration - impact.life)
			continue
		var t: float = 1.0 - impact.life / impact.duration
		var p: Vector2 = impact.p
		if impact.has("caption"):
			var box := Rect2(p + Vector2(-42, -t * 17.0), Vector2(84, 20))
			if not draw_ui("cue_cancelled", box):
				plate(box, CREAM, 2)
				center(impact.caption, box.get_center() + Vector2(0, 4), 12, INK, true)
			continue
		var radius := 30.0 if impact.special else (16.0 if impact.weapon in [1, 3] else 10.0)
		var clip := "pen_impact_anim" if impact.weapon == 0 else ""
		var opacity := 1.0 if projectile_clip_duration(clip) > 0.0 else 1.0 - t
		if impact.weapon < 0 or not draw_projectile(IMPACT_KEYS[impact.weapon], p, impact.v.angle(), clip, impact.duration - impact.life, opacity):
			ink_star(p, radius * (1.0 - t * 0.65), Color(impact.color, 1.0 - t * 0.65), radius)
		if impact.special:
			draw_arc(p, 17 + t * 39, 0, TAU, 32, Color(CREAM, 1.0 - t), 4, true)


func beam_contact_age(distance: float) -> float:
	var clip: Dictionary = fx_reel.clips.get("devin_beam_start", {})
	var frames: Array = clip.get("frames", [])
	# Visible core's leading edge in each 640 px startup frame.
	var reach := [40.0, 56.0, 81.0, 103.0, 305.0, 640.0]
	for i in mini(frames.size(), reach.size()):
		if distance <= reach[i] / 640.0 * game.SUPER_BEAM_LENGTH:
			return 0.0 if i == 0 else frames[i - 1].end
	return clip.get("duration", 0.0)


func draw_ultimate() -> void:
	var source: Vector2 = game.super_origin
	if game.super_charge > 0.0:
		var charge_age: float = game.SUPER_CHARGE_TIME - game.super_charge
		ultimate_fx("devin_icon_summon", source, charge_age, Vector2.ONE * Reel.ART_SCALE)
		return
	var age: float = game.SUPER_BEAM_TIME - game.super_beam
	var start_time: float = fx_reel.clips.get("devin_beam_start", {}).get("duration", 0.0)
	var end_time: float = fx_reel.clips.get("devin_beam_end", {}).get("duration", 0.0)
	var aim: Vector2 = game.super_aim
	# The beam grows out from behind the logo's centre and shares its bob, so the
	# two stay joined at every angle and during screen shake.
	var icon := source + Vector2(0, sin(age * 13.0) * 2.6)
	var start: Vector2 = icon + aim * game.SUPER_BEAM_OFFSET
	var beam_scale := Vector2(game.SUPER_BEAM_LENGTH / 640.0, Reel.ART_SCALE)
	draw_set_transform(start, aim.angle())
	if age < start_time:
		ultimate_fx("devin_beam_start", Vector2.ZERO, age, beam_scale)
	elif game.super_beam <= end_time:
		ultimate_fx("devin_beam_end", Vector2.ZERO, end_time - game.super_beam, beam_scale)
	else:
		ultimate_fx("devin_beam_loop", Vector2.ZERO, age - start_time, beam_scale)
	draw_set_transform(Vector2.ZERO)
	var impact_time: float = fx_reel.clips.get("devin_beam_impact", {}).get("duration", 0.0)
	var impact_age: float = age - game.super_contact_age
	if game.super_bar_phase == game.phase and game.super_bar_left > 0.0 and impact_age >= 0.0 and impact_age < impact_time:
		ultimate_fx("devin_beam_impact", game.super_hit_point, impact_age, Vector2.ONE * Reel.ART_SCALE)
	var fade_time: float = fx_reel.clips.get("devin_icon_fade", {}).get("duration", 0.0)
	if game.super_beam <= fade_time:
		ultimate_fx("devin_icon_fade", icon, fade_time - game.super_beam, Vector2.ONE * Reel.ART_SCALE)
	else:
		ultimate_fx("devin_icon_idle", icon, age, Vector2.ONE * Reel.ART_SCALE)


func ultimate_fx(tag: String, point: Vector2, age: float, factor: Vector2) -> void:
	var pose: Dictionary = fx_reel.frame(tag, age)
	if pose.is_empty():
		return
	var texture: Texture2D = pose.texture
	var rect := Rect2(point - pose.pivot * factor, texture.get_size() * factor)
	draw_texture_rect(texture, rect, false)


func draw_shot(s: Dictionary) -> void:
	var c: Color = game.COLORS[s.weapon]
	var p: Vector2 = s.p
	var direction: Vector2 = s.v.normalized()
	var key: String = SHOT_KEYS[s.weapon]
	var opacity := shot_ink_alpha(p)
	if s.special and s.weapon == 2:
		if draw_projectile("highlighter_ex", p, direction.angle(), "highlighter_ex_loop", s.age, opacity):
			draw_circle(p, 3, CREAM, true, -1, true)
			return
		if draw_projectile(key, p, direction.angle()):
			return
		draw_line(p - direction * 38, p, c, 7, true)
		draw_line(p - direction * 35, p, CREAM, 3, true)
		draw_set_transform(p, direction.angle())
		plate(Rect2(-10, -6, 24, 12), c, 2)
		draw_line(Vector2(-5, 0), Vector2(11, 0), CREAM, 3, true)
		draw_set_transform(Vector2.ZERO)
		return
	if s.special and s.weapon == 0:
		key = "pen_ex"
	elif s.weapon == 1 and not s.special and s.life - s.age < 0.08:
		key = "paper_unfold"
	var angle: float = (s.age * 12.0 if s.rolling else s.age * -5.0) if s.weapon == 3 else direction.angle()
	var clip := "pen_shot_loop" if key == "pen_shot" else ""
	if s.weapon == 1:
		draw_line(p - direction * (31.0 if s.special else 18.0), p + direction * 4.0, INK, 10 if s.special else 6, true)
		if s.special:
			draw_line(p - direction * 29.0, p, GOLD, 5, true)
			draw_arc(p, 10.0, 0, TAU, 16, GOLD, 2.5, true)
	var scale_for_shot := (1.05 if s.special else 0.65) if s.weapon == 1 else 1.0
	if draw_projectile(key, p, angle, clip, s.age, opacity, scale_for_shot):
		draw_circle(p, 3.0 if s.special else 2.0, CREAM, true, -1, true)
		return
	if s.special and s.weapon == 0:
		draw_line(p - direction * 46, p, c.darkened(0.52), 10, true)
		draw_set_transform(p, direction.angle())
		draw_colored_polygon(PackedVector2Array([Vector2(-15, -9), Vector2(0, -8), Vector2(16, 0),
			Vector2(0, 8), Vector2(-15, 9)]), INK)
		draw_colored_polygon(PackedVector2Array([Vector2(-13, -5), Vector2(-1, -5), Vector2(13, 0),
			Vector2(-1, 5), Vector2(-13, 5)]), c)
		draw_line(Vector2(-5, 0), Vector2(11, 0), CREAM, 2)
		draw_set_transform(Vector2.ZERO)
	elif s.weapon == 2:
		draw_line(p - direction * (37 if s.special else 15), p, c, 6 if s.special else 3, true)
		draw_line(p - direction * 11, p, CREAM, 3, true)
		if s.special:
			star(p, 9, c)
	elif s.weapon == 3:
		draw_set_transform(p, 0.0 if s.rolling else s.age * -5.0)
		var radius: float = s.radius
		plate(Rect2(-radius - 5, -radius, 2 * radius + 10, 2 * radius), c, 2.2)
		draw_line(Vector2(-3, -radius + 2), Vector2(-3, radius - 2), BLUE, 2, true)
		draw_set_transform(Vector2.ZERO)
	elif s.weapon == 1 and not s.special and s.life - s.age < 0.08:
		for k in [-1, 1]:
			draw_line(p + Vector2(k, k) * 3, p + Vector2(k, k * -1) * 8, CREAM, 2, true)
	else:
		draw_line(p - direction * 13, p, c, 3, true)
		token(p, s.radius, c)


func projectile_clip_duration(clip: String) -> float:
	return fx_reel.clips.get(clip, {}).get("duration", 0.0)


func shot_ink_alpha(point: Vector2) -> float:
	return 0.48 if game.phase == 0 and point.y > 403.0 else 0.76


func draw_projectile(key: String, point: Vector2, angle: float, clip: String = "",
		age: float = 0.0, opacity: float = 1.0, art_scale: float = 1.0) -> bool:
	var sprite: Dictionary = fx_reel.frame(clip, age) if not clip.is_empty() else {}
	if sprite.is_empty():
		sprite = fx.get(key, {})
	if sprite.is_empty():
		return false
	var texture: Texture2D = sprite.texture
	var factor := Reel.ART_SCALE * art_scale
	var size := texture.get_size() * factor
	draw_set_transform(point, angle)
	draw_texture_rect(texture, Rect2(-sprite.pivot * factor, size), false, Color(1, 1, 1, opacity))
	draw_set_transform(Vector2.ZERO)
	return true


func draw_fx(key: String, point: Vector2, width: float = 0.0, angle: float = 0.0,
		opacity: float = 1.0, parryable: bool = false) -> bool:
	if not fx.has(key) or fx[key].parryable != parryable:
		return false
	var sprite: Dictionary = fx[key]
	var texture: Texture2D = sprite.texture
	var ratio := Reel.ART_SCALE if width <= 0.0 else width / texture.get_width()
	draw_set_transform(point, angle)
	draw_texture_rect(texture, Rect2(-sprite.pivot * ratio, texture.get_size() * ratio), false, Color(1, 1, 1, opacity))
	draw_set_transform(Vector2.ZERO)
	return true


func hero(p: Vector2, direction: float, size: float, pose: bool, opacity: float = 1.0) -> void:
	if not pose and not hero_pose_overrides_ball():
		if not game.grounded:
			var use_ball := air_uses_ball(game.muzzle_aim)
			var air_age: float = game.ball_age if use_ball else (game.MUZZLE_EX_TIME if game.muzzle_special else 0.085) - game.muzzle
			var air: Dictionary = air_shot_frame(game.muzzle_aim, air_age) if game.muzzle > 0.0 else {}
			if not air.is_empty():
				reel_pose(air, p + BALL_CENTER if use_ball else p, direction, Vector2.ONE, size, opacity)
			else:
				draw_jump_ball(p, direction, size)
			return
		if game.ball_land > 0.0 and not game.crouched:
			var age: float = game.BALL_LAND_TIME - game.ball_land
			var land: Dictionary = reel.frame("jump_ball_land", age)
			if not land.is_empty():
				reel_pose(land, p + BALL_CENTER, direction, Vector2.ONE, size, opacity)
			elif reel.clips.get("jump", {}).get("frames", []).size() >= 9:
				reel_pose(reel.frame("jump", 0.0, 6 + mini(2, int(age * 24.0))), p, direction, Vector2.ONE, size, opacity)
			else:
				reel_pose(reel.frame("idle", game.clock), p, direction, Vector2.ONE.lerp(Vector2(1.2, 0.76), game.ball_land / game.BALL_LAND_TIME), size, opacity)
			return
	var frame: Dictionary = reel.frame("idle", game.clock) if pose else hero_frame()
	if not frame.is_empty():
		var stretch := Vector2.ONE
		if not pose:
			if game.duck_blend > 0.0 and duck_frame().is_empty():
				stretch = Vector2.ONE.lerp(Vector2(1.35, 0.37), game.duck_blend)
			elif game.land_pose > 0.0:
				stretch = Vector2(1.15, 0.85)
			elif game.jump_pose > 0.0:
				stretch = Vector2(0.9, 1.1)
			elif game.dash > 0.0:
				stretch = Vector2(1.08, 0.93)
		reel_pose(frame, p, direction, stretch, size, opacity)
		return
	var t := floorf(game.clock * 12) / 12
	var gait := sin(t * 22) * clampf(absf(game.motion.x) / 285.0, 0.0, 1.0)
	var bounce := sin(t * 8) * 2.4
	var sx := 1.22 if game.dash > 0 and not pose else 1.0
	draw_set_transform(p + Vector2(0, bounce), 0, Vector2(direction * size * sx, size / sx))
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


func draw_jump_ball(p: Vector2, direction: float, size: float) -> void:
	var entry_age: float = game.ball_age
	var spin_fraction: float = fposmod(game.ball_angle * direction, TAU) / TAU
	var entry: Dictionary = reel.clips.get("jump_ball_enter", {})
	var clip: Dictionary = reel.clips.get("jump_ball", {})
	var frame: Dictionary = reel.frame("jump_ball_enter", entry_age) if entry_age < entry.get("duration", 0.0) else reel.frame("jump_ball", spin_fraction * clip.get("duration", 0.0))
	if not frame.is_empty():
		reel_pose(frame, p + BALL_CENTER, direction, Vector2.ONE, size, 1.0)
		return
	reel_pose(reel.frame("jump", entry_age), p, direction, Vector2.ONE, size, 1.0)


func hero_frame() -> Dictionary:
	if game.state in ["dead", "timeout"]:
		var defeat: Dictionary = reel.frame("defeat", INF)
		return reel.frame("knockout", 0.0) if defeat.is_empty() else defeat
	if game.state in ["victory", "grade", "demo_end"]:
		return reel.frame("victory", 2.25 - game.victory_timer)
	if game.super_charge > 0.0 or game.super_beam > 0.0:
		var age: float = game.SUPER_CHARGE_TIME - game.super_charge if game.super_charge > 0.0 else game.SUPER_CHARGE_TIME + game.SUPER_BEAM_TIME - game.super_beam
		var ultimate: Dictionary = reel.frame("ultimate", age)
		if not ultimate.is_empty():
			return ultimate
		return reel.frame("shoot_up", age)
	if game.hurt_stun > 0.0:
		return reel.frame("hurt", 0.22 - game.hurt_stun)
	if game.dash > 0.0 or game.dash_recover > 0.0:
		var frames: Array = reel.clips.get("dash", {}).get("frames", [])
		var index := floori((1.0 - game.dash / game.DASH_TIME) * maxi(1, frames.size() - 1))
		return reel.frame("dash", 0.0, index)
	if game.parry_window > 0.0 or game.parry_confirm > 0.0:
		return reel.frame("parry", game.PARRY_WINDOW_TIME - game.parry_window + (0.125 - game.parry_confirm if game.parry_confirm > 0.0 else 0.0))
	var duck := duck_frame()
	if not duck.is_empty():
		return duck
	if running() and (game.muzzle > 0.0 or Input.is_action_pressed("shoot")):
		var direction: Vector2 = game.muzzle_aim if game.muzzle > 0.0 else game.aim
		var name: String = reel.shot_name(direction, true)
		if name.begins_with("run_"):
			var frame: Dictionary = reel.frame(name, game.clock)
			if not frame.is_empty():
				return frame
	if game.muzzle > 0.0:
		if game.muzzle_special and not is_straight_down(game.muzzle_aim):
			var ex: Dictionary = reel.frame("ex_release", game.MUZZLE_EX_TIME - game.muzzle)
			if not ex.is_empty():
				return ex
		var name: String = reel.shot_name(game.muzzle_aim, running())
		var age: float = (game.MUZZLE_EX_TIME if game.muzzle_special else 0.085) - game.muzzle
		return reel.frame(name, age)
	if game.land_pose > 0.0:
		return reel.frame("jump", 0.0, 3)
	if not game.grounded:
		return reel.frame("jump", 0.0, 0 if game.jump_pose > 0.056 else (1 if game.motion.y < 0.0 else 2))
	if running():
		return reel.frame("run", game.clock)
	if game.aim_locked:
		return reel.frame("aim_lock", game.clock)
	if game.phase == game.starting_phase and game.intro > 0.0:
		return reel.frame("intro", 1.35 - game.intro)
	return reel.frame("idle", game.clock)


func hero_pose_overrides_ball() -> bool:
	return game.state in ["dead", "timeout", "victory", "grade", "demo_end"] or game.hurt_stun > 0.0 or game.dash > 0.0 or game.dash_recover > 0.0 \
		or game.parry_window > 0.0 or game.parry_confirm > 0.0 or game.super_charge > 0.0 or game.super_beam > 0.0


func air_shot_frame(direction: Vector2, age: float = 0.0) -> Dictionary:
	if air_uses_ball(direction):
		return reel.frame("jump_ball_shoot", age)
	if direction.y < -0.5:
		return reel.frame(reel.shot_name(direction, false), age)
	if is_straight_down(direction) and reel.clips.has("air_shoot_straight_down"):
		return reel.frame("air_shoot_straight_down", age)
	return reel.frame("air_shoot_down" if direction.y > 0.5 else "air_shoot", age)


func is_straight_down(direction: Vector2) -> bool:
	return direction.y > 0.5 and absf(direction.x) < 0.1


func tucked_hurtbox() -> Rect2:
	if game.grounded or hero_pose_overrides_ball() or not reel.clips.has("jump_ball"):
		return Rect2()
	if game.muzzle > 0.0 and not air_uses_ball(game.muzzle_aim) and not air_shot_frame(game.muzzle_aim).is_empty():
		return Rect2()
	var box: Rect2 = reel.ball_body
	box.position += game.position_in_arena + BALL_CENTER
	return box


func air_uses_ball(direction: Vector2) -> bool:
	return absf(direction.y) < 0.5 and not game.aim_locked and reel.clips.has("jump_ball_shoot")


func duck_frame(firing: bool = false) -> Dictionary:
	if game.crouched:
		if firing or game.muzzle > 0.0 or Input.is_action_pressed("shoot"):
			var shot: Dictionary = reel.frame("duck_shoot", 0.0 if firing else maxf(0.0, 0.085 - game.muzzle))
			if not shot.is_empty():
				return shot
		if game.duck_blend < 1.0:
			var enter: Dictionary = reel.frame("duck_enter", game.duck_blend * reel.clips.get("duck_enter", {}).get("duration", game.DUCK_TRANSITION))
			if not enter.is_empty():
				return enter
		var idle: Dictionary = reel.frame("duck_idle", game.clock)
		return reel.frame("crouch", game.clock) if idle.is_empty() else idle
	if game.duck_blend > 0.0:
		return reel.frame("duck_exit", (1.0 - game.duck_blend) * reel.clips.get("duck_exit", {}).get("duration", game.DUCK_TRANSITION))
	return {}


func reel_pose(frame: Dictionary, p: Vector2, direction: float, stretch: Vector2, size: float, opacity: float) -> void:
	if frame.is_empty():
		return
	var tex: Texture2D = frame.texture
	var pivot: Vector2 = frame.pivot
	draw_set_transform(p, 0, stretch * size * reel.sprite_scale * Vector2(direction, 1))
	draw_texture(tex, -pivot, Color(1, 1, 1, opacity))
	draw_set_transform(Vector2.ZERO)


func running() -> bool:
	return game.grounded and absf(game.motion.x) > 35.0 and not game.aim_locked and not game.crouched


func weapon_muzzle(direction: Vector2, crouch: bool, special: bool = false) -> Vector2:
	var name: String = reel.shot_name(direction, running())
	var pose: Dictionary = reel.frame(name, game.clock if name.begins_with("run_") else 0.0)
	var center_offset := Vector2.ZERO
	if not game.grounded:
		var use_ball := air_uses_ball(direction)
		var air := air_shot_frame(direction, game.ball_age if use_ball else 0.0)
		if not air.is_empty():
			pose = air
			if use_ball:
				center_offset = BALL_CENTER
	elif special and not crouch and not is_straight_down(direction) and reel.clips.has("ex_release"):
		pose = reel.frame("ex_release", 0.0)
	var face: float = signf(direction.x) if absf(direction.x) > 0.001 else game.facing
	var offset := Vector2(0, -48) + direction * 29.0
	if not pose.is_empty() and pose.muzzle != Vector2.INF:
		offset = center_offset + (pose.muzzle - pose.pivot) * reel.sprite_scale * Vector2(face, 1)
	if crouch:
		var duck := duck_frame(true)
		if not duck.is_empty() and duck.muzzle != Vector2.INF:
			offset = (duck.muzzle - duck.pivot) * reel.sprite_scale * Vector2(face, 1)
		else:
			offset = Vector2(face * 39.0, -14.0)
	return game.position_in_arena + offset


func _cel_start(clips: RefCounted, pose: String, cel: int) -> float:
	var ends: PackedFloat64Array = clips.clips.get(pose, {}).get("ends", PackedFloat64Array())
	return ends[cel - 2] if cel > 1 and cel <= ends.size() else 0.0


func overflow_release_age(tell: float) -> float:
	var clips := boss_reel("stack")
	var impact := _cel_start(clips, "attack_overflow", 13)
	return tell * _cel_start(clips, "attack_overflow", 10) / impact if impact > 0.0 else 0.0


func _floor_attack_frame(clips: RefCounted, mark: Dictionary) -> Dictionary:
	var pose: String = {"overflow": "attack_overflow", "root": "attack_root", "stomp": "attack_stomp"}[mark.kind]
	var duration: float = clips.clips.get(pose, {}).get("duration", 0.0)
	var age := maxf(0.0, mark.age + mark.get("delay", 0.0))
	if duration <= 0.0:
		return clips.frame("telegraph", age)
	if mark.kind == "overflow":
		var impact := _cel_start(clips, pose, 13)
		if age < mark.tell:
			return clips.frame(pose, age * impact / mark.tell)
		age = impact + age - mark.tell
		return clips.frame(pose, age + 0.000001) if age < duration else {}
	var contact := _cel_start(clips, pose, 5 if mark.kind == "root" else 8)
	if age < mark.tell:
		return clips.frame(pose, age * contact / mark.tell)
	age = contact + age - mark.tell
	return clips.frame(pose, age + 0.000001) if age < duration else {}


func _stack_tell_frame(clips: RefCounted, index: int, time: float) -> Dictionary:
	var tell := ""
	var until := INF
	if game.jump_lesson >= 0.0 and game.jump_lesson < game.STACK_JUMP_LAUNCH:
		tell = "telegraph_low"
		until = game.STACK_JUMP_LAUNCH - game.jump_lesson
	elif index <= 5 and (game.jump_lesson >= game.STACK_JUMP_END or game.jump_lesson < 0.0):
		if index >= 3 and (game.tower.is_empty() or game.tower.back().get("parried", false)):
			return {}
		var pop := maxi(0, index - 3)
		tell = "telegraph_high" if pop == 1 else "telegraph_low"
		until = game.stack_pop_times()[pop] - time
	var duration: float = clips.clips.get(tell, {}).get("duration", 0.0)
	return clips.frame(tell, duration - until) if until >= 0.0 and until <= duration else {}


func _boss_attack_frame(key: String, clips: RefCounted) -> Dictionary:
	var index: int = game.attack_index
	var time: float = game.attack_time
	var windup: float = game.attack_windup()
	if key == "queue":
		var until_freight: float = game.queue_freight_next - game.queue_freight_time
		var shove := _cel_start(clips, "attack_enqueue", 8)
		var since_freight: float = game.QUEUE_FREIGHT_INTERVAL - until_freight
		if until_freight <= shove:
			return clips.frame("attack_enqueue", shove - until_freight + 0.000001)
		if since_freight >= 0.0 and since_freight < game.QUEUE_SHOVE_RECOVERY:
			return clips.frame("attack_enqueue", shove + since_freight + 0.000001)
	var incoming := ""
	var launch := -1.0
	var contact := 0.0
	if key == "queue" and index < game.QUEUE_SPAWN.size():
		incoming = "attack_enqueue"
		launch = game.queue_launch_time(index)
		contact = _cel_start(clips, incoming, 8)
	elif key == "binary_tree" and index < game.TREE_SHOOT.size():
		var sweep: bool = game.tree_is_sweep(index)
		incoming = "attack_sweep" if sweep else "attack_nodes"
		launch = game.TREE_SHOOT[index]
		contact = _cel_start(clips, incoming, 5 if sweep else game.TREE_SEED_RELEASE_CEL)
	if launch >= 0.0 and contact > 0.0 and time >= launch - contact and time < launch:
		return clips.frame(incoming, time - launch + contact)

	var last := ""
	var release := -1.0
	var release_age := 0.0
	var since_release := -1.0
	match key:
		"stack":
			if game.jump_lesson >= game.STACK_JUMP_LAUNCH and game.jump_lesson < game.STACK_JUMP_END:
				last = "attack_throw_low"
				since_release = game.jump_lesson - game.STACK_JUMP_LAUNCH
			elif index in [4, 5, 6]:
				last = "attack_throw_high" if index == 5 else "attack_throw_low"
				release = game.stack_pop_times()[index - 4]
			elif index in [1, 2, 3]:
				last = "attack_push"
				release = 0.16 + (index - 1) * 0.25
			if last.begins_with("attack_throw_") and not clips.clips.has(last):
				last = "attack_throw"
		"queue":
			if index > 0:
				last = "attack_enqueue"
				release = game.queue_launch_time(index - 1)
				release_age = _cel_start(clips, last, 8)
		"binary_tree":
			if index > 0:
				var sweep: bool = game.tree_is_sweep(index - 1)
				last = "attack_sweep" if sweep else "attack_nodes"
				release = game.TREE_SHOOT[index - 1]
				release_age = _cel_start(clips, last, 5 if sweep else game.TREE_SEED_RELEASE_CEL)
	if release >= 0.0:
		since_release = time - release
	var follow_age := since_release + release_age
	if last == "attack_push" or last.is_empty():
		if key == "stack":
			var tell := _stack_tell_frame(clips, index, time)
			if not tell.is_empty():
				return tell
	if since_release >= 0.0 and follow_age < clips.clips.get(last, {}).get("duration", 0.0):
		return clips.frame(last, follow_age + 0.000001)

	if key == "stack":
		var tell := _stack_tell_frame(clips, index, time)
		if not tell.is_empty():
			return tell
	for mark in game.floor_marks:
		if key == "binary_tree" and windup > 0.0:
			break
		if mark.kind in ["overflow", "root", "stomp"]:
			var frame := _floor_attack_frame(clips, mark)
			if not frame.is_empty():
				return frame
	if windup > 0.0:
		var duration: float = clips.clips.get("telegraph", {}).get("duration", game.WINDUP)
		var window: float = game.QUEUE_WINDUP if key == "queue" else game.FLOOR_TELL
		var progress := windup
		if launch >= 0.0 and contact > 0.0:
			progress = clampf(inverse_lerp(launch - window, launch - contact, time), 0.0, 1.0)
		return clips.frame("telegraph", progress * duration)
	return {}


func boss_frame(key: String, defeated: bool) -> Dictionary:
	var clips := boss_reel(key)
	var idle_pose := "desperation" if key == "binary_tree" and game.boss_hp < game.PHASE_HP[2] * 0.3 else "idle"
	var pose := idle_pose
	var age: float = game.clock
	if defeated:
		pose = "boss_knockout"
		age = game.KNOCKOUT_DURATION[game.phase] - game.victory_timer
		var collapse_duration: float = clips.clips.get("boss_knockout", {}).get("duration", 0.0)
		if key == "binary_tree" and age >= collapse_duration and clips.clips.has("boss_knockout_dazed"):
			pose = "boss_knockout_dazed"
			age -= collapse_duration
	elif game.intro > 0.0:
		pose = "transition" if key == "queue" else "intro"
		var intro_duration: float = game.EXAM_INTRO_DURATION
		if key == "queue" and game.phase != game.starting_phase:
			intro_duration = game.NEXT_QUESTION_DURATION
		age = intro_duration - game.intro
	else:
		var attack := _boss_attack_frame(key, clips)
		if not attack.is_empty():
			return attack
		if game.flash > 0.0:
			pose = "hurt"
			age = 0.083 - game.flash
	var frame: Dictionary = clips.frame(pose, age)
	return clips.frame("idle", game.clock) if frame.is_empty() else frame


func _boss_edges(frame: Dictionary) -> PackedInt32Array:
	if frame.has("left_edges"):
		return frame.left_edges
	var edges := PackedInt32Array()
	var texture: Texture2D = frame.texture
	var offset := Vector2i.ZERO
	var pixels: Image
	if texture is AtlasTexture:
		offset = Vector2i(texture.margin.position)
		pixels = texture.atlas.get_image()
	else:
		pixels = texture.get_image()
	if pixels != null and (not pixels.is_compressed() or pixels.decompress() == OK):
		pixels.convert(Image.FORMAT_RGBA8)
		var rgba := pixels.get_data()
		var width := pixels.get_width()
		var bounds := pixels.get_used_rect()
		edges.resize(texture.get_height())
		edges.fill(-1)
		for y in range(bounds.position.y, bounds.end.y):
			var row := y * width * 4 + 3
			for x in range(bounds.position.x, bounds.end.x):
				if rgba[row + x * 4] >= 128:
					edges[y + offset.y] = x + offset.x
					break
	frame["left_edges"] = edges
	return edges


func boss_sprite_rect(frame: Dictionary) -> Rect2:
	var feet := Vector2(game.BOSS.x, game.GROUND)
	return Rect2(feet - frame.pivot * Reel.ART_SCALE, frame.texture.get_size() * Reel.ART_SCALE)


func boss_impact_point(key: String, point: Vector2) -> Vector2:
	var frame := boss_frame(key, false)
	if frame.is_empty():
		return point
	var edges := _boss_edges(frame)
	if edges.is_empty():
		return point
	var sprite := boss_sprite_rect(frame)
	var row := floori((point.y - sprite.position.y) / Reel.ART_SCALE)
	if row < 0 or row >= edges.size() or edges[row] < 0:
		return point
	var ink_x := sprite.position.x + edges[row] * Reel.ART_SCALE + 2.0
	return Vector2(maxf(ink_x, point.x), point.y)


func boss() -> void:
	if game.intro > 0.0 and not boss_reel_ready(game.phase):
		return
	var defeated: bool = game.state in ["boss_knockout", "victory", "grade", "demo_end"]
	var knockout_age: float = game.KNOCKOUT_DURATION[game.phase] - game.victory_timer
	var frame := boss_frame(BOSS_KEYS[game.phase], defeated)
	if not frame.is_empty():
		var feet := Vector2(game.BOSS.x, game.GROUND)
		oval(feet, Vector2(96, 8), Color(0.08, 0.04, 0.08, 0.45))
		var texture: Texture2D = frame.texture
		var rect := boss_sprite_rect(frame)
		if defeated and knockout_age < 0.083 and boss_reels[BOSS_KEYS[game.phase]].clips.get("boss_knockout", {}).get("frames", []).size() <= 2:
			draw_texture_rect(texture, rect, false, GOLD)
			return
		draw_texture_rect(texture, rect, false)
		if game.flash > 0.0:
			draw_texture_rect(texture, rect, false, Color(1.0, 0.87, 0.62, game.flash / 0.083 * 0.5))
		return
	var p: Vector2 = game.BOSS
	var color: Color = [Color("#ae724f"), BLUE, GREEN][game.phase]
	if game.flash > 0:
		color = color.lerp(CREAM, 0.69)
	var anticipation: bool = game.attack_windup() > 0.0
	if anticipation:
		p.x -= 20 * game.attack_windup()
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
		if defeated:
			draw_line(e + Vector2(-6, -6), e + Vector2(6, 6), INK, 4, true)
			draw_line(e + Vector2(-6, 6), e + Vector2(6, -6), INK, 4, true)
		else:
			oval(e - Vector2(5, -2), Vector2(6, 12), INK)
		draw_line(e + Vector2(-14, -23), e + Vector2(14, -23 + k * (8 if anticipation else -5)), INK, 5, true)
	oval(p + Vector2(0, 3), Vector2(29, 7 if anticipation else 14), INK)
	draw_line(p + Vector2(-18, 0), p + Vector2(18, 0), CREAM, 6, true)
	if anticipation:
		star(p + Vector2(-112, -38), 15, GOLD)


func hud() -> void:
	draw_ui("hud_weapon_box", Rect2(24, 24, 232, 72))
	if draw_ui("hp_%d" % game.hp, Rect2(33, 28, 52, 64)):
		label(game.WEAPONS[game.loadout[game.selected]], Vector2(92, 52), 17, GOLD)
	else:
		label("H P", Vector2(40, 48), 14, CREAM)
		for i in 3:
			star(Vector2(92 + i * 25, 45), 10, RED if i < game.hp else Color("#6f647d"))
		label(game.WEAPONS[game.loadout[game.selected]], Vector2(40, 75), 17, GOLD)
	for i in 2:
		var r := Rect2(181 + i * 31, 61, 25, 24)
		var active: bool = i == game.selected
		draw_ui("hud_weapon_chip_active" if active else "hud_weapon_chip", r.grow(3.0 if active and game.swap_pulse > 0.0 else 0.0))
		center(["P", "W", "H", "E"][game.loadout[i]], r.get_center() + Vector2(0, 6), 16, INK, true)
	draw_ui("hud_boss_clock_box", Rect2(307, 24, 346, 72))
	center("1–1   /   " + game.PHASES[game.phase], Vector2(480, 49), 19, NAVY)
	var channels := phase_channels()
	for i in range(game.starting_phase, game.PHASES.size()):
		var r: Rect2 = channels[i - game.starting_phase]
		var pose := "active" if i == game.phase else ("cleared" if i < game.phase else "upcoming")
		draw_ui_fill("hud_health_channel_" + pose, r, 1.0)
		if i == game.phase:
			if i == game.super_bar_phase and game.super_bar_left > 0.0:
				var drain: float = minf(1.0, game.super_bar_left / game.SUPER_BAR_DRAIN)
				var trail: float = lerpf(game.boss_hp, game.super_bar_from, drain)
				draw_ui_fill("hud_health_channel_trail", r, trail / game.PHASE_HP[i])
			draw_ui_fill("hud_health_channel_fill", r, game.boss_hp / game.PHASE_HP[i])
			if i == game.super_bar_phase and game.super_bar_left > game.SUPER_BAR_DRAIN:
				draw_rect(r, Color(CREAM, (game.super_bar_left - game.SUPER_BAR_DRAIN) / game.SUPER_BAR_HOLD * 0.65))
	var deadline: String = "Deadline  " + game.formatted_deadline()
	var deadline_left := 480.0 - (text_width(BODY, deadline, 16) + 21.0) * 0.5
	draw_ui("endterm_clock", Rect2(deadline_left, 69, 16, 18))
	label(deadline, Vector2(deadline_left + 21, 83), 16, NAVY)
	var shake_x := sin(game.need_card_hint * 92.0) * maxf(0.0, game.need_card_hint - 1.25) * 17.0
	draw_ui("hud_super_box", Rect2(701 + shake_x, 24, 235, 72))
	for i in 5:
		var x := 716.0 + i * 26 + shake_x
		var progress := clampf(game.cards - i, 0.0, 1.0)
		var filled := Rect2(x, 37, 20, 34)
		draw_ui("hud_super_card_empty", filled)
		if progress >= 1.0:
			draw_ui("hud_super_card_ready", filled)
		elif progress > 0.0:
			draw_ui_fill("hud_super_card_filled", filled, progress, true)
	var card_tint := GOLD if game.cards >= 1.0 else CREAM
	label("Y • EX" if game.using_pad else "V • EX", Vector2(850 + shake_x, 50), 14, card_tint)
	label("RB • ULT" if game.using_pad else "B • ULT", Vector2(850 + shake_x, 67), 14, card_tint)
	if game.need_card_hint > 0.0:
		hint("Need a card", Vector2(817, 112))


func phase_channels() -> Array[Rect2]:
	var count: int = game.PHASES.size() - game.starting_phase
	var gap := 6.0
	var width := (300.0 - gap * (count - 1)) / count
	var channels: Array[Rect2] = []
	for i in count:
		channels.append(Rect2(330 + i * (width + gap), 58, width, 10))
	return channels


func control_summary() -> String:
	if game.using_pad:
		return "MOVE  D-PAD/STICK   •   JUMP/PARRY  A   •   SHOOT  RT/X   •   DASH  B   •   AIM LOCK  LT   •   SWAP  LB   •   EX  Y   •   ULT  RB"
	return "MOVE  WASD/ARROWS   •   JUMP/PARRY  SPACE/Z   •   SHOOT  X   •   DASH  C   •   AIM LOCK  SHIFT   •   SWAP  Q   •   EX  V   •   ULT  B"


func fight_hints() -> void:
	var instruction := fight_hint()
	if not instruction.is_empty():
		hint(instruction, Vector2(480, 118))


func fight_hint() -> String:
	if game.intro > 0.0:
		return ""
	var primary := primary_fight_hint()
	return primary if not primary.is_empty() else secondary_fight_hint()


func fight_banner() -> String:
	if game.intro > 0.0:
		return "READY?" if game.phase == game.starting_phase else "NEXT QUESTION!"
	return ""


func secondary_fight_hint() -> String:
	if game.phase == 1 and game.intro <= 0.0 and game.attack_cycle == 0 and (
			game.attack_index == 0 or game.enemies.any(func(e: Dictionary) -> bool: return e.kind == "node" and e.stage == 0)):
		return "Hold %s to shoot the walker" % ("RT" if game.using_pad else "X")
	var parry_teaching: bool = game.parries == 0 and game.phase == 0 and game.enemies.any(func(e: Dictionary) -> bool: return e.pink and e.kind in ["block", "practice"])
	if game.phase == 0 and game.jump_lesson >= game.STACK_JUMP_LAUNCH and game.jump_lesson < game.STACK_JUMP_END:
		return "Hop over the low block with %s" % ("A" if game.using_pad else "Space/Z")
	if parry_teaching:
		return "Tap %s to hop toward pink, then tap again near it" % ("A" if game.using_pad else "Space/Z")
	return ""


func primary_fight_hint() -> String:
	if game.spread_hint > 0.0:
		return "Paper Spread is close range. Move closer!"
	if game.phase == 0 and game.elapsed < 2.1 and game.parries == 0:
		return "Hold RT to shoot   •   A to jump   •   Down to duck" if game.using_pad else "Hold X to shoot   •   Space/Z to jump   •   Down to duck"
	if game.parries == 1 and game.elapsed < game.first_parry_time + 4.0:
		return "Parries fill cards. 1 card = Ultimate (%s) or EX (%s)" % (["RB", "Y"] if game.using_pad else ["B", "V"])
	return ""


func queue_lane_label(value: String, point: Vector2) -> void:
	plate(Rect2(point - Vector2(24, 11), Vector2(48, 22)), CREAM, 2)
	center(value, point + Vector2(0, 5), 15, NAVY, true)


func hint(value: String, point: Vector2) -> void:
	var width := maxf(132.0, text_width(BODY, value, 17) + 32.0)
	draw_ui_strip("tutorial_hint", point, width)
	center(value, point + Vector2(0, 6), 17, NAVY)


func dialog() -> void:
	draw_rect(Rect2(0, 0, 960, 540), Color(0.05, 0.04, 0.08, 0.70))
	if game.state == "grade" and draw_ui("endterm_results", Rect2(306, 76, 348, 294)):
		draw_results()
		return
	draw_ui("blank_panel", Rect2(244, 110, 472, 338))
	match game.state:
		"pause":
			draw_pause()
		"quit_confirm":
			draw_ui("title_leave_this_exam", Rect2(330, 188, 300, 55))
			center("This attempt won't be graded.", Vector2(480, 292), 22, NAVY)
			modal_button(PRIMARY, "Keep Playing", game.menu_focus == 0)
			modal_button(SECONDARY, "Return to Title", game.menu_focus == 1)
		"dead":
			draw_ui("title_see_me_after_class", Rect2(330, 188, 300, 55))
			center("EXAM PROGRESS  •  %d%%" % int(game.progress() * 100), Vector2(480, 276), 16, NAVY)
			draw_ui("exam_progress_frame", Rect2(314, 293, 332, 15))
			draw_ui_fill("exam_progress_fill", Rect2(317, 296, 326, 9), game.progress())
			center("Retry: %s  •  %s" % [game.PHASES[game.starting_phase].capitalize(),
				"Fresh deadline" if game.exam_remaining <= 0.0 else game.formatted_deadline() + " carries over"],
				Vector2(480, 342), 18, NAVY)
			modal_button(DEFEAT_ACTIONS[0], "Retry", game.menu_focus == 0, true)
			modal_button(DEFEAT_ACTIONS[1], "Return to Title", game.menu_focus == 1, true)
		"grade":
			center("Exam Results", Vector2(480, 212), 48, INK, true)
			center("TIME %s    •    HITS TAKEN %d    •    PARRIES %d" % [game.formatted_time(), 3 - game.hp, game.parries], Vector2(480, 249), 18, NAVY)
			center(game.grade(), Vector2(480, 353), 69, RED, true)
			modal_button(PRIMARY, "Retry", game.menu_focus == 0)
			modal_button(SECONDARY, "Continue", game.menu_focus == 1)
		"demo_end":
			draw_ui("title_winter_break", Rect2(330, 188, 300, 55))
			center("Sipu passed Data Structures.", Vector2(480, 277), 23, NAVY)
			modal_button(Rect2(386, 374, 188, 46), "Return to Title", true)


func draw_pause() -> void:
	if game.pause_controls:
		center("Controls", Vector2(480, 216), 35, INK, true)
		var controls := control_summary().split("   •   ")
		for i in controls.size():
			label(controls[i], Vector2(300 + 192 * (i % 2), 252 + 30 * (i / 2)), 17, NAVY)
		modal_button(CONTROLS_BACK, "Back", true)
		return
	center("Paused", Vector2(480, 209), 38, INK, true)
	center("Deadline paused: " + game.formatted_deadline(), Vector2(480, 254), 22, NAVY)
	var titles := ["Controls", "Sound: Off" if game.audio.muted else "Sound: On",
		"Film: On" if game.film_enabled else "Film: Off"]
	for i in PAUSE_OPTIONS.size():
		var r: Rect2 = PAUSE_OPTIONS[i]
		draw_ui("modal_button_frame_" + button_pose(r, game.menu_focus == i + 4), r)
		center(titles[i], r.get_center() + Vector2(0, 6), 16, INK)
	for i in VOLUME_CONTROLS.size():
		var r: Rect2 = VOLUME_CONTROLS[i]
		var track: Rect2 = volume_track(i)
		var gain: float = game.audio.gain[i]
		var selected: bool = not game.using_pointer and game.menu_focus == i + 2
		var title := "%s  %d%%" % [["Music", "SFX"][i], roundi(gain * 100.0)]
		center(title, Vector2(r.get_center().x, r.position.y + 14.0), 17, RED if selected else NAVY)
		var style := "_focus" if selected else "_normal"
		draw_ui("modal_slider_track" + style, track)
		draw_ui_fill("modal_slider_fill" + style, track, gain)
		draw_ui("modal_slider_thumb" + style,
			Rect2(track.position.x + track.size.x * gain - 6.0, track.position.y - 2.0, 12, 12))
	modal_button(PRIMARY, "Resume", game.menu_focus == 0)
	modal_button(SECONDARY, "Leave Exam", game.menu_focus == 1)


func volume_track(index: int) -> Rect2:
	var r: Rect2 = VOLUME_CONTROLS[index]
	return Rect2(r.position + Vector2(6, 23), Vector2(r.size.x - 12, 8))


func volume_control_at(point: Vector2) -> int:
	if game.pause_controls:
		return -1
	for i in VOLUME_CONTROLS.size():
		if VOLUME_CONTROLS[i].has_point(point):
			return i
	return -1


func adjust_volume(index: int, x: float) -> void:
	var track := volume_track(index)
	game.audio.set_volume(index, (x - track.position.x) / track.size.x)


func draw_results() -> void:
	var stats := [game.formatted_time(), str(3 - game.hp), str(game.parries), str(game.supers_used)]
	var names := ["Time", "Hits Taken", "Parries", "Ultimates"]
	center("Exam Results", Vector2(480, 154), 31, INK, true)
	for i in stats.size():
		var baseline := 202.0 + i * 32.0
		label(names[i], Vector2(338, baseline), 18, INK)
		text_line(display_font, stats[i], Vector2(450, baseline), 20, INK, HORIZONTAL_ALIGNMENT_RIGHT, 46)
	if not draw_ui("grade_" + game.grade().to_lower(), Rect2(513.5, 184, 112, 103)):
		center(game.grade(), Vector2(569.5, 260), 66, RED, true)
	if game.starting_phase > 0:
		center("Started at " + game.PHASES[game.starting_phase].capitalize(), Vector2(480, 341), 17, INK)
	modal_button(PRIMARY, "Retry", game.menu_focus == 0)
	modal_button(SECONDARY, "Continue", game.menu_focus == 1)


func ribbon(value: String) -> void:
	if (value == "READY?" and draw_ui("ready", Rect2(235, 169, 490, 100))) or (value == "KNOCKOUT!" and draw_ui("knockout", Rect2(220, 169, 520, 100))):
		return
	if (value == "NEXT QUESTION!" and draw_ui("next_question", Rect2(190, 169, 520, 100))) or (
			value == "TIME'S UP!" and draw_ui("times_up", Rect2(235, 169, 490, 100))):
		return
	var font_size := 53 if value.length() < 12 else 44
	var width := maxf(420, text_width(DISPLAY, value, font_size) + 184)
	draw_ui_strip("ribbon_banner", Vector2(480, 220), width)
	center(value, Vector2(480, 230), font_size, CREAM, true)


func draw_ui_strip(key: String, point: Vector2, width: float) -> void:
	if not ui_slices.has(key):
		return
	var texture: Texture2D = ui[key]
	var pixels := texture.get_size()
	var left: float = ui_slices[key].left
	var right: float = ui_slices[key].right
	var src := [0.0, left, pixels.x - right, pixels.x]
	var dst := [0.0, left * Reel.ART_SCALE, width - right * Reel.ART_SCALE, width]
	var height := pixels.y * Reel.ART_SCALE
	var origin := point - Vector2(width, height) * 0.5
	for i in 3:
		draw_texture_rect_region(texture, Rect2(origin + Vector2(dst[i], 0), Vector2(dst[i + 1] - dst[i], height)),
			Rect2(src[i], 0, src[i + 1] - src[i], pixels.y))


func draw_ui_fill(key: String, r: Rect2, fraction: float, vertical: bool = false) -> void:
	if fraction <= 0.0:
		return
	var texture := ui_texture(key)
	if texture == null:
		return
	var source := Rect2(Vector2.ZERO, texture.get_size())
	if vertical:
		r.position.y += r.size.y * (1.0 - fraction)
		source.position.y += source.size.y * (1.0 - fraction)
		r.size.y *= fraction
		source.size.y *= fraction
	else:
		r.size.x *= fraction
		source.size.x *= fraction
	draw_texture_rect_region(texture, r, source)


func draw_ui(key: String, r: Rect2) -> bool:
	var texture := ui_texture(key)
	if texture == null:
		return false
	var size := texture.get_size()
	size *= minf(r.size.x / size.x, r.size.y / size.y)
	draw_texture_rect(texture, Rect2(r.get_center() - size * 0.5, size), false)
	return true


func ui_texture(key: String) -> Texture2D:
	if not ui.has(key) and screen_textures.has(key):
		ui[key] = load(screen_textures[key])
	return ui.get(key)


func button_pose(r: Rect2, focused: bool) -> String:
	var hover := r.has_point(get_local_mouse_position())
	var down: bool = hover and game.menu_mouse_state == game.state and r.has_point(game.menu_mouse_origin)
	var nav_focus: bool = focused and not game.using_pointer
	return "pressed" if down else ("hover" if nav_focus or (hover and game.using_pointer) else "normal")


func modal_button(r: Rect2, title: String, focused: bool, narrow: bool = false) -> void:
	var size := Vector2(132, 67) if narrow else Vector2(192, 72)
	var key := "defeat_button_frame_" if narrow else "modal_button_frame_"
	draw_ui(key + button_pose(r, focused), Rect2(r.get_center() - size * 0.5, size))
	center(title, r.get_center() + Vector2(0, 6), 18 if narrow else 21, INK, not narrow)


func button(r: Rect2, sprite: String, focused: bool, overscan: bool = true) -> void:
	var pose := button_pose(r, focused)
	var nav_focus: bool = focused and not game.using_pointer
	var frame := r.grow_individual(2, 13, 2, 13) if overscan else r
	if nav_focus:
		var grow := frame.size * 0.04
		frame = Rect2(frame.position - grow + Vector2(0, sin(game.clock * 5.0) * 2.0), frame.size + grow * 2.0)
	var key := "buttons/%s_%s" % [sprite, pose]
	draw_ui(key, frame)
	if nav_focus:
		var hover_key := "buttons/%s_hover" % sprite
		if not ui.has(hover_key):
			return
		var dimensions: Vector2 = ui[hover_key].get_size()
		var fit := minf(frame.size.x / dimensions.x, frame.size.y / dimensions.y)
		var inset: float = (frame.size.x - dimensions.x * fit) * 0.5 + button_ink_left.get(hover_key, 0) * fit
		draw_ui("focus_pointer", Rect2(frame.position.x + inset - 38.0 + sin(game.clock * 5.0) * 2.0, frame.get_center().y - 12.0, 32, 32))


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


## A boiling, ink-outlined burst star for muzzle flashes and hits.
func ink_star(p: Vector2, radius: float, color: Color, seed: float) -> void:
	if radius < 1.5:
		return
	var points := PackedVector2Array()
	for i in 10:
		var reach := (1.0 if i % 2 == 0 else 0.46) * (0.85 + boil(seed, i) * 0.3)
		points.append(p + Vector2.from_angle(-PI / 2 + TAU * i / 10 + (boil(seed, i + 10) - 0.5) * 0.2) * radius * reach)
	draw_colored_polygon(points, color)
	points.append(points[0])
	draw_polyline(points, INK, 2.0)


func star(p: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 10:
		points.append(p + Vector2.from_angle(-PI / 2 + TAU * i / 10) * radius * (1.0 if i % 2 == 0 else 0.46))
	draw_colored_polygon(points, color)


func label(value: String, p: Vector2, size: int, color: Color, display: bool = false) -> void:
	text_line(display_font if display else BODY, value, p, size, color)


func text_line(font: Font, value: String, p: Vector2, size: int, color: Color,
		alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * Reel.ART_SCALE)
	draw_string(font, (p / Reel.ART_SCALE).round(), value, alignment,
		width / Reel.ART_SCALE if width >= 0.0 else -1.0, size * 2, color)
	draw_set_transform(Vector2.ZERO)


func text_width(font: Font, value: String, size: int) -> float:
	return font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size * 2).x * Reel.ART_SCALE


func center(value: String, p: Vector2, size: int, color: Color, display: bool = false) -> void:
	var font := display_font if display else BODY
	text_line(font, value, p - Vector2(text_width(font, value, size) * 0.5, 0), size, color)
