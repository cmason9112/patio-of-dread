extends SceneTree
## Headless rule tests: godot --headless -s tests/run_tests.gd

var failures := 0
var checks := 0


func _check(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("FAIL: ", what)


func _process(_delta: float) -> bool:
	var Data = root.get_node_or_null("Data")
	var Game = root.get_node_or_null("Game")
	if Data == null or Game == null:
		print("FAIL: autoloads missing")
		quit(1)
		return true
	# data
	_check(Data.film_list.size() >= 30, "films loaded")
	_check(Data.guests.size() == 12, "12 guests")
	_check(Data.buildables.size() >= 10, "10+ buildables")
	_check(Data.favors.size() >= 10, "10+ favors")
	for fid in Data.starting_library:
		_check(Data.films.has(fid), "starting film exists: %s" % fid)
	for gid in Data.guests:
		var g: Dictionary = Data.guests[gid]
		_check(Data.genres.has(g.genre), "guest genre valid: %s" % gid)
		_check(Data.quirks.has(g.quirk), "guest quirk valid: %s" % gid)
		if g.quirk == "pair":
			_check(Data.guests.has(g.pair), "pair exists: %s" % gid)
	for f in Data.film_list:
		_check(Data.genres.has(f.genre), "film genre valid: %s" % f.id)
	# new run
	Game.new_run(42, "Standard")
	_check(Game.day == 1, "day 1")
	_check(Game.roster == ["terry", "gary"], "starting guests")
	_check(Game.seat_cells().size() == 2, "two starting seats")
	# building
	var before: int = Game.resources.wood
	_check(Game.place(Vector2i(0, 0), "tombstone"), "place tombstone")
	_check(Game.resources.wood == before - 2, "tombstone costs 2 wood")
	_check(not Game.place(Vector2i(0, 0), "tombstone"), "cell blocked")
	_check(not Game.place(Game.fire_cell(), "lawn_chair"), "fire cell blocked")
	Game.resources.parts = 10
	_check(Game.place(Vector2i(1, 0), "fog_machine"), "place fog")
	_check(Game.dread() == 2 + 3 + 1, "fog next to tombstone adds 1 dread (got %s)" % Game.dread())
	_check(Game.remove(Vector2i(1, 0)), "remove fog")
	_check(Game.resources.parts == 10 - 2 + 1, "half refund")
	# favors
	Game.take_favor("cheap_lumber")
	_check(Game.cost_of("lawn_chair").wood == 1, "cheap lumber discount")
	Game.take_favor("ectoplasm_drip")
	_check(Game.resources.ecto == 1, "ecto granted")
	# night math
	var film: Dictionary = Data.films["shaun_of_the_dead"]
	var ok_ctx := {"seated": true, "fire": 80.0}
	_check(Game.mood_rate("jesse", film, ok_ctx) > 0, "comedy fan enjoys a comedy")
	_check(Game.mood_rate("gary", film, ok_ctx) < Game.mood_rate("jesse", film, ok_ctx), "slasher fan enjoys it less")
	var bad_ctx := {"seated": false, "fire": 5.0, "hungry": true, "karen": true}
	_check(Game.mood_rate("jesse", film, bad_ctx) < 0, "cold, hungry, standing and Karen hurts")
	var v: float = Game.vibes_rate({"jesse": 100.0, "gary": 50.0}, film)
	_check(abs(v - 1.5) < 0.001, "vibes rate (got %s)" % v)
	_check(Game.power_from_vibes(100.0) > 100.0, "dread multiplies power")
	# toll
	Game.day = 7
	Game.entity_power = 10.0
	var t: Dictionary = Game.toll_check()
	_check(t.toll and not t.passed, "toll fails when low")
	Game.entity_power = 10000.0
	_check(Game.toll_check().passed, "toll passes when high")
	Game.day = 3
	_check(not Game.toll_check().toll, "no toll on day 3")
	# loyalty
	Game.hurt_loyalty("terry"); Game.hurt_loyalty("terry"); Game.hurt_loyalty("terry")
	_check(not Game.roster.has("terry"), "guest leaves at zero loyalty")
	# save/load
	Game.save_run()
	var power: float = Game.entity_power
	Game.new_run(1)
	_check(Game.load_run(), "load save")
	_check(Game.entity_power == power and Game.patio.has(Vector2i(0, 0)), "save round trip")
	# boss: Black Matt on day 6
	Game.new_run(5)
	Game.day = 6
	_check(Game.boss_today() == "black_matt", "Black Matt waits on day 6")
	Game.day = 5
	_check(Game.boss_today() == "", "no boss on day 5")
	var b := BossBlackMatt.new("black_matt", Data.season.bosses.black_matt, Game.rng)
	_check(b.hp == 8 and not b.flustered(), "boss starts at full health, alert")
	b.throw_candy(Vector2(500, 400))
	b.update(0.1, Vector2(400, 400), Rect2(0, 70, 1210, 650))
	_check(b.flustered(), "candy makes Calvin stop to eat, Matt is flustered")
	b.matt = Vector2(600, 400)
	b.matt_hit_t = 0.0
	_check(b.hit(Vector2(600, 400), 60.0) and b.hp == 7, "a flustered Matt takes the hit")
	for i in 3:
		b.matt_hit_t = 0.0
		b.hit(b.matt, 60.0)
	_check(b.phase == 2 and b.pop_events().has("@spawn_flamingos"), "phase 2 at 5 hp wakes the flamingos")
	for i in 3:
		b.matt_hit_t = 0.0
		b.hit(b.matt, 60.0)
	_check(b.phase == 3, "phase 3 at 2 hp")
	for i in 2:
		b.matt_hit_t = 0.0
		b.hit(b.matt, 60.0)
	_check(b.defeated, "Matt gives up at 0 hp")
	b = BossBlackMatt.new("black_matt", Data.season.bosses.black_matt, Game.rng)
	b.calvin_state = "charge"
	b.calvin = Vector2(300, 300)
	_check(b.calvin_bites(Vector2(310, 300)), "a charging Calvin tackles David")
	b.calvin_state = "eat"
	_check(not b.calvin_bites(Vector2(310, 300)), "an eating Calvin is harmless")
	Game.day = 6
	Game.pets = ["calvin"]
	Game.bosses_beaten = ["black_matt"]
	_check(Game.boss_today() == "", "a beaten boss doesn't come back")
	Game.save_run()
	Game.new_run(2)
	Game.load_run()
	_check(Game.pets.has("calvin") and Game.bosses_beaten.has("black_matt"), "pets and beaten bosses save")
	print("TESTS %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
	return true
