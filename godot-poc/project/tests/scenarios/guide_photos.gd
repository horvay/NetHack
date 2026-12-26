extends Scenario
## Reproduce the Field Guide examples. Each crop is a region of a live game
## frame, with a known starting map and NetHack's own search and door rolls.
## The test never overwrites art in the project.


func run() -> void:
	get_window().size = Vector2i(1920, 1080)
	app.settings.reduced_motion = true
	await start_fixture("Lark-Val-Hum-Fem-Law", "map/hidden-exit")
	await press(KEY_ESCAPE)
	game.world.set_zoom_index(WorldView.ZOOMS.size() - 1)
	var hero := game.state.map.hero
	var wall := hero + Vector2i(7, 0)
	for i in 6:
		await _move(KEY_RIGHT)
	if not expect(game.state.map.hero == wall + Vector2i.LEFT, "walked to the east wall"):
		return
	expect(Terrain.classify(game.state.map.cell(wall)).kind == Terrain.Kind.WALL, "the wall is unremarkable")
	var center := Vector2(wall) + Vector2(-0.5, 0)
	# The first picture illustrates an inconclusive attempt, including
	# the same gold mark the player will see beside a searched wall.
	await _move(KEY_S, 115)
	if not expect(game.state.wayfinding.searched.get(wall, 0) == 1 and game.state.wayfinding.stalled, "the first search marks the wall"):
		return
	await _photo("wall", center)
	for i in 20:
		await _move(KEY_S, 115)
		if Terrain.classify(game.state.map.cell(wall)).kind == Terrain.Kind.DOOR_CLOSED:
			break
	if not expect(Terrain.classify(game.state.map.cell(wall)).kind == Terrain.Kind.DOOR_CLOSED, "search uncovered a door"):
		return
	await _photo("discovery", center)
	mark()
	await click_cell(wall)
	await wait_for_command_prompt()
	if not expect(Terrain.classify(game.state.map.cell(wall)).kind == Terrain.Kind.DOOR_OPEN, "opened the door"):
		return
	await _photo("doorway", center)
	await _move(KEY_RIGHT)
	await _move(KEY_RIGHT)
	# Show the open arch in both photos, with Lark on opposite sides.
	await _photo("crossing", center + Vector2(1, 0))
	expect(game.state.wayfinding.has_descent(), "the stairway is known")
	await _photo("stairs", center + Vector2(2, 0))


func _move(key: Key, code := 0) -> void:
	mark()
	await press(key, code)
	await wait_for_command_prompt()


func _photo(label: String, center: Vector2) -> void:
	await settle_camera()
	var frame := await screenshot(label, 0.68)
	if frame == "":
		return
	var image := Image.load_from_file(frame)
	var world := game.world
	var at := _window_point(world.get_canvas_transform() * ((center + Vector2(0.5, 0.5)) * WorldView.TILE))
	var tile := _window_point(world.screen_of_cell(Vector2i.ONE)).x - _window_point(world.screen_of_cell(Vector2i.ZERO)).x
	# Keep strokes on the walls immediately above and below out of frame.
	var span := (Vector2(2.25, 1.6875) * tile).round()
	var area := Rect2i(Vector2i((at - span / 2).round()), Vector2i(span))
	if not expect(Rect2i(Vector2i.ZERO, image.get_size()).encloses(area), "crop fits the frame"):
		return
	var out := output_dir.path_join(label + ".png")
	expect(image.get_region(area).save_png(out) == OK, "saved the example")
	note("screenshot " + out)
