extends Scenario
## The backdrop follows the announced branch, including at both ends of
## the zoom range and when the hero has not yet explored much of the map.


func run() -> void:
	for place in [["special/mines-end-overview", "Gnomish Mines", "mines"], ["special/valley-approach", "Gehennom", "underworld"]]:
		if game:
			session.stop_game()
			await wait_for_game_end()
			if app.has_node("EndScreen"):
				app.get_node("EndScreen").queue_free()
		get_window().size = Vector2i(1920, 1080)
		await start_fixture("Lark-Val-Hum-Fem-Law", place[0])
		await press(KEY_ESCAPE)
		await settle_camera()
		var branch := game.state.map.dungeon.trim_prefix("The ")
		note("location %s / %s" % [branch, game.state.map.level])
		expect(branch == place[1], "reached the correct branch")
		var texture := game.world.backdrop_material.get_shader_parameter("cavern") as Texture2D
		expect(texture != null and texture.resource_path.ends_with(place[2] + ".png"), "art selected by announced branch")
		if branch == "Gnomish Mines":
			var sighting := "You see here a white gem."
			expect(game.state.messages.recent(12).filter(func(e: Dictionary) -> bool: return e.text == sighting).size() == 2, "both sightings remain in History")
			expect(game.hud.feed._lines.filter(func(line: Label) -> bool: return line.text == sighting).size() == 1, "one sighting after the greeting clears")
		await screenshot(place[2], 1.4)
		get_window().size = Vector2i(1280, 720)
		await get_tree().create_timer(0.4).timeout
		await press(KEY_TAB)
		await screenshot(place[2] + "-overview")
		expect(not game.hud.exploration_tip.visible, "no ordinary hidden-door advice here")
