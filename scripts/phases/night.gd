extends Node2D
## Night phase: host tonight's film(s). Keep the fire fed, the tables stocked
## and the trouble away. Guest moods become vibes; vibes feed the Static.

const CELL := 84
const ORIGIN := Vector2(300, 200)
const WOODPILE := Vector2(130, 560)
const REACH := 60.0

var films: Array = []
var film_i := 0
var film_t := 0.0
var film_len := 75.0
var intermission := 0.0
var david := Vector2(200, 420)
var target = null            # Vector2 for click-to-move
var speed := 280.0
var carrying := false
var fuel := 70.0
var tables: Dictionary = {}  # Vector2i -> {kind, count, cap}
var guests: Array = []       # {id, seat, pos, mood, want, want_t}
var karen: Dictionary = {}
var dogs: Array = []
var glitch := false
var vibes := 0.0
var vibe_rate := 0.0
var left_tonight: Array = []
var message := ""
var message_t := 0.0
var runner_t := 0.0
var auto := false
var done := false


func _ready() -> void:
	auto = get_meta("autotest", false)
	film_len = float(Data.season.film_seconds)
	speed *= 1.0 + Game.mod("speed")
	films = Game.tonight.duplicate()
	if films.is_empty():
		films = Game.film_offer(Game.films_tonight())
	for cell in Game.stock_cells("snack") + Game.stock_cells("drink"):
		var b: Dictionary = Data.buildables[Game.patio[cell]]
		tables[cell] = {"kind": b.stock, "count": int(b.capacity) / 2, "cap": int(b.capacity)}
	var seats := Game.seat_cells()
	var used := {}
	var stand_x := 0
	for gid in Game.roster:
		var seat = null
		for s in seats:
			var cap := int(Data.buildables[Game.patio[s]].seats)
			if int(used.get(s, 0)) < cap:
				used[s] = int(used.get(s, 0)) + 1
				seat = s
				break
		var pos: Vector2
		if seat != null:
			pos = _cell_center(seat) + Vector2((used[seat] - 1) * 22 - 10, 0)
		else:
			pos = Vector2(ORIGIN.x + 40 + stand_x * 46, ORIGIN.y + Data.grid.rows * CELL + 30)
			stand_x += 1
		guests.append({"id": gid, "seat": seat, "pos": pos, "mood": 60.0 + Game.mod("start_mood") + Game.comfort(),
			"want": "", "want_t": Game.rng.randf_range(6, 16), "wait": 0.0})
	_say("Now showing: %s" % _film().title)


func _film() -> Dictionary:
	return Data.films[films[min(film_i, films.size() - 1)]]


func _cell_center(c: Vector2i) -> Vector2:
	return ORIGIN + Vector2(c.x, c.y) * CELL + Vector2(CELL, CELL) / 2.0


func _say(s: String) -> void:
	message = s
	message_t = 3.0


func _process(delta: float) -> void:
	if done:
		return
	message_t -= delta
	if intermission > 0.0:
		intermission -= delta
		queue_redraw()
		return
	_move(delta)
	_fire(delta)
	_events(delta)
	_guests(delta)
	if not glitch:
		film_t += delta
	if film_t >= film_len:
		film_i += 1
		film_t = 0.0
		Game.last_genre = Data.films[films[film_i - 1]].genre
		if film_i >= films.size():
			_finish()
			return
		intermission = 3.0
		_say("Intermission... next up: %s" % _film().title)
	queue_redraw()


# ---------------------------------------------------------------- David

func _move(delta: float) -> void:
	var dir := Vector2.ZERO
	if auto:
		var goal = _auto_goal()
		if goal != null:
			target = goal
	else:
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if dir.length() > 0.1:
		target = null
	elif target != null:
		var to: Vector2 = target - david
		if to.length() <= max(8.0, speed * delta):
			david = target
			target = null
			_interact()
		else:
			dir = to.normalized()
	david += dir * speed * delta
	david = david.clamp(Vector2(20, 150), Vector2(1260, 700))
	if Input.is_action_just_pressed("interact"):
		_interact()
	for d in dogs:
		if d.state == "loose" and d.pos.distance_to(david) < 34:
			d.state = "fleeing"
			_say("Shoo!")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		target = event.position


func _interact() -> void:
	if glitch and david.distance_to(_screen_center()) < REACH + 40:
		glitch = false
		_say("TV fixed!")
		return
	if not karen.is_empty() and david.distance_to(karen.pos) < REACH:
		karen = {}
		_say("Karen stomps off!")
		return
	if david.distance_to(WOODPILE) < REACH and not carrying:
		if int(Game.resources.wood) > 0:
			Game.resources.wood = int(Game.resources.wood) - 1
			carrying = true
			_say("Grabbed a log (%d wood left)" % int(Game.resources.wood))
		else:
			_say("Out of wood! Gather more tomorrow.")
		return
	if carrying and david.distance_to(_cell_center(Game.fire_cell())) < REACH:
		carrying = false
		fuel = min(100.0, fuel + 28.0)
		_say("The fire roars!")
		return
	for cell in tables:
		if david.distance_to(_cell_center(cell)) < REACH:
			_restock(cell)
			return


func _restock(cell: Vector2i) -> void:
	var t: Dictionary = tables[cell]
	var cost_key := "candy" if t.kind == "snack" else "pumpkins"
	if int(Game.resources[cost_key]) <= 0:
		_say("No %s left to restock with." % cost_key)
		return
	if t.count >= t.cap:
		_say("Already full.")
		return
	Game.resources[cost_key] = int(Game.resources[cost_key]) - 1
	var add := 3 + (int(Game.mod("snack_bonus")) if t.kind == "snack" else 1)
	t.count = min(t.cap, t.count + add)
	_say("Restocked %s!" % ("snacks" if t.kind == "snack" else "cider"))


func _auto_goal():
	if glitch:
		return _screen_center() + Vector2(0, 40)
	if not karen.is_empty():
		return karen.pos
	for d in dogs:
		if d.state == "loose":
			return d.pos
	if carrying:
		return _cell_center(Game.fire_cell())
	if fuel < 55.0 and int(Game.resources.wood) > 0:
		return WOODPILE
	for cell in tables:
		var t: Dictionary = tables[cell]
		var key := "candy" if t.kind == "snack" else "pumpkins"
		if t.count <= 1 and int(Game.resources[key]) > 0:
			return _cell_center(cell)
	return null


func _screen_center() -> Vector2:
	return Vector2(ORIGIN.x + Data.grid.cols * CELL / 2.0, ORIGIN.y - 50)


# ---------------------------------------------------------------- the patio

func _fire(delta: float) -> void:
	fuel -= 1.1 * (1.0 + Game.mod("fire_decay")) * delta
	for g in guests:
		if Data.guests[g.id].quirk == "firebug" and fuel < 40.0 and Game.rng.randf() < 0.15 * delta:
			fuel += 15.0
			_say("%s tossed something into the fire..." % Data.guests[g.id].name)
	fuel = clamp(fuel, 0.0, 100.0)


func _events(delta: float) -> void:
	var ev: Dictionary = Data.season.night_events
	var diff := float(Data.season.difficulty.get(Game.difficulty, 1.0))
	if karen.is_empty() and Game.rng.randf() < float(ev.karen) * diff * (1.0 + Game.mod("karen_rate")) * delta * 10.0:
		karen = {"pos": Vector2(10, 300)}
		_say("Karen incoming!")
	if not karen.is_empty():
		karen.pos = karen.pos.move_toward(_screen_center() + Vector2(-120, 80), 70.0 * delta)
	if dogs.is_empty() and Game.rng.randf() < float(ev.dogs) * diff * (1.0 + Game.mod("dog_rate")) * delta * 10.0:
		for i in 2:
			dogs.append({"pos": Vector2(10, 480 + i * 40), "state": "loose", "eat_t": 2.0, "goal": Vector2.ZERO})
		_say("The dogs got out!")
	for d in dogs.duplicate():
		if d.state == "fleeing":
			d.pos += Vector2(-320, 0) * delta
			if d.pos.x < -30:
				dogs.erase(d)
			continue
		var goal := Vector2(700, 600)
		for cell in tables:
			if tables[cell].count > 0:
				goal = _cell_center(cell)
				break
		d.pos = d.pos.move_toward(goal, 120.0 * delta)
		d.eat_t -= delta
		if d.eat_t <= 0.0 and d.pos.distance_to(goal) < 20:
			d.eat_t = 2.5
			for cell in tables:
				if _cell_center(cell) == goal and tables[cell].count > 0:
					tables[cell].count -= 1
	var overload: float = max(0.0, Game.power_use() - Game.power_supply())
	if not glitch and Game.rng.randf() < (float(ev.glitch_base) + overload * 0.01) * delta * 10.0:
		glitch = true
		_say("The TV glitched! Fix it at the screen.")


func _guests(delta: float) -> void:
	var film := _film()
	var moods := {}
	var hungry := _empty("snack")
	var thirsty := _empty("drink")
	runner_t -= delta
	for g in guests.duplicate():
		var gd: Dictionary = Data.guests[g.id]
		g.want_t -= delta
		if g.want == "" and g.want_t <= 0.0:
			var has_drinks := not Game.stock_cells("drink").is_empty()
			g.want = "drink" if has_drinks and Game.rng.randf() < 0.45 else "snack"
			g.wait = 0.0
		if g.want != "":
			g.wait += delta
			if g.wait > 12.0:
				# gives up on it, a little grumpy
				g.want = ""
				g.want_t = Game.rng.randf_range(12, 24)
				g.mood = maxf(0.0, g.mood - 6.0)
			if _take(g.want, 2 if (gd.quirk == "snack_goblin" and g.want == "snack") else 1):
				g.want = ""
				g.want_t = Game.rng.randf_range(12, 24)
			elif gd.quirk == "runner" and g.want == "snack" and runner_t <= 0.0 and int(Game.resources.candy) > 0:
				for cell in tables:
					if tables[cell].kind == "snack":
						_restock(cell)
						_say("Asa sprinted a restock!")
						runner_t = 15.0
						break
		var ctx := {
			"seated": g.seat != null, "fire": fuel,
			"hungry": g.want == "snack" and hungry, "thirsty": g.want == "drink" and thirsty,
			"karen": not karen.is_empty(), "glitch": glitch, "next_to_pair": _next_to_pair(g),
		}
		g.mood = clamp(g.mood + Game.mood_rate(g.id, film, ctx) * delta, 0.0, 100.0)
		if g.mood <= 0.0:
			guests.erase(g)
			left_tonight.append(g.id)
			Game.hurt_loyalty(g.id)
			_say("%s stormed off!" % gd.name)
			continue
		moods[g.id] = g.mood
	vibe_rate = Game.vibes_rate(moods, film) if not glitch else 0.0
	vibes += vibe_rate * delta


func _empty(kind: String) -> bool:
	for cell in tables:
		if tables[cell].kind == kind and tables[cell].count > 0:
			return false
	return true


func _take(kind: String, n: int) -> bool:
	for cell in tables:
		var t: Dictionary = tables[cell]
		if t.kind == kind and t.count >= 1:
			t.count = max(0, t.count - n)
			return true
	return false


func _next_to_pair(g: Dictionary) -> bool:
	var gd: Dictionary = Data.guests[g.id]
	if gd.quirk != "pair" or g.seat == null:
		return false
	for o in guests:
		if o.id == gd.pair and o.seat != null and (o.seat as Vector2i - g.seat as Vector2i).length() <= 1.01:
			return true
	return false


func _finish() -> void:
	done = true
	var moods := []
	for g in guests:
		moods.append(g.mood)
	var avg := 0.0
	for m in moods:
		avg += m
	avg = avg / max(1, moods.size())
	Game.last_night = {"vibes": vibes, "films": films, "left": left_tonight, "avg_mood": avg}
	Game.goto("tally")


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var cols := int(Data.grid.cols)
	var rows := int(Data.grid.rows)
	draw_rect(Rect2(0, 0, 1280, 720), Color("#120a1c"))
	# the Static's Villain Echo looms over the screen, sharper as vibes climb
	var echo: float = clamp(vibe_rate / max(1.0, float(guests.size())), 0.0, 1.0)
	var sc := _screen_center()
	var pts := PackedVector2Array([sc + Vector2(-150, 30), sc + Vector2(-110, -100), sc + Vector2(-60, -60), sc + Vector2(0, -140),
		sc + Vector2(60, -60), sc + Vector2(110, -100), sc + Vector2(150, 30)])
	draw_colored_polygon(pts, Color(0.42, 0.12, 0.55, 0.15 + 0.5 * echo))
	for e in [Vector2(-40, -70), Vector2(40, -74), Vector2(0, -100)]:
		draw_circle(sc + e, 6 + 6 * echo, Color(0.9, 0.1, 0.15, 0.3 + 0.7 * echo))
	UI.text(self, "Villain Echo: %s" % _film().echo.replace("_", " "), sc + Vector2(0, -150), 14, UI.QUIET, true)
	# screen
	var scr := Rect2(sc - Vector2(cols * CELL / 2.0, 34), Vector2(cols * CELL, 60))
	draw_rect(scr, Color("#0b0b10") if glitch else Color("#d8d8e8"))
	UI.text(self, "~ STATIC ~ press E here" if glitch else "%s  (%d%%)" % [_film().title, int(film_t / film_len * 100)], scr.get_center() + Vector2(0, 6), 18, Color.WHITE if glitch else UI.INK, true)
	# patio
	for y in rows:
		for x in cols:
			var cell := Vector2i(x, y)
			var r := Rect2(ORIGIN + Vector2(x, y) * CELL, Vector2(CELL - 4, CELL - 4))
			draw_rect(r, Color("#24183a"))
			if cell == Game.fire_cell():
				draw_circle(r.get_center(), 10 + fuel * 0.22, Color("#ff7a1e").lerp(Color("#3a2010"), 1.0 - fuel / 100.0))
			elif Game.patio.has(cell):
				var b: Dictionary = Data.buildables[Game.patio[cell]]
				draw_rect(r.grow(-14), Color(b.color).darkened(0.2))
				if tables.has(cell):
					UI.text(self, "%d/%d" % [tables[cell].count, tables[cell].cap], r.get_center() + Vector2(0, 34), 13, UI.TEXT, true)
	# woodpile
	draw_rect(Rect2(WOODPILE - Vector2(36, 22), Vector2(72, 44)), Color("#8a5a2e"))
	UI.text(self, "WOOD x%d" % int(Game.resources.wood), WOODPILE + Vector2(0, 40), 14, UI.TEXT, true)
	# guests
	for g in guests:
		var gd: Dictionary = Data.guests[g.id]
		draw_circle(g.pos, 16, Color(gd.color))
		draw_arc(g.pos, 16, 0, TAU, 20, UI.INK, 3)
		draw_rect(Rect2(g.pos + Vector2(-18, 20), Vector2(36, 5)), UI.INK)
		draw_rect(Rect2(g.pos + Vector2(-18, 20), Vector2(36 * g.mood / 100.0, 5)), Color.RED.lerp(Color.GREEN, g.mood / 100.0))
		if g.want != "":
			UI.text(self, "!" + g.want, g.pos + Vector2(0, -22), 12, UI.ACCENT, true)
		UI.text(self, gd.name, g.pos + Vector2(0, 40), 12, UI.TEXT, true)
	if not karen.is_empty():
		draw_rect(Rect2(karen.pos - Vector2(14, 22), Vector2(28, 44)), Color("#d24a8a"))
		UI.text(self, "KAREN", karen.pos + Vector2(0, -28), 14, UI.ACCENT, true)
	for d in dogs:
		draw_rect(Rect2(d.pos - Vector2(16, 9), Vector2(32, 18)), Color("#c9833a"))
	# David
	draw_rect(Rect2(david - Vector2(14, 20), Vector2(28, 40)), Color("#e6c57c"))
	draw_rect(Rect2(david - Vector2(14, 20), Vector2(28, 40)), UI.INK, false, 3)
	if carrying:
		draw_rect(Rect2(david + Vector2(-18, -32), Vector2(36, 10)), Color("#8a5a2e"))
	# HUD
	draw_rect(Rect2(0, 0, 1280, 44), UI.PANEL)
	UI.text(self, "NIGHT %d · Film %d/%d · Vibes %d (+%.1f/s) · Fire %d%% · %s" % [Game.day, film_i + 1, films.size(), int(vibes), vibe_rate, int(fuel), UI.resources_text(Game.resources)], Vector2(16, 28), 16)
	if message_t > 0.0 or intermission > 0.0:
		UI.text(self, message, Vector2(640, 700), 20, UI.ACCENT, true)
