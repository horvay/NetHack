extends Scenario
## Preserve the keyboard's counted commands, including edits and number
## pad mode, when the user reaches for a mouse or gamepad partway through.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Kit-Val-Hum-Fem-Law", "1001")
	await press(KEY_ESCAPE)
	await _settle()
	var start := game.state.status.turn()
	var bar := game.hud.action_bar
	await type_text("23")
	await _settle()
	if not expect(_counting(23), "the banner shows the pending keyboard count"):
		await screenshot("pending")
		return
	expect(not bar.quick.buttons[0].has_node("Shortcut"), "a pending count hides quick item keys")
	await screenshot("repeat-23")
	await press(KEY_BACKSPACE)
	await _settle()
	expect(_counting(2), "Backspace leaves two")
	var since := events.size()
	await click_control(bar._buttons.inventory)
	await click_control(bar._buttons.wait)
	await click_control(bar.quick.buttons[0])
	await press(KEY_F3)
	await press(KEY_F8)
	await click_control(game.hud.hero_card)
	await click_cell(game.state.map.hero + Vector2i.LEFT)
	for button in [JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START, JOY_BUTTON_A, JOY_BUTTON_DPAD_LEFT]:
		await _pad(button)
	await _settle()
	if not expect(_counting(2) and events_named("bridge_command", since).is_empty() and game.state.status.turn() == start, "unrelated buttons never complete a count"):
		return
	expect(game.dialogs.banner_chips.get_child(-1).text == "Cancel  B", "the count shows how to cancel with a controller")
	expect(not game.hud.inspector.visible, "no movement preview while entering a count")
	expect(not bar.quick.buttons[2].has_node("QuickGroup"), "no LT badge until the count is cleared")
	await screenshot("devices-switched")
	mark()
	await _pad(JOY_BUTTON_B)
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(game.input_router.manual_count == -1 and game.input_router.can_use_map_actions() and not game.dialogs.banner.visible and game.state.status.turn() == start, "B cancels without a turn")
	expect(bar.quick.buttons[2].has_node("QuickGroup"), "LT returns after B cancels a count")
	await type_text("2")
	await _settle()
	mark()
	await click_control(game.dialogs.banner_chips.get_child(0))
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(game.state.status.turn() == start + 2 and game.input_router.manual_count == -1, "clicking Search after typing 2 searches twice")
	await press(KEY_F8)
	await _settle()
	if not expect(game.dialogs.active is CommandPalette, "F8 opens the same list as Commands"):
		return
	await screenshot("commands-key")
	await press(KEY_ESCAPE)
	await _settle()
	await type_text("o")
	await _settle()
	for button in [JOY_BUTTON_START, JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_RIGHT_STICK]:
		await _pad(button)
	expect(game.state.request.get("kind") == "direction" and not game.dialogs.owns_input(), "pad menus do not replace a direction question")
	expect(game.dialogs.banner_label.text.contains("D-pad") and game.dialogs.banner_chips.get_child(-1).text == "Cancel  B", "the direction prompt follows the device too")
	await screenshot("keep-direction")
	mark()
	await _pad(JOY_BUTTON_B)
	await wait_for_command_prompt(4.0)
	session.stop_game()
	await wait_for_game_end(10.0)
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	app.settings.number_pad = true
	await start_game("Num-Val-Hum-Fem-Law", "1001")
	await press(KEY_ESCAPE)
	await _settle()
	await type_text("n")
	await _settle()
	expect(_counting(0), "n starts a number pad count")
	await type_text("12")
	await _settle()
	if not expect(_counting(12), "n12 is twelve"):
		await screenshot("pad-count")
		return
	await screenshot("number-pad-12")
	mark()
	await click_control(game.dialogs.banner_chips.get_child(-1))
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(game.input_router.manual_count < 0 and not game.dialogs.banner.visible, "the mouse can cancel the prefix")
	var from := game.state.map.hero
	mark()
	await type_text("4")
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(game.state.map.hero == from + Vector2i.LEFT and not game.dialogs.banner.visible and game.input_router.manual_count < 0, "digits are movement again")
	await screenshot("pad-step")


func _counting(n: int) -> bool:
	return game.input_router.manual_count == n and game.dialogs.banner.visible and not game.dialogs.owns_input() and not game.hud.action_bar._rail.visible


func _pad(index: JoyButton) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = pressed
		Input.parse_input_event(event)
		await get_tree().process_frame


func _settle() -> void:
	await get_tree().create_timer(0.38).timeout
