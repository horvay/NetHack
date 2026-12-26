extends Scenario
## No mouse or keyboard from the title screen to the first turn. Verify
## back navigation even in a card that has no special escape handling.


func run() -> void:
	app.show_title()
	await _settle()
	if not expect(app.title is TitleScreen and app.title._primary.has_focus(), "primary action has focus"):
		return
	var front := app.title as TitleScreen
	var settings := front._links.get_child(0) as Button
	var guide := front._links.get_child(1) as Button
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	if not guide.has_focus():
		await press_pad(JOY_BUTTON_DPAD_RIGHT if settings.has_focus() else JOY_BUTTON_DPAD_LEFT)
	if not expect(guide.has_focus(), "the Field guide is reachable from New adventure"):
		await screenshot("links")
		return
	await press_pad(JOY_BUTTON_A)
	var active := get_viewport().gui_get_focus_owner()
	if not expect(active != null and front.root.get_child(-1) is HelpScreen and front.root.get_child(-1).is_ancestor_of(active), "focus moved into the guide"):
		await screenshot("guide")
		return
	await press_pad(JOY_BUTTON_B)
	if not expect(guide.has_focus(), "B returns to the Field guide button"):
		await screenshot("lost-focus")
		return
	await screenshot("guide-return")
	await press_pad(JOY_BUTTON_DPAD_LEFT)
	if not expect(settings.has_focus(), "the very next D-pad press moves to Settings"):
		return
	await press_pad(JOY_BUTTON_A)
	await press_pad(JOY_BUTTON_B)
	if not expect(settings.has_focus(), "B returns to the Settings button"):
		await screenshot("settings-return")
		return
	await press_pad(JOY_BUTTON_DPAD_UP)
	await press_pad(JOY_BUTTON_DPAD_UP)
	if not expect(front._primary.has_focus(), "back at New adventure without a mouse"):
		return
	await press_pad(JOY_BUTTON_A, 0.41)
	var creation := app.title as CharacterCreation
	if not expect(creation != null and creation._role_buttons.Val.has_focus(), "the cursor starts on the recommended role"):
		return
	expect(creation._start_key.visible and creation._start_key.text == "Start" and creation.back.text.ends_with(" B"), "starting or going back has a controller hint")
	await screenshot("hero-chooser")
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	expect(creation._role_buttons.Sam.has_focus() and creation.selection.role == "Val", "Right browses to Samurai without committing")
	await screenshot("role-focus")
	await press_pad(JOY_BUTTON_A)
	expect(creation.selection.role == "Sam" and creation._role_buttons.Sam.has_focus(), "A selects Samurai without starting a run")
	await screenshot("samurai")
	await press_pad(JOY_BUTTON_B, 0.41)
	if not expect(app.title is TitleScreen and app.title._primary.has_focus(), "B goes back safely"):
		return
	await press_pad(JOY_BUTTON_A, 0.41)
	mark()
	await press_pad(JOY_BUTTON_START, 0.41)
	game = app.game
	if not expect(is_instance_valid(game), "Start begins the adventure directly from the grid"):
		return
	await wait_for_command_prompt()
	await _settle()
	if not expect(game.dialogs.active is RecordScreen, "the introduction opens"):
		return
	expect(game.dialogs.active.footer.get_child(-1).text.ends_with(" A"), "first prompt already shows controller input")
	await screenshot("introduction")
	await press_pad(JOY_BUTTON_A, 0.41)
	var since := events.size()
	var turn := game.state.status.turn()
	await press_pad(JOY_BUTTON_BACK, 0.41)
	expect(game.world.away_from_hero(), "Back opens the map")
	expect(game.hud.minimap._title.text.begins_with("B "), "the map shows how to return to the hero")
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
