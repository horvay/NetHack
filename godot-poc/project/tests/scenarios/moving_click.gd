extends Scenario
## A click in a corridor can land on a wall when the camera catches
## up. A repeated click should not become an unrequested search.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.reduced_motion = true
	await start_fixture("Liv-Val-Hum-Fem-Law", "map/walled-room")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var world := game.world
	var start := state.map.hero
	var floor_cell := start + 2 * Vector2i.RIGHT
	var wall := floor_cell + Vector2i.RIGHT
	# Pan one square. Real movement recenters this room under the pointer.
	var from := world.screen_of_cell(start)
	var shift := world.screen_of_cell(wall) - world.screen_of_cell(floor_cell)
	await drag_between(from, from + shift)
	await settle_camera()
	var point := world.screen_of_cell(floor_cell)
	await hover_cell(floor_cell)
	await screenshot("walk")
	mark()
	await click_at(point)
	await wait_for_command_prompt()
	await settle_camera()
	note("hero %s, pointer now on %s, wanted %s" % [state.map.hero, world.cell_at_screen(point), wall])
	if not expect(state.map.hero == floor_cell and world.cell_at_screen(point) == wall, "the same point now lands on the wall"):
		await screenshot("camera")
		return
	var before := state.status.turn()
	var since := events.size()
	await click_at(point)
	await click_at(point)
	await get_tree().create_timer(0.15).timeout
	expect(state.status.turn() == before and commands_run(115, since).is_empty() and not state.wayfinding.searched.has(wall), "two quick clicks after the walk cannot spend a turn searching")
	expect("Search" in game.hud.inspector._intent.text, "the changed action is previewed")
	await screenshot("wall-under-pointer")
	# Aim afresh. Two separate searches remain valid even in quick succession.
	await hover_cell(floor_cell)
	for i in 2:
		mark()
		await click_cell(wall)
		await wait_for_command_prompt()
	expect(state.status.turn() == before + 2 and state.wayfinding.searched.get(wall) == 2, "deliberate clicks can search the same wall repeatedly")
	await screenshot("two-searches")
