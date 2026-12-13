extends SceneTree

const SCENE := preload("res://main.tscn")

class CombatDrawProbe extends "res://studio.gd":
	var calls: Array[String] = []

	func draw_stack_tower(pink: bool) -> void:
		calls.append("pink tower" if pink else "red tower")

	func draw_shot(_s: Dictionary) -> void:
		calls.append("shot")

	func draw_muzzle() -> void:
		calls.append("muzzle")

	func draw_feedback() -> void:
		calls.append("impact")

	func draw_enemy(e: Dictionary) -> void:
		calls.append(e.kind)

	func draw_fight_tells() -> void:
		calls.append("tells")

	func draw_fighter_effects() -> void:
		calls.append("particles and beam")

var failures := 0
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := SCENE.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.audio.toggle_mute()

	_expect(game.studio.boss_reels.is_empty(), "no boss textures are resident on the title or prologue")
	for key in game.studio.BOSS_KEYS:
		var clips: RefCounted = game.studio.boss_reel(key)
		_expect(not clips.frame("idle", 0.0).is_empty() and not clips.frame("boss_knockout", 0.25).is_empty(),
			"%s manifest supplies idle and boss defeat poses" % key)
		_expect(game.studio.boss_reels.keys() == [key], "only the requested boss reel is resident")
	var stack_telegraphs := {"telegraph_high": Vector2i(8, 8), "telegraph_low": Vector2i(10, 14)}
	var stack_reel: RefCounted = game.studio.boss_reel("stack")
	for key in stack_telegraphs:
		var clip: Dictionary = stack_reel.clips.get(key, {})
		var frames: Array = clip.get("frames", [])
		var exact_frames := frames.all(func(frame: Dictionary) -> bool:
			return frame.pivot == Vector2(416, 630) and frame.texture.get_size() == Vector2(832, 680))
		var timing: Vector2i = stack_telegraphs[key]
		_expect(frames.size() == timing.x and is_equal_approx(clip.duration, timing.y / 24.0) and exact_frames,
			"%s uses Bardock's exact frames, pivots and speed" % key)
	var stack_cel: Texture2D = stack_reel.frame("boss_knockout", 0.0, 6).texture
	_expect(stack_cel is AtlasTexture and stack_cel.atlas.get_width() < stack_cel.get_width(),
		"the Stack cel retains its drawing canvas without allocating the transparent pixels")
	var warning: Dictionary = game.studio.fx.get("lane_warning", {})
	var stack_knockout: Dictionary = stack_reel.clips["boss_knockout"]
	_expect(stack_knockout.frames.size() == 14 and is_equal_approx(stack_knockout.duration, game.KNOCKOUT_DURATION[0]),
		"the authored Stack knockout fills its own presentation beat")
	var stack_fx := {"stack_floor_binder": Vector2i(8, 8), "stack_pink_card": Vector2i(6, 6),
		"stack_launch_accent": Vector2i(6, 6), "stack_bookend": Vector2i(8, 8),
		"stack_overflow_burst": Vector2i(8, 8)}
	for key in stack_fx:
		var clip: Dictionary = game.studio.fx_reel.clips.get(key, {})
		var timing: Vector2i = stack_fx[key]
		_expect(clip.get("frames", []).size() == timing.x and is_equal_approx(clip.get("duration", 0.0), timing.y / 24.0),
			"%s supplies its authored FX reel" % key)
	_expect(game.studio.fx.get("stack_overflow_marker", {}).get("pivot") == Vector2(60, 52),
		"the authored Overflow marker anchors to the floor")
	var death_clips := {"defeat": Vector4i(12, 14, 276, 0), "death": Vector4i(6, 6, 144, 0),
		"death_rise": Vector4i(8, 8, 144, 1), "death_exit": Vector4i(8, 10, 144, 0)}
	for key in death_clips:
		var timing: Vector4i = death_clips[key]
		var clip: Dictionary = game.studio.reel.clips[key]
		var frames: Array = clip.frames
		_expect(frames.size() == timing.x and is_equal_approx(clip.duration, timing.y / 24.0)
			and clip.loop == bool(timing.w) and frames.all(func(frame: Dictionary) -> bool:
				return frame.pivot == Vector2(173, timing.z) and frame.texture.get_size() == Vector2(346, 304)),
			"%s matches the authored Sipu death timing and pivot" % key)
	_expect(not warning.is_empty() and warning.pivot == Vector2(60, 37)
		and warning.texture.get_size() == Vector2(120, 74) and not warning.parryable,
		"the lane arrow is the 120 px non-parryable Bardock sprite")
	_expect(game.studio.fx.enemy_parry_box.parryable and not game.studio.fx.enemy_red_block.parryable,
		"FX manifest keeps parryable art separate from damage-only art")
	var stack_art := {"stack_block": Vector2(80, 56), "stack_throw_block": Vector2(80, 60),
		"enemy_red_block": Vector2(80, 53), "enemy_parry_box": Vector2(80, 78),
		"stack_number_badge": Vector2(32, 32)}
	for key in stack_art:
		var sprite: Dictionary = game.studio.fx.get(key, {})
		_expect(not sprite.is_empty() and sprite.texture.get_size() == stack_art[key]
			and sprite.pivot == (stack_art[key] * 0.5).floor(), "%s uses its native canvas and pivot" % key)
	_expect(game.studio.ui["comic_panel_cover"].get_size() == Vector2(914, 506)
		and game.studio.ui["comic_panel_cover_wide"].get_size() == Vector2(914, 244),
		"both open-book panel covers load at their authored sizes")
	var projectile_clips := {
		"pen_shot_loop": [4, Vector2(130, 48), true],
		"pen_muzzle_anim": [6, Vector2(130, 130), false],
		"pen_impact_anim": [8, Vector2(160, 158), false],
		"highlighter_ex_loop": [4, Vector2(220, 144), true],
	}
	for key in projectile_clips:
		var clip: Dictionary = game.studio.fx_reel.clips.get(key, {})
		var spec: Array = projectile_clips[key]
		var frames: Array = clip.get("frames", [])
		_expect(frames.size() == spec[0] and clip.get("loop") == spec[2]
			and is_equal_approx(game.studio.projectile_clip_duration(key), float(spec[0]) / 24.0)
			and frames.all(func(pose: Dictionary) -> bool: return pose.texture.get_size() == spec[1]),
			"%s supplies its native-size frames at 24 fps" % key)
	_expect(game.studio.ui.size() >= 49 and game.studio.ui.has("buttons/continue_pressed"),
		"drawn UI loads from the manifest with button states")
	var winter_break: Texture2D = game.studio.ui.get("title_winter_break")
	var focus_pointer: Texture2D = game.studio.ui.get("focus_pointer")
	_expect(focus_pointer != null and focus_pointer.get_size() == Vector2(64, 64),
		"the manifest loads Bardock's focus glove at its native 64 px")
	_expect(winter_break != null and winter_break.get_size() == Vector2(600, 110),
		"the end screen has Bardock's full-size title plate")
	var button_call := RegEx.create_from_string("(?m)^\\s*button\\(.*?, \"([^\"]+)\",")
	var button_calls := button_call.search_all(FileAccess.get_file_as_string("res://studio.gd"))
	_expect(button_calls.size() == 4, "find every individually illustrated menu button call")
	for call in button_calls:
		var tag := call.get_string(1)
		_expect(["normal", "hover", "pressed"].all(func(pose: String) -> bool:
			return game.studio.ui.has("buttons/%s_%s" % [tag, pose])), "%s draws its own three button states" % tag)
	for family in ["defeat", "modal"]:
		_expect(["normal", "hover", "pressed"].all(func(pose: String) -> bool:
			return game.studio.screen_textures.has("%s_button_frame_%s" % [family, pose])), "%s shared frame has all three button states" % family)
	var beam_start: Dictionary = game.studio.fx_reel.clips.get("devin_beam_start", {})
	_expect(beam_start.get("frames", []).size() == 6 and is_equal_approx(beam_start.get("duration", 0.0), 0.25),
		"the redrawn beam supplies a full quarter-second start")
	_expect(game.studio.ui_slices.tutorial_hint.left == 25 and game.studio.ui_slices.ribbon_banner.right == 170,
		"horizontal UI slices are read from the manifest")
	var idle_pixels: Texture2D = game.studio.reel.frame("idle", 0.0).texture
	_expect(idle_pixels.get_size() == Vector2(346, 304) and game.studio.reel.sprite_scale == 0.5,
		"the re-exported hero is rendered at native size without double scaling")
	for hp in 4:
		_expect(game.studio.ui["hp_%d" % hp].get_size() == Vector2(144, 236), "HP cards share the same canvas")
	var idle: Dictionary = game.studio.reel.clips.idle
	_expect(idle.frames.size() == 16 and is_equal_approx(idle.duration, 16.0 / 24.0), "Sipu idle includes sixteen 24 fps frames")
	_expect(game.studio.reel.frame("idle", 0.001) == game.studio.reel.frame("idle", idle.duration + 0.001),
		"idle wraps through the manifest beginning")
	_check_story(game)
	_check_audited_ui(game)
	_check_boss_select(game)
	_check_pad_mapping()
	_check_running_shots(game)
	_check_straight_down(game)
	_check_player_mechanics(game)
	_check_tuck_and_apex(game)
	_check_queue_walkers(game)
	_check_left_camping(game)
	_check_retest(game)
	_check_audio(game)
	_check_fairness(game)
	_check_combat_draw_order(game)
	_check_tree_sweep_warning(game)
	_check_authored_release_timing(game)
	_check_upgraded_attacks(game)

	game.cycle_weapon(0, 1)
	_expect(game.loadout == [2, 1], "loadout skips the other equipped weapon")
	game.start_fight()
	_expect(game.formatted_deadline() == "15:00", "a new exam starts with fifteen minutes remaining")
	_expect(is_equal_approx(game.GROUND + game.studio.arena_floor_shift, 505.0), "painted arena foot line aligns to y=1010")
	game.position_in_arena.x = game.ARENA_END
	game.studio.camera_x = 0.0
	game.studio.update_view()
	var layers: Array[Dictionary] = game.studio.arena_layers
	_expect(layers[2].node.position.x < layers[1].node.position.x and layers[1].node.position.x < layers[0].node.position.x,
		"foreground pans faster than hall and distant campus")
	var books: Texture2D = load("res://assets/art/bg/props/corner_books.png")
	_expect(books.get_size() == Vector2(76, 60) and layers.size() == 6 and layers[4].parallax == 1.1,
		"Bardock's corner books load as a foreground prop after the snowy papers")
	game.position_in_arena.x = 150.0
	game.intro = 0.0
	game.position_in_arena.x = game.ARENA_END
	_advance_attack(game, game.STACK_OPEN[0] - 0.08)
	_expect(game.attack_windup() > 0.56, "the wall contact regression is exercised during Stack's wind-up")
	game._check_boss_contact()
	_expect(game.hp == 3, "a Stack wind-up cannot hit Sipu at the arena wall before launch")
	game.crouched = true
	game._check_boss_contact()
	_expect(game.hp == 3, "the crouched hurtbox also clears the arena wall")
	game.crouched = false
	Input.action_press("jump")
	game.pending_jump = true
	for frame in 60:
		game._update_player(1.0 / 60.0)
		game._check_boss_contact()
	Input.action_release("jump")
	_expect(game.hp == 3 and game.grounded and game.position_in_arena.x == game.ARENA_END,
		"a full tucked jump and landing on the right boundary marker do not hit Stack")
	game.position_in_arena.x = 150.0
	_advance_attack(game, game.STACK_OPEN.back() - game.attack_time + 0.04)
	_expect(game.enemies.map(func(e: Dictionary) -> int: return e.stage) == [2, 1, 0], "Stack pops in LIFO order")
	_expect(game.enemies.size() == 3 and game.enemies[1].pink, "Stack's middle pop is parryable")
	_expect(game.enemies.all(func(e: Dictionary) -> bool: return e.radius == 14.0),
		"native-size Stack drawings leave all thrown block hitboxes unchanged")
	game.attack_index = 4
	game.attack_time = game.stack_pop_times()[1] - 0.10
	game.tower.append({"tier": 1, "pink": true})
	_expect(game.attack_windup() > 0.0, "the high lane warns before launch")
	game.tower.back()["parried"] = true
	_expect(game.attack_windup() == 0.0, "the Stack pose and lane warning clear when the block is parried")
	game.tower.clear()
	game.start_fight()
	game.intro = 0.0
	game.invulnerable = 10.0
	var pink_alone := false
	for frame in ceili(game.STACK_OPEN[1] * 60.0) + 2:
		game._update_attack(1.0 / 60.0)
		game._update_enemies(1.0 / 60.0)
		if game.attack_index == 5:
			pink_alone = game.enemies.size() == 1 and game.enemies[0].pink
			break
	_expect(pink_alone, "the first harmful pink pop waits until the previous red block is offscreen")
	game.invulnerable = 0.0

	game.damage_boss(game.boss_hp + 25.0, game.BOSS, game.GOLD, true)
	var knockout_deadline: float = game.exam_remaining
	var knockout_elapsed: float = game.elapsed
	_expect(game.state == "boss_knockout" and game.phase == 0 and game.enemies.is_empty(), "Stack keeps its own arena for knockout")
	game.studio.boss_reel("stack")
	game.victory_timer = 0.01
	game._process(0.02)
	_expect(game.state == "boss_knockout" and game.victory_timer == 0.0 and game.phase == 0,
		"an unfinished reel holds the final knockout cel instead of starting arrival")
	game.knockout_load_deadline = Time.get_ticks_usec() - 1
	game._process(0.001)
	_expect(game.phase == 1 and game.studio.boss_reel_ready(1),
		"an expired knockout grace forces only the arrival clips to finish")
	_expect(not game.studio.next_boss_reel.clips_ready(["attack_enqueue", "boss_knockout"]),
		"the knockout fallback does not synchronously load the remaining attacks")
	game.phase = 0
	game.state = "boss_knockout"
	game.victory_timer = game.KNOCKOUT_DURATION[0]
	game._process(0.4)
	_expect(is_equal_approx(game.victory_timer, game.KNOCKOUT_DURATION[0] - 0.4),
		"rendering slowly does not stretch the authored knockout by capping its frame delta")
	game.victory_timer = game.KNOCKOUT_DURATION[0]
	for i in 100:
		game.studio._prepare_boss_reel()
		if game.studio.next_boss_ready:
			break
	var preloaded: RefCounted = game.studio.next_boss_reel
	_expect(game.studio.next_boss_ready and game.studio.boss_reels.stack.clips.keys().all(
		func(key: String) -> bool: return key in ["idle", "boss_knockout"]),
		"the knockout keeps its visible cels and preloads the next boss")
	game._physics_process(game.KNOCKOUT_DURATION[0] - 0.09)
	_expect(game.state == "boss_knockout" and game.exam_remaining == knockout_deadline and game.elapsed == knockout_elapsed,
		"Stack knockout freezes the clocks during the reel")
	game._process(0.1)
	_expect(game.phase == 1 and game.enemies.is_empty(), "first clear advances to an empty Queue arena")
	var queue_reel: RefCounted = game.studio.boss_reel("queue")
	_expect(queue_reel == preloaded and game.studio.boss_reels.keys() == ["queue"],
		"Queue arrival uses the preloaded reel and releases Stack")
	var transition: Dictionary = queue_reel.clips["transition"]
	_expect(transition.frames.size() == 12 and game.studio.boss_frame("queue", false) == transition.frames.front(),
		"Queue arrival starts with cel one after Stack's knockout")
	var queue_knockout: Dictionary = queue_reel.clips["boss_knockout"]
	_expect(queue_reel.frame("boss_knockout", 0.0) != {},
		"requesting an unstreamed clip loads it before it can be used")
	_expect(queue_knockout.frames.size() == 36 and is_equal_approx(queue_knockout.duration, game.KNOCKOUT_DURATION[1]),
		"the authored Queue knockout fills its own presentation beat")
	_expect(game.boss_hp == game.PHASE_HP[1] and game.cards == 0.0, "overkill does not carry into Queue or earn Super cards on EX")
	game._physics_process(0.5)
	_expect(game.intro > 0.0 and game.attack_time == 0.0 and not game.queue_opening_warning(),
		"the Queue opener does not count down or show the entry arrow during NEXT QUESTION")
	game.intro = 0.0
	_advance_attack(game, 1.5)
	_expect(game.enemies.is_empty() and game.queue_opening_warning(), "the floor arrow warns during Queue's two-second grace")
	_advance_attack(game, 0.55)
	_expect(game.enemies.size() == 1 and game.enemies[0].p == game.QUEUE_ENTRY
		and game.enemies[0].v == Vector2(-game.QUEUE_OPEN_WALK_SPEED, 0) and not game.queue_opening_warning(),
		"the first walker enters slowly from the right and clears the arrow")
	_advance_attack(game, 8.0)
	_expect(game.enemies.filter(func(e: Dictionary) -> bool: return e.kind == "node").size() == 1 and game.queue_launch_time(1) < 0.0,
		"the second walker waits while the opener is still on screen")
	_expect(game.enemies.any(func(e: Dictionary) -> bool: return e.kind == "freight"),
		"Low Freight runs independently of the opener and player x")
	game.enemies[0].p.x = game.QUEUE_GATE + 1.0
	game._update_enemies(1.0 / 60.0)
	game.enemies = game.enemies.filter(func(e: Dictionary) -> bool: return e.kind != "freight")
	_advance_attack(game, game.QUEUE_WINDUP + 0.04)
	_expect(game.enemies.filter(func(e: Dictionary) -> bool: return e.kind == "node").map(func(e: Dictionary) -> int: return e.stage) == [1],
		"Queue sends walker #2 after #1 exits")
	_advance_attack(game, 2.0 * game.QUEUE_WALK_INTERVAL + 0.02)
	_expect(game.enemies.filter(func(e: Dictionary) -> bool: return e.kind == "node").map(func(e: Dictionary) -> int: return e.stage) == [1, 2, 3], "Queue enters in FIFO order")
	_expect(game.enemies.filter(func(e: Dictionary) -> bool: return e.orb_caster).map(func(e: Dictionary) -> int: return e.stage) == [1],
		"Queue opens with a plain walker and a single later orb caster")
	game.enemies.clear()
	game.queue_freight_time = 0.0
	game.position_in_arena.x = 400.0
	game.spawn_enemy(Vector2(550, 432), Vector2.ZERO, "node", false, 15, 0, true)
	game.spawn_enemy(Vector2(743, 432), Vector2(-172, 0), "node", false, 15, 1, true)
	game._update_enemies(game.QUEUE_ORB_CHARGE_AGE)
	_expect(not game.enemies[0].charged and game.enemies[1].charged and game.enemies.size() == 2,
		"a caster close to Sipu stays a walker; a distant caster warns before firing")
	var cast_at: Vector2 = game.enemies[1].p
	game._update_enemies(game.QUEUE_ORB_FIRE_AGE - game.QUEUE_ORB_CHARGE_AGE + 0.01)
	_expect(game.enemies.size() == 3 and game.enemies[2].kind == "orb" and game.enemies[2].pink,
		"the warned caster fires once and keeps its parryable orb")
	_expect(game.enemies[1].p == cast_at and game.enemies[2].p == cast_at - game.QUEUE_ORB_OFFSET
		and game.enemies[2].v.y == 0.0, "the caster plants its feet and fires along the advertised horizontal lane")
	game.enemies[2].p.x = game.position_in_arena.x
	game.enemies[2].v = Vector2.ZERO
	game.crouched = true
	game._update_enemies(0.20)
	_expect(game.hp == 3 and game.enemies[1].p == cast_at, "crouching clears the orb while the caster recovers")
	game.crouched = false
	game._update_enemies(0.01)
	_expect(game.hp == 2, "standing in the same Queue orb lane still hurts")
	game.hp = 3
	game.invulnerable = 0.0
	game.hurt_stun = 0.0
	game.hit_stop = 0.0
	game.enemies[2].p = cast_at - game.QUEUE_ORB_OFFSET
	game._update_enemies(0.10)
	game._update_enemies(0.02)
	_expect(game.enemies[1].p.x < cast_at.x and game.enemies.size() == 3, "the caster resumes walking without firing twice")

	game.damage_boss(game.boss_hp, game.BOSS, game.GOLD, true)
	_expect(game.state == "boss_knockout" and game.phase == 1, "Queue knockout retains the Queue reel")
	game._physics_process(game.KNOCKOUT_DURATION[1] + 0.01)
	_expect(game.phase == 2, "second clear advances to Binary Tree")
	game.intro = 0.0
	game.spawn_enemy(Vector2(540, 200), Vector2.LEFT * 100, "seed", false, 16)
	var seed: Dictionary = game.enemies[0]
	var split: Vector2 = seed.p + seed.v * (game.SPLIT_TIME + 0.01)
	game._update_enemies(game.SPLIT_TIME + 0.01)
	_expect(game.enemies.size() == 2, "seed branches into two")
	_expect(game.enemies[0].p == game.tree_branch_origin(seed, split, -1)
		and game.enemies[1].p == game.tree_branch_origin(seed, split, 1), "Tree fork origins match the child spawn positions")
	game._update_enemies(game.SPLIT_TIME + 0.01)
	_expect(game.enemies.size() == 4, "child seeds branch into four")
	var leaf_a: Vector2 = game.enemies[0].v
	var leaf_b: Vector2 = game.enemies[1].v
	_expect(leaf_a.length() < 100.0 and leaf_a.angle_to(leaf_b) > 0.80, "second split is slower with a wider fan")
	game._update_enemies(game.SPLIT_TIME + 0.01)
	_expect(game.enemies.size() == 4, "four leaves do not branch again")
	for branch in [-1, 1]:
		var low_seed := {"v": Vector2(-170, 95), "radius": 16.0}
		var origin: Vector2 = game.tree_branch_origin(low_seed, Vector2(620, 434), branch)
		var velocity: Vector2 = game.tree_branch_velocity(low_seed.v, 0, branch)
		_expect(origin.y + low_seed.radius * 0.77 < game.GROUND - 26.0 and velocity.y <= 0.0,
			"even a low parent branches clear of the duck hurtbox")

	game.spawn_enemy(game.position_in_arena - Vector2(0, 39), Vector2.ZERO, "orb", true, 10)
	game.parry_window = 0.15
	game._update_enemies(0.016)
	_expect(game.parries == 1 and game.cards == 1.0 and game.hit_stop == 0.05, "parry grants a card, bounce, and 50 ms stop")
	game.damage_boss(game.boss_hp, game.BOSS, game.GOLD)
	_expect(game.state == "victory" and is_equal_approx(game.progress(), 1.0), "final hit clears the exam")
	game._physics_process(2.3)
	_expect(game.state == "grade" and game.grade() == "A", "knockout leads to grade")
	game.elapsed = 180.0
	_expect(game.time_penalty() == 0 and game.grade() == "A", "a clean three-minute clear earns an A")
	game.elapsed = 240.0
	_expect(game.time_penalty() == 7, "a four-minute clear takes only a modest time penalty")
	game.menu_choose(1)
	_expect(game.state == "demo_end", "Continue takes a winner to the end of level screen, not title")
	game.start_fight()
	_expect(game.phase == 0 and game.hp == 3 and game.cards == 0.0, "retry resets combat state")
	game.intro = 0.0
	game.damage_boss(200.0, game.BOSS, game.GOLD)
	_expect(is_equal_approx(game.cards, 0.3), "normal damage earns fractional Super cards at the longer encounter's rate")
	game._fire(1, false)
	game._update_shots(game.SPREAD_LIFETIME)
	_expect(game.spread_hint > 0.0 and game.spread_hint_shown, "out-of-range Paper Spread teaches range on expiry")
	_expect(game.studio.primary_fight_hint().begins_with("Paper Spread"), "the range hint gets the first line even during the opening lesson")
	game._update_attack(0.16)
	game._update_attack(0.25)
	game.position_in_arena = game.stack_position(1, false) + Vector2(-37, 39)
	game.parry_window = 0.19
	game._update_enemies(0.016)
	_expect(game.tower[1].get("parried", false) and game.parries == 1, "parked pink Stack block can be parried")
	game.tower.clear()
	game.enemies.clear()
	game.invulnerable = 0.0
	game.parry_guard = 0.0
	game.hp = 3
	game.position_in_arena = Vector2(300, game.GROUND - 60)
	game.grounded = false
	var body_center: Vector2 = game.position_in_arena - Vector2(0, game.HERO_HEIGHT * 0.5)
	game.spawn_enemy(body_center + Vector2(14, 30), Vector2.ZERO, "seed", false, 12)
	game.spawn_enemy(body_center + Vector2(12, 34), Vector2.ZERO, "seed", true, 12)
	game.parry_window = game.PARRY_WINDOW_TIME
	game._update_enemies(1.0 / 60.0)
	_expect(game.parries == 2 and game.hp == 3, "a parry beats a red shot that lands in the same frame")
	game.invulnerable = 0.0
	game._update_enemies(1.0 / 60.0)
	_expect(game.hp == 3 and game.player_protected(), "the parry's guard covers the red shot right after it")
	game.enemies.clear()
	game.parry_guard = 0.0
	game.start_fight()
	game.intro = 0.0
	game.attack_index = 4
	game.attack_time = game.stack_pop_times()[1] - 0.001
	game.tower.append({"tier": 1, "pink": true})
	game.position_in_arena = game.stack_position(1, true) + Vector2(-38, game.HERO_HEIGHT * 0.5)
	game.parry_window = 0.19
	game._update_enemies(0.016)
	_expect(game.studio.stack_card_is_held() and game.parries == 0 and game.cards == 0.0,
		"the empty travel lane cannot parry Stack's held card")
	game._update_attack(0.002)
	_expect(game.enemies.size() == 1 and game.enemies[0].pink, "the hidden lane parry cannot cancel the actual throw")
	if failures == 0:
		print("Level 1-1: %d checks passed" % checks)
	game.free()
	quit(1 if failures else 0)


func _check_story(game: Node) -> void:
	var a := InputEventJoypadButton.new()
	a.button_index = JOY_BUTTON_A
	a.pressed = true
	game._input(a)
	_expect(game.story_step == 0 and game.story_time == game.STORY_REVEAL, "first tap only finishes the current panel reveal")
	game._physics_process(0.40)
	var x := InputEventJoypadButton.new()
	x.button_index = JOY_BUTTON_X
	x.pressed = true
	game._input(x)
	a.pressed = false
	game._input(a)
	game._physics_process(0.44)
	_expect(game.state == "story" and game.story_step == 1 and game.story_hold == 0.0,
		"holding overlapping buttons does not transfer skip progress")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	game._input(click)
	game._physics_process(game.STORY_SKIP)
	_expect(game.state == "title" and not game.title_armed, "one held button skips with a closed title gate")
	game.studio.click(game.studio.menu_play.get_center())
	_expect(game.state == "title", "PLAY respects the prologue input gate")
	game._physics_process(game.TITLE_WIPE + 0.01)
	_expect(not game.title_armed, "title stays gated until every held button is released")
	x.pressed = false
	game._input(x)
	click.pressed = false
	game._input(click)
	game._physics_process(game.MENU_DELAY + 0.01)
	_expect(game.title_armed and game.state == "title", "releasing controls arms a fresh title input")
	_expect(game.studio.menu_play.position == Vector2(376, 412) and game.studio.menu_backdrop_origin == Vector2(-48, -27),
		"the title screen uses the manifest PLAY placement and campus crop")
	game.studio.click(game.studio.menu_play.get_center())
	_expect(game.state == "boss_select" and game.boss_focus == 0, "PLAY opens boss select focused on Stack")
	game.studio.click(game.studio.BOSS_CARDS[0].get_center())
	_expect(game.state == "boss_select", "boss select rejects immediate click-through")
	game._physics_process(game.MENU_DELAY + 0.01)
	game.studio.click(game.studio.BOSS_CARDS[0].get_center())
	_expect(game.state == "loadout" and game.loadout_focus == 2, "a boss card opens the loadout focused on Start Exam")
	game.studio.click(game.studio.START_EXAM.get_center())
	_expect(game.state == "loadout", "loadout rejects immediate click-through")
	game._physics_process(game.MENU_DELAY + 0.01)
	game.studio.click(game.studio.STORY.get_center())
	_expect(game.state == "story" and game.story_step == 0, "the loadout can replay the prologue")
	game._leave_story()
	_expect(game.state == "loadout" and not game.loadout_armed and game.starting_phase == 0,
		"replaying the prologue returns to the same loadout behind a fresh input gate")
	game._show_title()
	game.start_story()
	game.story_step = 4
	game.story_time = game.STORY_REVEAL
	_enter_spam(game)
	_expect(game.state == "title" and not game.title_armed, "18 Enter taps at 90 ms down / 76 ms up cannot spam through the title")
	game._physics_process(0.16)
	game.studio.click(game.studio.menu_play.get_center())
	_expect(game.state == "boss_select", "PLAY accepts after a genuine quiet period")
	_enter_spam(game)
	_expect(game.state == "boss_select" and not game.boss_select_armed, "18 Enter taps cannot spam from PLAY into the loadout")
	game._physics_process(0.16)
	game.studio.click(game.studio.BOSS_CARDS[0].get_center())
	_enter_spam(game)
	_expect(game.state == "loadout" and not game.loadout_armed, "18 Enter taps cannot spam from boss select into the exam")
	game._physics_process(0.16)
	game.studio.click(game.studio.START_EXAM.get_center())
	_expect(game.state == "fight", "Start Exam accepts a new input after its own quiet period")


func _check_audited_ui(game: Node) -> void:
	_expect(not game.studio.ui.has("loadout_sipu"), "the loadout portrait is not in the always-resident UI set")
	_expect(game.studio.loadout_portrait_pivot == Vector2(540, 856), "the portrait uses its authored foot pivot")
	_expect(game.studio.world.z_index < game.studio.film.z_index and game.studio.film.z_index < game.studio.z_index,
		"film is drawn between the arena and UI")
	var starting: int = game.starting_phase
	for phase in game.PHASES.size():
		game.starting_phase = phase
		var channels: Array = game.studio.phase_channels()
		_expect(channels.size() == 3 - phase and is_equal_approx((channels.front().position.x + channels.back().end.x) * 0.5, 480.0),
			"phase %d only shows centered channels for phases being played" % phase)
	game.starting_phase = starting
	game._toggle_pause(false)
	game.studio.click(game.studio.PAUSE_OPTIONS[0].get_center())
	_expect(game.state == "pause" and game.pause_controls, "Controls opens without resuming the exam")
	game.studio.click(game.studio.CONTROLS_BACK.get_center())
	_expect(game.state == "pause" and not game.pause_controls, "Back closes Controls without resuming the exam")
	game.studio.click(game.studio.PAUSE_OPTIONS[2].get_center())
	_expect(not game.film_enabled, "the pause film control toggles off")
	game.studio.click(game.studio.PAUSE_OPTIONS[2].get_center())
	game._toggle_pause(true)


func _check_boss_select(game: Node) -> void:
	var art_sizes := {"boss_select_title": Vector2(600, 110), "boss_select_bg": Vector2(1920, 1080)}
	for tag in ["boss_card_stack", "boss_card_queue", "boss_card_tree", "boss_card_frame_normal",
			"boss_card_frame_hover", "boss_card_frame_pressed", "boss_card_locked"]:
		art_sizes[tag] = Vector2(520, 720)
	for tag in art_sizes:
		var art: Texture2D = game.studio.ui.get("boss_select/" + tag)
		_expect(art != null and art.get_size() == art_sizes[tag], "%s loads at its drawn size" % tag)
	game._show_title()
	game._physics_process(game.MENU_DELAY + 0.01)
	game.open_boss_select()
	game._physics_process(game.MENU_DELAY + 0.01)
	game.studio.click(game.studio.BOSS_BACK.get_center())
	_expect(game.state == "title" and not game.title_armed, "boss select Back returns to a gated title")
	for index in [2, 1, 0]:
		game._show_title()
		game._physics_process(game.MENU_DELAY + 0.01)
		game.open_boss_select()
		game._physics_process(game.MENU_DELAY + 0.01)
		game.studio.click(game.studio.BOSS_CARDS[index].get_center())
		_expect(game.state == "loadout" and game.starting_phase == index, "each boss card is selectable")
		game._physics_process(game.MENU_DELAY + 0.01)
		game.choose_loadout_action()
		_expect(game.phase == index and game.boss_hp == game.PHASE_HP[index] and is_zero_approx(game.progress()),
			"the selected boss starts at full HP with zero route progress")
		game.studio.boss_reels.clear()
		game._process(0.1)
		_expect(game.intro == game.EXAM_INTRO_DURATION, "READY holds while the selected reel is unavailable")
		while not game.studio.boss_reel_ready(index):
			game.studio._prepare_boss_reel()
		game._process(0.1)
		_expect(game.intro < game.EXAM_INTRO_DURATION, "READY resumes after the selected reel finishes loading")
		for phase in range(index, game.PHASES.size()):
			_expect(game.phase == phase, "the route advances through the remaining bosses in order")
			game.intro = 0.0
			game.damage_boss(game.boss_hp, game.BOSS, game.GOLD, true)
			if game.state == "boss_knockout":
				game._physics_process(game.victory_timer + 0.01)
		_expect(game.state == "victory" and is_equal_approx(game.progress(), 1.0), "every route reaches victory at full progress")
		game._physics_process(game.victory_timer + 0.01)
		_expect(game.state == "grade", "every route shows results")
		game.menu_choose(1)
		_expect(game.state == "demo_end", "every route can continue to Winter Break")
		game.start_fight()
		_expect(game.phase == index, "restarting the attempt retains its starting boss")


func _enter_spam(game: Node) -> void:
	var enter := InputEventKey.new()
	enter.physical_keycode = KEY_ENTER
	for i in 18:
		enter.pressed = true
		game._input(enter)
		Input.action_press("accept")
		for frame in 6:
			game._physics_process(0.090 / 6.0)
		enter.pressed = false
		game._input(enter)
		Input.action_release("accept")
		for frame in 5:
			game._physics_process(0.076 / 5.0)


func _check_running_shots(game: Node) -> void:
	var reel: RefCounted = game.studio.reel
	for name in ["run", "run_shoot_straight", "run_shoot_diagonal_up"]:
		var clip: Dictionary = reel.clips[name]
		_expect(clip.frames.size() == 16 and is_equal_approx(clip.duration, 16.0 / 24.0)
			and reel.frame(name, 0.001) == reel.frame(name, clip.duration + 0.001),
			"%s loops through sixteen 24 fps frames" % name)
	game.start_fight()
	game.grounded = true
	for direction in [Vector2.RIGHT, Vector2(-1, -1).normalized()]:
		game.clock = 0.35
		game.aim = direction
		game.facing = signf(direction.x)
		game.motion.x = 285.0 * game.facing
		game.shots.clear()
		game._fire(0, false)
		var frame: Dictionary = reel.frame(reel.shot_name(direction, true), game.clock)
		var fingertip: Vector2 = game.position_in_arena + (frame.muzzle - frame.pivot) * reel.sprite_scale * Vector2(game.facing, 1)
		_expect(game.studio.hero_frame() == frame and game.shots[0].p.is_equal_approx(fingertip),
			"running shot starts at the displayed frame's fingertip")
	game.clock = 0.0


func _check_straight_down(game: Node) -> void:
	var reel: RefCounted = game.studio.reel
	for grounded in [true, false]:
		var clip := "shoot_down" if grounded else "air_shoot_straight_down"
		var muzzles := [Vector2(247, 241), Vector2(247, 235)] if grounded else [Vector2(233, 264), Vector2(233, 258)]
		var shot: Dictionary = reel.frame(clip, 0.0)
		var recoil: Dictionary = reel.frame(clip, 1.0 / 24.0)
		_expect(shot.get("muzzle") == muzzles[0] and recoil.get("muzzle") == muzzles[1]
			and shot.get("pivot") == Vector2(173, 276) and recoil.get("pivot") == Vector2(173, 276)
			and shot.texture.get_size() == Vector2(346, 304) and recoil.texture.get_size() == Vector2(346, 304),
			"%s loads the two 24 fps poses and their fingertip markers" % clip)
		for special in [false, true]:
			game.start_fight()
			game.intro = 0.0
			game.cards = 1.0
			game.grounded = grounded
			game.position_in_arena.y = game.GROUND if grounded else 260.0
			if grounded:
				Input.action_press("lock")
			Input.action_press("down")
			if special:
				game.pending_special = true
			else:
				Input.action_press("shoot")
			game._update_player(1.0 / 60.0)
			var drawn: Dictionary = game.studio.hero_frame() if grounded else game.studio.air_shot_frame(game.muzzle_aim, 0.0)
			var expected: Vector2 = game.position_in_arena + (shot.muzzle - shot.pivot) * reel.sprite_scale
			_expect(drawn == shot and game.shots.size() == 1 and game.shots[0].p.is_equal_approx(expected)
				and game.shots[0].v.normalized().is_equal_approx(Vector2.DOWN),
				"%s uses its vertical-down pose and muzzle for %s" % [clip, "EX" if special else "Pen"])
			Input.action_release("down")
			Input.action_release("lock")
			Input.action_release("shoot")


func _check_pad_mapping() -> void:
	var buttons := {"left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT,
		"up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN, "jump": JOY_BUTTON_A,
		"shoot": JOY_BUTTON_X, "dash": JOY_BUTTON_B, "swap": JOY_BUTTON_LEFT_SHOULDER,
		"special": JOY_BUTTON_Y, "ultimate": JOY_BUTTON_RIGHT_SHOULDER,
		"pause": JOY_BUTTON_START, "accept": JOY_BUTTON_X, "back": JOY_BUTTON_B, "replay": JOY_BUTTON_Y}
	for action in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = buttons[action]
		_expect(InputMap.action_has_event(action, event), "%s has its documented controller button" % action)
	var axes := {"left": Vector2(JOY_AXIS_LEFT_X, -1), "right": Vector2(JOY_AXIS_LEFT_X, 1),
		"up": Vector2(JOY_AXIS_LEFT_Y, -1), "down": Vector2(JOY_AXIS_LEFT_Y, 1),
		"lock": Vector2(JOY_AXIS_TRIGGER_LEFT, 1), "shoot": Vector2(JOY_AXIS_TRIGGER_RIGHT, 1)}
	for action in axes:
		var event := InputEventJoypadMotion.new()
		event.axis = int(axes[action].x)
		event.axis_value = axes[action].y
		_expect(InputMap.action_has_event(action, event) and is_equal_approx(InputMap.action_get_deadzone(action), 0.35),
			"%s has its documented analog mapping and deadzone" % action)


func _check_player_mechanics(game: Node) -> void:
	game.start_fight()
	game.intro = 0.0
	var jump_keys := InputMap.action_get_events("jump")
	_expect(jump_keys.any(func(event: InputEvent) -> bool: return event is InputEventKey and event.physical_keycode == KEY_SPACE)
		and jump_keys.any(func(event: InputEvent) -> bool: return event is InputEventKey and event.physical_keycode == KEY_Z),
		"Space and Z share the jump and air parry action")
	Input.action_press("down")
	Input.action_press("shoot")
	game._update_player(1.0 / 60.0)
	_expect(game.crouched and game.duck_blend > 0.0 and game.shots[0].v.y == 0.0 and game.shots[0].p.y > game.GROUND - 25.0,
		"holding Down fires straight from a low prone muzzle")
	game.cards = 1.0
	game._fire(0, true)
	for i in 60:
		game._update_shots(1.0 / 60.0)
	_expect(is_equal_approx(game.boss_hp, game.PHASE_HP[0] - 3.8 - game.EX_DAMAGE[0]), "prone Pen Shot and EX both hit the boss's feet")
	_expect(not game.impacts.is_empty() and game.impacts.all(func(impact: Dictionary) -> bool:
		return is_equal_approx(impact.p.x, 739.0) and impact.p.y >= game.GROUND - 27.0),
		"low Pen hit marks appear on Stack's painted foot, not at the left edge of the damage box")
	game.spawn_enemy(game.position_in_arena - Vector2(0, 46), Vector2.ZERO, "block", false, 8.0)
	game._update_enemies(1.0 / 60.0)
	_expect(game.hp == 3, "a prone Sipu ducks a mid-height projectile")
	Input.action_release("down")
	Input.action_release("shoot")
	Input.action_press("jump")
	Input.action_press("right")
	game.pending_jump = true
	for i in 8:
		game._update_player(1.0 / 60.0)
	_expect(not game.grounded and game.ball_age > 0.1 and game.ball_angle > 1.0, "lateral jump rapidly tumbles forward")
	Input.action_release("jump")
	Input.action_release("right")
	game.start_fight()
	game.intro = 0.0
	game.pending_dash = true
	game._update_player(1.0 / 60.0)
	Input.action_press("jump")
	game.pending_jump = true
	for i in 12:
		game._update_player(1.0 / 60.0)
	_expect(not game.grounded and game.motion.y < 0.0, "jump pressed a frame into a ground dash launches when the dash ends")
	Input.action_release("jump")
	game.start_fight()
	Input.action_press("jump")
	game.pending_jump = true
	var apex := 0.0
	var landed := false
	for i in 55:
		game._update_player(1.0 / 60.0)
		if i == 7:
			_expect(game.ball_age > 0.1 and game.ball_angle > 0.3 and game.ball_angle < 0.8, "stationary jump tumbles slowly")
		apex = maxf(apex, game.GROUND - game.position_in_arena.y)
		landed = landed or game.ball_land > 0.0
	_expect(apex > 145.0 and apex < 160.0 and landed, "held jump reaches the intended apex and enters the landing squash")
	Input.action_release("jump")
	game.start_fight()
	game.intro = 0.0
	game.cards = 0.0
	_expect(not game._try_ultimate(), "Ultimate requires at least one full card")
	_expect(game.need_card_hint == game.NEED_CARD_HINT_TIME and game.cards == 0.0,
		"an empty Ultimate press prompts for a card without spending anything")
	game._confirm_parry(game.position_in_arena)
	_expect(game.cards == 1.0, "parry fills one complete card")
	game.pending_ultimate = true
	game._update_player(1.0 / 60.0)
	_expect(game.cards == 0.0 and game.super_charge > 0.0 and game.super_origin.y < game.GROUND - 90.0,
		"the Ultimate input spends one card and summons the icon above Sipu")
	_expect(game.need_card_hint == 0.0, "a successful Ultimate clears the card warning")
	game._release_super()
	var contact: float = game.super_contact_age
	_expect(game.super_beam == game.SUPER_BEAM_TIME and contact > 0.16 and game.boss_hp == game.PHASE_HP[0],
		"the far beam does not deal damage on release")
	game.super_beam -= contact - 0.01
	game._update_super_contact()
	_expect(game.boss_hp == game.PHASE_HP[0], "startup leaves HP intact until the beam reaches the boss")
	game.super_beam -= 0.02
	game._update_super_contact()
	game._update_super_contact()
	_expect(game.boss_hp == game.PHASE_HP[0] - game.SUPER_DAMAGE and game.hit_stop >= 0.1
		and game.impacts.back().p == game.super_hit_point and game.super_bar_from == game.PHASE_HP[0] and game.super_bar_left > 0.0,
		"beam contact damages once, at the drawn impact point, and starts the HUD drain")
	game.cards = 5.0
	_expect(not game._try_ultimate() and game.cards == 5.0, "an active beam blocks another cast without a charge")
	game.start_fight()
	game.intro = 0.0
	game.cards = 5.0
	game.pending_special = true
	game._update_player(1.0 / 60.0)
	_expect(game.cards == 4.0 and game.super_charge == 0.0 and game.shots[0].special,
		"EX still spends one card on its own shot even with a full meter")
	game.start_fight()


func _check_tuck_and_apex(game: Node) -> void:
	for x in [32.0, 120.0, 390.0]:
		game.start_fight()
		game.phase = 1
		game.intro = 0.0
		game.position_in_arena.x = x
		game.spawn_enemy(Vector2(x + 48, game.QUEUE_ENTRY.y), Vector2(-game.QUEUE_OPEN_WALK_SPEED, 0), "node", false, 15)
		Input.action_press("jump")
		game.pending_jump = true
		for i in 42:
			game._update_player(1.0 / 60.0)
			game._update_enemies(1.0 / 60.0)
		Input.action_release("jump")
		_expect(game.hp == 3 and (game.enemies.is_empty() or game.enemies[0].p.x < x - 34),
			"a normal jump clears the opening Queue walker at x=%d" % x)
	game.start_fight()
	game.phase = 1
	game.intro = 0.0
	game.position_in_arena.x = 32.0
	game.spawn_enemy(Vector2(69, game.QUEUE_ENTRY.y), Vector2(-game.QUEUE_OPEN_WALK_SPEED, 0), "node", false, 15)
	game.pending_dash = true
	for i in 18:
		game._update_player(1.0 / 60.0)
		game._update_enemies(1.0 / 60.0)
	_expect(game.hp == 3 and game.position_in_arena.x > 100.0 and game.invulnerable == 0.0,
		"a dash toward an oncoming walker at the wall crosses it without damage")
	game.start_fight()
	game.intro = 0.0
	game.grounded = false
	game.ball_age = 0.3
	game.position_in_arena = Vector2(420, 360)
	var tuck: Rect2 = game.studio.tucked_hurtbox()
	_expect(tuck.size == Vector2(70, 70), "airborne tucked Sipu uses the manifest's ball hurtbox")
	game.spawn_enemy(Vector2(420, 351), Vector2.ZERO, "node", false, 8.0)
	game._update_enemies(0.0)
	_expect(game.hp == 3, "a Queue walker below the drawn ball does not hit empty space")
	game.spawn_enemy(tuck.get_center(), Vector2.ZERO, "node", false, 8.0)
	game._update_enemies(0.0)
	_expect(game.hp == 2 and not game.studio.tucked_hurtbox().has_area(), "center contact hits and the hurt pose untucks")
	game.start_fight()
	game.intro = 0.0
	game.position_in_arena.x = 300.0
	Input.action_press("jump")
	game.pending_jump = true
	game._update_player(1.0 / 60.0)
	for i in range(45):
		if game.motion.y >= 0.0:
			break
		game._update_player(1.0 / 60.0)
	Input.action_release("jump")
	_expect(game.GROUND - game.position_in_arena.y >= 100.0, "the full jump still clears the low pink lane")
	game._fire(0, false)
	var shot: Dictionary = game.shots[0]
	for i in range(60):
		game._update_shots(1.0 / 60.0)
	_expect(is_zero_approx(shot.v.y) and game.boss_hp < game.PHASE_HP[0], "an unassisted horizontal Pen shot hits Stack from the jump apex")


func _check_queue_walkers(game: Node) -> void:
	game.start_fight()
	game.phase = 1
	game.intro = 0.0
	game.boss_hp = game.PHASE_HP[1]
	game.position_in_arena.x = 390.0
	game.spawn_enemy(Vector2(645, game.QUEUE_ENTRY.y), Vector2.ZERO, "node", false, 15)
	game._fire(2, false)
	for tick in 90:
		game._update_shots(1.0 / 60.0)
	_expect(game.boss_hp < game.PHASE_HP[1] and game.enemies[0].health == game.QUEUE_OPEN_WALK_HP,
		"Highlighter tracks Queue instead of curving down into a porter outside its path")
	for mode in ["standing", "running", "ducking"]:
		game.start_fight()
		game.phase = 1
		game.intro = 0.0
		game.boss_hp = game.PHASE_HP[1]
		game.motion.x = 285.0 if mode == "running" else 0.0
		game.crouched = mode == "ducking"
		game.spawn_enemy(Vector2(316, game.QUEUE_ENTRY.y), Vector2.ZERO, "node", false, 15)
		for hit in 5:
			game._fire(0, false)
			game._update_shots(0.35)
		_expect(game.enemies.size() == 1 and is_equal_approx(game.enemies[0].health, game.QUEUE_OPEN_WALK_HP - 19.0),
			"five %s Pen shots hurt the walker but do not kill it" % mode)
		game._fire(0, false)
		game._update_shots(0.35)
		_expect(game.enemies.is_empty() and game.shots.is_empty() and not game.impacts.is_empty()
			and game.impacts.back().weapon == -1 and game.boss_hp == game.PHASE_HP[1] and game.cards == 0.0,
			"the sixth %s Pen shot pops the opener without granting boss damage or meter" % mode)
	game.spawn_enemy(Vector2(316, game.QUEUE_ENTRY.y), Vector2.ZERO, "node", false, 15, 1, true)
	game._fire(0, true)
	game._update_shots(0.35)
	_expect(game.enemies.is_empty(), "Pen EX deals its own damage and can destroy a later caster before it fires")
	game.attack_index = 1
	game.attack_time = 3.5
	_advance_attack(game, 0.1)
	_expect(game.enemies.is_empty() and game.attack_windup() > 0.0, "after the opener is shot, walker #2 winds up without waiting for the old timer")
	_advance_attack(game, game.QUEUE_WINDUP)
	_expect(game.enemies.size() == 1 and game.enemies[0].stage == 1, "walker #2 enters after the destroyed opener")
	game.start_fight()
	game.phase = 1
	game.intro = 0.0
	game.crouched = true
	game.spawn_enemy(game.position_in_arena + Vector2(43, -18), Vector2.ZERO, "node", false, 15)
	game._update_enemies(0.0)
	_expect(game.hp == 3, "a ducking Sipu can graze the outer edge of a walker")
	game.enemies[0].p.x -= 6.0
	game._update_enemies(0.0)
	_expect(game.hp == 2, "entering the walker's body core still hurts")
	game.start_fight()
	game.phase = 1
	game.intro = 0.0
	game.grounded = false
	game.position_in_arena.y = 417.0
	game.spawn_enemy(Vector2(game.position_in_arena.x, game.QUEUE_ENTRY.y), Vector2.ZERO, "node", false, 15)
	game._update_enemies(0.0)
	_expect(game.hp == 3, "a jump can graze the walker's tall ticket without taking contact damage")
	game.position_in_arena.y = 421.0
	game.motion.y = 140.0
	game._update_enemies(0.0)
	_expect(game.hp == 3 and game.studio.tucked_hurtbox().has_area(), "descending ball clears a walker when its visible feet are above the core")
	game.position_in_arena.y = game.GROUND
	game.grounded = true
	game.land_pose = 0.10
	game._update_enemies(0.0)
	_expect(game.hp == 3, "a short landing window clears a walker underneath")
	game.land_pose = 0.0
	game._update_enemies(0.0)
	_expect(game.hp == 2, "remaining in the walker's core after landing still hurts")
	game.start_fight()


func _check_left_camping(game: Node) -> void:
	for phase in [1, 2]:
		game.starting_phase = phase
		game.start_fight()
		game.position_in_arena.x = 32.0
		game.intro = 0.0
		Input.action_press("down")
		Input.action_press("shoot")
		for frame in 60 * 20:
			game._physics_process(1.0 / 60.0)
			if game.hp < 3 or game.phase != phase or game.state != "fight":
				break
		_expect(game.hp < 3, "holding only duck and Pen at the far left takes damage in %s" % game.PHASES[phase])
		Input.action_release("down")
		Input.action_release("shoot")
	game.starting_phase = 0
	game.start_fight()


func _check_retest(game: Node) -> void:
	game.start_fight()
	game.intro = 0.0
	game.position_in_arena.y = 235.0
	game.grounded = false
	game._confirm_parry(game.position_in_arena)
	game.pending_jump_release = true
	game._update_player(1.0 / 60.0)
	_expect(game.motion.y < -400.0, "releasing a parry tap does not cut its bounce")
	game.can_dash = false
	game.pending_dash = true
	game.pending_jump = true
	game._update_player(1.0 / 60.0)
	_expect(game.parry_window > 0.0 and game.dash == 0.0, "an unavailable dash does not suppress air parry")
	game.cards = 1.0
	game._try_ultimate()
	game._release_super()
	game.super_beam -= game.super_contact_age + 0.01
	game._update_super_contact()
	_expect(game.super_aim.y > 0.0 and game.boss_hp == game.PHASE_HP[0] - game.SUPER_DAMAGE, "Super fired at high altitude aims down and hits once")
	game.start_fight()
	game.intro = 0.0
	game.position_in_arena.x = game.ARENA_END
	game.cards = 1.0
	game._try_ultimate()
	game._release_super()
	_expect(game.super_contact_age < 0.17 and game.boss_hp == game.PHASE_HP[0], "a close beam reaches its target on an earlier startup frame")
	game.start_fight()
	Input.action_press("lock")
	Input.action_press("down")
	game._update_player(1.0 / 60.0)
	_expect(game.aim == Vector2.DOWN and not game.crouched, "locked ground aim points down instead of ducking")
	Input.action_release("lock")
	Input.action_release("down")
	Input.action_press("right")
	game.pending_jump = true
	game._physics_process(0.5)
	_expect(game.position_in_arena.x > 150.0 and game.pending_jump and game.shots.is_empty(), "READY allows movement and preserves queued jump without combat")
	Input.action_release("right")
	game.pending_jump = false
	game.intro = 0.0
	game._physics_process(1.0 / 60.0)
	_expect(game.enemies.size() == 1 and game.enemies[0].kind == "practice" and game.tower.is_empty(), "the opening parry lesson has one pink and no red attacks")
	for moving in [false, true]:
		game.start_fight()
		game.intro = 0.0
		game._physics_process(1.0 / 60.0)
		for frame in (76 if moving else 87):
			game._physics_process(1.0 / 60.0)
		if moving:
			Input.action_press("right")
		Input.action_press("jump")
		game.pending_jump = true
		for frame in range(15):
			if frame == (5 if moving else 2):
				Input.action_release("jump")
				game.pending_jump_release = true
			if frame == (7 if moving else 8):
				game.pending_jump = true
			game._physics_process(1.0 / 60.0)
		Input.action_release("right")
		_expect(game.parries == 1, "the practice target accepts a %s hop and second tap" % ("moving" if moving else "stationary"))
	var deadline: float = game.exam_remaining
	game.start_fight()
	_expect(game.exam_remaining == deadline and game.elapsed == 0.0, "retry keeps the deadline but resets the grade timer")
	game._physics_process(0.2)
	_expect(game.exam_remaining == deadline, "READY does not spend the deadline")
	game.state = "pause"
	game._physics_process(0.2)
	_expect(game.exam_remaining == deadline, "Intermission freezes the deadline")
	game.state = "fight"
	game.intro = 0.0
	game.exam_remaining = 0.01
	game._physics_process(0.02)
	_expect(game.state == "timeout" and game.hp == 3, "an expired exam ends live combat even with full health")
	game._physics_process(game.TIMEOUT_RIBBON_TIME)
	_expect(game.state == "dead", "the time-up ribbon leads to the defeat panel")
	game._physics_process(game.DEFEAT_INPUT_DELAY)
	game.menu_choose(0)
	_expect(game.state == "fight" and game.exam_remaining == game.EXAM_DEADLINE,
		"retrying an expired exam opens a fresh deadline")
	game.exam_remaining = 717.0
	game.state = "dead"
	game._physics_process(1.0)
	_expect(game.exam_remaining == 717.0, "the defeat panel freezes the deadline to carry into Retry")
	game.starting_phase = 1
	game.loadout = [1, 3]
	game.start_fight()
	game.hp = 1
	game.position_in_arena = Vector2(32, 280)
	game.grounded = false
	game.pending_jump = true
	Input.action_press("accept")
	game._hurt(Vector2(80, 280))
	_expect(game.state == "dying" and game.studio.death_body_position() == Vector2(32, 280) and not game.pending_jump,
		"airborne lethal hit begins at the real position and discards buffered movement")
	game._physics_process(0.25)
	_expect(game.state == "dying" and game.exam_remaining == 717.0, "lethal presentation hides the panel and freezes the clock")
	game._physics_process(game.DYING_DURATION - 0.26)
	_expect(game.state == "dying" and game.studio.death_body_position() == Vector2(32, game.GROUND), "airborne body lands before the soul exits")
	game._physics_process(0.02)
	game._physics_process(0.52)
	_expect(game.state == "dead" and game.exam_remaining == 717.0, "a held dodge does not retry after the defeat delay")
	Input.action_release("accept")
	game.menu_choose(0)
	_expect(game.phase == 1 and game.loadout == [1, 3] and game.exam_remaining == 717.0,
		"Retry preserves the starting phase, weapons and deadline")
	game.position_in_arena = Vector2(648, game.GROUND)
	game.hp = 1
	game._hurt(Vector2(620, game.GROUND))
	_expect(game.state == "dying" and game.studio.death_body_position() == Vector2(648, game.GROUND),
		"grounded lethal hit anchors the body at the right edge")
	game._physics_process(game.DYING_DURATION + 0.01)
	game._physics_process(game.DEFEAT_INPUT_DELAY + 0.01)
	_expect(game.studio.DEFEAT_ACTIONS.size() == 2, "the defeat panel offers only Retry and Return to Title")
	game.starting_phase = 0
	game.loadout = [0, 1]
	game.menu_choose(1)
	game.title_armed = true
	game.open_boss_select()
	game.boss_select_armed = true
	game.choose_boss(0)
	game.loadout_armed = true
	game.choose_loadout_action()
	_expect(game.exam_remaining == game.EXAM_DEADLINE, "a fresh title and boss-select route starts a new fifteen-minute exam")


func _check_audio(game: Node) -> void:
	var audio: Node = game.audio
	var settings_path: String = audio.settings_path
	audio.settings_path = "user://audio-test.cfg"
	audio.gain = [0.68, 0.8]
	for cue in audio.CUES:
		_expect(audio.players[cue].stream != null and audio.players[cue].bus == &"SFX", "%s loads onto the effects bus" % cue)
	for name in audio.TRACKS:
		_expect(audio.tracks[name].loop == (name not in ["victory", "defeat"]), "%s uses the intended loop mode" % name)
	audio.music_for_state("fight", 1)
	_expect(audio.track == "queue", "Queue selects its own music")
	audio.music_for_state("pause", 1)
	_expect(audio.track == "queue", "Intermission continues the fight track")
	var sliders: Array = game.studio.VOLUME_CONTROLS
	var music: Rect2 = game.studio.volume_track(0)
	var sfx: Rect2 = game.studio.volume_track(1)
	_expect(game.studio.volume_control_at(sliders[0].get_center()) == 0 and game.studio.volume_control_at(sliders[1].get_center()) == 1,
		"the pause panel gives each audio bus a separate slider")
	game.studio.adjust_volume(0, music.position.x + music.size.x * 0.5)
	game.studio.adjust_volume(1, sfx.position.x)
	_expect(is_equal_approx(audio.gain[0], 0.5) and AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")),
		"the Music slider changes gain independently of the SFX mute")
	var reopened: Node = game.ArcadeAudio.new()
	reopened.settings_path = audio.settings_path
	reopened.load_volume()
	_expect(is_equal_approx(reopened.gain[0], 0.5) and reopened.gain[1] == 0.0, "both gains load from disk in a fresh audio instance")
	reopened.free()
	audio.set_volume(0, 0.68)
	audio.set_volume(1, 0.8)
	DirAccess.remove_absolute(audio.settings_path)
	audio.settings_path = settings_path


func _check_combat_draw_order(game: Node) -> void:
	game.start_fight()
	game.shots.append({"delay": 0.0})
	game.spawn_enemy(Vector2.ZERO, Vector2.ZERO, "practice", true, 14.0)
	game.spawn_enemy(Vector2.ZERO, Vector2.ZERO, "block", false, 14.0)
	game.spawn_enemy(Vector2.ZERO, Vector2.ZERO, "node", false, 15.0)
	game.spawn_enemy(Vector2.ZERO, Vector2.ZERO, "orb", true, 10.0)
	game.spawn_enemy(Vector2.ZERO, Vector2.ZERO, "seed", true, 10.0)
	var probe := CombatDrawProbe.new()
	probe.game = game
	probe.draw_combat_layers()
	_expect(probe.calls == ["red tower", "shot", "muzzle", "impact", "block", "tells",
		"particles and beam", "node", "pink tower", "practice", "orb", "seed"],
		"walkers and pink hazards draw once, above player fire, impact and beam effects")
	game.phase = 2
	game.spawn_enemy(Vector2.ZERO, Vector2.LEFT, "seed", false, 16.0)
	game.spawn_enemy(Vector2.ZERO, Vector2.LEFT, "seed", false, 9.0, 2)
	probe.calls.clear()
	probe.draw_combat_layers()
	_expect(probe.calls == ["red tower", "shot", "muzzle", "impact", "block", "tells",
		"particles and beam", "node", "seed", "seed", "pink tower", "practice", "orb", "seed"],
		"red Tree sweeps and branches draw once, above shots, muzzle, impacts, particles and beam")
	probe.free()


func _check_authored_release_timing(game: Node) -> void:
	var deadline: float = game.exam_remaining
	for row in [
		[0, 3, 0, "attack_throw_low", 1, "block"],
		[0, 4, 0, "attack_throw_high", 1, "block"],
		[1, 0, 0, "attack_enqueue", 8, "node"],
		[2, 0, 0, "attack_nodes", 4, "seed"],
		[2, 1, 1, "attack_sweep", 5, "sweep"],
	]:
		game.starting_phase = row[0]
		game.start_fight()
		game.intro = 0.0
		game.attack_index = row[1]
		game.attack_cycle = row[2]
		if row[0] == 0:
			game.tower.append({"tier": 5 - row[1], "pink": row[1] == 4})
		var launch: float = game.stack_pop_times()[row[1] - 3] if row[0] == 0 else (
			game.queue_launch_time(row[1]) if row[0] == 1 else game.TREE_SHOOT[row[1]])
		var key: String = game.studio.BOSS_KEYS[row[0]]
		var reel: RefCounted = game.studio.boss_reel(key)
		var release: Dictionary = reel.frame(row[3], 0.0, row[4] - 1)
		game.attack_time = launch - 0.001
		_expect(game.enemies.is_empty() and game.studio.boss_frame(key, false) != release,
			"%s does not release early" % row[3])
		game._update_attack(0.002)
		_expect(game.enemies.size() == 1 and game.enemies[0].kind == row[5]
			and game.studio.boss_frame(key, false) == release,
			"%s releases on cel %d" % [row[3], row[4]])
		if row[3] == "attack_throw_high":
			var sprite: Rect2 = game.studio.boss_sprite_rect(reel.frame("telegraph_high", 0.0, 7))
			_expect(game.enemies[0].p == sprite.position + Vector2(222, 174) * 0.5,
				"the pink card launches from the center of the final held drawing")
			for i in 20:
				game._update_enemies(1.0 / 60.0)
			_expect(game.enemies[0].p.y == game.stack_lane(game.STACK_PINK_TIER).y and game.enemies[0].v.y == 0.0,
				"the pink card joins its warned lane after the throw")
		var clip: Dictionary = reel.clips[row[3]]
		game.attack_time = launch + clip.duration - game.studio._cel_start(reel, row[3], row[4]) - 0.001
		_expect(game.studio.boss_frame(key, false) == clip.frames.back(),
			"%s plays through its final follow-through cel" % row[3])
	game.starting_phase = 0
	game.start_fight()
	game.intro = 0.0
	var stack: RefCounted = game.studio.boss_reel("stack")
	for i in range(stack.clips.telegraph_low.frames.size()):
		var age: float = game.studio._cel_start(stack, "telegraph_low", i + 1) + 0.001
		game.attack_time = game.stack_pop_times()[0] - stack.clips.telegraph_low.duration + age
		game.attack_index = 3 if game.attack_time >= 0.66 else 2
		game.tower.assign([{"tier": 2, "pink": false}])
		_expect(game.studio.boss_frame("stack", false) == stack.frame("telegraph_low", 0.0, i),
			"the opening low tell plays cel %d of its full 14-tick clip" % (i + 1))
	var drop: float = game.studio.overflow_release_age(game.STACK_OVERFLOW_TELL)
	var mark := {"kind": "overflow", "age": drop + 0.001, "tell": game.STACK_OVERFLOW_TELL}
	_expect(game.studio._floor_attack_frame(stack, mark) == stack.frame("attack_overflow", 0.0, 9),
		"Overflow drops the bookend on the authored fling cel")
	mark.age = mark.tell
	_expect(game.studio._floor_attack_frame(stack, mark) == stack.frame("attack_overflow", 0.0, 12),
		"Overflow lands while Stack is still in follow-through")
	game.starting_phase = 1
	game.start_fight()
	game.intro = 0.0
	game.attack_index = 1
	game.queue_followup = game.QUEUE_FREIGHT_FIRST
	game.attack_time = game.QUEUE_FREIGHT_FIRST - 0.001
	game.queue_freight_time = game.attack_time
	game.queue_freight_tell = true
	var queue: RefCounted = game.studio.boss_reel("queue")
	game._update_attack(0.002)
	_expect(game.enemies.size() == 1 and game.enemies[0].kind == "freight"
		and game.studio.boss_frame("queue", false) == queue.frame("attack_enqueue", 0.0, 7),
		"Low Freight launches on its own shove and does not overlap an enqueue")
	_expect(game.queue_launch_time(1) > game.attack_time + game.QUEUE_SHOVE_RECOVERY,
		"the next porter waits for the freight follow-through")
	var tree: RefCounted = game.studio.boss_reel("binary_tree")
	for row in [["root", "attack_root", 5, 0.60], ["stomp", "attack_stomp", 8, 0.70]]:
		mark = {"kind": row[0], "age": row[3], "tell": row[3]}
		_expect(game.studio._floor_attack_frame(tree, mark) == tree.frame(row[1], 0.0, row[2] - 1),
			"%s reaches the contact cel at the first floor strike" % row[1])
	game.starting_phase = 0
	game.start_fight()
	game.exam_remaining = deadline


func _check_tree_sweep_warning(game: Node) -> void:
	var deadline: float = game.exam_remaining
	game.starting_phase = 2
	game.start_fight()
	game.intro = 0.0
	game._update_attack(game.TREE_SHOOT[0])
	var tree: RefCounted = game.studio.boss_reel("binary_tree")
	var release: Dictionary = tree.frame("attack_nodes", 0.0, 3)
	var launch: Vector2 = game.studio.boss_sprite_rect(release).position + Vector2(148, 326) * 0.5
	_expect(game.studio.boss_frame("binary_tree", false) == release and game.enemies.back().p == launch,
		"the first Tree seed launches just ahead of the open hand on cast cel four")
	game.boss_hp = game.PHASE_HP[2] * 0.29
	game.attack_time = 0.0
	game.attack_index = 0
	_expect(game.studio.boss_frame("binary_tree", false) == tree.frame("desperation", game.clock),
		"the Tree uses its authored desperation loop below 30 percent health")
	game._mark_floor("stomp", 390.0, 148.0, 0.70)
	_expect(game.studio.boss_frame("binary_tree", false) == tree.frame("attack_stomp", 0.0),
		"Rebalance selects the authored stomp pose")
	game.floor_marks.clear()
	game._mark_floor("root", 390.0, 29.0, 0.60)
	_expect(game.studio.boss_frame("binary_tree", false) == tree.frame("attack_root", 0.0),
		"Root Traversal selects the authored root pose")
	game.victory_timer = game.KNOCKOUT_DURATION[2]
	_expect(game.studio.boss_frame("binary_tree", true) == tree.frame("boss_knockout", 0.0),
		"Tree knockout starts on the authored collapse")
	game.victory_timer -= 1.25
	_expect(game.studio.boss_frame("binary_tree", true) == tree.frame("boss_knockout_dazed", 0.0),
		"Tree knockout holds a looping dazed pose after the 30-tick collapse")
	game.start_fight()
	game.intro = 0.0
	game.attack_cycle = 1
	game.attack_index = 1
	game.attack_time = game.TREE_SHOOT[1] - game.TREE_SWEEP_WINDUP - 0.01
	_expect(game.tree_sweep_warning() == game.TreeSweepTell.NONE, "the floor warning is off before the sweep wind-up")
	game._update_attack(0.02)
	_expect(game.tree_sweep_warning() == game.TreeSweepTell.WAIT, "WAIT starts before the floor seed launches")
	game._update_attack(game.TREE_SWEEP_WINDUP)
	_expect(game.tree_sweep_warning() == game.TreeSweepTell.WAIT and game.enemies.back().p == game.tree_socket(1),
		"WAIT persists when the floor seed launches")
	_expect(game.studio.boss_frame("binary_tree", false) == tree.frame("attack_sweep", 0.0, 4),
		"Branch Sweep releases with its own authored pose")
	game.enemies.back().p.x = 702.0
	game.position_in_arena.x = 620.0
	_expect(game.tree_sweep_warning() == game.TreeSweepTell.JUMP, "an approaching seed prompts JUMP")
	game.position_in_arena.x = 500.0
	_expect(game.tree_sweep_warning() == game.TreeSweepTell.WAIT, "moving away recomputes the jump timing")
	for x in [150.0, 500.0, 620.0]:
		for delay_ticks in [6, 9, 15]:
			game.start_fight()
			game.intro = 0.0
			game.position_in_arena.x = x
			game.attack_cycle = 1
			game.attack_index = 1
			game.attack_time = game.TREE_SHOOT[1] - game.TREE_SWEEP_WINDUP
			var cue_tick := -1
			var jumped := false
			var passed := false
			for tick in 280:
				game._physics_process(1.0 / 60.0)
				if cue_tick < 0 and game.tree_sweep_warning() == game.TreeSweepTell.JUMP:
					cue_tick = tick
				if cue_tick >= 0 and tick == cue_tick + delay_ticks - 1:
					Input.action_press("jump")
					game.pending_jump = true
				jumped = jumped or not game.grounded
				if not game.enemies.is_empty() and game.enemies.front().get("floor_sweep", false):
					passed = game.enemies.front().p.x < x - game.HERO_HALF_WIDTH - game.enemies.front().radius
				if passed and game.grounded or game.hp < 3:
					break
			Input.action_release("jump")
			_expect(cue_tick >= 0 and jumped and passed and game.hp == 3,
				"jump %.0f ms after JUMP clears the sweep at x=%d" % [delay_ticks * 1000.0 / 60.0, x])
	game.starting_phase = 0
	game.start_fight()
	game.exam_remaining = deadline


func _check_upgraded_attacks(game: Node) -> void:
	game.starting_phase = 0
	game.start_fight()
	game.intro = 0.0
	game.position_in_arena.x = 150.0
	var deadline_before_lesson: float = game.exam_remaining
	var overlapping_jump := false
	for tick in 310:
		game._physics_process(1.0 / 60.0)
		if game.attack_index == 3 and game.attack_windup() > 0.0 and game.enemies.any(func(e: Dictionary) -> bool:
			return e.get("jump_tutorial", false) and e.p.x >= 150.0 and game._tree_sweep_in_jump_range(e)):
			overlapping_jump = game.tree_sweep_warning() == game.TreeSweepTell.JUMP
			break
	_expect(overlapping_jump, "the approaching Stack tutorial block keeps JUMP during the next binder windup")
	game.exam_remaining = deadline_before_lesson
	var deadline: float = game.exam_remaining
	for phase in [0, 1]:
		for x in [150.0, 620.0]:
			game.starting_phase = phase
			game.start_fight()
			game.intro = 0.0
			game.lesson_tries = game.PARRY_LESSON_TRIES
			game.jump_lesson = game.STACK_JUMP_END
			game.position_in_arena.x = x
			if phase == 1:
				game.attack_index = 1
				game.queue_followup = 40.0
				game.queue_freight_time = game.QUEUE_FREIGHT_FIRST - game.FLOOR_TELL - 0.02
			var cue := -1
			var passed := false
			for tick in 220:
				game._physics_process(1.0 / 60.0)
				if cue < 0 and game.tree_sweep_warning() == game.TreeSweepTell.JUMP:
					cue = tick
				if cue >= 0 and tick == cue + 11:
					Input.action_press("jump")
					game.pending_jump = true
				if game.enemies.any(func(e: Dictionary) -> bool: return e.get("floor_sweep", false) and e.p.x < x - 45.0):
					passed = true
					break
			Input.action_release("jump")
			_expect(cue >= 0 and passed and game.hp == 3, "200 ms jump after the floor cue clears %s at x=%d" % [game.PHASES[phase], x])
	for kind in ["overflow", "root", "stomp", "seed_landing"]:
		for evade in [false, true]:
			game.starting_phase = 0 if kind == "overflow" else 2
			game.start_fight()
			game.intro = 0.0
			game.position_in_arena.x = 390.0
			game.crouched = true
			var width := 148.0 if kind == "stomp" else 38.0
			game._mark_floor(kind, game.position_in_arena.x, width, game.FLOOR_TELL)
			game._update_floor_marks(0.59)
			_expect(game.hp == 3 and game.floor_marks.front().age < game.FLOOR_TELL, "%s warns without doing damage" % kind)
			if evade:
				game.position_in_arena.x -= width + 20.0
			game._update_floor_marks(0.02)
			_expect(game.hp == (3 if evade else 2), "%s only hurts inside its locked floor mark" % kind)
	game.starting_phase = 2
	game.start_fight()
	game.intro = 0.0
	game.boss_hp = game.PHASE_HP[2] * 0.29
	game._update_attack(game.TREE_ROOT_TIME + 0.01)
	_expect(game.tree_rebalanced and game.floor_marks.size() == 1 and game.floor_marks.front().kind == "stomp",
		"below 30 percent HP, Rebalance replaces a root pass")
	game.floor_marks.clear()
	game._next_attack_cycle()
	game._update_attack(game.TREE_ROOT_TIME + 0.01)
	_expect(game.floor_marks.size() == 4 and game.floor_marks.all(func(m: Dictionary) -> bool: return m.kind == "root"),
		"Rebalance only happens once; normal root traversal resumes")
	for offset in [36.0, 42.0]:
		game.start_fight()
		game.intro = 0.0
		game.position_in_arena = Vector2(390.0 + offset, game.GROUND)
		game._mark_floor("root", 390.0, game.TREE_ROOT_HALF_WIDTH, game.FLOOR_TELL)
		game._update_floor_marks(game.FLOOR_TELL)
		_expect(game.hp == (2 if offset < 41.0 else 3), "the Root Traversal footprint covers 41 pixels on either side")
	for x in [32.0, 390.0, game.ARENA_END]:
		game.start_fight()
		game.intro = 0.0
		game.position_in_arena.x = x
		game._update_attack(game.TREE_ROOT_TIME)
		var marks: Array = game.floor_marks
		_expect(marks.size() == 4 and marks.front().x >= 32.0 and marks.back().x <= game.ARENA_END
			and marks.any(func(m: Dictionary) -> bool: return is_equal_approx(m.x, x)),
			"root traversal stays inside the arena and marks Sipu at x=%d" % x)
		for i in range(1, marks.size()):
			var separation: float = marks[i].x - marks[i - 1].x
			var covered: float = marks[i].width + marks[i - 1].width + 24.0
			_expect(separation - covered >= 24.0 and marks[i].tell >= 0.60
				and is_equal_approx(marks[i - 1].age - marks[i].age, game.TREE_ROOT_STAGGER),
				"adjacent root footprints leave a dry gap with separate 600 ms tells")
		var root_reel: RefCounted = game.studio.boss_reel("binary_tree")
		var last_root: Dictionary = marks.back().duplicate()
		last_root.age = last_root.tell
		var final_eruption: Dictionary = game.studio._floor_attack_frame(root_reel, last_root)
		_expect(not final_eruption.is_empty() and final_eruption != root_reel.clips.attack_root.frames.back(),
			"the final root erupts during the same plant, before its last cel")
	game.attack_time = game.TREE_SHOOT[1] - 0.59
	var windup: float = game.attack_windup()
	var tree: RefCounted = game.studio.boss_reel("binary_tree")
	var tell: Dictionary = tree.frame("telegraph", windup * tree.clips.telegraph.duration)
	_expect(windup > 0.0 and game.studio.boss_frame("binary_tree", false) == tell,
		"the second seed cast warns at least 590 ms before release even while root marks remain")
	game.starting_phase = 0
	game.exam_remaining = deadline
	game.start_fight()


func _check_fairness(game: Node) -> void:
	game.start_fight()
	game.intro = 0.0
	_expect(game.boss_hp == 300.0, "Stack uses the revised 300 HP balance")
	game.studio._update_render_budget(1.0, 35.0)
	game.studio._update_render_budget(0.01, 40.0)
	game.studio._update_render_budget(1.24, 35.0)
	_expect(not game.studio.low_detail, "the low FPS interval must be continuous")
	game.studio._update_render_budget(0.02, 35.0)
	_expect(game.studio.low_detail and game.studio.world.low_detail, "1.25 seconds below 40 FPS enables low detail")
	game.studio.low_detail = false
	game.studio.world.low_detail = false
	game._update_parry_lesson(1.0 / 60.0)
	var practice: Dictionary = game.enemies[0]
	game._spawn_stack_block(game.STACK_PINK_TIER, "block", true)
	var live: Dictionary = game.enemies[1]
	_expect(practice.p == game.stack_lane(game.STACK_PINK_TIER) and practice.v.x == live.v.x
		and practice.radius == live.radius, "practice uses the live pink block's travel lane, radius and horizontal speed")
	game.enemies.clear()
	game.parries = 1
	game._update_parry_lesson(game.STACK_JUMP_LAUNCH + 0.01)
	_expect(game.enemies.size() == 1 and not game.enemies[0].pink and game.enemies[0].v.x == -game.STACK_JUMP_SPEED
		and game.attack_time == 0.0, "after parry, the jump lesson sends one slow low block before the first cycle")
	game.aim = Vector2.RIGHT
	game._fire(1, false)
	_expect(game.shots.size() == 5 and game.shots[0].delay > game.shots[1].delay and game.shots[2].delay == 0.0
		and absf(game.shots[0].v.angle()) > 0.15 and absf(game.shots[0].v.angle()) < 0.3,
		"Paper Spread is a staggered, readable five-pellet fan")
	_expect(game.SHOT_SPEED[1] * game.SPREAD_LIFETIME >= 400.0, "Paper Spread reaches mid-range instead of fizzling at the muzzle")
	game.shots.clear()
	game.aim = Vector2.LEFT
	game._fire(2, false)
	var homing: Dictionary = game.shots[0]
	game._update_shots(1.0 / 60.0)
	_expect(absf(angle_difference(homing.v.angle(), PI)) < 0.2, "Highlighter leaves along the aim instead of snapping round")
	for frame in 90:
		game._update_shots(1.0 / 60.0)
	_expect(game.shots.is_empty() and game.boss_hp < game.PHASE_HP[0], "Highlighter curves back onto the boss")
	game.boss_hp = game.PHASE_HP[0]
	var lob_hp: float = game.boss_hp
	game.position_in_arena = Vector2(150, game.GROUND)
	game.aim = Vector2.RIGHT
	game._fire(3, false)
	_expect(game.shots[0].v.y < -300.0, "Eraser Lob is thrown upward in an arc")
	for frame in 180:
		game._update_shots(1.0 / 60.0)
		if game.shots.is_empty():
			break
	_expect(game.boss_hp < lob_hp, "an Eraser Lob from the left wall bounces onto the boss")
	game.boss_hp = game.PHASE_HP[0]
	game.shots.clear()
	game.aim = Vector2.RIGHT
	game.hit_stop = 0.0
	game.cards = 0.0
	game.cards = 1.0
	game.loadout[game.selected] = 1
	var special_event := InputEventAction.new()
	special_event.action = &"special"
	special_event.pressed = true
	game._input(special_event)
	game._physics_process(1.0 / 60.0)
	_expect(game.shots.size() == 7 and game.shots[0].special and game.cards == 0.0,
		"EX spawns its volley on the same actionable physics step as the press")
	for frame in 100:
		game._update_shots(1.0 / 60.0)
	_expect(is_equal_approx(game.PHASE_HP[0] - game.boss_hp, 45.5) and game.cards == 0.0,
		"all seven converging Paper EX pellets hit a single boss for one card")
	game.cards = 1.0
	game.invulnerable = 0.0
	_expect(game._try_ultimate() and game.player_protected() and game.SUPER_DAMAGE == 30.0, "the 30 damage Ultimate protects during charge")
	var cast_x: float = game.position_in_arena.x
	Input.action_press("right")
	game.pending_dash = true
	game._update_player(game.SUPER_CHARGE_TIME + 0.001)
	Input.action_release("right")
	_expect(game.super_beam > 0.0 and not game.player_protected(), "the beam does not grant invulnerability after the cast")
	_expect(game.position_in_arena.x == cast_x and game.dash == 0.0, "Ultimate holds horizontal movement and dash during its cast")
	game.enemies.clear()
	game.spawn_enemy(Vector2(200, 200), Vector2.ZERO, "seed", false, 10)
	game.spawn_enemy(Vector2(200, 200), Vector2.ZERO, "orb", true, 10)
	game.spawn_enemy(Vector2(200, 200), Vector2.ZERO, "node", false, 10)
	game._cancel_small_projectiles(Vector2(170, 200), Vector2(230, 200), 13.0)
	_expect(game.enemies.map(func(enemy: Dictionary) -> String: return enemy.kind) == ["orb", "node"],
		"EX clears small red projectiles without clearing walkers or consuming pink parries")
	game.enemies.clear()
	game.floor_marks.clear()
	game.spawn_enemy(Vector2(500, 285), Vector2(-200, 100), "seed", true, 12, 1)
	game.enemies.back().lob_seed = true
	game.enemies.back().age = game.SPLIT_TIME - 0.01
	game._update_enemies(1.0 / 60.0)
	var red_seed: Dictionary = game.enemies.front()
	var saved_position: Vector2 = game.position_in_arena
	game.position_in_arena = Vector2(game.floor_marks.front().x, game.GROUND)
	game._cancel_small_projectiles(red_seed.p - Vector2(1, 0), red_seed.p + Vector2(1, 0), 60.0)
	var pre_landing_hp: int = game.hp
	game._update_floor_marks(game.TREE_SEED_LANDING_TIME)
	_expect(game.enemies.size() == 1 and game.enemies.front().pink and game.floor_marks.size() == 1
		and game.hp == pre_landing_hp, "EX removes only the canceled seed's landing strike")
	game.position_in_arena = saved_position
	game.floor_marks.clear()
	_expect(game.SUPER_ICON_BOUNDS.has_point(game.super_origin) and game.SUPER_BEAM_OFFSET == 0.0,
		"Ultimate logo origin is clamped on screen in game space and the beam starts behind its centre")
	var saved := {}
	for key in ["position_in_arena", "cards", "super_beam", "super_charge", "super_origin", "super_aim",
			"supers_used", "hit_stop", "shake", "shake_axis", "motion", "dash"]:
		saved[key] = game.get(key)
	game.super_beam = 0.0
	game.cards = 1.0
	game.position_in_arena = Vector2(40, 60)
	game._try_ultimate()
	_expect(game.super_origin == game.SUPER_ICON_BOUNDS.position, "a cast at the top-left corner keeps the whole logo on screen")
	for key in saved:
		game.set(key, saved[key])
	game.hit_stop = 0.04
	game.invulnerable = 0.4
	game.dash = 0.12
	game.parry_window = 0.09
	var beam: float = game.super_beam
	game._physics_process(1.0 / 60.0)
	_expect(game.hit_stop < 0.04 and game.invulnerable == 0.4 and game.dash == 0.12
		and game.parry_window == 0.09 and game.super_beam == beam,
		"fixed-tick hit stop freezes the other combat windows instead of spending them")
	for key in [KEY_Z, KEY_SPACE, KEY_ENTER]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		_expect(InputMap.action_has_event("accept", event), "keyboard menu confirm includes %s" % OS.get_keycode_string(key))
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	_expect(InputMap.action_has_event("accept", button), "gamepad A confirms menu actions")
	game._notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	var paused_at: float = game.exam_remaining
	game._physics_process(1.0)
	_expect(game.state == "pause" and game.exam_remaining == paused_at, "focus loss opens Intermission and freezes the exam")
	game.state = "fight"
	game.active_pad = 1
	game._on_joy_connection_changed(0, false)
	_expect(game.state == "fight", "disconnecting an unrelated pad does not interrupt the fight")
	game._on_joy_connection_changed(1, false)
	_expect(game.state == "pause" and game.menu_focus == 0, "disconnecting the active pad pauses at Resume")
	game._toggle_pause(true)
	_expect(game.state == "fight", "P or Start resumes when the explicit resume action fires")
	game._toggle_pause(false)
	_expect(game.state == "pause", "Esc pauses a running fight")
	game._toggle_pause(false)
	_expect(game.state == "fight", "Esc toggles back on native builds")


func _advance_attack(game: Node, seconds: float) -> void:
	for i in roundi(seconds * 60):
		game._update_attack(1.0 / 60)


func _expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)
