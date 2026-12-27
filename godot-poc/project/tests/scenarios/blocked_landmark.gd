extends Scenario
## A known staircase can be worth looking at even when walking there
## would mean attacking its occupant. Panning cannot hide a new selection.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.minimap_size = "small"
	app.settings.ui_scale = 1.5
	app.settings.show_key_hints = false
	app.apply_ui_scale()
	await start_fixture("Ray-Val-Hum-Fem-Law", "map/occupied-stairs")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var down := start + Vector2i.RIGHT * 4
	var mini := game.hud.minimap
	var bar := game.hud.action_bar.landmarks
	var turn := state.status.turn()
	var since := events.size()
	await screenshot("small-map")
	expect("Map" in mini._title.text, "the compact title still names the map")
	await click_control(mini._title)
	await get_tree().create_timer(0.5).timeout
	if not expect(bar.is_visible_in_tree() and bar.buttons.down.visible, "stairs under the occupant are still on the map"):
		return
	var hero := game.world.screen_of_cell(start)
	await drag_between(hero, hero + Vector2(370, 92))
	await get_tree().create_timer(0.3).timeout
	expect(game.world.is_panned(), "free pan in the overview")
	await click_control(bar.buttons.down)
	await get_tree().create_timer(0.45).timeout
	expect(not game.world.is_panned() and bar.selected == down and bar.walk.disabled, "find restores the overview and blocks travel to an occupant")
	await screenshot("occupied")
	await click_control(bar.walk)
	await press(KEY_F10)
	await press_pad(JOY_BUTTON_A)
	expect(game.world.is_overview() and state.map.hero == start and state.status.turn() == turn, "none of the three controls can attack the occupant")
	await press_pad(JOY_BUTTON_RIGHT_SHOULDER)
	await screenshot("clear-way")
	expect(bar.selected == start + Vector2i.LEFT * 2 and not bar.walk.disabled, "an unoccupied target can still be selected")
	await press_pad(JOY_BUTTON_B)
	expect(not game.world.is_overview() and commands_run(0, since).is_empty() and events_named("bridge_map_click_accepted", since).is_empty(), "no native action was attempted")
