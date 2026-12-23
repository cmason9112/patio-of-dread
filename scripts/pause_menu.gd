class_name PauseMenu
extends CanvasLayer
## Esc / P / controller Back pauses the game: Resume, Settings, Quit to title,
## Quit game. The run autosaves at the start of each day, so quitting to the
## title loses only today's progress.

const PAUSABLE := ["intro", "expedition", "errand", "build", "night", "tally"]

var phase := ""
var root: Control
var settings: SettingsMenu


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause") or settings != null:
		return
	if root != null:
		get_viewport().set_input_as_handled()
		resume()
	elif phase in PAUSABLE and get_tree().get_nodes_in_group("dialogue").is_empty():
		get_viewport().set_input_as_handled()
		open()


func open() -> void:
	get_tree().paused = true
	Audio.sfx("click", -8.0, 0.0)
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UI.theme()
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.02, 0.07, 0.75)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	UI.heading(root, "PAUSED", Vector2(520, 150), 64, UI.ACCENT)
	var y := 270
	var first: Button = null
	for item in [["Resume", resume], ["Settings", _settings], ["Quit to title", _quit_title], ["Quit game", func(): get_tree().quit()]]:
		var b := UI.button(root, item[0], Vector2(490, y), Vector2(300, 50), item[1])
		if first == null:
			first = b
		y += 64
	UI.label(root, "Your run saves at the start of each day. Quitting now loses today's progress.", Vector2(330, y + 10), 16, UI.QUIET)
	first.grab_focus()


func resume() -> void:
	if root:
		root.queue_free()
		root = null
	get_tree().paused = false


func _settings() -> void:
	root.visible = false
	settings = SettingsMenu.open(self, func():
		settings = null
		root.visible = true
		root.get_child(2).grab_focus() if root.get_child_count() > 2 else null)


func _quit_title() -> void:
	resume()
	Game.goto("title")
