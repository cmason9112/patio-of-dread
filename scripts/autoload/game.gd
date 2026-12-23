extends Node
## Run state and the rules that connect the phases. Phases read and change
## state only through this node, so the rules can be tested without scenes.

signal phase_requested(phase: String)

const SAVE_PATH := "user://run.json"
const RESOURCE_KEYS := ["wood", "pumpkins", "fabric", "parts", "candy", "ecto"]

var day := 1
var difficulty := "Standard"
var resources: Dictionary = {}
var library: Array = []
var roster: Array = []              # guest ids at the patio
var loyalty: Dictionary = {}        # guest id -> hearts left
var affinity: Dictionary = {}       # guest id -> pre-show chats so far
const MAX_LOYALTY := 5
const GENRE_GIFTS := {
	"Family": {"pumpkins": 2}, "Slasher": {"wood": 2}, "Comedy": {"candy": 3},
	"Classic": {"fabric": 2}, "Creature": {"parts": 2}, "Supernatural": {"ecto": 1},
}
var patio: Dictionary = {}          # Vector2i -> buildable id
var levels: Dictionary = {}         # Vector2i -> upgrade level (1 if missing, up to MAX_LEVEL)
const MAX_LEVEL := 3
## Each level adds this much to a piece's stats (level 2 = +50%, level 3 = +100%).
const LEVEL_STEP := 0.5
var entity_power := 0.0
var favors_taken: Array = []
var last_chat := {}   # guest id -> index of the last chat they had
var tonight: Array = []             # film ids picked for tonight
var last_genre := ""
var last_night: Dictionary = {}     # summary of the last screening
var last_outing: Dictionary = {}    # summary of the last expedition
var ending := ""                    # "", "rising", "stirring", "lights_out"
var pets: Array = []                # adopted patio pets (Calvin, after the Black Matt fight)
var bosses_beaten: Array = []
const GRACE := "grace"            # David's daughter: her call opens Endless November
var endless := false                # Endless November: the patio keeps going after Halloween, no verdict
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	_setup_input()


# ---------------------------------------------------------------- run flow

func new_run(seed_value: int = -1, diff: String = "Standard") -> void:
	rng.seed = seed_value if seed_value >= 0 else int(Time.get_unix_time_from_system())
	day = 1
	difficulty = diff
	resources = {}
	for k in RESOURCE_KEYS:
		resources[k] = int(Data.season.start_resources.get(k, 0))
	if weekly():
		# no daily outings: the first week's errands need a fuller shed to start
		for k in loop().get("start_bonus", {}):
			resources[k] = int(resources.get(k, 0)) + int(loop().start_bonus[k])
	library = Data.starting_library.duplicate()
	roster = []
	loyalty = {}
	affinity = {}
	# the first guests are a random pair each run (a "pair" guest brings their partner)
	var pool: Array = Data.guest_order.filter(func(g): return not Data.guests[g].get("november", false))
	while roster.size() < Data.season.start_guests.size() and not pool.is_empty():
		var gid: String = pool[rng.randi_range(0, pool.size() - 1)]
		pool.erase(gid)
		var g: Dictionary = Data.guests[gid]
		if g.quirk == "pair" and roster.size() + 2 > Data.season.start_guests.size():
			continue
		add_guest(gid)
		if g.quirk == "pair":
			add_guest(g.pair)
	patio = {}
	levels = {}
	for p in Data.season.start_patio:
		patio[Vector2i(p.cell[0], p.cell[1])] = p.id
	entity_power = 0.0
	favors_taken = []
	last_chat = {}
	tonight = []
	last_genre = ""
	last_night = {}
	last_outing = {}
	ending = ""
	pets = []
	bosses_beaten = []
	endless = false


func goto(phase: String) -> void:
	save_run()
	phase_requested.emit(phase)


func films_tonight() -> int:
	return int(Data.day_info(day).films)


func advance_day() -> void:
	day += 1


# ---------------------------------------------------------------- modifiers

func mod(key: String) -> float:
	var total := 0.0
	for fid in favors_taken:
		var m: Dictionary = Data.favors[fid].mod
		if m.has(key):
			total += float(m[key])
	return total


## How many favors taken carry this modifier (stacked favors count each time).
func count_mod(key: String) -> int:
	var n := 0
	for fid in favors_taken:
		if Data.favors[fid].mod.has(key):
			n += 1
	return n


func favor_count(fid: String) -> int:
	return favors_taken.count(fid)


func take_favor(fid: String) -> void:
	favors_taken.append(fid)
	var f: Dictionary = Data.favors[fid]
	if f.has("grant"):
		for k in f.grant:
			resources[k] = int(resources.get(k, 0)) + int(f.grant[k])


func favor_offer(count: int = 3) -> Array:
	var pool: Array = Data.favor_order.duplicate()
	var out: Array = []
	# favors already held come back more often, so they can be stacked
	var held: Array = []
	for fid in favors_taken:
		if not held.has(fid) and not Data.favors[fid].has("grant"):
			held.append(fid)
	if not held.is_empty() and rng.randf() < 0.6:
		var pick: String = held[rng.randi_range(0, held.size() - 1)]
		out.append(pick)
		pool.erase(pick)
	while out.size() < count and pool.size() > 0:
		var i := rng.randi_range(0, pool.size() - 1)
		out.append(pool[i])
		pool.remove_at(i)
	return out


# ---------------------------------------------------------------- guests

func add_guest(gid: String) -> bool:
	if roster.has(gid) or not Data.guests.has(gid):
		return false
	roster.append(gid)
	loyalty[gid] = 3
	return true


func guest_candidates() -> Array:
	var out: Array = []
	for gid in Data.guest_order:
		if not roster.has(gid) and not Data.guests[gid].get("november", false):
			out.append(gid)
	return out


## A pre-show chat: +1 loyalty heart (up to MAX_LOYALTY), +1 affinity, and a
## gift from the guest's favorite genre. Every third chat they also bring a
## film of that genre you don't own yet. Returns {"gift": {...}, "film": id}.
func chat_with(gid: String) -> Dictionary:
	loyalty[gid] = mini(MAX_LOYALTY, int(loyalty.get(gid, 3)) + 1)
	affinity[gid] = int(affinity.get(gid, 0)) + 1
	var genre: String = Data.guests[gid].genre
	var gift: Dictionary = GENRE_GIFTS.get(genre, {"candy": 2}).duplicate()
	if int(affinity[gid]) >= 6:
		for k in gift:
			gift[k] = int(gift[k]) + 1    # old friends bring more
	gain(gift)
	var film := ""
	if int(affinity[gid]) % 3 == 0:
		for f in Data.film_list:
			if f.genre == genre and not library.has(f.id):
				film = f.id
				library.append(film)
				break
	return {"gift": gift, "film": film}


## Friends (FRIEND_AT pre-show chats over the month) use their ability at night:
## each one looks after one part of the patio, so David can sit back and watch.
const FRIEND_AT := 3
const BEST_FRIEND_AT := 6   # best friends step in faster and do more


func is_best_friend(gid: String) -> bool:
	return int(affinity.get(gid, 0)) >= BEST_FRIEND_AT


func is_friend(gid: String) -> bool:
	return int(affinity.get(gid, 0)) >= FRIEND_AT


func ability(gid: String) -> Dictionary:
	return Data.guests[gid].get("ability", {})


## The friend among `present` who looks after `area` tonight, or "".
func helper_for(area: String, present: Array) -> String:
	for gid in present:
		if is_friend(gid) and str(ability(gid).get("area", "")) == area:
			return gid
	return ""


## What happened on the patio tonight: who helped with what, and what went wrong.
const DID := {"fire": ["added a log", "added %d logs"], "snacks": ["refilled the snacks", "refilled the snacks %d times"],
	"drinks": ["topped up the cider", "topped up the cider %d times"], "crows": ["chased off the crows", "chased off the crows %d times"],
	"karen": ["walked Karen home", "walked Karen home %d times"], "dogs": ["rounded up the dogs", "rounded up the dogs %d times"],
	"tots": ["handed out candy", "handed out candy %d times"], "tv": ["fixed the TV", "fixed the TV %d times"],
	"wisps": ["swatted a wisp", "swatted %d wisps"], "candles": ["relit a candle", "relit %d candles"]}


func night_summary(r: Dictionary) -> Array:
	var out: Array = []
	var helped: Array = []
	var h: Dictionary = r.get("helped", {})
	for gid in h:
		for area in h[gid]:
			var c := int(h[gid][area])
			var words: Array = DID.get(area, [area, area + " x%d"])
			helped.append("%s %s" % [Data.guests[gid].name, words[0] if c == 1 else words[1] % c])
	if not helped.is_empty():
		out.append("Friends helped: " + ", ".join(helped) + ".")
	var l: Dictionary = r.get("lost", {})
	var bad: Array = []
	var secs := func(k): return int(round(float(l.get(k, 0.0))))
	if int(l.get("dog_snacks", 0)) > 0:
		bad.append("the dogs ate %d snacks" % int(l.dog_snacks))
	if int(l.get("crow_snacks", 0)) > 0:
		bad.append("crows pecked %d snacks" % int(l.crow_snacks))
	if secs.call("cold_s") >= 3:
		bad.append("the fire was out for %ds" % secs.call("cold_s"))
	if secs.call("hungry_s") >= 5:
		bad.append("guests waited %ds at empty tables" % secs.call("hungry_s"))
	if secs.call("karen_s") >= 3:
		bad.append("Karen complained for %ds" % secs.call("karen_s"))
	if secs.call("glitch_s") >= 2:
		bad.append("the TV was down for %ds" % secs.call("glitch_s"))
	if int(l.get("wisp_hits", 0)) > 0:
		bad.append("%d wisps got to your guests" % int(l.wisp_hits))
	if int(l.get("tp", 0)) > 0:
		bad.append("the yard got TP'd")
	out.append(("Went wrong: " + ", ".join(bad) + ".") if not bad.is_empty() else "Nothing went wrong tonight.")
	var w := int(float(r.get("watch_s", 0.0)))
	if w > 0:
		out.append("David sat back and watched for %d:%02d of the films." % [w / 60, w % 60])
	return out


func hurt_loyalty(gid: String) -> void:
	loyalty[gid] = int(loyalty.get(gid, 3)) - 1
	if loyalty[gid] <= 0:
		roster.erase(gid)


# ---------------------------------------------------------------- resources

func cost_of(bid: String) -> Dictionary:
	var c: Dictionary = Data.buildables[bid].cost.duplicate()
	if c.has("wood") and mod("wood_discount") > 0:
		c.wood = max(1, int(c.wood) - int(mod("wood_discount")))
	return c


func can_afford(cost: Dictionary) -> bool:
	for k in cost:
		if int(resources.get(k, 0)) < int(cost[k]):
			return false
	return true


func spend(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for k in cost:
		resources[k] = int(resources[k]) - int(cost[k])
	return true


func gain(haul: Dictionary, factor: float = 1.0) -> Dictionary:
	var got := {}
	for k in haul:
		var n := int(floor(float(haul[k]) * factor))
		if n > 0:
			resources[k] = int(resources.get(k, 0)) + n
			got[k] = n
	return got


# ---------------------------------------------------------------- patio

func fire_cell() -> Vector2i:
	return Vector2i(Data.grid.fire_cell[0], Data.grid.fire_cell[1])


func in_grid(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < int(Data.grid.cols) and cell.y < int(Data.grid.rows)


func unlocked(bid: String) -> bool:
	return day >= int(Data.buildables[bid].get("unlock_day", 1))


func unlocked_pieces() -> Array:
	return Data.buildable_order.filter(func(bid): return unlocked(bid))


## Gear and decor sit in the edge slots (a column along the house wall on the
## right and a row along the fence at the front), so the deck grid stays free
## for seats and snacks.
const GRID_CATS := ["Seating", "Food and Drink"]


func is_edge(cell: Vector2i) -> bool:
	var cols := int(Data.grid.cols)
	var rows := int(Data.grid.rows)
	return (cell.x == cols and cell.y >= 0 and cell.y <= rows) or (cell.y == rows and cell.x >= 0 and cell.x < cols)


func edge_cells() -> Array:
	var out: Array = []
	for y in int(Data.grid.rows) + 1:
		out.append(Vector2i(int(Data.grid.cols), y))
	for x in int(Data.grid.cols):
		out.append(Vector2i(x, int(Data.grid.rows)))
	return out


func in_patio(cell: Vector2i) -> bool:
	return in_grid(cell) or is_edge(cell)


func goes_on_edge(bid: String) -> bool:
	return str(Data.buildables[bid].cat) not in GRID_CATS


func slot_fits(cell: Vector2i, bid: String) -> bool:
	return is_edge(cell) if goes_on_edge(bid) else in_grid(cell)


## Every cell a piece could go, deck first, then the edge slots.
func all_slots() -> Array:
	var out: Array = []
	for y in int(Data.grid.rows):
		for x in int(Data.grid.cols):
			out.append(Vector2i(x, y))
	return out + edge_cells()


## Older saves put decor on the deck: move it out to a free edge slot.
func tidy_patio() -> void:
	for cell in patio.keys():
		if in_grid(cell) and goes_on_edge(patio[cell]):
			for e in edge_cells():
				if not patio.has(e):
					patio[e] = patio[cell]
					patio.erase(cell)
					if levels.has(cell):
						levels[e] = levels[cell]
						levels.erase(cell)
					break


func can_place(cell: Vector2i, bid: String) -> bool:
	return unlocked(bid) and slot_fits(cell, bid) and cell != fire_cell() and not patio.has(cell) and can_afford(cost_of(bid))


func place(cell: Vector2i, bid: String) -> bool:
	if not can_place(cell, bid):
		return false
	spend(cost_of(bid))
	patio[cell] = bid
	return true


func remove(cell: Vector2i) -> bool:
	if not patio.has(cell):
		return false
	var c: Dictionary = Data.buildables[patio[cell]].cost
	for k in c:
		resources[k] = int(resources.get(k, 0)) + int(floor(float(c[k]) * float(Data.refund)))
	patio.erase(cell)
	levels.erase(cell)
	return true


func level_of(cell: Vector2i) -> int:
	return int(levels.get(cell, 1))


## The stat multiplier for a piece at its level.
func level_factor(cell: Vector2i) -> float:
	return 1.0 + LEVEL_STEP * (level_of(cell) - 1)


## Cost to take a placed piece to its next level: its build cost times the
## new level minus one (so level 2 costs one more build, level 3 two), plus
## one ecto for the top level. Empty when it can't go higher.
func upgrade_cost(cell: Vector2i) -> Dictionary:
	if not patio.has(cell) or level_of(cell) >= MAX_LEVEL:
		return {}
	var base := cost_of(patio[cell])
	var lvl := level_of(cell)
	var c := {}
	for k in base:
		c[k] = int(base[k]) * lvl
	if lvl + 1 == MAX_LEVEL:
		c["ecto"] = int(c.get("ecto", 0)) + 1
	return c


func upgrade(cell: Vector2i) -> bool:
	var c := upgrade_cost(cell)
	if c.is_empty() or not spend(c):
		return false
	levels[cell] = level_of(cell) + 1
	return true


func _stat(key: String) -> float:
	var total := 0.0
	for cell in patio:
		var v := float(Data.buildables[patio[cell]].get(key, 0))
		# upgrades raise what a piece gives, not the power it draws or the seats it has
		if key not in ["power", "seats"]:
			v *= level_factor(cell)
		total += v
	return total


func _adjacency_bonus(key: String) -> float:
	var total := 0.0
	for rule in Data.adjacency:
		if not rule.bonus.has(key):
			continue
		for cell in patio:
			if patio[cell] != rule.a:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if patio.get(cell + d, "") == rule.b:
					total += float(rule.bonus[key])
					break
	return total


func dread() -> float:
	return _stat("dread") + _adjacency_bonus("dread")


func comfort() -> float:
	return _stat("comfort") + _adjacency_bonus("comfort")


func warmth() -> float:
	return _stat("warmth")


func power_use() -> float:
	return _stat("power")


func power_supply() -> float:
	return float(Data.grid.base_power) + _stat("power_supply")


func ritual() -> float:
	return _stat("ritual")


func seat_cells() -> Array:
	## One entry per seat, closest to the fire first.
	var seats: Array = []
	for cell in patio:
		var n := int(Data.buildables[patio[cell]].get("seats", 0))
		for i in n:
			seats.append(cell)
	var fc := fire_cell()
	seats.sort_custom(func(a, b): return a.distance_to(fc) < b.distance_to(fc))
	return seats


func stock_cells(kind: String) -> Array:
	var out: Array = []
	for cell in patio:
		if Data.buildables[patio[cell]].get("stock", "") == kind:
			out.append(cell)
	return out


# ---------------------------------------------------------------- night math

func mood_rate(gid: String, film: Dictionary, ctx: Dictionary) -> float:
	## Mood change per second for one guest. ctx holds the night's live
	## state: seated, fire, hungry, thirsty, karen, glitch, next_to_pair.
	var g: Dictionary = Data.guests[gid]
	var r := 0.0
	var match_genre: bool = g.genre == film.genre
	if match_genre:
		r += 2.0 if g.quirk != "superfan" else 3.2
	else:
		r -= 0.4
	if g.quirk == "critic" and film.genre == last_genre:
		r -= 1.0
	if g.quirk == "jumpy" and dread() >= 14.0:
		r -= 0.08 * (dread() - 13.0)   # only a really dreadful patio rattles him
	if g.get("scaredy", false) and dread() >= 8.0:
		r -= 0.15 * (dread() - 7.0)    # Katie: a spooky patio gets to her
	if not ctx.get("seated", true):
		r -= 1.2 if g.need == "seat" else 0.6
	if float(ctx.get("fire", 60.0)) < 20.0:
		var cold := 2.0 - warmth() * 0.3
		if g.need == "warmth":
			cold *= 1.5
		r -= max(0.2, cold)
	if ctx.get("hungry", false):
		r -= 2.0 if g.need == "snacks" else 1.2
	if ctx.get("thirsty", false):
		r -= 2.0 if g.need == "drinks" else 1.2
	var fuel := float(ctx.get("fire", 60.0))
	if fuel >= 35.0 and fuel <= 90.0:
		r += 0.6    # a cozy fire
	elif fuel > 92.0:
		r -= 1.0    # too hot to sit near
	r += 0.25 * int(ctx.get("candles", 0))
	if ctx.get("karen", false):
		r -= 1.5
	if ctx.get("glitch", false):
		r -= 2.0
	if ctx.get("next_to_pair", false):
		r += 0.8
	r += comfort() * 0.08
	return r


func vibes_rate(moods: Dictionary, film: Dictionary) -> float:
	var total := 0.0
	for gid in moods:
		var m := float(moods[gid]) / 100.0
		total += m * 1.0
		if (Data.guests[gid].quirk == "jumpy" or Data.guests[gid].get("scaredy", false)) and film.dread >= 3:
			total += 0.3 * m
	return total * (1.0 + mod("vibes"))


func power_from_vibes(vibes: float) -> float:
	var dread_mult := 1.0 + minf(dread(), 20.0) * 0.04
	return vibes * dread_mult * (1.0 + ritual()) * (1.0 + mod("power"))


func toll_check() -> Dictionary:
	var target := Data.toll_target(day)
	if target < 0:
		return {"toll": false}
	target *= float(Data.season.difficulty.get(difficulty, 1.0))
	return {"toll": true, "target": target, "passed": entity_power >= target}


# ---------------------------------------------------------------- films

func film_offer(count: int = 3) -> Array:
	var pool: Array = library.duplicate()
	var out: Array = []
	while out.size() < count and pool.size() > 0:
		var i := rng.randi_range(0, pool.size() - 1)
		out.append(pool[i])
		pool.remove_at(i)
	return out


func random_unowned_film() -> String:
	var pool: Array = []
	for f in Data.film_list:
		if not library.has(f.id):
			pool.append(f.id)
	if pool.is_empty():
		return ""
	return pool[rng.randi_range(0, pool.size() - 1)]


func crowd_genres() -> Dictionary:
	var counts := {}
	for gid in roster:
		var g: String = Data.guests[gid].genre
		counts[g] = int(counts.get(g, 0)) + 1
	return counts


# ---------------------------------------------------------------- saving

func save_run() -> void:
	var p := {}
	for cell in patio:
		p["%d,%d" % [cell.x, cell.y]] = patio[cell]
	var lv := {}
	for cell in levels:
		lv["%d,%d" % [cell.x, cell.y]] = levels[cell]
	var d := {"levels": lv, "day": day, "difficulty": difficulty, "resources": resources, "library": library,
		"roster": roster, "loyalty": loyalty, "affinity": affinity, "patio": p, "entity_power": entity_power,
		"favors": favors_taken, "last_genre": last_genre, "ending": ending,
		"pets": pets, "bosses_beaten": bosses_beaten, "endless": endless}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func load_run() -> bool:
	if not has_save():
		return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(d) != TYPE_DICTIONARY:
		return false
	day = int(d.day)
	difficulty = d.difficulty
	resources = {}
	for k in d.resources:
		resources[k] = int(d.resources[k])
	library = d.library
	roster = d.roster
	loyalty = d.loyalty
	affinity = d.get("affinity", {})
	patio = {}
	for key in d.patio:
		var parts: PackedStringArray = key.split(",")
		patio[Vector2i(int(parts[0]), int(parts[1]))] = d.patio[key]
	levels = {}
	var lv: Dictionary = d.get("levels", {})
	for key in lv:
		var parts: PackedStringArray = key.split(",")
		levels[Vector2i(int(parts[0]), int(parts[1]))] = int(lv[key])
	tidy_patio()
	entity_power = float(d.entity_power)
	favors_taken = d.favors
	last_genre = d.last_genre
	ending = d.ending
	pets = d.get("pets", [])
	bosses_beaten = d.get("bosses_beaten", [])
	endless = bool(d.get("endless", false))
	return true


# ---------------------------------------------------------------- the daily loop
## Data.season.loop.mode picks the loop: "weekly" (one big supply run a week,
## errands on the other days) or "daily" (an outing every day). Both stay in
## the game, so either can be switched on, or mixed, later.

func loop() -> Dictionary:
	return Data.season.get("loop", {})


func weekly() -> bool:
	return str(loop().get("mode", "daily")) == "weekly"


## Whether today (or day d) is an outing day.
func supply_day(d: int = -1) -> bool:
	if d < 0:
		d = day
	if not weekly():
		return true
	if endless and d > int(Data.season.days):
		return nov_day(d) % 7 == 0   # November: a big supply run every Saturday-ish, the 7th, 14th...
	return int(d) in loop().get("supply_days", []).map(func(x): return int(x)) or Data.day_info(d).has("boss")


## What the morning holds: an outing, or a quick errand.
func morning_phase() -> String:
	return "expedition" if supply_day() else "errand"


func next_supply_day() -> int:
	for d in range(day, maxi(int(Data.season.days), day + 7) + 1 if endless else int(Data.season.days) + 1):
		if supply_day(d):
			return d
	return -1


## Today's errand choices: a neighbor visit when there's someone left to meet
## (most days), plus a couple of others.
func errand_offer(count: int = 3) -> Array:
	var pool: Array = Data.season.get("errands", []).filter(func(e): return day >= int(e.get("from_day", 1)))
	var out: Array = []
	var neighbor = pool.filter(func(e): return e.get("guest", false))
	pool = pool.filter(func(e): return not e.get("guest", false))
	if not neighbor.is_empty() and not guest_candidates().is_empty() and (roster.size() < 6 or rng.randf() < 0.65):
		out.append(neighbor[0])
	while out.size() < count and not pool.is_empty():
		var e: Dictionary = pool[rng.randi_range(0, pool.size() - 1)]
		pool.erase(e)
		out.append(e)
	return out


## What an errand gives today: bigger as October goes on.
func errand_gives(e: Dictionary) -> Dictionary:
	var week := int((day - 1) / 7)
	var out := {}
	for k in e.get("gives", {}):
		out[k] = int(round(float(e.gives[k]) * (1.0 + 0.25 * mini(week, 4))))
	return out


## Runs an errand and records it like an outing, for the dusk recap.
func do_errand(e: Dictionary) -> Dictionary:
	var got := gain(errand_gives(e))
	var joined: Array = []
	var film := ""
	var note := "%s." % str(e.name)
	if e.get("guest", false):
		var cands := guest_candidates()
		if not cands.is_empty():
			var gid: String = cands[rng.randi_range(0, cands.size() - 1)]
			if add_guest(gid):
				joined.append(gid)
			var g: Dictionary = Data.guests[gid]
			if g.quirk == "pair" and add_guest(g.pair):
				joined.append(g.pair)
	if e.get("film", false):
		film = random_unowned_film()
		if film != "":
			library.append(film)
	if e.get("hearts", false):
		for gid in roster:
			loyalty[gid] = mini(MAX_LOYALTY, int(loyalty.get(gid, 3)) + 1)
		note += " Everyone gained a heart."
	var nxt := next_supply_day()
	if nxt > day:
		note += " Next supply run: %s." % day_words(nxt)
	last_outing = {"how": "errand", "note": note, "got": got, "joined": joined, "film": film}
	return last_outing


## Zones David can walk to today, oldest first.
func zones_open() -> Array:
	var out: Array = []
	for z in Data.season.zones:
		if int(z.get("opens_day", 1)) <= day:
			out.append(z)
	return out


func zone_by_id(zid: String) -> Dictionary:
	for z in Data.season.zones:
		if z.id == zid:
			return z
	return Data.season.zones[0]


## Day 31's verdict: "rising", "stirring" or "lights_out".
func final_verdict() -> String:
	var goal := float(Data.season.final_goal) * float(Data.season.difficulty.get(difficulty, 1.0))
	if entity_power >= goal:
		return "rising"
	if entity_power >= goal * float(Data.season.stirring_fraction):
		return "stirring"
	return "lights_out"


func is_final_night() -> bool:
	return not endless and day >= int(Data.season.days)


# ---------------------------------------------------------------- Endless November

## Past Halloween: the days after October are November 1, 2, 3...
func november() -> bool:
	return endless and day > int(Data.season.days)


func nov_day(d: int = -1) -> int:
	return (day if d < 0 else d) - int(Data.season.days)


## "DAY 12" in October, "NOV 3" in November. word swaps DAY for NIGHT and so on.
func day_name(word: String = "DAY", d: int = -1) -> String:
	d = day if d < 0 else d
	if endless and d > int(Data.season.days):
		return "NOV %d" % nov_day(d)
	return "%s %d" % [word, d]


## The same, for sentences: "day 12" or "November 3".
func day_words(d: int = -1) -> String:
	d = day if d < 0 else d
	if endless and d > int(Data.season.days):
		return "November %d" % nov_day(d)
	return "day %d" % d


## Grace's call after the ending opens November: the run carries on from
## November 1 with everything David built, and no verdict waiting at the end.
func start_november() -> void:
	endless = true
	ending = ""
	day = int(Data.season.days) + 1
	if Data.guests.has(GRACE) and Art.has("characters/%s_full" % GRACE):
		add_guest(GRACE)   # she comes once she has her painting
	save_run()


## November weeks so far (1 in the first week): pests and errands keep growing.
func nov_week() -> int:
	return int((nov_day() - 1) / 7) + 1 if november() else 0


## The boss waiting on today's outing, if any (and not beaten yet).
func boss_today() -> String:
	var b: String = Data.day_info(day).get("boss", "")
	return "" if b == "" or bosses_beaten.has(b) else b


# ---------------------------------------------------------------- input

func _setup_input() -> void:
	## Keyboard, mouse and controller bindings, defined in code so they are
	## easy to read and change in one place.
	var keys := {
		"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT],
		"move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN],
		"attack": [KEY_SPACE, KEY_J], "dodge": [KEY_SHIFT, KEY_K],
		"interact": [KEY_E, KEY_L], "confirm": [KEY_ENTER], "cancel": [KEY_Q, KEY_BACKSPACE],
		"pause": [KEY_ESCAPE, KEY_P], "prev_piece": [KEY_Z], "next_piece": [KEY_X], "next_film": [KEY_F],
	}
	var pads := {
		"attack": [JOY_BUTTON_X], "dodge": [JOY_BUTTON_B], "interact": [JOY_BUTTON_A],
		"confirm": [JOY_BUTTON_START], "cancel": [JOY_BUTTON_Y], "pause": [JOY_BUTTON_BACK],
		"prev_piece": [JOY_BUTTON_LEFT_SHOULDER], "next_piece": [JOY_BUTTON_RIGHT_SHOULDER],
		"move_left": [JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_BUTTON_DPAD_RIGHT],
		"move_up": [JOY_BUTTON_DPAD_UP], "move_down": [JOY_BUTTON_DPAD_DOWN],
	}
	var axes := {
		"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
		"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.3)
		for k in keys[action]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(action, e)
	for action in pads:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.3)
		for b in pads[action]:
			var e := InputEventJoypadButton.new()
			e.device = -1   # any controller, whichever slot the OS gives it
			e.button_index = b
			InputMap.action_add_event(action, e)
	axes["next_film"] = [JOY_AXIS_TRIGGER_RIGHT, 1.0]
	for action in axes:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.5)
		var e := InputEventJoypadMotion.new()
		e.device = -1
		e.axis = axes[action][0]
		e.axis_value = axes[action][1]
		InputMap.action_add_event(action, e)
	# menus: A presses the focused button, B backs out (Godot's defaults have no pad button for these)
	for pair in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var e := InputEventJoypadButton.new()
		e.device = -1
		e.button_index = pair[1]
		InputMap.action_add_event(pair[0], e)
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("attack", click)
