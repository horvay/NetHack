extends Scenario
## Two unidentified amulets, two identical decisions. Lore is free,
## restores the correct focus and never identifies the real effect.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Rowan-Val-Hum-Fem-Law", "equipment/veiled-charms")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	await press_pad(JOY_BUTTON_X)
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack._slots.size() == 2, "two unknown amulets"):
		return
	var original := pack.selected
	await press_pad(JOY_BUTTON_A)
	if not expect(_focused("Action_puton"), "A moves to Put on without wearing the item"):
		await screenshot("first")
		return
	await screenshot("amulet")
	await press_pad(JOY_BUTTON_DPAD_UP)
	expect(_focused("Pin"), "Up reaches the first tool")
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	if not expect(_focused("Lore"), "Right stays on the item and reaches Read lore"):
		await screenshot("where")
		return
	await screenshot("lore")
	await press_pad(JOY_BUTTON_A, 0.6)
	if not expect(game.dialogs.active is TextWindowDialog, "read the real lore page"):
		await screenshot("missing")
		return
	await screenshot("reader")
	await press_pad(JOY_BUTTON_B, 0.5)
	expect(game.dialogs.active == pack and _focused("Lore") and pack.selected == original, "return to the same item and control")
	await screenshot("return")
	await press_pad(JOY_BUTTON_B)
	var risk := ""
	for index in 2:
		if index == 1:
			await press_pad(JOY_BUTTON_DPAD_RIGHT)
		expect(not pack.selected.semanticKnown and pack.selected == pack._slots[index].item, "unchanged appearance without identification")
		await press_pad(JOY_BUTTON_A)
		await press_pad(JOY_BUTTON_A)
		var guard := game.dialogs.blocking_modal() as ConfirmDialog
		if not expect(guard != null, "asks before equipping an unidentified amulet"):
			await screenshot("unguarded")
			return
		if index == 0:
			risk = guard.subtitle_label.text
			await screenshot("risk")
			expect(pack._status.self_modulate.a == 0, "the put-on shortcut disappears while A means cancel")
		expect(guard.subtitle_label.text == risk and "choke" in risk, "no secret information in the warning")
		await press_pad(JOY_BUTTON_B)
		expect(game.dialogs.active == pack and not game.dialogs.blocking_modal() and pack._status.self_modulate.a == 1, "declining restores the active pack controls")
		await press_pad(JOY_BUTTON_B)
	expect(game.state.status.turn() == turn and pack.gear.item_in("amulet").is_empty(), "all viewing and cancellations cost zero turns")
	pack._equip("amulet", original)
	await get_tree().create_timer(0.32).timeout
	expect(game.dialogs.blocking_modal() is ConfirmDialog, "the equipment slot has the same protection")
	await press_pad(JOY_BUTTON_B)
	expect(game.state.status.turn() == turn and pack.gear.item_in("amulet").is_empty(), "cancelling leaves the slot empty")


func _focused(name: String) -> bool:
	var owner := get_viewport().gui_get_focus_owner()
	return owner != null and owner.name == name
