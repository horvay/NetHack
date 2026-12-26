extends Scenario
## NetHack's animation beats replayed: a thrown dagger visibly flies (its art
## appears on the cells between hero and landing spot), and click-to-travel
## walks the hero through every step instead of blinking to the end.


func run() -> void:
	await start_game("Brunhild-Val-Hum-Fem-Law", "1001")
	await press(KEY_ESCAPE)
	var frames_seen := []
	game.state.animation_ready.connect(func(frames: Array) -> void: frames_seen.append(frames))

	# Throw the dagger west with the classic keys.
	mark()
	await type_text("t")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and str(e.get("query", "")).to_lower().contains("throw"), "throw question")
	var dagger := ""
	for item in game.state.inventory:
		if ItemText.display_name(item).to_lower().contains("dagger"):
			dagger = char(int(item.get("selector", 0)))
	await type_text(dagger)
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.direction", "direction prompt")
	await type_text("h")
	if not await _wait_for_animation(frames_seen):
		return
	var points_west := false
	for node in game.world._anim_nodes:
		if node is Sprite2D and node.texture.resource_path.ends_with("/dagger.png"):
			points_west = Vector2(1, -1).rotated(node.rotation).normalized().is_equal_approx(Vector2.LEFT)
	expect(points_west, "the airborne dagger points west along its actual path")
	await screenshot("dagger-in-flight", 0.03)
	expect(game.world.actors.actors.hero.sprite.flip_h, "the hero faces the flying dagger")
	var objects_in_flight := 0
	for frame in frames_seen[0]:
		for index in frame.cells:
			if str(frame.cells[index].get("semanticKind", "")) == "object":
				objects_in_flight += 1
	note("beats: %d, object cells drawn in flight: %d" % [frames_seen[0].size(), objects_in_flight])
	expect(frames_seen[0].size() >= 2, "the throw arrived as several beats")
	expect(objects_in_flight >= 2, "the dagger was drawn along its path")
	await wait_for_command_prompt()

	# Travel across the room: the hero sprite passes through the middle.
	frames_seen.clear()
	var start := game.state.map.hero
	var target := Vector2i(-1, -1)
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			var c := Vector2i(x, y)
			if Terrain.classify(game.state.map.cell(c)).kind == Terrain.Kind.FLOOR and game.state.map.cell(c).has("cmapIndex") and absi(x - start.x) >= 6 and y == start.y:
				target = c
	expect(target.x >= 0, "found a far floor square in the same row")
	mark()
	await click_cell(target)
	if not await _wait_for_animation(frames_seen):
		note("target %s at %s, pointer %s, last request %s, hero %s, clicks %s" % [target, game.world.screen_of_cell(target), game.input_router._mouse_cell, game.state.request.get("kind", ""), game.state.map.hero, events_named("bridge_map_click_accepted", _cursor)])
		return
	await get_tree().create_timer(0.12).timeout
	var hero_node := game.world.actors.hero_node()
	var mid := hero_node.position / 32.0
	var mini := game.hud.minimap
	expect(mini._hero_center().is_equal_approx(mini._origin + mid * mini._scale), "the map marker follows the walk")
	await screenshot("travel-mid-walk", 0.0)
	var rendered := hero_node.position / WorldView.TILE
	var marker := (mini._hero_dot.position - mini._origin) / mini._scale
	note("rendered at %s, minimap at %s" % [rendered, marker])
	expect(rendered.is_equal_approx(marker), "the dot stays on the sprite through the rendered frame")
	note("hero sprite mid-walk at %s (from %s to %s)" % [mid, start, target])
	expect(absf(mid.x - (target.x + 0.5)) > 0.6, "the hero is still walking, not blinked to the end")
	await wait_for_command_prompt()
	await screenshot("travel-arrived")
	expect(game.state.map.hero == target, "travel arrived")

	# Reduced motion: no replay at all; the hero is simply where NetHack put it.
	App.instance.settings.reduced_motion = true
	frames_seen.clear()
	mark()
	await click_cell(start)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.1).timeout
	var at := game.world.actors.hero_node().position / 32.0
	note("reduced motion: hero sprite at %s, hero %s" % [at, game.state.map.hero])
	expect(absf(at.x - (game.state.map.hero.x + 0.5)) < 0.05, "with reduced motion the hero doesn't walk the path")
	App.instance.settings.reduced_motion = false

	# The engine accepts new actions during the replay. A quick step
	# back toward the room must supersede the previous destination.
	frames_seen.clear()
	mark()
	await click_cell(target)
	await wait_for_command_prompt()
	if not await _wait_for_animation(frames_seen):
		return
	var step_back := target + (start - target).sign()
	expect(not hero_node.position.is_equal_approx(ActorLayer.cell_center(target)), "the previous walk is still in progress")
	mark()
	await click_at(game.world.screen_of_cell(step_back))
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("changed-destination")
	note("new position %s, sprite %s" % [game.state.map.hero, hero_node.position / WorldView.TILE])
	expect(game.state.map.hero == step_back, "the second click takes one step back")
	expect(hero_node.position.is_equal_approx(ActorLayer.cell_center(step_back)), "the sprite catches up to the latest click")


func _wait_for_animation(frames_seen: Array) -> bool:
	var deadline := Time.get_ticks_msec() + 5000
	while frames_seen.is_empty() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	return expect(not frames_seen.is_empty(), "received the animation frames")
