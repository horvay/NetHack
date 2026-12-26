extends Scenario
## Move between a gear slot and its actions without crossing the pack and
## changing the selection. Only an explicit action changes equipment.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Halla-Val-Hum-Fem-Law", "1001")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.3).timeout
	var turn := game.state.status.turn()
	var since := events.size()
	await press_pad(JOY_BUTTON_X)
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and get_viewport().gui_get_focus_owner() is InventorySlot, "X focuses the pack"):
		return
	var shield: Button = pack.gear.buttons["armor.shield"]
	var id := int(pack.gear.item_in("armor.shield").get("objectId", 0))
	await press_pad(JOY_BUTTON_DPAD_LEFT)
	for step in 5:
		if shield.has_focus():
			break
		await press_pad(JOY_BUTTON_DPAD_DOWN)
	if not expect(id > 0 and shield.has_focus(), "the D-pad reaches the worn shield"):
		await screenshot("navigation")
		return
	await press_pad(JOY_BUTTON_A)
	if not expect(_row_is(id) and pack.selected_slot == "armor.shield", "A goes straight to the shield, ready to inspect"):
		await screenshot("open-slot")
		return
	expect("A  Inspect" in pack._status.text, "a worn row opens the item")
	await screenshot("shield")
	await press_pad(JOY_BUTTON_B)
	if not expect(shield.has_focus() and game.dialogs.active == pack, "B returns to the same slot"):
		return
	await press_pad(JOY_BUTTON_A)
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	var remove := pack._detail.find_child("RemoveGear", true, false) as Button
	if not expect(remove != null and remove.has_focus(), "one press down reaches Take off"):
		return
	await screenshot("take-off")
	expect(game.state.status.turn() == turn and commands_run(0, since).is_empty(), "browsing spent no turns")
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	if not expect(shield.has_focus() and pack.gear.item_in("armor.shield").is_empty(), "the shield is off and the slot still has focus"):
		return
	await press_pad(JOY_BUTTON_A)
	if not expect(_row_is(id), "an empty slot offers the matching shield from the pack"):
		return
	expect("A  Equip" in pack._status.text and "B  Back" in pack._status.text, "the previous result leaves room for the new controls")
	await screenshot("replace")
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	if not expect(shield.has_focus() and pack.gear.item_in("armor.shield").get("objectId") == id, "the same shield is back on"):
		return
	var ring := shield.get_theme_stylebox("focus") as StyleBoxFlat
	expect(ring.border_color == UiTheme.TEAL and ring.border_width_top >= 3, "focus stays visible against equipped gold")
	await screenshot("equipped")
	await press_pad(JOY_BUTTON_A)
	await press_pad(JOY_BUTTON_A)
	expect(get_viewport().gui_get_focus_owner() is InventorySlot and pack.selected.get("objectId") == id, "inspect jumps to the actual shield in the grid")
	await press_pad(JOY_BUTTON_B)
	expect(not game.dialogs.owns_input(), "B leaves the pack")


func _row_is(id: int) -> bool:
	var row := get_viewport().gui_get_focus_owner() as ItemRow
	return row != null and row.item.get("objectId") == id
