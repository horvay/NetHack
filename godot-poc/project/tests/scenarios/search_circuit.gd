extends Scenario
## A newcomer can work around a room without counting squares or trying
## to guess which particular wall is special. The engine can still miss.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Aster-Val-Hum-Fem-Law", "map/hidden-exit")
	await press(KEY_ESCAPE)
	await _settle()
	var ways := game.state.wayfinding
	var map := game.state.map
	for key in [KEY_DOWN, KEY_UP, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		mark()
		await press(key)
		await wait_for_command_prompt()
	await _settle()
	if not expect(ways.stalled and _button("next-wall") != null and _button("next-wall").text == "Walk to wall", "a stranded hero in the middle can approach an ordinary wall"):
		note("at %s after %d steps, threats %s, doors %s, possible openings %s" % [map.hero, ways._stale_steps, ways.threatened, ways.doors, ways.openings])
		await screenshot("missing-action")
		return
	var stops := {}
	var ambient := false
	for i in 28:
		if not ways.doors.is_empty() or not ways.stalled:
			break
		var target := ways.next_wall()
		var button := _button("next-wall")
		if not expect(target != Wayfinding.NONE and button != null and not ways.path_to(target).is_empty(), "the next wall is reachable on public ground"):
			return
		if i == 0:
			var hover := InputEventMouseMotion.new()
			hover.position = _window_point(button.get_global_rect().get_center())
			hover.global_position = hover.position
			Input.parse_input_event(hover)
			await _settle()
			expect(game.world._route_target == target and game.world._preview_walls, "hover previews the walk before committing")
			var mini := game.hud.minimap
			expect(mini._preview == ways.path_to(target) and str(mini._preview.size()) in mini._title.text, "both maps show the same route and current distance")
			await screenshot("next-wall")
		var walk_center := button.get_global_rect().get_center()
		var since := events.size()
		mark()
		await click_control(button)
		await wait_for_command_prompt()
		await _settle()
		if not expect(map.hero == target and commands_run(115, since).is_empty(), "walked to the chosen square without spending a search turn"):
			note("start of search %d at %s, expected %s" % [i, map.hero, target])
			return
		stops[target] = true
		var repeat := _button("search-many")
		if not expect(repeat != null, "the player decides whether to search"):
			return
		if i == 0:
			expect(repeat.get_global_rect().has_point(walk_center), "Search is under the pointer after the first walk")
			expect(_button("next-wall").text == "Next wall", "the secondary walk moves on")
			expect(repeat.has_theme_color_override("font_color") and not _button("next-wall").has_theme_color_override("font_color"), "the new section invites a search")
			await screenshot("ready-to-search")
		var before := ways.searched.duplicate()
		var turn := game.state.status.turn()
		since = events.size()
		mark()
		var search_point := repeat.get_global_rect().get_center()
		await click_control(repeat)
		for j in 3:
			await wait_for_command_prompt()
		await _settle()
		var elapsed := game.state.status.turn() - turn
		note("stop %d at %s, %d turns, %d wall tiles marked" % [i + 1, target, elapsed, ways.searched.size()])
		if not ways.doors.is_empty():
			expect(_button("next-wall") == null and _button("search-many") == null, "the search controls retire immediately on discovery")
			var found := game.state.status.turn()
			await click_at(search_point)
			await _settle()
			expect(game.state.status.turn() == found and map.hero == target, "a quick repeat cannot use a different action after discovery")
			break
		if i == 10:
			await screenshot("more-than-once")
		for step: Vector2i in Wayfinding.STEPS:
			var pos := target + step
			if map.is_visible(pos) and Terrain.classify(map.cell(pos)).kind == Terrain.Kind.WALL:
				expect(ways.searched.get(pos, 0) == before.get(pos, 0) + elapsed, "visible wall %s records elapsed search turns" % pos)
		if not ambient and events_named("shim_raw_print", since).any(func(e: Dictionary) -> bool: return str(e.get("text", "")).begins_with("You hear")):
			ambient = true
			await screenshot("sound-during-search")
		if i == 2:
			await screenshot("coverage")
			expect(_button("next-wall").has_theme_color_override("font_color") and not _button("search-many").has_theme_color_override("font_color"), "after a full pass the highlight moves to Next wall")
	expect(stops.size() >= 3 or not ways.doors.is_empty(), "the shortcut moves around the perimeter")
	expect(not ways.doors.is_empty() or ways.searched.size() == 38, "discovered a door or searched every face of the room")
	expect(game.state.is_waiting_for_command(), "never runs a second search on its own")
	await screenshot("end-of-circuit")


func _button(id: String) -> Button:
	for control in game.hud.action_bar._context_box.get_children():
		if control is Button and control.get_meta("action_id", "") == id:
			return control
	return null


func _settle() -> void:
	await get_tree().create_timer(0.30).timeout
