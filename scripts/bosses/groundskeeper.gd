class_name BossGroundskeeper
extends Boss
## The Hollow Woods boss. The Groundskeeper plods after David with his shovel
## and can't be hurt while his lantern burns. Shine the flashlight (E) on him
## and he is dazzled for a moment: that's the window to strike.
##   Phase 1: he digs and follows.
##   Phase 2 (hp <= 7): grabbing hands claw out of the graves.
##   Phase 3 (hp <= 3): his lantern flares, so he walks faster and recovers sooner.

const CONE_LEN := 260.0
const CONE_HALF := 0.5
const FLASH_CD := 2.5

var stun_t := 0.0
var flash_cd := 0.0
var flash_show := 0.0
var flash_dir := Vector2.RIGHT
var flash_from := Vector2.ZERO
var swing_t := 0.0
var graves: Array = [Vector2(700, 200), Vector2(960, 230), Vector2(760, 560), Vector2(1040, 560)]
var hand_t := 3.0
var hands_out := 0
var moving := false
var facing := -1.0


func _setup() -> void:
	pos = Vector2(1000, 400)


func update(delta: float, player: Vector2, room: Rect2) -> void:
	if defeated:
		return
	clock += delta
	hit_t -= delta
	stun_t -= delta
	flash_cd -= delta
	flash_show -= delta
	swing_t -= delta
	moving = false
	if stun_t <= 0.0:
		var sp := 75.0 if phase < 3 else 115.0
		if pos.distance_to(player) > 40.0:
			pos = pos.move_toward(player, sp * delta)
			moving = true
		facing = -1.0 if player.x < pos.x else 1.0
	pos = pos.clamp(room.position + Vector2(200, 120), room.end - Vector2(40, 40))
	if phase >= 2:
		hand_t -= delta
		if hand_t <= 0.0 and hands_out < 6:
			hand_t = 5.0 if phase == 2 else 3.5
			hands_out += 1
			var g: Vector2 = graves[rng.randi_range(0, graves.size() - 1)]
			spawns.append({"kind": "grabbing_hand", "pos": g + Vector2(0, 30)})
			if hands_out == 1:
				events.append("Something stirs in the graves...")


func stunned() -> bool:
	return stun_t > 0.0


func vulnerable() -> bool:
	return stunned()


func blocked_note() -> String:
	return "He shrugs it off. Shine the flashlight (%s) on him first!" % UI.btn("interact")


## The shovel: touching an un-dazzled Groundskeeper hurts.
func contact_damage(player: Vector2) -> bool:
	if stunned() or swing_t > 0.0 or pos.distance_to(player) > 46.0:
		return false
	swing_t = 1.0
	return true


## The flashlight: a cone in front of David.
func interact(player: Vector2, facing_dir: Vector2) -> bool:
	if flash_cd > 0.0:
		return false
	flash_cd = FLASH_CD
	flash_show = 0.35
	flash_dir = facing_dir.normalized()
	flash_from = player + Vector2(0, -30)
	if in_cone(player, facing_dir, pos + Vector2(0, -30)):
		stun_t = 2.0 if phase < 3 else 1.4
		events.append("Dazzled! Hit him!")
	return true


static func in_cone(player: Vector2, facing_dir: Vector2, target: Vector2) -> bool:
	var rel := target - (player + Vector2(0, -30))
	if rel.length() > CONE_LEN:
		return false
	return absf(rel.angle_to(facing_dir)) < CONE_HALF or rel.length() < 30.0


func interact_hint() -> String:
	return "E: flashlight" + ("" if flash_cd <= 0.0 else " (%.1fs)" % flash_cd)


func lock_note() -> String:
	return "The cemetery gate is locked while the Groundskeeper keeps watch!"


func win_note() -> String:
	return "The Groundskeeper tipped his hat and sank into a grave. The woods are quiet."


# ---------------------------------------------------------------- autotest pilot

func auto_target(player: Vector2) -> Vector2:
	if stunned():
		return pos + Vector2(-40 if player.x < pos.x else 40, 0)
	var away := player - pos
	if away.length() < 150.0:
		# back off, curving toward open ground
		var out := player + away.normalized() * 120.0 + away.orthogonal().normalized() * 60.0
		return out.clamp(Vector2(120, 140), Vector2(1150, 680))
	return pos + away.normalized() * 180.0


func auto_interact(player: Vector2) -> bool:
	return flash_cd <= 0.0 and not stunned() and pos.distance_to(player) < CONE_LEN - 30.0


func auto_attack(player: Vector2) -> bool:
	return stunned() and pos.distance_to(player) < 80.0


# ---------------------------------------------------------------- drawing

func draw_items(t: float, _player: Vector2) -> Array:
	var out := []
	for g in graves:
		out.append([g.y, func(c: CanvasItem): Art.sprite(c, "bosses/grave_mound", g + Vector2(0, 20), 1.2)])
	out.append([pos.y, _draw_body.bind(t)])
	return out


func _draw_body(c: CanvasItem, t: float) -> void:
	var tint := Color.WHITE
	if hit_t > 0.0:
		tint = Color(1, 0.5, 0.5)
	elif stunned():
		tint = Color(1.0, 1.0, 0.8)
	Art.puppet(c, "groundskeeper", pos + Vector2(0, 26), 0.9, {"t": t, "walk": 0.5 if moving else 0.0, "facing": facing,
		"cheer": 0.8 if stunned() else 0.0, "tint": tint})
	if stunned():
		for k in 3:
			var a := t * 4.0 + k * TAU / 3.0
			UI.title(c, "*", pos + Vector2(cos(a) * 26.0, -130 + sin(a) * 8.0), 22, UI.ACCENT, true)


func draw_over(c: CanvasItem, _t: float) -> void:
	if flash_show > 0.0:
		var a := flash_dir.angle()
		var pts := PackedVector2Array([flash_from])
		for i in 9:
			pts.append(flash_from + Vector2.from_angle(a - CONE_HALF + CONE_HALF * 2.0 * i / 8.0) * CONE_LEN)
		c.draw_colored_polygon(pts, Color(1, 0.97, 0.7, 0.35 * flash_show / 0.35))


# ---------------------------------------------------------------- hazards

## Phase 2 on: the wind shakes dead branches loose. Watch for their shadow.
func _new_hazard(player: Vector2, _room: Rect2) -> Dictionary:
	return hazard("branch", player + Vector2(rng.randf_range(-30, 30), 20.0), 56.0, 1.1, 1.2, true)


func hazard_note() -> String:
	return "Branches are falling! Step out of the shadows."


func hazard_color(_kind: String) -> Color:
	return Color("#a08060")
