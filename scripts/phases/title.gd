extends Control
## Title screen: new run (pick a difficulty), continue, quit.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	UI.label(self, "HALL-OWEEN: PATIO OF DREAD", Vector2(300, 120), 48, UI.ACCENT)
	UI.label(self, "Gray-box prototype · week one of October", Vector2(430, 190), 22, UI.QUIET)
	UI.label(self, "Explore by day, build at dusk, host a movie at night.\nFeed the Static enough vibes to pass the Toll Night on day 7.", Vector2(330, 240), 20, UI.TEXT)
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


func _start(diff: String) -> void:
	Game.new_run(-1, diff)
	Game.goto("expedition")


func _continue() -> void:
	if Game.load_run():
		Game.goto("expedition" if Game.ending == "" else "ending")
