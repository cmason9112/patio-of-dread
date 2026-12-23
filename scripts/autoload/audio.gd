extends Node
## Music, ambience and sound effects. Music and ambience each run on a pair of
## players so a change of phase crossfades instead of cutting.

const FADE := 1.6
const SILENT := -60.0
const AMB_DB := -16.0

var spec: Dictionary = {}
var _music: Array = []      # two AudioStreamPlayers, crossfaded
var _mi := 0
var _amb: Array = []
var _ai := 0
var _loops: Dictionary = {}  # name -> AudioStreamPlayer for steady loops (fire, chatter)
var _pool: Array = []
var _cache: Dictionary = {}
var music_now := ""
var amb_now := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	spec = _read("res://data/audio.json")
	for bus in ["Music", "Ambience", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in 2:
		_music.append(_player("Music"))
		_amb.append(_player("Ambience"))
	for i in 12:
		_pool.append(_player("SFX"))


func _exit_tree() -> void:
	for p in get_children():
		if p is AudioStreamPlayer:
			p.stop()
			p.stream = null
	_cache.clear()


func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	p.volume_db = SILENT
	add_child(p)
	return p


func _read(path: String) -> Dictionary:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if typeof(parsed) == TYPE_DICTIONARY else {}


func stream(path: String) -> AudioStream:
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]


## The music, ambience and level a phase asks for in data/audio.json.
func phase(name: String) -> void:
	var p: Dictionary = spec.get("phases", {}).get(name, {})
	if p.is_empty():
		return
	music(str(p.get("music", "")), float(p.get("db", -10)))
	if p.has("ambience"):
		ambience(str(p.ambience))
	if name != "night":
		stop_loops()


func zone(zone_id: String) -> void:
	ambience(str(spec.get("zone_ambience", {}).get(zone_id, "")))


func boss(boss_id: String) -> void:
	var track := str(spec.get("boss_music", {}).get(boss_id, ""))
	var p: Dictionary = spec.get("phases", {}).get("boss", {})
	music(track if track != "" else str(p.get("music", "")), float(p.get("db", -8)))


## The ending's own stinger, played once.
func ending(which: String) -> void:
	var p: Dictionary = spec.get("phases", {}).get("ending", {})
	music(str(spec.get("ending_music", {}).get(which, "")), float(p.get("db", -6)))


## Crossfades to a music track. A missing track keeps what's playing; the same
## track only eases to the new level.
func music(track: String, db: float = -10.0) -> void:
	_cross(_music, "_mi", "music_now", "res://assets/audio/music/%s.ogg", track, db)


func ambience(name: String, db: float = AMB_DB) -> void:
	if name == "":
		_fade(_amb[_ai], SILENT, true)
		amb_now = ""
		return
	_cross(_amb, "_ai", "amb_now", "res://assets/audio/loops/%s.ogg", name, db)


func _cross(pair: Array, idx: String, now: String, fmt: String, name: String, db: float) -> void:
	if name == "":
		return
	var cur: AudioStreamPlayer = pair[get(idx)]
	if name == get(now):
		_fade(cur, db, false)
		return
	var s := stream(fmt % name)
	if s == null:
		return
	if s is AudioStreamOggVorbis:
		s.loop = not name.begins_with("ending_")   # the ending stingers play once
	_fade(cur, SILENT, true)
	set(idx, 1 - int(get(idx)))
	var nxt: AudioStreamPlayer = pair[get(idx)]
	nxt.stream = s
	nxt.volume_db = SILENT
	nxt.play()
	_fade(nxt, db, false)
	set(now, name)


func _fade(p: AudioStreamPlayer, db: float, stop_after: bool) -> void:
	if p.has_meta("tw"):
		var old: Tween = p.get_meta("tw")
		if old and old.is_valid():
			old.kill()
	var tw := create_tween()
	p.set_meta("tw", tw)
	tw.set_ignore_time_scale(true)
	# fade in loudness-space so it sounds even
	tw.tween_method(func(v: float): p.volume_db = linear_to_db(maxf(v, 0.0001)), db_to_linear(p.volume_db), db_to_linear(db), FADE)
	if stop_after:
		tw.tween_callback(p.stop)


## A steady loop (the fire, the pre-show chatter) at a level; SILENT stops it.
func loop(name: String, db: float) -> void:
	var p: AudioStreamPlayer = _loops.get(name)
	if p == null:
		if db <= SILENT:
			return
		var s := stream("res://assets/audio/loops/%s.ogg" % name)
		if s == null:
			return
		if s is AudioStreamOggVorbis:
			s.loop = true
		p = _player("Ambience")
		p.stream = s
		p.play()
		_loops[name] = p
	p.volume_db = move_toward(p.volume_db, db, 1.5) if p.playing else db
	if db <= SILENT:
		p.stop()
		_loops.erase(name)
		p.queue_free()


func stop_loops() -> void:
	for name in _loops.keys():
		_fade(_loops[name], SILENT, true)
	_loops.clear()


## One-shot sound effect, with a little pitch wobble so repeats don't drone.
func sfx(name: String, db: float = -6.0, wobble: float = 0.08) -> void:
	var s := stream("res://assets/audio/sfx/%s.ogg" % name)
	if s == null:
		return
	var p: AudioStreamPlayer = _pool[0]
	for q in _pool:
		if not q.playing:
			p = q
			break
	_pool.erase(p)
	_pool.append(p)
	p.stream = s
	p.volume_db = db
	p.pitch_scale = 1.0 + randf_range(-wobble, wobble)
	p.play()
