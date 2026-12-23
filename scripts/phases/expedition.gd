extends Node2D
## Day phase: one neighborhood room. Gather piles, fight pests, find a film,
## meet a guest near the exit, and get home before sunset.

const W := 1280.0                 # one screen
const LEVEL_W := W * 3.0          # the gathering level: three screens, scrolled
const H := 720.0
const TOP := 70.0
# On a boss day a closed-in arena sits past the level's end, its own screen:
# David walks through the gate at the end of the level and can't go back.
var arena_x := LEVEL_W
var world_w := LEVEL_W            # how far right the outing goes
var exit_x := LEVEL_W - 70.0      # walk past this to head home
var in_arena := false
var fade_t := 0.0
var gate_t := 0.0          # fading to black at the arena gate, before stepping through
var intro_t := 0.0         # the boss holds still while its title card shows
var win_t := 0.0           # the victory card after a boss falls
var leave_t := 0.0         # fading out on the way home
var leave_how := ""
const GATE_FADE := 0.7
const ARENA_FADE_IN := 1.0
const LEAVE_FADE := 0.9
const AGGRO := 430.0              # pests chase David once he's this close

var zone: Dictionary
var player := Vector2(90, 400)
var facing := Vector2.RIGHT
var hp := 3
var max_hp := 3
var speed := 215.0   # Quick Feet / Static Sprint favors make him faster
var iframes := 0.0
var dodge_t := 0.0
var step_t := 0.0
var step_i := 0
var boss_heard := false
var boss_phase_heard := 0
var dodge_cd := 0.0
var swing_t := 0.0
var charge_t := 0.0     # how long attack has been held since the last swing
var big_t := 0.0        # a charged swing is sweeping
const CHARGE_TIME := 0.6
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
var cam: Camera2D
# survivor-style favors from the Static (see data/favors.json)
var orbit_a := 0.0
var bat_buddy := Vector2.ZERO
var bat_t := 0.0
var bat_target: Dictionary = {}
var volley_t := 0.0
var shots: Array = []             # candy corn in flight: {pos, vel, t}
var bursts: Array = []            # static crackles: {pos, t}
var safe_t := 0.0                 # seconds since David last got hurt
var fx: Array = []                # little effects: {kind, pos, t, life, col, vel}
var arena: Node2D                 # boss drawing, in the boss's own screen coordinates
var started := false
var picker: CanvasLayer
# every day lays the outing out differently: which lead-in screen comes first,
# how the piles are spread, the weather and where the landmarks stand
var panels := ["_a", "_b"]
var pattern := "scattered"
var weather := "clear"
var landmarks: Array = []         # {pos, kind, r}: David walks around these
var solids: Array = []            # footprints nobody walks through: {e: Rect2 of an ellipse} or {r: Rect2}
var clusters: Array = []
var wx: Array = []                # weather particles, in screen space
var aggro := AGGRO
var arena_seen := false
var arena_card_t := 0.0
var stuck_t := 0.0
var later: Array = []             # messages waiting their turn at the bottom of the screen
const PATTERNS := ["scattered", "clusters", "trail", "edges"]
const FLOOR_TOP := TOP + 180.0     # the painted scenery along the top edge stays clear of loot
var floor_top := FLOOR_TOP        # a painted level strip can say its open ground starts lower ("floor")
const FLOOR_BOTTOM := H - 60.0
const PILE_GAP := 64.0             # piles never sit on top of each other
const TALL := ["dead_tree", "lamp_post", "patio/scarecrow", "signpost", "birdhouse", "corn_shock", "pumpkin_display"]
const WEATHER_NOTE := {
	"clear": "", "fog": "Fog rolled in. Pests won't spot you until you're close.",
	"drizzle": "A cold drizzle. Pests are sluggish today.", "windy": "Windy! The gusts blew extra stuff around.",
}
const LANDMARK_R := {
	"parked_car": 95.0, "giant_pumpkin": 70.0, "leaf_pile": 62.0, "trash_cans": 52.0, "bench": 56.0,
	"boulder": 52.0, "old_well": 46.0, "stump": 36.0, "wheelbarrow": 50.0, "dead_tree": 28.0,
	"lamp_post": 14.0, "mailbox": 16.0, "news_box": 20.0, "patio/hay_bale": 36.0, "patio/scarecrow": 20.0,
	"patio/jack_o_lantern": 22.0, "pumpkin_display": 62.0, "patio/tombstone": 28.0, "bosses/grave_mound": 32.0,
	"apple_crate": 46.0, "apple_tub": 56.0, "mum_barrel": 34.0, "barrel": 30.0, "crates": 50.0, "corn_shock": 28.0,
	"signpost": 14.0, "birdhouse": 12.0, "plant_stand": 38.0, "watering_can": 26.0, "bistro_set": 54.0,
}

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
	daylight = float(Data.season.daylight_seconds) - week * float(Data.season.get("daylight_drop_per_week", 10)) + Game.mod("daylight")
	daylight = maxf(daylight, 120.0)   # November keeps getting darker, but never too short to play
	if Game.weekly():
		daylight += float(Game.loop().get("daylight_bonus", 0))   # the week's one big run: a longer day out
	time_left = daylight
	hud = Art.hud(self, _draw_hud)
	cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_right = int(world_w)
	cam.limit_top = 0
	cam.limit_bottom = int(H)
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	add_child(cam)
	cam.position = Vector2(player.x, H / 2.0)
	cam.make_current()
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
	UI.heading(root, "%s · WHERE TO TODAY?" % Game.day_name(), Vector2(80, 60), 46, UI.ACCENT)
	var first: Button = null
	var y := 160.0
	for z in open:
		var pests: Array = []
		for pid in z.pests:
			pests.append(Data.season.pests[pid].name)
		var loot: Array = z.loot.keys()
		loot.sort_custom(func(a, b): return int(z.loot[a]) > int(z.loot[b]))
		var b := UI.button(root, "%s\nMostly %s · watch for %s" % [z.name, ", ".join(loot.slice(0, 2)), " and ".join(pests)],
			Vector2(80, y), Vector2(700, 86), _pick_zone.bind(z), true)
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
	cam.limit_right = int(world_w)
	started = true
	Audio.zone(str(zone.id))
	_say(("%s: the week's supply run to %s. Bring back plenty, home by sunset!" if Game.weekly() else "%s: %s. Home by sunset!") % [Game.day_words().capitalize(), zone.name])
	if WEATHER_NOTE[weather] != "":
		later.append(WEATHER_NOTE[weather])
	if boss:
		later.append(str(boss.spec.intro))


func _bg_name(z: Dictionary) -> String:
	return "bg/" + str(z.get("bg", z.id))


func _set_bounds() -> void:
	var boss_day := Game.boss_today() != ""
	world_w = LEVEL_W + (W if boss_day else 0.0)
	exit_x = world_w - 70.0
	if boss_day:
		# a painted arena says where its right gate is
		exit_x = arena_x + float(_arena_spec().get("exit", W - 70.0))


## The open ground of a painted arena, in the arena's own coordinates (bosses stay on it).
func _arena_floor() -> Rect2:
	var sp := _arena_spec()
	if not sp.has("entry"):
		return Rect2(0, TOP, W - 70.0, H - TOP)
	var top := float(sp.get("top", 200)) + 30.0
	return Rect2(190.0, top, float(sp.exit) - 260.0, 580.0 - top)


func _arena_spec() -> Dictionary:
	return Data.solids.get("bg/arena_" + Game.boss_today(), {})


func _level_name() -> String:
	## One continuous painted strip for the whole level, when it exists.
	return "bg/level_" + str(zone.get("bg", zone.id))


func _plan_day(rng: RandomNumberGenerator) -> void:
	## Shuffle the lead-in screens, pick a pile pattern and the weather, and stand the landmarks up.
	_set_bounds()
	if rng.randf() < 0.5:
		panels = ["_b", "_a"]
	_painted_solids()
	pattern = PATTERNS[rng.randi_range(0, PATTERNS.size() - 1)]
	var wt: Dictionary = zone.get("weather", {"clear": 1})
	var total := 0
	for k in wt:
		total += int(wt[k])
	var roll := rng.randi_range(1, maxi(total, 1))
	for k in wt:
		roll -= int(wt[k])
		if roll <= 0:
			weather = k
			break
	if weather == "fog":
		aggro = AGGRO * 0.65
	for i in rng.randi_range(4, 6):
		clusters.append(Vector2(rng.randf_range(300, _floor_end() - 80), rng.randf_range(floor_top + 60, FLOOR_BOTTOM - 60)))
	var kinds: Array = zone.get("landmarks", [])
	if not kinds.is_empty():
		var want := rng.randi_range(7, 10)
		var tries := 0
		while landmarks.size() < want and tries < 200:
			tries += 1
			var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
			# tall pieces stand lower so they never poke into the HUD or the painted scenery
			var pos := Vector2(rng.randf_range(300, _floor_end() - 60), rng.randf_range(400.0 if kind in TALL else 290.0, H - 40))
			var ok := pos.distance_to(player) > 260.0 and not _blocked(pos, float(LANDMARK_R.get(kind, 30.0)) + 40.0)
			for lm in landmarks:
				if pos.distance_to(lm.pos) < 200.0:
					ok = false
			if ok:
				var r := float(LANDMARK_R.get(kind, 30.0))
				landmarks.append({"pos": pos, "kind": kind, "r": r})
				solids.append({"e": Rect2(pos - Vector2(r, r * 0.45), Vector2(r, r * 0.45) * 2.0)})
	for i in 70:
		wx.append(Vector2(rng.randf_range(0, W), rng.randf_range(0, H)))


func _painted_solids() -> void:
	## The buildings and props painted into today's screens are solid too.
	var names: Array = [_bg_name(zone) + panels[0], _bg_name(zone) + panels[1], _bg_name(zone)]
	var bid := Game.boss_today()
	if Data.solids.has(_level_name()):
		names = [_level_name()]
	if bid != "":
		names.append("bg/arena_" + bid)
		# the arena is walled in: nobody crosses its left wall, its bottom edge is a wall too
		solids.append({"r": Rect2(arena_x - 40.0, 0, 70.0, H)})
		solids.append({"r": Rect2(arena_x, H - 34.0, W, 34.0)})
	for i in names.size():
		var spec: Dictionary = Data.solids.get(names[i], {})
		var strip: bool = names[i] == _level_name()
		var sx := float(spec.get("sx", 1280.0 / 1200.0 if i < 2 and not strip else 1.0))   # code-drawn lead-ins are stretched to fit
		var ox := arena_x if names[i].begins_with("bg/arena_") else W * i
		if strip:
			ox = 0.0
			floor_top = maxf(FLOOR_TOP, float(spec.get("floor", FLOOR_TOP)))
		# the row of houses, hedges or shops along the top: a wall at David's feet
		solids.append({"r": Rect2(ox, 0, LEVEL_W if strip else W, float(spec.get("top", 200)))})
		for s in spec.get("solids", []):
			var r := Rect2(ox + float(s[1]) * sx, float(s[2]), float(s[3]) * sx, float(s[4]))
			if s[0] == "e":
				solids.append({"e": Rect2(Vector2(ox + float(s[1]) * sx, float(s[2])) - r.size, r.size * 2.0)})
			else:
				solids.append({"r": r})


func _push_out(pos: Vector2, pad: float) -> Vector2:
	## Move a foot position out of every solid, plus a little padding.
	for sd in solids:
		if sd.has("e"):
			var box: Rect2 = sd.e
			var c := box.get_center()
			var rx := box.size.x / 2.0 + pad
			var ry := box.size.y / 2.0 + pad * 0.45
			var d := pos - c
			var e := Vector2(d.x / rx, d.y / ry)
			if e.length() < 1.0:
				var n := e.normalized() if e.length() > 0.001 else Vector2.DOWN
				pos = c + Vector2(n.x * rx, n.y * ry)
		else:
			var box: Rect2 = sd.r.grow(pad)
			if box.has_point(pos):
				var gaps := [pos.x - box.position.x, box.end.x - pos.x, pos.y - box.position.y, box.end.y - pos.y]
				var m: float = gaps.min()
				match gaps.find(m):
					0: pos.x = box.position.x
					1: pos.x = box.end.x
					2: pos.y = box.position.y
					3: pos.y = box.end.y
	return pos


func _add_overlay() -> void:
	## A painted light layer (lamp glow, haze, canopy) added over the outing's screens.
	var name := "overlay/" + str(zone.id)
	if not Art.has(name) or Art.has(_level_name()):   # the old per-screen light layer doesn't fit a level strip
		return
	var o := Node2D.new()
	o.z_index = 20
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	o.material = mat
	o.draw.connect(func():
		for i in 3:
			Art.frame(o, name, Rect2(W * i, 0, W, H), Color(1, 1, 1, 0.55)))
	add_child(o)


func _floor_end() -> float:
	## Where the gathering ground stops: before the arena on a boss day.
	return LEVEL_W - 160.0


func _build_room() -> void:
	var rng := Game.rng
	_plan_day(rng)
	_add_overlay()
	var loot: Dictionary = zone.loot
	var bag: Array = []
	for k in loot:
		for i in int(loot[k]):
			bag.append(k)
	var count := rng.randi_range(26, 32) + (4 if weather == "windy" else 0)
	for i in count:
		var kind: String = bag[rng.randi_range(0, bag.size() - 1)]
		piles.append({"pos": _free_spot(rng), "kind": kind, "amount": rng.randi_range(1, 2)})
	var week := int((Game.day - 1) / 7)
	var n := mini(8 + week * 4 + rng.randi_range(0, 3), 26)
	var bid := Game.boss_today()
	if bid != "":
		boss = boss_types.get(bid, BossBlackMatt).new(bid, Data.season.bosses[bid], Game.rng)
		n = 6  # the boss is the main threat today
		arena = Node2D.new()
		arena.position = Vector2(arena_x, 0)
		arena.draw.connect(_draw_arena)
		add_child(arena)
	for i in n:
		var pid: String = zone.pests[rng.randi_range(0, zone.pests.size() - 1)]
		var pos := _free_spot(rng, true)
		while pos.distance_to(player) < 500:
			pos = _free_spot(rng, true)
		_add_pest(pid, pos)
	var fid := Game.random_unowned_film()
	if fid != "":
		film_drop = {"pos": _free_spot(rng), "id": fid}
	var cands := Game.guest_candidates()
	if not cands.is_empty():
		var gid: String = cands[rng.randi_range(0, cands.size() - 1)]
		# on a boss day the guest waits outside the arena's far gate, seen once the boss is down
		var gp := Vector2(exit_x - 90, rng.randf_range(300, 600) if bid == "" else 400.0)
		for t in 20:
			if not _blocked(gp + Vector2(0, 26), 30.0):
				break
			gp.y = rng.randf_range(300, 600)
		guest = {"pos": gp, "id": gid, "joined": false, "waiting": bid != ""}


func _add_pest(pid: String, pos: Vector2) -> void:
	var p: Dictionary = Data.season.pests[pid]
	var pace := (0.9 + minf(Game.day, 20.0) * 0.02) * (0.88 if weather == "drizzle" else 1.0)
	pace *= 1.0 + 0.06 * Game.nov_week()   # Endless November: pests get quicker every week
	pests.append({"pos": pos, "kind": pid, "hp": int(p.hp), "speed": float(p.speed) * pace,
		"color": Color(p.color), "drop": p.drop, "hit_t": 0.0})


func _free_spot(rng: RandomNumberGenerator, anywhere: bool = false) -> Vector2:
	## A spot on open ground, spread by today's pattern (pests ignore the pattern).
	var pos := Vector2.ZERO
	for t in 20:
		var x := rng.randf_range(200, _floor_end())
		pos = Vector2(x, rng.randf_range(floor_top, FLOOR_BOTTOM))
		if not anywhere:
			match pattern:
				"clusters":
					var c: Vector2 = clusters[rng.randi_range(0, clusters.size() - 1)]
					pos = c + Vector2(rng.randf_range(-110, 110), rng.randf_range(-70, 70))
				"trail":
					pos.y = 400.0 + sin(x / 420.0 + clusters[0].x) * 190.0 + rng.randf_range(-60, 60)
				"edges":
					pos.y = rng.randf_range(floor_top, floor_top + 90) if rng.randf() < 0.5 else rng.randf_range(FLOOR_BOTTOM - 110, FLOOR_BOTTOM)
		pos.x = clampf(pos.x, 200.0, _floor_end())
		pos.y = clampf(pos.y, floor_top, FLOOR_BOTTOM)
		if not _blocked(pos, 26.0) and (anywhere or not _crowded(pos)):
			break
	return pos


func _crowded(pos: Vector2) -> bool:
	for p in piles:
		if pos.distance_to(p.pos) < PILE_GAP:
			return true
	return not film_drop.is_empty() and pos.distance_to(film_drop.pos) < PILE_GAP


func _blocked(pos: Vector2, pad: float) -> bool:
	return _push_out(pos, pad) != pos


func _say(s: String) -> void:
	message = s
	message_t = 3.0


func _process(delta: float) -> void:
	if leave_t > 0.0:
		# heading home: the screen fades out before the next phase (or the boss's parting scene)
		leave_t -= delta
		queue_redraw()
		hud.queue_redraw()
		if leave_t <= 0.0:
			_finish_now(leave_how)
		return
	if done or not started:
		return
	if gate_t > 0.0:
		# at the arena gate: a beat of black, then David steps through
		gate_t -= delta
		hud.queue_redraw()
		if gate_t <= 0.0:
			_enter_arena()
		return
	anim_t += delta
	time_left -= delta
	cam.position = Vector2(player.x, H / 2.0)
	# the light warms, then dims, as sunset gets close
	var sun := clampf(time_left / daylight, 0.0, 1.0)
	dusk.color = Color(1, 1, 1).lerp(Color(1.0, 0.72, 0.55), clampf(1.0 - sun * 2.0, 0.0, 1.0)).lerp(Color(0.55, 0.42, 0.65), clampf(0.25 - sun, 0.0, 0.25) * 4.0)
	message_t -= delta
	if message_t <= 0.0 and not later.is_empty():
		_say(later.pop_front())
	arena_card_t -= delta
	fade_t -= delta
	win_t -= delta
	iframes -= delta
	dodge_t -= delta
	dodge_cd -= delta
	swing_t -= delta
	big_t -= delta
	_move(delta)
	_combat(delta)
	_powers(delta)
	_tick_fx(delta)
	_boss(delta)
	_pickups()
	if time_left <= 0.0:
		_finish("late")
	elif player.x >= exit_x:
		_finish("home")
	queue_redraw()
	hud.queue_redraw()


func _input_dir() -> Vector2:
	if auto:
		return _auto_dir()
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


func _auto_dir() -> Vector2:
	## Autotest pilot: grab the nearest pile, talk to the guest, then head home.
	var target := Vector2(exit_x + 20, player.y)
	if not film_drop.is_empty() and not in_arena and time_left > daylight * 0.3:
		target = film_drop.pos
	elif not piles.is_empty() and not in_arena and time_left > daylight * (0.6 if boss != null else 0.45) and hp > 1:
		var best: Dictionary = piles[0]
		for p in piles:
			if p.pos.distance_to(player) < best.pos.distance_to(player):
				best = p
		target = best.pos
	elif _boss_live():
		target = _world(boss.auto_target(_local(player)))
		var away: Vector2 = boss.hazard_dodge(_local(player))
		if away != Vector2.INF:
			target = _world(away)   # the bot steps off a hazard that's about to go off
		if boss.auto_interact(_local(player)):
			if not boss.uses_candy():
				facing = (_world(boss.pos) - player).normalized()
			_boss_interact()
	elif not guest.is_empty() and not guest.joined and not guest.get("waiting", false):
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
			Audio.sfx("dodge", -10.0)
			if Game.mod("dodge_burst") > 0.0:
				var burst := Game.mod("dodge_burst")
				bursts.append({"pos": player, "t": 0.35, "r": 110.0 + 30.0 * (burst - 1.0)})
				for p in pests:
					if p.pos.distance_to(player) < 110.0 + 30.0 * (burst - 1.0):
						_hurt_pest(p, (p.pos - player).normalized())
						p.hp -= int(burst) - 1   # stacked Static Steps hit harder
			dodge_cd = 0.8 * maxf(0.3, 1.0 + Game.mod("dodge_cd"))
			iframes = 0.3
	if dodge_t > 0.0:
		s *= 2.8
	if in_arena and boss != null:
		s *= boss.hazard_slow(_local(player))   # soaked, or tangled in tape
	var was := player
	player += dir * s * delta
	_walk_around(dir, s * delta)
	if auto and moving:
		# the autotest pilot sidesteps if a landmark has it pinned
		stuck_t = stuck_t + delta if player.distance_to(was) < s * delta * 0.3 else 0.0
		if stuck_t > 0.4:
			player += Vector2(0, -1 if player.y > H / 2.0 else 1) * s * delta * 2.0
	step_t -= delta * (2.0 if dodge_t > 0.0 else 1.0)
	if moving and step_t <= 0.0:
		step_t = 0.3
		step_i = 1 - step_i
		Audio.sfx("step_%d" % step_i, -16.0, 0.1)
	player.x = clamp(player.x, arena_x + 40.0 if in_arena else 20.0, world_w)
	if boss != null and not in_arena and player.x >= LEVEL_W - 50.0:
		player.x = LEVEL_W - 50.0
		if gate_t <= 0.0:
			gate_t = GATE_FADE
			Audio.sfx("boss_appear", -12.0, 0.0)
	elif boss == null:
		player.x = minf(player.x, world_w)
	player.y = clamp(player.y, TOP + 20, H - 20)
	if (Input.is_action_just_pressed("interact") or auto) and not guest.is_empty() and not guest.joined and not guest.get("waiting", false):
		if player.distance_to(guest.pos) < 70:
			_invite()
			Audio.sfx("chat", -6.0)
			return
	if Input.is_action_just_pressed("interact") and _boss_live():
		_boss_interact()


func _enter_arena() -> void:
	## Through the gate at the end of the level into the boss's closed-in arena.
	in_arena = true
	arena_seen = true
	arena_card_t = 3.2
	fade_t = ARENA_FADE_IN
	intro_t = 1.6
	player = _arena_entry(player.y)
	cam.limit_left = int(arena_x)
	cam.reset_smoothing()
	for p in pests.duplicate():
		if p.pos.x < arena_x:
			pests.erase(p)   # the level's pests stay behind the gate


func _arena_entry(y: float) -> Vector2:
	## Where David steps in through the arena's left gate: the open ground nearest his row.
	var e: Array = _arena_spec().get("entry", [110, y])
	var ex := arena_x + float(e[0])
	var ey := float(e[1])
	var best := Vector2(ex, 440.0)
	for dy in range(0, 400, 16):
		for sgn in [1.0, -1.0]:
			var p := Vector2(ex, clampf(ey + dy * sgn, TOP + 120.0, H - 60.0))
			if not _blocked(p + Vector2(0, 26), 10.0):
				return p
	return best


func _walk_around(dir: Vector2, step: float) -> void:
	## Everything solid has a footprint at its base: slide David's feet around it.
	var feet := player + Vector2(0, 26)
	var out := _push_out(feet, 0.0)
	if out != feet and dir.dot((out - feet).normalized()) < -0.7:
		# walking straight into it: slip round the side instead of stopping dead
		var n := (out - feet).normalized()
		var side := n.orthogonal()
		if side.dot(Vector2(1, 0.2)) < 0.0:
			side = -side
		out = _push_out(out + side * step, 0.0)
	player = out - Vector2(0, 26)


func _boss_live() -> bool:
	return boss != null and not boss.defeated


func _candy_left() -> int:
	return int(haul.get("candy", 0)) + int(Game.resources.get("candy", 0))


func _boss_interact() -> void:
	## E during a boss: toss candy for Black Matt, the flashlight for the Groundskeeper.
	if not boss.uses_candy():
		boss.interact(_local(player), facing)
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
	boss.interact(_local(player), facing)


func _boss(delta: float) -> void:
	if boss == null:
		return
	candy_cd -= delta
	lock_note_t -= delta
	arena.queue_redraw()
	if not in_arena:
		return  # the boss waits in its own arena, past the gate at the end of the level
	if not boss_heard:
		boss_heard = true
		Audio.boss(boss.id)
		Audio.sfx("boss_appear", -4.0, 0.0)
	if boss.phase != boss_phase_heard:
		if boss_phase_heard > 0:
			Audio.sfx("boss_phase", -4.0, 0.0)
		boss_phase_heard = boss.phase
	if intro_t > 0.0:
		intro_t -= delta   # the boss sizes David up while its name is on screen
		return
	boss.update(delta, _local(player), _arena_floor())
	boss.update_hazards(delta, _local(player), _arena_floor())
	for e in boss.pop_events():
		_say(e)
		if boss.id == "black_matt" and (e == "*whistle*" or e.begins_with("Calvin")):
			Audio.sfx("beagle_bark", -8.0, 0.05)
	for sp in boss.pop_spawns():
		_add_pest(sp.kind, _world(sp.pos))
	if boss.rewind_to != null:
		player = _world(boss.rewind_to)
		boss.rewind_to = null
	if iframes <= 0.0 and (boss.contact_damage(_local(player)) or boss.hazard_damage(_local(player))):
		hp -= 1
		Audio.sfx("hurt", -4.0)
		iframes = 1.0
		_say("Ouch! %d health left" % hp)
		if hp <= 0:
			_finish("knocked_out")
			return
	if boss.defeated and not boss_paid:
		boss_paid = true
		win_t = 3.2
		Audio.sfx("boss_down", -3.0, 0.0)
		Audio.phase("expedition")
		Game.bosses_beaten.append(boss.id)
		if boss.spec.has("pet") and not Game.pets.has(boss.spec.pet):
			Game.pets.append(boss.spec.pet)
		for k in boss.spec.reward:
			haul[k] = int(haul.get(k, 0)) + int(boss.spec.reward[k])
		if not guest.is_empty() and guest.get("waiting", false):
			guest.waiting = false
			later.append("%s was waiting outside the gate! Go say hi (%s)." % [Data.guests[guest.id].name, Settings.btn("interact")])
		var extra := Game.random_unowned_film()
		if extra != "" and extra != found_film:
			Game.library.append(extra)
			boss_film = extra
	if _boss_live() and player.x > exit_x - 40.0:
		player.x = exit_x - 40.0
		if lock_note_t <= 0.0:
			lock_note_t = 3.0
			_say(boss.lock_note())


## Boss scripts work in one screen's coordinates; the arena is the last screen.
## World position to HUD (screen) position.
func _screen(v: Vector2) -> Vector2:
	return v - cam.get_screen_center_position() + Vector2(W, H) / 2.0


func _local(v: Vector2) -> Vector2:
	return v - Vector2(arena_x, 0)


func _world(v: Vector2) -> Vector2:
	return v + Vector2(arena_x, 0)


func _draw_arena() -> void:
	if boss == null:
		return
	boss.draw_hazards(arena, anim_t)   # on the ground, under everyone
	var items: Array = boss.draw_items(anim_t, _local(player))
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		it[1].call(arena)
	boss.draw_over(arena, anim_t)


func _pest_near(r: float) -> bool:
	for p in pests:
		if p.pos.distance_to(player) < r:
			return true
	return false


func _combat(delta: float) -> void:
	var attack: bool = Input.is_action_just_pressed("attack") or (auto and (_pest_near(80.0) or (_boss_live() and boss.auto_attack(_local(player)))))
	# hold attack after a swing to charge a big one; let go once it's ready
	if not auto and Input.is_action_pressed("attack"):
		var was := charge_t
		charge_t += delta
		if was < CHARGE_TIME and charge_t >= CHARGE_TIME:
			Audio.sfx("power_rise", -14.0, 0.0)
	elif charge_t > 0.0:
		if charge_t >= CHARGE_TIME:
			_big_swing()
		charge_t = 0.0
	if attack and swing_t <= -0.25:
		swing_t = 0.15
		Audio.sfx("swing", -9.0, 0.12)
		var reach := 1.0 + Game.mod("reach")
		var hit_center := player + facing * 40.0 * reach
		if auto and _boss_live() and boss.auto_attack(_local(player)):
			hit_center = player + (_world(boss.pos) - player).normalized() * 40.0
		elif auto:
			for p in pests:
				if p.pos.distance_to(player) < 80:
					hit_center = player + (p.pos - player).normalized() * 40.0
					break
		if _boss_live() and boss.hit(_local(hit_center), 62.0):
			Audio.sfx("hit", -2.0)
			_say("Hit! (%d/%d)" % [boss.hp, boss.max_hp])
		for p in pests:
			if p.pos.distance_to(hit_center) < 55.0 * reach:
				_hurt_pest(p, (p.pos - player).normalized())
	for p in pests.duplicate():
		if p.hp <= 0:
			pests.erase(p)
			_poof(p.pos + Vector2(0, -10))
			Audio.sfx("pest_pop", -8.0)
			haul[p.drop] = int(haul.get(p.drop, 0)) + 1
			_say("+1 %s" % p.drop)
			continue
		p.hit_t -= delta
		if p.hit_t <= 0.0:
			if p.pos.distance_to(player) < aggro:
				var slow := _chill() if p.pos.distance_to(player) < _chill_r() else 1.0
				p.pos += (player - p.pos).normalized() * p.speed * slow * delta
			else:
				# idle: a slow wobble in place until David comes near
				p.pos += Vector2(sin(anim_t * 0.9 + p.pos.y), cos(anim_t * 0.7 + p.pos.x)) * 18.0 * delta
			p.pos = _push_out(p.pos, 14.0)
		if p.pos.distance_to(player) < 30 and iframes <= 0.0:
			hp -= 1
			Audio.sfx("hurt", -4.0)
			safe_t = 0.0
			iframes = 1.0
			_say("Ouch! %d health left" % hp)
			if hp <= 0:
				_finish("knocked_out")
				return


## A charged swing: a full circle around David with a longer reach, two hits
## on every pest it catches and a harder shove.
func _big_swing() -> void:
	big_t = 0.3
	swing_t = 0.0
	Audio.sfx("swing_big", -5.0, 0.05)
	var r := 105.0 * (1.0 + Game.mod("reach"))
	if _boss_live() and boss.hit(_local(player + Vector2(0, -10)), r):
		Audio.sfx("hit", 0.0)
		_say("Charged hit! (%d/%d)" % [boss.hp, boss.max_hp])
	for p in pests:
		if p.pos.distance_to(player) < r:
			_hurt_pest(p, (p.pos - player).normalized() * 1.6)
			p.hp -= 1
	for i in 10:
		_spark(player + Vector2.from_angle(TAU * i / 10.0) * r * 0.7 + Vector2(0, -20), Color("#c08aff"), 2)


func _hurt_pest(p: Dictionary, push: Vector2) -> void:
	p.hp -= 1
	p.hit_t = 0.15
	Audio.sfx("hit", -4.0)
	p.pos += push * 40.0
	_spark(p.pos + Vector2(0, -20), Color("#fff1b8"), 6)


## Effects: hit sparks, poofs when a pest goes down, pickup sparkles.
func _spark(at: Vector2, col: Color, n: int) -> void:
	for i in n:
		var a := Game.rng.randf_range(0, TAU)
		fx.append({"kind": "spark", "pos": at, "vel": Vector2.from_angle(a) * Game.rng.randf_range(120, 260), "t": 0.0, "life": 0.35, "col": col})


func _poof(at: Vector2) -> void:
	for i in 6:
		var a := TAU * i / 6.0
		fx.append({"kind": "puff", "pos": at + Vector2.from_angle(a) * 10.0, "vel": Vector2.from_angle(a) * 60.0, "t": 0.0, "life": 0.45, "col": Color("#e8e0f0")})


func _sparkle(at: Vector2, kind: String) -> void:
	fx.append({"kind": "ring", "pos": at, "vel": Vector2.ZERO, "t": 0.0, "life": 0.4, "col": UI.RES_COLORS.get(kind, UI.ACCENT)})
	fx.append({"kind": "icon", "pos": at, "vel": Vector2(0, -90), "t": 0.0, "life": 0.7, "col": Color.WHITE, "name": "pickups/" + kind})


func _tick_fx(delta: float) -> void:
	for f in fx:
		f.t += delta
		f.pos += f.vel * delta
		f.vel *= 0.9
	fx = fx.filter(func(f): return f.t < f.life)


func _draw_fx() -> void:
	for f in fx:
		var k: float = f.t / f.life
		match f.kind:
			"spark":
				var d: Vector2 = f.vel.normalized() * 10.0 * (1.0 - k)
				draw_line(f.pos - d, f.pos + d, Color(f.col, 1.0 - k), 4.0)
			"puff":
				draw_circle(f.pos, 10.0 + 14.0 * k, Color(f.col, 0.8 * (1.0 - k)))
				draw_arc(f.pos, 10.0 + 14.0 * k, 0, TAU, 16, Color(UI.INK, 0.5 * (1.0 - k)), 2.0)
			"ring":
				draw_arc(f.pos, 12.0 + 40.0 * k, 0, TAU, 24, Color(f.col, 1.0 - k), 5.0 * (1.0 - k) + 1.0)
			"icon":
				Art.sprite(self, f.name, f.pos, 0.6, Color(1, 1, 1, 1.0 - k * k))


## The Static's outing favors: orbiting pumpkins, the bat, candy corn,
## the second-wind heart.
func _powers(delta: float) -> void:
	var orbits := int(Game.mod("orbit"))
	orbit_a += delta * 3.2
	for i in orbits:
		var op := _orbit_pos(i, orbits)
		for p in pests:
			if p.get("orbit_cd", 0.0) <= 0.0 and p.pos.distance_to(op) < 34.0:
				_hurt_pest(p, (p.pos - player).normalized())
				p.orbit_cd = 0.6
	for p in pests:
		p.orbit_cd = float(p.get("orbit_cd", 0.0)) - delta
	if Game.mod("bat") > 0.0:
		bat_t -= delta
		if bat_target.is_empty() or not pests.has(bat_target):
			bat_target = {}
			if bat_t <= 0.0:
				var best := 360.0
				for p in pests:
					if p.pos.distance_to(player) < best:
						best = p.pos.distance_to(player)
						bat_target = p
		var home := player + Vector2(-30, -90)
		var goal: Vector2 = bat_target.pos if not bat_target.is_empty() else home
		bat_buddy = bat_buddy.move_toward(goal, 520.0 * delta) if bat_buddy != Vector2.ZERO else home
		if not bat_target.is_empty() and bat_buddy.distance_to(bat_target.pos) < 20.0:
			_hurt_pest(bat_target, (bat_target.pos - player).normalized())
			bat_target = {}
			bat_t = 2.0 / Game.mod("bat")   # every extra Bat Buddy makes it swoop more often
	if Game.mod("volley") > 0.0:
		volley_t -= delta
		if volley_t <= 0.0:
			for p in pests:
				if p.pos.distance_to(player) < 400.0:
					shots.append({"pos": player + Vector2(0, -30), "vel": (p.pos - player).normalized() * 520.0, "t": 0.9})
					volley_t = 2.5 / Game.mod("volley")
					break
	for sh in shots.duplicate():
		sh.t -= delta
		sh.pos += sh.vel * delta
		for p in pests:
			if p.pos.distance_to(sh.pos + Vector2(0, 20)) < 30.0:
				_hurt_pest(p, sh.vel.normalized())
				sh.t = 0.0
				break
		if sh.t <= 0.0:
			shots.erase(sh)
	for b in bursts.duplicate():
		b.t -= delta
		if b.t <= 0.0:
			bursts.erase(b)
	safe_t += delta
	if Game.mod("regen") > 0.0 and hp < max_hp and safe_t >= 20.0 / Game.mod("regen"):
		hp += 1
		safe_t = 0.0
		_say("Second wind! +1 heart")
		Audio.sfx("favor", -6.0)


## Chill Aura: each one slows pests more and reaches farther.
func _chill() -> float:
	var n := Game.mod("slow_aura")
	return 1.0 if n <= 0.0 else maxf(0.25, 0.6 * pow(0.75, n - 1.0))


func _chill_r() -> float:
	var n := Game.mod("slow_aura")
	return 0.0 if n <= 0.0 else 170.0 + 40.0 * (n - 1.0)


func _orbit_pos(i: int, n: int) -> Vector2:
	return player + Vector2(0, -24) + Vector2.from_angle(orbit_a + TAU * i / maxf(1.0, n)) * 78.0


func _pickups() -> void:
	var bonus := int(Game.mod("gather"))
	var magnet := Game.mod("magnet")
	for p in piles:
		if magnet > 0.0 and p.pos.distance_to(player) < 34.0 + magnet * 2.0:
			p.pos = p.pos.move_toward(player, 240.0 * get_process_delta_time())
	for p in piles.duplicate():
		if p.pos.distance_to(player) < 34.0 + magnet:
			piles.erase(p)
			var n: int = int(p.amount) + bonus
			haul[p.kind] = int(haul.get(p.kind, 0)) + n
			_sparkle(p.pos, p.kind)
			Audio.sfx("pickup", -8.0, 0.15)
			_say("+%d %s" % [n, p.kind])
	if not film_drop.is_empty() and film_drop.pos.distance_to(player) < 34:
		found_film = film_drop.id
		Audio.sfx("pickup_big", -4.0)
		_say("Found a film: %s" % Data.films[found_film].title)
		film_drop = {}


func _invite() -> void:
	guest.joined = true
	var g: Dictionary = Data.guests[guest.id]
	_say("%s is coming tonight! (loves %s)" % [g.name, g.genre])


func _finish(how: String) -> void:
	## Starts the fade home; the outing wraps up once the screen is dark.
	if leave_how != "":
		return
	leave_how = how
	leave_t = LEAVE_FADE


func _finish_now(how: String) -> void:
	done = true
	var factor := 1.0
	var note := "Made it home before sunset."
	if how == "late":
		factor = 0.75
		note = "Sunset caught David out: dropped a quarter of the haul running home."
	elif how == "knocked_out":
		factor = 0.5
		note = "Knocked out! David limps home with half the haul."
	if Game.weekly():
		factor *= float(Game.loop().get("haul_factor", 1.0))   # a whole week's supplies in one trip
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
		print("AUTOTEST boss=%s beaten=%s hp=%d/%d how=%s x=%d t=%d pests=%d" % [boss.id, boss.defeated, boss.hp, boss.max_hp, how, player.x, time_left, pests.size()])
	Game.last_outing = {"how": how, "note": note, "got": got, "joined": joined, "film": found_film}
	var scene: Dictionary = Data.dialogue.get("bosses", {}).get(boss.id if boss != null else "", {})
	if boss != null and boss.defeated and not scene.is_empty():
		# a short scene with the beaten boss before heading home
		var looks := {"black_matt": {"puppet": "matt", "extra": "pests/beagle_0"}, "gourd_king": {"sprite": "bosses/gourd_king", "scale": 2.0},
			"be_kind_rewind": {"sprite": "bosses/rewinder", "scale": 2.2}, "groundskeeper": {"puppet": "groundskeeper"}}
		var look: Dictionary = looks.get(boss.id, {})
		look["color"] = Color(str(boss.spec.get("color", "#c08aff")))
		Dialogue.open(self, scene.lines, str(scene.name), look, func(): Game.goto("build"), auto)
		return
	Game.goto("build")


func _draw() -> void:
	if not started:
		Art.frame(self, "bg/culdesac", Rect2(0, 0, W, H))
		return
	var bg := _bg_name(zone)
	if Art.has(_level_name()):
		Art.frame(self, _level_name(), Rect2(0, 0, LEVEL_W, H))
	else:
		Art.frame(self, bg + panels[0], Rect2(0, 0, W, H))
		Art.frame(self, bg + panels[1], Rect2(W, 0, W, H))
		Art.frame(self, bg, Rect2(W * 2.0, 0, W, H))
	if boss != null:
		var an := "bg/arena_" + boss.id
		if boss.defeated and Art.has(an + "_open"):
			an += "_open"
		Art.frame(self, an, Rect2(arena_x, 0, W, H))
	# everything that stands on the lawn is drawn back to front
	var items: Array = []
	for p in piles:
		items.append([p.pos.y + 14.0, "pile", p])
	if not film_drop.is_empty():
		items.append([film_drop.pos.y + 14.0, "tape", film_drop])
	if not guest.is_empty() and not guest.get("waiting", false):
		items.append([guest.pos.y + 26.0, "guest", guest])
	for p in pests:
		items.append([p.pos.y, "pest", p])
	for lm in landmarks:
		items.append([lm.pos.y, "landmark", lm])
	items.append([player.y + 26.0, "david", null])
	items.sort_custom(func(a, b): return a[0] < b[0])
	for it in items:
		match it[1]:
			"pile":
				var p: Dictionary = it[2]
				# loot sits on a soft glowing ring and bobs, so it never reads as scenery
				var glow := 0.5 + 0.5 * sin(anim_t * 4.0 + p.pos.x)
				draw_set_transform(p.pos + Vector2(0, 12), 0.0, Vector2(1.0, 0.4))
				draw_circle(Vector2.ZERO, 24.0, Color(1.0, 0.92, 0.55, 0.18 + 0.12 * glow))
				draw_arc(Vector2.ZERO, 24.0, 0, TAU, 28, Color(1.0, 0.95, 0.7, 0.55 + 0.3 * glow), 2.5)
				draw_set_transform(Vector2.ZERO)
				Art.sprite(self, "pickups/" + p.kind, p.pos + Vector2(0, 8 - 4.0 * glow), 1.0 + 0.04 * sin(anim_t * 3.0 + p.pos.x))
			"landmark":
				var lm: Dictionary = it[2]
				var nm: String = lm.kind if "/" in lm.kind else "landmarks/" + lm.kind
				Art.sprite(self, nm, lm.pos)
			"tape":
				Art.sprite(self, "pickups/tape", film_drop.pos + Vector2(0, 14 + 3 * sin(anim_t * 4.0)))
			"guest":
				var g: Dictionary = Data.guests[guest.id]
				Art.puppet(self, guest.id, guest.pos + Vector2(0, 26), 0.8, {"t": anim_t + 1.7, "facing": -1.0, "cheer": 0.6 if guest.joined else 0.0})
			"pest":
				var p: Dictionary = it[2]
				Art.critter(self, p.kind, p.pos, 0.75, anim_t + p.pos.x * 0.013, player.x < p.pos.x and p.kind != "feral_inflatable",
					Color.WHITE, p.pos.distance_to(player) < aggro, maxf(0.0, p.hit_t))
			"boss":
				it[2].call(self)
			"david":
				var alpha := 1.0 if iframes <= 0.0 or int(iframes * 10) % 2 == 0 else 0.35
				Art.puppet(self, "david", player + Vector2(0, 26), 0.8, {"t": anim_t, "walk": 1.0 if moving else 0.0,
					"facing": -1.0 if facing.x < -0.1 else 1.0, "tint": Color(1, 1, 1, alpha), "head": "head_scared" if hp <= 1 else ""})
	for i in int(Game.mod("orbit")):
		Art.sprite(self, "patio/jack_o_lantern", _orbit_pos(i, int(Game.mod("orbit"))) + Vector2(0, 16), 0.6)
	if Game.mod("bat") > 0.0 and bat_buddy != Vector2.ZERO:
		var flap := sin(anim_t * 20.0) * 7.0
		draw_polyline(PackedVector2Array([bat_buddy + Vector2(-16, -6 - flap), bat_buddy + Vector2(-6, 1), bat_buddy,
			bat_buddy + Vector2(6, 1), bat_buddy + Vector2(16, -6 - flap)]), UI.INK, 4.0)
		draw_circle(bat_buddy, 5.0, Color("#3a2a4a"))
	for sh in shots:
		var d: Vector2 = sh.vel.normalized()
		draw_colored_polygon(PackedVector2Array([sh.pos + d * 10.0, sh.pos + d.orthogonal() * 6.0, sh.pos - d.orthogonal() * 6.0]), Color("#ffb347"))
	for b in bursts:
		draw_arc(b.pos + Vector2(0, -20), float(b.get("r", 110.0)) * (1.0 - b.t / 0.35) + 10.0, 0, TAU, 28, Color("#b070ff", b.t / 0.35), 5.0)
	if Game.mod("slow_aura") > 0.0:
		draw_arc(player + Vector2(0, 10), _chill_r(), 0, TAU, 40, Color("#96d0e3", 0.18), 3.0)
	_draw_fx()
	if charge_t > 0.15:
		# charging: a ring that fills, then pulses once it's ready
		var k := clampf(charge_t / CHARGE_TIME, 0.0, 1.0)
		var ready := k >= 1.0
		var col := Color("#c08aff") if ready else Color(1, 0.95, 0.75, 0.7)
		draw_arc(player + Vector2(0, -20), 46.0 + (sin(anim_t * 18.0) * 3.0 if ready else 0.0), -PI / 2, -PI / 2 + TAU * k, 24, col, 5.0)
	if big_t > 0.0:
		var k := 1.0 - big_t / 0.3
		var rr := 105.0 * (1.0 + Game.mod("reach"))
		draw_arc(player + Vector2(0, -20), rr * (0.5 + 0.5 * k), 0, TAU, 40, Color(0.75, 0.55, 1.0, 0.9 * (1.0 - k)), 14.0 * (1.0 - k) + 2.0)
	if swing_t > 0.0:
		# a bat-swing swoosh: a bright arc with a fading tail that sweeps across
		var a := facing.angle()
		var rr := 58.0 * (1.0 + Game.mod("reach"))
		var k := 1.0 - swing_t / 0.15
		var sweep := lerpf(-1.1, 1.1, k)
		for j in 4:
			var tail := sweep - j * 0.28
			draw_arc(player + Vector2(0, -20), rr - j * 3.0, a + tail - 0.3, a + tail, 8, Color(1, 0.95, 0.75, 0.85 - j * 0.2), 12.0 - j * 2.0)
		draw_arc(player + Vector2(0, -20), rr + 6.0, a + sweep - 0.3, a + sweep, 8, UI.INK, 3)


func _draw_weather(n: Node2D) -> void:
	match weather:
		"fog":
			for i in 7:
				var x := fmod(wx[i].x + anim_t * (14.0 + i * 3.0), W + 600.0) - 300.0
				n.draw_set_transform(Vector2(x, 160.0 + i * 85.0), 0.0, Vector2(1.0, 0.28))
				n.draw_circle(Vector2.ZERO, 300.0, Color(0.85, 0.9, 0.88, 0.10))
			n.draw_set_transform(Vector2.ZERO)
		"drizzle":
			for p in wx:
				var y := fmod(p.y + anim_t * 520.0, H)
				var x := fmod(p.x - anim_t * 90.0 + W, W)
				n.draw_line(Vector2(x, y), Vector2(x - 5, y + 16), Color(0.75, 0.82, 0.95, 0.45), 2.0)
			n.draw_rect(Rect2(0, 0, W, H), Color(0.3, 0.35, 0.5, 0.08))
		"windy":
			var cols := [Color("#f28a1e"), Color("#c0392b"), Color("#e3b21e")]
			for i in 30:
				var p: Vector2 = wx[i]
				var x := fmod(p.x + anim_t * (260.0 + (i % 5) * 40.0), W + 40.0) - 20.0
				var y := p.y + sin(anim_t * 3.0 + i) * 24.0
				n.draw_set_transform(Vector2(x, y), anim_t * 4.0 + i, Vector2.ONE)
				n.draw_colored_polygon(PackedVector2Array([Vector2(-7, 0), Vector2(0, -4), Vector2(7, 0), Vector2(0, 4)]), cols[i % 3])
			n.draw_set_transform(Vector2.ZERO)


func _draw_hud(n: Node2D) -> void:
	if not started:
		return
	_draw_weather(n)
	UI.hud_bar(n, Rect2(0, 0, W, TOP))
	var sun := clampf(time_left / daylight, 0.0, 1.0)
	UI.sun_bar(n, Rect2(36, 20, 280, 28), sun, "Sunset in %ds" % int(max(0.0, time_left)))
	for i in max_hp:
		UI.heart(n, Vector2(346 + i * 30, 34), 12.0, i < hp)
	var x := 346.0 + max_hp * 30.0 + 6.0
	UI.title(n, Game.day_name(), Vector2(x, 44), 22, UI.ACCENT)
	UI.text(n, zone.name, Vector2(x + 82, 42), 17, UI.QUIET)
	var hx := x + 110.0 + 9.0 * str(zone.name).length()
	if haul.is_empty():
		UI.text(n, "Haul: nothing yet", Vector2(hx, 42), 17, UI.TEXT)
	else:
		UI.text(n, "Haul", Vector2(hx, 42), 17, UI.TEXT)
		UI.res_icons(n, Vector2(hx + 46, 26), haul, Game.RESOURCE_KEYS)
	var gate_label := "HOME" if boss == null or in_arena else "GATE"
	if boss != null and not in_arena and player.x > LEVEL_W - W:
		UI.title(n, "GATE", _screen(Vector2(LEVEL_W - 35, 420)), 22, boss.hud_color(), true)
	elif player.x > exit_x - W and (boss == null or (in_arena and boss.defeated)):
		UI.title(n, "HOME", _screen(Vector2(exit_x + 35, 420)), 22, UI.ACCENT, true)
	elif not (in_arena and _boss_live()):
		UI.title(n, gate_label + " >>", Vector2(W - 70, 420), 20, UI.ACCENT, true)
	if win_t > 0.0 and boss != null:
		# the boss falls: a flash, then a card while the music settles
		var a := clampf(minf(3.2 - win_t, win_t) * 2.0, 0.0, 1.0)
		if win_t > 2.9:
			n.draw_rect(Rect2(0, 0, W, H), Color(1, 1, 1, (win_t - 2.9) / 0.3 * 0.7))
		n.draw_rect(Rect2(0, 250, W, 150), Color(0.08, 0.03, 0.12, 0.75 * a))
		UI.title(n, "%s IS BEATEN!" % str(boss.spec.name).to_upper(), Vector2(W / 2.0, 322), 42, Color(UI.ACCENT, a), true)
		UI.text(n, "The way home is open. Head right when you're ready.", Vector2(W / 2.0, 368), 20, Color(UI.TEXT, a), true)
	if fade_t > 0.0:
		n.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, clampf(fade_t / ARENA_FADE_IN, 0.0, 1.0)))
	if gate_t > 0.0:
		n.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, clampf(1.0 - gate_t / GATE_FADE, 0.0, 1.0)))
	if leave_t > 0.0:
		n.draw_rect(Rect2(0, 0, W, H), Color(0, 0, 0, clampf(1.0 - leave_t / LEAVE_FADE, 0.0, 1.0)))
	if not guest.is_empty() and not guest.get("waiting", false):
		var g: Dictionary = Data.guests[guest.id]
		UI.text(n, g.name + (" is coming tonight!" if guest.joined else "  (E to invite)"), _screen(guest.pos + Vector2(0, -78)), 15, UI.TEXT, true, true)
	if boss != null and not boss.defeated and in_arena:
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
		var lines := ["%s: swing at pests" % (Settings.btn("attack") if Settings.pad else Settings.btn("attack") + " / click"),
			"%s: dodge (you can't be hit mid-dodge)" % Settings.btn("dodge"),
			"%s: invite a guest" % Settings.btn("interact"), "Walk right to HOME before sunset"]
		n.draw_rect(Rect2(20, H - 190, 440, 130), Color(UI.PANEL, 0.85))
		n.draw_rect(Rect2(20, H - 190, 440, 130), UI.INK, false, 3.0)
		for i in lines.size():
			UI.text(n, lines[i], Vector2(36, H - 160 + i * 28), 17, UI.TEXT)
	if arena_card_t > 0.0 and boss != null:
		# entering the boss's own ground: a title card
		var a := clampf(minf(arena_card_t, 3.2 - arena_card_t) * 2.5, 0.0, 1.0)
		n.draw_rect(Rect2(0, 250, W, 150), Color(0.08, 0.03, 0.12, 0.75 * a))
		UI.title(n, str(boss.spec.get("arena", boss.spec.name)).to_upper(), Vector2(W / 2.0, 322), 46, Color(boss.hud_color(), a), true)
		UI.text(n, "Here comes " + str(boss.spec.name) + ".", Vector2(W / 2.0, 368), 20, Color(UI.TEXT, a), true)
	if message_t > 0.0:
		UI.text(n, message, Vector2(W / 2, H - 24), 22, UI.ACCENT, true, true)
