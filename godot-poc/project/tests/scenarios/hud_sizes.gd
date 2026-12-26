extends Scenario
## The wizard has the most actions. Exercise both sides of the breakpoints
## with the largest minimap, a long name, and the full status card.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.minimap_size = "large"
	app.settings.detailed_status = true
	app.apply_ui_scale()
	await start_game("Wilhelmina-Wiz-Hum-Fem-Neu", "1001")
	await press(KEY_ESCAPE)
	await _settle()
	var hero := game.state.map.hero
	var turn := game.state.status.turn()
	await type_text("o")
	await _settle()
	if not expect(game.state.request.get("kind") == "direction", "a real direction request"):
		return
	for width in [1067, 1111, 1139, 1141, 1191, 1201, 1261, 1361, 1391, 1423, 1451, 1471, 1510, 1551, 1600, 1920]:
		await _resize(width)
		_check(width)
		if width in [1067, 1201, 1391, 1600]:
			await screenshot("width-%d" % width, 0.1)
	await _resize(1067)
	mark()
	await click_control(game.dialogs.banner_chips.get_child(-1))
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.state.status.turn() == turn and game.state.map.hero == hero, "resizing never sent an action")
	await screenshot("compact-status")
	await click_control(game.hud.action_bar._buttons.inventory)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "open the pack at the narrowest width"):
		return
	for width in [1067, 1391, 1600, 1920, 1201]:
		await _resize(width)
		var view := get_viewport().get_visible_rect().grow(1)
		expect(view.encloses(pack._card.get_global_rect()), "inventory fits at %s" % width)
		expect(pack._grid.get_combined_minimum_size().x <= pack._pack.size.x,
			"the pack never has to scroll sideways at %s" % width)
		if width == 1391:
			await screenshot("resized-pack")


func _resize(width: int) -> void:
	app.settings.ui_scale = 1600.0 / width
	app.apply_ui_scale()
	await _settle()


func _settle() -> void:
	for frame in 7:
		await get_tree().process_frame


func _check(width: int) -> void:
	var hud := game.hud
	var view := get_viewport().get_visible_rect().grow(1)
	var dock := hud.action_bar._dock.get_global_rect()
	var hero := hud.hero_card.get_global_rect()
	var map := hud.minimap.get_global_rect()
	var banner := game.dialogs.banner.get_global_rect()
	note("width %d, dock %d, gap left %d, right %d" % [width, roundi(dock.size.x), roundi(banner.position.x - hero.end.x), roundi(map.position.x - banner.end.x)])
	expect(view.encloses(dock) and view.encloses(hero) and view.encloses(map), "HUD inside %s" % width)
	expect(not hero.intersects(banner) and not map.intersects(banner), "no overlap with the direction banner at %s" % width)
	var actor := game.world.screen_of_cell(game.state.map.hero)
	var unit := WorldView.TILE * game.world.camera.zoom.x
	var compass := Rect2(actor - Vector2.ONE * 1.5 * unit, Vector2.ONE * unit * 3)
	expect(not compass.intersects(banner), "hero and all eight directions are unobstructed at %s" % width)
	expect(hud.action_bar._buttons.cast.visible and hud.action_bar._buttons.wait.visible and hud.action_bar._buttons.commands.visible and hud.action_bar._buttons.menu.visible, "essential actions at %s" % width)
