extends Scenario
## NetHack can change weapons before it asks for a direction. Surface
## the extra turn wherever a player is about to choose a shot.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Ash-Ran-Hum-Fem-Neu", "equipment/archer-lane")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var quick := game.hud.action_bar.quick.buttons[0] as Button
	expect("stowed" not in quick.tooltip_text, "no equip cost when holding the bow")
	mark()
	await type_text("x")
	await wait_for_command_prompt()
	await get_tree().create_timer(0.3).timeout
	var dagger := state.inventory.filter(func(i: Dictionary) -> bool: return ItemText.card_name(i) == "Dagger")
	mark()
	game.input_router.execute_item(int(dagger[0].objectId), "wield")
	await wait_for_command_prompt()
	await get_tree().create_timer(0.38).timeout
	var hero := state.map.hero
	var turn := state.status.turn()
	var cost := "Bow stowed · 1 turn to equip"
	expect(cost in quick.tooltip_text, "the shortcut accounts for equipping the bow")
	await click_at(quick.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await screenshot("quiver")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.38).timeout
	var target := hero + Vector2i(4, 0)
	await click_cell(target)
	await screenshot("before-shot")
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "selecting the enemy"):
		return
	expect(menu.find_children("*", "Label", true, false).any(func(label: Label) -> bool: return label.text == cost), "the equip cost is visible before aiming")
	for button in menu._buttons:
		if button.get_meta("action") == "fire-one-target":
			mark()
			await click_control(button)
			await wait_for_command_prompt()
			await get_tree().create_timer(0.5).timeout
			await screenshot("one-arrow")
			expect(state.map.hero == hero and state.status.turn() == turn + 2, "one turn to draw the bow and one to shoot")
			expect(ItemText.equipped(state, 0x200).get("quantity") == 11 and game.hud.hand_label.text.contains("Bow"), "the hero switched weapons and shot one arrow")
			expect("stowed" not in quick.tooltip_text, "the cost disappears immediately")
			return
	fail("no single shot in this position")
