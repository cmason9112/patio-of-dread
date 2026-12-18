extends SceneTree
## Compiles every script with autoloads present: godot --headless -s tests/load_scripts.gd

func _process(_delta: float) -> bool:
	var bad := 0
	for path in ["res://scripts/main.gd", "res://scripts/ui.gd", "res://scripts/phases/title.gd",
			"res://scripts/phases/expedition.gd", "res://scripts/phases/build.gd", "res://scripts/phases/night.gd",
			"res://scripts/phases/tally.gd", "res://scripts/phases/ending.gd"]:
		var s: GDScript = load(path)
		if s == null or not s.can_instantiate():
			print("FAIL: ", path)
			bad += 1
	print("SCRIPTS %s" % ("OK" if bad == 0 else "%d failed" % bad))
	quit(bad)
	return true
