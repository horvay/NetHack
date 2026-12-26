extends Scenario
## Both actions have the marker as an upper bound. Native rush stops as
## soon as a bend comes into view. Native travel can reach the bend.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await _reach_marker(false)
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await _reach_marker(true)


func _reach_marker(pad: bool) -> void:
	app.settings.number_pad = pad
	await start_fixture("Vale-Val-Hum-Fem-Law", "map/last-passage")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var home := state.map.hero
	mark()
	await click_cell(home + Vector2i(4, 0))
	await wait_for_command_prompt()
	await settle_camera()
	var marker := state.wayfinding.passage_ahead(Vector2i.RIGHT)
	var actions := game.hud.action_bar._context_box.get_children().filter(func(b: Button) -> bool: return b.get_meta("action_id") == "follow")
	if not expect(state.number_pad == pad and marker == home + Vector2i(6, 0) and actions.size() == 1, "two visible squares lead to the bend"):
		return
	var button: Button = actions[0]
	expect(button.text.begins_with("Walk" if pad else "Run"), "the action matches the command")
	var before := state.status.turn()
	mark()
	await click_control(button)
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "bridge_command_prompt" and int(e.get("turn", 0)) > before, "the prompt after the marked route")
	await settle_camera()
	var steps := 2 if pad else 1
	expect(state.map.hero == home + Vector2i(4 + steps, 0) and state.status.turn() == before + steps, "Walk reaches the marker, Run stops when the bend is visible")
	expect(state.is_waiting_for_command() and state.queued_count_inputs == 0, "no unconsumed count or direction")
	expect(state.map.is_explored(marker + Vector2i.DOWN), "the side passage was discovered")
	await screenshot("number-pad" if pad else "ordinary")
	if pad:
		return
	var path := state.wayfinding.bend_path(state.map.hero)
	note("From %s paths %s and bend %s" % [state.map.hero, state.wayfinding.passages, path])
	await _trigger(1.0)
	await settle_camera()
	var bend := game.hud.action_bar._context_box.get_children().filter(func(b: Button) -> bool: return b.get_meta("action_id", "") == "bend")
	await screenshot("bend-route")
	if not expect(path.size() == 2 and bend.size() == 1 and bend[0].text.ends_with("↘"), "the bend offers its actual first step"):
		return
	expect(game.world._route_target == path.back() and game.hud.minimap._preview == path, "holding RT previews the bend")
	await press_pad(JOY_BUTTON_Y)
	await _trigger(0.0)
	await wait_for_command_prompt()
	await settle_camera()
	note("Now %s with %s and %s" % [state.map.hero, state.wayfinding.passages, state.wayfinding.bend_path(state.map.hero)])
	expect(state.map.hero == path.back() and state.status.turn() == before + 3, "RT+Y walks the known bend without continuing beyond")
	await screenshot("bend-end")


func _trigger(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_TRIGGER_RIGHT
	event.axis_value = value
	Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame
