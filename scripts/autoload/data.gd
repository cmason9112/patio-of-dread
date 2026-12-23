extends Node
## Loads every JSON data file once. Content lives in data/, so new films,
## guests, buildables, favors and seasons need no code changes.

var films: Dictionary = {}          # id -> film
var film_list: Array = []
var genres: Array = []
var starting_library: Array = []
var guests: Dictionary = {}         # id -> guest
var guest_order: Array = []
var quirks: Dictionary = {}
var buildables: Dictionary = {}     # id -> buildable
var dialogue: Dictionary = {}       # all written dialogue (data/dialogue.json)
var buildable_order: Array = []
var adjacency: Array = []
var grid: Dictionary = {}
var refund := 0.5
var favors: Dictionary = {}
var favor_order: Array = []
var season: Dictionary = {}
var solids: Dictionary = {}          # bg image -> {top, solids}: footprints of painted props (data/solids.json)


func _ready() -> void:
	load_all("october")


func load_all(season_id: String) -> void:
	solids = _read("res://data/solids.json")
	var f: Dictionary = _read("res://data/films.json")
	genres = f.genres
	starting_library = f.starting_library
	film_list = f.films
	for film in film_list:
		films[film.id] = film
	var g: Dictionary = _read("res://data/guests.json")
	quirks = g.quirks
	for guest in g.guests:
		guests[guest.id] = guest
		guest_order.append(guest.id)
	var b: Dictionary = _read("res://data/buildables.json")
	grid = b.grid
	adjacency = b.adjacency
	refund = b.refund
	for item in b.buildables:
		buildables[item.id] = item
		buildable_order.append(item.id)
	var fv: Dictionary = _read("res://data/favors.json")
	for favor in fv.favors:
		favors[favor.id] = favor
		favor_order.append(favor.id)
	season = _read("res://data/season_%s.json" % season_id)
	dialogue = _read("res://data/dialogue.json")


func _read(path: String) -> Dictionary:
	var text := FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Could not parse %s" % path)
		return {}
	return parsed


func day_info(day: int) -> Dictionary:
	for d in season.calendar:
		if int(d.day) == day:
			return d
	return {"day": day, "type": "regular", "films": 1}


func toll_target(day: int) -> float:
	var key := str(day)
	if season.toll_targets.has(key):
		return float(season.toll_targets[key])
	return -1.0
