extends Control
## Midnight: vibes become Entity Power, the Static offers favors, and on a
## Toll Night it checks whether the patio fed it enough. Failing a toll ends
## the run; passing one carries on into the next week. After the Halloween
## marathon the Static gives its final verdict.

var offer: Array = []
var gained := 0.0
var toll: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UI.backdrop(self, "bg/backyard_night", Color(0.45, 0.38, 0.6))
	art = Art.layer(self, _draw_art)
	var n: Dictionary = Game.last_night
	gained = Game.power_from_vibes(float(n.get("vibes", 0.0)))
	Game.entity_power += gained
	toll = Game.toll_check()
	if get_meta("autotest", false) and Game.november() and Game.nov_day() >= 8:
		print("AUTOTEST NOVEMBER OK day=%s power=%.1f roster=%d grace=%s" % [Game.day_name(), Game.entity_power, Game.roster.size(), Game.roster.has(Game.GRACE)])
		get_tree().quit()
		return
	UI.heading(self, "MIDNIGHT · %s" % Game.day_name(), Vector2(80, 36), 46, UI.ACCENT)
	var left: Array = []
	for gid in n.get("left", []):
		left.append(Data.guests[gid].name)
	var lines := [
		"Vibes tonight: %d   (average mood %d%%)" % [int(n.get("vibes", 0)), int(n.get("avg_mood", 0))],
		"Dread %.0f and ritual pieces turn that into +%d Entity Power." % [Game.dread(), int(gained)],
		"The Static now holds %d power." % int(Game.entity_power),
	]
	if not left.is_empty():
		lines.append("Stormed off: %s (they lost a heart of loyalty)." % ", ".join(left))
	UI.label(self, "\n".join(lines), Vector2(80, 110), 22, UI.TEXT)
	_summary(n.get("report", {}))
	var diff := float(Data.season.difficulty.get(Game.difficulty, 1.0))
	if Game.is_final_night():
		var verdict := Game.final_verdict()
		var goal := float(Data.season.final_goal) * diff
		UI.label(self, "HALLOWEEN. The Static wanted %d power and holds %d." % [int(goal), int(Game.entity_power)], Vector2(80, 260), 24,
			Color("#ff5a5a") if verdict == "lights_out" else UI.ACCENT)
		_continue_to(verdict)
		return
	if toll.toll:
		Audio.sfx("toll_pass" if toll.passed else "toll_fail", -4.0, 0.0)
	if toll.toll and not toll.passed:
		UI.label(self, "TOLL NIGHT: needed %d power. The Static is NOT satisfied. The screen goes dark..." % int(toll.target), Vector2(80, 260), 24, Color("#ff5a5a"))
		_continue_to("lights_out")
		return
	var next_toll := ""
	for d in range(Game.day + 1, int(Data.season.days) + 1):
		if Data.toll_target(d) > 0:
			next_toll = "Next Toll Night: day %d, needs %d power." % [d, int(Data.toll_target(d) * diff)]
			break
	if Game.november():
		next_toll = "Endless November, night %d. No verdict waiting, just more movie nights." % Game.nov_day()
	elif next_toll == "":
		next_toll = "Halloween: the Static wants %d power by the end of the marathon." % int(float(Data.season.final_goal) * diff)
	if toll.toll:
		UI.label(self, "TOLL NIGHT PASSED: needed %d. The Static is satisfied... for now. %s" % [int(toll.target), next_toll], Vector2(80, 260), 21, UI.ACCENT)
	else:
		UI.label(self, next_toll, Vector2(80, 260), 20, UI.QUIET)
	UI.label(self, "The Static whispers. Choose one favor:", Vector2(80, 320), 24, UI.ACCENT)
	offer = Game.favor_offer(3)
	var x := 80
	var first: Button = null
	for fid in offer:
		var f: Dictionary = Data.favors[fid]
		var have := Game.favor_count(fid)
		var title := str(f.name) if have == 0 else "%s  (level %d)" % [f.name, have + 1]
		var desc := str(f.desc) if have == 0 else "%s Stacks: you have %d." % [f.desc, have]
		var b := UI.button(self, "%s\n%s" % [title, desc], Vector2(x, 370), Vector2(360, 140), _choose.bind(fid), true)
		if first == null:
			first = b
		x += 380
	first.grab_focus()
	Settings.show_tip(self, "tally", "Midnight. Tonight's vibes become power for the Static, boosted by your Dread and ritual pieces. The summary at the bottom shows what your friends handled and what went wrong. Then pick one favor: picking the same favor again makes it stronger.")
	if get_meta("autotest", false):
		get_tree().create_timer(0.6).timeout.connect(_choose.bind(offer[0]))


var art: Node2D
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	art.queue_redraw()


func _draw_art(n: Node2D) -> void:
	## The Static, a little bigger every night it is fed.
	var grow := clampf(Game.entity_power / float(Data.season.final_goal), 0.0, 1.0)
	# five painted stages, from a shy knot of TV snow to the Halloween giant
	var stages := ["static/static_day1", "static/static_stage2", "static/static_stage3", "static/static_stage4", "static/static_day31"]
	var look: String = stages[clampi(int(grow * 5.0), 0, 4)]
	if not Art.has(look):
		look = "static/static_day31" if grow > 0.5 else "static/static_day1"
	Art.sprite(n, look, Vector2(1080, 680 + sin(t * 1.4) * 5.0), 0.8 + 0.5 * grow, Color(1, 1, 1, 0.7 + 0.3 * grow))


func _summary(r: Dictionary) -> void:
	if r.is_empty():
		return
	var box := Rect2(80, 528, 860, 176)
	var card := Panel.new()
	card.position = box.position
	card.size = box.size
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#1a1024", 0.88)
	sb.border_color = UI.INK
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(10)
	card.add_theme_stylebox_override("panel", sb)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(card)
	UI.label(self, "TONIGHT ON THE PATIO", box.position + Vector2(18, 10), 18, UI.ACCENT)
	var body := UI.label(self, "\n".join(Game.night_summary(r)), box.position + Vector2(18, 38), 15, UI.TEXT)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(box.size.x - 36, 0)
	body.size = Vector2(box.size.x - 36, box.size.y - 50)
	body.clip_text = true


func _choose(fid: String) -> void:
	Game.take_favor(fid)
	Game.advance_day()
	Game.goto(Game.morning_phase())


func _continue_to(ending: String) -> void:
	var b := UI.button(self, "Continue", Vector2(80, 330), Vector2(300, 50), _end.bind(ending))
	b.grab_focus()
	if get_meta("autotest", false):
		get_tree().create_timer(0.6).timeout.connect(_end.bind(ending))


func _end(ending: String) -> void:
	Game.ending = ending
	Game.goto("ending")
