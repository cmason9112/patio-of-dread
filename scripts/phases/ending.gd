extends Control
## End of the prototype run: week one survived, or Lights Out.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color.BLACK if Game.ending == "lights_out" else UI.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	if Game.ending == "survived":
		UI.label(self, "WEEK ONE SURVIVED", Vector2(80, 120), 48, UI.ACCENT)
		UI.label(self, "The Static grows. It thanks you, David, in a voice like a trailer narrator.\n...Then, for a moment, every eye on the patio turns toward you.", Vector2(80, 200), 22, UI.TEXT)
	else:
		UI.label(self, "LIGHTS OUT", Vector2(80, 120), 48, Color("#ff5a5a"))
		UI.label(self, "The screen goes dark. David wakes on September 30th, remembering everything.", Vector2(80, 200), 22, UI.TEXT)
	UI.label(self, "Entity Power %d · Guests %d · Films owned %d · Favors %d" % [int(Game.entity_power), Game.roster.size(), Game.library.size(), Game.favors_taken.size()], Vector2(80, 300), 22, UI.QUIET)
	UI.label(self, "End of the gray-box prototype (week one of October).", Vector2(80, 350), 20, UI.QUIET)
	var b := UI.button(self, "Back to title", Vector2(80, 420), Vector2(300, 50), func(): Game.goto("title"))
	b.grab_focus()
	if get_meta("autotest", false):
		print("AUTOTEST OK ending=%s power=%.1f day=%d roster=%d library=%d" % [Game.ending, Game.entity_power, Game.day, Game.roster.size(), Game.library.size()])
		get_tree().quit()
