class_name SettingsMenu
extends CanvasLayer
## The settings screen: four volume sliders, fullscreen, and keyboard
## bindings (click a key, then press the new one). Opens over the title screen
## or the pause menu. Changes save as you make them.

signal closed

var root: Control
var waiting := ""          # action waiting for its new key
var key_buttons := {}      # action -> Button
var first: Control


static func open(parent: Node, done: Callable = Callable()) -> SettingsMenu:
	var m := SettingsMenu.new()
	if done.is_valid():
		m.closed.connect(done)
	parent.add_child(m)
	return m


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UI.theme()
	add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.02, 0.07, 0.85)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(140, 40)
	panel.size = Vector2(1000, 640)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#1a1024")
	sb.border_color = UI.ACCENT
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(14)
	panel.add_theme_stylebox_override("panel", sb)
	root.add_child(panel)
	UI.heading(root, "SETTINGS", Vector2(180, 56), 44, UI.ACCENT)
	# volumes
	var y := 140.0
	UI.label(root, "SOUND", Vector2(180, y - 26), 18, UI.QUIET)
	for bus in Settings.BUSES:
		UI.label(root, {"Master": "Everything", "Ambience": "Ambience", "Music": "Music", "SFX": "Effects"}[bus], Vector2(180, y), 20, UI.TEXT)
		var s := HSlider.new()
		s.position = Vector2(330, y + 6)
		s.size = Vector2(250, 24)
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = float(Settings.volume[bus])
		s.value_changed.connect(func(v: float):
			Settings.set_volume(bus, v)
			if bus in ["SFX", "Master"]:
				Audio.sfx("pickup", -8.0))
		root.add_child(s)
		if first == null:
			first = s
		y += 52
	var fs := CheckButton.new()
	fs.text = "Fullscreen"
	fs.position = Vector2(180, y + 10)
	fs.add_theme_font_size_override("font_size", 20)
	fs.add_theme_color_override("font_color", UI.INK)
	fs.add_theme_color_override("font_hover_color", UI.INK)
	fs.add_theme_color_override("font_pressed_color", UI.INK)
	fs.add_theme_color_override("font_focus_color", UI.INK)
	fs.button_pressed = Settings.fullscreen
	fs.toggled.connect(Settings.set_fullscreen)
	root.add_child(fs)
	var pad := UI.label(root, "Controllers: left stick or D-pad moves, X attacks, B dodges, A talks and interacts, Start confirms, Y removes a piece, Back pauses. At dusk: LB / RB pick a piece, RT picks a film.", Vector2(180, y + 70), 15, UI.QUIET)
	pad.size = Vector2(420, 120)
	pad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# keys
	UI.label(root, "KEYBOARD (click a key, then press the new one)", Vector2(640, 114), 18, UI.QUIET)
	var ky := 140.0
	for a in Settings.REMAPPABLE:
		UI.label(root, Settings.LABELS[a], Vector2(640, ky), 18, UI.TEXT)
		var b := UI.button(root, Settings.key_name(a), Vector2(860, ky - 4), Vector2(220, 32), _wait_for.bind(a))
		b.add_theme_font_size_override("font_size", 16)
		key_buttons[a] = b
		ky += 36
	UI.button(root, "Reset keys", Vector2(180, 610), Vector2(200, 48), func():
		Settings.reset_keys()
		_refresh_keys())
	var back := UI.button(root, "Back", Vector2(880, 610), Vector2(200, 48), _close)
	back.add_theme_font_size_override("font_size", 20)
	first.grab_focus()


func _wait_for(action: String) -> void:
	waiting = action
	_refresh_keys()
	key_buttons[action].text = "press a key..."


func _refresh_keys() -> void:
	for a in key_buttons:
		key_buttons[a].text = Settings.key_name(a)


func _input(event: InputEvent) -> void:
	if waiting != "" and event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.physical_keycode != KEY_ESCAPE or waiting == "pause":
			Settings.rebind(waiting, event.physical_keycode)
		waiting = ""
		_refresh_keys()
		return
	if waiting == "" and (event.is_action_pressed("pause") or event.is_action_pressed("cancel")):
		get_viewport().set_input_as_handled()
		_close()


func _close() -> void:
	closed.emit()
	queue_free()
