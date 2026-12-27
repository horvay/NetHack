extends Scenario
## A visible suit of armor at the far side of a lit doorway should
## be easy to see and click without moving the minimap or zooming out.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Ysolde-Val-Dwa-Fem-Law", "map/doorway-armor")
	if failures.size():
		return
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var target := start + Vector2i(9, -3)
	await screenshot("first-room")
	for step: Vector2i in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.RIGHT, Vector2i.RIGHT]:
		mark()
		await click_cell(state.map.hero + step)
		await wait_for_command_prompt(3.0)
		if failures.size():
			return
		await settle_camera()
	await screenshot("doorway")
	var center := game.world.screen_of_cell(target)
	var size := Vector2.ONE * WorldView.TILE * game.world.camera.zoom.x
	var area := Rect2(center - size / 2, size)
	var mini := game.hud.minimap.get_global_rect()
	note("hero %s from %s, visible %s, target %s, minimap %s, intersection %s" % [state.map.hero,start,state.map.is_visible(target),area,mini,area.intersection(mini)])
	expect(state.map.hero == start + Vector2i(4, -1) and state.map.is_visible(target), "the open threshold reveals the armor")
	expect(not area.intersects(mini.grow(4)) and get_viewport().get_visible_rect().encloses(area), "the whole suit is clear of the minimap")
	await hover_cell(target)
	await screenshot("point-at-armor")
	expect(center.distance_to(game.world.screen_of_cell(target)) < 1, "hover leaves the tile in place")
	mark()
	await click_at(center)
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("arrived")
	expect(state.map.hero == target, "clicking the armor reaches the right square")
