extends Node

const BUSES := [&"Music", &"SFX"]
const CUES := {
	"pen": -12.0, "paper": -11.0, "marker": -12.0, "eraser": -10.0,
	"ex": -5.0, "jump": -12.0, "land": -15.0, "dash": -9.0,
	"parry": -5.0, "parry_pop": -10.0, "hurt": -4.0, "tick": -15.0,
	"spawn": -13.0, "split": -11.0, "swap": -11.0, "contact": -13.0,
	"heavy_contact": -6.0, "skid": -14.0, "stack_tell": -6.0, "queue_tell": -6.0,
	"tree_tell": -6.0, "need_card": -7.0, "super_charge": -4.0,
	"super": -4.0, "super_hit": -4.0, "page_tap": -12.0, "page_land": -8.0,
	"page_turn": -8.0, "menu_move": -11.0, "menu_back": -9.0, "card": -9.0,
	"start": -9.0, "phase": -8.0, "timeout": -7.0, "title_sting": -10.0,
}
const TRACKS := ["menu", "stack", "queue", "tree", "victory", "defeat"]
const RAPID := ["pen", "paper", "marker", "eraser", "contact", "land", "tick"]
const ACCENTS := ["parry", "hurt", "super_charge", "super", "super_hit", "timeout"]
const MUSIC_LEVEL := -5.0
const SETTINGS_GROUP := "audio"

var players: Dictionary = {}
var gain := [0.68, 0.8]
var settings_path := "user://settings.cfg"
var muted := false
var last_cue: Dictionary = {}
var tracks: Dictionary = {}
var decks: Array[AudioStreamPlayer] = []
var deck := 0
var track := ""
var fade := 1.0
var duck := 0.0
var rng := RandomNumberGenerator.new()
var playback_enabled := DisplayServer.get_name() != "headless"


func _ready() -> void:
	load_volume()
	for i in BUSES.size():
		if AudioServer.get_bus_index(BUSES[i]) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, BUSES[i])
		_apply_volume(i)
	for cue in CUES:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/sfx/%s.wav" % cue)
		player.bus = BUSES[1]
		player.volume_db = CUES[cue]
		player.max_polyphony = 1 if cue in RAPID else 2
		add_child(player)
		players[cue] = player
	for name in TRACKS:
		var stream: AudioStreamOggVorbis = load("res://assets/audio/music/%s.ogg" % name)
		stream.loop = name not in ["victory", "defeat"]
		tracks[name] = stream
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = BUSES[0]
		add_child(player)
		decks.append(player)


func music_for_state(state: String, phase: int) -> void:
	var next := "menu"
	match state:
		"fight", "pause", "quit_confirm", "boss_knockout":
			next = TRACKS[phase + 1]
		"victory", "grade":
			next = "victory"
		"timeout", "dying", "dead":
			next = "defeat"
	if next == track:
		return
	track = next
	if not playback_enabled:
		return
	var first := not decks[deck].playing
	deck = 1 - deck
	decks[deck].stream = tracks[next]
	fade = 1.0 if first else 0.0
	decks[deck].volume_db = MUSIC_LEVEL if first else -60.0
	decks[deck].play()


func _process(dt: float) -> void:
	fade = minf(1.0, fade + dt / 0.48)
	duck = move_toward(duck, 0.0, dt * 1.8)
	var level := MUSIC_LEVEL - 9.0 * duck
	decks[deck].volume_db = level + linear_to_db(maxf(0.001, sqrt(fade)))
	var other := decks[1 - deck]
	if other.playing:
		if fade == 1.0:
			other.stop()
		else:
			other.volume_db = level + linear_to_db(maxf(0.001, sqrt(1.0 - fade)))


func _exit_tree() -> void:
	for player in decks:
		player.stop()
	for player in players.values():
		player.stop()


func play_cue(cue: String) -> void:
	if not playback_enabled or muted or not players.has(cue):
		return
	var now := Time.get_ticks_msec()
	var cooldown := 210 if cue == "pen" else (85 if cue in RAPID else 45)
	if now - int(last_cue.get(cue, -1000)) < cooldown:
		return
	last_cue[cue] = now
	var player: AudioStreamPlayer = players[cue]
	player.pitch_scale = rng.randf_range(0.95, 1.05)
	if cue in ACCENTS:
		duck = 1.0
	player.play()


func set_volume(index: int, value: float) -> void:
	var level := clampf(value, 0.0, 1.0)
	if is_equal_approx(gain[index], level):
		return
	gain[index] = level
	_apply_volume(index)
	var settings := ConfigFile.new()
	settings.load(settings_path)
	settings.set_value(SETTINGS_GROUP, str(BUSES[index]), level)
	settings.save(settings_path)


func load_volume() -> void:
	var settings := ConfigFile.new()
	if settings.load(settings_path) != OK:
		return
	for i in BUSES.size():
		var level: Variant = settings.get_value(SETTINGS_GROUP, str(BUSES[i]), gain[i])
		if (level is float or level is int) and is_finite(float(level)):
			gain[i] = clampf(float(level), 0.0, 1.0)


func _apply_volume(index: int) -> void:
	var bus := AudioServer.get_bus_index(BUSES[index])
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(0.001, gain[index])))
	AudioServer.set_bus_mute(bus, muted or gain[index] <= 0.0)


func toggle_mute() -> void:
	muted = not muted
	for index in BUSES.size():
		_apply_volume(index)
