extends SceneTree
## Compiles every script with autoloads present: godot --headless -s tests/load_scripts.gd

func _process(_delta: float) -> bool:
	var bad := 0
	for path in ["res://scripts/main.gd", "res://scripts/ui.gd", "res://scripts/phases/title.gd",
			"res://scripts/phases/expedition.gd", "res://scripts/phases/build.gd", "res://scripts/phases/night.gd",
			"res://scripts/phases/tally.gd", "res://scripts/phases/ending.gd", "res://scripts/bosses/boss.gd",
			"res://scripts/bosses/black_matt.gd", "res://scripts/bosses/gourd_king.gd", "res://scripts/bosses/rewind.gd",
			"res://scripts/bosses/groundskeeper.gd", "res://scripts/screen_film.gd", "res://scripts/autoload/audio.gd",
			"res://scripts/dialogue.gd", "res://scripts/phases/intro.gd",
			"res://scripts/settings_menu.gd", "res://scripts/pause_menu.gd", "res://scripts/autoload/settings.gd"]:
		var s: GDScript = load(path)
		if s == null or not s.can_instantiate():
			print("FAIL: ", path)
			bad += 1
	print("SCRIPTS %s" % ("OK" if bad == 0 else "%d failed" % bad))
	quit(bad)
	return true
