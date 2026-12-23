extends Node2D
## Dusk phase: spend resources on the patio grid, then pick tonight's film(s).

const CELL := 72                     # a touch smaller than at night, so the edge slots fit beside the panel
const ORIGIN := Vector2(60, 150)
const S := CELL / 84.0               # sprite scale

var selected := ""
var cursor := Vector2i(0, 0)
var ui_root: Control
var info: Label
var res_label: Label
var stats: Label
var film_box: GridContainer
var picks: Array = []
var needed := 1
var auto := false
var auto_t := 0.0
var film_cursor := -1
var start_btn: Button
var notice := ""   # one-off message (a failed build, an upgrade) shown instead of the selection line


func _ready() -> void:
	auto = get_meta("autotest", false)
	needed = Game.films_tonight()
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = UI.theme()
	add_child(ui_root)
	var o: Dictionary = Game.last_outing
	var day_type: String = Data.day_info(Game.day).type
	var tag: String = {"double_feature": "  ·  DOUBLE FEATURE + TOLL NIGHT", "marathon": "  ·  HALLOWEEN MARATHON"}.get(day_type, "")
	UI.label(ui_root, "DUSK · %s%s" % [Game.day_name(), tag], Vector2(60, 16), 28, UI.ACCENT)
	var recap: String = str(o.get("note", ""))
	if o.has("got") and not o.got.is_empty():
		recap += "  Brought home: %s." % UI.cost_text(o.got)
	if o.get("film", "") != "":
		recap += "  New film: %s." % Data.films[o.film].title
	for gid in o.get("joined", []):
		recap += "  %s joined!" % Data.guests[gid].name
	var r := UI.label(ui_root, recap, Vector2(60, 56), 16, UI.QUIET)
	r.size = Vector2(1160, 40)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	res_label = UI.label(ui_root, "", Vector2(760, 22), 17, UI.TEXT)
	info = UI.label(ui_root, "", Vector2(60, 606), 16, UI.ACCENT)
	stats = UI.label(ui_root, "", Vector2(60, 634), 15, UI.TEXT)
	_palette()
	_films()
	Settings.show_tip(self, "build", "Dusk: time to build. Seats and snack tables go on the deck. Gear and decor (heaters, lights, fog, tombstones, jack-o'-lanterns) go in the edge slots along the house wall and the fence. Click a placed piece to upgrade it, then pick tonight's film and start the screening.")
	start_btn = UI.button(ui_root, "Start the screening", Vector2(880, 650), Vector2(360, 50), _start_night)
	_refresh()


func _palette() -> void:
	UI.label(ui_root, "BUILD: seats and snacks on the deck, gear and decor in the edge slots", Vector2(760, 100), 15, UI.QUIET)
	# two compact columns: name on top, cost under it; pieces unlock as October goes on
	var i := 0
	for bid in Game.unlocked_pieces():
		var b: Dictionary = Data.buildables[bid]
		var fresh := int(b.get("unlock_day", 1)) > 1 and Game.day - int(b.unlock_day) < 7
		var pos := Vector2(760 + (i % 2) * 244, 124 + (i / 2) * 43)
		var btn := UI.button(ui_root, "%s%s\n%s" % [b.name, "  NEW" if fresh else "", UI.cost_text(Game.cost_of(bid))], pos, Vector2(238, 40), _select.bind(bid))
		btn.add_theme_font_size_override("font_size", 12)
		btn.icon = Art.tex("patio/" + bid)
		btn.expand_icon = true
		btn.clip_text = true
		btn.tooltip_text = "%s · %s" % [b.name, _describe(bid)]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		i += 1


func _films() -> void:
	UI.label(ui_root, "TONIGHT'S FILM%s (pick %d)" % ["S" if needed > 1 else "", needed], Vector2(760, 530), 16, UI.QUIET)
	# a two-column grid when the marathon needs more films than fit in a column
	film_box = GridContainer.new()
	film_box.columns = 1 if needed <= 2 else 2
	film_box.position = Vector2(760, 552)
	ui_root.add_child(film_box)
	for fid in Game.film_offer(3 if needed == 1 else needed + 1):
		var f: Dictionary = Data.films[fid]
		var b := Button.new()
		b.text = "%s (%d) · %s · Dread %d" % [f.title, f.year, f.genre, f.dread]
		if needed > 2:
			b.custom_minimum_size = Vector2(238, 0)
			b.clip_text = true
			b.tooltip_text = b.text
			b.text = "%s · D%d" % [f.title, f.dread]
		b.toggle_mode = true
		b.add_theme_font_size_override("font_size", 14)
		var gcol: Color = UI.GENRE_COLORS.get(f.genre, UI.TEXT)
		for fc in ["font_color", "font_hover_color", "font_focus_color"]:
			b.add_theme_color_override(fc, gcol.darkened(0.6))
		b.add_theme_color_override("font_pressed_color", UI.INK)
		b.toggled.connect(_pick.bind(fid, b))
		film_box.add_child(b)


func _select(bid: String) -> void:
	selected = bid
	Audio.sfx("click", -8.0, 0.0)
	_refresh()


func _pick(on: bool, fid: String, b: Button) -> void:
	if on:
		if picks.size() >= needed:
			b.set_pressed_no_signal(false)
			return
		picks.append(fid)
	else:
		picks.erase(fid)
	_refresh()


func _start_night() -> void:
	if picks.size() < needed:
		for b in film_box.get_children():
			if picks.size() >= needed:
				break
			if not b.button_pressed:
				b.button_pressed = true
	Game.tonight = picks.duplicate()
	Game.goto("night")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var cell := _cell_at(event.position)
		if Game.in_patio(cell):
			cursor = cell
			if event.button_index == MOUSE_BUTTON_LEFT:
				_place(cell)
			elif event.button_index == MOUSE_BUTTON_RIGHT:
				if Game.remove(cell):
					Audio.sfx("unbuild", -6.0)
			_refresh()
	elif event is InputEventMouseMotion:
		var cell := _cell_at(event.position)
		if Game.in_patio(cell):
			cursor = cell
			queue_redraw()
	if event.is_action_pressed("move_left"):
		cursor.x = max(0, cursor.x - 1)
	elif event.is_action_pressed("move_right"):
		cursor.x = min(int(Data.grid.cols), cursor.x + 1)
	elif event.is_action_pressed("move_up"):
		cursor.y = max(0, cursor.y - 1)
	elif event.is_action_pressed("move_down"):
		cursor.y = min(int(Data.grid.rows), cursor.y + 1)
	elif event.is_action_pressed("interact"):
		_place(cursor)
	elif event.is_action_pressed("cancel"):
		if Game.remove(cursor):
			Audio.sfx("unbuild", -6.0)
	elif event.is_action_pressed("confirm"):
		_start_night()
	elif event.is_action_pressed("next_piece") or event.is_action_pressed("prev_piece"):
		var list := Game.unlocked_pieces()
		var k := list.find(selected)
		k = (k + (1 if event.is_action_pressed("next_piece") else -1) + list.size()) % list.size() if k >= 0 else 0
		_select(list[k])
	elif event.is_action_pressed("next_film"):
		# moves along the offered films, ticking the next one (and dropping the oldest pick when full)
		var btns := film_box.get_children()
		film_cursor = (film_cursor + 1) % btns.size()
		var b: Button = btns[film_cursor]
		if not b.button_pressed:
			if picks.size() >= needed:
				for o in btns:
					if o.button_pressed and o != b:
						o.button_pressed = false
						break
			b.button_pressed = true
	_refresh()


func _place(cell: Vector2i) -> void:
	if Game.patio.has(cell) and (selected == "" or Game.patio[cell] == selected):
		# clicking a placed piece with the same piece selected (or nothing) upgrades it
		var name: String = Data.buildables[Game.patio[cell]].name
		if Game.level_of(cell) >= Game.MAX_LEVEL:
			notice = "%s is already at the top level." % name
		elif Game.upgrade(cell):
			Audio.sfx("favor", -6.0)
			notice = "%s upgraded to level %d!" % [name, Game.level_of(cell)]
		else:
			notice = "Not enough to upgrade %s: needs %s." % [name, UI.cost_text(Game.upgrade_cost(cell))]
	elif selected != "" and Game.place(cell, selected):
		Audio.sfx("build", -6.0)
	elif selected != "" and not Game.slot_fits(cell, selected):
		notice = ("%s goes in an edge slot along the house wall or fence." if Game.goes_on_edge(selected)
			else "%s goes on the deck.") % Data.buildables[selected].name
	elif selected != "":
		notice = "Can't build %s there (taken by another piece, or not enough resources)." % Data.buildables[selected].name


func _cell_at(p: Vector2) -> Vector2i:
	var local := (p - ORIGIN) / CELL
	return Vector2i(int(floor(local.x)), int(floor(local.y)))


func _refresh() -> void:
	var sel := "Selected: %s · %s" % [Data.buildables[selected].name, _describe(selected)] if selected != "" else "Pick something to build: click it, or %s / %s." % [Settings.btn("prev_piece"), Settings.btn("next_piece")]
	res_label.text = ""
	queue_redraw()
	if Game.patio.has(cursor):
		var cell := cursor
		var b: Dictionary = Data.buildables[Game.patio[cell]]
		var up := Game.upgrade_cost(cell)
		sel = "%s · level %d/%d · %s" % [b.name, Game.level_of(cell), Game.MAX_LEVEL,
			("click it to upgrade (+50%%): %s" % UI.cost_text(up)) if not up.is_empty() else "fully upgraded"]
		if selected != "" and selected != Game.patio[cell]:
			sel += " · right-click to remove"
	if notice != "":
		sel = notice
		notice = ""
	info.text = sel
	start_btn.text = "Start the screening (%s)" % Settings.btn("confirm")
	var crowd := Game.crowd_genres()
	var cg: Array = []
	for g in crowd:
		cg.append("%s %d" % [g, crowd[g]])
	var over := Game.power_use() > Game.power_supply()
	stats.text = "Seats %d for %d guests · Dread %.0f · Comfort %.0f · Warmth %.0f · Power %.0f/%.0f%s\nCrowd loves: %s · Entity Power %.0f" % [
		Game.seat_cells().size(), Game.roster.size(), Game.dread(), Game.comfort(), Game.warmth(),
		Game.power_use(), Game.power_supply(), "  OVERLOAD: the TV will glitch" if over else "",
		", ".join(cg), Game.entity_power]
	queue_redraw()


func _describe(bid: String) -> String:
	var b: Dictionary = Data.buildables[bid]
	var bits: Array = [b.cat]
	for k in ["seats", "dread", "comfort", "warmth", "power", "power_supply", "capacity"]:
		if b.has(k):
			bits.append("%s %s" % [k.replace("_", " "), str(b[k])])
	if b.has("ritual"):
		bits.append("+%d%% Entity Power" % int(float(b.ritual) * 100))
	return ", ".join(bits)


func _process(delta: float) -> void:
	if not auto:
		return
	auto_t += delta
	if auto_t > 0.5:
		auto_t = -999.0
		# Autotest: build what we can afford, then start.
		for bid in ["lawn_chair", "jack_o_lantern", "tombstone", "cider_cauldron", "lawn_chair", "scarecrow", "popcorn_machine", "coffin_couch"]:
			for cell in Game.all_slots():
				if Game.place(cell, bid):
					break
		# from week 2 the bot upgrades its decor when it can spare the materials
		if Game.day >= 8:
			for cell in Game.patio.keys():
				if Game.patio[cell] in ["tombstone", "jack_o_lantern", "cider_cauldron"]:
					Game.upgrade(cell)
		_start_night()


func _draw() -> void:
	Art.frame(self, "bg/backyard_dusk", Rect2(0, 0, 1280, 720))
	UI.hud_bar(self, Rect2(0, 0, 1280, 96))
	UI.card(self, Rect2(748, 100, 524, 612), Color(UI.BG, 0.85))
	UI.res_icons(self, Vector2(760, 8), Game.resources, Game.RESOURCE_KEYS)
	var cols := int(Data.grid.cols)
	var rows := int(Data.grid.rows)
	var w := cols * CELL
	# the bedsheet screen, squashed so it fits above the deck
	Art.sprite_xy(self, "patio/screen", ORIGIN + Vector2(w / 2.0, -4), Vector2(S, 0.42 * S))
	UI.title(self, "SCREEN", ORIGIN + Vector2(w / 2.0, -24), 17, UI.INK, true)
	for y in rows:
		for x in cols:
			var r := Rect2(ORIGIN + Vector2(x, y) * CELL, Vector2(CELL, CELL))
			Art.frame(self, "patio/deck_%d" % ((x + y) % 2), r)
	draw_rect(Rect2(ORIGIN, Vector2(w, rows * CELL)), UI.INK, false, 4)
	# edge slots: lit up when the selected piece belongs there
	var edge_hint := selected != "" and Game.goes_on_edge(selected)
	for cell in Game.edge_cells():
		var r := Rect2(ORIGIN + Vector2(cell) * CELL, Vector2(CELL, CELL)).grow(-4)
		draw_rect(r, Color(0.1, 0.08, 0.12, 0.55))
		draw_rect(r, Color(UI.ACCENT, 0.7) if edge_hint else Color(1, 1, 1, 0.25), false, 2)
	UI.text(self, "HOUSE WALL", ORIGIN + Vector2(w + CELL / 2.0, -8), 11, UI.QUIET, true)
	UI.text(self, "FENCE LINE · gear and decor", ORIGIN + Vector2(w / 2.0, (rows + 1) * CELL + 10), 11, UI.QUIET, true)
	for cell in Game.all_slots():
		var base := ORIGIN + Vector2(cell.x + 0.5, cell.y + 1.0) * CELL - Vector2(0, 7)
		if cell == Game.fire_cell():
			Art.sprite(self, "patio/fire_pit", base + Vector2(0, -4), S)
			Art.sprite(self, "patio/flames_%d" % (int(Time.get_ticks_msec() / 120.0) % 3), base + Vector2(0, -31), 0.8 * S)
		elif Game.patio.has(cell):
			Art.sprite(self, "patio/" + Game.patio[cell], base, S)
			UI.level_pips(self, base + Vector2(CELL * 0.32, -8), Game.level_of(cell))
	# cursor and a ghost of the selected piece
	var cr := Rect2(ORIGIN + Vector2(cursor) * CELL, Vector2(CELL, CELL)).grow(-2)
	draw_rect(cr, Color(UI.ACCENT, 0.18))
	draw_rect(cr, UI.ACCENT, false, 4)
	if selected != "" and not Game.patio.has(cursor) and cursor != Game.fire_cell():
		var ok := Game.can_place(cursor, selected)
		Art.sprite(self, "patio/" + selected, ORIGIN + Vector2(cursor.x + 0.5, cursor.y + 1.0) * CELL - Vector2(0, 7), S,
			Color(1, 1, 1, 0.55) if ok else Color(1, 0.4, 0.4, 0.55))
