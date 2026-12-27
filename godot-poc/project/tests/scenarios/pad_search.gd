extends Scenario
## A first-time controller player opened Commands and moved down three
## rows at every wall. Offer direct shortcuts as well as Y, A.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Aster-Val-Hum-Fem-Law", "map/hidden-exit")
	await press_pad(JOY_BUTTON_B)
	var state := game.state
	var ways := state.wayfinding
	var bar := game.hud.action_bar
	await get_tree().create_timer(ExplorationTip.ARRIVAL_SECONDS + 0.45).timeout
	if not expect(game.hud.exploration_tip.visible and ways.stalled and state.status.turn() == 1, "first quiet pause offers help for free"):
		await screenshot("arrival")
		return
	await screenshot("sealed")
	var ever_searched := false
	for i in 46:
		if not ways.doors.is_empty():
			break
		var id := _highlight()
		if not expect(id in ["search-many", "next-wall"], "the suggested action has its own badge at step %d" % i):
			await screenshot("no-action")
			return
		var before := state.status.turn()
		var hero := state.map.hero
		var next := ways.next_wall()
		var since := events.size()
		if i in [0, 1]:
			await press_pad(JOY_BUTTON_Y, 0.25)
			var palette := game.dialogs.active as CommandPalette
			if not expect(palette != null and palette._buttons[0].has_focus() and palette.entries[0].id == "here-" + id, "Y puts the suggestion first"):
				await screenshot("palette")
				return
			await screenshot("walk" if i == 0 else "confirm-search")
			await press_pad(JOY_BUTTON_B)
			expect(state.status.turn() == before and not game.dialogs.owns_input(), "B backs out of the suggestion")
		await _trigger(1.0)
		if not expect(game.world._route_target == next and game.hud.minimap._preview == ways.path_to(next), "RT previews a route on both maps"):
			await screenshot("no-route")
			return
		expect(commands_run(0, since).is_empty() and state.status.turn() == before, "previews spend no turns")
		mark()
		await press_pad(JOY_BUTTON_Y if id == "next-wall" else JOY_BUTTON_A, 0.25)
		await _trigger(0.0)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.15).timeout
		if id == "next-wall":
			if not expect(state.map.hero == next and commands_run(115, since).is_empty(), "walking to the marked wall never searches automatically"):
				return
		else:
			ever_searched = true
			if not expect(state.map.hero == hero and state.status.turn() > before, "searching spends turns in place"):
				return
		if i in [0, 1]:
			await screenshot("beside-wall" if i == 0 else "marked")
			var log_box := game.hud.feed.get_global_rect()
			expect(log_box.end.x < bar._rail.get_global_rect().position.x, "long controller actions leave room for the feed")
		if i == 1:
			var up := state.map.hero + Vector2i.UP
			if not expect(ways.searched.get(up) == 10, "the first search covered the wall to the north for ten turns"):
				return
			await press_pad(JOY_BUTTON_RIGHT_STICK)
			await press_pad(JOY_BUTTON_DPAD_UP)
			await press_pad(JOY_BUTTON_A)
			var callout := game.feedback._callout
			expect(is_instance_valid(callout) and "10 turns" in callout.get_child(0).text, "Look reports the effort recorded on this wall")
			await screenshot("effort")
			var tip := game.hud.exploration_tip
			expect(not tip.visible or not tip.get_global_rect().intersects(callout.get_global_rect()), "the wall tally stays clear of its picture tip")
	note("ended at turn %d, %d doors" % [state.status.turn(), ways.doors.size()])
	await screenshot("door")
	expect(ever_searched and not ways.doors.is_empty(), "the native searches uncovered a door")
	expect(not ways.stalled and _highlight() == "" and bar.keycaps.search.visible, "the wall recommendation retires and A searches normally")
	var last := state.status.turn()
	await _trigger(1.0)
	await press_pad(JOY_BUTTON_Y)
	await _trigger(0.0)
	expect(not game.dialogs.owns_input() and state.status.turn() == last, "RT+Y without a route never opens Commands")
	await screenshot("route-ended")


func _trigger(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_TRIGGER_RIGHT
	event.axis_value = value
	Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame


func _highlight() -> String:
	var offered := ""
	for button in game.hud.action_bar._context_box.get_children():
		var key := button.get_node_or_null("Shortcut") as Label
		var id: String = button.get_meta("action_id", "")
		if id not in ["next-wall", "search-many"]:
			continue
		var expected := "RT+A" if id == "search-many" else "RT+Y"
		if not key or not key.visible or key.text != expected:
			return "missing " + expected
		if button.has_theme_color_override("font_color"):
			if not offered.is_empty():
				return "multiple"
			offered = id
	return offered
