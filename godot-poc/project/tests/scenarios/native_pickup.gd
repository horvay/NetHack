extends Scenario
## The native picker can appear in place of the usual floor screen when
## NetHack discovers another item or asks about shop goods.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	# A Monk's innate speed can fit both commands in a single turn.
	await start_fixture("Liriel-Val-Hum-Fem-Neu", "ground/pickup-pile-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	await press_pad(JOY_BUTTON_B)
	var menu := await _open_pickup()
	if not expect(menu != null and menu._pickup and menu.rows.size() == 3, "the game offers three stacks"):
		return
	await screenshot("pickup-list")
	if not expect("X  Pick up" in menu.subtitle_label.text and menu._confirm_button.disabled, "controller actions, nothing selected yet"):
		return
	var arrows: ItemRow
	for index in 3:
		var focused := get_viewport().gui_get_focus_owner() as ItemRow
		if focused and focused.stack_size == 3:
			arrows = focused
			break
		await press_pad(JOY_BUTTON_DPAD_DOWN)
	if not expect(arrows != null and arrows.quantity_spin.visible, "the D-pad reaches the stack and its amount"):
		return
	await press_pad(JOY_BUTTON_LEFT_SHOULDER)
	expect(arrows.selected and arrows.chosen_quantity() == 2 and not menu._confirm_button.disabled, "LB selects two arrows")
	expect(menu._summary.text == "2 items", "the count represents the arrows, not the number of rows")
	await screenshot("two-arrows")
	mark()
	await press_pad(JOY_BUTTON_X)
	await wait_for_command_prompt(4)
	if not expect(_carried("arrow") == 2 and game.state.status.turn() == turn + 1, "X picks up just two arrows in one turn"):
		return
	menu = await _open_pickup()
	if not expect(menu != null, "the remaining items open again"):
		return
	var ration: ItemRow
	var dagger: ItemRow
	for row in menu.rows:
		if "food ration" in str(row.item.text):
			ration = row
		elif "dagger" in str(row.item.text):
			dagger = row
	if not expect(ration != null and dagger != null, "two other stacks remain"):
		return
	await click_control(ration)
	await get_tree().create_timer(0.3).timeout
	expect(ration.selected and "Double-click" in menu.subtitle_label.text, "click selects and switches the device hint")
	await screenshot("another-stack")
	mark()
	await click_control(dagger, true)
	await wait_for_command_prompt(4)
	expect(_carried("dagger") == 1 and _carried("food ration") == 0 and _carried("arrow") == 2, "double-click picks up only the intended row")
	expect(game.state.status.turn() == turn + 2, "one turn per pickup")
	await screenshot("picked-up")


func _open_pickup() -> MenuDialog:
	mark()
	game.send_keys(",")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "shim_select_menu", "a menu")
	await get_tree().create_timer(0.4).timeout
	return game.dialogs.active as MenuDialog


func _carried(word: String) -> int:
	var quantity := 0
	for item in game.state.inventory:
		if word in ItemText.display_name(item).to_lower():
			quantity += int(item.get("quantity", 1))
	return quantity
