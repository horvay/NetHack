extends Scenario


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "object/stone-mold")
	await press(KEY_ESCAPE)
	await settle_camera()
	var pos := game.state.map.hero + Vector2i.RIGHT
	var statue := game.state.map.cell(pos)
	var living := game.state.map.cell(pos + Vector2i.RIGHT)
	var resolver := TileResolver.shared()
	var id := resolver.asset_for_cell(statue)
	expect(id == "red-mold" and id == resolver.asset_for_cell(living), "same red mold subject")
	expect(TerrainLayer.object_style(statue) == "statue" and TerrainLayer.object_style(living) == "plain", "only the statue is carved")
	var stone := resolver.statue_texture(id).get_image()
	var original := resolver.texture(id).get_image()
	var still_red := false
	var colored_stone := false
	for y in stone.get_height():
		for x in stone.get_width():
			var carved := stone.get_pixel(x, y)
			var live := original.get_pixel(x, y)
			if live.a > 0.5 and live.r - live.g > 0.3:
				still_red = true
			if carved.a > 0.5 and absf(carved.r - carved.b) > 0.15:
				colored_stone = true
	expect(still_red and not colored_stone, "stone palette leaves the living creature red")
	expect(stone.get_pixel(4, 28).a > 0.9, "carved base reaches the foot of the tile")
	await hover_cell(pos)
	await get_tree().create_timer(0.6).timeout
	await screenshot("stone-and-living")
