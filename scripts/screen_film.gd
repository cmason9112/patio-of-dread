class_name ScreenFilm
## What plays on the patio screen: a little silhouette movie in five shots,
## timed to the film's progress (0..1).
##   0.00  establishing: the genre's set pans by under the title card
##   0.18  the stroll: a guest wanders across; the villain peeks in the back
##   0.45  the chase: the villain runs them down (comedies flip it halfway)
##   0.75  the jump scare: the villain lunges at the camera, with a flash
##   0.90  THE END?
## The villain is the film's Villain Echo and the lead is one of tonight's
## guests, both drawn as dark silhouettes against the set. Everything is kept
## inside the screen rectangle (no clipping), so actors fade at the edges.

const INK := Color(0.06, 0.03, 0.08)
const SET_H := 96.0        # rows of the 120-px set shown, which zooms it a little
const SET_TOP := 12.0


static func set_name(genre: String) -> String:
	return "scenes/" + genre.to_lower()


static func draw(ci: CanvasItem, r: Rect2, film: Dictionary, prog: float, t: float, lead: String) -> void:
	var genre: String = film.get("genre", "Classic")
	var villain: String = "echoes/" + str(film.get("echo", "static"))
	if not Art.has(villain):
		villain = "echoes/static"
	var tex := Art.tex(set_name(genre))
	var ground := r.end.y - 10.0
	# the set, panning slowly across the whole film
	if tex != null:
		var src_w := r.size.x * SET_H / r.size.y
		var pan := (tex.get_width() - src_w) * clampf(prog, 0.0, 1.0)
		ci.draw_texture_rect_region(tex, r, Rect2(pan, SET_TOP, src_w, SET_H))
	else:
		ci.draw_rect(r, UI.GENRE_COLORS.get(genre, UI.TEXT).darkened(0.6))
	var silly := genre in ["Comedy", "Family"]
	if prog < 0.18:
		var a := clampf(1.0 - (prog - 0.1) / 0.06, 0.0, 1.0)
		ci.draw_rect(r, Color(0, 0, 0, 0.45 * a))
		UI.title(ci, film.title, r.get_center() + Vector2(0, 10), 28, Color(1, 1, 1, a), true)
	elif prog < 0.45:
		var k := (prog - 0.18) / 0.27
		_lead(ci, lead, Vector2(lerpf(r.position.x + 40, r.end.x - 60, k), ground), t, 0.45, false, 1.0)
		var peek := clampf(sin(k * PI) * 1.4, 0.0, 1.0)
		Art.sprite(ci, villain, Vector2(r.end.x - 120, ground - 8), 0.13, Color(INK, 0.85 * peek))
	elif prog < 0.75:
		var k := (prog - 0.45) / 0.3
		var lap := fmod(k * 2.0, 1.0)
		var flip := silly and k > 0.5        # in a comedy, the lead turns the tables
		# actors stay inside the screen and fade in and out at its edges
		var x0 := r.position.x + 30.0
		var x1 := r.end.x - 30.0
		var front := lerpf(x0 + 130.0, x1, lap)
		var back := front - 130.0
		var fade := clampf(minf(lap / 0.12, (1.0 - lap) / 0.12), 0.0, 1.0)
		var hop := absf(sin(t * 12.0)) * 6.0
		var c := Color(INK, fade)
		if flip:
			Art.sprite(ci, villain, Vector2(front, ground - hop), 0.2, c, true)
			_lead(ci, lead, Vector2(back, ground), t * 2.0, 0.45, true, fade)
		else:
			_lead(ci, lead, Vector2(front, ground), t * 2.0, 0.45, true, fade)
			Art.sprite(ci, villain, Vector2(back, ground - hop * 0.5), 0.2, c)
	elif prog < 0.9:
		var k := (prog - 0.75) / 0.15
		var lunge := 0.14 + 0.2 * smoothstep(0.0, 0.35, k)
		var shake := Vector2(sin(t * 50.0), cos(t * 43.0)) * 3.0 * (1.0 - k)
		Art.sprite(ci, villain, Vector2(r.get_center().x, r.end.y - 2.0) + shake, lunge, INK)
		if k < 0.12:
			ci.draw_rect(r, Color(1, 1, 1, 0.8 * (1.0 - k / 0.12)))
	else:
		ci.draw_rect(r, Color(0, 0, 0, 0.55))
		UI.title(ci, "THE END?", r.get_center() + Vector2(0, 10), 30, Color("#ff5a5a"), true)
	# old-film touches: a couple of scratches and a gentle flicker
	for i in 2:
		var sx := r.position.x + fmod(t * (97.0 + i * 61.0) + i * 300.0, r.size.x)
		ci.draw_line(Vector2(sx, r.position.y), Vector2(sx + 2, r.end.y), Color(1, 1, 1, 0.12), 1.0)
	ci.draw_rect(r, Color(0, 0, 0, 0.06 + 0.05 * sin(t * 9.0) * sin(t * 3.7)))


static func _lead(ci: CanvasItem, lead: String, feet: Vector2, t: float, sc: float, running: bool, alpha: float) -> void:
	if lead == "" or not Art.manifest().get("characters", {}).has(lead):
		lead = "david"
	Art.puppet(ci, lead, feet, sc, {"t": t, "walk": 1.0, "tint": Color(INK, alpha), "head": "head_scared" if running and lead == "david" else ""})
