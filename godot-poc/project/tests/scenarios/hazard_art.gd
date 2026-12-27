extends Scenario
## Compare two hazards by shape before committing a step. In the same
## room, check the pet, a hostile creature and identified loot on stone.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Hild-Val-Hum-Fem-Law", "trap/ambush")
	if failures.size():
		return
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var hero := state.map.hero
	var turn := state.status.turn()
	var resolver := TileResolver.shared()
	var objects := {
		Vector2i(-3, 0): "little-dog-pet",
		Vector2i(3, 0): "sewer-rat",
		Vector2i.DOWN: "amulet-of-life-saving",
		Vector2i(-1, -1): "arrow-trap",
		Vector2i(1, -1): "bear-trap",
	}
	for delta: Vector2i in objects:
		var tile := state.map.cell(hero + delta)
		expect(state.map.is_visible(hero + delta) and resolver.asset_for_cell(tile) == objects[delta], "visible " + objects[delta])
	await screenshot("hazards")
	await click_control(game.hud.minimap.closer)
	await get_tree().create_timer(0.48).timeout
	await click_control(game.hud.minimap.closer)
	await get_tree().create_timer(0.48).timeout
	await settle_camera()
	await screenshot("closer")
	for delta: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1)]:
		var point := hero + delta
		await hover_cell(point)
		await get_tree().create_timer(0.4).timeout
		expect(state.wayfinding.traps.has(point) and game.hud.inspector._intent.text == "Trap options", "the inspector warns before a step")
		expect(game.hud.inspector._icon.texture == resolver.texture(objects[delta]), "the trap card matches the floor art")
		expect(not game.hud.inspector.lines.visible, "a named trap needs no duplicate warning")
		await screenshot(objects[delta])
		await click_cell(point)
		if not expect(game.dialogs.active is ContextMenu, "clicking the trap gives a choice"):
			return
		await press(KEY_ESCAPE)
		await get_tree().create_timer(0.25).timeout
		expect(state.map.hero == hero and state.status.turn() == turn, "cancel leaves the hero safe")
	await hover_cell(hero + Vector2i(3, 0))
	await get_tree().create_timer(0.42).timeout
	expect(game.hud.inspector._icon.texture == resolver.texture("sewer-rat"), "the rat on the card matches the map")
	await screenshot("rat")
