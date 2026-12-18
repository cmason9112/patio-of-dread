extends Node
## Player settings: volumes, fullscreen and keyboard bindings, kept in
## user://settings.cfg and applied at start-up.

const PATH := "user://settings.cfg"
const BUSES := ["Master", "Music", "Ambience", "SFX"]
## Actions the player can rebind, in the order the settings screen lists them.
const REMAPPABLE := ["move_up", "move_down", "move_left", "move_right", "attack", "dodge", "interact", "confirm", "cancel", "pause",
	"prev_piece", "next_piece", "next_film"]
const LABELS := {"move_up": "Move up", "move_down": "Move down", "move_left": "Move left", "move_right": "Move right",
	"attack": "Attack", "dodge": "Dodge", "interact": "Interact / talk", "confirm": "Confirm / start", "cancel": "Remove piece", "pause": "Pause",
	"prev_piece": "Previous piece", "next_piece": "Next piece", "next_film": "Pick a film"}

var volume := {"Master": 0.9, "Music": 0.8, "Ambience": 0.7, "SFX": 0.9}
var fullscreen := false
var keys := {}          # action -> physical keycode of its main key, when rebound
var _defaults := {}     # action -> default main key


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in REMAPPABLE:
		_defaults[a] = main_key(a)
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		for b in BUSES:
			volume[b] = float(cfg.get_value("audio", b, volume[b]))
		fullscreen = bool(cfg.get_value("video", "fullscreen", false))
		for a in REMAPPABLE:
			var k := int(cfg.get_value("keys", a, 0))
			if k != 0:
				keys[a] = k
	apply()


func apply() -> void:
	for b in BUSES:
		var i := AudioServer.get_bus_index(b)
		if i >= 0:
			AudioServer.set_bus_volume_db(i, linear_to_db(maxf(float(volume[b]), 0.0001)))
			AudioServer.set_bus_mute(i, float(volume[b]) <= 0.001)
	if not DisplayServer.get_name() == "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	for a in keys:
		_set_main_key(a, int(keys[a]))


func save() -> void:
	var cfg := ConfigFile.new()
	for b in BUSES:
		cfg.set_value("audio", b, volume[b])
	cfg.set_value("video", "fullscreen", fullscreen)
	for a in keys:
		cfg.set_value("keys", a, keys[a])
	cfg.save(PATH)


## The first keyboard key bound to an action (what the settings screen shows).
func main_key(action: String) -> int:
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			return e.physical_keycode
	return 0


func key_name(action: String) -> String:
	var k := main_key(action)
	return OS.get_keycode_string(k) if k != 0 else "-"


func rebind(action: String, keycode: int) -> void:
	keys[action] = keycode
	_set_main_key(action, keycode)
	save()


func reset_keys() -> void:
	for a in _defaults:
		_set_main_key(a, int(_defaults[a]))
	keys.clear()
	save()


func set_volume(bus: String, v: float) -> void:
	volume[bus] = clampf(v, 0.0, 1.0)
	apply()
	save()


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	apply()
	save()


## Swaps the action's main key, keeping its other keys, buttons and sticks.
func _set_main_key(action: String, keycode: int) -> void:
	if not InputMap.has_action(action):
		return
	var rest: Array = []
	var first := true
	for e in InputMap.action_get_events(action):
		if e is InputEventKey and first:
			first = false
			continue
		rest.append(e)
	InputMap.action_erase_events(action)
	var k := InputEventKey.new()
	k.physical_keycode = keycode as Key
	InputMap.action_add_event(action, k)
	for e in rest:
		InputMap.action_add_event(action, e)
