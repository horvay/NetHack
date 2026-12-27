extends Scenario
## Real open door, bend and visible down stair. Taking our time at any of
## those is not evidence of a secret. Diagonal refusal is a separate rule.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	await start_fixture("Lark-Val-Hum-Fem-Law", "map/last-passage")
	await press(KEY_ESCAPE)
	var map := game.state.map
	var start := map.hero
	var ways := game.state.wayfinding
	var tip := game.hud.exploration_tip
	var door := start + Vector2i(4, 0)
	# From the starting square the two straight tiles are visible.
	# The turn to the south has never been in view.
	var passage := start + Vector2i(6, 0)
	for i in 4:
		await _step(KEY_DOWN)
		await _step(KEY_UP)
	expect(not ways.has_descent() and ways.doors.is_empty(), "there is no closed door or visible stair down")
	expect(ways.passages.has(passage), "the last known corridor cell is marked")
	expect(not ways.stalled and not tip.visible, "an unexplored passage rules out the secret hint")
	expect(ways.path_to(passage + Vector2i.DOWN).is_empty(), "no preview through unseen ground")
	await hover_cell(passage)
	await screenshot("open-passage")
	for step in ways.path_to(passage):
		expect(not game.hud.inspector.get_global_rect().has_point(game.world.screen_of_cell(step)), "the hover label leaves path tile %s visible" % step)
	for i in 3:
		await _step(KEY_RIGHT)
	await _step(KEY_DOWN)
	var at := map.hero
	var turn := game.state.status.turn()
	await _step(KEY_PAGEUP)
	await get_tree().create_timer(0.4).timeout
	if not expect(tip.visible and tip._active == "doorways", "a refused diagonal move gets its own picture"):
		note("hero=%s, old=%s, door=%s, notes=%s" % [map.hero, at, Terrain.classify(map.cell(door)), game.state.messages.recent(3)])
		return
	expect(map.hero == at and game.state.status.turn() == turn, "the refused move and picture cost nothing")
	var rect := tip.get_global_rect()
	expect(not rect.intersects(game.hud.minimap.get_global_rect()) and not rect.intersects(game.hud.hero_card.get_global_rect()), "picture fits at largest UI and minimap")
	await screenshot("diagonal-doorway")
	await click_control(tip.dismiss)
	await _step(KEY_PAGEUP)
	expect(not tip.visible and Settings.load_or_default().seen_tips.has("doorways"), "dismissed tip never repeats")
	expect(not app.settings.seen_tips.has("secrets"), "the hidden-door hint is still available")
	# The same diagonal with the pointer previews one legal step.
	await hover_cell(door)
	var inspector := game.hud.inspector
	expect(inspector._intent.text == "Line up with door ↑" and inspector._route == [at + Vector2i.UP], "the hover previews the exact approach")
	await screenshot("line-up")
	mark()
	await click_cell(door)
	await wait_for_command_prompt()
	await settle_camera()
	expect(map.hero == at + Vector2i.UP and game.state.status.turn() == turn + 1, "the first click lines up without entering")
	await screenshot("straight-on")
	mark()
	await click_cell(door)
	await wait_for_command_prompt()
	await settle_camera()
	expect(map.hero == door and game.state.status.turn() == turn + 2, "the next click steps through normally")
	for i in 2:
		await _step(KEY_RIGHT)
	for i in 3:
		await _step(KEY_DOWN)
	for i in 4:
		await _step(KEY_RIGHT)
	if not expect(ways.has_descent(), "we can see the way down"):
		return
	for i in 4:
		await _step(KEY_UP)
		await _step(KEY_DOWN)
	expect(not ways.stalled and not tip.visible, "a known stair prevents a false positive")
	await settle_camera()
	var middle := game.world.screen_of_cell(start + Vector2i(11, 3))
	var center := get_viewport().get_visible_rect().get_center()
	expect(absf(middle.x - center.x) < 3 * WorldView.TILE * game.world.camera.zoom.x, "entering a second room frames it, away from the corner panels")
	await screenshot("known-descent")
	var stairs := start + Vector2i(13, 3)
	var mini := game.hud.minimap
	var mouse := InputEventMouseMotion.new()
	mouse.position = _window_point(mini._canvas.get_global_rect().position + mini.local_of_cell(stairs))
	mouse.global_position = mouse.position
	Input.parse_input_event(mouse)
	await get_tree().process_frame
	await get_tree().process_frame
	expect(mini._title.text.begins_with("Stairs down") and not mini._preview.is_empty() and mini._preview.back() == stairs, "hovering the descent identifies it and previews the walk")
	expect(mini._canvas.tooltip_text == "", "the title is the only label over the route")
	await screenshot("minimap-stairs")
	await click_control(game.hud.action_bar.guide)
	expect(game.dialogs.active is HelpScreen, "the field guide remains available in the smallest layout")
	await screenshot("compact-guide")
	var guide := game.dialogs.active as HelpScreen
	await click_control(guide._tabs.get_child(3))
	await screenshot("map-key")
	expect(guide._legend.is_visible_in_tree() and guide._legend.find_child("trap", true, false) != null, "the map key uses the real trap marker")
	expect(guide._legend.size.y <= guide._scroll.size.y, "the whole key fits at the largest UI scale")
	await press(KEY_ESCAPE)
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await start_fixture("Piper-Val-Hum-Fem-Law", "map/tiny-treasury")
	await press(KEY_ESCAPE)
	ways = game.state.wayfinding
	if not expect(ways.current_room().size == Vector2i(2, 2) and ways._ground.size() == 4 and ways.doors.is_empty() and ways.openings.is_empty(), "an enclosed two-by-two room"):
		return
	for i in 2:
		for key in [KEY_RIGHT, KEY_DOWN, KEY_LEFT, KEY_UP]:
			await _step(key)
			var amounts := game.world.floaters.get_children().filter(func(node: Node) -> bool:
				return node.has_meta("number_at") and not node.is_queued_for_deletion() and node.visible)
			expect(amounts.size() <= 1, "successive pickups do not overlap")
	await screenshot("two-by-two")
	expect(game.state.status.number(StatusModel.Field.GOLD) >= 222, "actually walked over all four piles")
	expect(not ways.stalled and not app.settings.seen_tips.has("secrets"), "no secret-door hint in a room shaped like a vault")


func _step(key: Key) -> void:
	mark()
	await press(key)
	await wait_for_command_prompt()
