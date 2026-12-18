extends Control
## Midnight: vibes become Entity Power, the Static offers favors, and on a
## Toll Night it checks whether the patio fed it enough.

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
	UI.heading(self, "MIDNIGHT · DAY %d" % Game.day, Vector2(80, 36), 46, UI.ACCENT)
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
	if toll.toll:
		var verdict := "The Static is satisfied. Week one survived!" if toll.passed else "The Static is NOT satisfied. The screen goes dark..."
		UI.label(self, "TOLL NIGHT: needed %d power. %s" % [int(toll.target), verdict], Vector2(80, 260), 24, UI.ACCENT if toll.passed else Color("#ff5a5a"))
		var b := UI.button(self, "Continue", Vector2(80, 330), Vector2(300, 50), _end)
		b.grab_focus()
		if get_meta("autotest", false):
			get_tree().create_timer(0.6).timeout.connect(_end)
		return
	var next_toll := ""
	for d in range(Game.day + 1, int(Data.season.days) + 1):
		if Data.toll_target(d) > 0:
			next_toll = "Next Toll Night: day %d, needs %d power." % [d, int(Data.toll_target(d) * float(Data.season.difficulty.get(Game.difficulty, 1.0)))]
			break
	UI.label(self, next_toll, Vector2(80, 260), 20, UI.QUIET)
	UI.label(self, "The Static whispers. Choose one favor:", Vector2(80, 320), 24, UI.ACCENT)
	offer = Game.favor_offer(3)
	var x := 80
	var first: Button = null
	for fid in offer:
		var f: Dictionary = Data.favors[fid]
		var b := UI.button(self, "%s\n%s" % [f.name, f.desc], Vector2(x, 370), Vector2(360, 110), _choose.bind(fid))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if first == null:
			first = b
		x += 380
	first.grab_focus()
	if get_meta("autotest", false):
		get_tree().create_timer(0.6).timeout.connect(_choose.bind(offer[0]))


var art: Node2D
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	art.queue_redraw()


func _draw_art(n: Node2D) -> void:
	## The Static, a little bigger every night it is fed.
	var grow := clampf(Game.entity_power / 1400.0, 0.0, 1.0)
	Art.sprite(n, "static/static_day1", Vector2(1080, 680 + sin(t * 1.4) * 5.0), 0.8 + 0.5 * grow, Color(1, 1, 1, 0.7 + 0.3 * grow))


func _choose(fid: String) -> void:
	Game.take_favor(fid)
	Game.advance_day()
	Game.goto("expedition")


func _end() -> void:
	Game.ending = "survived" if toll.passed else "lights_out"
	Game.goto("ending")
