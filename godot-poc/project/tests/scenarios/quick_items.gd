extends Scenario
## Pin by clicking a vacant slot, cancel an assignment, use the shortcut
## after an equipment change and keep keys out of real game prompts.


func run() -> void:
	app.settings.number_pad = true
	await start_fixture("Light-Val-Hum-Fem-Law", "equipment/full-kit-wielded-lamp")
	await press(KEY_ESCAPE)
	await _settle()
	var turn := game.state.status.turn()
	var bar := game.hud.action_bar.quick
	var lamp := _lamp()
	var cold := ItemText.icon(lamp, game.state)
	expect(cold != null and cold.resource_path.ends_with("/lamp.png"), "a cold oil lamp has an empty chimney")
	# Unknown lamps with different glyphs must still look identical, in
	# both public states. Nicknames cannot expose a hidden type.
	for light in [false, true]:
		var unknown := {"char": "(", "semanticKind": "object", "semanticKnown": false, "semanticAppearance": "lamp",
			"displayName": "a lamp called favorite" + (" (lit)" if light else "")}
		for name in ["oil lamp", "magic lamp"]:
			unknown.semanticName = name
			var asset := TileResolver.shared().asset_for_cell(unknown)
			expect(asset == ("lamp-lit" if light else "lamp"), "unidentified lamp only shows the public flame state")
	var id := int(lamp.get("objectId", 0))
	var index := game.quick_items.ids.find(id)
	if not expect(game.state.number_pad and id > 0 and index >= 0, "an oil lamp shortcut with number pad enabled"):
		return
	var since := events.size()
	await click_at(bar.buttons[index].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack.selected.objectId == id, "the map shortcut opens its own details"):
		return
	await click_at(pack.quick_bar.buttons[index].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _settle()
	expect(not game.quick_items.ids.has(id), "right click in the pack unpins")
	expect(not pack._slots.any(func(s: InventorySlot) -> bool: return s.item.objectId == id and s.pinned), "the old pin disappears immediately")
	await press(KEY_ESCAPE)
	await _settle()
	await click_control(bar.buttons[4])
	await _settle()
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack.quick_bar.target == 4, "empty quick slot asks for an item"):
		return
	await screenshot("choose-quick-item")
	await press(KEY_ESCAPE)
	expect(game.dialogs.active == pack and pack.quick_bar.target == -1, "Esc cancels only the assignment")
	await click_control(pack.quick_bar.buttons[4])
	await _settle()
	var tile: InventorySlot
	for candidate in pack._slots:
		if int(candidate.item.objectId) == id:
			tile = candidate
	if not expect(tile != null, "the lamp is offered"):
		return
	await click_control(tile, true)
	await _settle()
	expect(game.quick_items.ids[4] == id and game.dialogs.active == pack and pack.quick_bar.target == -1, "the shortcut holds the lamp")
	expect(commands_run(0, since).is_empty() and game.state.status.turn() == turn, "a double click to assign never also uses")
	expect(tile.pinned and pack.quick_bar.inspected_id == id, "the pack and the inspected shortcut point to the same lamp")
	expect(pack.quick_bar.buttons[4].get_theme_stylebox("normal").border_color == UiTheme.GOLD, "the selected lamp highlights its new shortcut")
	await screenshot("lamp-pinned")
	await click_control(pack.get_meta("safe_focus"))
	await _settle()
	mark()
	await press(KEY_F7)
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(ItemText.display_name(_lamp()).contains("(lit)"), "F7 lit the lamp")
	expect(QuickItems.verb(ItemActions.primary(_lamp(), game.state)) == "Snuff", "the HUD action changes with the lamp")
	var burning := ItemText.icon(_lamp(), game.state)
	expect(burning != cold and burning.resource_path.ends_with("/lamp-lit.png"), "lighting the lamp adds the flame")
	await screenshot("lamp-on")
	await type_text("o")
	await _settle()
	if not expect(game.state.request.get("kind") == "direction", "Open asks where"):
		return
	since = events.size()
	await press(KEY_F7)
	await click_control(bar.buttons[4])
	await _settle()
	expect(commands_run(0, since).is_empty() and game.state.request.get("kind") == "direction", "quick items never answer a direction question")
	var cancel: Button
	for button in game.dialogs.banner_chips.get_children():
		if button is Button and button.text.begins_with("Cancel"):
			cancel = button
	if not expect(cancel != null, "there is a cancel button"):
		return
	mark()
	await click_control(cancel)
	await wait_for_command_prompt(4.0)
	await _settle()
	mark()
	await click_control(bar.buttons[4])
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(not ItemText.display_name(_lamp()).contains("(lit)") and game.state.status.turn() == turn + 2, "one click snuffs the lamp and the prompt cost no extra turns")
	expect(ItemText.icon(_lamp(), game.state) == cold, "snuffing the lamp restores the empty chimney")
	await screenshot("lamp-off")
	await _recover_lamp(id)


func _recover_lamp(id: int) -> void:
	var drop := "d" + char(int(_lamp().selector))
	mark()
	game.send_keys(drop)
	await wait_for_command_prompt()
	await _settle()
	if not expect(game.quick_items.ids[4] == 0, "the dropped lamp frees F7"):
		return
	mark()
	await type_text("S")
	await wait_for_named("shim_yn_function")
	await type_text("y")
	await wait_for_game_end()
	await _settle()
	var saved := session.catalog().saves().filter(func(s: Dictionary) -> bool: return s.name == "Light")
	if not expect(saved.size() == 1, "saved with the lamp on the floor"):
		return
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	mark()
	game = app.continue_game(saved[0])
	await wait_for_command_prompt()
	await _settle()
	var turn := game.state.status.turn()
	mark()
	await type_text(",")
	await wait_for_command_prompt()
	await _settle()
	expect(game.quick_items.ids[4] == id and game.state.status.turn() == turn + 1, "the recovered lamp returns to F7 after a restore")
	await screenshot("lamp-recovered")
	mark()
	game.send_keys("d" + char(int(_lamp().selector)))
	await wait_for_command_prompt()
	await _settle()
	var other := int(ItemText.equipped(game.state, 0x200).get("objectId", 0))
	if not expect(other > 0, "the hero can put the quiver on F7"):
		return
	game.quick_items.assign(4, other)
	mark()
	await type_text(",")
	await wait_for_command_prompt()
	await _settle()
	expect(not _lamp().is_empty() and not game.quick_items.ids.has(id) and game.quick_items.ids[4] == other, "a replacement pin takes priority")
	await screenshot("kept-pin")


func _lamp() -> Dictionary:
	for item in game.state.inventory:
		if ItemText.display_name(item).contains("lamp"):
			return item
	return {}


func _settle() -> void:
	await get_tree().create_timer(0.35).timeout
