extends Scenario
## The boot on the main dock offers a single straight run. The original
## longer movement mode is still accessible in the Walk menu.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.show_key_hints = false
	app.apply_ui_scale()
	for device in ["mouse", "numpad", "arrow", "controller"]:
		if device != "mouse":
			session.stop_game()
			await wait_for_game_end()
			if app.has_node("EndScreen"):
				app.get_node("EndScreen").queue_free()
		await _reach_fork(device)


func _reach_fork(device: String) -> void:
	var pad := device == "numpad"
	app.settings.number_pad = pad
	await start_fixture("Liv-Val-Hum-Fem-Law", "map/passage-fork")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var bar := game.hud.action_bar
	var origin := state.map.hero
	mark()
	await click_cell(origin + Vector2i(4, 0))
	await wait_for_command_prompt()
	await settle_camera()
	var before := state.status.turn()
	var since := events.size()
	var marker := state.wayfinding.passage_ahead(Vector2i.RIGHT)
	var edge := game.world.screen_of_cell(marker).x + game.world.camera.zoom.x * 0.5 * WorldView.TILE
	expect(marker != Wayfinding.NONE and edge <= get_viewport().get_visible_rect().end.x, "the whole footprint fits at the right edge")
	var rect := bar.run_button.get_global_rect()
	var floor_tile := state.map.hero + Vector2i.RIGHT
	expect(state.number_pad == pad and get_viewport().get_visible_rect().encloses(bar._dock.get_global_rect()), "the dock fits at maximum scale")
	await click_control(bar.run_button)
	await hover_cell(floor_tile)
	await get_tree().create_timer(0.25).timeout
	expect(game.input_router.move_mode == "rush" and "forks" in game.hud.inspector._hint.text and bar.run_button.text == "Cancel", "a direction previews the straight run")
	expect(rect.is_equal_approx(bar.run_button.get_global_rect()), "arming the run does not move the buttons")
	for action in bar._context_box.get_children():
		if action.get_meta("action_id", "") == "follow":
			expect(not action.is_visible_in_tree(), "choosing a direction hides the separate travel command")
	var mapped := state.wayfinding.run_corridor(Vector2i.RIGHT)
	expect(mapped.size() == 10 and mapped[-1] == marker, "the preview ends on the known footprint")
	expect("10 tiles mapped" in game.hud.inspector._intent.text, "the distance describes mapped ground")
	for i in range(1, 1 + mapped.size()):
		var along := game.world.screen_of_cell(state.map.hero + i * Vector2i.RIGHT)
		expect(not game.hud.inspector.get_global_rect().has_point(along), "the preview does not cover the corridor")
	await screenshot(device + "-aim")
	if pad:
		await press(KEY_ESCAPE)
	else:
		await click_control(bar.run_button)
	expect(state.status.turn() == before and game.input_router.move_mode == "walk", "cancel costs nothing")
	for action in bar._context_box.get_children():
		if action.get_meta("action_id", "") == "follow":
			expect(action.is_visible_in_tree(), "cancel restores the passage shortcut")
	await click_control(bar.run_button)
	await click_cell(floor_tile, MOUSE_BUTTON_RIGHT)
	expect(game.input_router.move_mode == "walk" and not game.dialogs.owns_input(), "right-click cancels without opening another menu")
	await click_control(bar.run_button)
	mark()
	match device:
		"arrow": await press(KEY_RIGHT)
		"numpad": await press(KEY_KP_6)
		"controller": await press_pad(JOY_BUTTON_DPAD_RIGHT)
		_: await click_cell(floor_tile)
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "bridge_command_prompt" and int(e.get("turn", 0)) > before, "the prompt after running to the fork")
	await settle_camera()
	await screenshot(device + "-stop")
	var delta := state.map.hero - origin
	expect(delta.y == 0 and delta.x in [8, 9] and state.map.is_explored(origin + Vector2i(9, 1)), "the side passage comes into view before we pass it")
	expect(state.wayfinding.run_corridor(Vector2i.RIGHT).size() < 2, "the newly visible fork shortens the preview")
	expect(not game.world._run_preview, "the run markers clear on arrival")
	expect(commands_run("g".unicode_at(0), since).size() == 1 and state.is_waiting_for_command(), "only one rush reached the game")
	expect(game.input_router.move_mode == "walk" and bar.run_button.text == "Run", "the next click walks")
	var at := state.map.hero
	mark()
	await click_cell(at + Vector2i.LEFT)
	await wait_for_command_prompt()
	expect(state.map.hero == at + Vector2i.LEFT, "back up exactly one step")
