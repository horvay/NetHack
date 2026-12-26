extends Scenario
## The player double-clicked the dagger's old spot after firing the last
## arrow. Spending a stack must not make the next stack slide under it.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "equipment/last-shot")
	await press(KEY_ESCAPE)
	await settle_camera()
	var bar := game.hud.action_bar
	var state := game.state
	var hero := state.map.hero
	var turn := state.status.turn()
	await click_control(bar._buttons.inventory)
	await screenshot("before")
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack._slots.size() == 6, "bow, arrow, dagger, food and potions in the pack"):
		return
	var blade := pack._slots[2]
	if not expect(ItemText.card_name(blade.item) == "Dagger", "the dagger occupies the third spot"):
		return
	var target := blade.get_global_rect().get_center()
	var id := int(blade.item.objectId)
	var ration := pack._slots[3].get_global_rect()
	var food_id := int(pack._slots[3].item.objectId)
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.3).timeout
	await click_cell(hero + Vector2i(4, 0))
	await get_tree().create_timer(0.35).timeout
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "a shot available"):
		return
	for choice in menu._buttons:
		if choice.get_meta("action") == "fire-one-target":
			mark()
			await click_control(choice)
			await wait_for_command_prompt()
			break
	# Shoot one arrow from the target menu and the last with its pin.
	await settle_camera()
	if expect(ItemText.equipped(state, 0x200).get("quantity") == 1, "the arrow stack has one shot left"):
		var buttons := bar.quick.buttons.filter(func(b: Button) -> bool: return b.get_meta("verb", "") == "fire")
		if not expect(buttons.size() == 1, "the fire pin sits next to Eat"):
			return
		await click_control(buttons[0])
		await get_tree().create_timer(0.36).timeout
		mark()
		await click_cell(hero + Vector2i.RIGHT)
		await wait_for_command_prompt()
		await settle_camera()
	await screenshot("empty-quiver")
	if not expect(ItemText.equipped(state, 0x200).is_empty() and state.status.turn() == turn + 2, "the last arrow was fired"):
		return
	await click_control(bar._buttons.inventory)
	await screenshot("vacancy")
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack._slots.size() == 5, "no phantom arrow stack"):
		return
	var same := pack._slots[1]
	expect(int(same.item.objectId) == id and same.get_global_rect().get_center().is_equal_approx(target), "the dagger stays at the same point")
	expect(pack._slots[2].get_global_rect().is_equal_approx(ration) and int(pack._slots[2].item.objectId) == food_id, "the food did not move under the pointer")
	expect(pack._grid.get_child(1).focus_mode == Control.FOCUS_NONE, "keyboard focus skips the gap")
	await click_control(pack._slots[0])
	await press(KEY_RIGHT)
	expect(pack.selected.get("objectId") == id, "right skips to the dagger")
	expect(pack._status.text == ItemText.display_name(same.item), "the footer follows keyboard selection past the gap")
	await screenshot("skip-gap")
	mark()
	await click_control(same, true)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.38).timeout
	await screenshot("in-hand")
	expect(int(ItemText.equipped(state, 0x100).get("objectId", -1)) == id, "the double click wielded the dagger")
	expect(state.inventory.any(func(item: Dictionary) -> bool: return item.objectId == food_id and int(item.quantity) == 2), "both rations remain")
