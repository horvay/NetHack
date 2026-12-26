extends Scenario
## A mouse player should be able to try the word shown in Survival,
## back out, and read what NetHack actually wrote.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Isolde-Val-Hum-Fem-Law", "map/door-orientations")
	await press(KEY_ESCAPE)
	mark()
	await click_cell(game.state.map.hero + Vector2i.LEFT)
	await wait_for_command_prompt()
	await settle_camera()
	var turn := game.state.status.turn()
	expect(not LineDialog._can_inscribe("What do you want to add to the writing in the dust here?"), "adding to text does not offer the word")
	expect(not LineDialog._can_inscribe("What do you want to engrave on the grave here?"), "a headstone is not a floor")
	if not await _choose_word(true):
		return
	if not await _click_choice("Cancel"):
		return
	await wait_for_command_prompt()
	expect(game.state.status.turn() == turn, "trying the suggestion and cancelling cost no turns")
	if not await _choose_word(false):
		return
	expect(game.state.status.turn() == turn, "only OK can submit")
	mark()
	if not await _click_choice("OK"):
		return
	await wait_for_command_prompt()
	expect(events_named("bridge_line_answer").any(func(e: Dictionary) -> bool: return e.get("value") == "Elbereth"), "the engine received the chosen spelling")
	expect(game.state.status.turn() > turn, "NetHack spent time writing")
	await click_cell(game.state.map.hero, MOUSE_BUTTON_RIGHT)
	mark()
	if not await _click_choice("Look here"):
		await screenshot("after-writing")
		return
	await wait_for_command_prompt()
	# Writing with a finger can smudge a character, including in this seed.
	expect(game.state.messages.entries.any(func(entry: Dictionary) -> bool: return str(entry.text).begins_with("You read: ")), "NetHack read back the actual inscription")
	await screenshot("read-back")


func _choose_word(capture: bool) -> bool:
	mark()
	await click_cell(game.state.map.hero, MOUSE_BUTTON_RIGHT)
	if capture:
		await screenshot("floor")
	if not await _click_choice("Engrave"):
		return false
	if capture:
		await screenshot("fingertip")
	if not await _click_choice("bare hands"):
		return false
	var line := game.dialogs.active as LineDialog
	if not expect(line != null and line.field.text == "", "the field starts blank"):
		return false
	if capture:
		await screenshot("suggestion")
	if not await _click_choice("Elbereth"):
		return false
	if capture:
		await screenshot("ready")
	return expect(game.dialogs.active == line and line.field.text == "Elbereth", "the word stays editable")


func _click_choice(label: String) -> bool:
	await get_tree().create_timer(0.25).timeout
	if game.dialogs.active:
		for node in game.dialogs.active.find_children("*", "Button", true, false):
			var button := node as Button
			var caption := (button as ItemRow)._name.text if button is ItemRow else button.text
			if label.to_lower() in caption.to_lower() and button.is_visible_in_tree():
				await click_control(button)
				await get_tree().create_timer(0.25).timeout
				return true
	fail("Missing choice %s" % label)
	return false
