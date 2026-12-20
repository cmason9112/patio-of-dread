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


static func button(parent: Node, text: String, pos: Vector2, size: Vector2, cb: Callable, wrap: bool = false) -> Button:
	## wrap: long text wraps inside the button's width instead of stretching it
	## (set before the size, or the button grows to fit one long line).
	var b := Button.new()
	if wrap:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.clip_text = true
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


# ---------------------------------------------------------------- HUD art

## A HUD strip: dark plum with an ink rule and a warm inner line along its bottom.
static func hud_bar(ci: CanvasItem, rect: Rect2) -> void:
	ci.draw_rect(rect, Color(PANEL, 0.94))
	ci.draw_line(Vector2(rect.position.x, rect.end.y - 4), Vector2(rect.end.x, rect.end.y - 4), Color(ACCENT, 0.35), 2.0)
	ci.draw_line(Vector2(rect.position.x, rect.end.y), Vector2(rect.end.x, rect.end.y), INK, 4.0)


## A rounded card with an ink border (for counters and callouts).
static func card(ci: CanvasItem, rect: Rect2, fill: Color = Color("#1a1024")) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(10)
	sb.set_border_width_all(3)
	sb.border_color = INK
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 4
	sb.draw(ci.get_canvas_item(), rect)


## A cartoon heart, full or empty.
static func heart(ci: CanvasItem, c: Vector2, r: float, full: bool) -> void:
	var pts := PackedVector2Array()
	for i in 32:
		var t := TAU * i / 32.0
		pts.append(c + Vector2(16.0 * pow(sin(t), 3), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * r / 16.0)
	ci.draw_colored_polygon(pts, Color("#ff5a7a") if full else Color(0.25, 0.16, 0.3))
	pts.append(pts[0])
	ci.draw_polyline(pts, INK, 3.0)
	if full:
		ci.draw_circle(c + Vector2(-r * 0.4, -r * 0.35), r * 0.18, Color(1, 1, 1, 0.6))


## The daylight bar: a sun slides toward a moon as the bar drains to dusk.
static func sun_bar(ci: CanvasItem, rect: Rect2, k: float, label: String) -> void:
	card(ci, rect.grow(2), Color("#120a18"))
	var col := Color("#ffb347").lerp(Color("#c0392b"), 1.0 - k)
	ci.draw_rect(Rect2(rect.position + Vector2(3, 3), Vector2((rect.size.x - 6) * k, rect.size.y - 6)), col)
	ci.draw_rect(Rect2(rect.position + Vector2(3, 3), Vector2((rect.size.x - 6) * k, (rect.size.y - 6) * 0.35)), Color(1, 1, 1, 0.18))
	var sx := rect.position.x + 3 + (rect.size.x - 6) * k
	ci.draw_circle(Vector2(sx, rect.get_center().y), rect.size.y * 0.55, Color("#ffe066"))
	ci.draw_arc(Vector2(sx, rect.get_center().y), rect.size.y * 0.55, 0, TAU, 20, INK, 3.0)
	var m := Vector2(rect.position.x - 4, rect.get_center().y)
	ci.draw_circle(m, rect.size.y * 0.5, Color("#e8e4f0"))
	ci.draw_circle(m + Vector2(5, -3), rect.size.y * 0.42, Color("#120a18"))
	text(ci, label, Vector2(rect.get_center().x, rect.get_center().y + 6), 16, TEXT, true, true)


## Resource counts as icons with numbers. Returns the x where it ended.
static func res_icons(ci: CanvasItem, pos: Vector2, res: Dictionary, keys: Array = [], size: int = 17) -> float:
	var x := pos.x
	if keys.is_empty():
		keys = res.keys()
	for k in keys:
		if not res.has(k):
			continue
		var name := "pickups/" + str(k)
		if Art.has(name):
			Art.sprite(ci, name, Vector2(x + 16, pos.y + 18), 0.46)
		text(ci, str(int(res[k])), Vector2(x + 36, pos.y + 14), size + 1, TEXT, false, true)
		x += 46 + 11 * str(int(res[k])).length()
	return x


## Small gold diamonds marking an upgraded patio piece (none at level 1).
static func level_pips(ci: CanvasItem, at: Vector2, level: int) -> void:
	for i in level - 1:
		var c := at + Vector2(-i * 13.0, 0)
		var pts := PackedVector2Array([c + Vector2(0, -7), c + Vector2(6, 0), c + Vector2(0, 7), c + Vector2(-6, 0)])
		ci.draw_colored_polygon(pts, Color("#ffd25a"))
		ci.draw_polyline(pts + PackedVector2Array([pts[0]]), INK, 2.0)


## The button for an action as the player is playing now (pad button or key).
## Looked up at run time so scripts that load without the autoloads still compile.
static func btn(action: String) -> String:
	var s = Engine.get_main_loop().root.get_node_or_null("Settings")
	return s.btn(action) if s else action


static func on_pad() -> bool:
	var s = Engine.get_main_loop().root.get_node_or_null("Settings")
	return s != null and s.pad
