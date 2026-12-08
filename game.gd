extends Node2D

const INK := Color("#1a1423")
const CREAM := Color("#f4ead5")
const GOLD := Color("#ffd97a")
const RED := Color("#d9433f")
const PINK := Color("#ff5fa8")
const BLUE := Color("#3f5f9c")
const GROUND := 450.0
const BOSS := Vector2(773, 316)
const PHASES := ["STACK", "QUEUE", "BINARY TREE"]
const PHASE_HP := [112.0, 132.0, 145.0]
const WEAPONS := ["Pen Shot", "Paper Spread", "Highlighter Homing", "Eraser Lob"]
const COLORS := [Color("#92d6f2"), CREAM, GOLD, Color("#aabce8")]
const Studio := preload("res://studio.gd")

var studio: Node2D
var state := "title"
var clock := 0.0
var elapsed := 0.0
var position_in_arena := Vector2(150, GROUND)
var motion := Vector2.ZERO
var aim := Vector2.RIGHT
var facing := 1.0
var grounded := true
var coyote := 0.0
var jump_buffer := 0.0
var dash := 0.0
var can_dash := true
var invulnerable := 0.0
var parry_window := 0.0
var hit_stop := 0.0
var hp := 3
var cards := 0.0
var parries := 0
var phase := 0
var boss_hp := 112.0
var attack_time := 0.0
var attack_index := 0
var tower: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var cooldown := 0.0
var flash := 0.0
var muzzle := 0.0
var shake := 0.0
var intro := 0.0
var knockout := 0.0
var loadout := [0, 1]
var selected := 0
var edit_slot := 0


func _ready() -> void:
	_bind("left", [KEY_LEFT, KEY_A], [JOY_BUTTON_DPAD_LEFT], [Vector2(JOY_AXIS_LEFT_X, -1)])
	_bind("right", [KEY_RIGHT, KEY_D], [JOY_BUTTON_DPAD_RIGHT], [Vector2(JOY_AXIS_LEFT_X, 1)])
	_bind("up", [KEY_UP, KEY_W], [JOY_BUTTON_DPAD_UP], [Vector2(JOY_AXIS_LEFT_Y, -1)])
	_bind("down", [KEY_DOWN, KEY_S], [JOY_BUTTON_DPAD_DOWN], [Vector2(JOY_AXIS_LEFT_Y, 1)])
	_bind("jump", [KEY_Z, KEY_SPACE], [JOY_BUTTON_A])
	_bind("shoot", [KEY_X, KEY_J], [JOY_BUTTON_X])
	_bind("dash", [KEY_C, KEY_K], [JOY_BUTTON_B])
	_bind("lock", [KEY_SHIFT], [JOY_BUTTON_LEFT_SHOULDER])
	_bind("swap", [KEY_Q], [JOY_BUTTON_RIGHT_SHOULDER])
	_bind("special", [KEY_V, KEY_L], [JOY_BUTTON_Y])
	_bind("accept", [KEY_ENTER], [JOY_BUTTON_A])
	_bind("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	studio = Studio.new()
	studio.game = self
	add_child(studio)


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
	elapsed = 0.0
	position_in_arena = Vector2(150, GROUND)
	motion = Vector2.ZERO
	aim = Vector2.RIGHT
	facing = 1.0
	grounded = true
	coyote = 0.0
	jump_buffer = 0.0
	dash = 0.0
	can_dash = true
	invulnerable = 0.0
	parry_window = 0.0
	hit_stop = 0.0
	hp = 3
	cards = 0.0
	parries = 0
	phase = 0
	boss_hp = PHASE_HP[0]
	attack_time = 0.0
	attack_index = 0
	tower.clear()
	enemies.clear()
	shots.clear()
	effects.clear()
	cooldown = 0.0
	flash = 0.0
	muzzle = 0.0
	shake = 0.0
	intro = 1.35
	knockout = 0.0
	selected = 0


func cycle_weapon(slot: int, direction: int) -> void:
	var next := posmod(loadout[slot] + direction, WEAPONS.size())
	if next == loadout[1 - slot]:
		next = posmod(next + direction, WEAPONS.size())
	loadout[slot] = next


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		studio.click(studio.get_local_mouse_position())


func _physics_process(dt: float) -> void:
	clock += dt
	studio.queue_redraw()
	if state == "title":
		if Input.is_action_just_pressed("accept"):
			start_fight()
		elif Input.is_action_just_pressed("up") or Input.is_action_just_pressed("down"):
			edit_slot = 1 - edit_slot
		elif Input.is_action_just_pressed("left"):
			cycle_weapon(edit_slot, -1)
		elif Input.is_action_just_pressed("right"):
			cycle_weapon(edit_slot, 1)
		return
	if Input.is_action_just_pressed("pause"):
		if state == "fight":
			state = "pause"
		elif state == "pause":
			state = "fight"
		else:
			state = "title"
		return
	if state == "pause":
		if Input.is_action_just_pressed("accept"):
			state = "fight"
		return
	if state == "dead" or state == "grade":
		if Input.is_action_just_pressed("accept"):
			start_fight() if state == "dead" else _continue()
		elif Input.is_action_just_pressed("swap"):
			start_fight()
		return
	if state == "knockout":
		knockout -= dt
		_update_effects(dt)
		if knockout <= 0.0:
			state = "grade"
		return
	if hit_stop > 0.0:
		hit_stop -= dt
		return
	intro = maxf(0.0, intro - dt)
	elapsed += dt if intro <= 0.0 else 0.0
	flash = maxf(0.0, flash - dt)
	muzzle = maxf(0.0, muzzle - dt)
	shake = move_toward(shake, 0.0, dt * 33)
	_update_player(dt)
	if intro <= 0.0:
		_update_attack(dt)
	_update_shots(dt)
	_update_enemies(dt)
	_update_effects(dt)


func _continue() -> void:
	state = "title"


func _update_player(dt: float) -> void:
	var x := signf(Input.get_axis("left", "right"))
	var y := signf(Input.get_axis("up", "down"))
	var locked := Input.is_action_pressed("lock")
	invulnerable = maxf(0.0, invulnerable - dt)
	parry_window = maxf(0.0, parry_window - dt)
	cooldown -= dt
	if x != 0.0:
		facing = x
	aim = Vector2(x, y).normalized() if x != 0.0 or y != 0.0 else Vector2(facing, 0)
	if Input.is_action_just_pressed("swap"):
		selected = 1 - selected
	if Input.is_action_just_pressed("jump"):
		if not grounded and coyote <= 0.0:
			parry_window = 0.19
		jump_buffer = 0.12
	else:
		jump_buffer -= dt
	coyote = 0.09 if grounded else coyote - dt
	if jump_buffer > 0.0 and coyote > 0.0 and dash <= 0.0:
		motion.y = -565
		grounded = false
		coyote = 0.0
		jump_buffer = 0.0
		burst(position_in_arena, CREAM, 8)
	if Input.is_action_just_released("jump") and motion.y < -190:
		motion.y = -190
	if Input.is_action_just_pressed("dash") and can_dash:
		dash = 0.18
		can_dash = false
		invulnerable = maxf(invulnerable, 0.14)
		burst(position_in_arena - Vector2(0, 26), CREAM, 12)
	if dash > 0.0:
		dash -= dt
		motion = Vector2(facing * 700, 0)
		if grounded and dash <= 0.0:
			can_dash = true
	else:
		motion.x = move_toward(motion.x, 0.0 if locked else 285.0 * x, dt * (4100 if x != 0.0 else 5000))
		motion.y = minf(680.0, motion.y + dt * (1880.0 if motion.y > 0.0 else 1360.0))
	position_in_arena += motion * dt
	position_in_arena.x = clampf(position_in_arena.x, 32.0, 927.0)
	if position_in_arena.y >= GROUND:
		if not grounded:
			burst(position_in_arena, CREAM, 9)
			can_dash = true
		grounded = true
		position_in_arena.y = GROUND
		motion.y = 0
	else:
		grounded = false
	if intro > 0.0:
		return
	if Input.is_action_just_pressed("special") and cards >= 1:
		_fire(loadout[selected], true)
	elif Input.is_action_pressed("shoot") and cooldown <= 0.0:
		_fire(loadout[selected], false)


func _fire(weapon: int, special: bool) -> void:
	var origin := position_in_arena - Vector2(0, 47) + aim * 29
	var full := special and cards >= 5
	if special:
		cards -= 5 if full else 1
	var count := 5 if weapon == 1 else 1
	if special:
		count = [1, 12, 3, 1][weapon]
	if full:
		count = 1
	for i in count:
		var angle := (i - (count - 1) * 0.5) * (0.13 if weapon == 1 else 0.26)
		if special and weapon == 1 and not full:
			angle = TAU * i / count
		var velocity := aim.rotated(angle) * float([710, 550, 400, 460][weapon])
		if weapon == 3:
			velocity.y -= 170
		if full:
			velocity = aim * 600
		var damage := float([3.8, 2.9, 2.6, 8.0][weapon])
		if special:
			damage = float([23, 5, 10, 29][weapon])
		if full:
			damage = 65
		shots.append({"p": origin, "v": velocity, "age": 0.0,
			"life": 0.44 if weapon == 1 and not special else 2.9,
			"damage": damage, "weapon": weapon if not full else 0,
			"radius": 31.0 if full else (13.0 if special else 6.0),
			"bounces": 0, "special": special})
	muzzle = 0.085
	cooldown = [0.125, 0.24, 0.14, 0.29][weapon]
	if special or weapon == 3:
		shake = 7.0 if full else 2.0
	burst(origin, COLORS[weapon], 5 if not special else 12)


func _update_shots(dt: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		shot.age += dt
		if shot.weapon == 2:
			var direction: Vector2 = shot.p.direction_to(BOSS)
			shot.v = shot.v.lerp(direction * 440, minf(1.0, dt * 8))
		elif shot.weapon == 3:
			shot.v.y += 980 * dt
		shot.p += shot.v * dt
		if shot.p.y >= GROUND and shot.weapon == 3 and shot.bounces == 0:
			shot.bounces += 1
			shot.p.y = GROUND - 1
			shot.v.y = -absf(shot.v.y) * 0.69
			burst(shot.p, COLORS[3], 5)
		if shot.p.distance_to(BOSS) < 99.0 + shot.radius:
			shots.remove_at(i)
			damage_boss(shot.damage, shot.p, COLORS[shot.weapon], shot.special)
			if state == "knockout":
				return
		elif shot.age >= shot.life or not Rect2(-60, -65, 1080, 570).has_point(shot.p):
			shots.remove_at(i)


func damage_boss(amount: float, point: Vector2, color: Color, special: bool = false) -> void:
	boss_hp = maxf(0.0, boss_hp - amount)
	if not special:
		cards = minf(5.0, cards + amount * 0.009)
	flash = 0.062
	shake = maxf(shake, 1.8)
	burst(point, color, 4)
	if boss_hp > 0.0:
		return
	tower.clear()
	enemies.clear()
	burst(BOSS, GOLD, 35)
	shake = 12.0
	if phase == PHASES.size() - 1:
		knockout = 2.25
		state = "knockout"
	else:
		phase += 1
		boss_hp = PHASE_HP[phase]
		attack_time = 0.0
		attack_index = 0
		intro = 1.05


func _update_attack(dt: float) -> void:
	attack_time += dt
	match phase:
		0:
			if attack_index < 3:
				if attack_time >= 0.39 + attack_index * 0.28:
					tower.push_back({"tier": attack_index, "pink": attack_index == 1})
					attack_index += 1
			elif not tower.is_empty() and attack_time >= 1.53 + (attack_index - 3) * 0.47:
				var block: Dictionary = tower.pop_back()
				var target_y := [423.0, 365.0, 411.0]
				spawn_enemy(Vector2(672, target_y[block.tier]), Vector2(-405, 0), "block", block.pink, 16)
				attack_index += 1
			elif attack_time >= 3.35:
				attack_time = 0.0
				attack_index = 0
		1:
			if attack_index < 4 and attack_time >= 0.52 + attack_index * 0.50:
				spawn_enemy(Vector2(684, 424), Vector2(-170, 0), "node", false, 17, attack_index % 2)
				attack_index += 1
			elif attack_time >= 3.68:
				attack_time = 0.0
				attack_index = 0
		2:
			if attack_index < 2 and attack_time >= 0.76 + attack_index * 1.09:
				var origin := Vector2(680, 333 + attack_index * 48)
				var target := Vector2(position_in_arena.x, 392)
				spawn_enemy(origin, origin.direction_to(target) * 278, "seed", attack_index == 1, 18, 0)
				attack_index += 1
			elif attack_time >= 3.38:
				attack_time = 0.0
				attack_index = 0


func spawn_enemy(point: Vector2, velocity: Vector2, kind: String, pink: bool, radius: float, stage: int = 0) -> void:
	enemies.append({"p": point, "v": velocity, "kind": kind, "pink": pink,
		"radius": radius, "age": 0.0, "stage": stage, "fired": false})


func _update_enemies(dt: float) -> void:
	var center := position_in_arena - Vector2(0, 39)
	for i in range(enemies.size() - 1, -1, -1):
		var enemy := enemies[i]
		enemy.age += dt
		enemy.p += enemy.v * dt
		if enemy.kind == "seed" and enemy.stage < 2 and enemy.age >= 0.41:
			enemies.remove_at(i)
			for branch in [-1, 1]:
				var velocity: Vector2 = enemy.v.rotated(branch * (0.38 if enemy.stage == 0 else 0.23))
				spawn_enemy(enemy.p, velocity * 1.13, "seed", enemy.pink and branch == 1, enemy.radius * 0.77, enemy.stage + 1)
			burst(enemy.p, GOLD, 6)
			continue
		if enemy.kind == "node" and enemy.age >= 0.90 and not enemy.fired:
			enemy.fired = true
			spawn_enemy(enemy.p - Vector2(12, 38), Vector2(-355, 0), "orb", enemy.stage == 1, 12)
		if not Rect2(-80, -80, 1120, 640).has_point(enemy.p):
			enemies.remove_at(i)
			continue
		var delta: Vector2 = enemy.p - center
		var radius: float = enemy.radius
		if enemy.pink and parry_window > 0.0 and delta.length() < radius + 38.0:
			enemies.remove_at(i)
			parries += 1
			cards = minf(5.0, cards + 1.0)
			motion.y = -480
			can_dash = true
			dash = 0.0
			parry_window = 0.0
			jump_buffer = 0.0
			invulnerable = maxf(0.18, invulnerable)
			hit_stop = 0.05
			burst(enemy.p, PINK, 23)
		elif absf(delta.x) < radius + 14.0 and absf(delta.y) < radius + 26.0 and invulnerable <= 0.0:
			hp -= 1
			invulnerable = 1.20
			motion.y = -235
			shake = 9.0
			burst(center, RED, 18)
			if hp == 0:
				state = "dead"
				return


func burst(point: Vector2, color: Color, count: int) -> void:
	for i in count:
		var velocity := Vector2.from_angle(randf_range(0, TAU)) * randf_range(27, 168)
		effects.append({"p": point, "v": velocity, "life": randf_range(0.13, 0.38),
			"color": color, "r": randf_range(1.5, 5.5)})


func _update_effects(dt: float) -> void:
	for i in range(effects.size() - 1, -1, -1):
		var particle := effects[i]
		particle.p += particle.v * dt
		particle.v.y += 105 * dt
		particle.life -= dt
		if particle.life <= 0.0:
			effects.remove_at(i)


func progress() -> float:
	return (float(phase) + 1.0 - boss_hp / PHASE_HP[phase]) / PHASES.size()


func grade() -> String:
	var score := 94 - (3 - hp) * 12 + mini(3, parries) * 4
	score -= maxi(0, int((elapsed - 34.0) / 2.0))
	return "A" if score >= 90 else ("B" if score >= 80 else ("C" if score >= 70 else ("D" if score >= 60 else "F")))
