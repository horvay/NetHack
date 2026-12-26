extends Scenario
## The role, race and alignment rows keep disabled choices visible.
## A controller must only land on options the player can select.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.show_title()
	await get_tree().create_timer(0.32).timeout
	await press_pad(JOY_BUTTON_A, 0.4)
	var creation := app.title as CharacterCreation
	if not expect(creation != null, "open the hero chooser"):
		return
	for button in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_A]:
		await press_pad(button, 0.2)
	if not expect(creation.selection.role == "Ran", "A selects the Ranger"):
		await screenshot("wrong-role")
		return
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	var focus := get_viewport().gui_get_focus_owner() as Button
	if not expect(focus != null and not focus.disabled and not creation._role_buttons.values().has(focus), "Right lands on an available option"):
		await screenshot("disabled")
		return
	await screenshot("enabled")
	for i in 3:
		if _race(creation) != "":
			break
		await press_pad(JOY_BUTTON_DPAD_UP, 0.24)
	if not expect(_race(creation) != "", "the race row is reachable"):
		await screenshot("race-row")
		return
	for race in ["Elf", "Gno"]:
		var allowed := CharacterOptions.races_for("Ran")
		for i in 4:
			var at := _race(creation)
			if at == race:
				break
			if not expect(allowed.has(at), "the focus stays on a playable race"):
				await screenshot("wrong-race")
				return
			await press_pad(JOY_BUTTON_DPAD_RIGHT if allowed.find(at) < allowed.find(race) else JOY_BUTTON_DPAD_LEFT, 0.24)
		await press_pad(JOY_BUTTON_A)
		expect(creation.selection.race == race, "choose %s with the D-pad" % race)
		expect(creation._gear_names[0].text.to_lower().contains("crossbow" if race == "Gno" else "bow"), "ranged weapon matches the chosen race")
		await screenshot(race.to_lower())
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	expect(creation._choices.align.Neu.has_focus(), "the only playable alignment gets focus")
	await screenshot("neutral")


func _race(creation: CharacterCreation) -> String:
	for race in creation._choices.race:
		if creation._choices.race[race].has_focus():
			return race
	return ""
