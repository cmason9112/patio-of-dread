class_name Dialogue
extends CanvasLayer
## A text-only conversation pop-up: David on the left, one other character on
## the right, a typed-out line in a box underneath. E / Enter / click / A goes
## on (first finishing the line), Esc / Y skips to the end.
##
## Lines are {"who": "d" | "o" | "n", "text": "..."}: David, the other
## character, or a narrator line with no speaker.

signal finished

const TYPE_SPEED := 45.0   # characters per second
const BOX := Rect2(90, 520, 1100, 176)

var lines: Array = []
var other_name := ""
var other: Dictionary = {}   # how to draw the other side: {puppet: id} or {sprite: name, scale: s}, plus optional "extra" sprite
var name_colors := {"d": Color("#ffb347"), "o": Color("#c08aff")}
var i := 0
var shown := 0.0
var t := 0.0
var auto := false
var auto_t := 0.0
var stage: Node2D
var text_label: Label
var closed := false


## Opens a conversation over `parent`. `done` runs once it closes.
static func open(parent: Node, convo: Array, oname: String, odraw: Dictionary, done: Callable = Callable(), is_auto: bool = false) -> Dialogue:
	var d := Dialogue.new()
	d.lines = convo
	d.other_name = oname
	d.other = odraw
	d.auto = is_auto
	if done.is_valid():
		d.finished.connect(done)
	parent.add_child(d)
	return d


func _ready() -> void:
	add_to_group("dialogue")
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	stage = Node2D.new()
	stage.draw.connect(_draw_stage)
	add_child(stage)
	text_label = Label.new()
	text_label.position = BOX.position + Vector2(36, 56)
	text_label.size = Vector2(BOX.size.x - 72, BOX.size.y - 70)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_font_size_override("font_size", 23)
	text_label.add_theme_color_override("font_color", UI.TEXT)
	add_child(text_label)
	if other.has("color"):
		name_colors["o"] = other.color
	_show_line()


func _line() -> Dictionary:
	return lines[mini(i, lines.size() - 1)]


func _show_line() -> void:
	shown = 0.0
	var l := _line()
	text_label.text = str(l.text)
	text_label.visible_characters = 0
	var narr: bool = l.who == "n"
	text_label.add_theme_color_override("font_color", UI.QUIET if narr else UI.TEXT)


func _process(delta: float) -> void:
	t += delta
	shown += delta * TYPE_SPEED
	text_label.visible_characters = int(shown)
	stage.queue_redraw()
	if auto:
		auto_t += delta
		if auto_t > 0.4:
			auto_t = 0.0
			_advance()


func _input(event: InputEvent) -> void:
	if closed:
		return
	var go: bool = event.is_action_pressed("interact") or event.is_action_pressed("confirm") or event.is_action_pressed("attack") \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if go:
		get_viewport().set_input_as_handled()
		_advance()
	elif event.is_action_pressed("cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_close()


func _advance() -> void:
	if shown < str(_line().text).length():
		shown = 9999.0   # finish the line first
		return
	i += 1
	if i >= lines.size():
		_close()
	else:
		Audio.sfx("click", -14.0, 0.05)
		_show_line()


func _close() -> void:
	if closed:
		return
	closed = true
	finished.emit()
	queue_free()


func _draw_stage() -> void:
	var n := stage
	n.draw_rect(Rect2(0, 0, 1280, 720), Color(0.05, 0.02, 0.08, 0.72))
	# a pool of light for the two of them to stand in
	n.draw_circle(Vector2(360, 500), 170, Color(1, 0.85, 0.6, 0.05))
	n.draw_circle(Vector2(920, 500), 170, Color(0.75, 0.6, 1, 0.05))
	var who: String = _line().who
	var lit_d := Color.WHITE if who != "o" else Color(0.55, 0.5, 0.62)
	var lit_o := Color.WHITE if who != "d" else Color(0.55, 0.5, 0.62)
	Art.shadow(n, Vector2(360, 512), 150)
	Art.puppet(n, "david", Vector2(360, 512), 2.0, {"t": t, "facing": 1.0, "tint": lit_d,
		"cheer": 0.25 * absf(sin(t * 6.0)) if who == "d" and shown < str(_line().text).length() else 0.0,
		"head": str(other.get("david_head", ""))})
	var bob := sin(t * 1.4) * 5.0
	if other.has("puppet"):
		Art.shadow(n, Vector2(920, 512), 150)
		Art.puppet(n, str(other.puppet), Vector2(920, 512), float(other.get("scale", 2.0)), {"t": t + 1.7, "facing": -1.0, "tint": lit_o,
			"cheer": 0.25 * absf(sin(t * 6.0)) if who == "o" and shown < str(_line().text).length() else 0.0})
	elif other.has("sprite"):
		Art.sprite(n, str(other.sprite), Vector2(920, 512 + bob) + other.get("offset", Vector2.ZERO), float(other.get("scale", 1.0)),
			Color(lit_o, float(other.get("alpha", 1.0))))
	if other.has("extra"):
		Art.sprite_xy(n, str(other.extra), Vector2(1090, 512), Vector2(-1.4, 1.4), lit_o)
	UI.card(n, BOX, Color("#1a1024", 0.96))
	if who != "n":
		var nm := "David" if who == "d" else other_name
		var plate := Rect2(BOX.position + Vector2(24, -22), Vector2(maxf(140.0, nm.length() * 15.0 + 40.0), 44))
		UI.card(n, plate, Color("#2a1838"))
		UI.title(n, nm, plate.position + Vector2(20, 32), 24, name_colors[who])
	var done_typing: bool = shown >= str(_line().text).length()
	if done_typing and int(t * 2.5) % 2 == 0:
		var go := UI.btn("interact") if UI.on_pad() else "%s / Enter" % UI.btn("interact")
		UI.text(n, ("%s  >" if i < lines.size() - 1 else "%s  (done)") % go, BOX.end - Vector2(150, 18), 16, UI.ACCENT)
	UI.text(n, "%s: skip" % UI.btn("pause"), BOX.end - Vector2(BOX.size.x - 24, 18), 14, UI.QUIET)
