extends Scenario
## A first-time player ran into two unknown boulders. The two mouse
## run choices should leave an ordinary hero a chance to decide to push.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	for mode in ["straight", "long", "numpad"]:
		if mode != "straight":
			session.stop_game()
			await wait_for_game_end()
			if app.has_node("EndScreen"):
				app.get_node("EndScreen").queue_free()
		await _approach(mode)


func _approach(mode: String) -> void:
	var long_run := mode == "long"
	app.settings.number_pad = mode == "numpad"
	await start_fixture("Sig-Val-Hum-Fem-Law", "ground/boulder")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var bar := game.hud.action_bar
	var rock := state.map.hero + 3 * Vector2i.RIGHT
	if long_run:
		await click_control(bar.mode_button)
		await click_control(game.dialogs.active.buttons.run)
	else:
		await click_control(bar.run_button)
	await hover_cell(rock)
	expect("boulder" in game.hud.inspector._hint.text, "the click will stop before the rock")
	await screenshot(mode)
	var since := events.size()
	mark()
	await click_cell(rock)
	await wait_for_command_prompt()
	await settle_camera()
	var done := state.map.hero
	note("hero %s, rock %s, turn %d" % [done, rock, state.status.turn()])
	await screenshot(mode + "-stop")
	var code := "G" if long_run else "g"
	if mode != "numpad":
		expect(commands_run(code.unicode_at(0), since).size() == 1, "the native run stops at obstacles")
	else:
		expect(state.number_pad and commands_run(code.unicode_at(0), since).is_empty(), "keypad travel uses a destination instead of ambiguous digits")
	expect(CellActions.is_boulder(state.map.cell(rock)) and done == rock - Vector2i.RIGHT and not is_instance_valid(game.feedback._push_label), "running did not move the boulder")
	expect(game.input_router.move_mode == "walk", "a deliberate push remains a separate action")
	if done == rock - Vector2i.RIGHT:
		var turn := state.status.turn()
		await click_control(bar.run_button)
		await click_cell(rock)
		await get_tree().create_timer(0.3).timeout
		expect(game.dialogs.active is ContextMenu and state.status.turn() == turn, "a run aimed directly at the adjacent boulder opens choices")
		if long_run:
			await screenshot("push-choice")
		await press(KEY_ESCAPE)
