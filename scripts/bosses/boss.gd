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
# Arena hazards: from phase 2 each boss's ground turns against David (sprinklers,
# roots, spilled tape, falling branches). {kind, pos, r, tell, life, hurts, slow, hit}
var hazards: Array = []
var hazard_t := 2.0
var hazard_said := false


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


# ---------------------------------------------------------------- arena hazards

## The room calls this every frame of the fight, after update().
func update_hazards(delta: float, player: Vector2, room: Rect2) -> void:
	for h in hazards:
		if h.tell > 0.0:
			h.tell -= delta
		else:
			h.life -= delta
	hazards = hazards.filter(func(h): return h.life > 0.0)
	if defeated or phase < 2:
		return
	hazard_t -= delta
	if hazard_t <= 0.0:
		hazard_t = hazard_every()
		var h := _new_hazard(player, room)
		if not h.is_empty():
			h.pos = Vector2(clampf(h.pos.x, room.position.x + 20.0, room.end.x - 20.0), clampf(h.pos.y, room.position.y + 20.0, room.end.y - 10.0))
			hazards.append(h)
			if not hazard_said:
				hazard_said = true
				events.append(hazard_note())


## Seconds between hazards: quicker once the boss is nearly beaten.
func hazard_every() -> float:
	return 3.2 if phase >= 3 else 4.8


## A new hazard near David, or {} for none. Bosses override this.
func _new_hazard(_player: Vector2, _room: Rect2) -> Dictionary:
	return {}


static func hazard(kind: String, at: Vector2, r: float, tell: float, life: float, hurts: bool, slow: float = 1.0) -> Dictionary:
	return {"kind": kind, "pos": at, "r": r, "tell": tell, "life": life, "hurts": hurts, "slow": slow, "hit": false}


func hazard_note() -> String:
	return "Watch your step!"


## True once when a live hazard that hurts catches David.
func hazard_damage(player: Vector2) -> bool:
	for h in hazards:
		if h.tell <= 0.0 and h.hurts and not h.hit and h.pos.distance_to(player + Vector2(0, 20)) < h.r:
			h.hit = true
			return true
	return false


## David's speed multiplier: slowed while he wades through a live hazard.
func hazard_slow(player: Vector2) -> float:
	var k := 1.0
	for h in hazards:
		if h.tell <= 0.0 and h.pos.distance_to(player + Vector2(0, 20)) < h.r:
			k = minf(k, float(h.slow))
	return k


## The bot steps away from a hazard that's about to go off under it.
func hazard_dodge(player: Vector2) -> Vector2:
	for h in hazards:
		if h.hurts and h.pos.distance_to(player + Vector2(0, 20)) < h.r + 30.0:
			var away: Vector2 = player + Vector2(0, 20) - h.pos
			return player + (away.normalized() if away.length() > 1.0 else Vector2.UP) * (h.r + 60.0)
	return Vector2.INF


func draw_hazards(c: CanvasItem, t: float) -> void:
	for h in hazards:
		var p: Vector2 = h.pos
		var r: float = h.r
		var col := hazard_color(h.kind)
		if h.tell > 0.0:
			# the tell: a ring on the ground that tightens as it's about to go off
			c.draw_set_transform(p, 0.0, Vector2(1.0, 0.45))
			c.draw_circle(Vector2.ZERO, r, Color(col, 0.12 + 0.1 * sin(t * 18.0)))
			c.draw_arc(Vector2.ZERO, r * (0.6 + 0.4 * clampf(h.tell, 0.0, 1.0)), 0.0, TAU, 32, Color(col, 0.85), 3.0)
			c.draw_set_transform(Vector2.ZERO)
			continue
		_draw_hazard(c, h, t, col)


func hazard_color(_kind: String) -> Color:
	return Color("#ffd27a")


## How a live hazard looks. The default is a splash of the hazard's colour.
func _draw_hazard(c: CanvasItem, h: Dictionary, t: float, col: Color) -> void:
	var p: Vector2 = h.pos
	var r: float = h.r
	match str(h.kind):
		"spray":
			c.draw_set_transform(p, 0.0, Vector2(1.0, 0.45))
			c.draw_circle(Vector2.ZERO, r, Color(0.35, 0.55, 0.8, 0.25))
			c.draw_set_transform(Vector2.ZERO)
			c.draw_rect(Rect2(p + Vector2(-5, -14), Vector2(10, 14)), Color("#2d3a2a"))
			for k in 14:
				var a := t * 5.0 + k * TAU / 14.0
				var d := fmod(t * 140.0 + k * 23.0, r)
				var drop := p + Vector2(cos(a) * d, sin(a) * d * 0.45 - 30.0 * sin(d / r * PI))
				c.draw_circle(drop, 3.0, Color(0.75, 0.9, 1.0, 0.85))
		"roots":
			for k in 7:
				var a := k * TAU / 7.0 + 0.4
				var tip := p + Vector2(cos(a) * r * 0.8, sin(a) * r * 0.35 - 30.0)
				c.draw_line(p + Vector2(cos(a) * 8.0, 0), tip, Color("#3c5a22"), 7.0)
				c.draw_line(p + Vector2(cos(a) * 8.0, 0), tip, Color("#6d9a3a"), 3.0)
				c.draw_circle(tip, 4.0, Color("#e0802a"))
		"tape":
			for k in 5:
				var pts := PackedVector2Array()
				for i in 12:
					var u := float(i) / 11.0
					pts.append(p + Vector2((u - 0.5) * r * 1.8, sin(u * 9.0 + k * 1.7 + t * 0.6) * r * 0.22 + (k - 2) * 6.0))
				c.draw_polyline(pts, Color(0.12, 0.08, 0.06, 0.9), 3.0)
				c.draw_polyline(pts, Color(0.55, 0.38, 0.22, 0.6), 1.0)
		"branch":
			c.draw_set_transform(p, -0.25, Vector2.ONE)
			c.draw_rect(Rect2(Vector2(-r, -9), Vector2(r * 2.0, 18)), Color("#4a3020"))
			c.draw_rect(Rect2(Vector2(-r, -9), Vector2(r * 2.0, 6)), Color("#6b4a32"))
			c.draw_line(Vector2(-r * 0.3, 0), Vector2(-r * 0.6, -26), Color("#4a3020"), 6.0)
			c.draw_line(Vector2(r * 0.4, 0), Vector2(r * 0.7, -22), Color("#4a3020"), 5.0)
			c.draw_set_transform(Vector2.ZERO)
		_:
			c.draw_circle(p, r, Color(col, 0.4))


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
