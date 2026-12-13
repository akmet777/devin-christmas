extends Node2D

const INK := Color("#1a1423")
const CREAM := Color("#f4ead5")
const GOLD := Color("#ffd97a")
const RED := Color("#d9433f")
const PINK := Color("#ff5fa8")
const BLUE := Color("#3f5f9c")
const GROUND := 450.0
const BOSS := Vector2(773, 316)
const ARENA_END := 620.0
const DASH_TIME := 0.18
const JUMP_SPEED := 850.0
const JUMP_CUT := 342.0
const HERO_HEIGHT := 86.0
const HERO_HALF_WIDTH := 19.0
const BALL_LAND_TIME := 0.125
const DUCK_TRANSITION := 0.125
const SUPER_CHARGE_TIME := 0.50
const SUPER_BEAM_TIME := 0.66
const SUPER_DAMAGE := 30.0
const SUPER_BEAM_OFFSET := 0.0
## Keeps the summoned logo (134x138 on screen) fully inside the 960x540 view.
const SUPER_ICON_BOUNDS := Rect2(72, 74, 816, 392)
const SUPER_BEAM_LENGTH := 1040.0
const PARRY_WINDOW_TIME := 0.22
const PARRY_GRACE := 10.0
const PARRY_INVULNERABLE := 0.45
const NEED_CARD_HINT_TIME := 1.6
const CARDS_PER_DAMAGE := 0.0015
const PARRY_LESSON_TIME := 2.25
const PARRY_LESSON_TRIES := 1
const EXAM_DEADLINE := 900.0
const TIMEOUT_RIBBON_TIME := 1.25
const DEFEAT_INPUT_DELAY := 0.50
const DYING_DURATION := 50.0 / 24.0
const KNOCKOUT_DURATION := [1.5, 1.75, 2.25]
const KNOCKOUT_LOAD_GRACE_USEC := 250000
const EXAM_INTRO_DURATION := 1.35
const NEXT_QUESTION_DURATION := 1.05
const MUZZLE_EX_TIME := 0.167
const PHASES := ["STACK", "QUEUE", "BINARY TREE"]
const PHASE_HP := [300.0, 425.0, 500.0]
const EX_DAMAGE := [46.0, 6.5, 15.0, 48.0]
const STACK_FOOT_INK_X := 739.0
const SUPER_BAR_HOLD := 0.20
const SUPER_BAR_DRAIN := 0.40
const STACK_POP := [0.98, 2.56, 3.97]
const STACK_OPEN := [0.98, 3.04, 3.97]
const STACK_BLOCK_SPEED := 320.0
const STACK_BINDER_SPEED := 410.0
const STACK_JUMP_SPEED := 250.0
const STACK_JUMP_LAUNCH := 0.90
const STACK_JUMP_END := 2.10
const STACK_OVERFLOW_TELL := 0.65
const STACK_PINK_TIER := 1
const STACK_HIGH_ORIGIN := Vector2(BOSS.x - 97.0, GROUND - 228.0)
const STACK_HIGH_DROP_SPEED := 520.0
const QUEUE_SPAWN := [0.54, 1.99, 3.44, 4.89]
const QUEUE_OPEN := 2.0
const QUEUE_WALK_INTERVAL := 1.45
const QUEUE_WINDUP := 0.60
const QUEUE_ENTRY := Vector2(684, 432)
const QUEUE_WALK_SPEED := 172.0
const QUEUE_OPEN_WALK_SPEED := 140.0
const QUEUE_OPEN_WALK_HP := 22.0
const QUEUE_WALK_HP := 26.0
const QUEUE_WALK_TICKET := Rect2(-18, -60, 36, 75)
const QUEUE_WALK_CORE := Rect2(-11, -9, 22, 19)
const QUEUE_WALK_FLASH := 0.085
const QUEUE_FREIGHT_FIRST := 3.5
const QUEUE_FREIGHT_INTERVAL := 5.4
const QUEUE_SHOVE_WINDUP := 7.0 / 24.0
const QUEUE_SHOVE_RECOVERY := 5.0 / 24.0
const FLOOR_TELL := 0.60
const TREE_ROOT_TIME := 1.17
const TREE_ROOT_SPACING := 106.0
const TREE_ROOT_HALF_WIDTH := 29.0
const TREE_ROOT_STAGGER := 0.08
const TREE_SEED_LANDING_TIME := 0.65
const TREE_CYCLE := 7.50
const TREE_SHOOT := [0.90, 3.25]
const TREE_SEED_RELEASE_CEL := 4
const TREE_SEED_ORIGIN := Vector2(BOSS.x - 134.0, GROUND - 152.0)
const TREE_SEED_SPEED := 206.0
const TREE_SWEEP_SPEED := 160.0
const TREE_SWEEP_WINDUP := 0.60
const TREE_SWEEP_JUMP_LEAD := 1.0 / 3.0
enum TreeSweepTell { NONE, WAIT, JUMP }
const QUEUE_GATE := 44.0
const QUEUE_ORB_CHARGE_AGE := 0.42
const QUEUE_ORB_FIRE_AGE := 1.02
const QUEUE_ORB_RECOVERY := 0.28
const QUEUE_ORB_CLEARANCE := 195.0
const QUEUE_ORB_OFFSET := Vector2(12, 58)
const WINDUP := 0.35
const SPLIT_TIME := 0.68
const WEAPONS := ["Pen Shot", "Paper Spread", "Highlighter Homing", "Eraser Lob"]
const WEAPON_CUES := ["pen", "paper", "marker", "eraser"]
const SPREAD_LIFETIME := 0.52
## Muzzle speed per weapon: Pen, Paper Spread, Highlighter Homing, Eraser Lob.
const SHOT_SPEED := [710.0, 780.0, 560.0, 500.0]
const SPREAD_STEP := 0.105
const HOMING_DELAY := 0.06
const HOMING_TURN := 7.5
const HOMING_TOP_SPEED := 700.0
const LOB_RISE := 340.0
const LOB_GRAVITY := 1250.0
const LOB_BOUNCE := 0.62
const LOB_BOUNCES := 2
const STORY_REVEAL := 0.32
const STORY_TURN := 0.44
const STORY_SKIP := 0.66
const TITLE_WIPE := 0.42
const MENU_DELAY := 0.40
const MENU_RELEASE_DELAY := 0.15
const COLORS := [Color("#92d6f2"), CREAM, GOLD, Color("#aabce8")]
const Studio := preload("res://studio.gd")
const ArcadeAudio := preload("res://arcade_audio.gd")

var studio: Node2D
var audio := ArcadeAudio.new()
var state := "story"
var story_step := 0
var story_time := 0.0
var story_hold := 0.0
var story_hold_button := ""
var story_buttons := {}
var story_turn := 0.0
var title_wipe := 0.0
var title_armed := false
var boss_select_armed := false
var boss_focus := 0
var starting_phase := 0
var loadout_armed := false
var menu_gate_left := 0.0
var menu_release_age := 0.0
var menu_mouse_state := ""
var volume_drag := -1
var menu_mouse_origin := Vector2.ZERO
var using_pointer := true
var film_enabled := true
var clock := 0.0
var elapsed := 0.0
var exam_remaining := -1.0
var position_in_arena := Vector2(150, GROUND)
var motion := Vector2.ZERO
var aim := Vector2.RIGHT
var facing := 1.0
var grounded := true
var coyote := 0.0
var jump_buffer := 0.0
var jump_released_since_buffer := false
var can_cut_jump := false
var pending_jump := false
var pending_jump_release := false
var pending_dash := false
var jump_pose := 0.0
var dash := 0.0
var dash_dir := 1.0
var dash_recover := 0.0
var can_dash := true
var invulnerable := 0.0
var parry_window := 0.0
var parry_confirm := 0.0
var parry_point := Vector2.ZERO
## Damage immunity right after a parry; unlike `invulnerable` it doesn't blink the hero.
var parry_guard := 0.0
var land_pose := 0.0
var hurt_stun := 0.0
var crouched := false
var duck_blend := 0.0
var ball_angle := 0.0
var ball_age := 0.0
var ball_land := 0.0
var aim_locked := false
var hit_stop := 0.0
var hp := 3
var cards := 0.0
var parries := 0
var first_parry_time := 0.0
var lesson_tries := 0
var lesson_time := 0.0
var jump_lesson := -1.0
var supers_used := 0
var using_pad := false
var spread_hint := 0.0
var spread_hint_shown := false
var phase := 0
var boss_hp: float = PHASE_HP[0]
var attack_time := 0.0
var attack_index := 0
var attack_cycle := 0
var attack_charging := false
var queue_followup := -1.0
var queue_freight_next := QUEUE_FREIGHT_FIRST
var queue_freight_tell := false
var queue_freight_time := 0.0
var queue_enqueue_delay := 0.0
var queue_parcel_slot := false
var floor_marks: Array[Dictionary] = []
var tree_rebalanced := false
var jump_cue_live := false
var tower: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var impacts: Array[Dictionary] = []
var cooldowns := [0.0, 0.0]
var shot_gap := 0.0
var pending_swap := false
var pending_special := false
var pending_ultimate := false
var need_card_hint := 0.0
var pad_debug_visible := false
var pad_debug_enabled := OS.is_debug_build() and "--pad-debug" in OS.get_cmdline_user_args()
var pause_controls := false
var story_from_loadout := false
var pad_debug_hold := 0.0
var pad_debug_button := -1
var last_pad_button := ""
var swap_pulse := 0.0
var card_pulse := 0.0
var flash := 0.0
var local_flash_gate := 0.0
var contact_gate := 0.0
var muzzle := 0.0
var muzzle_point := Vector2.ZERO
var muzzle_aim := Vector2.RIGHT
var muzzle_weapon := 0
var muzzle_fx_left := 0.0
var muzzle_special := false
var shake := 0.0
var shake_axis := Vector2.RIGHT
var super_charge := 0.0
var super_beam := 0.0
var super_origin := Vector2.ZERO
var super_aim := Vector2.RIGHT
var super_hit_point := Vector2.ZERO
var super_contact_age := 0.0
var super_target_phase := -1
var super_bar_phase := -1
var super_bar_from := 0.0
var super_bar_left := 0.0
var intro := 0.0
var victory_timer := 0.0
var knockout_load_deadline := 0
var defeat_time := 0.0
var defeat_released := false
var death_origin := Vector2.ZERO
var loadout := [0, 1]
var selected := 0
var loadout_focus := 2
var menu_focus := 0
var active_pad := -1
var browser_focus_callback: JavaScriptObject
var first_step := true
var stepping_frame := false
const MAX_STEP := 1.0 / 60.0
const MAX_FRAME_TIME := 0.1


func _ready() -> void:
	_bind("left", [KEY_LEFT, KEY_A], [JOY_BUTTON_DPAD_LEFT], [Vector2(JOY_AXIS_LEFT_X, -1)])
	_bind("right", [KEY_RIGHT, KEY_D], [JOY_BUTTON_DPAD_RIGHT], [Vector2(JOY_AXIS_LEFT_X, 1)])
	_bind("up", [KEY_UP, KEY_W], [JOY_BUTTON_DPAD_UP], [Vector2(JOY_AXIS_LEFT_Y, -1)])
	_bind("down", [KEY_DOWN, KEY_S], [JOY_BUTTON_DPAD_DOWN], [Vector2(JOY_AXIS_LEFT_Y, 1)])
	_bind("jump", [KEY_Z, KEY_SPACE], [JOY_BUTTON_A])
	_bind("shoot", [KEY_X, KEY_J], [JOY_BUTTON_X], [Vector2(JOY_AXIS_TRIGGER_RIGHT, 1)])
	_bind("dash", [KEY_C, KEY_K], [JOY_BUTTON_B])
	_bind("lock", [KEY_SHIFT], [], [Vector2(JOY_AXIS_TRIGGER_LEFT, 1)])
	_bind("swap", [KEY_Q], [JOY_BUTTON_LEFT_SHOULDER])
	_bind("special", [KEY_V, KEY_L], [JOY_BUTTON_Y])
	_bind("ultimate", [KEY_B], [JOY_BUTTON_RIGHT_SHOULDER])
	_bind("accept", [KEY_ENTER, KEY_Z, KEY_SPACE], [JOY_BUTTON_X, JOY_BUTTON_A])
	_bind("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	_bind("resume", [KEY_P], [JOY_BUTTON_START])
	_bind("back", [KEY_BACKSPACE], [JOY_BUTTON_B])
	_bind("replay", [KEY_R], [JOY_BUTTON_Y])
	_bind("mute", [KEY_M], [])
	_bind("film", [KEY_F], [])
	add_child(audio)
	studio = Studio.new()
	studio.game = self
	add_child(studio)
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	for device in Input.get_connected_joypads():
		_map_browser_pad(device)
	# Game logic runs once per rendered frame (in fixed-size substeps) so motion
	# stays smooth on 90/120/144 Hz screens and when a browser frame runs long.
	set_physics_process(false)
	if OS.has_feature("web"):
		var browser := JavaScriptBridge.get_interface("window")
		if browser:
			browser_focus_callback = JavaScriptBridge.create_callback(_on_browser_focus_lost)
			browser.addEventListener("blur", browser_focus_callback)
			JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", browser_focus_callback)
			# The web shell fires this when the frame turns upright and covers the game.
			browser.addEventListener("arcadeportrait", browser_focus_callback)


func _bind(action: String, keys: Array, buttons: Array, axes: Array = []) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.35)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
	for button in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		InputMap.action_add_event(action, event)
	for axis in axes:
		var event := InputEventJoypadMotion.new()
		event.axis = int(axis.x)
		event.axis_value = axis.y
		InputMap.action_add_event(action, event)


func start_fight() -> void:
	state = "fight"
	if exam_remaining <= 0.0:
		exam_remaining = EXAM_DEADLINE
	elapsed = 0.0
	position_in_arena = Vector2(150, GROUND)
	motion = Vector2.ZERO
	aim = Vector2.RIGHT
	facing = 1.0
	grounded = true
	coyote = 0.0
	jump_buffer = 0.0
	jump_released_since_buffer = false
	can_cut_jump = false
	pending_jump = false
	pending_jump_release = false
	pending_dash = false
	jump_pose = 0.0
	dash = 0.0
	dash_dir = 1.0
	dash_recover = 0.0
	can_dash = true
	invulnerable = 0.0
	parry_window = 0.0
	parry_confirm = 0.0
	parry_guard = 0.0
	land_pose = 0.0
	hurt_stun = 0.0
	crouched = false
	duck_blend = 0.0
	ball_angle = 0.0
	ball_age = 0.0
	ball_land = 0.0
	aim_locked = false
	hit_stop = 0.0
	hp = 3
	cards = 0.0
	parries = 0
	first_parry_time = 0.0
	lesson_tries = 0
	lesson_time = 0.0
	jump_lesson = -1.0
	supers_used = 0
	spread_hint = 0.0
	spread_hint_shown = false
	phase = starting_phase
	boss_hp = PHASE_HP[phase]
	attack_time = 0.0
	queue_followup = -1.0
	queue_freight_next = QUEUE_FREIGHT_FIRST
	queue_freight_tell = false
	queue_freight_time = 0.0
	queue_enqueue_delay = 0.0
	queue_parcel_slot = false
	tree_rebalanced = false
	jump_cue_live = false
	attack_index = 0
	attack_cycle = 0
	attack_charging = false
	tower.clear()
	enemies.clear()
	shots.clear()
	floor_marks.clear()
	effects.clear()
	impacts.clear()
	cooldowns = [0.0, 0.0]
	shot_gap = 0.0
	pending_swap = false
	pending_special = false
	pending_ultimate = false
	need_card_hint = 0.0
	swap_pulse = 0.0
	card_pulse = 0.0
	flash = 0.0
	local_flash_gate = 0.0
	contact_gate = 0.0
	muzzle = 0.0
	muzzle_fx_left = 0.0
	shake = 0.0
	super_charge = 0.0
	super_beam = 0.0
	super_target_phase = -1
	super_bar_left = 0.0
	intro = EXAM_INTRO_DURATION
	victory_timer = 0.0
	defeat_time = 0.0
	defeat_released = false
	selected = 0
	audio.play_cue("start")


func cycle_weapon(slot: int, direction: int) -> void:
	var next := posmod(loadout[slot] + direction, WEAPONS.size())
	if next == loadout[1 - slot]:
		next = posmod(next + direction, WEAPONS.size())
	loadout[slot] = next
	audio.play_cue("swap")


func _input(event: InputEvent) -> void:
	if state == "fight" and event.is_action_pressed("special"):
		pending_special = true
	if event is InputEventJoypadButton:
		if event.pressed:
			if pad_debug_enabled:
				last_pad_button = "%d (%s)" % [event.button_index, "mapped" if Input.is_joy_known(event.device) else "raw"]
				if event.button_index == JOY_BUTTON_BACK:
					pad_debug_button = event.device
					pad_debug_hold = 0.0
			if state == "fight" and OS.has_feature("web") and event.button_index == 5 and not Input.is_joy_known(event.device):
				pending_ultimate = true
		elif event.button_index == JOY_BUTTON_BACK and event.device == pad_debug_button:
			pad_debug_button = -1
	if (event is InputEventJoypadButton and event.pressed) or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.55):
		using_pad = true
		active_pad = event.device
		using_pointer = false
	elif (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
		using_pad = false
		active_pad = -1
		using_pointer = event is InputEventMouseButton
	elif event is InputEventMouseMotion:
		using_pointer = true
	var button := _button_id(event)
	if not button.is_empty() and not event.is_echo():
		if event.is_pressed():
			story_buttons[button] = true
			menu_release_age = 0.0
		else:
			story_buttons.erase(button)
			if button == story_hold_button:
				story_hold_button = ""
				story_hold = 0.0
	if state == "story":
		if event.is_echo() or not event.is_pressed():
			return
		if event.is_action("pause") or event.is_action("back"):
			_leave_story()
		elif event.is_action("jump") or event.is_action("accept") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
			if story_hold_button.is_empty():
				story_hold_button = button
			advance_story()
		return
	if state == "pause" and volume_drag >= 0 and event is InputEventMouseMotion:
		studio.adjust_volume(volume_drag, studio.get_local_mouse_position().x)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var point := studio.get_local_mouse_position()
		if event.pressed:
			if state == "pause":
				volume_drag = studio.volume_control_at(point)
				if volume_drag >= 0:
					studio.adjust_volume(volume_drag, point.x)
					return
			menu_mouse_origin = point
			menu_mouse_state = state if (state != "title" or title_armed) and (state != "boss_select" or boss_select_armed) and (state != "loadout" or loadout_armed) else ""
		else:
			if volume_drag >= 0:
				volume_drag = -1
				return
			if menu_mouse_state == state and point.distance_to(menu_mouse_origin) < 24.0:
				studio.click(menu_mouse_origin)
			menu_mouse_state = ""


func _button_id(event: InputEvent) -> String:
	if event is InputEventKey:
		return "key:%d" % (event.physical_keycode if event.physical_keycode else event.keycode)
	if event is InputEventJoypadButton:
		return "pad:%d:%d" % [event.device, event.button_index]
	if event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		return "mouse:%d" % event.button_index
	return ""


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		story_buttons.clear()
		story_hold_button = ""
		story_hold = 0.0
		menu_mouse_state = ""
		volume_drag = -1
		pad_debug_button = -1
		_pause_for_interruption()


func _on_browser_focus_lost(args: Array) -> void:
	var hidden: bool = JavaScriptBridge.get_interface("document").hidden
	if args[0].type == "visibilitychange":
		# Silence everything while the tab is hidden or the phone is locked.
		AudioServer.set_bus_mute(0, hidden)
	if args[0].type in ["blur", "arcadeportrait"] or hidden:
		_pause_for_interruption()


func _exit_tree() -> void:
	if browser_focus_callback:
		JavaScriptBridge.get_interface("window").removeEventListener("blur", browser_focus_callback)
		JavaScriptBridge.get_interface("document").removeEventListener("visibilitychange", browser_focus_callback)
		JavaScriptBridge.get_interface("window").removeEventListener("arcadeportrait", browser_focus_callback)


func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		_map_browser_pad(device)
	if device == active_pad and not connected:
		active_pad = -1
		_pause_for_interruption()


func _pause_for_interruption() -> void:
	if state == "fight":
		state = "pause"
		menu_focus = 0
		pause_controls = false
		pending_jump = false
		pending_jump_release = false
		pending_dash = false
		pending_swap = false
		pending_special = false
		pending_ultimate = false
		studio.request_view_update()


## Browsers that don't report a pad as "standard" (Firefox, some Safari and
## Bluetooth pads) hand Godot raw button numbers, so LB arrives as Back and RB
## as Guide. Those pads still use the W3C standard order, so map them to it.
func _map_browser_pad(device: int) -> void:
	if not OS.has_feature("web") or Input.is_joy_known(device):
		return
	var guid := Input.get_joy_guid(device)
	if guid.is_empty() or guid == "standard":
		return
	Input.add_joy_mapping(guid + ",Browser pad,a:b0,b:b1,x:b2,y:b3,leftshoulder:b4,rightshoulder:b5,"
		+ "lefttrigger:b6,righttrigger:b7,back:b8,start:b9,leftstick:b10,rightstick:b11,"
		+ "dpup:b12,dpdown:b13,dpleft:b14,dpright:b15,leftx:a0,lefty:a1,rightx:a2,righty:a3", true)


func _just_pressed(action: String) -> bool:
	return first_step and Input.is_action_just_pressed(action)


func _just_released(action: String) -> bool:
	return first_step and Input.is_action_just_released(action)


func _process(delta: float) -> void:
	var remaining := minf(delta, MAX_FRAME_TIME)
	stepping_frame = true
	first_step = true
	if state == "boss_knockout":
		_physics_process(delta)
	else:
		while remaining > 0.0:
			var step := minf(remaining, MAX_STEP)
			_physics_process(step)
			first_step = false
			remaining -= step
	first_step = true
	stepping_frame = false


func _physics_process(dt: float) -> void:
	clock += dt
	audio.music_for_state(state, phase)
	if pad_debug_button >= 0:
		pad_debug_hold += dt
		if pad_debug_hold >= 2.0:
			pad_debug_button = -1
			pad_debug_visible = not pad_debug_visible
	need_card_hint = maxf(0.0, need_card_hint - dt)
	studio.request_view_update()
	if _just_pressed("mute"):
		audio.toggle_mute()
	if _just_pressed("film"):
		film_enabled = not film_enabled
	if state == "story":
		if story_turn > 0.0:
			story_turn = maxf(0.0, story_turn - dt)
		else:
			story_time += dt
		if not story_hold_button.is_empty():
			story_hold += dt
		if story_hold >= STORY_SKIP:
			_leave_story()
		return
	if state == "title":
		if title_wipe > 0.0:
			title_wipe = maxf(0.0, title_wipe - dt)
			return
		if not title_armed:
			title_armed = _menu_gate_ready(dt)
			return
		if _just_pressed("accept"):
			open_boss_select()
		return
	if state == "boss_select":
		if _just_pressed("pause") or _just_pressed("back"):
			_show_title()
		elif not boss_select_armed:
			boss_select_armed = _menu_gate_ready(dt)
		elif _just_pressed("left") or _just_pressed("right"):
			boss_focus = posmod(boss_focus + (-1 if _just_pressed("left") else 1), PHASES.size())
			audio.play_cue("menu_move")
		elif _just_pressed("accept"):
			choose_boss(boss_focus)
		return
	if state == "loadout":
		if _just_pressed("pause") or _just_pressed("back"):
			open_boss_select()
		elif not loadout_armed:
			loadout_armed = _menu_gate_ready(dt)
		elif _just_pressed("replay"):
			start_story()
		elif _just_pressed("up"):
			loadout_focus = posmod(loadout_focus - 1, 4)
		elif _just_pressed("down"):
			loadout_focus = posmod(loadout_focus + 1, 4)
		elif _just_pressed("left") or _just_pressed("right"):
			if loadout_focus < 2:
				cycle_weapon(loadout_focus, -1 if _just_pressed("left") else 1)
			else:
				loadout_focus = 5 - loadout_focus
		elif _just_pressed("accept"):
			choose_loadout_action()
		return
	if state in ["boss_knockout", "victory"]:
		_decay_feedback(dt)
		victory_timer = maxf(0.0, victory_timer - dt)
		_update_effects(dt)
		if victory_timer <= 0.0:
			shake = 0.0
			if state == "victory":
				state = "grade"
				menu_focus = 1
			else:
				if stepping_frame and not studio.boss_reel_ready(phase + 1):
					var now := Time.get_ticks_usec()
					if knockout_load_deadline == 0:
						knockout_load_deadline = now + KNOCKOUT_LOAD_GRACE_USEC
					if now < knockout_load_deadline:
						return
					studio.finish_boss_arrival(phase + 1)
				_advance_phase()
		return
	if state == "dying":
		defeat_time += dt
		if defeat_time + 0.000001 >= DYING_DURATION:
			position_in_arena.y = GROUND
			_defeat("dead")
		return
	if state == "dead":
		defeat_time += dt
		if not Input.is_action_pressed("accept"):
			defeat_released = true
	if state == "timeout":
		defeat_time += dt
		if defeat_time >= TIMEOUT_RIBBON_TIME:
			state = "dead"
		return
	if state == "demo_end":
		if _just_pressed("accept") or _just_pressed("back") or _just_pressed("pause"):
			menu_choose(0)
		return
	if _just_pressed("pause"):
		_toggle_pause(_just_pressed("resume"))
		return
	if state in ["pause", "dead", "grade", "quit_confirm"]:
		if state == "dead":
			if defeat_time < DEFEAT_INPUT_DELAY:
				return
			if _just_pressed("left") or _just_pressed("right"):
				menu_focus = 1 - menu_focus
				audio.play_cue("menu_move")
			if defeat_released and _just_pressed("accept"):
				menu_choose(menu_focus)
			return
		if _just_pressed("back") and state in ["pause", "quit_confirm"]:
			audio.play_cue("menu_back")
			if state == "pause":
				if pause_controls:
					pause_controls = false
				elif not OS.has_feature("web"):
					state = "fight"
			else:
				state = "pause"
				menu_focus = 1
			return
		if state == "pause" and pause_controls:
			if _just_pressed("accept"):
				pause_controls = false
			return
		if state == "pause" and (_just_pressed("up") or _just_pressed("down")):
			menu_focus = posmod(menu_focus + (1 if _just_pressed("down") else -1), 7)
			audio.play_cue("menu_move")
		elif _just_pressed("left") or _just_pressed("right"):
			if state == "pause" and menu_focus in [2, 3]:
				var channel := menu_focus - 2
				var delta := 0.1 if _just_pressed("right") else -0.1
				audio.set_volume(channel, audio.gain[channel] + delta)
			elif menu_focus < 2:
				menu_focus = 1 - menu_focus
			audio.play_cue("menu_move")
		if _just_pressed("accept") and (menu_focus < 2 or state == "pause" and menu_focus >= 4):
			menu_choose(menu_focus)
		return
	if stepping_frame and intro > 0.0 and not studio.boss_reel_ready(phase):
		return
	if intro <= 0.0:
		exam_remaining = maxf(0.0, exam_remaining - dt)
		if exam_remaining == 0.0:
			_defeat("timeout")
			return
	pending_swap = pending_swap or _just_pressed("swap")
	pending_ultimate = pending_ultimate or _just_pressed("ultimate")
	pending_jump = pending_jump or _just_pressed("jump")
	pending_jump_release = pending_jump_release or _just_released("jump")
	pending_dash = pending_dash or _just_pressed("dash")
	if hit_stop > 0.0:
		hit_stop -= dt
		return
	_decay_feedback(dt)
	if intro <= 0.0:
		_update_super_contact()
		if intro > 0.0 or state != "fight" or hit_stop > 0.0:
			return
	intro = maxf(0.0, intro - dt)
	if intro > 0.0:
		_update_player(dt, false)
		_update_effects(dt)
		return
	elapsed += dt if intro <= 0.0 else 0.0
	spread_hint = maxf(0.0, spread_hint - dt)
	flash = maxf(0.0, flash - dt)
	local_flash_gate = maxf(0.0, local_flash_gate - dt)
	contact_gate = maxf(0.0, contact_gate - dt)
	muzzle = maxf(0.0, muzzle - dt)
	muzzle_fx_left = maxf(0.0, muzzle_fx_left - dt)
	swap_pulse = maxf(0.0, swap_pulse - dt)
	card_pulse = maxf(0.0, card_pulse - dt)
	_update_player(dt)
	if not _update_parry_lesson(dt):
		_update_attack(dt)
	_update_shots(dt)
	if intro > 0.0 or state != "fight":
		return
	_update_enemies(dt)
	if state == "fight":
		var jump_now := tree_sweep_warning() == TreeSweepTell.JUMP
		if jump_now and not jump_cue_live:
			audio.play_cue(["stack_tell", "queue_tell", "tree_tell"][phase])
		jump_cue_live = jump_now
		_check_boss_contact()
	_update_effects(dt)


func _toggle_pause(explicit_resume: bool) -> void:
	if state == "fight":
		state = "pause"
		menu_focus = 0
		pause_controls = false
		audio.play_cue("menu_back")
	elif state == "pause" and pause_controls:
		pause_controls = false
	elif state == "pause" and (explicit_resume or not OS.has_feature("web")):
		state = "fight"
		audio.play_cue("menu_back")
	elif state == "quit_confirm":
		state = "pause"
		menu_focus = 1


func menu_choose(choice: int) -> void:
	if state == "dead" and (defeat_time < DEFEAT_INPUT_DELAY or Input.is_action_pressed("accept") and not defeat_released):
		return
	audio.play_cue("page_land")
	if state == "pause":
		if pause_controls:
			pause_controls = false
			return
		match choice:
			4:
				pause_controls = true
				return
			5:
				audio.toggle_mute()
				return
			6:
				film_enabled = not film_enabled
				return
	if state == "demo_end":
		exam_remaining = -1.0
		_show_title()
	elif state == "grade" and choice == 1:
		state = "demo_end"
	elif state == "quit_confirm":
		if choice == 0:
			state = "pause"
		else:
			_show_title()
		menu_focus = 0
	elif state == "pause" and choice == 1:
		state = "quit_confirm"
		menu_focus = 0
	elif choice == 1:
		_show_title()
	elif state == "pause":
		state = "fight"
	else:
		start_fight()


func open_boss_select() -> void:
	if state != "loadout" and not (state == "title" and title_armed):
		return
	boss_focus = starting_phase if state == "loadout" else 0
	boss_select_armed = false
	_reset_menu_gate()
	state = "boss_select"


func choose_boss(index: int) -> void:
	if state != "boss_select" or not boss_select_armed or index < 0 or index >= PHASES.size():
		return
	starting_phase = index
	loadout_focus = 2
	loadout_armed = false
	_reset_menu_gate()
	state = "loadout"
	audio.play_cue("page_land")


func choose_loadout_action() -> void:
	if not loadout_armed:
		return
	if loadout_focus == 2:
		exam_remaining = EXAM_DEADLINE
		start_fight()
	elif loadout_focus == 3:
		start_story()


func start_story() -> void:
	story_from_loadout = state == "loadout"
	state = "story"
	story_step = 0
	story_time = 0.0
	story_hold = 0.0
	story_hold_button = ""
	story_turn = 0.0
	audio.play_cue("page_land")


func advance_story() -> void:
	if story_turn > 0.0:
		story_turn = 0.0
		story_time = STORY_REVEAL
		audio.play_cue("page_land")
	elif story_time < STORY_REVEAL:
		story_time = STORY_REVEAL
		audio.play_cue("page_land")
	elif story_step >= 5:
		_leave_story()
	else:
		story_step += 1
		story_time = 0.0
		if story_step == 3:
			story_turn = STORY_TURN
			audio.play_cue("page_turn")
		else:
			audio.play_cue("page_land" if story_step == 5 else "page_tap")


func _leave_story() -> void:
	if story_from_loadout:
		state = "loadout"
		loadout_armed = false
		_reset_menu_gate()
	else:
		_show_title()
		title_wipe = TITLE_WIPE
	story_hold = 0.0
	story_hold_button = ""
	audio.play_cue("title_sting")


func _show_title() -> void:
	state = "title"
	exam_remaining = -1.0
	title_armed = false
	_reset_menu_gate()


func _reset_menu_gate() -> void:
	menu_gate_left = MENU_DELAY
	menu_release_age = 0.0


func _menu_gate_ready(dt: float) -> bool:
	menu_gate_left = maxf(0.0, menu_gate_left - dt)
	menu_release_age = menu_release_age + dt if story_buttons.is_empty() else 0.0
	return menu_gate_left <= 0.0 and menu_release_age >= MENU_RELEASE_DELAY


func _decay_feedback(dt: float) -> void:
	shake = move_toward(shake, 0.0, dt * (24.0 + shake * 6.0))
	parry_confirm = maxf(0.0, parry_confirm - dt)
	super_beam = maxf(0.0, super_beam - dt)
	super_bar_left = maxf(0.0, super_bar_left - dt)


func kick(strength: float, direction: Vector2) -> void:
	if strength >= shake:
		shake = strength
		shake_axis = direction.normalized() if not direction.is_zero_approx() else Vector2.RIGHT


func _update_player(dt: float, actions_enabled: bool = true) -> void:
	var rooted := super_charge > 0.0
	var x := 0.0 if rooted else signf(Input.get_axis("left", "right"))
	var y := signf(Input.get_axis("up", "down"))
	var locked := Input.is_action_pressed("lock")
	aim_locked = locked
	crouched = grounded and y > 0 and not locked and dash <= 0.0 and hurt_stun <= 0.0
	invulnerable = maxf(0.0, invulnerable - dt)
	parry_guard = maxf(0.0, parry_guard - dt)
	hurt_stun = maxf(0.0, hurt_stun - dt)
	parry_window = maxf(0.0, parry_window - dt)
	land_pose = maxf(0.0, land_pose - dt)
	ball_land = maxf(0.0, ball_land - dt)
	jump_pose = maxf(0.0, jump_pose - dt)
	dash_recover = maxf(0.0, dash_recover - dt)
	for slot in cooldowns.size():
		cooldowns[slot] = maxf(0.0, cooldowns[slot] - dt)
	shot_gap = maxf(0.0, shot_gap - dt)
	if dash <= 0.0 and x != 0.0:
		facing = x
	aim = Vector2(x, y).normalized() if (x != 0.0 or y != 0.0) and not crouched else Vector2(facing, 0)
	if actions_enabled and pending_swap:
		pending_swap = false
		selected = 1 - selected
		swap_pulse = 0.12
		audio.play_cue("swap")
	var trigger_dash := actions_enabled and not rooted and pending_dash and can_dash and hurt_stun <= 0.0
	if actions_enabled and pending_jump:
		pending_jump = false
		if not rooted and not grounded and dash <= 0.0 and not trigger_dash:
			parry_window = PARRY_WINDOW_TIME
		jump_buffer = 0.0 if rooted else (maxf(0.12, dash + dt) if grounded else 0.12)
		jump_released_since_buffer = false
	else:
		jump_buffer -= dt
	coyote = 0.09 if grounded else coyote - dt
	if actions_enabled and pending_jump_release:
		pending_jump_release = false
		if jump_buffer > 0.0:
			jump_released_since_buffer = true
		if can_cut_jump and motion.y < -JUMP_CUT:
			motion.y = -JUMP_CUT
		can_cut_jump = false
	if actions_enabled:
		pending_dash = false
	if trigger_dash:
		dash = DASH_TIME
		can_cut_jump = false
		dash_dir = facing
		if jump_buffer > 0.0:
			jump_buffer = maxf(jump_buffer, dash + dt)
		can_dash = false
		crouched = false
		invulnerable = maxf(invulnerable, DASH_TIME + 2.0 / 60.0)
		burst(position_in_arena - Vector2(0, 26), CREAM, 12)
		audio.play_cue("dash")
	if dash > 0.0:
		motion = Vector2(dash_dir * lerpf(455, 845, pow(dash / DASH_TIME, 0.60)), 0)
		dash = maxf(0.0, dash - dt)
		if dash <= 0.0:
			dash_recover = 0.082
			motion.x = dash_dir * 285 if x == dash_dir and not locked else 0.0
			if grounded:
				can_dash = true
	else:
		if hurt_stun <= 0.0:
			var acceleration := (4200.0 if grounded else 2460.0) if x != 0.0 else (5000.0 if grounded else 1100.0)
			if x != 0.0 and motion.x * x < 0.0:
				acceleration = 12000.0 if grounded else 6900.0
			motion.x = move_toward(motion.x, 0.0 if locked or crouched else 285.0 * x, dt * acceleration)
		var gravity := 2040.0 if not grounded and absf(motion.y) < 150.0 else (3384.0 if motion.y > 0.0 else 2448.0)
		motion.y = minf(1224.0, motion.y + dt * gravity)
	if not rooted and jump_buffer > 0.0 and coyote > 0.0 and dash <= 0.0 and hurt_stun <= 0.0:
		motion.y = -JUMP_CUT if jump_released_since_buffer or not Input.is_action_pressed("jump") else -JUMP_SPEED
		grounded = false
		crouched = false
		coyote = 0.0
		jump_buffer = 0.0
		jump_released_since_buffer = false
		jump_pose = 0.075
		ball_angle = 0.0
		can_cut_jump = true
		burst(position_in_arena, CREAM, 8)
		audio.play_cue("jump")
	if rooted:
		motion.x = 0.0
	position_in_arena += motion * dt
	if position_in_arena.x > ARENA_END or position_in_arena.x < 32.0:
		motion.x = 0.0
	position_in_arena.x = clampf(position_in_arena.x, 32.0, ARENA_END)
	if position_in_arena.y >= GROUND:
		if not grounded:
			burst(position_in_arena, CREAM, 9)
			can_dash = true
			land_pose = 0.10
			if ball_age > 0.0:
				ball_land = BALL_LAND_TIME
			audio.play_cue("land")
		grounded = true
		can_cut_jump = false
		ball_age = 0.0
		position_in_arena.y = GROUND
		motion.y = 0
	else:
		grounded = false
		ball_land = 0.0
		ball_age += dt
		var spin_direction := signf(motion.x) if absf(motion.x) > 10.0 else facing
		ball_angle = fposmod(ball_angle + spin_direction * lerpf(5.0, TAU / 0.5, clampf(absf(motion.x) / 285.0, 0.0, 1.0)) * dt, TAU)
	duck_blend = move_toward(duck_blend, 1.0 if crouched else 0.0, dt / DUCK_TRANSITION)
	if not actions_enabled:
		return
	if super_charge > 0.0:
		pending_ultimate = false
		super_charge -= dt
		if super_charge <= 0.0:
			_release_super()
		return
	if hurt_stun > 0.0:
		return
	var trigger_special := pending_special
	var trigger_ultimate := pending_ultimate
	pending_special = false
	pending_ultimate = false
	if trigger_ultimate and _try_ultimate():
		return
	if trigger_special and cards >= 1:
		_fire(loadout[selected], true)
	elif Input.is_action_pressed("shoot") and cooldowns[selected] <= 0.0 and shot_gap <= 0.0:
		_fire(loadout[selected], false)


func _fire(weapon: int, special: bool) -> void:
	var origin: Vector2 = studio.weapon_muzzle(aim, crouched, special)
	if special:
		cards -= 1
	audio.play_cue("ex" if special else WEAPON_CUES[weapon])
	var count := 5 if weapon == 1 else 1
	if special:
		count = [1, 7, 3, 1][weapon]
	var volley := {"marked": false, "out_of_range": not special and weapon == 1
		and aim.x > 0.0 and origin.x + SHOT_SPEED[1] * SPREAD_LIFETIME < BOSS.x - 94.0}
	for i in count:
		var angle := (i - (count - 1) * 0.5) * (SPREAD_STEP if weapon == 1 else 0.26)
		if special and weapon == 1:
			angle = (i - 3) * TAU / 30.0
		var velocity: Vector2 = aim.rotated(angle) * (SHOT_SPEED[weapon] if not special else float([710, 550, 400, 460][weapon]))
		if weapon == 3:
			# A real lob: thrown up and forward so it arcs onto the boss, then hops.
			velocity.y -= 170.0 if special else LOB_RISE
		var damage := float([3.8, 1.5, 2.6, 8.0][weapon])
		if special:
			damage = EX_DAMAGE[weapon]
		shots.append({"p": origin, "v": velocity, "age": 0.0,
			"delay": float(absi(i - 2)) * 0.018 if weapon == 1 and not special else 0.0,
			"life": SPREAD_LIFETIME if weapon == 1 and not special else 2.9,
			"damage": damage, "weapon": weapon, "low": crouched,
			"radius": 13.0 if special else 6.0,
			"bounces": 0, "special": special, "hit_boss": false,
			"rolling": false, "roll_age": 0.0, "volley": volley,
			"target": BOSS + Vector2(0, (i - 1) * 45 if count == 3 else ((i - 3) * 15 if weapon == 1 and special else 0))})
	muzzle = MUZZLE_EX_TIME if special else 0.085
	muzzle_fx_left = studio.projectile_clip_duration("pen_muzzle_anim") if weapon == 0 else 0.0
	muzzle_point = origin
	muzzle_aim = aim
	muzzle_weapon = weapon
	muzzle_special = special
	cooldowns[selected] = [0.125, 0.24, 0.14, 0.29][weapon]
	shot_gap = 0.05
	if special or weapon == 3:
		kick(3.0 if special else 2.0, -aim)
	burst(origin, COLORS[weapon], 5 if not special else 12)


func _try_ultimate() -> bool:
	if super_charge > 0.0 or super_beam > 0.0:
		return false
	if cards < 1.0:
		need_card_hint = NEED_CARD_HINT_TIME
		audio.play_cue("need_card")
		return false
	cards -= 1.0
	need_card_hint = 0.0
	supers_used += 1
	super_origin = (position_in_arena - Vector2(0, 111)).clamp(SUPER_ICON_BOUNDS.position, SUPER_ICON_BOUNDS.end)
	super_aim = Vector2.RIGHT if absf(super_origin.y - BOSS.y) <= 82.0 else super_origin.direction_to(BOSS)
	super_charge = SUPER_CHARGE_TIME
	motion.x = 0.0
	dash = 0.0
	hit_stop = maxf(hit_stop, 0.075)
	kick(5.0, -super_aim)
	audio.play_cue("super_charge")
	burst(super_origin, GOLD, 24, super_aim)
	return true


func _release_super() -> void:
	super_beam = SUPER_BEAM_TIME
	audio.play_cue("super")
	var start := super_origin + super_aim * SUPER_BEAM_OFFSET
	super_hit_point = Geometry2D.get_closest_point_to_segment(BOSS, start, start + super_aim * SUPER_BEAM_LENGTH)
	super_contact_age = studio.beam_contact_age(start.distance_to(super_hit_point))
	super_target_phase = phase


func _update_super_contact() -> void:
	if super_target_phase != phase or super_beam <= 0.0 or SUPER_BEAM_TIME - super_beam < super_contact_age:
		return
	super_target_phase = -1
	kick(11.0, -super_aim)
	audio.play_cue("super_hit")
	super_bar_phase = phase
	super_bar_from = boss_hp
	super_bar_left = SUPER_BAR_HOLD + SUPER_BAR_DRAIN
	damage_boss(SUPER_DAMAGE, super_hit_point, GOLD, true, -1, super_aim)
	hit_stop = maxf(hit_stop, 0.10)


func _update_shots(dt: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		var step := dt
		if shot.delay > 0.0:
			step = maxf(0.0, dt - shot.delay)
			shot.delay = maxf(0.0, shot.delay - dt)
			if step <= 0.0:
				continue
		shot.age += step
		if shot.weapon == 2 and not shot.special:
			_steer_homing(shot, step)
		elif shot.weapon == 2 or (shot.weapon == 1 and shot.special):
			var target: Vector2 = shot.target
			var direction: Vector2 = shot.p.direction_to(target)
			shot.v = shot.v.lerp(direction * (440 if shot.weapon == 2 else 550), minf(1.0, step * (12 if shot.weapon == 2 else 8)))
		elif shot.weapon == 3:
			if shot.rolling:
				shot.roll_age += dt
			else:
				shot.v.y += (980.0 if shot.special else LOB_GRAVITY) * step
		var previous: Vector2 = shot.p
		shot.p += shot.v * step
		if shot.special:
			_cancel_small_projectiles(previous, shot.p, shot.radius)
		if shot.weapon == 3 and not shot.rolling and shot.p.y + shot.radius >= GROUND:
			shot.p.y = GROUND - shot.radius
			audio.play_cue("skid")
			burst(shot.p + Vector2(0, shot.radius), COLORS[3], 6, Vector2(-signf(shot.v.x), -0.5))
			if shot.special:
				shot.rolling = true
				shot.v = Vector2(460 * (signf(shot.v.x) if absf(shot.v.x) > 1 else facing), 0)
			elif shot.bounces < LOB_BOUNCES:
				shot.bounces += 1
				shot.v.y = -absf(shot.v.y) * LOB_BOUNCE
				shot.v.x *= 0.92
			else:
				shots.remove_at(i)
				continue
		if shot.roll_age > 1.5 or shot.age >= shot.life or not Rect2(-60, -65, 1080, 570).has_point(shot.p):
			if not spread_hint_shown and shot.age >= shot.life and shot.volley.out_of_range:
				spread_hint = 3.5
				spread_hint_shown = true
			shots.remove_at(i)
			continue
		if phase == 1 and _hit_queue_walker(shot, previous):
			shots.remove_at(i)
			continue
		var left := float([74, 88, 78][phase])
		var body := Rect2(BOSS - Vector2(left, 86), Vector2(left + 88.0, 184))
		var feet := Rect2(BOSS.x - 75.0, GROUND - 27.0, 150.0, 27.0)
		var hit_body := body.grow(shot.radius).has_point(shot.p)
		var hit_feet: bool = (shot.weapon == 3 or shot.low) and feet.grow(shot.radius).has_point(shot.p)
		if not shot.hit_boss and (hit_body or hit_feet):
			shot.hit_boss = true
			if not shot.special or shot.weapon not in [0, 2, 3]:
				shots.remove_at(i)
			var mark: bool = shot.weapon != 1 or not bool(shot.volley.marked)
			shot.volley.marked = true
			var contact := body if hit_body else feet
			var impact_point: Vector2 = shot.p.clamp(contact.position, contact.end)
			if phase == 0 and shot.weapon == 0:
				if hit_feet:
					impact_point.x = maxf(impact_point.x, STACK_FOOT_INK_X)
				elif not shot.special and not shot.low and hit_body:
					impact_point = studio.boss_impact_point("stack", impact_point)
			elif phase == 2 and shot.weapon == 0:
				impact_point = studio.boss_impact_point("binary_tree", impact_point)
			if shot.weapon == 1 and not shot.special:
				spread_hint = 0.0
				spread_hint_shown = true
			damage_boss(shot.damage, impact_point, COLORS[shot.weapon], shot.special, shot.weapon, shot.v, mark)
			if state != "fight" or intro > 0.0:
				return


## Highlighter shots leave the pen along the aim, then curve onto the target at a
## limited turn rate instead of snapping round, so they read as homing arcs.
func _steer_homing(shot: Dictionary, step: float) -> void:
	var speed := move_toward(shot.v.length(), HOMING_TOP_SPEED, 900.0 * step)
	var heading: float = shot.v.angle()
	if shot.age > HOMING_DELAY:
		var target: Vector2 = shot.target
		var turn := angle_difference(heading, shot.p.direction_to(target).angle())
		heading += clampf(turn, -HOMING_TURN * step, HOMING_TURN * step)
	shot.v = Vector2.from_angle(heading) * speed


func _hit_queue_walker(shot: Dictionary, from: Vector2) -> bool:
	var nearest := INF
	var victim := -1
	var impact := from
	var to: Vector2 = shot.p
	var swept := Rect2(from.min(to), (to - from).abs()).grow(0.001)
	for i in enemies.size():
		var walker := enemies[i]
		if walker.kind != "node":
			continue
		var target := Rect2(walker.p + QUEUE_WALK_TICKET.position, QUEUE_WALK_TICKET.size).grow(shot.radius)
		if not target.intersects(swept):
			continue
		if target.has_point(from):
			victim = i
			impact = from
			break
		var corners := [target.position, Vector2(target.end.x, target.position.y), target.end, Vector2(target.position.x, target.end.y)]
		for j in 4:
			var hit: Variant = Geometry2D.segment_intersects_segment(from, to, corners[j], corners[(j + 1) % 4])
			if hit != null and from.distance_squared_to(hit) < nearest:
				nearest = from.distance_squared_to(hit)
				victim = i
				impact = hit
	if victim < 0:
		return false
	var walker := enemies[victim]
	walker.health -= shot.damage
	if walker.health > 0.0:
		walker.flash = QUEUE_WALK_FLASH
		burst(impact, COLORS[shot.weapon], 4, -shot.v)
		audio.play_cue("contact")
	else:
		if walker.orb_caster and not walker.fired:
			_queue_cast_cancelled(walker)
		enemies.remove_at(victim)
		var point: Vector2 = walker.p + QUEUE_WALK_TICKET.get_center()
		impacts.append({"p": point, "v": Vector2.ZERO, "color": GOLD,
			"life": 0.23, "duration": 0.23, "special": true, "weapon": -1})
		burst(point, CREAM, 12)
		burst(walker.p, RED, 10)
		audio.play_cue("split")
	return true


func _queue_cast_cancelled(walker: Dictionary) -> void:
	walker.flash = QUEUE_WALK_FLASH
	var point: Vector2 = walker.p - Vector2(0, 53)
	impacts.append({"p": point, "life": 0.38, "duration": 0.38, "caption": "CANCELLED"})
	audio.play_cue("contact")


func _cancel_small_projectiles(from: Vector2, to: Vector2, radius: float) -> void:
	for index in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[index]
		if enemy.pink or enemy.kind not in ["block", "orb", "seed"]:
			continue
		var contact := Geometry2D.get_closest_point_to_segment(enemy.p, from, to)
		if contact.distance_to(enemy.p) <= radius + enemy.radius:
			_cancel_seed_landing(enemy)
			enemies.remove_at(index)
			burst(enemy.p, GOLD, 5)


func _cancel_seed_landing(enemy: Dictionary) -> void:
	if not enemy.has("landing_mark"):
		return
	for i in range(floor_marks.size() - 1, -1, -1):
		if is_same(floor_marks[i], enemy.landing_mark):
			floor_marks.remove_at(i)
			return


func damage_boss(amount: float, point: Vector2, color: Color, special: bool = false,
		weapon: int = -1, velocity: Vector2 = Vector2.ZERO, mark: bool = true) -> void:
	if state != "fight" or intro > 0.0:
		return
	boss_hp = maxf(0.0, boss_hp - amount)
	if not special:
		_charge(amount * CARDS_PER_DAMAGE)
	if mark:
		if special or local_flash_gate <= 0.0 or weapon in [1, 3]:
			var duration := 0.12 if special else (0.08 if weapon in [1, 3] else 0.043)
			if weapon == 0:
				duration = maxf(duration, studio.projectile_clip_duration("pen_impact_anim"))
			impacts.append({"p": point, "v": velocity.normalized(), "color": color,
				"life": duration, "duration": duration, "special": special, "weapon": weapon})
			local_flash_gate = 0.08
			var count := 15 if special else (9 if weapon in [1, 3] else 5)
			burst(point, color, count, -velocity)
			hit_streaks(point, -velocity, 5 if special else 3, color)
			hit_zaps(point, velocity, 4 if special else 2)
		if special:
			flash = 0.083
			kick(4.0, velocity)
			hit_stop = maxf(hit_stop, 0.033)
			if contact_gate < 0.045:
				audio.play_cue("heavy_contact")
				contact_gate = 0.12
		else:
			hit_stop = maxf(hit_stop, 0.014)
			kick(2.0 if weapon == 3 else 1.0, velocity)
			if contact_gate <= 0.0:
				audio.play_cue("contact")
				contact_gate = 0.06
	if boss_hp > 0.0:
		return
	tower.clear()
	enemies.clear()
	shots.clear()
	floor_marks.clear()
	muzzle = 0.0
	muzzle_fx_left = 0.0
	burst(BOSS, GOLD, 35)
	kick(9.0, Vector2(-1, -0.3))
	hit_stop = 0.0
	impacts.clear()
	victory_timer = KNOCKOUT_DURATION[phase]
	knockout_load_deadline = 0
	state = "victory" if phase == PHASES.size() - 1 else "boss_knockout"
	flash = 0.0
	super_charge = 0.0
	super_beam = 0.0
	_clear_combat_inputs()


func _advance_phase() -> void:
	phase += 1
	boss_hp = PHASE_HP[phase]
	attack_time = 0.0
	attack_index = 0
	attack_cycle = 0
	attack_charging = false
	intro = NEXT_QUESTION_DURATION
	state = "fight"
	audio.play_cue("phase")


func attack_windup() -> float:
	if intro > 0.0 or state != "fight":
		return 0.0
	var launch := -1.0
	match phase:
		0:
			if jump_lesson >= 0.0 and jump_lesson < STACK_JUMP_LAUNCH:
				launch = STACK_JUMP_LAUNCH
				var until_jump := launch - jump_lesson
				return 1.0 - until_jump / WINDUP if until_jump < WINDUP else 0.0
			elif attack_index in [3, 4, 5]:
				if tower.is_empty() or tower.back().get("parried", false):
					return 0.0
				launch = stack_pop_times()[attack_index - 3]
		1:
			if attack_index < QUEUE_SPAWN.size():
				launch = queue_launch_time(attack_index)
		2:
			if attack_index < TREE_SHOOT.size():
				launch = TREE_SHOOT[attack_index]
	var until := launch - attack_time
	var duration := QUEUE_WINDUP if phase == 1 else WINDUP
	if phase == 0 and not tower.is_empty() and not tower.back().pink:
		duration = FLOOR_TELL
	if phase == 2:
		duration = TREE_SWEEP_WINDUP if tree_is_sweep(attack_index) else FLOOR_TELL
	return 1.0 - until / duration if launch >= 0.0 and until >= 0.0 and until < duration else 0.0


func stack_pop_times() -> Array:
	return STACK_OPEN if attack_cycle == 0 else STACK_POP


func queue_opening_warning() -> bool:
	return phase == 1 and attack_cycle == 0 and attack_index == 0 and attack_windup() > 0.0


func queue_launch_time(index: int) -> float:
	if attack_cycle != 0:
		return QUEUE_SPAWN[index] + queue_enqueue_delay
	if index == 0:
		return QUEUE_OPEN
	return queue_followup + (index - 1) * QUEUE_WALK_INTERVAL + queue_enqueue_delay if queue_followup >= 0.0 else -1.0


func stack_lane(tier: int) -> Vector2:
	return Vector2(677, 374 if tier == STACK_PINK_TIER else QUEUE_ENTRY.y)


func stack_lane_is_high(height: float) -> bool:
	return height <= 377.0


func stack_position(tier: int, lifting: bool) -> Vector2:
	var rest := Vector2(657, 430 - tier * 32)
	return rest.lerp(stack_lane(tier), attack_windup()) if lifting else rest


func _next_attack_cycle() -> void:
	attack_time = 0.0
	attack_index = 0
	attack_cycle += 1
	queue_enqueue_delay = 0.0


func tree_socket(index: int) -> Vector2:
	if tree_is_sweep(index):
		return Vector2(743, QUEUE_ENTRY.y)
	return TREE_SEED_ORIGIN


func tree_is_sweep(index: int) -> bool:
	return attack_cycle % 2 == 1 and index == 1


func tree_sweep_warning() -> TreeSweepTell:
	if state != "fight":
		return TreeSweepTell.NONE
	var sweep_in_flight := false
	for enemy in enemies:
		if enemy.get("floor_sweep", false) and enemy.p.x >= position_in_arena.x:
			if _tree_sweep_in_jump_range(enemy):
				return TreeSweepTell.JUMP
			sweep_in_flight = true
	if phase == 0 and jump_lesson >= 0.0 and jump_lesson < STACK_JUMP_LAUNCH and attack_windup() > 0.0:
		return _floor_launch_warning(677.0, STACK_JUMP_SPEED, 14.0, STACK_JUMP_LAUNCH - jump_lesson)
	if phase == 0 and attack_index in [3, 5] and attack_windup() > 0.0:
		return _floor_launch_warning(677.0, STACK_BINDER_SPEED, 14.0, stack_pop_times()[attack_index - 3] - attack_time)
	if phase == 1 and queue_freight_tell:
		return _floor_launch_warning(QUEUE_ENTRY.x, 310.0, 13.0, queue_freight_next - queue_freight_time)
	if phase == 2 and tree_is_sweep(attack_index) and attack_windup() > 0.0:
		return TreeSweepTell.WAIT
	return TreeSweepTell.WAIT if sweep_in_flight else TreeSweepTell.NONE


func _floor_launch_warning(x: float, speed: float, radius: float, until_launch: float) -> TreeSweepTell:
	var travel := maxf(0.0, (x - position_in_arena.x - HERO_HALF_WIDTH - radius) / speed)
	return TreeSweepTell.JUMP if until_launch + travel <= TREE_SWEEP_JUMP_LEAD else TreeSweepTell.WAIT


func _tree_sweep_in_jump_range(enemy: Dictionary) -> bool:
	var until_contact: float = (enemy.p.x - position_in_arena.x - HERO_HALF_WIDTH - enemy.radius) / -enemy.v.x
	return until_contact <= TREE_SWEEP_JUMP_LEAD


func _update_attack(dt: float) -> void:
	var before := attack_time
	attack_time += dt
	if phase == 1 and attack_cycle == 0 and attack_index == 1 and queue_followup < 0.0:
		if not enemies.any(func(e: Dictionary) -> bool: return e.kind == "node" and e.stage == 0):
			queue_followup = attack_time + QUEUE_WINDUP
	var charging := attack_windup() > 0.0
	if charging and not attack_charging and not (phase == 2 and tree_is_sweep(attack_index)):
		audio.play_cue(["stack_tell", "queue_tell", "tree_tell"][phase])
	attack_charging = charging
	match phase:
		0:
			if attack_index < 3:
				if attack_time >= 0.16 + attack_index * 0.25:
					tower.push_back({"tier": attack_index, "pink": attack_index == STACK_PINK_TIER})
					attack_index += 1
					audio.play_cue("tick")
			elif attack_index < 6 and attack_time >= stack_pop_times()[attack_index - 3]:
				var block: Dictionary = tower.pop_back()
				if not block.get("parried", false):
					_spawn_stack_block(block.tier, "block", block.pink, STACK_BLOCK_SPEED if block.pink else STACK_BINDER_SPEED)
					if not block.pink:
						enemies.back()["floor_sweep"] = true
				attack_index += 1
				audio.play_cue("spawn")
			elif attack_index == 6 and attack_time >= 5.85 and not enemies.any(func(e: Dictionary) -> bool: return e.get("floor_sweep", false)):
				_mark_floor("overflow", position_in_arena.x, 38.0, STACK_OVERFLOW_TELL)
				attack_index += 1
			elif attack_index == 7 and floor_marks.is_empty():
				_next_attack_cycle()
		1:
			queue_freight_time += dt
			var launch := queue_launch_time(mini(attack_index, QUEUE_SPAWN.size() - 1))
			var until_freight := queue_freight_next - queue_freight_time
			var until_enqueue := launch - attack_time
			var pose_window := QUEUE_SHOVE_WINDUP + QUEUE_SHOVE_RECOVERY
			if launch >= 0.0 and attack_index < QUEUE_SPAWN.size() and absf(until_enqueue - until_freight) < pose_window:
				queue_enqueue_delay += until_freight + pose_window - until_enqueue
				launch = queue_launch_time(attack_index)
			if not queue_freight_tell and queue_freight_time >= queue_freight_next - FLOOR_TELL:
				queue_freight_tell = true
				audio.play_cue("queue_tell")
			if queue_freight_tell and queue_freight_time >= queue_freight_next:
				queue_freight_next += QUEUE_FREIGHT_INTERVAL
				queue_freight_tell = false
				queue_parcel_slot = true
				spawn_enemy(QUEUE_ENTRY, Vector2(-310.0, 0.0), "freight", false, 13)
				enemies.back()["floor_sweep"] = true
			if launch >= 0.0 and attack_index < QUEUE_SPAWN.size() and attack_time >= launch:
				var orb_caster := attack_index == (2 if attack_cycle > 0 and attack_cycle % 2 == 0 else 1)
				var speed := QUEUE_OPEN_WALK_SPEED if attack_cycle == 0 and attack_index == 0 else QUEUE_WALK_SPEED
				spawn_enemy(QUEUE_ENTRY, Vector2(-speed, 0), "node", false, 15, attack_index, orb_caster)
				attack_index += 1
				audio.play_cue("spawn")
			elif attack_index == QUEUE_SPAWN.size() and attack_time >= launch + QUEUE_WALK_INTERVAL:
				_next_attack_cycle()
		2:
			if before < TREE_ROOT_TIME and attack_time >= TREE_ROOT_TIME:
				if boss_hp <= PHASE_HP[2] * 0.3 and not tree_rebalanced:
					tree_rebalanced = true
					_mark_floor("stomp", 178.0 if position_in_arena.x <= 326.0 else 474.0, 148.0, 0.70)
				else:
					var start := clampf(position_in_arena.x, 32.0, ARENA_END)
					var slots_to_right := mini(3, floori((ARENA_END - start) / TREE_ROOT_SPACING))
					var first := start - (3 - slots_to_right) * TREE_ROOT_SPACING
					for i in 4:
						var mark_x := first + i * TREE_ROOT_SPACING
						_mark_floor("root", mark_x, TREE_ROOT_HALF_WIDTH, FLOOR_TELL, i * TREE_ROOT_STAGGER)
			if attack_index < TREE_SHOOT.size() and attack_time >= TREE_SHOOT[attack_index]:
				var origin := tree_socket(attack_index)
				var sweep := tree_is_sweep(attack_index)
				var target := Vector2(minf(position_in_arena.x, origin.x - TREE_SEED_SPEED * SPLIT_TIME),
					385 if attack_cycle % 2 == 0 else 358)
				var velocity := Vector2.LEFT * TREE_SWEEP_SPEED if sweep else origin.direction_to(target) * TREE_SEED_SPEED
				spawn_enemy(origin, velocity, "sweep" if sweep else "seed", attack_index == 1 and not sweep, 16, 0)
				if sweep:
					enemies.back().floor_sweep = true
				else:
					enemies.back()["lob_seed"] = true
				attack_index += 1
				audio.play_cue("spawn")
			elif attack_time >= TREE_CYCLE:
				_next_attack_cycle()


func _mark_floor(kind: String, x: float, half_width: float, tell: float, delay: float = 0.0) -> void:
	floor_marks.append({"kind": kind, "x": x, "width": half_width, "age": -delay, "tell": tell, "delay": delay})
	if delay == 0.0:
		audio.play_cue("stack_tell" if phase == 0 else "tree_tell")


func _update_floor_marks(dt: float) -> void:
	for i in range(floor_marks.size() - 1, -1, -1):
		var mark := floor_marks[i]
		var before: float = mark.age
		mark.age += dt
		if before < 0.0 and mark.age >= 0.0:
			audio.play_cue("tree_tell")
		if before < mark.tell and mark.age >= mark.tell:
			burst(Vector2(mark.x, GROUND - 15.0), GOLD, 12, Vector2.UP)
			audio.play_cue("spawn")
			if not player_protected() and absf(position_in_arena.x - mark.x) < mark.width + 12.0 \
					and position_in_arena.y > GROUND - (60.0 if mark.kind == "root" else 48.0):
				_hurt(Vector2(mark.x, GROUND))
				if state != "fight":
					return
		if mark.age >= mark.tell + (1.0 / 3.0):
			floor_marks.remove_at(i)


func spawn_enemy(point: Vector2, velocity: Vector2, kind: String, pink: bool, radius: float,
		stage: int = 0, orb_caster: bool = false) -> void:
	var enemy := {"p": point, "v": velocity, "kind": kind, "pink": pink,
		"radius": radius, "age": 0.0, "stage": stage, "fired": false, "charged": false, "orb_caster": orb_caster}
	if kind == "node":
		enemy.max_health = QUEUE_OPEN_WALK_HP if attack_cycle == 0 and stage == 0 else QUEUE_WALK_HP
		enemy.health = enemy.max_health
		enemy.flash = 0.0
	elif kind == "seed":
		enemy.split_after = SPLIT_TIME
	enemies.append(enemy)


func _spawn_stack_block(tier: int, kind: String, pink: bool, speed: float = STACK_BLOCK_SPEED) -> void:
	var launch_high := kind == "block" and pink and tier == STACK_PINK_TIER
	spawn_enemy(STACK_HIGH_ORIGIN if launch_high else stack_lane(tier),
		Vector2(-speed, STACK_HIGH_DROP_SPEED if launch_high else 0.0), kind, pink, 14.0, tier)


func _update_parry_lesson(dt: float) -> bool:
	if phase != 0:
		return false
	if parries > 0 or (lesson_tries >= PARRY_LESSON_TRIES and lesson_time <= 0.0):
		if jump_lesson >= STACK_JUMP_END or lesson_tries == 0:
			return false
		var before := jump_lesson
		jump_lesson = maxf(0.0, jump_lesson) + dt
		if before < STACK_JUMP_LAUNCH - WINDUP and jump_lesson >= STACK_JUMP_LAUNCH - WINDUP:
			audio.play_cue("stack_tell")
		if before < STACK_JUMP_LAUNCH and jump_lesson >= STACK_JUMP_LAUNCH:
			_spawn_stack_block(2, "block", false, STACK_JUMP_SPEED)
			enemies.back()["jump_tutorial"] = true
			enemies.back()["floor_sweep"] = true
			audio.play_cue("spawn")
		return true
	if lesson_time <= 0.0:
		lesson_time = PARRY_LESSON_TIME
		lesson_tries += 1
		_spawn_stack_block(STACK_PINK_TIER, "practice", true)
	lesson_time -= dt
	if lesson_time <= 0.0:
		enemies = enemies.filter(func(enemy: Dictionary) -> bool: return enemy.kind != "practice")
	return true


func _update_enemies(dt: float) -> void:
	var center := position_in_arena - Vector2(0, 14 if crouched else HERO_HEIGHT * 0.5)
	if parry_window > 0.0:
		for block in tower:
			if block.pink and not block.get("parried", false):
				var top: bool = block == tower.back()
				if top and studio.stack_card_is_held():
					continue
				var point := stack_position(block.tier, top and attack_windup() > 0.0)
				if center.distance_to(point) < 52.0:
					block.parried = true
					_confirm_parry(point)
					break
	for i in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[i]
		var before: float = enemy.age
		enemy.age += dt
		if enemy.kind != "node" or not enemy.charged or before >= QUEUE_ORB_FIRE_AGE + QUEUE_ORB_RECOVERY:
			enemy.p += enemy.v * dt
			if enemy.kind == "block" and enemy.pink and enemy.v.y > 0.0 and enemy.p.y >= stack_lane(enemy.stage).y:
				enemy.p.y = stack_lane(enemy.stage).y
				enemy.v.y = 0.0
			if enemy.get("lob_seed", false) and enemy.stage < 2:
				enemy.p.y += 130.0 * (enemy.age * enemy.age - before * before) - 83.0 * dt
		var split_after: float = enemy.get("split_after", INF)
		if enemy.stage < 2 and before < split_after - WINDUP and enemy.age >= split_after - WINDUP:
			audio.play_cue("tree_tell")
		if enemy.stage < 2 and enemy.age >= split_after:
			enemies.remove_at(i)
			for branch in [-1, 1]:
				var velocity := tree_seed_child_velocity(enemy, branch)
				var origin := tree_branch_origin(enemy, enemy.p, branch)
				spawn_enemy(origin, velocity,
					"seed", enemy.pink and branch == 1, enemy.radius * 0.77, enemy.stage + 1)
				if enemy.get("lob_seed", false):
					enemies.back()["lob_seed"] = true
					if enemy.stage == 1:
						var landing := origin + velocity * TREE_SEED_LANDING_TIME
						_mark_floor("seed_landing", landing.x, 11.0, TREE_SEED_LANDING_TIME)
						enemies.back()["landing_mark"] = floor_marks.back()
			burst(enemy.p, GOLD, 6)
			if enemy.get("lob_seed", false):
				impacts.append({"p": enemy.p, "life": 0.25, "duration": 0.25, "clip": "tree_split_pop"})
			audio.play_cue("split")
			continue
		if enemy.kind == "node":
			enemy.flash = maxf(0.0, enemy.flash - dt)
			if enemy.p.x <= QUEUE_GATE:
				burst(enemy.p, GOLD, 6, Vector2.LEFT)
				enemies.remove_at(i)
				continue
			if enemy.orb_caster and enemy.age >= QUEUE_ORB_CHARGE_AGE and not enemy.charged:
				enemy.orb_caster = enemy.p.x - position_in_arena.x >= QUEUE_ORB_CLEARANCE
				if enemy.orb_caster and queue_freight_time > 0.0:
					var parcel_pass: float = queue_freight_time + QUEUE_WINDUP + (enemy.p.x - position_in_arena.x) / 312.0
					var freight_travel := maxf(0.0, QUEUE_ENTRY.x - position_in_arena.x) / 310.0
					var next_pass := queue_freight_next + freight_travel
					var prior_pass := next_pass - QUEUE_FREIGHT_INTERVAL
					enemy.orb_caster = queue_parcel_slot and parcel_pass - prior_pass >= 0.75 and next_pass - parcel_pass >= 0.75
					if enemy.orb_caster:
						queue_parcel_slot = false
				if enemy.orb_caster:
					enemy.charged = true
					audio.play_cue("queue_tell")
				else:
					_queue_cast_cancelled(enemy)
			if enemy.charged and enemy.age >= QUEUE_ORB_FIRE_AGE and not enemy.fired:
				enemy.fired = true
				spawn_enemy(enemy.p - QUEUE_ORB_OFFSET, Vector2(-312, 0), "orb", enemy.stage % 2 == 1, 10)
				audio.play_cue("tick")
		if not Rect2(-80, -80, 1120, 640).has_point(enemy.p):
			enemies.remove_at(i)
			continue
		if enemy.get("lob_seed", false) and enemy.stage == 2 and enemy.age >= TREE_SEED_LANDING_TIME:
			enemies.remove_at(i)
			continue
	# Parries resolve before any damage this frame, so a pink shot that reaches the
	# body during the parry window is parried instead of hurting, and red shots
	# arriving in the same frame are covered by the parry's invulnerability.
	if parry_window > 0.0:
		for i in range(enemies.size() - 1, -1, -1):
			var enemy := enemies[i]
			if enemy.pink and _parry_reaches(enemy, center):
				_cancel_seed_landing(enemy)
				enemies.remove_at(i)
				_confirm_parry(enemy.p)
				break
	for i in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[i]
		if enemy.kind != "practice" and not (enemy.get("lob_seed", false) and enemy.stage == 2) \
				and not player_protected() and _enemy_touches(enemy, center):
			_hurt(enemy.p)
			if state != "fight":
				return
	_update_floor_marks(dt)


func _enemy_touches(enemy: Dictionary, center: Vector2, reach: float = 0.0) -> bool:
	var delta: Vector2 = enemy.p - center
	var radius: float = enemy.radius + reach
	var tuck: Rect2 = studio.tucked_hurtbox()
	if enemy.kind == "node":
		var half_width := 29.0 if crouched else HERO_HALF_WIDTH
		var height := 26.0 if crouched else HERO_HEIGHT
		var body := Rect2(position_in_arena - Vector2(half_width, height), Vector2(half_width * 2.0, height - 8.0))
		var core := Rect2(enemy.p + QUEUE_WALK_CORE.position, QUEUE_WALK_CORE.size).grow(reach)
		var landing_clearance := (land_pose > 0.035 and grounded
			or not grounded and motion.y > 0.0 and position_in_arena.y <= core.get_center().y)
		return not landing_clearance and core.intersects(tuck if tuck.has_area() else body)
	if tuck.has_area():
		return tuck.grow(radius).has_point(enemy.p)
	return absf(delta.x) < radius + (29.0 if crouched else HERO_HALF_WIDTH) and absf(delta.y) < radius + (12.0 if crouched else HERO_HEIGHT * 0.5)


## A parry connects inside the old reach around the body's centre, or anywhere
## the pink shot would otherwise touch the hurtbox (plus a small grace margin).
func _parry_reaches(enemy: Dictionary, center: Vector2) -> bool:
	return center.distance_to(enemy.p) < enemy.radius + 38.0 or _enemy_touches(enemy, center, PARRY_GRACE)


func _confirm_parry(point: Vector2) -> void:
	parries += 1
	if parries == 1:
		first_parry_time = elapsed
	_charge(1.0)
	motion.y = -480
	can_cut_jump = false
	can_dash = true
	dash = 0.0
	parry_window = 0.0
	jump_buffer = 0.0
	jump_released_since_buffer = false
	invulnerable = maxf(0.18, invulnerable)
	parry_guard = PARRY_INVULNERABLE
	hit_stop = 0.05
	parry_confirm = 0.125
	parry_point = point
	kick(5.0, Vector2.UP)
	burst(point, PINK, 23)
	audio.play_cue("parry")
	audio.play_cue("parry_pop")


func _check_boss_contact() -> void:
	if player_protected():
		return
	var left := 656.0
	var contact := Rect2(left, 222, 865 - left, GROUND - 222)
	var hero_height := 26.0 if crouched else HERO_HEIGHT
	var half_width := 29.0 if crouched else HERO_HALF_WIDTH
	var hurtbox: Rect2 = studio.tucked_hurtbox()
	if not hurtbox.has_area():
		hurtbox = Rect2(position_in_arena - Vector2(half_width, hero_height), Vector2(half_width * 2.0, hero_height - 9))
	if contact.intersects(hurtbox):
		_hurt(BOSS)


func player_protected() -> bool:
	return invulnerable > 0.0 or super_charge > 0.0 or parry_guard > 0.0


func tree_branch_velocity(velocity: Vector2, stage: int, branch: int) -> Vector2:
	var gap := 0.38 if stage == 0 else 0.41
	var heading := atan2(-velocity.y, -velocity.x)
	var angle := clampf(heading, gap, PI * 0.5 - gap - 0.10) + branch * gap
	return Vector2.LEFT.rotated(angle) * velocity.length() * (1.04 if stage == 0 else 0.82)


func tree_seed_split_point(enemy: Dictionary) -> Vector2:
	var remaining: float = maxf(0.0, enemy.split_after - enemy.age)
	var result: Vector2 = enemy.p + enemy.v * remaining
	if enemy.get("lob_seed", false):
		result.y += 130.0 * (enemy.split_after * enemy.split_after - enemy.age * enemy.age) - 83.0 * remaining
	return result


func tree_seed_child_velocity(enemy: Dictionary, branch: int) -> Vector2:
	if enemy.get("lob_seed", false) and enemy.stage == 1:
		var split: Vector2 = tree_seed_split_point(enemy) if enemy.age < enemy.split_after else enemy.p
		var origin := tree_branch_origin(enemy, split, branch)
		return Vector2(branch * 38.0 - 70.0, GROUND - origin.y) / TREE_SEED_LANDING_TIME
	return tree_branch_velocity(enemy.v, enemy.stage, branch)


func tree_branch_origin(enemy: Dictionary, split: Vector2, branch: int) -> Vector2:
	var side: Vector2 = enemy.v.normalized().orthogonal() * (enemy.radius * 0.83 + 2.0) * branch
	var origin := split + side
	origin.y = minf(origin.y, GROUND - 26.0 - enemy.radius * 0.77 - 2.0)
	return origin


func _hurt(source: Vector2) -> void:
	hp -= 1
	invulnerable = 1.20
	hurt_stun = 0.22
	crouched = false
	dash = 0.0
	var away := signf(position_in_arena.x - source.x)
	motion = Vector2(away * 286, -255)
	can_cut_jump = false
	hit_stop = 0.05
	kick(8.0, motion)
	burst(position_in_arena - Vector2(0, 39), RED, 18, motion)
	audio.play_cue("hurt")
	if hp == 0:
		death_origin = position_in_arena
		_defeat("dying")


func _clear_combat_inputs() -> void:
	pending_special = false
	pending_ultimate = false
	pending_swap = false
	pending_jump = false
	pending_jump_release = false
	pending_dash = false
	jump_buffer = 0.0


func _defeat(next_state: String) -> void:
	state = next_state
	defeat_time = 0.0
	defeat_released = not Input.is_action_pressed("accept")
	menu_focus = 0
	super_charge = 0.0
	super_beam = 0.0
	_clear_combat_inputs()
	if next_state == "dying":
		enemies.clear()
		shots.clear()
		floor_marks.clear()
		effects.clear()
		impacts.clear()
		shake = 0.0
		audio.music_for_state(state, phase)
	if next_state == "timeout":
		audio.play_cue("timeout")


func _charge(amount: float) -> void:
	var before := floori(cards)
	cards = minf(5.0, cards + amount)
	if floori(cards) > before:
		card_pulse = 0.17
		audio.play_cue("card")


## Ink particles: chips (outlined paper/ink flecks), droplets and speed streaks.
## Studio draws them with an ink outline and a 12 fps line boil so they match
## the hand-inked art.
enum Ink { CHIP, DROP, STREAK, ZAP }


func burst(point: Vector2, color: Color, count: int, direction: Vector2 = Vector2.ZERO) -> void:
	for i in count:
		var angle := randf_range(0, TAU) if direction.is_zero_approx() else direction.angle() + randf_range(-1.4, 1.4)
		var roll := randf()
		var kind := Ink.CHIP if roll < 0.6 else (Ink.DROP if roll < 0.85 else Ink.STREAK)
		var speed := randf_range(27, 168) * (1.6 if kind == Ink.STREAK else 1.0)
		var life := randf_range(0.13, 0.38)
		effects.append({"p": point, "v": Vector2.from_angle(angle) * speed, "life": life, "max_life": life,
			"color": color, "r": randf_range(1.5, 5.5), "kind": kind, "seed": randf() * 97.0,
			"rot": randf() * TAU, "spin": randf_range(-14.0, 14.0)})


## Ink lightning crackles that jump off the boss where a shot lands.
func hit_zaps(point: Vector2, velocity: Vector2, count: int) -> void:
	var base := (-velocity).angle() if not velocity.is_zero_approx() else PI
	for i in count:
		var life := randf_range(0.09, 0.15)
		effects.append({"p": point, "v": Vector2.ZERO, "life": life, "max_life": life, "color": GOLD,
			"r": randf_range(26.0, 44.0), "kind": Ink.ZAP, "seed": randf() * 97.0,
			"rot": base + randf_range(-1.3, 1.3), "spin": 0.0})


## A few ink speed lines thrown back along a hit, for the "smack" read.
func hit_streaks(point: Vector2, direction: Vector2, count: int, color: Color) -> void:
	var base := direction.angle() if not direction.is_zero_approx() else PI
	for i in count:
		var life := randf_range(0.08, 0.14)
		effects.append({"p": point, "v": Vector2.from_angle(base + randf_range(-0.7, 0.7)) * randf_range(260, 420),
			"life": life, "max_life": life, "color": color, "r": randf_range(3.0, 4.5), "kind": Ink.STREAK,
			"seed": randf() * 97.0, "rot": 0.0, "spin": 0.0})


func _update_effects(dt: float) -> void:
	for i in range(impacts.size() - 1, -1, -1):
		impacts[i].life -= dt
		if impacts[i].life <= 0.0:
			impacts.remove_at(i)
	for i in range(effects.size() - 1, -1, -1):
		var particle := effects[i]
		particle.p += particle.v * dt
		if particle.get("kind", 0) != Ink.ZAP:
			particle.v.y += (40.0 if particle.get("kind", 0) == Ink.STREAK else 105.0) * dt
		particle.rot = particle.get("rot", 0.0) + particle.get("spin", 0.0) * dt
		particle.life -= dt
		if particle.life <= 0.0:
			effects.remove_at(i)


func progress() -> float:
	return (float(phase - starting_phase) + 1.0 - boss_hp / PHASE_HP[phase]) / (PHASES.size() - starting_phase)


func grade() -> String:
	var score := 94 - hit_penalty() + parry_bonus() - time_penalty()
	return "A" if score >= 90 else ("B" if score >= 80 else ("C" if score >= 70 else ("D" if score >= 60 else "F")))


func hit_penalty() -> int:
	return (3 - hp) * 12


func parry_bonus() -> int:
	return mini(3, parries) * 4


func time_penalty() -> int:
	return maxi(0, int((elapsed - 180.0) / 8.0))


func formatted_time() -> String:
	return _format_seconds(int(elapsed))


func formatted_deadline() -> String:
	return _format_seconds(ceili(maxf(0.0, exam_remaining)))


func _format_seconds(seconds: int) -> String:
	return "%d:%02d" % [floori(seconds / 60.0), seconds % 60]
