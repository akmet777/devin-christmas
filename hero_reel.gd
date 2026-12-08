extends RefCounted

const HERO := {"name": "Sipu", "manifest": "res://assets/art/hero/manifest.json"}
const ART_SCALE := 0.5

var clips: Dictionary = {}
var body := Rect2(-12.5, -66.5, 25, 66.5)
var ball_body := Rect2()
var sprite_scale := ART_SCALE


func _init(manifest: String = HERO.manifest, phase: String = "") -> void:
	var data := read_manifest(manifest)
	if not phase.is_empty():
		data = data.get("phases", {}).get(phase, {})
	var box: Dictionary = data.get("suggested_hitbox", {})
	if not box.is_empty():
		body = Rect2(box.x, box.y, box.width, box.height)
		body = Rect2(body.position * ART_SCALE, body.size * ART_SCALE)
	var folder := manifest.get_base_dir()
	var default_pivot := _vec(data.get("pivot", [128, 204]))
	for key in data.get("animations", {}):
		var clip: Dictionary = data.animations[key]
		if key == "jump_ball" and clip.has("suggested_hitbox"):
			var hitbox: Dictionary = clip.suggested_hitbox
			ball_body = Rect2(Vector2(hitbox.x, hitbox.y) * ART_SCALE,
				Vector2(hitbox.width, hitbox.height) * ART_SCALE)
		var pivot := _vec(clip.get("pivot", [default_pivot.x, default_pivot.y]))
		var frames: Array[Dictionary] = []
		var duration := 0.0
		for entry in clip.frames:
			var filename: String = folder.path_join(entry.file)
			if not ResourceLoader.exists(filename, "Texture2D"):
				continue
			var texture: Texture2D = load(filename)
			var hold := float(entry.get("hold", 1)) / float(clip.get("fps", data.get("fps", 24)))
			duration += hold
			frames.append({"texture": texture, "pivot": pivot, "end": duration,
				"muzzle": _vec(entry.muzzle) if entry.has("muzzle") else Vector2.INF})
		if not frames.is_empty():
			clips[key] = {"frames": frames, "duration": duration, "loop": clip.get("loop", false)}


static func read_manifest(path: String) -> Dictionary:
	if FileAccess.file_exists(path):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary:
			return data
	return {}


func frame(name: String, age: float, index: int = -1) -> Dictionary:
	if not clips.has(name):
		return {}
	var clip: Dictionary = clips[name]
	if index >= 0:
		return clip.frames[mini(index, clip.frames.size() - 1)]
	var t := fposmod(age, clip.duration) if clip.loop else maxf(0, age)
	for pose in clip.frames:
		if t < pose.end:
			return pose
	return clip.frames.back()


func shot_name(aim: Vector2, running: bool) -> String:
	if aim.y > 0.5:
		if absf(aim.x) < 0.1 and clips.has("shoot_down"):
			return "shoot_down"
		if clips.has("shoot_diagonal_down"):
			return "shoot_diagonal_down"
	if aim.y < -0.5 and absf(aim.x) < 0.1:
		return "shoot_up"
	if aim.y < -0.5:
		return "run_shoot_diagonal_up" if running else "shoot_diagonal_up"
	return "run_shoot_straight" if running else "shoot_straight"


func _vec(a: Array) -> Vector2:
	return Vector2(a[0], a[1])
