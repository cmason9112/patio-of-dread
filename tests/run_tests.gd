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
	_check(Data.guests.size() == 13 and Data.guest_order.filter(func(g): return not Data.guests[g].get("november", false)).size() == 12, "12 October guests, plus Grace for November")
	_check(Data.buildables.size() >= 10, "10+ buildables")
	_check(Data.favors.size() >= 20, "20+ favors")
	for k in ["orbit", "magnet", "bat", "volley", "reach", "slow_aura", "dodge_burst", "regen"]:
		var found := false
		for fid in Data.favors:
			found = found or Data.favors[fid].mod.has(k)
		_check(found, "an outing favor grants %s" % k)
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
	_check(Game.roster.size() == 2, "two starting guests")
	Game.roster = []
	Game.add_guest("terry")
	Game.add_guest("gary")
	_check(Game.seat_cells().size() == 2, "two starting seats")
	# building
	var before: int = Game.resources.wood
	# later-week patio pieces stay locked until their week comes round
	_check(not Game.unlocked("coffin_couch") and not Game.unlocked_pieces().has("scarecrow"), "week 2+ pieces locked on day 1")
	_check(not Game.place(Vector2i(0, 0), "scarecrow"), "can't build a locked piece")
	for bid in ["scarecrow", "pumpkin_throne", "popcorn_machine", "neon_sign", "coffin_couch", "static_antenna"]:
		_check(Data.buildables.has(bid) and Art.has("patio/" + bid), "late piece has data and art: %s" % bid)
	Game.day = 22
	_check(Game.unlocked_pieces().size() == Data.buildable_order.size(), "every piece unlocked by week 4")
	Game.day = 1
	for ev in ["crows", "tots", "surge"]:
		_check(Data.season.night_events.has(ev) and int(Data.season.night_events[ev].from_day) >= 8, "later-week night event: %s" % ev)
	# edge slots: decor and gear go along the house wall and fence, seats and snacks on the deck
	var e0 := Vector2i(int(Data.grid.cols), 0)
	var e1 := Vector2i(int(Data.grid.cols), 1)
	_check(Game.edge_cells().size() == int(Data.grid.cols) + int(Data.grid.rows) + 1, "edge slots along the wall and fence")
	_check(not Game.place(Vector2i(0, 0), "tombstone"), "decor can't go on the deck")
	_check(not Game.place(e0, "lawn_chair"), "seats can't go in an edge slot")
	_check(Game.place(e0, "tombstone"), "place tombstone in an edge slot")
	_check(Game.resources.wood == before - 2, "tombstone costs 2 wood")
	_check(not Game.place(e0, "tombstone"), "cell blocked")
	_check(not Game.place(Game.fire_cell(), "lawn_chair"), "fire cell blocked")
	Game.resources.parts = 10
	_check(Game.place(e1, "fog_machine"), "place fog")
	_check(Game.dread() == 2 + 3 + 1, "fog next to tombstone adds 1 dread (got %s)" % Game.dread())
	_check(Game.remove(e1), "remove fog")
	Game.patio[Vector2i(0, 0)] = "jack_o_lantern"
	Game.tidy_patio()
	_check(not Game.patio.has(Vector2i(0, 0)) and Game.patio.values().count("jack_o_lantern") == 1, "old saves: decor on the deck moves to an edge slot")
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
	_check(Game.entity_power == power and Game.patio.get(Vector2i(int(Data.grid.cols), 0), "") == "tombstone", "save round trip")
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
	_check(b.phase == 2 and b.pop_spawns().size() == 2, "phase 2 at 5 hp wakes two flamingos")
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
	_preshow(Data, Game)
	_friends(Data, Game)
	_loop(Data, Game)
	_november(Data, Game)
	_audio()
	_dialogue()
	_settings()
	_upgrades(Data, Game)
	_outings(Data, Game)
	_month(Data, Game)
	_new_bosses(Data, Game)
	print("TESTS %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
	return true


func _month(Data, Game) -> void:
	# the full month: four Toll Nights, four bosses, four zones, a marathon
	_check(int(Data.season.days) == 31, "October has 31 days")
	var tolls := 0
	var bosses := 0
	for d in range(1, 32):
		if Data.toll_target(d) > 0:
			tolls += 1
		if Data.day_info(d).get("boss", "") != "":
			bosses += 1
			_check(Data.season.bosses.has(Data.day_info(d).boss), "boss on day %d exists" % d)
	_check(tolls == 4, "four Toll Nights")
	_check(bosses == 4, "four bosses")
	_check(Data.day_info(31).type == "marathon" and int(Data.day_info(31).films) == 5, "Halloween is a five-film marathon")
	var last := 0.0
	for d in [7, 14, 21, 28]:
		_check(Data.toll_target(d) > last, "toll on day %d is higher than the last" % d)
		last = Data.toll_target(d)
	_check(float(Data.season.final_goal) > last, "the Halloween goal tops the last toll")
	for z in Data.season.zones:
		for pid in z.pests:
			_check(Data.season.pests.has(pid), "zone pest exists: %s" % pid)
	for bid in Data.season.bosses:
		var zid: String = Data.season.bosses[bid].zone
		var found := false
		for z in Data.season.zones:
			found = found or z.id == zid
		_check(found, "boss zone exists: %s" % bid)
	Game.new_run(9)
	_check(Game.zones_open().size() == 1, "one zone open on day 1")
	Game.day = 15
	_check(Game.zones_open().size() == 3, "three zones open on day 15")
	Game.day = 31
	_check(Game.is_final_night(), "day 31 is the final night")
	var goal := float(Data.season.final_goal)
	Game.entity_power = goal
	_check(Game.final_verdict() == "rising", "hitting the goal is The Rising")
	Game.entity_power = goal * float(Data.season.stirring_fraction) + 1.0
	_check(Game.final_verdict() == "stirring", "most of the way is A Stirring")
	Game.entity_power = 10.0
	_check(Game.final_verdict() == "lights_out", "falling short is Lights Out")
	Game.day = 14
	Game.entity_power = Data.toll_target(14) + 1.0
	_check(Game.toll_check().passed, "passing a mid-month toll")


func _new_bosses(Data, Game) -> void:
	var room := Rect2(0, 70, 1210, 650)
	# Gourd King: only the smoking scarecrow (index 0) takes damage, decoys burst into crows
	var k := BossGourdKing.new("gourd_king", Data.season.bosses.gourd_king, Game.rng)
	_check(k.crows.size() == 3, "the King starts with two decoys")
	var decoy: Vector2 = k.crows[1].pos
	_check(not k.hit(decoy, 60.0) and k.hp == 10, "hitting a decoy doesn't hurt the King")
	_check(k.pop_spawns().size() == 1 and k.crows.size() == 2, "a decoy bursts into a crow")
	k.hit_t = 0.0
	_check(k.hit(k.crows[0].pos, 60.0) and k.hp == 9 and k.underground(), "the real King takes the hit and ducks underground")
	for i in 3:
		k.sink_t = 0.0
		k.hit_t = 0.0
		k.hit(k.crows[0].pos, 60.0)
	_check(k.phase == 2, "the King's phase 2 at 6 hp")
	k.update(1.0, Vector2(100, 400), room)
	_check(k.crows.size() == 5, "phase 2 adds decoys")
	k.phase = 3
	k.lob_t = 0.0
	k.sink_t = 0.0
	k.update(0.01, Vector2(300, 400), room)
	_check(k.lobs.size() == 1, "phase 3 lobs a flaming pumpkin")
	k.update(1.2, Vector2(300, 400), room)
	_check(k.contact_damage(Vector2(300, 400)), "a pumpkin landing on David hurts")
	# Be Kind, Rewind: armored until it fires, then it overheats
	var r := BossRewind.new("be_kind_rewind", Data.season.bosses.be_kind_rewind, Game.rng)
	_check(not r.hit(r.pos, 60.0) and r.hp == 10, "the rewinder is armored while idle")
	var p := Vector2(400, 400)
	r.state_t = 0.0
	for i in 40:
		r.update(0.05, p if i < 20 else p + Vector2(0, 10), room)
	_check(r.state in ["fire", "hot"], "the rewinder fires after its tell")
	_check(r.rewind_to != null, "the beam rewinds David")
	r.state = "hot"
	r.hit_t = 0.0
	_check(r.hit(r.pos, 60.0) and r.hp == 9, "an overheated rewinder takes damage")
	# Groundskeeper: only a dazzled Groundskeeper can be hurt
	var g := BossGroundskeeper.new("groundskeeper", Data.season.bosses.groundskeeper, Game.rng)
	g.pos = Vector2(600, 400)
	_check(not g.hit(g.pos, 60.0) and g.hp == 12, "the Groundskeeper shrugs off a hit")
	g.hit_t = 0.0
	g.interact(Vector2(400, 400), Vector2.LEFT)
	_check(not g.stunned(), "the flashlight pointed away does nothing")
	g.flash_cd = 0.0
	g.interact(Vector2(400, 400), Vector2.RIGHT)
	_check(g.stunned(), "the flashlight dazzles him")
	_check(g.hit(g.pos, 60.0) and g.hp == 11, "a dazzled Groundskeeper takes the hit")
	_check(not g.contact_damage(g.pos), "a dazzled Groundskeeper can't swing")
	g.stun_t = 0.0
	_check(g.contact_damage(g.pos), "his shovel hurts up close")
	# arena hazards: none in phase 1, then each boss's own from phase 2
	var gk := BossGroundskeeper.new("groundskeeper", Data.season.bosses.groundskeeper, Game.rng)
	var dv := Vector2(400, 400)
	gk.update_hazards(10.0, dv, room)
	_check(gk.hazards.is_empty(), "no hazards in phase 1")
	gk.phase = 2
	gk.hazard_t = 0.0
	gk.update_hazards(0.01, dv, room)
	_check(gk.hazards.size() == 1 and gk.hazards[0].kind == "branch", "phase 2 drops a branch near David")
	_check(not gk.hazard_damage(dv), "a branch's shadow doesn't hurt yet")
	_check(gk.hazard_dodge(dv) != Vector2.INF, "the bot sees the branch coming")
	gk.update_hazards(1.2, dv, room)
	_check(gk.hazard_damage(dv) and not gk.hazard_damage(dv), "a falling branch hurts once")
	var bm := BossBlackMatt.new("black_matt", Data.season.bosses.black_matt, Game.rng)
	bm.phase = 2
	bm.hazard_t = 0.0
	bm.update_hazards(0.01, dv, room)
	bm.update_hazards(1.0, dv, room)
	_check(bm.hazard_slow(dv) < 1.0 and not bm.hazard_damage(dv), "a sprinkler soaks and slows, no damage")
	var rw := BossRewind.new("be_kind_rewind", Data.season.bosses.be_kind_rewind, Game.rng)
	rw.phase = 3
	_check(rw.hazard_every() < 4.0, "hazards come faster in phase 3")
	_check(k.hazard_note() != Boss.new("x", Data.season.bosses.gourd_king, Game.rng).hazard_note(), "each boss names its own hazard")


func _november(Data, Game) -> void:
	# Endless November: Grace's call carries the run on past Halloween with no verdict
	Game.new_run(5)
	_check(not Game.roster.has("grace") and not Game.guest_candidates().has("grace"), "Grace never shows up in October")
	Game.day = 31
	Game.ending = "rising"
	_check(Game.is_final_night(), "Halloween is the final night in October")
	Game.endless = true
	Game.ending = ""
	Game.day = int(Data.season.days) + 1
	_check(Game.november() and not Game.is_final_night(), "November has no final night")
	_check(Game.day_name() == "NOV 1" and Game.day_words(38) == "November 7", "November dates")
	_check(Game.supply_day(38) and not Game.supply_day(33), "November supply runs every 7th")
	_check(Game.next_supply_day() == 38, "the next November supply run is found")
	_check(Game.nov_week() == 1, "November week 1")
	Game.day = 47
	_check(Game.nov_week() == 3, "November keeps counting weeks")
	Game.endless = false
	Game.day = 1


func _loop(Data, Game) -> void:
	# the weekly loop: a supply run on boss days (and day 29), errands on the rest
	Game.new_run(4)
	_check(Game.weekly(), "the season runs the weekly loop")
	for d in [6, 13, 20, 27, 29]:
		_check(Game.supply_day(d), "day %d is a supply run" % d)
	for d in [1, 2, 7, 15, 30]:
		_check(not Game.supply_day(d), "day %d is an errand day" % d)
	_check(Game.morning_phase() == "errand", "day 1 starts with an errand")
	_check(Game.next_supply_day() == 6, "first supply run on day 6")
	_check(int(Game.resources.wood) > int(Data.season.start_resources.wood), "the weekly loop starts with a fuller shed")
	var offer: Array = Game.errand_offer(3)
	_check(offer.size() == 3, "three errands on offer")
	var before: int = Game.roster.size()
	var neighbor: Dictionary = Data.season.errands.filter(func(e): return e.get("guest", false))[0]
	var r: Dictionary = Game.do_errand(neighbor)
	_check(Game.roster.size() > before and not r.joined.is_empty(), "visiting a neighbor brings a new guest")
	var w0 := int(Game.resources.wood)
	Game.do_errand(Data.season.errands.filter(func(e): return e.id == "lumber")[0])
	_check(int(Game.resources.wood) == w0 + 5, "the lumber yard brings 5 wood in week 1")
	Game.day = 15
	_check(int(Game.errand_gives(Data.season.errands.filter(func(e): return e.id == "lumber")[0]).wood) > 5, "errands grow as October goes on")
	# the daily loop is still there, just switched off
	Data.season.loop.mode = "daily"
	_check(Game.supply_day(2) and Game.morning_phase() == "expedition", "daily mode: an outing every day")
	Data.season.loop.mode = "weekly"


func _friends(Data, Game) -> void:
	# every guest has a night ability; it switches on once they're a friend
	Game.new_run(3)
	var areas := {}
	for gid in Data.guest_order:
		var ab: Dictionary = Data.guests[gid].get("ability", {})
		_check(not ab.is_empty() and str(ab.get("text", "")) != "", "guest has an ability: %s" % gid)
		areas[ab.get("area", "")] = true
	for a in ["fire", "snacks", "drinks", "crows", "karen", "dogs", "tots", "tv", "wisps", "candles"]:
		_check(areas.has(a), "some friend covers %s" % a)
	_check(str(Data.guests.asa.ability.area) == "fire" and str(Data.guests.jackson.ability.area) == "crows", "Asa hauls wood, Jackson bats crows")
	_check(Game.helper_for("fire", ["asa"]) == "", "not a friend yet: no help")
	for i in Game.FRIEND_AT:
		Game.chat_with("asa")
	_check(Game.helper_for("fire", ["asa"]) == "asa", "friends help with their area")
	_check(Game.helper_for("fire", ["jackson"]) == "", "only the right friend helps")
	# Katie is the scaredy cat now (Jackson is just jumpy), and she's still a superfan
	_check(Data.guests.katie.get("scaredy", false) and Data.guests.katie.quirk == "superfan", "Katie: scaredy superfan")
	_check(Data.guests.jackson.quirk == "jumpy", "Jackson: jumpy")
	# best friends at 6 chats, each with a stronger version of their ability
	_check(not Game.is_best_friend("asa"), "a friend isn't a best friend yet")
	for i in Game.BEST_FRIEND_AT - Game.FRIEND_AT:
		Game.chat_with("asa")
	_check(Game.is_best_friend("asa"), "6 chats make a best friend")
	for gid in Data.guest_order:
		_check(str(Data.guests[gid].ability.get("best", "")) != "", "best-friend ability: %s" % gid)
	# the midnight summary
	var lines: Array = Game.night_summary({"helped": {"asa": {"fire": 3}, "jackson": {"crows": 1}},
		"lost": {"dog_snacks": 4, "cold_s": 12.4, "tp": 1}, "watch_s": 75.0})
	var text := "\n".join(lines)
	_check(text.contains("Asa added 3 logs") and text.contains("Jackson chased off the crows"), "summary: what friends did (%s)" % text)
	_check(text.contains("the dogs ate 4 snacks") and text.contains("fire was out for 12s") and text.contains("TP"), "summary: what went wrong")
	_check(text.contains("1:15"), "summary: time spent watching")
	_check("\n".join(Game.night_summary({"helped": {}, "lost": {}})).contains("Nothing went wrong"), "summary: a clean night")


func _preshow(Data, Game) -> void:
	# pre-show chats: +1 heart (capped), a genre gift, and a film every third chat
	Game.new_run(3)
	var gid: String = Game.roster[0]
	var genre: String = Data.guests[gid].genre
	var key: String = Game.GENRE_GIFTS[genre].keys()[0]
	var before := int(Game.resources[key])
	var r: Dictionary = Game.chat_with(gid)
	_check(int(Game.loyalty[gid]) == 4, "a chat adds a loyalty heart")
	_check(int(Game.resources[key]) > before, "the guest brings a %s gift" % genre)
	_check(r.film == "", "no film on the first chat")
	Game.chat_with(gid)
	var third: Dictionary = Game.chat_with(gid)
	_check(int(Game.loyalty[gid]) == Game.MAX_LOYALTY, "loyalty caps at %d" % Game.MAX_LOYALTY)
	_check(third.film == "" or Data.films[third.film].genre == genre, "every third chat brings a film of their genre")
	_check(int(Game.affinity[gid]) == 3, "affinity counts chats")


func _audio() -> void:
	# every sound the scripts ask for, and every track and loop audio.json names, exists
	var Audio = root.get_node_or_null("Audio")
	_check(Audio != null, "audio autoload present")
	var re := RegEx.new()
	re.compile("Audio\\.(sfx|loop)\\(\"([a-z_]*[a-z])\"")
	var asked := {}
	for path in ["res://scripts/phases/expedition.gd", "res://scripts/phases/build.gd", "res://scripts/phases/night.gd",
			"res://scripts/phases/tally.gd", "res://scripts/phases/ending.gd"]:
		for m in re.search_all(FileAccess.get_file_as_string(path)):
			asked["%s/%s" % ["sfx" if m.get_string(1) == "sfx" else "loops", m.get_string(2)]] = true
	for e in ["rising", "stirring", "lights_out"]:
		asked["music/" + str(Audio.spec.ending_music[e])] = true
	for b in root.get_node("Data").season.bosses:
		asked["music/" + str(Audio.spec.boss_music[b])] = true
	asked["sfx/step_0"] = true
	asked["sfx/step_1"] = true
	_check(asked.size() >= 30, "scripts use 30+ sounds (found %d)" % asked.size())
	for k in asked:
		_check(ResourceLoader.exists("res://assets/audio/%s.ogg" % k), "sound exists: %s" % k)
	for ph in Audio.spec.phases.values():
		if str(ph.get("music", "")) != "":
			_check(ResourceLoader.exists("res://assets/audio/music/%s.ogg" % ph.music), "music exists: %s" % ph.music)
		if str(ph.get("ambience", "")) != "":
			_check(ResourceLoader.exists("res://assets/audio/loops/%s.ogg" % ph.ambience), "ambience exists: %s" % ph.ambience)
	for z in Data_zones():
		_check(Audio.spec.zone_ambience.has(z), "zone has ambience: %s" % z)


func Data_zones() -> Array:
	var out: Array = []
	for z in root.get_node("Data").season.zones:
		out.append(z.id)
	return out


func _dialogue() -> void:
	# every story beat has written lines: the opening, three chats per guest, each boss, each ending
	var Data = root.get_node("Data")
	var d: Dictionary = Data.dialogue
	_check(d.intro.size() >= 8, "the opening scene has lines")
	for gid in Data.guest_order:
		_check(d.guests.has(gid) and d.guests[gid].size() >= 3, "three pre-show chats for %s" % gid)
	for bid in Data.season.bosses:
		_check(d.bosses.has(bid) and d.bosses[bid].lines.size() >= 4, "a scene after beating %s" % bid)
	for e in ["rising", "stirring", "lights_out"]:
		_check(d.endings.has(e), "an ending scene for %s" % e)
	var bad := 0
	var all: Array = d.intro.duplicate()
	for gid in d.guests:
		for c in d.guests[gid]:
			all += c
	for bid in d.bosses:
		all += d.bosses[bid].lines
	for e in d.endings:
		all += d.endings[e]
	for l in all:
		if not (l.who in ["d", "o", "n"]) or str(l.text).length() < 3 or str(l.text).length() > 200:
			bad += 1
	_check(bad == 0, "every dialogue line has a speaker and fits the box (%d bad of %d)" % [bad, all.size()])


func _settings() -> void:
	# rebinding swaps only the main key; the controller button stays; reset brings the default back
	var S = root.get_node("Settings")
	var before: int = S.main_key("attack")
	S.rebind("attack", KEY_T)
	_check(S.main_key("attack") == KEY_T, "attack rebinds to T")
	var pad := false
	for e in InputMap.action_get_events("attack"):
		pad = pad or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_X)
	_check(pad, "the controller button survives a rebind")
	S.reset_keys()
	_check(S.main_key("attack") == before, "reset puts the default key back")
	_check(InputMap.has_action("pause") and InputMap.has_action("next_piece") and InputMap.has_action("next_film"), "pause and dusk pad actions exist")
	S.set_volume("Music", 0.5)
	_check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) - linear_to_db(0.5)) < 0.01, "music slider sets the bus")
	S.set_volume("Music", 0.8)
	# controllers: A presses menu buttons, and every pad binding listens to any controller slot
	var a_ok := false
	for e in InputMap.action_get_events("ui_accept"):
		a_ok = a_ok or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_A)
	_check(a_ok, "controller A presses the focused menu button")
	var bad := 0
	for act in ["move_up", "attack", "dodge", "interact", "confirm", "cancel", "pause", "next_piece", "next_film"]:
		for e in InputMap.action_get_events(act):
			if (e is InputEventJoypadButton or e is InputEventJoypadMotion) and e.device != -1:
				bad += 1
	_check(bad == 0, "pad bindings work on any controller slot (%d tied to one)" % bad)


func _upgrades(Data, Game) -> void:
	# patio upgrades: two levels up, +50% stats each, cost scales, saved with the run
	Game.new_run(5)
	Game.resources = {"wood": 40, "pumpkins": 20, "fabric": 20, "parts": 20, "candy": 20, "ecto": 5}
	var cell := Vector2i(int(Data.grid.cols), 0)
	_check(Game.place(cell, "tombstone"), "place a tombstone to upgrade")
	var d0: float = Game.dread()
	_check(Game.upgrade_cost(cell) == {"wood": 2}, "level 2 costs one more build (got %s)" % Game.upgrade_cost(cell))
	_check(Game.upgrade(cell) and Game.level_of(cell) == 2, "upgrade to level 2")
	_check(absf(Game.dread() - (d0 + 1.0)) < 0.01, "level 2 tombstone gives +50%% dread (%s -> %s)" % [d0, Game.dread()])
	_check(Game.upgrade_cost(cell).get("ecto", 0) == 1 and Game.upgrade_cost(cell).get("wood", 0) == 4, "level 3 costs double plus an ecto")
	_check(Game.upgrade(cell) and Game.level_of(cell) == 3, "upgrade to level 3")
	_check(Game.upgrade_cost(cell).is_empty() and not Game.upgrade(cell), "level 3 is the top")
	Game.save_run()
	Game.levels = {}
	Game.load_run()
	_check(Game.level_of(cell) == 3, "upgrade levels survive save and load")
	Game.remove(cell)
	_check(Game.level_of(cell) == 1, "removing a piece forgets its level")
	# favors stack, and the first guests differ from run to run
	Game.new_run(1)
	Game.take_favor("pumpkin_shield"); Game.take_favor("pumpkin_shield")
	_check(int(Game.mod("orbit")) == 2 and Game.favor_count("pumpkin_shield") == 2, "a second Pumpkin Shield adds a second pumpkin")
	var firsts := {}
	for sd in 12:
		Game.new_run(500 + sd)
		_check(Game.roster.size() == 2, "a run starts with two guests")
		firsts[",".join(Game.roster)] = true
	_check(firsts.size() >= 4, "the first guests are random (%d different pairs)" % firsts.size())
	for gid in Data.guests:
		_check(Data.dialogue.guests.get(gid, []).size() >= 8, "%s has 8+ chats" % gid)
	_check(Data.favors.has("static_sprint") and float(Data.favors.static_sprint.mod.speed) > 0.0, "a speed favor from the Static")


func _outings(Data, Game) -> void:
	# every outing is laid out fresh: landmarks spread out, piles clear of them,
	# and every boss fights in its own arena
	Game.new_run(9)
	Game.day = 3
	var Exp = load("res://scripts/phases/expedition.gd")
	var seen := {}
	for z in Data.season.zones:
		for lk in z.get("landmarks", []):
			var nm: String = lk if "/" in lk else "landmarks/" + lk
			_check(Art.has(nm), "landmark art exists: %s" % nm)
		_check(not z.get("weather", {}).is_empty(), "zone has weather: %s" % z.id)
		for seed in 4:
			var e = Exp.new()
			e.zone = z
			var rng := RandomNumberGenerator.new()
			rng.seed = 100 + seed
			e._plan_day(rng)
			_check(e.landmarks.size() >= 7, "%s gets 7+ landmarks (got %d)" % [z.id, e.landmarks.size()])
			var apart := true
			for a in e.landmarks:
				for b in e.landmarks:
					if a != b and a.pos.distance_to(b.pos) < 200.0:
						apart = false
			_check(apart, "landmarks stand apart in %s" % z.id)
			var clear := true
			for i in 30:
				if e._blocked(e._free_spot(rng), 0.0):
					clear = false
			_check(clear, "piles land clear of landmarks (%s, %s)" % [z.id, e.pattern])
			seen["%s|%s|%s|%s" % [e.pattern, e.weather, e.panels[0], e.landmarks[0].kind]] = true
			e.free()
	_check(seen.size() >= 10, "outings differ from day to day (%d distinct layouts of 16)" % seen.size())
	# solid scenery never walls David off from home, on normal days and boss days
	for day in [3, 6, 10, 13, 17, 20, 24, 27]:
		Game.new_run(40 + day)
		Game.day = day
		var e = Exp.new()
		var z: Dictionary = Data.season.zones[mini(int((day - 1) / 7), 3)]
		if Game.boss_today() != "":
			z = Game.zone_by_id(Data.season.bosses[Game.boss_today()].zone)
		e.zone = z
		var rng := RandomNumberGenerator.new()
		rng.seed = day
		e._plan_day(rng)
		_check(e.solids.size() > 10, "day %d has solid scenery (%d)" % [day, e.solids.size()])
		_check(_path_home(e), "day %d (%s): David can always reach home" % [day, z.id])
		e.free()
	for bid in Data.season.bosses:
		_check(Art.has("bg/arena_" + bid), "%s has an arena" % bid)
		_check(str(Data.season.bosses[bid].get("arena", "")) != "", "%s's arena has a name" % bid)


func _path_home(e) -> bool:
	## Flood fill David's feet over a 16 px grid from the start to the HOME gate.
	## On a boss day: from the start to the arena gate, then across the arena.
	if Game_boss_day(e):
		return _reach(e, e.player, e.LEVEL_W - 50.0, 20.0, e.LEVEL_W) \
			and _reach(e, e._arena_entry(e.player.y), e.exit_x - 20.0, e.arena_x + 30.0, e.world_w)
	return _reach(e, e.player, e.exit_x - 20.0, 20.0, e.world_w)


func Game_boss_day(e) -> bool:
	return e.world_w > e.LEVEL_W


func _reach(e, from: Vector2, goal_x: float, min_x: float, max_x: float) -> bool:
	var step := 16.0
	var start := Vector2i(int(from.x / step), int((from.y + 26.0) / step))
	var seen := {start: true}
	var todo := [start]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		if c.x * step >= goal_x:
			return true
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			var p := Vector2(n.x * step, n.y * step)
			if seen.has(n) or p.x < min_x or p.y < e.TOP + 46.0 or p.y > e.H - 2.0 or p.x > max_x:
				continue
			seen[n] = true
			if not e._blocked(p, 4.0):
				todo.append(n)
	return false
