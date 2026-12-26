extends Scenario
## The dark bend from route_hints. Ordinary clicks stay single steps.
## Following a passage invokes one native run, with no guessed turns.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Lark-Val-Hum-Fem-Law", "map/last-passage")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	expect(_follow() == null, "no automatic run across the room")
	mark()
	await click_cell(start + Vector2i(3, 0))
	await wait_for_command_prompt()
	await settle_camera()
	note("At door %s towards %s" % [state.map.hero, state.wayfinding.passages])
	var marker := start + Vector2i(6, 0)
	await hover_cell(marker)
	await get_tree().create_timer(0.36).timeout
	await screenshot("at-door")
	expect(game.hud.inspector._intent.text.begins_with("Walk to passage") and "Run" not in game.hud.inspector._hint.text, "walk through the doorway first")
	var before := state.status.turn()
	await click_cell(marker, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and menu._buttons.any(func(b: Button) -> bool: return b.get_meta("action", "") == "follow"), "the marker offers travel through the doorway"):
		return
	expect(menu._buttons.all(func(b: Button) -> bool: return b.get_meta("action", "") != "run-on"), "no run through bends from the room")
	expect(_follow() != null and _follow().text.begins_with("Walk to passage"), "the travel action names the destination")
	await screenshot("passage-actions")
	await press(KEY_ESCAPE)
	await settle_camera()
	expect(state.status.turn() == before, "closing the menu keeps the hero still")
	mark()
	await click_cell(start + Vector2i(4, 0))
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == start + Vector2i(4, 0) and state.status.turn() == before + 1, "one click on a threshold is one step")
	var follow := _follow()
	await screenshot("choice")
	if not expect(follow != null and follow.text.ends_with("→"), "one click to follow the marked eastern passage"):
		return
	before = state.status.turn()
	expect(follow.text.begins_with("Run straight") and "forks" in follow.tooltip_text, "the short run is on the dock")
	await click_cell(marker, MOUSE_BUTTON_RIGHT)
	menu = game.dialogs.active as ContextMenu
	var winding := menu._buttons.filter(func(b: Button) -> bool: return b.get_meta("action", "") == "run-on")
	if not expect(winding.size() == 1 and "side paths" in winding[0].tooltip_text, "the longer run is an explicit choice"):
		return
	# Reproduce a frame boundary on the last bend. The prefix request
	# and the first steps arrive together, then the last step on its own.
	# Deliver the real engine events in order. Only the timing changes.
	var delays := [0]
	var paths: Array[Vector2i] = []
	state.animation_ready.connect(func(frames: Array) -> void: paths.append(frames.back().hero))
	var stop := start + Vector2i(6, 3)
	session.events_drained.disconnect(state.end_batch)
	var finish_bend := func(event: Dictionary) -> void:
		if event.get("name") == "shim_delay_output" and state.map.hero == stop:
			delays[0] += 1
		if delays[0] == 2 and not session.events_drained.is_connected(state.end_batch):
			state.end_batch()
			session.events_drained.connect(state.end_batch)
	session.event_received.connect(finish_bend)
	mark()
	await click_control(winding[0])
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "bridge_command_prompt" and int(e.get("turn", 0)) > before, "new prompt after running")
	session.event_received.disconnect(finish_bend)
	if not session.events_drained.is_connected(state.end_batch):
		session.events_drained.connect(state.end_batch)
	expect(delays[0] == 2, "the native walk crossed the last bend")
	note("animation ends %s" % [paths])
	expect(paths.size() == 1 and paths.back() == state.map.hero, "the prefix prompt does not end a running animation")
	await get_tree().create_timer(0.65).timeout
	await settle_camera()
	note("After native run offset %s, turn %d to %d, markers %s" % [state.map.hero - start,before,state.status.turn(),state.wayfinding.passages])
	var rendered := game.world.actors.hero_node().position
	note("rendered at %s, expected %s" % [rendered, ActorLayer.cell_center(state.map.hero)])
	expect(rendered.is_equal_approx(ActorLayer.cell_center(state.map.hero)), "the sprite finished on the hero square")
	var stairs := start + Vector2i(13, 3)
	var frame := get_viewport().get_visible_rect().grow(-WorldView.TILE * game.world.camera.zoom.x)
	expect(state.wayfinding.stairs.has(stairs) and frame.has_point(game.world.screen_of_cell(stairs)), "the stairs just inside the second room are fully in view")
	await screenshot("stop")
	expect(state.status.turn() > before + 1 and state.is_waiting_for_command(), "one native run advances several steps then hands control back")
	expect(not state.wayfinding.stalled, "no hidden-door hint while the route continues")


func _follow() -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == "follow":
			return button
	return null
