extends Scenario
## Equip and remove the real Valkyrie loadout, then turn around. An empty
## hand and an empty shield slot should also look empty on the board.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await _try_equipment("Lark-Val-Hum-Fem-Law", "human")
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await _try_equipment("Rowan-Val-Dwa-Fem-Law", "dwarf")


func _try_equipment(spec: String, race: String) -> void:
	await start_game(spec, "1001")
	await press(KEY_ESCAPE)
	game.world.set_zoom_index(WorldView.ZOOMS.size() - 1)
	await settle_camera()
	var hero: Dictionary = game.world.actors.actors.hero
	if not expect(HeroHand.POSES.has(hero.asset), "the chosen Valkyrie is on the map"):
		return
	var pose: Dictionary = HeroHand.POSES[hero.asset]
	var shield := ItemText.equipped(game.state, 0x8)
	var weapon := ItemText.equipped(game.state, 0x100)
	var spare := ItemText.equipped(game.state, 0x400)
	expect(not weapon.is_empty() and not spare.is_empty(), "both weapons are in the starting kit")
	expect(not game.hud._armor_notice.visible, "no armor change on a fresh start")
	await screenshot(race + "-armed")
	mark()
	game.send_keys("w-")
	await wait_for_command_prompt()
	await get_tree().create_timer(0.25).timeout
	expect(ItemText.equipped(game.state, 0x100).is_empty() and hero.sprite.texture == pose.guard and hero.hand.texture == null, "putting the weapon away leaves the shield")
	expect(game.hud.hand_label.text == "Shield only", "the HUD still shows the equipped shield")
	await screenshot(race + "-guard")
	await type_text("i")
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "opened the pack"):
		return
	await click_control(pack.gear.buttons["armor.shield"])
	var button := pack._detail.find_child("RemoveGear", true, false) as Button
	if not expect(button != null, "can take off the shield"):
		return
	mark()
	await click_control(button)
	await wait_for_command_prompt()
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.32).timeout
	expect(not game.dialogs.owns_input() and ItemText.equipped(game.state, 0x8).is_empty() and hero.sprite.texture == pose.empty, "both hands are visibly free")
	expect(game.hud.hand_label.text == "Unarmed", "the HUD matches the empty hands")
	expect(game.hud._armor_notice.is_visible_in_tree() and "Weaker" in game.hud._armor_notice.text, "taking off the shield explains the higher armor class")
	await screenshot(race + "-free", 0.15)
	mark()
	game.send_keys("w" + char(int(spare.selector)))
	await wait_for_command_prompt()
	await get_tree().create_timer(0.3).timeout
	expect(hero.hand.texture != null and hero.hand.texture == game.hud.hand_icon.texture, "the actual dagger is in hand and on the HUD")
	for delta in [Vector2i.LEFT, Vector2i.RIGHT]:
		var cell: Vector2i = game.state.map.hero + delta
		if not game.state.wayfinding.path_to(cell).is_empty():
			mark()
			await click_cell(cell)
			await wait_for_command_prompt()
			await settle_camera()
			expect(hero.sprite.flip_h == hero.hand.flip_h, "the grip follows the actor")
			if delta == Vector2i.LEFT:
				await screenshot(race + "-left", 0.17)
	await get_tree().create_timer(2.9).timeout
	expect(not game.hud._armor_notice.visible, "the armor note clears by itself")
	await screenshot(race + "-dagger", 0.1)
	mark()
	game.send_keys("W" + char(int(shield.selector)))
	await wait_for_command_prompt()
	await get_tree().create_timer(0.34).timeout
	expect(game.hud._armor_notice.is_visible_in_tree() and "Improved" in game.hud._armor_notice.text and hero.sprite.texture == pose.guard, "putting the shield back shows an improvement")
	await screenshot(race + "-restored", 0.15)
