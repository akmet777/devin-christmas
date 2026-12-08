extends SceneTree

const SCENE := preload("res://main.tscn")

var failures := 0
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var game := SCENE.instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.audio.toggle_mute()

	for key in game.studio.BOSS_KEYS:
		var clips: RefCounted = game.studio.boss_reels[key]
		_expect(not clips.frame("idle", 0.0).is_empty() and not clips.frame("boss_knockout", 0.25).is_empty(),
			"%s manifest supplies idle and boss defeat poses" % key)
	_expect(game.studio.fx.enemy_parry_box.parryable and not game.studio.fx.enemy_red_block.parryable,
		"FX manifest keeps parryable art separate from damage-only art")

	game.cycle_weapon(0, 1)
	_expect(game.loadout == [2, 1], "loadout skips the other equipped weapon")
	game.start_fight()
	_expect(is_equal_approx(game.GROUND + game.studio.arena_floor_shift, 505.0), "painted arena foot line aligns to y=1010")
	game.position_in_arena.x = game.ARENA_END
	game.studio.update_view()
	var layers: Array[Dictionary] = game.studio.arena_layers
	_expect(layers[2].node.position.x < layers[1].node.position.x and layers[1].node.position.x < layers[0].node.position.x,
		"foreground pans faster than hall and distant campus")
	game.position_in_arena.x = 150.0
	game.intro = 0.0
	_advance_attack(game, 2.5)
	_expect(game.enemies.map(func(e: Dictionary) -> int: return e.stage) == [2, 1, 0], "Stack pops in LIFO order")
	_expect(game.enemies.size() == 3 and game.enemies[1].pink, "Stack's middle pop is parryable")

	game.damage_boss(game.boss_hp, game.BOSS, game.GOLD, true)
	_expect(game.phase == 1 and game.enemies.is_empty(), "first clear advances to an empty Queue arena")
	game.intro = 0.0
	_advance_attack(game, 4.2)
	_expect(game.enemies.map(func(e: Dictionary) -> int: return e.stage) == [0, 1, 2, 3], "Queue enters in FIFO order")

	game.damage_boss(game.boss_hp, game.BOSS, game.GOLD, true)
	_expect(game.phase == 2, "second clear advances to Binary Tree")
	game.intro = 0.0
	game.spawn_enemy(Vector2(540, 200), Vector2.LEFT * 100, "seed", false, 16)
	game._update_enemies(0.53)
	_expect(game.enemies.size() == 2, "seed branches into two")
	game._update_enemies(0.53)
	_expect(game.enemies.size() == 4, "child seeds branch into four")
	game._update_enemies(0.53)
	_expect(game.enemies.size() == 4, "four leaves do not branch again")

	game.spawn_enemy(game.position_in_arena - Vector2(0, 39), Vector2.ZERO, "orb", true, 10)
	game.parry_window = 0.15
	game._update_enemies(0.016)
	_expect(game.parries == 1 and game.cards == 1.0 and game.hit_stop == 0.05, "parry grants a card, bounce, and 50 ms stop")
	game.damage_boss(game.boss_hp, game.BOSS, game.GOLD)
	_expect(game.state == "victory" and is_equal_approx(game.progress(), 1.0), "final hit clears the exam")
	game._physics_process(2.3)
	_expect(game.state == "grade" and game.grade() == "A", "knockout leads to grade")
	game.start_fight()
	_expect(game.phase == 0 and game.hp == 3 and game.cards == 0.0, "retry resets combat state")
	if failures == 0:
		print("Level 1-1: %d checks passed" % checks)
	game.free()
	quit(1 if failures else 0)


func _advance_attack(game: Node, seconds: float) -> void:
	for i in roundi(seconds * 60):
		game._update_attack(1.0 / 60)


func _expect(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)
