class_name UI
## Small helpers for gray-box screens: labels, buttons and colors.

const BG := Color("#1b1024")
const PANEL := Color("#2b1a3a")
const INK := Color("#1c1020")
const TEXT := Color("#f6e7cf")
const QUIET := Color("#c9b6d9")
const ACCENT := Color("#ffb347")
const GENRE_COLORS := {
	"Family": Color("#96d0e3"), "Slasher": Color("#ff6a3d"), "Comedy": Color("#9ee34a"),
	"Classic": Color("#f6e7cf"), "Creature": Color("#c08aff"), "Supernatural": Color("#6fe0d0"),
}
const RES_COLORS := {
	"wood": Color("#c8955a"), "pumpkins": Color("#f28a1e"), "fabric": Color("#d977b8"),
	"parts": Color("#9aa7b8"), "candy": Color("#ff5a7a"), "ecto": Color("#7cf2a0"),
}


static func label(parent: Node, text: String, pos: Vector2, size: int = 20, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l


## A big hand-lettered heading label.
static func heading(parent: Node, text: String, pos: Vector2, size: int = 40, color: Color = ACCENT) -> Label:
	var l := label(parent, text, pos, size, color)
	l.add_theme_font_override("font", Art.display_font())
	l.add_theme_constant_override("outline_size", maxi(6, size / 5))
	return l


## A full-screen backdrop image behind a menu screen.
static func backdrop(parent: Control, image: String, tint: Color = Color.WHITE) -> TextureRect:
	var r := TextureRect.new()
	r.texture = Art.tex(image)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.modulate = tint
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


static func button(parent: Node, text: String, pos: Vector2, size: Vector2, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


static func resources_text(res: Dictionary) -> String:
	var parts: Array = []
	for k in ["wood", "pumpkins", "fabric", "parts", "candy", "ecto"]:
		parts.append("%s %d" % [k.capitalize(), int(res.get(k, 0))])
	return "   ".join(parts)


static func cost_text(cost: Dictionary) -> String:
	var parts: Array = []
	for k in cost:
		parts.append("%d %s" % [int(cost[k]), k])
	return ", ".join(parts)


static func text(canvas: CanvasItem, s: String, pos: Vector2, size: int = 16, color: Color = TEXT, center: bool = false, outline: bool = false, font: Font = null) -> void:
	var f := font if font else ThemeDB.fallback_font
	var p := pos
	if center:
		p.x -= f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	if outline:
		canvas.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, maxi(4, size / 4), INK)
	canvas.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


## Big hand-lettered text (the display font) with an ink outline.
static func title(canvas: CanvasItem, s: String, pos: Vector2, size: int = 32, color: Color = ACCENT, center: bool = false) -> void:
	text(canvas, s, pos, size, color, center, true, Art.display_font())


## The game-wide look for buttons and labels: cream VHS-label buttons with ink borders.
static var _theme: Theme

static func theme() -> Theme:
	if _theme == null:
		_theme = make_theme()
	return _theme


static func make_theme() -> Theme:
	var t := Theme.new()
	var mk := func(bg: Color, border: Color) -> StyleBoxFlat:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = border
		sb.set_border_width_all(4)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = 4
		sb.shadow_offset = Vector2(0, 3)
		return sb
	t.set_stylebox("normal", "Button", mk.call(Color("#f6e7cf"), INK))
	t.set_stylebox("hover", "Button", mk.call(Color("#ffd9a0"), INK))
	t.set_stylebox("pressed", "Button", mk.call(Color("#ffb347"), INK))
	t.set_stylebox("focus", "Button", mk.call(Color(0, 0, 0, 0), ACCENT))
	t.set_stylebox("disabled", "Button", mk.call(Color("#8f7ea0"), INK))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color("#3a2a48"))
	t.set_color("font_outline_color", "Label", INK)
	t.set_constant("outline_size", "Label", 5)
	return t
