extends Control
## The opening: September 30th, the projector clicks on by itself, and the
## Static introduces itself to David.

var art: Node2D
var t := 0.0
var talking := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UI.backdrop(self, "bg/backyard_night", Color(0.55, 0.5, 0.7))
	art = Art.layer(self, _draw_art)
	Audio.sfx("static_surge", -10.0, 0.0)
	var wait := 0.2 if get_meta("autotest", false) else 2.2
	get_tree().create_timer(wait).timeout.connect(_talk)


func _talk() -> void:
	talking = true
	Audio.sfx("glitch", -8.0, 0.0)
	Dialogue.open(self, Data.dialogue.intro, "The Static", {"sprite": "static/static_day1", "scale": 1.2, "color": Color("#c08aff"), "alpha": 0.9},
		func(): Game.goto(Game.morning_phase()), get_meta("autotest", false))


func _process(delta: float) -> void:
	t += delta
	art.queue_redraw()


func _draw_art(n: Node2D) -> void:
	# the bedsheet screen fizzing with snow, David with an armful of chairs
	var scr := Rect2(340, 150, 600, 220)
	Art.sprite_xy(n, "patio/screen", Vector2(640, 380), Vector2(0.8, 0.9))
	var r := RandomNumberGenerator.new()
	r.seed = int(t * 12.0)
	for k in 180:
		var p := Vector2(r.randf_range(scr.position.x + 20, scr.end.x - 20), r.randf_range(scr.position.y + 30, scr.end.y - 40))
		var g := r.randf_range(0.4, 1.0)
		n.draw_rect(Rect2(p, Vector2(r.randf_range(2, 9), 2)), Color(g * 0.85, g * 0.8, g, 0.55))
	if not talking:
		var k := clampf(t / 2.2, 0.0, 1.0)
		Art.sprite(n, "static/static_day1", Vector2(640, 380 - 30 * k), 0.4 + 0.6 * k, Color(1, 1, 1, k * 0.8))
	Art.sprite(n, "patio/projector", Vector2(640, 640), 1.0)
	if talking:
		return
	Art.shadow(n, Vector2(300, 680), 130)
	Art.puppet(n, "david", Vector2(300, 680), 1.3, {"t": t, "head": "head_scared" if t > 1.0 else ""})
	Art.sprite(n, "patio/lawn_chair", Vector2(380, 690), 0.9)
