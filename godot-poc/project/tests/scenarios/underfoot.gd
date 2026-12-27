extends Scenario
## The hero, the water source and a dropped item can share a square.
## Confirm the art and the default response with the real game.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Liv-Val-Hum-Fem-Law", "terrain/sink-current")
	await press(KEY_ESCAPE)
	await settle_camera()
	var action := _button("quaff-sink")
	if not expect(action != null and action.icon != null and _feature("sink"), "water at the hero's feet and a matching button"):
		await screenshot("no-sink")
		return
	var turn := game.state.status.turn()
	await screenshot("sink")
	await click_control(action)
	await get_tree().create_timer(0.36).timeout
	var question := game.dialogs.active as QuestionDialog
	if not expect(question != null and question.default_choice == "n" and question.find_child("SinkRisk", true, false) != null, "one native risk prompt with No focused"):
		await screenshot("no-risk")
		return
	await screenshot("scald")
	await click_control(question._default_button)
	await get_tree().create_timer(0.36).timeout
	expect(game.state.status.turn() == turn and not game.dialogs.owns_input(), "No closes the prompt and costs nothing")
	await press_pad(JOY_BUTTON_B)
	action = _button("quaff-sink")
	expect(action != null and action.text == "Sink options…" and action.get_node("Shortcut").text == "L3", "the controller button leads to a choice")
	await press_pad(JOY_BUTTON_LEFT_STICK)
	expect(game.dialogs.active is ContextMenu and game.state.status.turn() == turn, "the stick cannot drink immediately")
	await screenshot("sink-options")
	await press_pad(JOY_BUTTON_B)
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await start_fixture("Liv-Val-Hum-Fem-Law", "terrain/altar-sacrifice-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	var here := game.state.map.hero
	expect(_feature("altar") and game.state.map.pile(here).size() == 1, "the altar shares the tile with a corpse")
	await hover_cell(here)
	await screenshot("altar-and-corpse")
	var destination := here + Vector2i.RIGHT
	mark()
	await click_cell(destination)
	await wait_for_command_prompt()
	await settle_camera()
	expect(game.state.map.hero == destination and game.world.terrain.underfoot_feature == null, "the marker clears on leaving the square")
	await screenshot("left-altar")


func _feature(id: String) -> bool:
	return game.world.terrain.underfoot_feature == TileResolver.shared().texture(id)


func _button(id: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == id:
			return button
	return null
