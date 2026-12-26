extends Scenario
## Sigrun rested until her leg felt better, yet the bear trap still
## held her. The map, hero menu and dock all need the escape action.


func run() -> void:
	get_window().size = Vector2i(1440, 810)
	app.settings.show_key_hints = false
	await start_fixture("Sigrun-Ran-Elf-Fem-Cha", "trap/caught")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var origin := state.map.hero
	var trap := origin + Vector2i.RIGHT
	expect(not state.can_struggle and _action("struggle") == null, "the nearby trap offers no escape")
	await click_cell(trap)
	var step := _option("step")
	await screenshot("approach")
	if not expect(step != null, "the player may risk the bear trap"):
		note(str([state.request, state.wayfinding.traps]))
		return
	await click_control(step)
	await _settle()
	var question := game.dialogs.active as QuestionDialog
	await screenshot("danger")
	if not expect(question != null, "NetHack asks for a deliberate step"):
		return
	mark()
	await type_text("y")
	await wait_for_command_prompt()
	await settle_camera()
	await hover_cell(origin)
	await screenshot("caught")
	if not expect(state.map.hero == trap and state.can_struggle and _action("struggle") != null, "the player really is caught"):
		note(str([state.messages.recent(5), state.map.hero, trap, state.request]))
		return
	expect("Struggle" in game.hud.inspector._intent.text, "the floor shows the actual result of trying to move")
	expect(_action("pickup") != null and "1 turn" in _action("struggle").text, "show the cost and keep the ration available")
	var stale := CellActions.struggle(state)
	var turn := state.status.turn()
	await click_cell(trap, MOUSE_BUTTON_RIGHT)
	await screenshot("my-tile")
	var button := _option("struggle")
	if not expect(button != null and button == game.dialogs.active._buttons[0], "Struggle is first, ahead of picking up the food"):
		return
	mark()
	await click_control(button)
	await wait_for_command_prompt()
	await _settle()
	await screenshot("still-caught")
	if not expect(state.status.turn() == turn + 1 and state.can_struggle and state.map.hero == trap, "the first attempt costs one turn and leaves another choice"):
		return
	var last := Vector2.ZERO
	for attempt in 12:
		button = _action("struggle")
		if not expect(button != null, "the action stays available until free"):
			return
		last = button.get_global_rect().get_center()
		turn = state.status.turn()
		mark()
		await click_at(last)
		await wait_for_command_prompt()
		await _settle()
		expect(state.status.turn() == turn + 1 and state.map.hero == trap, "one struggle per press")
		if not state.can_struggle:
			break
	await screenshot("free")
	if not expect(not state.can_struggle and _action("struggle") == null, "the native release ends the offer"):
		return
	turn = state.status.turn()
	game.input_router.run_cell_action(trap, stale)
	await click_at(last)
	await _settle()
	expect(state.status.turn() == turn and state.map.hero == trap and not state.map.pile(trap).is_empty(), "a repeated click cannot walk or pick up after release")
	mark()
	await click_cell(origin)
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == origin, "ordinary movement resumes")
	await screenshot("walk-away")
	await _other_trap(Vector2i.LEFT, "web")
	await _other_trap(Vector2i.DOWN, "pit")


func _other_trap(direction: Vector2i, label: String) -> void:
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	app.settings.number_pad = true
	app.settings.show_key_hints = true
	await start_fixture("Sigrun-Ran-Elf-Fem-Cha", "trap/caught")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var target := state.map.hero + direction
	await click_cell(target)
	var step := _option("step")
	if not expect(step != null, "a step onto the " + label):
		return
	await click_control(step)
	await _settle()
	if not expect(game.dialogs.active is QuestionDialog, "native warning at the " + label):
		return
	mark()
	await type_text("y")
	await wait_for_command_prompt()
	await _settle()
	await screenshot(label + "-caught")
	if not expect(state.number_pad and state.can_struggle and state.map.hero == target and _action("struggle") != null, "the " + label + " caught the hero"):
		note(str(state.messages.recent(5)))
		return
	for i in 16:
		var turn := state.status.turn()
		mark()
		if label == "pit" and i == 0:
			# Try the same direction with the native number pad first.
			await type_text(state.direction_key(Vector2i.RIGHT))
		else:
			await press_pad(JOY_BUTTON_A, 0.27)
		await wait_for_command_prompt()
		expect(state.status.turn() == turn + 1 and state.map.hero == target, "one turn in the " + label)
		if not state.can_struggle:
			break
		if i == 0:
			await screenshot(label + "-again")
	await screenshot(label + "-free")
	expect(not state.can_struggle and _action("struggle") == null, label + " releases the hero on the same square")


func _option(id: String) -> Button:
	var menu := game.dialogs.active as ContextMenu
	if menu:
		for button in menu._buttons:
			if button.get_meta("action", "") == id:
				return button
	return null


func _action(id: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == id:
			return button
	return null


func _settle() -> void:
	await get_tree().create_timer(0.33).timeout
