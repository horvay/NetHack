extends Scenario
## A new Ranger should be able to conserve arrows with a single shot.
## Aiming still uses the same friendly-fire and line checks.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await _check_shot(false)
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await _check_shot(true)


func _check_shot(number_pad: bool) -> void:
	app.settings.number_pad = number_pad
	if number_pad:
		app.settings.ui_scale = 1.5
		app.apply_ui_scale()
	await start_fixture("Liriel-Ran-Elf-Fem-Cha", "equipment/aimed-shortcuts")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	var bar := game.hud.action_bar.quick
	expect("May use several" in bar.buttons[0].tooltip_text, "the shortcut indicates a possible volley")
	for i in 2:
		await click_at(bar.buttons[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
		await get_tree().create_timer(0.35).timeout
		var pack := game.dialogs.active as InventoryScreen
		if not expect(pack != null, "inspected the quiver"):
			return
		var one := pack._detail.find_child("Action_fire-one", true, false) as Button
		if i == 0:
			await screenshot("larger-buttons" if number_pad else "shot-choice")
		if not expect(one != null and one.is_visible_in_tree(), "the arrow stack offers a single shot"):
			return
		mark()
		await click_control(one)
		await get_tree().create_timer(0.4).timeout
		if i == 0 and not number_pad:
			await hover_cell(game.state.map.hero + Vector2i.RIGHT)
			await screenshot("aim")
		if not expect(game.state.request.get("kind") == "direction" and game.input_router.direction_verb == "Fire" and "Fire one" in game.dialogs.banner_label.text, "aiming names the single shot"):
			return
		mark()
		await click_cell(game.state.map.hero + Vector2i.RIGHT, MOUSE_BUTTON_RIGHT if i == 0 else MOUSE_BUTTON_LEFT)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.4).timeout
		var ammo := ItemText.equipped(game.state, 0x200)
		expect(ammo.get("quantity") == 12 - i and game.state.status.turn() == turn + i, "cancel costs nothing and the shot uses exactly one arrow and one turn")
	await screenshot("number-pad-shot" if number_pad else "eleven-left")
	await _bow(number_pad)


func _bow(number_pad: bool) -> void:
	var state := game.state
	var bow := ItemText.equipped(state, 0x100)
	var turn := state.status.turn()
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.35).timeout
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and ItemActions.primary(bow, state).id == "fire", "the equipped bow fires the readied arrows"):
		return
	var bow_tile: InventorySlot
	for tile in pack._slots:
		if int(tile.item.get("wornMask", 0)) & 0x100:
			bow_tile = tile
	if not expect(bow_tile != null, "the pack shows the wielded bow"):
		return
	await click_control(bow_tile)
	var toss := pack._detail.find_child("Action_throw", true, false) as Button
	if not number_pad:
		await screenshot("bow")
	expect(toss != null and toss.text == "Throw bow…", "throwing the bow itself is explicit")
	await click_control(pack.gear.buttons["mainHand"])
	var one := pack._detail.find_child("Action_fire-one", true, false) as Button
	await screenshot("bow-large" if number_pad else "bow-controls")
	if not expect(one != null and one.is_visible_in_tree(), "a single shot is available on the equipped bow"):
		return
	await click_control(one)
	await get_tree().create_timer(0.4).timeout
	if not expect(state.request.get("kind") == "direction" and game.input_router.direction_verb == "Fire", "the weapon opens aim"):
		return
	mark()
	await click_cell(state.map.hero + Vector2i.RIGHT, MOUSE_BUTTON_RIGHT)
	await wait_for_command_prompt()
	expect(ItemText.equipped(state, 0x200).get("quantity") == 11 and state.status.turn() == turn, "cancel keeps the arrows and the turn")
	expect(ItemText.equipped(state, 0x100).get("objectId") == bow.objectId, "cancel keeps the bow in hand")
	if number_pad:
		return
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.35).timeout
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null, "pack opens after a canceled shot"):
		return
	await click_control(pack.gear.buttons["quiver"])
	mark()
	await click_control(pack._detail.find_child("RemoveGear", true, false))
	await wait_for_command_prompt()
	await get_tree().create_timer(0.35).timeout
	await click_control(pack.gear.buttons["mainHand"])
	var replacements := pack._detail.get_children().filter(func(row: Node) -> bool: return row is ItemRow and row.has_meta("equip"))
	expect(not replacements.any(func(row: ItemRow) -> bool: return "arrow" in ItemText.display_name(row.item)), "compatible arrows are never offered as replacements for the bow")
	await screenshot("empty-quiver")
	var ready := pack._detail.find_child("Action_ready-ammo", true, false) as Button
	if not expect(ready != null and ItemActions.primary(bow, state).id == "ready-ammo", "empty bow offers to choose ammunition"):
		return
	await click_control(ready)
	await screenshot("choose-ammo")
	if not expect(not state.is_waiting_for_command() and state.request.get("kind") != "direction", "choosing ammo opens the quiver prompt"):
		return
	mark()
	await press(KEY_ESCAPE)
	await wait_for_command_prompt()
	expect(ItemText.equipped(state, 0x100).get("objectId") == bow.objectId and ItemText.equipped(state, 0x200).is_empty(), "cancel leaves the bow equipped and quiver empty")
