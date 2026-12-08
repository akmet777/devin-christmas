extends Node

const RATE := 22050
const CUES := {
	"pen": [0.074, 660.0, 390.0, 0.05, 0.27, 0.33],
	"paper": [0.112, 330.0, 143.0, 0.66, 0.16, 0.58],
	"marker": [0.136, 450.0, 790.0, 0.03, 0.28, 0.38],
	"eraser": [0.15, 175.0, 75.0, 0.25, 0.35, 0.62],
	"ex": [0.30, 220.0, 660.0, 0.05, 0.48, 0.70],
	"jump": [0.097, 245.0, 500.0, 0.05, 0.28, 0.41],
	"land": [0.055, 106.0, 61.0, 0.67, 0.02, 0.36],
	"dash": [0.145, 480.0, 118.0, 0.47, 0.24, 0.52],
	"parry": [0.26, 660.0, 1190.0, 0.02, 0.41, 0.71],
	"hurt": [0.22, 253.0, 63.0, 0.31, 0.38, 0.73],
	"tick": [0.095, 180.0, 108.0, 0.32, 0.24, 0.34],
	"spawn": [0.13, 200.0, 91.0, 0.14, 0.40, 0.48],
	"split": [0.13, 416.0, 240.0, 0.22, 0.18, 0.48],
	"swap": [0.082, 392.0, 812.0, 0.0, 0.28, 0.30],
	"contact": [0.056, 260.0, 148.0, 0.17, 0.24, 0.29],
	"heavy_contact": [0.18, 180.0, 82.0, 0.34, 0.40, 0.60],
	"skid": [0.10, 110.0, 43.0, 0.76, 0.07, 0.38],
	"charge": [0.23, 412.0, 587.0, 0.0, 0.14, 0.40],
	"need_card": [0.14, 213.0, 106.0, 0.24, 0.20, 0.40],
	"super_charge": [0.26, 175.0, 880.0, 0.09, 0.46, 0.57],
	"super": [0.34, 565.0, 83.0, 0.27, 0.36, 0.81],
	"page_tap": [0.078, 510.0, 210.0, 0.66, 0.06, 0.26],
	"page_land": [0.13, 175.0, 84.0, 0.54, 0.07, 0.34],
	"page_turn": [0.40, 630.0, 144.0, 0.81, 0.04, 0.35],
}

var players: Dictionary = {}
var muted := false
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.seed = 9081
	for cue in CUES:
		var spec: Array = CUES[cue]
		_add_cue(cue, _tone(spec))
	_add_cue("start", _sequence([440.0, 587.33, 880.0], 0.12))
	_add_cue("phase", _sequence([329.63, 493.88, 659.25], 0.12))
	_add_cue("win", _sequence([523.25, 659.25, 783.99, 1046.50], 0.16))
	_add_cue("dead", _sequence([311.13, 261.63, 155.56], 0.17))
	_add_cue("title_sting", _sequence([392.0, 523.25, 659.25, 783.99], 0.11))


func play_cue(cue: String) -> void:
	if not muted:
		players[cue].play()


func toggle_mute() -> void:
	muted = not muted
	if muted:
		for player in players.values():
			player.stop()


func _add_cue(key: String, data: PackedByteArray) -> void:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.max_polyphony = 2
	add_child(player)
	players[key] = player


func _tone(spec: Array) -> PackedByteArray:
	var data := PackedByteArray()
	var samples := int(spec[0] * RATE)
	data.resize(samples * 2)
	var angle := 0.0
	for i in samples:
		var t := float(i) / samples
		var frequency := lerpf(spec[1], spec[2], t)
		var level: float = minf(1, t * 42) * pow(1.0 - t, 1.8) * spec[5]
		var square := 1.0 if sin(angle) > 0.0 else -1.0
		var wave: float = sin(angle) * (1.0 - spec[4]) + square * spec[4]
		wave = lerpf(wave, rng.randf_range(-1, 1), spec[3])
		data.encode_s16(i * 2, roundi(wave * level * 13000))
		angle += TAU * frequency / RATE
	return data


func _sequence(notes: Array, duration: float) -> PackedByteArray:
	var data := PackedByteArray()
	for note in notes:
		data.append_array(_tone([duration, note, note, 0.0, 0.25, 0.66]))
	return data
