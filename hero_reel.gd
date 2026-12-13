extends RefCounted

const HERO := {"name": "Sipu", "manifest": "res://assets/art/hero/manifest.json"}
const ART_SCALE := 0.5

var clips: Dictionary = {}
var body := Rect2(-12.5, -66.5, 25, 66.5)
var ball_body := Rect2()
var sprite_scale := ART_SCALE
var _folder := ""
var _trim := {}
var _pending := {}


func _init(manifest: String = HERO.manifest, phase: String = "", defer_frames: bool = false,
		priority: Array = []) -> void:
	var data := read_manifest(manifest)
	if not phase.is_empty():
		data = data.get("phases", {}).get(phase, {})
	var box: Dictionary = data.get("suggested_hitbox", {})
	if not box.is_empty():
		body = Rect2(box.x, box.y, box.width, box.height)
		body = Rect2(body.position * ART_SCALE, body.size * ART_SCALE)
	_folder = manifest.get_base_dir()
	_trim = read_manifest(_folder.path_join("trim.json"))
	var default_pivot := _vec(data.get("pivot", [128, 204]))
	var animations: Dictionary = data.get("animations", {})
	var keys := priority.duplicate()
	for key in animations:
		if key not in keys:
			keys.append(key)
	for key in keys:
		if not animations.has(key):
			continue
		var clip: Dictionary = data.animations[key]
		if key == "jump_ball" and clip.has("suggested_hitbox"):
			var hitbox: Dictionary = clip.suggested_hitbox
			ball_body = Rect2(Vector2(hitbox.x, hitbox.y) * ART_SCALE,
				Vector2(hitbox.width, hitbox.height) * ART_SCALE)
		var pivot := _vec(clip.get("pivot", [default_pivot.x, default_pivot.y]))
		var sequence := {"frames": [] as Array[Dictionary], "duration": 0.0,
			"loop": clip.get("loop", false), "ends": PackedFloat64Array()}
		clips[key] = sequence
		var fps := float(clip.get("fps", data.get("fps", 24)))
		var jobs: Array[Dictionary] = []
		for entry in clip.frames:
			sequence.duration += float(entry.get("hold", 1)) / fps
			sequence.ends.append(sequence.duration)
			jobs.append({"entry": entry, "pivot": pivot, "end": sequence.duration})
		jobs.reverse()
		_pending[key] = jobs
	if not defer_frames:
		load_frames()


func load_frames(budget_usec: int = -1, only: Array = []) -> bool:
	if _pending.is_empty():
		return true
	var start := Time.get_ticks_usec()
	for key in (_pending.keys() if only.is_empty() else only):
		if not _pending.has(key):
			continue
		var jobs: Array = _pending[key]
		while not jobs.is_empty():
			if budget_usec >= 0 and Time.get_ticks_usec() - start >= budget_usec:
				return false
			_load_frame(clips[key], jobs.pop_back())
		_pending.erase(key)
		if clips[key].frames.is_empty():
			clips.erase(key)
	if _pending.is_empty():
		_trim.clear()
	return true


func _load_frame(clip: Dictionary, job: Dictionary) -> void:
	var entry: Dictionary = job.entry
	var filename := _folder.path_join(entry.file)
	if not ResourceLoader.exists(filename, "Texture2D"):
		return
	var texture: Texture2D = load(filename)
	var crop: Array = _trim.get(entry.file, [])
	if not crop.is_empty() and texture.get_size() == Vector2(crop[2], crop[3]):
		var padded := AtlasTexture.new()
		padded.atlas = texture
		padded.region = Rect2(0, 0, crop[2], crop[3])
		padded.margin = Rect2(crop[0], crop[1], crop[4] - crop[2], crop[5] - crop[3])
		texture = padded
	clip.frames.append({"texture": texture, "pivot": job.pivot, "end": job.end,
		"muzzle": _vec(entry.muzzle) if entry.has("muzzle") else Vector2.INF})


func retain_clips(names: Array) -> void:
	for key in clips.keys():
		if key not in names:
			clips.erase(key)
			_pending.erase(key)


func clips_ready(names: Array) -> bool:
	for key in names:
		if _pending.has(key):
			return false
	return true


static func read_manifest(path: String) -> Dictionary:
	if FileAccess.file_exists(path):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary:
			return data
	return {}


func frame(name: String, age: float, index: int = -1) -> Dictionary:
	if _pending.has(name):
		load_frames(-1, [name])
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
