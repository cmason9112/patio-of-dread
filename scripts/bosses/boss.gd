class_name Boss
extends RefCounted
## What every zone boss shares. The outing room calls update() each frame,
## hit() when David swings, interact() when he presses E, and asks
## contact_damage() whether he got hurt. A boss talks back through three
## queues the room empties each frame:
##   events     messages to show on screen
##   spawns     pests to add, as {kind, pos}
##   rewind_to  a spot to pull David back to (Be Kind, Rewind), or null
## Bosses never touch the Data or Game autoloads, so the rule tests can build
## them directly from the season data.

var id := ""
var spec: Dictionary
var rng: RandomNumberGenerator
var hp := 8
var max_hp := 8
var phase := 1
var defeated := false
var clock := 0.0
var hit_t := 0.0
var pos := Vector2(1000, 400)     # where the boss stands (the thing to hit)
var events: Array = []
var spawns: Array = []
var rewind_to = null


func _init(boss_id: String, boss_spec: Dictionary, run_rng: RandomNumberGenerator) -> void:
	id = boss_id
	spec = boss_spec
	rng = run_rng
	max_hp = int(spec.hp)
	hp = max_hp
	_setup()


func _setup() -> void:
	pass


# ---------------------------------------------------------------- the room calls these

func update(_delta: float, _player: Vector2, _room: Rect2) -> void:
	pass


## Can a swing hurt the boss right now?
func vulnerable() -> bool:
	return true


## The message shown when a swing lands but the boss can't be hurt yet.
func blocked_note() -> String:
	return "No effect!"


## Damage from David's swing. True if it landed.
func hit(center: Vector2, radius: float) -> bool:
	if defeated or hit_t > 0.0 or pos.distance_to(center) > radius:
		return false
	if not vulnerable():
		events.append(blocked_note())
		hit_t = 0.3
		return false
	_damage()
	return true


func _damage() -> void:
	hp -= 1
	hit_t = 0.4
	if hp <= 0:
		defeated = true
		events.append(spec.win)
	elif hp <= phase3_at() and phase < 3:
		phase = 3
		events.append(spec.phase3)
		_enter_phase(3)
	elif hp <= phase2_at() and phase < 2:
		phase = 2
		events.append(spec.phase2)
		_enter_phase(2)


func phase2_at() -> int:
	return int(max_hp * 0.6)


func phase3_at() -> int:
	return int(max_hp * 0.25)


func _enter_phase(_n: int) -> void:
	pass


## True when something of the boss's hurts David this frame.
func contact_damage(_player: Vector2) -> bool:
	return false


## E near the boss. Returns true if it did something.
func interact(_player: Vector2, _facing: Vector2) -> bool:
	return false


## True if interact() spends a candy (the room pays for it).
func uses_candy() -> bool:
	return false


func interact_hint() -> String:
	return ""


func lock_note() -> String:
	return "%s won't let you past!" % spec.name


## What the outing recap says after a win.
func win_note() -> String:
	return "Beat %s!" % spec.name


func pop_events() -> Array:
	var e := events
	events = []
	return e


func pop_spawns() -> Array:
	var s := spawns
	spawns = []
	return s


# ---------------------------------------------------------------- autotest pilot

## Where the autotest bot should walk.
func auto_target(player: Vector2) -> Vector2:
	return pos + Vector2(-60, 0) if player.distance_to(pos) > 60 else player


## Should the bot press E this frame?
func auto_interact(_player: Vector2) -> bool:
	return false


## Should the bot swing this frame?
func auto_attack(player: Vector2) -> bool:
	return vulnerable() and pos.distance_to(player) < 80.0


# ---------------------------------------------------------------- drawing

## World items for the room's y-sort: [[y, Callable(canvas)]].
func draw_items(_t: float, _player: Vector2) -> Array:
	return []


## Tells and markers drawn over the world (in world space).
func draw_over(_c: CanvasItem, _t: float) -> void:
	pass


func hud_color() -> Color:
	return Color(spec.get("color", "#ff9a3a"))
