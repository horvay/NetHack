extends Scenario
## Immobile molds and slow lichens can obscure the picture in an otherwise
## sealed room. Both still block their squares and suppress running.


func room() -> String:
	return "map/mold-room"


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.show_key_hints = false
	app.apply_ui_scale()
	await start_fixture("Liv-Val-Hum-Fem-Law", room())
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var ways := state.wayfinding
	var mold := start + Vector2i(4, 2)
	var tip := game.hud.exploration_tip
	var turn := state.status.turn()
	expect(ways.threatened and not ways.search_blocked and ways.path_to(mold).is_empty(), "the creature blocks its square but allows the search picture")
	await screenshot("no-doors")
	for i in 3:
		mark()
		await click_control(game.hud.action_bar._buttons.search)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.32).timeout
		if i == 0:
			await screenshot("first-try")
			expect(ways.stalled and tip.visible and tip._active == "secrets", "a deliberate miss shows the picture")
			expect(not ways.has_descent() and ways.doors.is_empty(), "no hidden feature was exposed")
	expect("Marks count tries" in tip._hint.text, "the tally does not rule out a hidden door")
	await screenshot("new-wall")
	var repeat := CellActions.neighbour_actions(state).any(func(a: Dictionary) -> bool: return a.id == "search-many")
	expect(repeat == (room() == "map/mold-room"), "a mobile enemy prevents counted searches")
	var bar := game.hud.action_bar
	var found := false
	for button in bar._context_box.get_children():
		if button.get_meta("action_id", "") == "next-wall" and button.is_visible_in_tree():
			found = button.has_theme_color_override("font_color") and get_viewport().get_visible_rect().encloses(button.get_global_rect())
	expect(found and "Try a new wall" in game.hud.feed._lines[-1].text, "a fresh section is offered within three tries")
	expect(state.status.turn() == turn + 3 and state.map.hero == start, "only the chosen attempts happened")
	if tip.visible:
		await click_control(tip.dismiss)
	mark()
	await click_cell(mold + Vector2i.LEFT)
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == mold + Vector2i.LEFT and ways.search_blocked and not ways.can_search_many(), "no counted search beside an enemy")
	expect("Try a new wall" not in game.hud.feed._lines[-1].text, "the old location no longer gives advice")
	await screenshot("nearby-threat")
