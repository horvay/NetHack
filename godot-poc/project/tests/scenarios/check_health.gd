extends Scenario
## Listen to an enemy and a pet with an actual stethoscope. No enemy
## health is read before NetHack reports it.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Lark-Hea-Hum-Fem-Neu", "monster/listen")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var origin := state.map.hero
	var distant := origin + Vector2i(2, 0)
	expect(not str(state.map.cell(distant).get("actorId", "")).is_empty() and CellActions.health_check(state, distant).is_empty(), "no examination at a distance")
	var index := 0
	for step in [Vector2i.RIGHT, Vector2i.LEFT]:
		var target: Vector2i = origin + step
		var turn := state.status.turn()
		var name := "newt" if index == 0 else "kitten"
		var check := CellActions.health_check(state, target)
		if not expect(not check.is_empty(), "a stethoscope can check a visible neighbor"):
			note(str(state.inventory.map(func(item: Dictionary) -> String: return ItemText.card_name(item))))
			await screenshot("missing-tool")
			return
		var stale := check.duplicate()
		stale.actor = "gone"
		game.input_router.run_cell_action(target, stale)
		var since := events.size()
		await click_cell(target, MOUSE_BUTTON_RIGHT)
		await screenshot("listen-" + name)
		var menu := game.dialogs.active as ContextMenu
		if not expect(menu != null and state.status.turn() == turn, "the stale action does not apply a tool"):
			return
		var options := menu._buttons.filter(func(b: Button) -> bool: return b.get_meta("action") == "check-health")
		if not expect(options.size() == 1 and "Stethoscope" in options[0].text, "the choice identifies the tool"):
			return
		mark()
		await click_control(options[0])
		await wait_for_command_prompt()
		await screenshot("reading-" + name)
		var readings := events_named("shim_raw_print", since).filter(func(e: Dictionary) -> bool: return "Status of " in str(e.text) and " HP " in str(e.text))
		expect(readings.size() == 1 and name in str(readings[0].text).to_lower(), "NetHack reports the selected creature's health")
		expect(state.map.hero == origin and state.status.turn() == turn + index, "the first use is free and the repeat costs one turn")
		index += 1
