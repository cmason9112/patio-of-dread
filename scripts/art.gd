class_name Art
## Draws the rendered art: plain sprites and cutout puppets.
## Every image comes from tools/art/build.py, which also writes the manifest:
## each image's offset from its origin (a character's feet, a prop's base),
## and for puppets the joint each part turns around.

const DIR := "res://assets/art/"

static var _manifest: Dictionary = {}
static var _tex: Dictionary = {}
static var _font: Font


static func manifest() -> Dictionary:
	if _manifest.is_empty():
		var f := FileAccess.open(DIR + "manifest.json", FileAccess.READ)
		if f:
			_manifest = JSON.parse_string(f.get_as_text())
	return _manifest


static func has(name: String) -> bool:
	return manifest().get("sprites", {}).has(name)


static func tex(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load(DIR + name + ".png") if has(name) else null
	return _tex[name]


static func display_font() -> Font:
	if _font == null:
		_font = load("res://assets/fonts/Chewy-Regular.ttf")
	return _font


## Drawn big (dialogue close-ups), a sprite swaps to its sharp _hi copy when it has one:
## returns [name to draw, the scale that keeps it the same size on screen].
static func sharp(name: String, sc: float) -> Array:
	var hi := name + "_hi"
	if absf(sc) < 1.25 or not has(hi):
		return [name, 1.0]
	var lo_h := float(manifest().sprites[name].size[1])
	var hi_h := float(manifest().sprites[hi].size[1])
	return [hi, lo_h / hi_h]


static func offset(name: String) -> Vector2:
	var o: Array = manifest().sprites[name].offset
	return Vector2(o[0], o[1])


## Draws a sprite so that its origin lands on pos.
static func sprite_xy(ci: CanvasItem, name: String, pos: Vector2, sc: Vector2, tint: Color = Color.WHITE) -> void:
	var sh := sharp(name, minf(absf(sc.x), absf(sc.y)))
	name = sh[0]
	sc *= float(sh[1])
	var t := tex(name)
	if t == null:
		return
	ci.draw_set_transform(pos, 0.0, sc)
	ci.draw_texture(t, offset(name), tint)
	ci.draw_set_transform(Vector2.ZERO)


static func sprite(ci: CanvasItem, name: String, pos: Vector2, scale: float = 1.0, tint: Color = Color.WHITE, flip: bool = false, rot: float = 0.0) -> void:
	var sh := sharp(name, scale)
	name = sh[0]
	scale *= float(sh[1])
	var t := tex(name)
	if t == null:
		return
	ci.draw_set_transform(pos, rot, Vector2(-scale if flip else scale, scale))
	ci.draw_texture(t, offset(name), tint)
	ci.draw_set_transform(Vector2.ZERO)


## Draws a critter (a pest or a dog) with procedural life on top of its two
## drawn frames: each kind moves in its own style.
##   hop      bounces along, squashing on landing (flamingos, gourdlings)
##   flap     bobs in the air, wings stretching (crows, VHS bats)
##   float    drifts and pulses (inflatables, wisps)
##   lurch    stiff tilting steps (mannequins)
##   grab     sways and clutches (grabbing hands)
##   run      quick trot bounce (dogs)
const CRITTER_STYLE := {
	"feral_inflatable": "float", "lawn_flamingo": "hop", "crow": "flap", "gourdling": "hop",
	"vhs_bat": "flap", "mannequin": "lurch", "wisp": "float", "grabbing_hand": "grab",
	"dog": "run", "beagle": "run",
}

static func critter(ci: CanvasItem, kind: String, pos: Vector2, scale: float, t: float, flip: bool = false,
		tint: Color = Color.WHITE, moving: bool = true, hurt: float = 0.0) -> void:
	var style: String = CRITTER_STYLE.get(kind, "hop")
	var speed := 1.0 if moving else 0.35
	var lift := 0.0
	var sx := 1.0
	var sy := 1.0
	var rot := 0.0
	var fr := int(t * 6.0) % 2
	match style:
		"hop":
			var ph := fmod(t * 2.6 * speed, 1.0)
			lift = sin(ph * PI) * 16.0 * speed
			var land := clampf(1.0 - ph * 6.0, 0.0, 1.0) + clampf((ph - 0.9) * 10.0, 0.0, 1.0)
			sy = 1.0 - 0.14 * land + 0.06 * sin(ph * PI)
			sx = 1.0 + 0.12 * land
		"flap":
			lift = 26.0 + sin(t * 5.0) * 8.0
			sy = 1.0 + 0.1 * sin(t * 18.0)
			rot = 0.12 * sin(t * 3.0)
			fr = int(t * 10.0) % 2
		"float":
			lift = 6.0 + sin(t * 2.2) * 6.0
			sx = 1.0 + 0.05 * sin(t * 3.1)
			sy = 1.0 - 0.05 * sin(t * 3.1)
			rot = 0.08 * sin(t * 1.7)
		"lurch":
			rot = 0.14 * sin(t * 3.0 * speed)
			lift = absf(sin(t * 3.0 * speed)) * 5.0
		"grab":
			rot = 0.2 * sin(t * 4.0)
			sy = 1.0 + 0.12 * sin(t * 8.0)
		"run":
			lift = absf(sin(t * 9.0 * speed)) * 6.0
			sy = 1.0 + 0.05 * sin(t * 18.0 * speed)
			fr = int(t * 9.0) % 2
	if hurt > 0.0:
		sx *= 1.0 + hurt * 1.2
		sy *= 1.0 - hurt * 1.0
		tint = Color(1, 1, 1).lerp(Color(1, 0.4, 0.4), 0.5)
	shadow(ci, pos + Vector2(0, 20), 26.0 * scale / 0.75 * (1.0 - lift / 80.0), 0.25)
	# a kind with a third frame (the gourdling lashing its vines) works it into the cycle: 0, 1, 2, 1
	if style != "flap" and has("pests/%s_2" % kind):
		fr = [0, 1, 2, 1][int(t * 6.0) % 4]
	var name := "pests/%s_%d" % [kind, fr]
	var tx := tex(name)
	if tx == null:
		return
	ci.draw_set_transform(pos + Vector2(0, 22 - lift), rot, Vector2(scale * sx * (-1.0 if flip else 1.0), scale * sy))
	ci.draw_texture(tx, offset(name), tint)
	ci.draw_set_transform(Vector2.ZERO)


## Draws a stretched full-frame image (backgrounds, tiles).
static func frame(ci: CanvasItem, name: String, rect: Rect2, tint: Color = Color.WHITE) -> void:
	var t := tex(name)
	if t:
		ci.draw_texture_rect(t, rect, false, tint)


## Draws a puppet character standing at pos.
## pose keys (all optional):
##   t: time in seconds (idle breathing), walk: 0..1 (stride strength),
##   facing: 1 or -1, head: alternate head image, cheer: 0..1 (arms up),
##   squash: vertical squash, tint: Color, sit: bool (tucks the legs).
static func puppet(ci: CanvasItem, cid: String, pos: Vector2, scale: float = 1.0, pose: Dictionary = {}) -> void:
	if has("characters/%s_full" % cid):
		_painted_body(ci, cid, pos, scale, pose)
		return
	var ch: Dictionary = manifest().get("characters", {}).get(cid, {})
	if ch.is_empty():
		return
	var t: float = pose.get("t", 0.0)
	var walk: float = pose.get("walk", 0.0)
	var facing: float = pose.get("facing", 1.0)
	var cheer: float = pose.get("cheer", 0.0)
	var tint: Color = pose.get("tint", Color.WHITE)
	var sit: bool = pose.get("sit", false)
	var stride := sin(t * 11.0) * walk
	var bounce := -absf(sin(t * 11.0)) * 5.0 * walk
	var breathe := sin(t * 2.2)
	var sq: float = pose.get("squash", 0.0) + breathe * 0.012
	var base := Transform2D(0.0, Vector2(scale * facing, scale * (1.0 - sq)), 0.0, pos + Vector2(0, bounce * scale))
	var piv: Dictionary = ch.pivots
	var angles := {
		"leg_l": stride * 0.45,
		"leg_r": -stride * 0.45,
		"arm_l": -stride * 0.5 + breathe * 0.04 + cheer * 2.3,
		"arm_r": stride * 0.5 - breathe * 0.04 - cheer * 2.3,
		"torso": 0.0,
		"head": sin(t * 1.3) * 0.05 + stride * 0.03,
	}
	var lift := {"head": Vector2(0, breathe * 0.8 - 1.0 * absf(stride))}
	for p in ch.parts:
		var pname: String = p.name
		var follow: String = p.follow
		if sit and pname.begins_with("leg"):
			continue  # seated: the chair hides the legs
		var img := "characters/%s/%s" % [cid, pname]
		if pname == "head" and pose.has("head") and has("characters/%s/%s" % [cid, pose.head]):
			img = "characters/%s/%s" % [cid, pose.head]
		var key := follow if angles.has(follow) else pname
		var pv := Vector2.ZERO
		if piv.has(key):
			pv = Vector2(piv[key][0], piv[key][1])
		var a: float = angles.get(key, 0.0)
		var local := Transform2D(a, pv) * Transform2D(0.0, -pv + lift.get(key, Vector2.ZERO))
		ci.draw_set_transform_matrix(base * local)
		ci.draw_texture(tex(img), offset(img), tint)
	ci.draw_set_transform(Vector2.ZERO)


## A painted character drawn whole: a walking bob and lean, breathing, cheering hop.
static func _painted_body(ci: CanvasItem, cid: String, pos: Vector2, scale: float, pose: Dictionary) -> void:
	var img := "characters/%s_full" % cid
	var t: float = pose.get("t", 0.0)
	var walk: float = pose.get("walk", 0.0)
	var facing: float = pose.get("facing", 1.0)
	var cheer: float = pose.get("cheer", 0.0)
	var tint: Color = pose.get("tint", Color.WHITE)
	var bounce := -absf(sin(t * 11.0)) * 6.0 * walk - absf(sin(t * 7.0)) * 10.0 * cheer
	var lean := sin(t * 11.0) * 0.06 * walk
	var sq: float = pose.get("squash", 0.0) + sin(t * 2.2) * 0.012
	shadow(ci, pos, 34.0 * scale, 0.25)
	var sh := sharp(img, scale)
	img = sh[0]
	var k: float = scale * float(sh[1])   # the sharp copy is bigger: draw it smaller, the same size on screen
	ci.draw_set_transform(pos + Vector2(0, bounce * scale), lean, Vector2(k * facing, k * (1.0 - sq)))
	var tx := tex(img)
	var off := offset(img)
	if pose.get("sit", false):
		# seated: the chair hides the legs, so only the top of the body shows, lowered onto the seat
		var keep := tx.get_height() * 0.62
		ci.draw_texture_rect_region(tx, Rect2(off + Vector2(0, tx.get_height() * 0.38 - 6), Vector2(tx.get_width(), keep)), Rect2(0, 0, tx.get_width(), keep), tint)
	else:
		ci.draw_texture(tx, off, tint)
	ci.draw_set_transform(Vector2.ZERO)


static func shadow(ci: CanvasItem, pos: Vector2, w: float, alpha: float = 0.3) -> void:
	ci.draw_set_transform(pos, 0.0, Vector2(1.0, 0.28))
	ci.draw_circle(Vector2.ZERO, w, Color(0, 0, 0, alpha))
	ci.draw_set_transform(Vector2.ZERO)


## A child canvas node that draws with a callable, so a phase can stack
## layers (background, lit world, unshaded glow, HUD) in a fixed order.
static func layer(parent: Node, draw: Callable, unshaded: bool = false) -> Node2D:
	var n := Node2D.new()
	if unshaded:
		var m := CanvasItemMaterial.new()
		m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		n.material = m
	n.draw.connect(draw.bind(n))
	parent.add_child(n)
	return n


## A HUD layer above the world, untouched by lighting and tint.
static func hud(parent: Node, draw: Callable) -> Node2D:
	var cl := CanvasLayer.new()
	cl.layer = 5
	parent.add_child(cl)
	var n := Node2D.new()
	n.draw.connect(draw.bind(n))
	cl.add_child(n)
	return n


static var _light_tex: Texture2D

static func light_texture() -> Texture2D:
	if _light_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		var gt := GradientTexture2D.new()
		gt.gradient = g
		gt.fill = GradientTexture2D.FILL_RADIAL
		gt.fill_from = Vector2(0.5, 0.5)
		gt.fill_to = Vector2(1.0, 0.5)
		gt.width = 256
		gt.height = 256
		_light_tex = gt
	return _light_tex


static func light(parent: Node, pos: Vector2, color: Color, radius: float, energy: float = 1.0) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = light_texture()
	l.position = pos
	l.color = color
	l.energy = energy
	l.texture_scale = radius / 128.0
	parent.add_child(l)
	return l
