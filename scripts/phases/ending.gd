extends Control
## End of the prototype run: week one survived, or Lights Out.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if Game.ending == "lights_out":
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
	else:
		UI.backdrop(self, "bg/backyard_night", Color(0.6, 0.5, 0.75))
	art = Art.layer(self, _draw_art)
	if Game.ending == "survived":
		UI.heading(self, "WEEK ONE SURVIVED", Vector2(80, 100), 64, UI.ACCENT)
		UI.label(self, "The Static grows. It thanks you, David, in a voice like a trailer narrator.\n...Then, for a moment, every eye on the patio turns toward you.", Vector2(80, 200), 22, UI.TEXT)
	else:
		UI.heading(self, "LIGHTS OUT", Vector2(80, 100), 64, Color("#ff5a5a"))
		UI.label(self, "The screen goes dark. David wakes on September 30th, remembering everything.", Vector2(80, 200), 22, UI.TEXT)
	UI.label(self, "Entity Power %d · Guests %d · Films owned %d · Favors %d" % [int(Game.entity_power), Game.roster.size(), Game.library.size(), Game.favors_taken.size()], Vector2(80, 300), 22, UI.QUIET)
	UI.label(self, "End of the vertical slice (week one of October).", Vector2(80, 350), 20, UI.QUIET)
	var b := UI.button(self, "Back to title", Vector2(80, 420), Vector2(300, 50), func(): Game.goto("title"))
	b.grab_focus()
	if get_meta("autotest", false):
		print("AUTOTEST OK ending=%s power=%.1f day=%d roster=%d library=%d pets=%s" % [Game.ending, Game.entity_power, Game.day, Game.roster.size(), Game.library.size(), Game.pets])
		get_tree().quit()


var art: Node2D
var t := 0.0


func _process(delta: float) -> void:
	t += delta
	art.queue_redraw()


func _draw_art(n: Node2D) -> void:
	if Game.ending == "survived":
		Art.sprite(n, "static/static_day31", Vector2(1000, 640 + sin(t) * 6.0), 1.1)
		Art.puppet(n, "david", Vector2(640, 690), 1.0, {"t": t, "cheer": 0.5 + 0.5 * sin(t * 3.0)})
	else:
		Art.puppet(n, "david", Vector2(640, 690), 1.0, {"t": t, "head": "head_scared", "tint": Color(0.5, 0.45, 0.6)})
