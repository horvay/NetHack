extends Scenario
## From the rightmost gender, Down and Right should pick an alignment.
## Losing the character by jumping to Back is especially costly on a pad.


func run() -> void:
	get_window().size = Vector2i(1440, 810)
	app.show_title()
	await get_tree().create_timer(0.35).timeout
	await press_pad(JOY_BUTTON_A, 0.4)
	var creation := app.title as CharacterCreation
	if not expect(creation != null, "the default action opens the chooser"):
		return
	for button in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_A, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_A]:
		await press_pad(button, 0.21)
	await screenshot("monk")
	if not expect(creation.selection.role == "Mon" and creation._choices.gender.Fem.has_focus(), "female Monk selected"):
		return
	var hero_name: String = creation.name_field.text
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	await screenshot("alignment")
	if not expect(creation._choices.align.Cha.has_focus(), "Right stays on the last legal alignment"):
		return
	await press_pad(JOY_BUTTON_A)
	expect(app.title == creation and creation.selection.align == "Cha", "A commits this alignment")
	mark()
	await press_pad(JOY_BUTTON_START, 0.4)
	game = app.game
	if not expect(is_instance_valid(game), "Start begins the chosen character"):
		return
	await wait_for_command_prompt()
	expect(game.state.character.role == "Mon" and game.state.character.gender == "Fem", "the chosen role and gender reach the engine")
	expect(hero_name in game.state.status.title(), "the chosen name remains intact")
	await screenshot("arrival")
