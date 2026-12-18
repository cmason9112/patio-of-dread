extends Control
## Title screen: new run (pick a difficulty), continue, quit.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UI.backdrop(self, "bg/backyard_night")
	art = Art.layer(self, _draw_art)
	UI.heading(self, "HALL-OWEEN", Vector2(380, 40), 84, UI.ACCENT)
	UI.heading(self, "Patio of Dread", Vector2(420, 130), 54, Color("#c08aff"))
	UI.label(self, "123 North Street · all of October", Vector2(500, 210), 20, UI.QUIET)
	UI.label(self, "Explore by day, build at dusk, host a movie at night.\nFeed the Static through four Toll Nights and a Halloween marathon.", Vector2(360, 244), 19, UI.TEXT)
	var y := 340
	var first: Button = null
	for d in ["Chill", "Standard", "Haunted", "Slasher"]:
		var b := UI.button(self, "New run: %s" % d, Vector2(490, y), Vector2(300, 44), _start.bind(d))
		if first == null:
			first = b
		y += 54
	if Game.has_save():
		UI.button(self, "Continue", Vector2(490, y), Vector2(300, 44), _continue)
		y += 54
	UI.button(self, "Quit", Vector2(490, y), Vector2(300, 44), func(): get_tree().quit())
	UI.label(self, "Move WASD / arrows / left stick · Attack Space / click / X · Dodge Shift / B · Interact E / A", Vector2(230, 660), 16, UI.QUIET)
	first.grab_focus()


var art: Node2D
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	art.queue_redraw()


func _draw_art(n: Node2D) -> void:
	Art.sprite(n, "static/static_day31", Vector2(1080, 560 + sin(t * 1.3) * 6.0), 0.95, Color(1, 1, 1, 0.85 + 0.1 * sin(t * 2.0)))
	Art.shadow(n, Vector2(190, 690), 160)
	var cast := [["terry", 90.0], ["gary", 300.0], ["david", 190.0]]
	for c in cast:
		Art.puppet(n, c[0], Vector2(c[1], 690 if c[0] != "david" else 700), 1.05 if c[0] == "david" else 0.9, {"t": t + c[1] * 0.01, "head": "head_scared" if c[0] == "david" else ""})


func _start(diff: String) -> void:
	Game.new_run(-1, diff)
	Game.goto("expedition")


func _continue() -> void:
	if Game.load_run():
		Game.goto("expedition" if Game.ending == "" else "ending")
