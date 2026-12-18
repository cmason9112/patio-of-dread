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


static func text(canvas: CanvasItem, s: String, pos: Vector2, size: int = 16, color: Color = TEXT, center: bool = false) -> void:
	var font := ThemeDB.fallback_font
	var p := pos
	if center:
		p.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x / 2.0
	canvas.draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
