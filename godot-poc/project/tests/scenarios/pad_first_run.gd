extends Scenario
## No mouse or keyboard from the title screen to the first turn. Verify
## back navigation even in a card that has no special escape handling.


func run() -> void:
	app.show_title()
	await _settle()
	if not expect(app.title is TitleScreen and app.title._primary.has_focus(), "primary action has focus"):
		return
	await press_pad(JOY_BUTTON_A, 0.41)
	if not expect(app.title is CharacterCreation and app.title.begin.has_focus(), "A opens character creation"):
		return
	await screenshot("hero-chooser")
	await press_pad(JOY_BUTTON_B, 0.41)
	if not expect(app.title is TitleScreen and app.title._primary.has_focus(), "B goes back safely"):
		return
	await press_pad(JOY_BUTTON_A, 0.41)
	mark()
	await press_pad(JOY_BUTTON_A, 0.41)
	game = app.game
	if not expect(is_instance_valid(game), "A starts the recommended hero"):
		return
	await wait_for_command_prompt()
	await _settle()
	if not expect(game.dialogs.active is RecordScreen, "the introduction opens"):
		return
	expect(game.dialogs.active.footer.get_child(-1).text.ends_with(" B"), "first prompt already shows controller input")
	await screenshot("introduction")
	await press_pad(JOY_BUTTON_B, 0.41)
	var since := events.size()
	var turn := game.state.status.turn()
	await press_pad(JOY_BUTTON_BACK, 0.41)
	expect(game.world.away_from_hero(), "Back opens the map")
	await screenshot("overview")
	await press_pad(JOY_BUTTON_B, 0.41)
	expect(not game.world.away_from_hero(), "B restores the hero view")
	await press_pad(JOY_BUTTON_START, 0.41)
	if not expect(game.dialogs.active is GameMenu, "Start opens game menu"):
		return
	var menu := game.dialogs.active as GameMenu
	for i in 3:
		await press_pad(JOY_BUTTON_DPAD_DOWN, 0.41)
		if menu.buttons.history.has_focus():
			break
	if menu.buttons.settings.has_focus():
		await press_pad(JOY_BUTTON_DPAD_LEFT, 0.41)
	await screenshot("history-focus")
	if not expect(menu.buttons.history.has_focus(), "reachable from resume using the D-pad"):
		return
	await press_pad(JOY_BUTTON_A, 0.41)
	if not expect(game.dialogs.active is HistoryPanel, "opened message history"):
		return
	await screenshot("history")
	await press_pad(JOY_BUTTON_B, 0.41)
	expect(not game.dialogs.owns_input(), "B closes the panel")
	expect(game.state.status.turn() == turn and commands_run(0, since).is_empty(), "no commands or wasted turns")


func _settle() -> void:
	await get_tree().create_timer(0.41).timeout
