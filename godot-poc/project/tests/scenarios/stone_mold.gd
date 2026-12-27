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
	expect(game.hud.minimap._contacts.get(pos) == "item" and game.hud.minimap._contacts.get(pos + Vector2i.RIGHT) != "item", "only the statue has a loot dot")
	var carving := resolver.statue_texture(id)
	expect(game.hud.inspector._icon.texture == carving, "hover shows the sculpture")
	expect(TerrainLayer.object_style({"semanticKind": "object", "text": "b - an apple named statue of a dog"}) == "plain", "a nickname cannot turn fruit into stone")
	mark()
	await type_text("l")
	await wait_for_command_prompt()
	await settle_camera()
	var pile := game.state.map.pile(pos)
	if not expect(game.state.map.hero == pos and pile.size() == 1 and ItemText.icon(pile[0], game.state) == carving, "the floor view keeps the pedestal"):
		return
	await type_text(",")
	await get_tree().create_timer(0.4).timeout
	var ground := game.dialogs.active as ContainerScreen
	if ground:
		await click_control(ground._left.get_child(0))
		await screenshot("select-statue")
		mark()
		await click_control(ground._move_out)
		await wait_for_command_prompt(4.0)
		await get_tree().create_timer(0.4).timeout
		await press(KEY_ESCAPE)
		await get_tree().create_timer(0.35).timeout
	if not expect(game.state.map.pile(pos).is_empty(), "picked up the statue"):
		return
	await type_text("i")
	await get_tree().create_timer(0.35).timeout
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "opened inventory"):
		return
	for slot in pack._slots:
		if "statue" in ItemText.display_name(slot.item):
			await click_control(slot)
			break
	await screenshot("stone-in-pack")
	expect(ItemText.icon(pack.selected, game.state) == carving, "a carried statue keeps the same stone and pedestal")
