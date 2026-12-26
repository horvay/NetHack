extends Scenario
## Panning across a hostile must never be mistaken for an attack. A drag
## ending above a HUD button shouldn't press it either, at any UI scale.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Rin-Val-Hum-Fem-Law", "monster/visible-newt-east")
	await press(KEY_ESCAPE)
	await _settle()
	await settle_camera()
	var start := game.state.map.hero
	var newt := start + Vector2i.RIGHT
	var turn := game.state.status.turn()
	var world := game.world
	var map := game.hud.minimap
	var since := events.size()
	var initial := world.screen_of_cell(start)
	var enemy := world.screen_of_cell(newt)
	await drag_between(enemy, enemy + Vector2(-205, 103))
	await _settle()
	expect(world.away_from_hero() and world.screen_of_cell(start).distance_to(initial) > 150, "the dungeon follows a drag on the newt")
	expect(map._title.text == "Center hero", "the control to get back to the hero appeared")
	await screenshot("survey")
	await click_control(map._title)
	await _settle()
	await settle_camera()
	note("hero from %s back to %s" % [initial, world.screen_of_cell(start)])
	expect(not world.away_from_hero() and world.screen_of_cell(start).distance_to(initial) < 3, "one click restores tracking")
	var z := world.camera.zoom.x
	await click_control(map.closer)
	await _settle()
	expect(world.camera.zoom.x > z, "zoomed in from the map header")
	await screenshot("zoom")
	await click_control(map.farther)
	await _settle()
	expect(is_equal_approx(world.camera.zoom.x, z), "zoomed back out")
	await drag_between(world.screen_of_cell(start), game.hud.action_bar._buttons.inventory.get_global_rect().get_center())
	await _settle()
	expect(not game.dialogs.owns_input() and world.away_from_hero(), "dragging over the inventory button does not open it")
	await press(KEY_ESCAPE)
	await _settle()
	expect(not game.dialogs.owns_input() and not world.away_from_hero(), "Esc returns without opening the menu")
	await click_control(map._title)
	await _settle()
	expect(world.is_overview(), "the level caption opens the overview")
	await screenshot("overview")
	await click_control(map._title)
	await _settle()
	await settle_camera()
	expect(game.state.status.turn() == turn and game.state.map.hero == start and commands_run(0, since).is_empty()
		and events_named("bridge_map_click_accepted", since).is_empty(), "all gestures were free and no attack was sent")
	await click_cell(start)
	await _settle()
	expect(game.dialogs.active is ContextMenu, "a click without dragging still opens the hero actions")
	await screenshot("hero-menu")
	var menu := game.dialogs.active as ContextMenu
	if menu:
		var area := menu._panel.get_global_rect()
		expect(not area.has_point(world.screen_of_cell(newt)), "the adjacent newt is still visible")
		expect(not area.intersects(map.get_global_rect()), "the minimap stays clear of the action menu")


func _settle() -> void:
	await get_tree().create_timer(0.43).timeout
