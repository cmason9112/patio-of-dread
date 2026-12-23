extends Node
## Swaps the phase screens: title, expedition, build, night, tally, ending.

const PHASES := {
	"title": "res://scripts/phases/title.gd",
	"intro": "res://scripts/phases/intro.gd",
	"expedition": "res://scripts/phases/expedition.gd",
	"errand": "res://scripts/phases/errand.gd",
	"build": "res://scripts/phases/build.gd",
	"night": "res://scripts/phases/night.gd",
	"tally": "res://scripts/phases/tally.gd",
	"ending": "res://scripts/phases/ending.gd",
}

var current: Node = null
var pause_menu: PauseMenu
var autotest := false
var shots := ""          # folder for screenshots when run with --shots=<dir>
var shot_taken := {}
var shot_delay := -1.0   # seconds of game time before a shot (default depends on the phase)
var start_favors: PackedStringArray = []
var start_day := 1       # --day=N starts the autotest run on day N (e.g. 6 for the boss)


func _ready() -> void:
	get_tree().root.theme = UI.theme()
	pause_menu = PauseMenu.new()
	add_child(pause_menu)
	Game.phase_requested.connect(_show)
	autotest = OS.get_cmdline_user_args().has("--autotest")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.substr(8)
		if a.begins_with("--shot-delay="):
			shot_delay = float(a.substr(13))
		if a.begins_with("--day="):
			start_day = int(a.substr(6))
		if a.begins_with("--favors="):
			start_favors = a.substr(9).split(",")
	if autotest:
		Game.new_run(7)
		Game.day = start_day
		Game.endless = start_day > int(Data.season.days)   # --day=33 drops the autotest straight into November
		for fid in start_favors:
			Game.take_favor(fid)  # --favors=a,b tries out favors from day one
		Engine.time_scale = 10.0
		_show("intro" if OS.get_cmdline_user_args().has("--intro") else Game.morning_phase())
	else:
		_show("title")


func _show(phase: String) -> void:
	if current:
		current.queue_free()
	var script: GDScript = load(PHASES[phase])
	current = script.new()
	current.set_meta("autotest", autotest)
	if current is Control:
		current.theme = UI.theme()  # themes don't pass through the plain Node above the phases
	add_child(current)
	pause_menu.phase = phase
	Audio.phase(phase)
	if shots != "" and not shot_taken.has(phase):
		shot_taken[phase] = true
		var delay := shot_delay if shot_delay > 0.0 else (1.2 if phase in ["expedition", "night"] else 0.3)
		get_tree().create_timer(delay, true, false, false).timeout.connect(_shot.bind(phase, current.get_instance_id()))
	if autotest:
		print("AUTOTEST phase=%s day=%d power=%.1f roster=%d frames=%d ms=%d" % [phase, Game.day, Game.entity_power, Game.roster.size(), Engine.get_process_frames(), Time.get_ticks_msec()])


func _shot(phase: String, owner_id: int) -> void:
	if current == null or current.get_instance_id() != owner_id:
		return  # phase already changed; skip a mislabeled shot
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(shots)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, phase])
	if phase == "title" and not autotest:
		get_tree().quit()  # --shots without --autotest only captures the title screen
