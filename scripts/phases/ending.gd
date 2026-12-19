extends Control
## How October ends.
##   The Rising   the Static hit its Halloween goal
##   A Stirring   most of the way there; it sleeps, hungry, until next year
##   Lights Out   a Toll Night failed, or Halloween fell well short
## Each one closes on the same ambiguous sting: was it ever really the Static?

const ENDINGS := {
	"rising": {
		"title": "THE RISING",
		"text": "At midnight the screen goes white, then every screen on North Street flickers on at once.\nThe Static pours out of the projector beam and stands, enormous, over the rooftops.\nIt thanks you, David, in a voice like a trailer narrator.",
		"sting": "...Then the beam clicks off, and the only one standing in it is you.",
		"color": "accent",
	},
	"stirring": {
		"title": "A STIRRING",
		"text": "The Static swells, flickers, and settles back into the snow on the screen.\nNot enough. Not yet. It will be hungrier next October.",
		"sting": "As the guests go home, the projector clicks back on by itself.",
		"color": "accent",
	},
	"lights_out": {
		"title": "LIGHTS OUT",
		"text": "The screen goes dark. The patio goes quiet.\nDavid wakes on September 30th, remembering everything.",
		"sting": "The calendar on the fridge has a new date circled in red. He doesn't remember circling it.",
		"color": "red",
	},
}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var e: Dictionary = ENDINGS.get(Game.ending, ENDINGS.lights_out)
	Audio.ending(Game.ending if ENDINGS.has(Game.ending) else "lights_out")
	if Game.ending == "lights_out":
		var bg := ColorRect.new()
		bg.color = Color.BLACK
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
	else:
		UI.backdrop(self, "bg/backyard_night", Color(0.6, 0.5, 0.75) if Game.ending == "rising" else Color(0.4, 0.35, 0.5))
	art = Art.layer(self, _draw_art)
	card = Control.new()
	card.set_anchors_preset(Control.PRESET_FULL_RECT)
	card.modulate.a = 0.0
	add_child(card)
	UI.heading(card, e.title, Vector2(80, 90), 64, Color("#ff5a5a") if e.color == "red" else UI.ACCENT)
	UI.label(card, e.text, Vector2(80, 190), 22, UI.TEXT)
	var sting := UI.label(card, e.sting, Vector2(80, 300), 21, UI.QUIET)
	sting.modulate.a = 0.0
	sting_label = sting
	var when := "Halloween night" if Game.is_final_night() else "October %d" % Game.day
	UI.label(card, "%s · Entity Power %d · Guests %d · Films owned %d · Bosses beaten %d" % [when, int(Game.entity_power), Game.roster.size(), Game.library.size(), Game.bosses_beaten.size()], Vector2(80, 370), 20, UI.QUIET)
	back = UI.button(card, "Back to title", Vector2(80, 430), Vector2(300, 50), func(): Game.goto("title"))
	# a thank-you to the real host and everyone who has come to the movie nights
	thanks = UI.label(card, "For David, who has hosted Hall-oween for years,\nand for everyone who has ever pulled up a chair on the patio. Thank you.", Vector2(80, 500), 20, Color("#ffd9a0"))
	thanks.modulate.a = 0.0
	var lines: Array = Data.dialogue.get("endings", {}).get(Game.ending, [])
	if lines.is_empty() or get_meta("autotest", false):
		_reveal()
	else:
		art.visible = false   # the conversation draws its own David and Static
		Dialogue.open(self, lines, "The Static", {"sprite": "static/static_day31" if Game.ending == "rising" else "static/static_day1",
			"scale": 1.0 if Game.ending == "rising" else 1.2, "color": Color("#c08aff"),
			"alpha": 0.35 if Game.ending == "lights_out" else 0.9, "david_head": "head_scared" if Game.ending == "lights_out" else ""}, _reveal)
	if get_meta("autotest", false):
		print("AUTOTEST OK ending=%s power=%.1f day=%d roster=%d library=%d pets=%s bosses=%s" % [Game.ending, Game.entity_power, Game.day, Game.roster.size(), Game.library.size(), Game.pets, Game.bosses_beaten])
		get_tree().quit()


var art: Node2D
var t := 0.0
var card: Control
var sting_label: Label
var back: Button
var thanks: Label


## After the last words with the Static: the ending card fades in, then its sting.
func _reveal() -> void:
	art.visible = true
	create_tween().tween_property(card, "modulate:a", 1.0, 1.2)
	create_tween().tween_property(sting_label, "modulate:a", 1.0, 2.0).set_delay(2.5)
	create_tween().tween_property(thanks, "modulate:a", 1.0, 2.5).set_delay(5.0)
	back.grab_focus()


func _process(delta: float) -> void:
	t += delta
	art.queue_redraw()


func _draw_art(n: Node2D) -> void:
	match Game.ending:
		"rising":
			Art.sprite(n, "static/static_day31", Vector2(1000, 640 + sin(t) * 6.0), 1.3)
			Art.puppet(n, "david", Vector2(640, 690), 1.0, {"t": t, "cheer": 0.5 + 0.5 * sin(t * 3.0)})
		"stirring":
			Art.sprite(n, "static/static_day1", Vector2(1040, 660 + sin(t) * 4.0), 0.9, Color(1, 1, 1, 0.6 + 0.2 * sin(t * 2.0)))
			Art.puppet(n, "david", Vector2(640, 690), 1.0, {"t": t})
		_:
			Art.puppet(n, "david", Vector2(640, 690), 1.0, {"t": t, "head": "head_scared", "tint": Color(0.5, 0.45, 0.6)})
