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
var anim_t := 0.0
var moving := false
var hud: Node2D
var boss: Boss = null
var boss_paid := false
var boss_film := ""
var candy_cd := 0.0
var lock_note_t := 0.0
var dusk: CanvasModulate
var started := false
var picker: CanvasLayer

var boss_types := {
	"black_matt": BossBlackMatt, "gourd_king": BossGourdKing,
	"be_kind_rewind": BossRewind, "groundskeeper": BossGroundskeeper,
}


func _ready() -> void:
	auto = get_meta("autotest", false)
	max_hp = 3 + int(Game.mod("hp"))
	hp = max_hp
	speed *= 1.0 + Game.mod("speed")
	var week := int((Game.day - 1) / 7)
	daylight = float(Data.season.daylight_seconds) - week * 10.0 + Game.mod("daylight")
	time_left = daylight
	hud = Art.hud(self, _draw_hud)
	dusk = CanvasModulate.new()
	add_child(dusk)
	var open := Game.zones_open()
	var bid := Game.boss_today()
	if bid != "":
		_start(Game.zone_by_id(Data.season.bosses[bid].zone))
	elif open.size() == 1 or auto:
		_start(open[open.size() - 1])
	else:
		_zone_picker(open)


func _zone_picker(open: Array) -> void:
	## Morning: pick where to go. Newer zones have better loot and nastier pests.
	picker = CanvasLayer.new()
	picker.layer = 6
	add_child(picker)
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UI.theme()
	picker.add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.1, 0.05, 0.15, 0.7)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	UI.heading(root, "DAY %d · WHERE TO TODAY?" % Game.day, Vector2(80, 60), 46, UI.ACCENT)
	var first: Button = null
	var y := 160.0
	for z in open:
		var pests: Array = []
		for pid in z.pests:
			pests.append(Data.season.pests[pid].name)
		var loot: Array = z.loot.keys()
		loot.sort_custom(func(a, b): return int(z.loot[a]) > int(z.loot[b]))
		var b := UI.button(root, "%s\nMostly %s · watch for %s" % [z.name, ", ".join(loot.slice(0, 2)), " and ".join(pests)],
			Vector2(80, y), Vector2(700, 86), _pick_zone.bind(z))
		b.icon = Art.tex(_bg_name(z))
		b.expand_icon = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if first == null:
			first = b
		y += 100.0
	first.grab_focus()


func _pick_zone(z: Dictionary) -> void:
	picker.queue_free()
	_start(z)


func _start(z: Dictionary) -> void:
	zone = z
	_build_room()
	started = true
	_say("Day %d: %s. Home by sunset!" % [Game.day, zone.name])
	if boss:
		_say(boss.spec.intro)


func _bg_name(z: Dictionary) -> String:
	return "bg/" + str(z.get("bg", z.id))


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
	var week := int((Game.day - 1) / 7)
	var n := mini(3 + week * 2 + rng.randi_range(0, 2), 12)
	var bid := Game.boss_today()
	if bid != "":
		boss = boss_types.get(bid, BossBlackMatt).new(bid, Data.season.bosses[bid], Game.rng)
		n = 2  # the boss is the main threat today
	for i in n:
		var pid: String = zone.pests[rng.randi_range(0, zone.pests.size() - 1)]
		var pos := _free_spot(rng)
		while pos.distance_to(player) < 300:
			pos = _free_spot(rng)
		_add_pest(pid, pos)
	var fid := Game.random_unowned_film()
	if fid != "":
		film_drop = {"pos": _free_spot(rng), "id": fid}
	var cands := Game.guest_candidates()
	if not cands.is_empty():
		var gid: String = cands[rng.randi_range(0, cands.size() - 1)]
		guest = {"pos": Vector2(EXIT_X - 90, rng.randf_range(220, 560)), "id": gid, "joined": false}


func _add_pest(pid: String, pos: Vector2) -> void:
	var p: Dictionary = Data.season.pests[pid]
	var pace := 0.9 + minf(Game.day, 20.0) * 0.02
	pests.append({"pos": pos, "kind": pid, "hp": int(p.hp), "speed": float(p.speed) * pace,
		"color": Color(p.color), "drop": p.drop, "hit_t": 0.0})


func _free_spot(rng: RandomNumberGenerator) -> Vector2:
	return Vector2(rng.randf_range(200, EXIT_X - 160), rng.randf_range(TOP + 50, H - 50))


func _say(s: String) -> void:
	message = s
	message_t = 3.0


func _process(delta: float) -> void:
	if done or not started:
		return
	anim_t += delta
	time_left -= delta
	# the light warms, then dims, as sunset gets close
	var sun := clampf(time_left / daylight, 0.0, 1.0)
	dusk.color = Color(1, 1, 1).lerp(Color(1.0, 0.72, 0.55), clampf(1.0 - sun * 2.0, 0.0, 1.0)).lerp(Color(0.55, 0.42, 0.65), clampf(0.25 - sun, 0.0, 0.25) * 4.0)
	message_t -= delta
	iframes -= delta
	dodge_t -= delta
	dodge_cd -= delta
	swing_t -= delta
	_move(delta)
	_combat(delta)
	_boss(delta)
	_pickups()
	if time_left <= 0.0:
		_finish("late")
	elif player.x >= EXIT_X:
		_finish("home")
	queue_redraw()
	hud.queue_redraw()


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
	elif _boss_live():
		target = boss.auto_target(player)
		if boss.auto_interact(player):
			if not boss.uses_candy():
				facing = (boss.pos - player).normalized()
			_boss_interact()
	elif not guest.is_empty() and not guest.joined:
		target = guest.pos
		if player.distance_to(guest.pos) < 50:
			_invite()
	return (target - player).normalized()


func _move(delta: float) -> void:
	var dir := _input_dir()
	moving = dir.length() > 0.1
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
			return
	if Input.is_action_just_pressed("interact") and _boss_live():
		_boss_interact()


func _boss_live() -> bool:
	return boss != null and not boss.defeated


func _candy_left() -> int:
	return int(haul.get("candy", 0)) + int(Game.resources.get("candy", 0))


func _boss_interact() -> void:
	## E during a boss: toss candy for Black Matt, the flashlight for the Groundskeeper.
	if not boss.uses_candy():
		boss.interact(player, facing)
		return
	if candy_cd > 0.0:
		return
	if int(haul.get("candy", 0)) > 0:
		haul.candy = int(haul.candy) - 1
	elif int(Game.resources.get("candy", 0)) > 0:
		Game.resources.candy = int(Game.resources.candy) - 1
	else:
		_say("No candy left to toss!")
		return
	candy_cd = 1.0
	boss.interact(player, facing)


func _boss(delta: float) -> void:
	if boss == null:
		return
	candy_cd -= delta
	lock_note_t -= delta
	boss.update(delta, player, Rect2(0, TOP, EXIT_X, H - TOP))
	for e in boss.pop_events():
		_say(e)
	for sp in boss.pop_spawns():
		_add_pest(sp.kind, sp.pos)
	if boss.rewind_to != null:
		player = boss.rewind_to
		boss.rewind_to = null
	if boss.contact_damage(player) and iframes <= 0.0:
		hp -= 1
		iframes = 1.0
		_say("Ouch! %d health left" % hp)
		if hp <= 0:
			_finish("knocked_out")
			return
	if boss.defeated and not boss_paid:
		boss_paid = true
		Game.bosses_beaten.append(boss.id)
		if boss.spec.has("pet") and not Game.pets.has(boss.spec.pet):
			Game.pets.append(boss.spec.pet)
		for k in boss.spec.reward:
			haul[k] = int(haul.get(k, 0)) + int(boss.spec.reward[k])
		var extra := Game.random_unowned_film()
		if extra != "" and extra != found_film:
			Game.library.append(extra)
			boss_film = extra
	if _boss_live() and player.x > EXIT_X - 40.0:
		player.x = EXIT_X - 40.0
		if lock_note_t <= 0.0:
			lock_note_t = 3.0
			_say(boss.lock_note())


func _pest_near(r: float) -> bool:
	for p in pests:
		if p.pos.distance_to(player) < r:
			return true
	return false


func _combat(delta: float) -> void:
	var attack: bool = Input.is_action_just_pressed("attack") or (auto and (_pest_near(80.0) or (_boss_live() and boss.auto_attack(player))))
	if attack and swing_t <= -0.25:
		swing_t = 0.15
		var hit_center := player + facing * 40.0
		if auto and _boss_live() and boss.auto_attack(player):
			hit_center = player + (boss.pos - player).normalized() * 40.0
		elif auto:
			for p in pests:
				if p.pos.distance_to(player) < 80:
					hit_center = player + (p.pos - player).normalized() * 40.0
					break
		if _boss_live() and boss.hit(hit_center, 62.0):
			_say("Hit! (%d/%d)" % [boss.hp, boss.max_hp])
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
	if boss != null and boss.defeated:
		note += " " + boss.win_note()
		if boss_film != "":
			note += " Bonus film: %s." % Data.films[boss_film].title
	if auto and boss != null:
		print("AUTOTEST boss=%s beaten=%s hp=%d/%d how=%s" % [boss.id, boss.defeated, boss.hp, boss.max_hp, how])
	Game.last_outing = {"how": how, "note": note, "got": got, "joined": joined, "film": found_film}
	Game.goto("build")


func _draw() -> void:
	if not started:
		Art.frame(self, "bg/culdesac", Rect2(0, 0, W, H))
		return
	Art.frame(self, _bg_name(zone), Rect2(0, 0, W, H))
	# everything that stands on the lawn is drawn back to front
	var items: Array = []
	for p in piles:
		items.append([p.pos.y, "pile", p])
	if not film_drop.is_empty():
		items.append([film_drop.pos.y, "tape", film_drop])
	if not guest.is_empty():
		items.append([guest.pos.y, "guest", guest])
	for p in pests:
		items.append([p.pos.y, "pest", p])
	items.append([player.y, "david", null])
	if boss != null:
		for bi in boss.draw_items(anim_t, player):
			items.append([bi[0], "boss", bi[1]])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		match it[1]:
			"pile":
				var p: Dictionary = it[2]
				Art.sprite(self, "pickups/" + p.kind, p.pos + Vector2(0, 14), 1.0 + 0.04 * sin(anim_t * 3.0 + p.pos.x))
			"tape":
				Art.sprite(self, "pickups/tape", film_drop.pos + Vector2(0, 14 + 3 * sin(anim_t * 4.0)))
			"guest":
				var g: Dictionary = Data.guests[guest.id]
				Art.puppet(self, guest.id, guest.pos + Vector2(0, 26), 0.8, {"t": anim_t + 1.7, "facing": -1.0, "cheer": 0.6 if guest.joined else 0.0})
			"pest":
				var p: Dictionary = it[2]
				var fr := int(anim_t * 6.0 + p.pos.x) % 2
				var tint := Color(1, 0.45, 0.45) if p.hit_t > 0.0 else Color.WHITE
				Art.sprite(self, "pests/%s_%d" % [p.kind, fr], p.pos + Vector2(0, 22), 0.75, tint, player.x < p.pos.x and p.kind != "feral_inflatable")
			"boss":
				it[2].call(self)
			"david":
				var alpha := 1.0 if iframes <= 0.0 or int(iframes * 10) % 2 == 0 else 0.35
				Art.puppet(self, "david", player + Vector2(0, 26), 0.8, {"t": anim_t, "walk": 1.0 if moving else 0.0,
					"facing": -1.0 if facing.x < -0.1 else 1.0, "tint": Color(1, 1, 1, alpha), "head": "head_scared" if hp <= 1 else ""})
	if boss != null:
		boss.draw_over(self, anim_t)
	if swing_t > 0.0:
		var a := facing.angle()
		draw_arc(player + Vector2(0, -20), 58, a - 1.0, a + 1.0, 16, Color(1, 0.95, 0.75, 0.9), 9)
		draw_arc(player + Vector2(0, -20), 58, a - 1.0, a + 1.0, 16, UI.INK, 3)


func _draw_hud(n: Node2D) -> void:
	if not started:
		return
	n.draw_rect(Rect2(0, 0, W, TOP), Color(UI.PANEL, 0.92))
	var sun := clampf(time_left / daylight, 0.0, 1.0)
	n.draw_rect(Rect2(20, 20, 300, 26), UI.INK)
	n.draw_rect(Rect2(22, 22, 296 * sun, 22), Color("#ffb347").lerp(Color("#c0392b"), 1.0 - sun))
	UI.text(n, "Sunset in %ds" % int(max(0.0, time_left)), Vector2(32, 40), 16, UI.INK)
	for i in max_hp:
		n.draw_circle(Vector2(350 + i * 28, 33), 10, Color("#ff5a7a") if i < hp else Color(0.3, 0.2, 0.35))
		n.draw_arc(Vector2(350 + i * 28, 33), 10, 0, TAU, 16, UI.INK, 3)
	UI.text(n, "Day %d · %s · Haul: %s" % [Game.day, zone.name, UI.cost_text(haul) if not haul.is_empty() else "nothing yet"], Vector2(350 + max_hp * 28 + 10, 40), 18)
	UI.title(n, "HOME", Vector2(EXIT_X + 35, 420), 22, UI.ACCENT, true)
	if not guest.is_empty():
		var g: Dictionary = Data.guests[guest.id]
		UI.text(n, g.name + (" is coming tonight!" if guest.joined else "  (E to invite)"), guest.pos + Vector2(0, -78), 15, UI.TEXT, true, true)
	if boss != null and not boss.defeated:
		var bx := W / 2.0 - 200.0
		var col := boss.hud_color()
		UI.title(n, str(boss.spec.name).to_upper(), Vector2(W / 2.0, 98), 24, col, true)
		n.draw_rect(Rect2(bx, 104, 400, 14), UI.INK)
		n.draw_rect(Rect2(bx + 2, 106, 396.0 * boss.hp / boss.max_hp, 10), col.darkened(0.3))
		var hint := boss.interact_hint()
		if boss.uses_candy():
			hint = "Candy %d · %s" % [_candy_left(), hint]
		if hint != "":
			UI.text(n, hint, Vector2(W / 2.0, 136), 15, UI.TEXT, true, true)
	if Game.day <= 2 and daylight - time_left < 14.0:
		# a controls card on the first two outings
		var lines := ["SPACE / J / click / X: swing at pests", "SHIFT / K / B: dodge (you can't be hit mid-dodge)",
			"E / L / A: invite a guest", "Walk right to HOME before sunset"]
		n.draw_rect(Rect2(20, H - 190, 440, 130), Color(UI.PANEL, 0.85))
		n.draw_rect(Rect2(20, H - 190, 440, 130), UI.INK, false, 3.0)
		for i in lines.size():
			UI.text(n, lines[i], Vector2(36, H - 160 + i * 28), 17, UI.TEXT)
	if message_t > 0.0:
		UI.text(n, message, Vector2(W / 2, H - 24), 22, UI.ACCENT, true, true)
