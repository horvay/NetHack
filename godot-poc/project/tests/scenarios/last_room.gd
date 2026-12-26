extends Scenario
## Follow the obvious route through two real doors before getting stuck.
## An open door leading back through explored rooms is no longer a lead.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Vale-Val-Hum-Fem-Law", "map/last-room")
	await press(KEY_ESCAPE)
	await settle_camera()
	var map := game.state.map
	var ways := game.state.wayfinding
	var start := map.hero
	var tip := game.hud.exploration_tip
	for offset in [3, 7]:
		var door := start + Vector2i(offset, 0)
		# Pace as long as it takes to trigger a hint in a sealed room.
		for i in 3:
			await _step(KEY_DOWN if offset == 3 else KEY_LEFT)
			await _step(KEY_UP if offset == 3 else KEY_RIGHT)
		if not expect(door in ways.doors and not ways.stalled and not tip.visible, "a known door still offers a route"):
			note("at %s, doors %s, openings %s" % [map.hero, ways.doors, ways.openings])
			return
		for i in 5:
			if map.hero == door + Vector2i.LEFT:
				break
			await _step(KEY_RIGHT)
		if not expect(map.hero == door + Vector2i.LEFT, "stood in front of the door"):
			return
		await settle_camera()
		await hover_cell(door)
		await screenshot("ordinary-door")
		for i in 4:
			if not door in ways.doors:
				break
			mark()
			await click_cell(door)
			await wait_for_command_prompt()
		if not expect(Terrain.classify(map.cell(door)).kind == Terrain.Kind.DOOR_OPEN, "opened the door by clicking"):
			return
		await _step(KEY_RIGHT)
		await _step(KEY_RIGHT)
		expect(map.hero == door + Vector2i.RIGHT, "walked all the way through")
	if not expect(not app.settings.seen_tips.has("secrets") and not ways.has_descent(), "no previous hint or known descent"):
		return
	for key in [KEY_RIGHT, KEY_UP, KEY_RIGHT, KEY_DOWN, KEY_DOWN, KEY_RIGHT, KEY_UP]:
		await _step(key)
	await settle_camera()
	note("last room at %s, stale %d, doors %s, passages %s, openings %s, threats %s" % [map.hero, ways._stale_steps, ways.doors, ways.passages, ways.openings, ways.threatened])
	await screenshot("out-of-options")
	if not expect(ways.stalled and tip.visible and tip._active == "secrets", "the last room triggers the picture after exploration"):
		return
	expect(ways.stairs.has(start) and not ways.path_to(start).is_empty(), "both rooms are known and a way back remains")
	var next := ways.next_wall()
	expect(ways.current_room().has_point(next), "the first suggestion stays in this room")
	var wall := start + Vector2i(12, 0)
	for i in 6:
		if ways.doors.has(wall):
			break
		var buttons := game.hud.action_bar._context_box.get_children().filter(func(b: Node) -> bool: return b.get_meta("action_id", "") == "search-many")
		if not expect(buttons.size() == 1, "search available beside east wall"):
			return
		mark()
		await click_control(buttons[0])
		for j in 3:
			await wait_for_command_prompt()
		await get_tree().create_timer(0.25).timeout
	if not expect(ways.doors.has(wall) and not tip.visible, "discovery retires the picture"):
		return
	mark()
	await click_cell(wall)
	await wait_for_command_prompt()
	await settle_camera()
	expect(ways.has_descent(), "opening the third door reveals the stairs")
	await screenshot("the-way-down")


func _step(key: Key) -> void:
	mark()
	await press(key)
	await wait_for_command_prompt()
