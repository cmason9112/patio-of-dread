class_name BossGourdKing
extends Boss
## The Pumpkin Patch boss. The Gourd King hides among scarecrows that look
## just like him; only the real one has smoke curling off its straw. Every few
## seconds they all sink into the dirt and pop up somewhere else.
##   Phase 1: three scarecrows. Hitting a decoy bursts it into a crow.
##   Phase 2 (hp <= 6): five scarecrows, faster shuffles.
##   Phase 3 (hp <= 2): the King lobs flaming pumpkins. Watch for the shadow.

const SINK_TIME := 0.6
const LOB_TELL := 1.1         # the shadow grows for this long before impact
const BLAST := 56.0

var slots: Array = []           # spots a scarecrow can stand on
var crows: Array = []           # [{pos}] scarecrows, index 0 is the King
var decoys := 2
var shuffle_t := 5.0
var sink_t := 0.0               # > 0 while everyone is underground
var lob_t := 3.0
var lobs: Array = []            # {goal, t}
var blasted := false            # a pumpkin landed on David this frame


func _setup() -> void:
	for gx in 4:
		for gy in 3:
			slots.append(Vector2(640 + gx * 150, 220 + gy * 150))
	_place()


func _place() -> void:
	var free := slots.duplicate()
	crows = []
	for i in decoys + 1:
		var k := rng.randi_range(0, free.size() - 1)
		crows.append({"pos": free[k]})
		free.remove_at(k)
	pos = crows[0].pos


func _enter_phase(n: int) -> void:
	if n == 2:
		decoys = 4
		sink_t = SINK_TIME
		shuffle_t = 0.0


func update(delta: float, player: Vector2, _room: Rect2) -> void:
	blasted = false
	if defeated:
		return
	clock += delta
	hit_t -= delta
	if sink_t > 0.0:
		sink_t -= delta
		if sink_t <= 0.0:
			_place()
			shuffle_t = 6.0 if phase == 1 else 4.5
	else:
		shuffle_t -= delta
		if shuffle_t <= 0.0:
			sink_t = SINK_TIME
	if phase >= 3:
		lob_t -= delta
		if lob_t <= 0.0:
			lob_t = 2.2
			lobs.append({"goal": player + Vector2(rng.randf_range(-30, 30), rng.randf_range(-20, 20)), "t": 0.0})
	for l in lobs.duplicate():
		l.t += delta
		if l.t >= LOB_TELL:
			lobs.erase(l)
			if l.goal.distance_to(player) < BLAST:
				blasted = true


func underground() -> bool:
	return sink_t > 0.0


## A swing on any scarecrow: the King takes damage, a decoy bursts into a crow.
func hit(center: Vector2, radius: float) -> bool:
	if defeated or underground() or hit_t > 0.0:
		return false
	for i in crows.size():
		if crows[i].pos.distance_to(center) > radius:
			continue
		if i == 0:
			_damage()
			sink_t = SINK_TIME     # he flees underground after every hit
			return true
		spawns.append({"kind": "crow", "pos": crows[i].pos + Vector2(0, -40)})
		events.append("Just straw! A crow bursts out.")
		crows.remove_at(i)
		hit_t = 0.3
		return false
	return false


func phase2_at() -> int:
	return 6


func phase3_at() -> int:
	return 2


func contact_damage(_player: Vector2) -> bool:
	return blasted


func lock_note() -> String:
	return "The corn won't let you leave while the Gourd King reigns! Find the smoking scarecrow."


func win_note() -> String:
	return "Toppled the Gourd King! The pumpkin patch is safe to pick."


# ---------------------------------------------------------------- autotest pilot

func auto_target(player: Vector2) -> Vector2:
	for l in lobs:
		if l.goal.distance_to(player) < BLAST + 30.0:
			return player + (player - l.goal).normalized() * 120.0
	if underground():
		return Vector2(520, player.y)
	return crows[0].pos + Vector2(-50, 0)


func auto_attack(player: Vector2) -> bool:
	return not underground() and not crows.is_empty() and crows[0].pos.distance_to(player) < 80.0


# ---------------------------------------------------------------- drawing

func draw_items(t: float, _player: Vector2) -> Array:
	var out := []
	for i in crows.size():
		out.append([crows[i].pos.y, _draw_crow.bind(i, t)])
	return out


func _draw_crow(c: CanvasItem, i: int, t: float) -> void:
	var p: Vector2 = crows[i].pos
	var rise := 1.0
	if sink_t > 0.0:
		rise = clampf(sink_t / SINK_TIME, 0.0, 1.0)
	var tint := Color(1, 0.5, 0.5) if i == 0 and hit_t > 0.0 else Color.WHITE
	var sway := sin(t * 2.0 + p.x) * 0.04
	Art.shadow(c, p + Vector2(0, 20), 60.0)
	Art.sprite_xy(c, "bosses/gourd_king", p + Vector2(0, 24), Vector2(0.85 + sway, 0.85 * rise), tint)
	if i == 0 and rise > 0.5:
		# the tell: smoke curling off the real King's straw
		for k in 3:
			var ph := fmod(t * 0.8 + k * 0.33, 1.0)
			c.draw_circle(p + Vector2(-22 + 10 * sin(t * 3.0 + k), -40 - 60 * ph), 6 + 8 * ph, Color(0.75, 0.75, 0.75, 0.5 * (1.0 - ph)))


func draw_over(c: CanvasItem, _t: float) -> void:
	for l in lobs:
		var k: float = clampf(l.t / LOB_TELL, 0.0, 1.0)
		c.draw_circle(l.goal, BLAST * k, Color(0, 0, 0, 0.25 + 0.2 * k))
		c.draw_arc(l.goal, BLAST, 0, TAU, 24, Color("#ff6a1e"), 3)
		# the pumpkin itself, arcing in from above
		var p: Vector2 = l.goal + Vector2(0, -420.0 * (1.0 - k) * (1.0 - k))
		Art.sprite(c, "bosses/flaming_pumpkin", p, 0.7)


# ---------------------------------------------------------------- hazards

## Phase 2 on: thorny vines burst out of the dirt where David stands.
func _new_hazard(player: Vector2, _room: Rect2) -> Dictionary:
	return hazard("roots", player + Vector2(0, 20), 52.0, 1.0, 0.7, true)


func hazard_note() -> String:
	return "Vines are bursting out of the dirt! Move when the ground glows."


func hazard_color(_kind: String) -> Color:
	return Color("#9ad04a")
