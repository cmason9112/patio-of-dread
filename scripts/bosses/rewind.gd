class_name BossRewind
extends Boss
## The Old Town boss. Be Kind, Rewind is a haunted tape rewinder the size of a
## fridge. It locks its eyes on David, then fires a tracking beam: get caught
## and he is rewound three seconds, back to where he stood, and takes a hit.
## Firing overheats it, and only an overheated machine can be damaged.
##   Phase 1: one beam.
##   Phase 2 (hp <= 6): VHS bats flap out of the tape slot.
##   Phase 3 (hp <= 2): two beams in a V.

const TELL := 1.1
const FIRE := 0.3
const OVERHEAT := 2.6
const HISTORY := 3.0
const BEAM_W := 34.0

var state := "idle"     # idle, tell, fire, hot
var state_t := 2.0
var aim := Vector2.LEFT
var history: Array = []  # [{t, pos}] David's recent spots
var zapped := false
var bat_t := 6.0
var bats_out := 0
var drift := 0.0


func _setup() -> void:
	pos = Vector2(1040, 380)


func update(delta: float, player: Vector2, room: Rect2) -> void:
	zapped = false
	if defeated:
		return
	clock += delta
	hit_t -= delta
	history.append({"t": clock, "pos": player})
	while history.size() > 1 and clock - float(history[0].t) > HISTORY:
		history.pop_front()
	if state in ["idle", "hot"]:
		drift += delta
		var want_y := room.get_center().y + sin(drift * 0.7) * room.size.y * 0.28
		pos.y = move_toward(pos.y, want_y, 50.0 * delta)
	state_t -= delta
	match state:
		"idle":
			if state_t <= 0.0:
				state = "tell"
				state_t = TELL
				events.append("The rewinder's eyes lock on!")
		"tell":
			# it tracks David until the last moment
			if state_t > 0.3:
				aim = (player - _eye()).normalized()
			if state_t <= 0.0:
				state = "fire"
				state_t = FIRE
		"fire":
			if _in_beam(player):
				zapped = true
				rewind_to = history[0].pos
				events.append("REWOUND! Be kind...")
				state_t = 0.0
			if state_t <= 0.0:
				state = "hot"
				state_t = OVERHEAT
				events.append("It's overheating! Hit it now!")
		"hot":
			if state_t <= 0.0:
				state = "idle"
				state_t = 2.4 if phase == 1 else 1.8
	if phase >= 2:
		bat_t -= delta
		if bat_t <= 0.0 and bats_out < 6:
			bat_t = 7.0
			bats_out += 2
			spawns.append({"kind": "vhs_bat", "pos": pos + Vector2(-60, -50)})
			spawns.append({"kind": "vhs_bat", "pos": pos + Vector2(-60, 50)})


func _eye() -> Vector2:
	return pos + Vector2(0, -70)


func beams() -> Array:
	if phase >= 3:
		return [aim.rotated(-0.22), aim.rotated(0.22)]
	return [aim]


func _in_beam(p: Vector2) -> bool:
	for d in beams():
		var rel: Vector2 = (p + Vector2(0, -30)) - _eye()
		var along: float = rel.dot(d)
		if along > 0.0 and absf(rel.cross(d)) < BEAM_W:
			return true
	return false


func vulnerable() -> bool:
	return state == "hot"


func blocked_note() -> String:
	return "*clang* Wait until it overheats!"


func contact_damage(_player: Vector2) -> bool:
	return zapped


func lock_note() -> String:
	return "Be Kind, Rewind blocks the alley home!"


func win_note() -> String:
	return "Ejected Be Kind, Rewind! The tape slot coughs up a film."


# ---------------------------------------------------------------- autotest pilot

func auto_target(player: Vector2) -> Vector2:
	if state == "hot":
		return pos + Vector2(-60, 0)
	if state in ["tell", "fire"]:
		var side := aim.orthogonal()
		if side.y * (player.y - pos.y) < 0.0:
			side = -side
		var out: Vector2 = player + side * 150.0
		if out.y < 120.0 or out.y > 680.0:
			out = player - side * 150.0
		return out
	return pos + Vector2(-220, 0)


func auto_attack(player: Vector2) -> bool:
	return state == "hot" and pos.distance_to(player) < 80.0


# ---------------------------------------------------------------- drawing

func draw_items(t: float, _player: Vector2) -> Array:
	return [[pos.y, _draw_body.bind(t)]]


func _draw_body(c: CanvasItem, t: float) -> void:
	var shake := Vector2(sin(t * 40.0) * 3.0, 0) if state == "tell" else Vector2.ZERO
	var tint := Color.WHITE
	if hit_t > 0.0:
		tint = Color(1, 0.5, 0.5)
	elif state == "hot":
		tint = Color(1, 0.75 + 0.15 * sin(t * 10.0), 0.6)
	Art.shadow(c, pos + Vector2(0, 26), 110.0)
	Art.sprite(c, "bosses/rewinder", pos + Vector2(0, 30) + shake, 1.4, tint)
	if state == "hot":
		for k in 3:
			var ph := fmod(t * 1.2 + k * 0.33, 1.0)
			c.draw_circle(pos + Vector2(-30 + 30 * k, -90 - 50 * ph), 6 + 8 * ph, Color(0.8, 0.8, 0.8, 0.5 * (1.0 - ph)))


func draw_over(c: CanvasItem, t: float) -> void:
	if defeated:
		return
	var e := _eye()
	for d in beams():
		if state == "tell":
			var a := 0.25 + 0.25 * sin(t * 18.0)
			c.draw_line(e, e + d * 1400.0, Color(1, 0.35, 0.5, a), 4.0)
		elif state == "fire":
			c.draw_line(e, e + d * 1400.0, Color(1, 0.35, 0.5, 0.85), BEAM_W * 2.0)
			c.draw_line(e, e + d * 1400.0, Color(1, 0.9, 0.95, 0.9), 10.0)
	if state == "tell":
		UI.title(c, "!", pos + Vector2(0, -130), 40, Color("#ff5a7a"), true)


# ---------------------------------------------------------------- hazards

## Phase 2 on: the machine spits out loops of tape that tangle David's feet.
func _new_hazard(player: Vector2, room: Rect2) -> Dictionary:
	var at := pos.lerp(player, rng.randf_range(0.4, 0.9)) + Vector2(rng.randf_range(-60, 60), rng.randf_range(-40, 40))
	if not room.has_point(at):
		at = player
	return hazard("tape", at, 70.0, 0.6, 7.0, false, 0.45)


func hazard_note() -> String:
	return "Tangles of tape are spilling out! They slow you down."


func hazard_color(_kind: String) -> Color:
	return Color("#c08a5a")
