extends Control
## Morning on a day without a supply run (the weekly loop): David picks one
## quick errand, then it's on to dusk. Errands live in the season data
## ("errands"), so new ones are just new entries.

var offer: Array = []
var cards: Array = []
var art: Node2D
var t := 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UI.backdrop(self, "bg/backyard_dusk", Color(1.0, 0.96, 0.9))
	art = Art.layer(self, _draw_art)
	UI.heading(self, "%s · MORNING ERRAND" % Game.day_name(), Vector2(80, 40), 46, UI.ACCENT)
	var nxt := Game.next_supply_day()
	var sub := "One errand before dusk."
	if nxt > 0:
		var boss: String = Data.day_info(nxt).get("boss", "")
		var when := "tomorrow" if nxt == Game.day + 1 else "on %s" % Game.day_words(nxt)
		sub += "  The week's big supply run is %s%s." % [when, (", and %s waits at the end of it" % Data.season.bosses[boss].name) if boss != "" and not Game.bosses_beaten.has(boss) else ""]
	var s := UI.label(self, sub, Vector2(80, 112), 20, UI.TEXT)
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.custom_minimum_size = Vector2(1100, 0)
	s.size = Vector2(1100, 60)
	offer = Game.errand_offer(3)
	var x := 80.0
	for e in offer:
		var what: Array = []
		var gives := Game.errand_gives(e)
		if not gives.is_empty():
			what.append(UI.cost_text(gives))
		if e.get("guest", false):
			what.append("a new guest")
		if e.get("film", false):
			what.append("a new film")
		if e.get("hearts", false):
			what.append("+1 heart for everyone")
		var b := UI.button(self, "%s\n\n%s\n\n%s" % [e.name, e.text, " + ".join(what)], Vector2(x, 200), Vector2(360, 230), _pick.bind(e), true)
		cards.append(b)
		x += 380.0
	if not cards.is_empty():
		cards[0].grab_focus()
	Settings.show_tip(self, "errand", "No supply run today, so David runs one quick errand: stock up on a material, meet a new guest, rent a tape, or visit the regulars. Once a week comes the big supply run, which brings back a lot more and ends at that week's boss.")
	if get_meta("autotest", false):
		get_tree().create_timer(0.3).timeout.connect(func(): _pick(_bot_choice()))


## The autotest's pick: a new guest while there's room, else whatever it has least of.
func _bot_choice() -> Dictionary:
	for e in offer:
		if e.get("guest", false):
			return e
	var best: Dictionary = offer[0]
	var low := 1e9
	for e in offer:
		for k in e.get("gives", {}):
			if float(Game.resources.get(k, 0)) < low:
				low = float(Game.resources.get(k, 0))
				best = e
	return best


func _pick(e: Dictionary) -> void:
	if cards.is_empty():
		return
	for b in cards:
		b.queue_free()
	cards.clear()
	Audio.sfx("gift", -8.0)
	var r := Game.do_errand(e)
	var lines: Array = [str(e.name)]
	if not r.got.is_empty():
		lines.append("Brought home: %s." % UI.cost_text(r.got))
	for gid in r.joined:
		lines.append("%s is coming to movie night!" % Data.guests[gid].name)
	if r.film != "":
		lines.append("New tape: %s." % Data.films[r.film].title)
	if e.get("hearts", false):
		lines.append("Every guest gained a heart.")
	var l := UI.label(self, "\n".join(lines), Vector2(80, 210), 24, UI.TEXT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(900, 0)
	var go := UI.button(self, "On to dusk", Vector2(80, 420), Vector2(300, 52), func(): Game.goto("build"))
	go.grab_focus()
	if get_meta("autotest", false):
		get_tree().create_timer(0.3).timeout.connect(func(): Game.goto("build"))


func _process(delta: float) -> void:
	t += delta
	art.queue_redraw()


func _draw_art(n: Node2D) -> void:
	Art.shadow(n, Vector2(1120, 690), 150)
	Art.puppet(n, "david", Vector2(1120, 690), 1.6, {"t": t, "facing": -1.0})
