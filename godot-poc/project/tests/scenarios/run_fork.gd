extends Scenario
## The ordinary rightward run must leave a newly discovered side
## passage in reach. Only the explicit longer run ignores a fork.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.show_key_hints = false
	await start_fixture("Aster-Val-Hum-Fem-Law", "map/passage-fork")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var origin := state.map.hero
	mark()
	await click_cell(origin + Vector2i(4, 0))
	await wait_for_command_prompt()
	await settle_camera()
	var run: Button
	for child in game.hud.action_bar._context_box.get_children():
		if child.get_meta("action_id") == "follow":
			run = child
	note("at %s with %s" % [state.map.hero - origin, state.wayfinding.passages])
	await screenshot("before")
	if not expect(run != null and "straight" in run.text, "the visible passage offers a straight run"):
		return
	var before := state.status.turn()
	var hover := InputEventMouseMotion.new()
	hover.position = _window_point(run.get_global_rect().get_center())
	hover.global_position = hover.position
	Input.parse_input_event(hover)
	await get_tree().create_timer(0.24).timeout
	var mini := game.hud.minimap
	var marker := state.wayfinding.passage_ahead(Vector2i.RIGHT)
	expect(mini._preview == state.wayfinding.path_to(marker) and game.world._route_target == marker, "the full distance fits on the minimap")
	expect(mini._title.text == "Up to %d steps" % mini._preview.size() and state.status.turn() == before, "a maximum distance before committing")
	await screenshot("preview", 0.18)
	var since := events.size()
	mark()
	await click_control(run)
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "bridge_command_prompt" and int(e.get("turn", 0)) > before, "the command prompt after running")
	await get_tree().create_timer(0.66).timeout
	await settle_camera()
	var travel := state.map.hero - origin
	note("stopped at %s, turn %d, passages %s" % [travel, state.status.turn(), state.wayfinding.passages])
	await screenshot("stop")
	expect(mini._preview.is_empty() and game.world._route_target == Wayfinding.NONE, "the old route cleared on arrival")
	expect(commands_run("g".unicode_at(0), since).size() == 1, "one native rush")
	expect(travel.y == 0 and travel.x in [8, 9] and state.status.turn() > before + 1, "the fork is still ahead or directly beside us")
	expect(state.map.is_explored(origin + Vector2i(9, 1)), "the side route is revealed")
	expect(state.is_waiting_for_command(), "control has returned to the player")
