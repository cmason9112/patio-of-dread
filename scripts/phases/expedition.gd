extends Node2D
## Day phase: one neighborhood room. Gather piles, fight pests, find a film,
## meet a guest near the exit, and get home before sunset.

const W := 1280.0
const H := 720.0
const TOP := 70.0
const EXIT_X := 1210.0

var zone: Dictionary
var player := Vector2(90, 400)
var facing := Vector2.RIGHT
var hp := 3
var max_hp := 3
var speed := 260.0
var iframes := 0.0
var dodge_t := 0.0
var dodge_cd := 0.0
var swing_t := 0.0
var piles: Array = []       # {pos, kind, amount}
var pests: Array = []       # {pos, kind, hp, speed, color, hit_t}
var film_drop: Dictionary = {}   # {pos, id}
var guest: Dictionary = {}       # {pos, id, joined}
var haul := {}
var found_film := ""
var daylight := 70.0
var time_left := 70.0
var done := false
var message := ""
var message_t := 0.0
var auto := false
var auto_t := 0.0


func _ready() -> void:
	auto = get_meta("autotest", false)
	zone = Data.season.zones[0]
	max_hp = 3 + int(Game.mod("hp"))
	hp = max_hp
	speed *= 1.0 + Game.mod("speed")
	var week := int((Game.day - 1) / 7)
	daylight = float(Data.season.daylight_seconds) - week * 10.0 + Game.mod("daylight")
	time_left = daylight
	_build_room()
	_say("Day %d: %s. Home by sunset!" % [Game.day, zone.name])


func _build_room() -> void:
	var rng := Game.rng
	var loot: Dictionary = zone.loot
	var bag: Array = []
	for k in loot:
		for i in int(loot[k]):
			bag.append(k)
	var count := rng.randi_range(9, 12)
	for i in count:
		var kind: String = bag[rng.randi_range(0, bag.size() - 1)]
		piles.append({"pos": _free_spot(rng), "kind": kind, "amount": rng.randi_range(1, 2)})
	var n := 3 + Game.day
	for i in n:
		var pid: String = zone.pests[rng.randi_range(0, zone.pests.size() - 1)]
		var p: Dictionary = Data.season.pests[pid]
		var pos := _free_spot(rng)
		while pos.distance_to(player) < 300:
			pos = _free_spot(rng)
		pests.append({"pos": pos, "kind": pid, "hp": int(p.hp), "speed": float(p.speed) * (0.9 + Game.day * 0.03),
			"color": Color(p.color), "drop": p.drop, "hit_t": 0.0})
	var fid := Game.random_unowned_film()
	if fid != "":
		film_drop = {"pos": _free_spot(rng), "id": fid}
	var cands := Game.guest_candidates()
	if not cands.is_empty():
		var gid: String = cands[rng.randi_range(0, cands.size() - 1)]
		guest = {"pos": Vector2(EXIT_X - 90, rng.randf_range(220, 560)), "id": gid, "joined": false}


func _free_spot(rng: RandomNumberGenerator) -> Vector2:
	return Vector2(rng.randf_range(200, EXIT_X - 160), rng.randf_range(TOP + 50, H - 50))


func _say(s: String) -> void:
	message = s
	message_t = 3.0


func _process(delta: float) -> void:
	if done:
		return
	time_left -= delta
	message_t -= delta
	iframes -= delta
	dodge_t -= delta
	dodge_cd -= delta
	swing_t -= delta
	_move(delta)
	_combat(delta)
	_pickups()
	if time_left <= 0.0:
		_finish("late")
	elif player.x >= EXIT_X:
		_finish("home")
	queue_redraw()


func _input_dir() -> Vector2:
	if auto:
		return _auto_dir()
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


func _auto_dir() -> Vector2:
	## Autotest pilot: grab the nearest pile, talk to the guest, then head home.
	var target := Vector2(EXIT_X + 20, player.y)
	if not film_drop.is_empty() and time_left > daylight * 0.3:
		target = film_drop.pos
	elif not piles.is_empty() and time_left > daylight * 0.45:
		var best: Dictionary = piles[0]
		for p in piles:
			if p.pos.distance_to(player) < best.pos.distance_to(player):
				best = p
		target = best.pos
	elif not guest.is_empty() and not guest.joined:
		target = guest.pos
		if player.distance_to(guest.pos) < 50:
			_invite()
	return (target - player).normalized()


func _move(delta: float) -> void:
	var dir := _input_dir()
	if dir.length() > 0.1:
		facing = dir.normalized()
	var s := speed
	if (auto or Input.is_action_just_pressed("dodge")) and dodge_cd <= 0.0 and dir.length() > 0.1 and not (auto and pests.is_empty()):
		if not auto or _pest_near(90.0):
			dodge_t = 0.18
			dodge_cd = 0.8
			iframes = 0.3
	if dodge_t > 0.0:
		s *= 2.8
	player += dir * s * delta
	player.x = clamp(player.x, 20, W)
	player.y = clamp(player.y, TOP + 20, H - 20)
	if (Input.is_action_just_pressed("interact") or auto) and not guest.is_empty() and not guest.joined:
		if player.distance_to(guest.pos) < 70:
			_invite()


func _pest_near(r: float) -> bool:
	for p in pests:
		if p.pos.distance_to(player) < r:
			return true
	return false


func _combat(delta: float) -> void:
	var attack := Input.is_action_just_pressed("attack") or (auto and _pest_near(80.0))
	if attack and swing_t <= -0.25:
		swing_t = 0.15
		var hit_center := player + facing * 40.0
		if auto:
			for p in pests:
				if p.pos.distance_to(player) < 80:
					hit_center = player + (p.pos - player).normalized() * 40.0
					break
		for p in pests:
			if p.pos.distance_to(hit_center) < 55:
				p.hp -= 1
				p.hit_t = 0.15
				p.pos += (p.pos - player).normalized() * 40.0
	for p in pests.duplicate():
		if p.hp <= 0:
			pests.erase(p)
			haul[p.drop] = int(haul.get(p.drop, 0)) + 1
			_say("+1 %s" % p.drop)
			continue
		p.hit_t -= delta
		if p.hit_t <= 0.0:
			p.pos += (player - p.pos).normalized() * p.speed * delta
		if p.pos.distance_to(player) < 30 and iframes <= 0.0:
			hp -= 1
			iframes = 1.0
			_say("Ouch! %d health left" % hp)
			if hp <= 0:
				_finish("knocked_out")
				return


func _pickups() -> void:
	var bonus := int(Game.mod("gather"))
	for p in piles.duplicate():
		if p.pos.distance_to(player) < 34:
			piles.erase(p)
			var n: int = int(p.amount) + bonus
			haul[p.kind] = int(haul.get(p.kind, 0)) + n
			_say("+%d %s" % [n, p.kind])
	if not film_drop.is_empty() and film_drop.pos.distance_to(player) < 34:
		found_film = film_drop.id
		_say("Found a film: %s" % Data.films[found_film].title)
		film_drop = {}


func _invite() -> void:
	guest.joined = true
	var g: Dictionary = Data.guests[guest.id]
	_say("%s is coming tonight! (loves %s)" % [g.name, g.genre])


func _finish(how: String) -> void:
	done = true
	var factor := 1.0
	var note := "Made it home before sunset."
	if how == "late":
		factor = 0.75
		note = "Sunset caught David out: dropped a quarter of the haul running home."
	elif how == "knocked_out":
		factor = 0.5
		note = "Knocked out! David limps home with half the haul."
	var got := Game.gain(haul, factor)
	var joined := []
	if not guest.is_empty() and guest.joined:
		if Game.add_guest(guest.id):
			joined.append(guest.id)
		var g: Dictionary = Data.guests[guest.id]
		if g.quirk == "pair" and Game.add_guest(g.pair):
			joined.append(g.pair)
	if found_film != "" and not Game.library.has(found_film):
		Game.library.append(found_film)
	Game.last_outing = {"how": how, "note": note, "got": got, "joined": joined, "film": found_film}
	Game.goto("build")


func _draw() -> void:
	draw_rect(Rect2(0, 0, W, H), Color(zone.color).darkened(0.35))
	draw_rect(Rect2(0, 0, W, TOP), UI.PANEL)
	draw_rect(Rect2(EXIT_X, TOP, W - EXIT_X, H - TOP), Color("#6b3fa0", 0.35))
	UI.text(self, "HOME", Vector2(EXIT_X + 35, 400), 18, UI.TEXT)
	for p in piles:
		draw_rect(Rect2(p.pos - Vector2(14, 14), Vector2(28, 28)), UI.RES_COLORS[p.kind])
		draw_rect(Rect2(p.pos - Vector2(14, 14), Vector2(28, 28)), UI.INK, false, 3)
	if not film_drop.is_empty():
		draw_rect(Rect2(film_drop.pos - Vector2(12, 18), Vector2(24, 36)), Color("#111"))
		draw_rect(Rect2(film_drop.pos - Vector2(12, 18), Vector2(24, 36)), UI.ACCENT, false, 3)
		UI.text(self, "TAPE", film_drop.pos + Vector2(0, 34), 12, UI.ACCENT, true)
	if not guest.is_empty():
		var g: Dictionary = Data.guests[guest.id]
		draw_circle(guest.pos, 22, Color(g.color))
		draw_arc(guest.pos, 22, 0, TAU, 24, UI.INK, 3)
		UI.text(self, g.name + (" ✓" if guest.joined else " (E to invite)"), guest.pos + Vector2(0, -32), 14, UI.TEXT, true)
	for p in pests:
		var c: Color = p.color if p.hit_t <= 0 else Color.WHITE
		draw_circle(p.pos, 18, c)
		draw_arc(p.pos, 18, 0, TAU, 20, UI.INK, 3)
	var pc := Color("#f28a1e") if iframes <= 0.0 or int(iframes * 10) % 2 == 0 else Color(1, 1, 1, 0.4)
	draw_rect(Rect2(player - Vector2(16, 20), Vector2(32, 40)), pc)
	draw_rect(Rect2(player - Vector2(16, 20), Vector2(32, 40)), UI.INK, false, 3)
	if swing_t > 0.0:
		draw_arc(player, 50, facing.angle() - 0.9, facing.angle() + 0.9, 12, Color.WHITE, 5)
	# HUD
	var sun := clampf(time_left / daylight, 0.0, 1.0)
	draw_rect(Rect2(20, 20, 300, 24), UI.INK)
	draw_rect(Rect2(20, 20, 300 * sun, 24), Color("#ffb347").lerp(Color("#c0392b"), 1.0 - sun))
	UI.text(self, "Sunset in %ds" % int(max(0.0, time_left)), Vector2(30, 38), 16, UI.INK)
	UI.text(self, "Day %d · HP %d/%d · Haul: %s" % [Game.day, hp, max_hp, UI.cost_text(haul) if not haul.is_empty() else "nothing yet"], Vector2(340, 38), 18)
	if message_t > 0.0:
		UI.text(self, message, Vector2(W / 2, H - 20), 20, UI.ACCENT, true)
