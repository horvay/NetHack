extends Scenario
## Every live racial and class combination, sampled on arrival and after
## unwielding and removing any shield. Keep the real actors and their
## equipment together on one inspection sheet per nine games.


func run() -> void:
	get_window().size = Vector2i(1920, 1080)
	app.settings.reduced_motion = true
	var entries := []
	var resolver := TileResolver.shared()
	for role in CharacterOptions.ROLE_ORDER:
		for race in CharacterOptions.races_for(role):
			for gender in CharacterOptions.genders_for(role):
				var options := CharacterOptions.normalize({"role": role, "race": race, "gender": gender, "name": "Rune"})
				var asset := resolver.player_avatar_id(options)
				if not HeroHand.GRIPS.has(asset):
					continue
				entries.append([CharacterOptions.spec(options), asset])
	expect(entries.size() == HeroHand.GRIPS.size() and entries.size() + HeroHand.POSES.size() == 54, "all playable heroes have equipment poses")
	# A game camera remains active after play ends. Keep the sheet in
	# window coordinates independent of the last dungeon.
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var offset := 0
	while offset < entries.size():
		var sheet := ColorRect.new()
		sheet.color = Color("0a1219")
		sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
		sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for index in mini(9, entries.size() - offset):
			var combo: Array = entries[offset + index]
			await _compare(sheet, index, combo[0], combo[1])
			session.stop_game()
			await wait_for_game_end()
			if app.has_node("EndScreen"):
				app.get_node("EndScreen").queue_free()
			await get_tree().process_frame
		layer.add_child(sheet)
		await screenshot("heroes-%02d" % (offset + 1), 0.25)
		sheet.queue_free()
		offset += 9


func _compare(sheet: Control, index: int, spec: String, asset: String) -> void:
	note(spec)
	# These two openings exercise both of the Barbarian weapon rolls.
	await start_game(spec, "1002" if asset.begins_with("orc-barbarian-") else "1001")
	await press(KEY_ESCAPE)
	await get_tree().process_frame
	if not expect(is_instance_valid(game) and game.world.actors.actors.has("hero"), "the native game placed " + asset):
		return
	var hero: Dictionary = game.world.actors.actors.hero
	var id := asset.trim_suffix("-avatar")
	var on_arrival := id + "-braced" if id.contains("-barbarian-") else id
	if not expect(hero.asset == asset and hero.sprite.texture.resource_path == "res://assets/stances/%s.png" % on_arrival, "live pose for " + asset):
		return
	var origin := Vector2(index % 3 * 640, floori(index / 3.0) * 360)
	var title := UiTheme.caption(id.capitalize(), UiTheme.GOLD, 24)
	title.position = origin + Vector2(20, 9)
	sheet.add_child(title)
	var portrait := Sprite2D.new()
	portrait.texture = TileResolver.shared().portrait(asset)
	portrait.position = origin + Vector2(102, 170)
	portrait.scale = Vector2.ONE * 212 / portrait.texture.get_width()
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sheet.add_child(portrait)
	var weapon := ItemText.equipped(game.state, 0x100)
	var shield := ItemText.equipped(game.state, 0x8)
	if id.contains("-barbarian-"):
		var expected := "battle-axe" if id.begins_with("orc-") else "two-handed-sword"
		expect(hero.hand.texture == TileResolver.shared().texture(expected) and hero.hand.region_enabled, "the " + expected + " sits above both hands")
	if not shield.is_empty() or GearBoard.is_two_handed(weapon):
		expect(not "tryTwoWeapons" in weapon.get("actionAffordances", []), "no second blade while both hands are occupied")
	if weapon.is_empty():
		# Monks arrive with free hands. A held inventory object should
		# still appear in their grasp and clear on unwield.
		expect(hero.hand.texture == null, "unarmed on arrival")
		for item in game.state.inventory:
			if not ItemText.is_worn(item) and item.get("publicClass") in ["food", "weapon", "tool"]:
				mark()
				game.send_keys("w" + char(int(item.selector)))
				await wait_for_command_prompt()
				await get_tree().process_frame
				weapon = ItemText.equipped(game.state, 0x100)
				break
	expect(not weapon.is_empty() and hero.hand.texture == ItemText.icon(weapon, game.state), id + " shows the item in hand")
	expect(hero.hand._other.texture == ItemText.icon(shield, game.state), "only equipped shields appear")
	var held := ItemText.card_name(weapon)
	_place(sheet, hero.sprite, origin + Vector2(314, 170), held + (" + shield" if not shield.is_empty() else ""))
	if not weapon.is_empty():
		mark()
		game.send_keys("w-")
		await wait_for_command_prompt()
		await get_tree().process_frame
	if not shield.is_empty():
		mark()
		game.send_keys("T" + char(int(shield.selector)))
		await wait_for_command_prompt()
		await get_tree().process_frame
	expect(hero.hand.texture == null and hero.hand._other.texture == null, id + " clears both hands")
	expect(hero.sprite.texture.resource_path == "res://assets/stances/%s.png" % id, "unwielding restores free hands")
	_place(sheet, hero.sprite, origin + Vector2(526, 170), "Empty")


func _place(sheet: Control, sprite: Sprite2D, at: Vector2, caption: String) -> void:
	var floor_tile := Sprite2D.new()
	floor_tile.texture = TerrainPainter.shared().floors[0]
	floor_tile.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	floor_tile.position = at
	floor_tile.scale = Vector2.ONE * 6
	sheet.add_child(floor_tile)
	# Clone the rendered subtree without live scripts or signals.
	var figure := sprite.duplicate(0) as Sprite2D
	figure.position = at + sprite.position * 6
	figure.scale *= 6
	figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.add_child(figure)
	var label := UiTheme.caption(caption, UiTheme.INK, 18)
	label.position = at + Vector2(-104, 116)
	label.size.x = 208
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sheet.add_child(label)
