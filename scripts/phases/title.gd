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
	UI.button(self, "Settings", Vector2(490, y), Vector2(145, 44), func(): SettingsMenu.open(self, func():
		_controls_card()
		first.grab_focus()))
	UI.button(self, "Credits", Vector2(645, y), Vector2(145, 44), _credits)
	y += 54
	UI.button(self, "Quit", Vector2(490, y), Vector2(300, 44), func(): get_tree().quit())
	_controls_card()
	first.grab_focus()
	title_first = first


var title_first: Button
var controls: Control


## A small card of the controls, keyboard (as currently bound) and controller.
func _controls_card() -> void:
	if controls:
		controls.queue_free()
	controls = Control.new()
	controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(controls)
	var rows := [["Move", "%s%s%s%s / arrows" % [Settings.key_name("move_up"), Settings.key_name("move_left"), Settings.key_name("move_down"), Settings.key_name("move_right")], "Left stick"],
		["Attack", "%s / click" % Settings.key_name("attack"), "X"], ["Dodge", Settings.key_name("dodge"), "B"],
		["Talk / interact", Settings.key_name("interact"), "A"], ["Confirm", Settings.key_name("confirm"), "Start"],
		["Pause", Settings.key_name("pause"), "Back"]]
	var x0 := 36.0
	var y0 := 40.0
	var bg := Panel.new()
	bg.position = Vector2(x0 - 16, y0 - 14)
	bg.size = Vector2(330, 40 + rows.size() * 30)
	bg.modulate = Color(1, 1, 1, 0.92)
	controls.add_child(bg)
	UI.label(controls, "CONTROLS", Vector2(x0, y0 - 6), 16, UI.ACCENT)
	UI.label(controls, "Keys", Vector2(x0 + 130, y0 - 6), 14, UI.QUIET)
	UI.label(controls, "Pad", Vector2(x0 + 250, y0 - 6), 14, UI.QUIET)
	for i in rows.size():
		var yy := y0 + 22 + i * 30
		UI.label(controls, rows[i][0], Vector2(x0, yy), 15, UI.TEXT)
		UI.label(controls, rows[i][1], Vector2(x0 + 130, yy), 15, UI.ACCENT)
		UI.label(controls, rows[i][2], Vector2(x0 + 250, yy), 15, UI.TEXT)


func _credits() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	var r := Control.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.theme = UI.theme()
	layer.add_child(r)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.02, 0.07, 0.97)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.add_child(dim)
	UI.heading(r, "CREDITS", Vector2(160, 60), 48, UI.ACCENT)
	var text := FileAccess.get_file_as_string("res://data/credits.txt")
	var l := UI.label(r, text, Vector2(160, 140), 16, UI.TEXT)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # set before the size, or the label keeps its one-line width
	l.custom_minimum_size = Vector2(960, 0)
	l.size = Vector2(960, 480)
	var back := UI.button(r, "Back", Vector2(160, 654), Vector2(200, 46), func():
		layer.queue_free()
		title_first.grab_focus())
	back.grab_focus()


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
	Game.goto("intro")


func _continue() -> void:
	if Game.load_run():
		Game.goto(Game.morning_phase() if Game.ending == "" else "ending")
