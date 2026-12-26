extends Scenario
## A player can try a dead end while other routes remain. Keep the
## picture for a floor that actually appears exhausted.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "map/second-end")
	await press(KEY_ESCAPE)
	await settle_camera()
	var ways := game.state.wayfinding
	var start := game.state.map.hero
	var tip := game.hud.exploration_tip
	var point := Vector2.ZERO
	for i in 3:
		var step := _button("follow")
		if step == null:
			break
		point = step.get_global_rect().get_center()
		mark()
		await click_at(point)
		await wait_for_command_prompt()
		await settle_camera()
	note("start %s, after steps %s, doors %s, marker %s" % [start, game.state.map.hero, ways.doors, ways.passages])
	await screenshot("route-ended")
	if not expect(point != Vector2.ZERO and _button("follow") == null, "the step disappears"):
		return
	var since := events.size()
	var stop := game.state.status.turn()
	await click_at(point)
	await get_tree().create_timer(0.32).timeout
	expect(game.hud.action_bar.over_finished_route(point) and events_named("bridge_map_click_accepted", since).is_empty() and game.state.status.turn() == stop, "clicking the vanished button does not start map travel")
	var hero := start + Vector2i(3, 0)
	await hover_cell(hero)
	expect(not game.hud.action_bar.over_finished_route(point), "motion restores ordinary clicks")
	if game.state.map.hero != hero:
		mark()
		await click_cell(hero)
		await wait_for_command_prompt()
		await settle_camera()
	var turn := game.state.status.turn()
	await screenshot("other-route")
	if not expect(ways.at_passage_end() and not ways.doors.is_empty(), "another door is visible behind the passage end"):
		note("visible doors %s, end %s" % [ways.doors, ways.at_passage_end()])
		return
	expect(not ways.can_hint_after_pause() and _button("search-many") == null, "the player has another route")
	mark()
	await click_control(game.hud.action_bar._buttons.search)
	await wait_for_command_prompt()
	await screenshot("try-again")
	var again := _button("search-many")
	if not expect(again != null and "10 turns" in again.text, "counted search follows a deliberate attempt"):
		return
	expect(not ways.stalled and not tip.visible and app.settings.seen_tips.is_empty(), "a local search never spends the first tip")
	mark()
	await click_control(again)
	await wait_for_command_prompt()
	await screenshot("eleven")
	expect(game.hud.minimap._show_other_routes() and "routes" in game.hud.minimap._title.text.to_lower(), "the minimap points back to the known door after ten tries")
	expect(game.state.status.turn() == turn + 11 and ways.searched.get(hero + Vector2i.RIGHT) == 11, "a real ten turns cover the empty square")
	var options := CellActions.neighbour_actions(game.state)
	expect(options.any(func(action: Dictionary) -> bool: return action.id == "search-many" and not action.primary), "another ten tries remain optional")
	mark()
	await click_cell(hero + Vector2i.LEFT)
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("away")
	expect(not game.hud.minimap._show_other_routes(), "the map title returns when the hero leaves")
	expect(game.state.map.hero == hero + Vector2i.LEFT and _button("search-many") == null, "leaving the dead end clears the temporary action")
	expect(not ways.stalled and not tip.visible and app.settings.seen_tips.is_empty(), "other visible routes suppress the picture")


func _button(id: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == id:
			return button
	return null
