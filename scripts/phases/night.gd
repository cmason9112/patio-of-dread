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
var ev_timers: Dictionary = {}     # night event -> {t, left}
var vibes := 0.0
var vibe_rate := 0.0
var left_tonight: Array = []
var message := ""
var message_t := 0.0
var runner_t := 0.0
var auto := false
var done := false
var anim_t := 0.0
var david_moving := false
var david_facing := 1.0
var layer_bg: Node2D
var layer_screen: Node2D
var layer_world: Node2D
var hud: Node2D
var fire_light: PointLight2D
var screen_light: PointLight2D
var calvin_pos := Vector2.ZERO      # Calvin's guard spot, when he's a patio pet


func _ready() -> void:
	auto = get_meta("autotest", false)
	film_len = float(Data.season.film_seconds)
	if Data.day_info(Game.day).type == "marathon":
		film_len = float(Data.season.get("marathon_film_seconds", film_len))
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
			"want": "", "want_t": Game.rng.randf_range(6, 16), "wait": 0.0, "home": pos, "trip": "", "dest": pos, "tcell": Vector2i.ZERO})
	if Game.pets.has("calvin"):
		var snacks := Game.stock_cells("snack")
		calvin_pos = (_cell_center(snacks[0]) if not snacks.is_empty() else _cell_center(Game.fire_cell())) + Vector2(46, 30)
	_setup_scene()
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
	anim_t += delta
	_redraw()
	if intermission > 0.0:
		intermission -= delta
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


func _redraw() -> void:
	for l in [layer_screen, layer_world, hud]:
		l.queue_redraw()
	fire_light.energy = (0.4 + fuel / 100.0 * 1.1) * (0.92 + 0.08 * sin(anim_t * 13.0) * sin(anim_t * 5.3))
	fire_light.texture_scale = (200.0 + fuel * 2.2) / 128.0
	screen_light.energy = 0.0 if glitch else 0.45 + 0.12 * sin(anim_t * 7.0) * sin(anim_t * 2.3)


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
	david_moving = dir.length() > 0.1
	if absf(dir.x) > 0.1:
		david_facing = signf(dir.x)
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
	if _karen_here() and david.distance_to(karen.pos) < REACH:
		karen.leaving = true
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
	if _karen_here():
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


## Night events (Karen, the loose dogs, the TV glitch) run on timers: each
## waits a while before its first show, rests after it is dealt with, and
## has a cap per night that grows with the number of films.
func _event_timer(kind: String) -> Dictionary:
	var spec: Dictionary = Data.season.night_events[kind]
	var cap := 0
	if Game.day >= int(spec.get("from_day", 1)):
		var expect := float(spec.per_film) * films.size()
		cap = int(expect) + (1 if Game.rng.randf() < expect - int(expect) else 0)
	return {"t": Game.rng.randf_range(spec.first[0], spec.first[1]), "left": cap}


## Ticks one event timer. True when the event should start now.
func _event_due(kind: String, delta: float, speedup: float) -> bool:
	if not ev_timers.has(kind):
		ev_timers[kind] = _event_timer(kind)
	var e: Dictionary = ev_timers[kind]
	if int(e.left) <= 0:
		return false
	var diff := float(Data.season.difficulty.get(Game.difficulty, 1.0))
	e.t -= delta * diff * maxf(0.1, speedup)
	if e.t > 0.0:
		return false
	var spec: Dictionary = Data.season.night_events[kind]
	e.left = int(e.left) - 1
	e.t = Game.rng.randf_range(spec.gap[0], spec.gap[1])
	return true


## Karen is on the patio and complaining (not on her way out).
func _karen_here() -> bool:
	return not karen.is_empty() and not karen.leaving


func _events(delta: float) -> void:
	if karen.is_empty() and _event_due("karen", delta, 1.0 + Game.mod("karen_rate")):
		karen = {"pos": Vector2(10, 300), "leaving": false}
		_say("Karen incoming!")
		if auto:
			print("AUTOTEST event=karen day=%d" % Game.day)
	if _karen_here():
		karen.pos = karen.pos.move_toward(_screen_center() + Vector2(-120, 80), 70.0 * delta)
	elif not karen.is_empty():
		# shooed: she storms back the way she came
		karen.pos += Vector2(-260, 30) * delta
		if karen.pos.x < -60.0:
			karen = {}
	if dogs.is_empty() and _event_due("dogs", delta, 1.0 + Game.mod("dog_rate")):
		for i in 2:
			dogs.append({"pos": Vector2(10, 480 + i * 40), "state": "loose", "eat_t": 2.0, "goal": Vector2.ZERO})
		_say("The dogs got out!")
		if auto:
			print("AUTOTEST event=dogs day=%d" % Game.day)
	for d in dogs.duplicate():
		if d.state == "loose" and calvin_pos != Vector2.ZERO and d.pos.distance_to(calvin_pos) < 170.0:
			d.state = "fleeing"
			_say("Calvin bays and chases the dogs off the snacks!")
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
	# an overloaded power strip makes the TV glitch sooner
	var overload: float = max(0.0, Game.power_use() - Game.power_supply())
	if not glitch and _event_due("glitch", delta, 1.0 + overload * 0.5):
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
		_trip(g, gd, delta)
		var ctx := {
			"seated": g.seat != null, "fire": fuel,
			"hungry": g.want == "snack" and hungry, "thirsty": g.want == "drink" and thirsty,
			"karen": _karen_here(), "glitch": glitch, "next_to_pair": _next_to_pair(g),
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


## Guests get up and walk to a stocked table for what they want, then go back
## to their seat. With nothing stocked they wait (and grumble) where they are.
func _trip(g: Dictionary, gd: Dictionary, delta: float) -> void:
	var n := 2 if (gd.quirk == "snack_goblin" and g.want == "snack") else 1
	match g.trip:
		"":
			if g.want == "":
				return
			g.wait += delta
			var cell = _stocked(g.want)
			if cell != null:
				g.trip = "going"
				g.tcell = cell
				g.dest = _cell_center(cell) + Vector2(Game.rng.randf_range(-24, 24), CELL * 0.42)
			elif gd.quirk == "runner" and g.want == "snack" and runner_t <= 0.0 and int(Game.resources.candy) > 0:
				for c in tables:
					if tables[c].kind == "snack":
						_restock(c)
						_say("Asa sprinted a restock!")
						runner_t = 15.0
						break
			elif g.wait > 12.0:
				_give_up(g)
		"going":
			g.pos = g.pos.move_toward(g.dest, 120.0 * delta)
			if g.pos.distance_to(g.dest) < 2.0:
				g.trip = "waiting"
		"waiting":
			# at the table: take it if there's any, else wait for a restock
			g.wait += delta
			var t: Dictionary = tables[g.tcell]
			if t.count >= 1:
				t.count = max(0, t.count - n)
				g.want = ""
				g.want_t = Game.rng.randf_range(12, 24)
				g.trip = "back"
			elif g.wait > 12.0:
				_give_up(g)
				g.trip = "back"
		"back":
			g.pos = g.pos.move_toward(g.home, 120.0 * delta)
			if g.pos.distance_to(g.home) < 2.0:
				g.pos = g.home
				g.trip = ""


func _sitting(g: Dictionary) -> bool:
	return g.seat != null and g.trip == ""


func _give_up(g: Dictionary) -> void:
	g.want = ""
	g.want_t = Game.rng.randf_range(12, 24)
	g.mood = maxf(0.0, g.mood - 6.0)


func _stocked(kind: String):
	for cell in tables:
		if tables[cell].kind == kind and tables[cell].count > 0:
			return cell
	return null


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

func _setup_scene() -> void:
	## Layers, back to front: the yard and deck (lit), the screen and the Villain
	## Echo (glowing, unaffected by the dark), the people and props (lit), the HUD.
	layer_bg = Art.layer(self, _draw_bg)
	layer_screen = Art.layer(self, _draw_screen, true)
	layer_world = Art.layer(self, _draw_world)
	hud = Art.hud(self, _draw_hud)
	var dark := CanvasModulate.new()
	dark.color = Color(0.34, 0.29, 0.5)
	add_child(dark)
	fire_light = Art.light(self, _cell_center(Game.fire_cell()) + Vector2(0, -10), Color("#ff9a4a"), 360, 1.3)
	screen_light = Art.light(self, _screen_center() + Vector2(0, 90), Color("#cfd8ff"), 520, 0.55)
	Art.light(self, WOODPILE + Vector2(-40, -90), Color("#ffd9a0"), 220, 0.8)  # the back-door porch light
	for cell in Game.patio:
		var bid: String = Game.patio[cell]
		var spec: Array = {"jack_o_lantern": [Color("#ffa040"), 150.0, 1.0], "string_lights": [Color("#fff1b8"), 190.0, 0.9],
			"heat_lamp": [Color("#ff6a3a"), 200.0, 1.0], "static_shrine": [Color("#b070ff"), 170.0, 1.1]}.get(bid, [])
		if not spec.is_empty():
			Art.light(self, _cell_center(cell) + Vector2(0, -20), spec[0], spec[1], spec[2])


func _draw_bg(n: Node2D) -> void:
	Art.frame(n, "bg/backyard_night", Rect2(0, 0, 1280, 720))
	var cols := int(Data.grid.cols)
	var rows := int(Data.grid.rows)
	for y in rows:
		for x in cols:
			Art.frame(n, "patio/deck_%d" % ((x + y) % 2), Rect2(ORIGIN + Vector2(x, y) * CELL, Vector2(CELL, CELL)))
	n.draw_rect(Rect2(ORIGIN, Vector2(cols * CELL, rows * CELL)), UI.INK, false, 4)
	Art.sprite(n, "patio/woodpile", WOODPILE + Vector2(0, 26), 0.9)


func _draw_screen(n: Node2D) -> void:
	var cols := int(Data.grid.cols)
	var sc := _screen_center()
	var base := Vector2(sc.x, ORIGIN.y - 6)
	Art.sprite(n, "patio/screen", base)
	# the picture: a slow, flickering glow in the film's genre color
	var pic := Rect2(base + Vector2(-cols * CELL / 2.0 + 6, -134), Vector2(cols * CELL - 12, 100))
	var film := _film()
	var gc: Color = UI.GENRE_COLORS.get(film.genre, UI.TEXT)
	if glitch:
		n.draw_rect(pic, Color("#101018"))
		for k in 22:
			var yy := pic.position.y + fmod(k * 37.0 + anim_t * 400.0, pic.size.y)
			n.draw_rect(Rect2(pic.position.x, yy, pic.size.x, 2 + k % 3), Color(1, 1, 1, 0.15 + 0.1 * (k % 4)))
		UI.title(n, "~ STATIC ~  press E at the screen", pic.get_center() + Vector2(0, 8), 24, Color.WHITE, true)
	elif intermission > 0.0:
		n.draw_rect(pic, Color("#1a1420"))
		UI.title(n, "INTERMISSION", pic.get_center() + Vector2(0, 10), 30, UI.ACCENT, true)
	else:
		var flick := 0.85 + 0.15 * sin(anim_t * 7.0) * sin(anim_t * 2.3)
		n.draw_rect(pic, gc.darkened(0.55) * flick)
		n.draw_rect(Rect2(pic.position, Vector2(pic.size.x * film_t / film_len, 4)), Color(1, 1, 1, 0.5))
		UI.title(n, film.title, pic.get_center() + Vector2(0, 10), 26, Color(1, 1, 1, 0.9), true)
	# the Static's Villain Echo looms over the screen, sharper as vibes climb
	var echo: float = clamp(vibe_rate / max(1.0, float(guests.size())), 0.0, 1.0)
	var arche: String = film.get("echo", "static")
	var name := "echoes/" + arche if Art.has("echoes/" + arche) else "echoes/static"
	var wob := Vector2(sin(anim_t * 1.7) * 6.0, sin(anim_t * 1.1) * 4.0)
	Art.sprite(n, name, base + Vector2(0, -30) + wob, 0.5 + 0.25 * echo, Color(1, 1, 1, 0.18 + 0.6 * echo))


func _draw_world(n: Node2D) -> void:
	var items: Array = []
	for cell in Game.patio:
		items.append([_cell_center(cell).y + CELL / 2.0 - 8, "piece", cell])
	items.append([_cell_center(Game.fire_cell()).y + CELL / 2.0 - 8, "fire", null])
	for g in guests:
		items.append([(_cell_center(g.seat).y + CELL / 2.0 - 7.9) if _sitting(g) else g.pos.y + 26, "guest", g])
	if not karen.is_empty():
		items.append([karen.pos.y + 24, "karen", null])
	for d in dogs:
		items.append([d.pos.y + 12, "dog", d])
	items.append([david.y + 26, "david", null])
	if calvin_pos != Vector2.ZERO:
		items.append([calvin_pos.y, "calvin", null])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		match it[1]:
			"piece":
				var cell: Vector2i = it[2]
				Art.sprite(n, "patio/" + Game.patio[cell], _cell_center(cell) + Vector2(0, CELL / 2.0 - 8))
			"fire":
				var fc := _cell_center(Game.fire_cell()) + Vector2(0, CELL / 2.0 - 12)
				Art.sprite(n, "patio/fire_pit", fc)
				if fuel > 1.0:
					Art.sprite(n, "patio/flames_%d" % (int(anim_t * 9.0) % 3), fc + Vector2(0, -14), 0.35 + fuel / 100.0 * 0.75)
			"guest":
				var g: Dictionary = it[2]
				var seated := _sitting(g)
				var walking: bool = g.trip in ["going", "back"]
				var feet: Vector2 = g.pos + (Vector2(0, 8) if seated else Vector2(0, 26))
				var happy: float = clampf((g.mood - 60.0) / 40.0, 0.0, 1.0)
				Art.puppet(n, g.id, feet, 0.62, {"t": anim_t + g.pos.x * 0.01, "sit": seated, "walk": 1.0 if walking else 0.0,
					"facing": -1.0 if walking and g.dest.x < g.pos.x and g.trip == "going" or walking and g.home.x < g.pos.x and g.trip == "back" else 1.0,
					"cheer": happy * (0.5 + 0.5 * sin(anim_t * 4.0)) * 0.6, "squash": -0.03 * happy * sin(anim_t * 8.0)})
			"karen":
				Art.puppet(n, "karen", karen.pos + Vector2(0, 24), 0.68, {"t": anim_t * (2.0 if karen.leaving else 1.0), "walk": 1.0,
					"facing": -1.0 if karen.leaving else 1.0})
			"dog":
				var d: Dictionary = it[2]
				Art.sprite(n, "pests/dog_%d" % (int(anim_t * 8.0) % 2), d.pos + Vector2(0, 12), 0.62, Color.WHITE, d.state == "fleeing")
			"calvin":
				var alert := false
				for d in dogs:
					alert = alert or d.state == "loose"
				Art.sprite_xy(n, "pests/beagle_%d" % (int(anim_t * 8.0) % 2 if alert else 0), calvin_pos,
					Vector2(-0.55, 0.55 * (1.0 + 0.02 * sin(anim_t * 2.0))))
			"david":
				Art.puppet(n, "david", david + Vector2(0, 26), 0.7, {"t": anim_t, "walk": 1.0 if david_moving else 0.0,
					"facing": david_facing, "head": "head_scared" if (glitch or _karen_here()) else ""})
				if carrying:
					Art.sprite(n, "patio/log", david + Vector2(0, -50), 0.9)


func _draw_hud(n: Node2D) -> void:
	n.draw_rect(Rect2(0, 0, 1280, 44), Color(UI.PANEL, 0.92))
	UI.text(n, "NIGHT %d · Film %d/%d · Vibes %d (+%.1f/s) · Fire %d%% · %s" % [Game.day, film_i + 1, films.size(), int(vibes), vibe_rate, int(fuel), UI.resources_text(Game.resources)], Vector2(16, 28), 16)
	for g in guests:
		var gd: Dictionary = Data.guests[g.id]
		var top: Vector2 = g.pos + Vector2(0, -70 if _sitting(g) else -60)
		n.draw_rect(Rect2(top + Vector2(-20, 0), Vector2(40, 7)), UI.INK)
		n.draw_rect(Rect2(top + Vector2(-19, 1), Vector2(38 * g.mood / 100.0, 5)), Color("#ff5a5a").lerp(Color("#9ee34a"), g.mood / 100.0))
		if g.want != "":
			var b := top + Vector2(26, -14)
			n.draw_circle(b, 17, Color("#f6e7cf"))
			n.draw_arc(b, 17, 0, TAU, 20, UI.INK, 3)
			Art.sprite(n, "pickups/candy" if g.want == "snack" else "patio/cider_cauldron", b + Vector2(0, 11), 0.3 if g.want == "snack" else 0.22)
	for cell in tables:
		UI.text(n, "%d/%d" % [tables[cell].count, tables[cell].cap], _cell_center(cell) + Vector2(0, 40), 13, UI.TEXT, true, true)
	UI.text(n, "WOOD x%d" % int(Game.resources.wood), WOODPILE + Vector2(0, 48), 14, UI.TEXT, true, true)
	if not karen.is_empty():
		UI.title(n, "KAREN!", karen.pos + Vector2(0, -76), 20, Color("#ff7fbf"), true)
	if message_t > 0.0 or intermission > 0.0:
		UI.text(n, message, Vector2(640, 704), 20, UI.ACCENT, true, true)
