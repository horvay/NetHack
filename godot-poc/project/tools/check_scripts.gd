extends SceneTree
## Checks every GDScript in a fresh Godot process and reports errors.
## godot --headless --path project -s res://tools/check_scripts.gd

func _initialize() -> void:
	var failed := 0
	# The runner starts a new process after import. Share dependencies
	# within this pass and keep them alive until all callers are checked.
	var scripts: Array[GDScript] = []
	for path in _scripts("res://"):
		var script := ResourceLoader.load(path, "GDScript") as GDScript
		scripts.append(script)
		if script == null or not script.can_instantiate():
			print("BROKEN ", path)
			failed += 1
	# The engine extension must load, or every scenario just times out.
	if not ClassDB.class_exists("NetHackCore"):
		print("BROKEN extension: NetHackCore did not load (see the errors above)")
		failed += 1
	print("checked %d scripts, %d broken" % [scripts.size(), failed])
	quit(1 if failed > 0 else 0)


func _scripts(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return found
	for file in dir.get_files():
		if file.ends_with(".gd"):
			found.append(dir_path.path_join(file))
	for sub in dir.get_directories():
		if not sub.begins_with("."):
			found.append_array(_scripts(dir_path.path_join(sub)))
	return found
