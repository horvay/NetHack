extends Scenario
## A spare sword is distinct from one wielded in the other hand. Follow
## NetHack through both states using only the gear panel, then classic X.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Hiro-Sam-Hum-Mal-Law", "1001")
	await press(KEY_ESCAPE)
	game.world.set_zoom_index(WorldView.ZOOMS.size() - 1)
	await settle_camera()
	var hero: Dictionary = game.world.actors.actors.hero
	var second := ItemText.equipped(game.state, 0x400)
	if not expect(not second.is_empty() and "tryTwoWeapons" in second.actionAffordances, "a free hand and a suitable weapon"):
		return
	expect(hero.hand._other.texture == null and not game.hud.other_icon.visible, "the spare blade starts sheathed")
	await screenshot("spare")
	await click_control(game.hud.hero_card)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "clicking the hero card opens gear"):
		return
	await click_control(pack.gear.buttons.alternate)
	await _settle()
	var pair := pack._detail.find_child("Action_pair", true, false) as Button
	if not expect(pair != null and pack.gear.buttons.alternate.text == "Alternate", "the alternate slot offers both weapons"):
		await screenshot("not-offered")
		return
	await screenshot("use-both")
	mark()
	await click_control(pair)
	await wait_for_command_prompt()
	await _settle()
	expect(ItemText.in_off_hand(ItemText.equipped(game.state, 0x400)), "the game confirms two-weapon combat")
	expect(hero.hand._other.texture != null and hero.hand._other.texture == ItemText.icon(second, game.state), "the second weapon is now in the other fist")
	expect(game.hud.other_icon.visible and game.hud.hand_label.text == "Two weapons", "the card shows both weapons")
	await screenshot("paired")
	await type_text("i")
	await _settle()
	pack = game.dialogs.active as InventoryScreen
	await click_control(pack.gear.buttons.alternate)
	await _settle()
	var unpair := pack._detail.find_child("Action_unpair", true, false) as Button
	if not expect(unpair != null and pack.gear.buttons.alternate.text == "Off hand", "the same slot offers the way back"):
		return
	await screenshot("off-hand")
	mark()
	await click_control(unpair)
	await wait_for_command_prompt()
	await _settle()
	expect(hero.hand._other.texture == null and not game.hud.other_icon.visible and not ItemText.in_off_hand(ItemText.equipped(game.state, 0x400)), "the second weapon stays equipped as a spare")
	await screenshot("one-blade")
	mark()
	await type_text("X")
	await wait_for_command_prompt()
	await _settle()
	expect(game.hud.other_icon.visible and hero.hand._other.texture != null, "the classic command works as well")
	mark()
	await type_text("X")
	await wait_for_command_prompt()
	await _settle()
	expect(hero.hand._other.texture == null and not game.hud.other_icon.visible, "classic X also unpairs")


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
