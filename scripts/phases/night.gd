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
var speed := 235.0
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
var pic_layer: Node2D
var echo_layer: Node2D
var lead := ""                      # the guest starring in tonight's on-screen film
var layer_world: Node2D
var hud: Node2D
var fire_light: PointLight2D
var screen_light: PointLight2D
var calvin_pos := Vector2.ZERO      # Calvin's guard spot, when he's a patio pet
var pops: Array = []               # floating feedback text: {pos, text, color, t}
var embers: Array = []             # sparks off the fire: {pos, vel, t}
var bat := Vector2(-100, -100)     # a bat crossing the sky now and then
var candles: Dictionary = {}       # jack-o'-lantern cell -> seconds of candle left
var arrivals: Array = []           # guests still on their way: [delay, guest]
var arrive_t := 0.0
var screamed := -1                 # film index whose jump scare already landed
var preshow := 1.0                 # above 0 while the pre-show runs; 0 once David starts the film
var preshow_t := 0.0               # seconds the pre-show has run
var preshow_ready := false         # David has been nudged to start the show
const PRESHOW_NUDGE := 75.0        # after this long, prompt to start even if some guests are unmet
const PRESHOW_AUTO := 30.0         # the autopilot starts the film after this long
const GATE := Vector2(40, 470)
const CANDLE_TIME := 40.0
const TOT_PATIENCE := 15.0
var crows: Dictionary = {}         # week 2+: {cell, t, leaving, pos} crows pecking at a table
var tots: Dictionary = {}          # week 3+: trick-or-treaters at the gate {pos, t, leaving, paid}
var tp := false                    # the yard got TP'd tonight
var wisps: Array = []              # week 4+: static wisps drifting off the screen {pos, goal}
var toll_night := false
var halloween := false
var talking := false               # a pre-show conversation is open
var talk_lock := 0.0               # a moment after it closes, so the closing key press doesn't interact
var report := {"helped": {}, "lost": {}, "watch_s": 0.0}   # for the midnight summary
var watching := false             # David has sat back to enjoy the show (time runs faster)
var help_t: Dictionary = {}        # area -> seconds until the friend who covers it steps in
const HELP_DELAY := 4.0            # friends take a moment, so David is quicker when he's on it
const WATCH_SPEED := 3.0
## The parts of the patio a friend can look after, and what they're called on the HUD.
const AREAS := [["fire", "Fire"], ["snacks", "Snacks"], ["drinks", "Cider"], ["crows", "Crows"], ["karen", "Karen"],
	["dogs", "Dogs"], ["tots", "Trick-or-treat"], ["tv", "TV"], ["wisps", "Wisps"], ["candles", "Candles"]]
const HELP_SAYS := {"fire": "added a log", "snacks": "refilled the snacks", "drinks": "topped up the cider",
	"crows": "swung the bat. Crows gone!", "karen": "walked Karen home", "dogs": "rounded up the dogs",
	"tots": "handed out candy", "tv": "fixed the TV", "wisps": "swatted a wisp", "candles": "relit a candle"}
var staged := false                # --force-events screenshot run: the bot leaves the new pests alone


func _ready() -> void:
	auto = get_meta("autotest", false)
	film_len = float(Data.season.film_seconds)
	if Data.day_info(Game.day).type == "marathon":
		film_len = float(Data.season.get("marathon_film_seconds", film_len))
	speed *= 1.0 + Game.mod("speed")
	toll_night = Data.toll_target(Game.day) > 0.0
	halloween = Data.day_info(Game.day).type == "marathon"
	for a in OS.get_cmdline_user_args():
		staged = staged or a.begins_with("--force-events=")
	films = Game.tonight.duplicate()
	if films.is_empty():
		films = Game.film_offer(Game.films_tonight())
	for cell in Game.stock_cells("snack") + Game.stock_cells("drink"):
		var b: Dictionary = Data.buildables[Game.patio[cell]]
		var cap := int(round(float(b.capacity) * Game.level_factor(cell)))   # upgraded tables hold more
		tables[cell] = {"kind": b.stock, "count": cap / 2, "cap": cap}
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
			# no seat: they stand on the lawn past the house-wall slots
			pos = Vector2(ORIGIN.x + (Data.grid.cols + 1) * CELL + 34 + (stand_x % 4) * 44, ORIGIN.y + 150 + (stand_x / 4) * 70)
			stand_x += 1
		guests.append({"id": gid, "seat": seat, "pos": pos, "mood": 60.0 + Game.mod("start_mood") + Game.comfort() + (10.0 if halloween else 0.0),
			"want": "", "want_t": Game.rng.randf_range(6, 16), "wait": 0.0, "home": pos, "trip": "", "dest": pos, "tcell": Vector2i.ZERO})
	# pre-show: everyone arrives through the gate and mingles on the lawn, where
	# David can chat with them before the film starts
	for i in range(guests.size() - 1, -1, -1):
		var g: Dictionary = guests[i]
		guests.remove_at(i)
		g.pos = GATE
		g.trip = "mingle"
		g.chatted = false
		g.dest = Vector2(Game.rng.randf_range(60, 250), Game.rng.randf_range(250, 470))
		arrivals.push_front(g)
	arrive_t = 0.5
	for cell in Game.patio:
		if Game.patio[cell] == "jack_o_lantern":
			candles[cell] = Game.rng.randf_range(15.0, CANDLE_TIME)
	if Game.pets.has("calvin"):
		# Calvin keeps watch at the left edge of the patio, where the loose dogs come in
		calvin_pos = Vector2(ORIGIN.x - 34, ORIGIN.y + Data.grid.rows * CELL - 100)
	_setup_scene()
	_pick_lead()
	_say("Pre-show! Guests are arriving. Take your time and chat with everyone (%s). Press %s when you want David to start the movie." % [Settings.btn("interact"), Settings.btn("confirm")])
	_tip("preshow", "The pre-show. Walk up to each guest and chat (%s): every chat brings a gift and a heart of loyalty. Three chats with someone make them a friend who helps out during the movie. Take as long as you like, then press %s to start the film." % [Settings.btn("interact"), Settings.btn("confirm")])


func _pick_lead() -> void:
	lead = guests[Game.rng.randi_range(0, guests.size() - 1)].id if not guests.is_empty() else "david"


func _film() -> Dictionary:
	return Data.films[films[min(film_i, films.size() - 1)]]


func _cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori((p.x - ORIGIN.x) / CELL), floori((p.y - ORIGIN.y) / CELL))


func _patio_push(feet: Vector2, ignore: Array) -> Vector2:
	## Every placed piece (and the fire pit) has a footprint at its base that nobody walks through.
	var cells: Array = Game.patio.keys()
	cells.append(Game.fire_cell())
	for c in cells:
		if c in ignore:
			continue
		var at := _cell_center(c) + Vector2(0, CELL / 2.0 - 14.0)
		var d := feet - at
		var e := Vector2(d.x / 30.0, d.y / 13.0)
		if e.length() < 1.0:
			var n := e.normalized() if e.length() > 0.001 else Vector2.DOWN
			feet = at + Vector2(n.x * 30.0, n.y * 13.0)
	return feet


func _guest_step(g: Dictionary, goal: Vector2, delta: float) -> void:
	## Guests walk round pieces too; their own seat and the table they're after don't block them.
	var was: Vector2 = g.pos
	var nxt: Vector2 = g.pos.move_toward(goal, 120.0 * delta)
	if float(g.get("stuck", 0.0)) > 0.8:
		g.pos = nxt  # boxed in: squeeze past rather than freeze
		if nxt.distance_to(goal) < 2.0:
			g.stuck = 0.0
		return
	var ignore := [_cell_of(goal + Vector2(0, -CELL * 0.42)), _cell_of(goal), _cell_of(g.home)]
	var feet := _patio_push(nxt + Vector2(0, 26), ignore)
	if feet != nxt + Vector2(0, 26):
		var side := (feet - (nxt + Vector2(0, 26))).normalized().orthogonal()
		if side.dot(goal - g.pos) < 0.0:
			side = -side
		feet = _patio_push(feet + side * 120.0 * delta, ignore)
	g.pos = feet - Vector2(0, 26)
	g.stuck = float(g.get("stuck", 0.0)) + delta if g.pos.distance_to(was) < 40.0 * delta else 0.0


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
	_fx(delta)
	_redraw()
	Audio.loop("chatter", -14.0 if preshow > 0.0 else -60.0)
	Audio.loop("fire", -60.0 if fuel < 1.0 else lerpf(-26.0, -10.0, fuel / 100.0))
	if talking:
		return
	talk_lock -= delta
	if intermission > 0.0:
		intermission -= delta
		return
	_move(delta)
	if preshow > 0.0:
		_preshow(delta)
		return
	if not auto and talk_lock <= 0.0 and Input.is_action_just_pressed("confirm"):
		_set_watching(not watching)
	_fire(delta)
	_events(delta)
	_helpers(delta)
	_arrivals(delta)
	_candles(delta)
	_guests(delta)
	_scare_moment()
	if watching:
		report.watch_s += delta
	if not glitch:
		film_t += delta
	else:
		_lose("glitch_s", delta)
	if film_t >= film_len:
		film_i += 1
		film_t = 0.0
		_pick_lead()
		Game.last_genre = Data.films[films[film_i - 1]].genre
		if film_i >= films.size():
			_finish()
			return
		intermission = 3.0
		_say("Intermission... next up: %s" % _film().title)


func _redraw() -> void:
	for l in [layer_screen, pic_layer, echo_layer, layer_world, hud]:
		l.queue_redraw()
	fire_light.energy = (0.4 + fuel / 100.0 * 1.1) * (0.92 + 0.08 * sin(anim_t * 13.0) * sin(anim_t * 5.3))
	fire_light.texture_scale = (200.0 + fuel * 2.2) / 128.0
	screen_light.energy = 0.0 if glitch else 0.45 + 0.12 * sin(anim_t * 7.0) * sin(anim_t * 2.3)


# ---------------------------------------------------------------- David

func _move(delta: float) -> void:
	if watching:
		# sitting back: moving gets David up again
		if Input.get_vector("move_left", "move_right", "move_up", "move_down").length() > 0.3:
			_set_watching(false)
		else:
			david_moving = false
			return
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
	var step := dir * speed * delta
	david += step
	var feet := david + Vector2(0, 26)
	var out := _patio_push(feet, [])
	if out != feet:
		# patio pieces are solid: slide round them, and when walking to one, arriving next to it counts
		if dir.dot((out - feet).normalized()) < -0.7:
			var side := (out - feet).normalized().orthogonal()
			if target != null and side.dot(target - david) < 0.0:
				side = -side
			out = _patio_push(out + side * step.length(), [])
		david = out - Vector2(0, 26)
		if target != null and david.distance_to(target) < REACH:
			target = null
			_interact()
	david = david.clamp(Vector2(20, 150), Vector2(1260, 700))
	if Input.is_action_just_pressed("interact"):
		_interact()
	for d in dogs:
		if d.state == "loose" and d.pos.distance_to(david) < 34:
			d.state = "fleeing"
			_say("Shoo!")
	for w in wisps.duplicate():
		if w.pos.distance_to(david + Vector2(0, -20)) < 40:
			wisps.erase(w)
			vibes += 10.0
			Audio.sfx("wisp_catch", -6.0, 0.15)
			_pop(w.pos, "Caught! +10", Color("#c08aff"))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		target = event.position


func _interact() -> void:
	if talking or talk_lock > 0.0:
		return
	if preshow > 0.0:
		for g in guests:
			if not g.chatted and g.trip in ["mingle", "chatting"] and david.distance_to(g.pos) < REACH + 10:
				_chat(g)
				return
	if glitch and david.distance_to(_screen_center()) < REACH + 40:
		glitch = false
		Audio.sfx("tv_fixed", -6.0)
		_say("TV fixed!")
		return
	if _karen_here() and david.distance_to(karen.pos) < REACH:
		karen.leaving = true
		Audio.sfx("swing", -8.0)
		_say("Karen stomps off!")
		return
	if not tots.is_empty() and not tots.leaving and david.distance_to(tots.pos) < REACH + 20:
		_treat()
		return
	if not crows.is_empty() and not crows.leaving and not staged and david.distance_to(_cell_center(crows.cell)) < REACH + 10:
		crows.leaving = true
		Audio.sfx("caw", -10.0, 0.1)
		_pop(_cell_center(crows.cell) + Vector2(0, -60), "Shoo!", UI.ACCENT)
		return
	if david.distance_to(WOODPILE) < REACH and not carrying:
		if int(Game.resources.wood) > 0:
			Game.resources.wood = int(Game.resources.wood) - 1
			carrying = true
			Audio.sfx("log", -8.0)
			_say("Grabbed a log (%d wood left)" % int(Game.resources.wood))
		else:
			_say("Out of wood! Gather more tomorrow.")
		return
	if carrying and david.distance_to(_cell_center(Game.fire_cell())) < REACH:
		carrying = false
		fuel = min(100.0, fuel + 28.0)
		Audio.sfx("log", -4.0, 0.15)
		_pop(_cell_center(Game.fire_cell()) + Vector2(0, -50), "Too hot!" if fuel > 92.0 else "+Fire", Color("#ff6a3a") if fuel > 92.0 else UI.ACCENT)
		return
	for cell in candles:
		if candles[cell] <= 0.0 and david.distance_to(_cell_center(cell)) < REACH:
			candles[cell] = CANDLE_TIME
			Audio.sfx("candle", -8.0)
			_pop(_cell_center(cell) + Vector2(0, -50), "Lit!", UI.ACCENT)
			return
	for cell in tables:
		if david.distance_to(_cell_center(cell)) < REACH:
			_restock(cell)
			return


# ---------------------------------------------------------------- friends and sitting back

func _exit_tree() -> void:
	Engine.time_scale = 1.0


## David sits back and watches: time runs faster, and only the parts of the
## patio a friend looks after get handled. The rest is left to run its course.
func _set_watching(on: bool) -> void:
	if on == watching:
		return
	watching = on
	target = null
	Engine.time_scale = WATCH_SPEED if on else 1.0
	if on:
		var gaps := _unmanaged()
		_say("David sits back to enjoy the show. %s (%s or move to get up.)" % [
			"Your friends have everything covered!" if gaps.is_empty() else "Nobody's on: %s." % ", ".join(gaps), Settings.btn("confirm")])
	else:
		_say("Back on your feet.")


func _present() -> Array:
	return guests.map(func(g): return g.id)


## Whether an area can need looking after tonight (no crows before week 2, no candles without jack-o'-lanterns...).
func _area_live(area: String) -> bool:
	var ev := {"karen": "karen", "dogs": "dogs", "tv": "glitch", "crows": "crows", "tots": "tots", "wisps": "surge"}
	if ev.has(area):
		return Game.day >= int(Data.season.night_events[ev[area]].get("from_day", 1))
	match area:
		"snacks":
			return not Game.stock_cells("snack").is_empty()
		"drinks":
			return not Game.stock_cells("drink").is_empty()
		"candles":
			return not candles.is_empty()
	return true


func _live_areas() -> Array:
	return AREAS.filter(func(a): return _area_live(a[0]))


func _unmanaged() -> Array:
	var out: Array = []
	var here := _present()
	for a in _live_areas():
		if Game.helper_for(a[0], here) == "":
			out.append(a[1])
	return out


## Watching is its own reward: a happier David, and friends who make it more fun.
func _watch_bonus() -> float:
	if not watching:
		return 1.0
	var k := 1.1
	for area in ["laughs", "hype"]:
		var gid := Game.helper_for(area, _present())
		if gid != "":
			k += 0.3 if Game.is_best_friend(gid) else 0.15
	return k


func _best(area: String, here: Array) -> bool:
	var gid := Game.helper_for(area, here)
	return gid != "" and Game.is_best_friend(gid)


func _helpers(delta: float) -> void:
	var here := _present()
	var best_fire := _best("fire", here)
	_help("fire", fuel < (55.0 if best_fire else 45.0) and int(Game.resources.wood) > 0, here, delta, func():
		var logs := mini(2 if best_fire else 1, int(Game.resources.wood))
		Game.resources.wood = int(Game.resources.wood) - logs
		fuel = minf(100.0, fuel + 25.0 * logs)
		Audio.sfx("log", -6.0, 0.15)
		return logs)
	for kind in ["snack", "drink"]:
		var key := "candy" if kind == "snack" else "pumpkins"
		var low = null
		for cell in tables:
			if tables[cell].kind == kind and tables[cell].count <= 1:
				low = cell
		var area: String = kind + "s"
		var full := _best(area, here)
		_help(area, low != null and int(Game.resources[key]) > 0, here, delta, func():
			_restock(low)
			if full:
				while tables[low].count < tables[low].cap and int(Game.resources[key]) > 0:
					_restock(low)
			return 1)
	var perched: bool = not crows.is_empty() and not crows.leaving and crows.pos.distance_to(_cell_center(crows.cell) + Vector2(0, -34)) < 2.0
	_help("crows", perched, here, delta, func():
		crows.leaving = true
		if _best("crows", here):
			_no_more("crows")
		Audio.sfx("swing", -8.0)
		Audio.sfx("caw", -10.0, 0.1)
		return 1)
	_help("karen", _karen_here(), here, delta, func():
		karen.leaving = true
		if _best("karen", here):
			_no_more("karen")
		return 1)
	var loose := dogs.filter(func(d): return d.state == "loose")
	_help("dogs", not loose.is_empty(), here, delta, func():
		for d in dogs:
			d.state = "fleeing"
		if _best("dogs", here):
			_no_more("dogs")
		return 1)
	var own_candy := _best("tots", here)
	_help("tots", not tots.is_empty() and not tots.leaving and (own_candy or int(Game.resources.candy) > 0), here, delta, func():
		if own_candy:
			Game.resources.candy = int(Game.resources.candy) + 1   # his own candy: _treat takes it straight back
		_treat()
		return 1)
	_help("tv", glitch, here, delta, func():
		glitch = false
		Audio.sfx("tv_fixed", -6.0)
		return 1)
	var two := _best("wisps", here)
	_help("wisps", not wisps.is_empty(), here, delta, func():
		var n := mini(2 if two else 1, wisps.size())
		for i in n:
			wisps.pop_front()
		vibes += 5.0 * n
		Audio.sfx("wisp_catch", -6.0, 0.15)
		return n, 1.2)
	var out: Array = []
	for cell in candles:
		if candles[cell] <= 0.0:
			out.append(cell)
	var all_candles := _best("candles", here)
	_help("candles", not out.is_empty(), here, delta, func():
		var lit := out if all_candles else [out[0]]
		for cell in lit:
			candles[cell] = CANDLE_TIME
		Audio.sfx("candle", -8.0)
		return lit.size())


func _lose(key: String, amount: float) -> void:
	report.lost[key] = float(report.lost.get(key, 0.0)) + amount


## A best friend's way of dealing with something: it doesn't come back tonight.
func _no_more(kind: String) -> void:
	if ev_timers.has(kind):
		ev_timers[kind].left = 0


## One friend's job: once the problem has waited a moment (shorter for a best
## friend), they fix it. `fix` returns how many things it handled, for the report.
func _help(area: String, needed: bool, here: Array, delta: float, fix: Callable, wait: float = HELP_DELAY) -> void:
	if not needed:
		help_t.erase(area)
		return
	var gid := Game.helper_for(area, here)
	if gid == "":
		return
	if Game.is_best_friend(gid):
		wait = 0.5 if area == "tv" else minf(wait, 2.0)
	help_t[area] = float(help_t.get(area, wait)) - delta
	if help_t[area] > 0.0:
		return
	help_t.erase(area)
	var n = fix.call()
	var mine: Dictionary = report.helped.get(gid, {})
	mine[area] = int(mine.get(area, 0)) + (int(n) if n != null else 1)
	report.helped[gid] = mine
	for g in guests:
		if g.id == gid:
			_pop(g.pos + Vector2(0, -80), "%s %s" % [Data.guests[gid].name, HELP_SAYS[area]], Color("#9ee34a"))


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
	Audio.sfx("restock", -6.0)
	_pop(_cell_center(cell) + Vector2(0, -50), "Restocked!", UI.ACCENT)


func _auto_goal():
	if preshow > 0.0:
		for g in guests:
			if not g.chatted and g.trip == "chatting":
				return g.pos + Vector2(40, 0)
		return null
	if glitch:
		return _screen_center() + Vector2(0, 40)
	if _karen_here():
		return karen.pos
	for d in dogs:
		if d.state == "loose":
			return d.pos
	if staged:
		pass
	elif not tots.is_empty() and not tots.leaving and (int(Game.resources.candy) > 0 or tots.t < 6.0):
		return tots.pos + Vector2(40, 0)
	elif not wisps.is_empty():
		var best: Vector2 = wisps[0].pos
		for w in wisps:
			if w.pos.distance_to(david) < best.distance_to(david):
				best = w.pos
		return best
	elif not crows.is_empty() and not crows.leaving:
		return _cell_center(crows.cell) + Vector2(0, 30)
	if carrying:
		return _cell_center(Game.fire_cell())
	if fuel < 55.0 and int(Game.resources.wood) > 0:
		return WOODPILE
	for cell in candles:
		if candles[cell] <= 0.0:
			return _cell_center(cell)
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
	fuel -= 1.5 * maxf(0.3, 1.0 + Game.mod("fire_decay")) * delta
	for g in guests:
		if Data.guests[g.id].quirk == "firebug" and fuel < 40.0 and Game.rng.randf() < 0.15 * delta:
			fuel += 15.0
			_say("%s tossed something into the fire..." % Data.guests[g.id].name)
	fuel = clamp(fuel, 0.0, 100.0)
	if fuel < 20.0:
		_lose("cold_s", delta)


## Night events (Karen, the loose dogs, the TV glitch) run on timers: each
## waits a while before its first show, rests after it is dealt with, and
## has a cap per night that grows with the number of films.
func _event_timer(kind: String) -> Dictionary:
	var spec: Dictionary = Data.season.night_events[kind]
	var cap := 0
	if Game.day >= int(spec.get("from_day", 1)):
		var expect := float(spec.per_film) * films.size()
		cap = int(expect) + (1 if Game.rng.randf() < expect - int(expect) else 0)
	# --force-events=crows,tots (screenshot runs): those events show up right away
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--force-events=") and kind in a.substr(15).split(","):
			return {"t": 1.0, "left": 1}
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
	if karen.is_empty() and _event_due("karen", delta, pow(0.5, Game.count_mod("karen_rate"))):
		karen = {"pos": Vector2(10, 300), "leaving": false}
		Audio.sfx("karen", -9.0, 0.05)
		_say("Karen incoming!")
		if auto:
			print("AUTOTEST event=karen day=%d" % Game.day)
	if _karen_here():
		_lose("karen_s", delta)
		karen.pos = karen.pos.move_toward(_screen_center() + Vector2(-120, 80), 70.0 * delta)
	elif not karen.is_empty():
		# shooed: she storms back the way she came
		karen.pos += Vector2(-260, 30) * delta
		if karen.pos.x < -60.0:
			karen = {}
	if dogs.is_empty() and _event_due("dogs", delta, pow(0.5, Game.count_mod("dog_rate"))):
		for i in 2:
			dogs.append({"pos": Vector2(10, 480 + i * 40), "state": "loose", "eat_t": 2.0, "goal": Vector2.ZERO})
		Audio.sfx("bark", -9.0)
		_say("The dogs got out!")
		if auto:
			print("AUTOTEST event=dogs day=%d" % Game.day)
	for d in dogs.duplicate():
		if d.state == "loose" and calvin_pos != Vector2.ZERO and d.pos.distance_to(calvin_pos) < 170.0:
			d.state = "fleeing"
			Audio.sfx("beagle_bark", -8.0, 0.05)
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
					_lose("dog_snacks", 1)
	_later_events(delta)
	# an overloaded power strip makes the TV glitch sooner
	var overload: float = max(0.0, Game.power_use() - Game.power_supply())
	if not glitch and _event_due("glitch", delta, 1.0 + overload * 0.5):
		glitch = true
		Audio.sfx("glitch", -6.0, 0.0)
		_say("The TV glitched! Fix it at the screen.")


## The pests that join the nights as October goes on: crows from week 2,
## trick-or-treaters from week 3, and static wisps from week 4.
func _later_events(delta: float) -> void:
	if crows.is_empty() and not tables.is_empty() and _event_due("crows", delta, 1.0):
		var cells: Array = tables.keys()
		var cell: Vector2i = cells[Game.rng.randi_range(0, cells.size() - 1)]
		crows = {"cell": cell, "t": 3.0, "leaving": false, "pos": _cell_center(cell) + Vector2(-400, -260)}
		Audio.sfx("caw", -10.0, 0.1)
		_say("Crows! They're after the %s. Shoo them (%s at the table)." % ["snacks" if tables[cell].kind == "snack" else "cider", Settings.btn("interact")])
		if auto:
			print("AUTOTEST event=crows day=%d" % Game.day)
	if not crows.is_empty():
		var perch := _cell_center(crows.cell) + Vector2(0, -34)
		if crows.leaving:
			crows.pos += Vector2(260, -220) * delta
			if crows.pos.y < -60.0:
				crows = {}
		else:
			crows.pos = crows.pos.move_toward(perch, 260.0 * delta)
			if crows.pos.distance_to(perch) < 2.0:
				crows.t -= delta
				if crows.t <= 0.0:
					crows.t = 3.0
					var t: Dictionary = tables[crows.cell]
					if t.count > 0:
						t.count -= 1
						_lose("crow_snacks", 1)
						_pop(perch + Vector2(0, -30), "CAW", Color("#d6d0e0"))
						Audio.sfx("caw", -13.0, 0.1)
	if tots.is_empty() and _event_due("tots", delta, 1.0):
		tots = {"pos": GATE + Vector2(-60, 0), "t": TOT_PATIENCE, "leaving": false, "paid": false}
		Audio.sfx("doorbell", -6.0, 0.0)
		_say("Trick-or-treaters at the gate! Give them candy (%s) before they get ideas." % Settings.btn("interact"))
		if auto:
			print("AUTOTEST event=tots day=%d" % Game.day)
	if not tots.is_empty():
		if tots.leaving:
			tots.pos.x -= 160.0 * delta
			if tots.pos.x < -80.0:
				tots = {}
		else:
			tots.pos = tots.pos.move_toward(GATE + Vector2(50, 0), 90.0 * delta)
			tots.t -= 0.0 if staged else delta
			if tots.t <= 0.0:
				tots.leaving = true
				tp = true
				_lose("tp", 1)
				Audio.sfx("tp", -4.0)
				for g in guests:
					g.mood = maxf(0.0, g.mood - 8.0)
				_say("No treat? TRICK! They TP'd the yard. Everyone's a little grumpy.")
	if wisps.is_empty() and not guests.is_empty() and _event_due("surge", delta, 1.0):
		for i in 4:
			var g: Dictionary = guests[Game.rng.randi_range(0, guests.size() - 1)]
			wisps.append({"pos": _screen_center() + Vector2(Game.rng.randf_range(-200, 200), 30), "id": g.id, "wob": Game.rng.randf() * TAU})
		_say("A static surge! Catch the wisps before they reach your guests.")
		Audio.sfx("static_surge", -6.0, 0.0)
		if auto:
			print("AUTOTEST event=surge day=%d" % Game.day)
	for w in wisps.duplicate():
		var target_g = null
		for g in guests:
			if g.id == w.id:
				target_g = g
		if target_g == null:
			wisps.erase(w)
			continue
		var goal: Vector2 = target_g.pos + Vector2(0, -30)
		w.pos = w.pos.move_toward(goal, (6.0 if staged else 45.0) * delta) + Vector2(sin(anim_t * 3.0 + w.wob), 0) * 0.8
		if w.pos.distance_to(goal) < 18.0:
			wisps.erase(w)
			target_g.mood = maxf(0.0, target_g.mood - 10.0)
			_lose("wisp_hits", 1)
			_pop(goal + Vector2(0, -20), "-10", Color("#ff7fbf"))


func _treat() -> void:
	if int(Game.resources.candy) <= 0:
		_say("No candy left for the kids! They're getting restless...")
		return
	Game.resources.candy = int(Game.resources.candy) - 1
	tots.leaving = true
	tots.paid = true
	Audio.sfx("gift", -8.0)
	vibes += 12.0
	for g in guests:
		g.mood = minf(100.0, g.mood + 5.0)
	_pop(tots.pos + Vector2(0, -60), "Happy Halloween! +12", UI.ACCENT)


func _guests(delta: float) -> void:
	var film := _film()
	var moods := {}
	var hungry := _empty("snack")
	var thirsty := _empty("drink")
	runner_t -= delta
	for g in guests.duplicate():
		var gd: Dictionary = Data.guests[g.id]
		g.jump = maxf(0.0, float(g.get("jump", 0.0)) - delta)
		g.want_t -= delta
		if g.want == "" and g.want_t <= 0.0:
			var has_drinks := not Game.stock_cells("drink").is_empty()
			g.want = "drink" if has_drinks and Game.rng.randf() < 0.45 else "snack"
			g.wait = 0.0
		_trip(g, gd, delta)
		var ctx := {
			"seated": g.seat != null, "fire": fuel,
			"hungry": g.want == "snack" and hungry, "thirsty": g.want == "drink" and thirsty,
			"candles": _lit_candles(), "karen": _karen_here(), "glitch": glitch, "next_to_pair": _next_to_pair(g),
		}
		if ctx.hungry or ctx.thirsty:
			_lose("hungry_s", delta)
		g.mood = clamp(g.mood + Game.mood_rate(g.id, film, ctx) * delta, 0.0, 100.0)
		if g.mood <= 0.0:
			guests.erase(g)
			left_tonight.append(g.id)
			Game.hurt_loyalty(g.id)
			_say("%s stormed off!" % gd.name)
			continue
		moods[g.id] = g.mood
	vibe_rate = Game.vibes_rate(moods, film) if not glitch else 0.0
	vibe_rate *= _watch_bonus()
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
			var cell = _stocked(g.want, g)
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
			_guest_step(g, g.dest, delta)
			if g.pos.distance_to(g.dest) < 2.0:
				g.trip = "waiting"
		"waiting":
			# at the table: take it if there's any, else wait for a restock
			g.wait += delta
			var t: Dictionary = tables[g.tcell]
			if t.count >= 1:
				t.count = max(0, t.count - n)
				g.mood = minf(100.0, g.mood + 20.0)
				var gain := 8.0 * (1.0 + Game.mod("vibes"))
				vibes += gain
				_pop(g.pos + Vector2(0, -70), "Yum! +%d" % int(gain), Color("#9ee34a"))
				Audio.sfx("yum", -10.0, 0.15)
				g.want = ""
				g.want_t = Game.rng.randf_range(12, 24)
				g.trip = "back"
			elif g.wait > 12.0:
				_give_up(g)
				g.trip = "back"
		"back":
			_guest_step(g, g.home, delta)
			if g.pos.distance_to(g.home) < 2.0:
				g.pos = g.home
				g.trip = ""


func _sitting(g: Dictionary) -> bool:
	return g.seat != null and g.trip == ""


# ---------------------------------------------------------------- night life

func _pop(pos: Vector2, text: String, color: Color) -> void:
	pops.append({"pos": pos, "text": text, "color": color, "t": 1.4})


func _fx(delta: float) -> void:
	for p in pops:
		p.t -= delta
		p.pos.y -= 28.0 * delta
	pops = pops.filter(func(p): return p.t > 0.0)
	var fc := _cell_center(Game.fire_cell()) + Vector2(0, CELL / 2.0 - 30)
	if fuel > 5.0 and Game.rng.randf() < delta * fuel / 6.0:
		embers.append({"pos": fc + Vector2(Game.rng.randf_range(-10, 10), 0), "vel": Vector2(Game.rng.randf_range(-15, 15), Game.rng.randf_range(-80, -45)), "t": Game.rng.randf_range(0.5, 1.2)})
	for e in embers:
		e.t -= delta
		e.pos += e.vel * delta
	embers = embers.filter(func(e): return e.t > 0.0)
	if bat.x < -50.0 and Game.rng.randf() < delta / 14.0:
		bat = Vector2(-40, Game.rng.randf_range(60, 150))
	if bat.x > -50.0:
		bat.x += 110.0 * delta
		if bat.x > 1320.0:
			bat = Vector2(-100, -100)


## Latecomers walk in from the gate one by one during the first film.
func _arrivals(delta: float) -> void:
	if arrivals.is_empty():
		return
	arrive_t -= delta
	if arrive_t <= 0.0:
		var g: Dictionary = arrivals.pop_front()
		guests.append(g)
		arrive_t = 2.0
		_pop(GATE + Vector2(0, -70), "%s is here!" % Data.guests[g.id].name, UI.TEXT)


## Before the first film: guests arrive and mingle, David chats with them, and
## then everyone heads to their seats.
func _preshow(delta: float) -> void:
	preshow_t += delta
	_arrivals(delta)
	for g in guests:
		if g.trip == "mingle":
			_guest_step(g, g.dest, delta)
			if g.pos.distance_to(g.dest) < 2.0:
				g.trip = "chatting"
	var all_done := arrivals.is_empty()
	for g in guests:
		all_done = all_done and g.chatted
	# no clock runs out: David starts the film when the player says so, with a
	# nudge once everyone's been greeted (or the pre-show has gone on a while)
	if not preshow_ready and not talking and ((all_done and preshow_t > 4.0) or preshow_t > PRESHOW_NUDGE):
		preshow_ready = true
		var go := Settings.btn("confirm")
		_say(("Everyone's had a chance to catch up. Press %s when you're ready to start the show!" if all_done
			else "The crowd's getting restless. Press %s to start the show when you're ready.") % go)
		_pop(Vector2(640, 300), "Ready for the show? Press %s" % go, UI.ACCENT)
	if auto:
		if preshow_t >= PRESHOW_AUTO or (all_done and preshow_t > 3.0):
			_start_show()
	elif talk_lock <= 0.0 and Input.is_action_just_pressed("confirm"):
		_start_show()


## A how-to-play card, the first time; the night waits while it's open.
func _tip(key: String, text: String) -> void:
	var card := Settings.show_tip(self, key, text, func():
		talking = false
		talk_lock = 0.3)
	if card != null:
		talking = true


func _start_show() -> void:
	preshow = 0.0
	for g in arrivals:
		guests.append(g)
		g.pos = GATE
	arrivals.clear()
	for g in guests:
		g.trip = "back"
	_say("Now showing: %s" % _film().title)
	_tip("watch", "Showtime. Keep the fire fed from the woodpile, restock the tables, and deal with pests and Karen (%s). Or press %s to sit back and watch: time runs 3x faster, your friends handle their own jobs, and anything nobody covers goes unmanaged. The midnight summary shows how it went." % [Settings.btn("interact"), Settings.btn("confirm")])


func _chat(g: Dictionary) -> void:
	g.chatted = true
	g.mood = minf(100.0, g.mood + 15.0)
	var r := Game.chat_with(g.id)
	var gd: Dictionary = Data.guests[g.id]
	var text := "%s: +1 heart, brought %s" % [gd.name, UI.cost_text(r.gift)]
	if r.film != "":
		text += " and %s!" % Data.films[r.film].title
	# a one-on-one pop-up: their next conversation, then what they brought
	var convos: Array = Data.dialogue.get("guests", {}).get(g.id, [])
	var lines: Array = []
	if not convos.is_empty():
		var n := int(Game.affinity.get(g.id, 1)) - 1
		if n >= convos.size():
			# out of new chats: an earlier one, never the same twice in a row
			var last := int(Game.last_chat.get(g.id, -1))
			n = Game.rng.randi_range(0, convos.size() - 2)
			if n >= last:
				n += 1
		Game.last_chat[g.id] = n
		lines = convos[clampi(n, 0, convos.size() - 1)].duplicate()
	var gift := "%s hands you %s." % [gd.name, UI.cost_text(r.gift)]
	if r.film != "":
		gift += " And a tape: %s!" % Data.films[r.film].title
	lines.append({"who": "n", "text": gift + "  (+1 heart)"})
	var ab := Game.ability(g.id)
	if int(Game.affinity.get(g.id, 0)) == Game.FRIEND_AT and not ab.is_empty():
		lines.append({"who": "n", "text": "%s is now a friend! At night: %s." % [gd.name, str(ab.text).to_lower()]})
		if Settings.first_time("friends") and not auto:
			lines.append({"who": "n", "text": "Friends handle their own job during the movie, a few seconds after it comes up. Three more chats and they become a best friend, who steps in faster and does more."})
	elif int(Game.affinity.get(g.id, 0)) == Game.BEST_FRIEND_AT and not ab.is_empty():
		lines.append({"who": "n", "text": "%s is now a best friend! %s." % [gd.name, str(ab.get("best", ""))]})
	talking = true
	Audio.sfx("chat", -8.0)
	Dialogue.open(self, lines, gd.name, {"puppet": g.id}, func():
		talking = false
		talk_lock = 0.25
		Audio.sfx("gift", -8.0)
		_say(text)
		_pop(g.pos + Vector2(0, -80), "<3", Color("#ff7fbf")), auto)


## Jack-o'-lantern candles burn down; relight them (E) for a cozy glow.
func _candles(delta: float) -> void:
	for cell in candles:
		var was: float = candles[cell]
		candles[cell] = was - delta
		if was > 0.0 and candles[cell] <= 0.0:
			_pop(_cell_center(cell) + Vector2(0, -50), "Candle out!", Color("#ffb347"))


func _lit_candles() -> int:
	var n := 0
	for cell in candles:
		if candles[cell] > 0.0:
			n += 1
	return n


## The on-screen jump scare lands on the patio too: everyone screams, and
## happy guests love it.
func _scare_moment() -> void:
	if screamed == film_i or film_t / film_len < 0.75 or glitch:
		return
	screamed = film_i
	Audio.sfx("scare_hit", -3.0, 0.0)
	Audio.sfx("scream", -9.0, 0.1)
	var gain := 0.0
	for g in guests:
		if g.trip != "":
			continue
		var gd: Dictionary = Data.guests[g.id]
		var k: float = g.mood / 100.0 * (1.6 if gd.quirk == "jumpy" or gd.get("scaredy", false) else 1.0)
		gain += 6.0 * k
		g.jump = 0.5
		_pop(g.pos + Vector2(Game.rng.randf_range(-10, 10), -80), ["AAH!", "EEK!", "NOPE!", "WHOA!"][Game.rng.randi_range(0, 3)], Color("#ff7fbf"))
	gain *= 1.0 + Game.mod("vibes")
	vibes += gain
	_say("JUMP SCARE! The patio screams. +%d vibes" % int(gain))


func _give_up(g: Dictionary) -> void:
	g.want = ""
	g.want_t = Game.rng.randf_range(12, 24)
	g.mood = maxf(0.0, g.mood - 6.0)


## The best stocked table of a kind for a guest: close by, with plenty on it,
## and not already crowded by other guests heading there.
func _stocked(kind: String, who = null):
	var best = null
	var best_score := INF
	for cell in tables:
		if tables[cell].kind != kind or tables[cell].count <= 0:
			continue
		var score := 0.0
		if who != null:
			score += (who.pos as Vector2).distance_to(_cell_center(cell))
			for o in guests:
				if o != who and o.trip in ["going", "waiting"] and o.tcell == cell:
					score += 140.0
		score -= 12.0 * float(tables[cell].count)
		if score < best_score:
			best_score = score
			best = cell
	return best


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
	Engine.time_scale = 1.0
	var moods := []
	for g in guests:
		moods.append(g.mood)
	var avg := 0.0
	for m in moods:
		avg += m
	avg = avg / max(1, moods.size())
	Game.last_night = {"vibes": vibes, "films": films, "left": left_tonight, "avg_mood": avg, "report": report}
	Game.goto("tally")


# ---------------------------------------------------------------- drawing

func _setup_scene() -> void:
	## Layers, back to front: the yard and deck (lit), the screen and the Villain
	## Echo (glowing, unaffected by the dark), the people and props (lit), the HUD.
	layer_bg = Art.layer(self, _draw_bg)
	layer_screen = Art.layer(self, _draw_screen, true)
	# the picture, then the Villain Echo looming over it
	pic_layer = Node2D.new()
	pic_layer.use_parent_material = true
	pic_layer.draw.connect(_draw_picture.bind(pic_layer))
	layer_screen.add_child(pic_layer)
	echo_layer = Node2D.new()
	echo_layer.use_parent_material = true
	echo_layer.draw.connect(_draw_echo.bind(echo_layer))
	layer_screen.add_child(echo_layer)
	layer_world = Art.layer(self, _draw_world)
	hud = Art.hud(self, _draw_hud)
	var dark := CanvasModulate.new()
	dark.color = Color(0.46, 0.24, 0.36) if toll_night else Color(0.34, 0.29, 0.5)
	add_child(dark)
	fire_light = Art.light(self, _cell_center(Game.fire_cell()) + Vector2(0, -10), Color("#ff9a4a"), 360, 1.3)
	screen_light = Art.light(self, _screen_center() + Vector2(0, 90), Color("#cfd8ff"), 520, 0.55)
	Art.light(self, WOODPILE + Vector2(-40, -90), Color("#ffd9a0"), 220, 0.8)  # the back-door porch light
	for cell in Game.patio:
		var bid: String = Game.patio[cell]
		var spec: Array = {"jack_o_lantern": [Color("#ffa040"), 150.0, 1.0], "string_lights": [Color("#fff1b8"), 190.0, 0.9],
			"heat_lamp": [Color("#ff6a3a"), 200.0, 1.0], "static_shrine": [Color("#b070ff"), 170.0, 1.1],
			"neon_sign": [Color("#ff5aa0"), 200.0, 1.0], "static_antenna": [Color("#b070ff"), 190.0, 1.1], "popcorn_machine": [Color("#ffd25a"), 130.0, 0.8]}.get(bid, [])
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
	# edge slots for gear and decor: flagstones along the house wall and the fence
	for cell in Game.edge_cells():
		var r := Rect2(ORIGIN + Vector2(cell) * CELL, Vector2(CELL, CELL)).grow(-6)
		n.draw_rect(r, Color(0.08, 0.07, 0.1, 0.35))
		n.draw_rect(r, Color(1, 1, 1, 0.12), false, 2)
	Art.sprite(n, "patio/woodpile", WOODPILE + Vector2(0, 26), 0.9)
	if halloween:
		for i in 6:
			Art.sprite(n, "patio/jack_o_lantern", Vector2(36 + i * 44, 186 + (i % 2) * 6), 0.42)
			Art.sprite(n, "patio/jack_o_lantern", Vector2(1244 - i * 44, 186 + (i % 2) * 6), 0.42)


func _pic_rect() -> Rect2:
	var cols := int(Data.grid.cols)
	var base := Vector2(_screen_center().x, ORIGIN.y - 6)
	return Rect2(base + Vector2(-cols * CELL / 2.0 + 6, -134), Vector2(cols * CELL - 12, 100))


func _draw_screen(n: Node2D) -> void:
	Art.sprite(n, "patio/screen", Vector2(_screen_center().x, ORIGIN.y - 6))


func _draw_picture(n: Node2D) -> void:
	var pic := _pic_rect()
	if glitch:
		n.draw_rect(pic, Color("#101018"))
		for k in 22:
			var yy := pic.position.y + fmod(k * 37.0 + anim_t * 400.0, pic.size.y)
			n.draw_rect(Rect2(pic.position.x, yy, pic.size.x, 2 + k % 3), Color(1, 1, 1, 0.15 + 0.1 * (k % 4)))
		UI.title(n, "~ STATIC ~  press %s at the screen" % Settings.btn("interact"), pic.get_center() + Vector2(0, 8), 24, Color.WHITE, true)
	elif intermission > 0.0:
		n.draw_rect(pic, Color("#1a1420"))
		UI.title(n, "INTERMISSION", pic.get_center() + Vector2(0, 10), 30, UI.ACCENT, true)
	elif preshow > 0.0:
		ScreenFilm.draw(n, pic, _film(), 0.0, anim_t, lead)
		n.draw_rect(pic, Color(0, 0, 0, 0.35))
		UI.title(n, "COMING UP: " + str(_film().title), pic.get_center() + Vector2(0, 10), 24, UI.ACCENT, true)
	else:
		ScreenFilm.draw(n, pic, _film(), film_t / film_len, anim_t, lead)
		n.draw_rect(Rect2(pic.position, Vector2(pic.size.x * film_t / film_len, 3)), Color(1, 1, 1, 0.4))


func _draw_echo(n: Node2D) -> void:
	# the Static's Villain Echo looms over the screen, sharper as vibes climb
	var echo: float = clamp(vibe_rate / max(1.0, float(guests.size())), 0.0, 1.0)
	var arche: String = _film().get("echo", "static")
	var name := "echoes/" + arche if Art.has("echoes/" + arche) else "echoes/static"
	var wob := Vector2(sin(anim_t * 1.7) * 6.0, sin(anim_t * 1.1) * 4.0)
	if toll_night:
		# on a Toll Night the Static leans in: bigger, redder and harder to ignore
		echo = maxf(echo, 0.45)
		Art.sprite(n, name, Vector2(_screen_center().x, ORIGIN.y - 46) + wob * 1.6, 0.65 + 0.3 * echo, Color(1, 0.75, 0.75, 0.2 + 0.45 * echo))
		return
	Art.sprite(n, name, Vector2(_screen_center().x, ORIGIN.y - 36) + wob, 0.5 + 0.25 * echo, Color(1, 1, 1, 0.1 + 0.4 * echo))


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
				var dark: bool = candles.has(cell) and candles[cell] <= 0.0
				Art.sprite(n, "patio/" + Game.patio[cell], _cell_center(cell) + Vector2(0, CELL / 2.0 - 8), 1.0,
					Color(0.45, 0.4, 0.5) if dark else Color.WHITE)
				UI.level_pips(n, _cell_center(cell) + Vector2(CELL * 0.32, CELL / 2.0 - 16), Game.level_of(cell))
			"fire":
				var fc := _cell_center(Game.fire_cell()) + Vector2(0, CELL / 2.0 - 12)
				Art.sprite(n, "patio/fire_pit", fc)
				if fuel > 1.0:
					Art.sprite(n, "patio/flames_%d" % (int(anim_t * 9.0) % 3), fc + Vector2(0, -32), 0.35 + fuel / 100.0 * 0.75)
			"guest":
				var g: Dictionary = it[2]
				var seated := _sitting(g)
				var walking: bool = g.trip in ["going", "back", "mingle"]
				var feet: Vector2 = g.pos + (Vector2(0, 8) if seated else Vector2(0, 26))
				feet.y -= sin(float(g.get("jump", 0.0)) / 0.5 * PI) * 18.0
				var happy: float = clampf((g.mood - 60.0) / 40.0, 0.0, 1.0)
				Art.puppet(n, g.id, feet, 0.62, {"t": anim_t + g.pos.x * 0.01, "sit": seated, "walk": 1.0 if walking else 0.0,
					"facing": -1.0 if walking and g.dest.x < g.pos.x and g.trip in ["going", "mingle"] or walking and g.home.x < g.pos.x and g.trip == "back" else 1.0,
					"cheer": happy * (0.5 + 0.5 * sin(anim_t * 4.0)) * 0.6, "squash": -0.03 * happy * sin(anim_t * 8.0)})
			"karen":
				Art.puppet(n, "karen", karen.pos + Vector2(0, 24), 0.68, {"t": anim_t * (2.0 if karen.leaving else 1.0), "walk": 1.0,
					"facing": -1.0 if karen.leaving else 1.0})
			"dog":
				var d: Dictionary = it[2]
				Art.critter(n, "dog", d.pos - Vector2(0, 10), 0.62, anim_t + d.pos.y * 0.01, d.state == "fleeing")
			"calvin":
				var alert := false
				for d in dogs:
					alert = alert or d.state == "loose"
				Art.sprite_xy(n, ("pests/beagle_%d" % (int(anim_t * 8.0) % 2) if alert or not Art.has("pests/beagle_sit") else "pests/beagle_sit"), calvin_pos,
					Vector2(-0.55, 0.55 * (1.0 + 0.02 * sin(anim_t * 2.0))))
			"david":
				Art.puppet(n, "david", david + Vector2(0, 26), 0.7, {"t": anim_t, "walk": 1.0 if david_moving else 0.0,
					"facing": david_facing, "head": "head_scared" if (glitch or _karen_here()) else ""})
				if carrying:
					Art.sprite(n, "patio/log", david + Vector2(0, -50), 0.9)


## A fuel bar under the fire pit: yellow when roaring, red and blinking when
## it's about to go out.
func _draw_fire_meter(n: Node2D) -> void:
	var fc := _cell_center(Game.fire_cell()) + Vector2(0, CELL / 2.0 + 6)
	var r := Rect2(fc + Vector2(-38, 0), Vector2(76, 12))
	var k := clampf(fuel / 100.0, 0.0, 1.0)
	var low := k < 0.25
	if low and int(anim_t * 4.0) % 2 == 0:
		n.draw_rect(r.grow(3), Color("#ff3a2a"))
	n.draw_rect(r, UI.INK)
	var col := Color("#ff3a2a").lerp(Color("#ff9a2a"), clampf(k * 2.0, 0.0, 1.0)).lerp(Color("#ffe066"), clampf(k * 2.0 - 1.0, 0.0, 1.0))
	n.draw_rect(Rect2(r.position + Vector2(2, 2), Vector2((r.size.x - 4) * k, r.size.y - 4)), col)
	UI.text(n, "FIRE %d%%%s" % [int(fuel), "  add wood!" if low else ""], fc + Vector2(0, 30), 13, col if low else UI.TEXT, true, true)


## A VCR-style counter in the corner: which film, and how long it has left.
func _draw_film_clock(n: Node2D) -> void:
	var r := Rect2(1096, 54, 168, 62)
	UI.card(n, r, Color("#101018"))
	var left := maxf(0.0, film_len - film_t)
	var label := "INTERMISSION" if intermission > 0.0 else "FILM %d/%d" % [film_i + 1, films.size()]
	if preshow > 0.0:
		var met := 0
		for g in guests:
			met += 1 if g.get("chatted", false) else 0
		UI.text(n, "PRE-SHOW · %d/%d greeted" % [met, guests.size() + arrivals.size()], r.position + Vector2(r.size.x / 2.0, 20), 13, UI.QUIET, true)
		var pulse := 0.6 + 0.4 * absf(sin(anim_t * 3.0)) if preshow_ready else 1.0
		UI.title(n, "%s: SHOWTIME" % Settings.btn("confirm").to_upper(), r.position + Vector2(r.size.x / 2.0, 50), 19,
			Color(UI.ACCENT, pulse) if preshow_ready else UI.QUIET, true)
		return
	UI.text(n, label, r.position + Vector2(r.size.x / 2.0, 20), 14, UI.QUIET, true)
	var col := Color("#7cf2a0") if left > 10.0 else Color("#ffb347")
	UI.title(n, "%d:%02d LEFT" % [int(left) / 60, int(left) % 60], r.position + Vector2(r.size.x / 2.0, 50), 24, col, true)
	n.draw_rect(Rect2(r.position + Vector2(8, r.size.y - 7), Vector2((r.size.x - 16) * film_t / film_len, 3)), col)
	_draw_watch_card(n)


## Under the film clock: the sit-back button, and while watching, who covers what.
func _draw_watch_card(n: Node2D) -> void:
	if auto:
		return
	var x := 1096.0
	if not watching:
		var r := Rect2(x, 122, 168, 28)
		UI.card(n, r, Color("#101018"))
		UI.text(n, "%s: SIT BACK & WATCH" % Settings.btn("confirm").to_upper(), r.position + Vector2(84, 19), 12, UI.QUIET, true)
		return
	var here := _present()
	var areas := _live_areas()
	var r := Rect2(x, 122, 168, 40 + areas.size() * 15)
	UI.card(n, r, Color("#101018"))
	UI.text(n, "WATCHING  x%d" % int(WATCH_SPEED), r.position + Vector2(84, 18), 14, Color(UI.ACCENT, 0.7 + 0.3 * absf(sin(anim_t))), true)
	UI.text(n, "%s or move to get up" % Settings.btn("confirm"), r.position + Vector2(84, 32), 10, UI.QUIET, true)
	for i in areas.size():
		var gid := Game.helper_for(areas[i][0], here)
		var y := r.position.y + 50 + i * 15
		UI.text(n, areas[i][1], Vector2(x + 8, y), 11, UI.TEXT)
		UI.text(n, Data.guests[gid].name if gid != "" else "unmanaged", Vector2(x + 96, y), 11,
			Color("#9ee34a") if gid != "" else Color("#ff8a6a"), false)


func _draw_hud(n: Node2D) -> void:
	UI.hud_bar(n, Rect2(0, 0, 1280, 46))
	UI.title(n, Game.day_name("NIGHT"), Vector2(16, 34), 24, UI.ACCENT)
	UI.text(n, "Vibes %d  (+%.1f/s)" % [int(vibes), vibe_rate], Vector2(140, 31), 18, Color("#c08aff"), false, true)
	UI.res_icons(n, Vector2(420, 14), Game.resources, Game.RESOURCE_KEYS)
	for g in guests:
		var gd: Dictionary = Data.guests[g.id]
		var top: Vector2 = g.pos + Vector2(0, -70 if _sitting(g) else -60)
		n.draw_rect(Rect2(top + Vector2(-20, 0), Vector2(40, 7)), UI.INK)
		n.draw_rect(Rect2(top + Vector2(-19, 1), Vector2(38 * g.mood / 100.0, 5)), Color("#ff5a5a").lerp(Color("#9ee34a"), g.mood / 100.0))
		if preshow > 0.0 and g.trip == "chatting":
			var b := top + Vector2(0, -22)
			if g.chatted:
				UI.title(n, "<3", b, 20, Color("#ff7fbf"), true)
			else:
				UI.text(n, "E: chat", b, 15, UI.ACCENT, true, true)
		if g.want != "":
			var b := top + Vector2(26, -14)
			n.draw_circle(b, 17, Color("#f6e7cf"))
			n.draw_arc(b, 17, 0, TAU, 20, UI.INK, 3)
			Art.sprite(n, "pickups/candy" if g.want == "snack" else "patio/cider_cauldron", b + Vector2(0, 11), 0.3 if g.want == "snack" else 0.22)
	for cell in tables:
		UI.text(n, "%d/%d" % [tables[cell].count, tables[cell].cap], _cell_center(cell) + Vector2(0, 40), 13, UI.TEXT, true, true)
	UI.text(n, "WOOD x%d" % int(Game.resources.wood), WOODPILE + Vector2(0, 48), 14, UI.TEXT, true, true)
	_draw_fire_meter(n)
	for e in embers:
		n.draw_circle(e.pos, 2.5, Color("#ffb347", clampf(e.t, 0.0, 1.0)))
	if bat.x > -50.0:
		var flap := sin(anim_t * 18.0) * 6.0
		n.draw_polyline(PackedVector2Array([bat + Vector2(-14, -6 - flap), bat + Vector2(-6, 1), bat, bat + Vector2(6, 1),
			bat + Vector2(14, -6 - flap)]), UI.INK, 4.0)
		n.draw_circle(bat, 4.0, UI.INK)
	_draw_later_events(n)
	for p in pops:
		UI.title(n, p.text, p.pos, 20, Color(p.color, clampf(p.t / 0.5, 0.0, 1.0)), true)
	_draw_film_clock(n)
	if toll_night or halloween:
		var banner := "HAPPY HALLOWEEN · the Static is hungry tonight" if halloween else "TOLL NIGHT · The Static is watching"
		var bc := Color("#ffb347") if halloween else Color("#ff5a5a")
		UI.card(n, Rect2(380, 52, 520, 30), Color(UI.INK, 0.8))
		UI.title(n, banner, Vector2(640, 74), 18, Color(bc, 0.75 + 0.25 * sin(anim_t * 3.0)), true)
	if _karen_here():
		UI.title(n, "KAREN!", karen.pos + Vector2(0, -76), 20, Color("#ff7fbf"), true)
	if message_t > 0.0 or intermission > 0.0:
		UI.text(n, message, Vector2(640, 704), 20, UI.ACCENT, true, true)


## Crows, trick-or-treaters, TP and static wisps, drawn on the HUD layer so
## they read against the dark yard.
func _draw_later_events(n: Node2D) -> void:
	if tp:
		for i in 7:
			var x := ORIGIN.x - 40 + i * 120
			var pts := PackedVector2Array()
			for k in 9:
				pts.append(Vector2(x + k * 15, ORIGIN.y - 8 + sin(k * 0.9 + i) * 10 + k * k * 0.6))
			n.draw_polyline(pts, Color(1, 1, 1, 0.75), 5.0)
	if not crows.is_empty():
		for k in 3:
			var p: Vector2 = crows.pos + Vector2((k - 1) * 30, (k % 2) * 6)
			var flying: bool = crows.leaving or crows.pos.distance_to(_cell_center(crows.cell) + Vector2(0, -34)) > 2.0
			var flap := sin(anim_t * 20.0 + k) * 7.0 if flying else 0.0
			var hop := 0.0 if flying else absf(sin(anim_t * 6.0 + k * 1.7)) * -4.0
			p.y += hop
			if Art.has("pests/crow_perch"):
				# painted crows: flapping on the way in and out (to the right), perched while they peck
				if flying:
					Art.sprite(n, "pests/crow_%d" % (int(anim_t * 10.0 + k) % 2), p + Vector2(0, 14), 0.42)
				else:
					Art.sprite(n, "pests/crow_perch", p + Vector2(0, 12), 0.38, Color.WHITE, k == 1)
				continue
			n.draw_circle(p, 8.0, Color("#15101c"))
			n.draw_circle(p + Vector2(7, -6), 5.0, Color("#15101c"))
			n.draw_colored_polygon(PackedVector2Array([p + Vector2(11, -7), p + Vector2(18, -5), p + Vector2(11, -4)]), Color("#f2c14e"))
			n.draw_circle(p + Vector2(8, -7), 1.5, Color("#fff1b8"))
			n.draw_polyline(PackedVector2Array([p + Vector2(-12, -4 - flap), p + Vector2(-2, -2), p + Vector2(4, -4 - flap * 0.6)]), Color("#2a2234"), 4.0)
	if not tots.is_empty():
		for k in 3:
			var p: Vector2 = tots.pos + Vector2(k * 26 - 26, (k % 2) * 8 - 4)
			p.y += sin(anim_t * 5.0 + k) * 2.0
			var col: Color = [Color("#f6f2ff"), Color("#f28a1e"), Color("#9ee34a")][k]
			n.draw_colored_polygon(PackedVector2Array([p + Vector2(-12, 0), p + Vector2(-10, -26), p + Vector2(0, -36), p + Vector2(10, -26),
				p + Vector2(12, 0), p + Vector2(6, -4), p + Vector2(0, 0), p + Vector2(-6, -4)]), col)
			n.draw_circle(p + Vector2(-4, -24), 2.5, UI.INK)
			n.draw_circle(p + Vector2(4, -24), 2.5, UI.INK)
			n.draw_rect(Rect2(p + Vector2(8, -14), Vector2(10, 10)), Color("#e06d10"))
		if not tots.leaving:
			var b: Vector2 = tots.pos + Vector2(0, -56)
			UI.title(n, "TRICK OR TREAT!", b, 16, UI.ACCENT, true)
			n.draw_rect(Rect2(b + Vector2(-36, 6), Vector2(72, 6)), UI.INK)
			n.draw_rect(Rect2(b + Vector2(-35, 7), Vector2(70 * tots.t / TOT_PATIENCE, 4)), Color("#ff5a5a").lerp(Color("#9ee34a"), tots.t / TOT_PATIENCE))
	for w in wisps:
		var p: Vector2 = w.pos
		var r := 9.0 + sin(anim_t * 9.0 + float(w.wob)) * 2.0
		n.draw_circle(p, r + 6.0, Color(0.69, 0.44, 1.0, 0.25))
		n.draw_circle(p, r, Color("#c08aff"))
		n.draw_circle(p, r * 0.45, Color("#f6f2ff"))
		for k in 3:
			n.draw_rect(Rect2(p + Vector2(-14 + k * 9, 10 + k * 4), Vector2(6, 2)), Color("#c9b6d9", 0.6))
