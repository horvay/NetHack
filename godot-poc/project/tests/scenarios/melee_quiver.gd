extends Scenario
## A melee weapon in hand and arrows at the ready are compatible.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Ash-Ran-Hum-Fem-Neu", "equipment/archer-lane")
	await press(KEY_ESCAPE)
	await _settle()
	var state := game.state
	var hero := state.map.hero
	var turn := state.status.turn()
	var nearby := hero + Vector2i.DOWN
	var ammo := int(ItemText.equipped(state, 0x200).quantity)
	await press(KEY_F, 102)
	await _settle()
	expect(not game.dialogs.banner_chips.get_children().any(func(b: Button) -> bool: return b.text.begins_with("Here")), "no impossible shot at yourself")
	await press_pad(JOY_BUTTON_A)
	expect(game.input_router.input_kind() == "direction" and not state.answer_pending, "A cannot waste a shot on the hero")
	await press_pad(JOY_BUTTON_DPAD_LEFT)
	if not expect(game.dialogs.blocking_modal() is ConfirmDialog, "aiming along a friendly lane asks before firing"):
		await screenshot("missing-guard")
		return
	await screenshot("friendly-lane")
	await press_pad(JOY_BUTTON_B)
	expect(game.input_router.input_kind() == "direction", "cancel returns to aiming")
	await press_pad(JOY_BUTTON_B)
	await _settle()
	expect(state.status.turn() == turn and state.is_waiting_for_command(), "cancelling a protected shot costs nothing")
	var dagger := state.inventory.filter(func(i: Dictionary) -> bool: return ItemText.card_name(i) == "Dagger")
	if not expect(dagger.size() == 1, "dagger available"):
		return
	# Put the bow in the alternate slot before taking the dagger.
	mark()
	await type_text("x")
	await wait_for_command_prompt()
	await _settle()
	mark()
	game.input_router.execute_item(int(dagger[0].objectId), "wield")
	await wait_for_command_prompt()
	await _settle()
	turn = state.status.turn()
	var intent := CellActions.click_intent(state, nearby)
	expect(intent.id == "attack" and intent.label == "Attack with dagger", "the adjacent click uses the weapon in hand")
	expect(CellActions.click_intent(state, hero + Vector2i(4, 0)).id == "target", "distant enemies still offer ranged actions")
	await hover_cell(nearby)
	await _settle()
	await screenshot("dagger-ready")
	await click_cell(nearby, MOUSE_BUTTON_RIGHT)
	await _settle()
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "right click still offers all actions"):
		return
	expect(menu._buttons[0].get_meta("action") == "attack", "dagger first in menu")
	expect(menu._buttons.any(func(b: Button) -> bool: return b.get_meta("action") == "fire-target"), "arrows still accessible")
	var tile := WorldView.TILE * game.world.camera.zoom
	var stairs := Rect2(game.world.screen_of_cell(hero + Vector2i(6, 2)) - tile * 0.5, tile)
	expect(not menu._panel.get_global_rect().intersects(stairs), "the melee choices leave the descent visible")
	await screenshot("attack-options")
	var swap := _switch(menu)
	if not expect(swap != null and "Swap to bow" in swap.text, "the alternate is named beside attack choices"):
		return
	mark()
	await click_control(swap)
	await wait_for_command_prompt()
	await _settle()
	if not expect(game.hud.hand_label.text.contains("Bow") and state.map.hero == hero, "swap takes the bow in hand without attacking"):
		return
	await click_cell(nearby)
	await _settle()
	menu = game.dialogs.active as ContextMenu
	if not expect(menu != null, "a bow click offers choices"):
		return
	swap = _switch(menu)
	expect(not menu._panel.get_global_rect().intersects(stairs), "the ranged choices leave the same stairs visible")
	await screenshot("swap-to-dagger")
	if not expect(swap != null and "Swap to dagger" in swap.text and "1 turn" in swap.text, "choose a swap instead of bashing with the bow"):
		return
	mark()
	await click_control(swap)
	await wait_for_command_prompt()
	await _settle()
	expect(game.hud.hand_label.text.contains("Dagger") and state.status.turn() == turn + 2 and state.map.hero == hero, "each swap takes one turn without attacking")
	turn = state.status.turn()
	await screenshot("after-swap")
	mark()
	await click_cell(nearby)
	await wait_for_command_prompt(4)
	await _settle()
	expect(game.dialogs.active == null and state.map.hero == hero and state.status.turn() == turn + 1, "one click attacks once without moving or opening a menu")
	expect(int(ItemText.equipped(state, 0x200).quantity) == ammo, "no arrows spent")
	await screenshot("dagger-strike")


func _switch(menu: ContextMenu) -> Button:
	for button in menu._buttons:
		if button.get_meta("action") == "swap-weapon":
			return button
	return null


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
