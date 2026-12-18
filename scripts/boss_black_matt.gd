class_name BossBlackMatt
extends RefCounted
## The Cul-de-sac boss. Black Matt keeps his distance and whistles for his
## beagle Calvin, who charges at David. Toss candy (interact) and Calvin stops
## to eat it, which leaves Matt flustered and easy to hit.
##   Phase 1: whistle, Calvin charges.
##   Phase 2 (hp <= 5): Calvin bays and wakes up two lawn flamingos.
##   Phase 3 (hp <= 2): Matt throws tennis balls; Calvin charges after each one.

const WHISTLE_TELL := 0.8     # Matt raises a hand before Calvin goes
const CHARGE_TELL := 0.5      # Calvin crouches before charging
const CHARGE_SPEED := 520.0
const EAT_TIME := 4.0

var spec: Dictionary
var hp := 8
var max_hp := 8
var phase := 1
var matt := Vector2(1000, 400)
var matt_hit_t := 0.0
var calvin := Vector2(960, 470)
var calvin_state := "heel"    # heel, tell, charge, sniff, eat, fetch
var calvin_t := 0.0
var calvin_dir := Vector2.LEFT
var calvin_goal := Vector2.ZERO
var whistle_t := 2.5
var whistling := 0.0
var candy_drop: Dictionary = {}   # {pos}
var balls: Array = []             # {pos, vel, t}
var ball_t := 5.0
var defeated := false
var clock := 0.0
var events: Array = []            # messages for the room to show


var id := ""
var rng: RandomNumberGenerator


## spec is the boss's entry in the season data; rng is the run's random source.
func _init(boss_id: String, boss_spec: Dictionary, run_rng: RandomNumberGenerator) -> void:
	id = boss_id
	spec = boss_spec
	rng = run_rng
	max_hp = int(spec.hp)
	hp = max_hp


func flustered() -> bool:
	return calvin_state == "eat"


func update(delta: float, player: Vector2, room: Rect2) -> void:
	if defeated:
		return
	matt_hit_t -= delta
	# Matt keeps away from David but stays in the right half, between David and home
	var away := matt - player
	var want := matt
	if not flustered():
		if away.length() < 280.0:
			want = matt + away.normalized() * 120.0
		clock += delta
		want.y = lerpf(want.y, room.get_center().y + sin(clock * 0.9) * room.size.y * 0.3, 0.5)
	want.x = clampf(want.x, room.position.x + room.size.x * 0.55, room.end.x - 60.0)
	want.y = clampf(want.y, room.position.y + 130.0, room.end.y - 80.0)
	matt = matt.move_toward(want, (60.0 if flustered() else 150.0) * delta)
	_calvin(delta, player)
	calvin = calvin.clamp(room.position + Vector2(30, 120), room.end - Vector2(30, 10))
	# phase 3: tennis balls that Calvin chases through David
	if phase >= 3 and not flustered():
		ball_t -= delta
		if ball_t <= 0.0:
			ball_t = 4.0
			var land := player + Vector2(-80, 0).rotated(rng.randf_range(-0.6, 0.6))
			balls.append({"pos": matt, "goal": land, "t": 0.0})
			events.append("Matt throws a tennis ball!")
	for b in balls.duplicate():
		b.t += delta
		b.pos = b.pos.move_toward(b.goal, 420.0 * delta)
		if b.pos.distance_to(b.goal) < 4.0 and calvin_state == "heel":
			calvin_goal = b.goal
			_start_charge(b.goal)
			balls.erase(b)


func _calvin(delta: float, player: Vector2) -> void:
	calvin_t -= delta
	match calvin_state:
		"heel":
			calvin = calvin.move_toward(matt + Vector2(-50, 40), 200.0 * delta)
			whistle_t -= delta
			if whistling > 0.0:
				whistling -= delta
				if whistling <= 0.0:
					_start_charge(player)
			elif whistle_t <= 0.0:
				whistling = WHISTLE_TELL
				whistle_t = 3.4 if phase == 1 else 2.6
				events.append("*whistle*")
		"tell":
			if calvin_t <= 0.0:
				calvin_state = "charge"
				calvin_t = 1.4
		"charge":
			calvin += calvin_dir * CHARGE_SPEED * delta
			if calvin_t <= 0.0 or calvin.distance_to(calvin_goal) < 12.0:
				calvin_state = "sniff"
				calvin_t = 1.6
		"sniff":
			if calvin_t <= 0.0:
				calvin_state = "heel"
		"eat":
			calvin = calvin.move_toward(candy_drop.get("pos", calvin), 260.0 * delta)
			if calvin_t <= 0.0:
				candy_drop = {}
				calvin_state = "heel"
				events.append("Calvin licks his lips and runs back to Matt.")
	# candy on the ground always wins over whatever Calvin was doing
	if not candy_drop.is_empty() and calvin_state != "eat":
		calvin_state = "eat"
		calvin_t = EAT_TIME
		events.append("Calvin can't resist the candy! Matt is wide open!")


func _start_charge(target: Vector2) -> void:
	calvin_state = "tell"
	calvin_t = CHARGE_TELL
	calvin_goal = target + (target - calvin).normalized() * 120.0
	calvin_dir = (target - calvin).normalized()


func throw_candy(at: Vector2) -> void:
	candy_drop = {"pos": at + Vector2(0, 10)}


## Damage from David's swing. Matt dodges most hits unless Calvin is busy eating.
func hit(center: Vector2, radius: float) -> bool:
	if defeated or matt_hit_t > 0.0 or matt.distance_to(center) > radius:
		return false
	if not flustered() and rng.randf() < 0.7:
		events.append("Matt sidesteps!")
		matt += Vector2(0, 60 if rng.randf() < 0.5 else -60)
		return false
	hp -= 1
	matt_hit_t = 0.4
	if hp <= 0:
		defeated = true
		events.append(spec.win)
	elif hp <= 2 and phase < 3:
		phase = 3
		events.append(spec.phase3)
	elif hp <= 5 and phase < 2:
		phase = 2
		events.append(spec.phase2)
		events.append("@spawn_flamingos")
	return true


## True when Calvin is mid-charge and touching David.
func calvin_bites(player: Vector2) -> bool:
	return calvin_state == "charge" and calvin.distance_to(player) < 36.0


func pop_events() -> Array:
	var e := events
	events = []
	return e
