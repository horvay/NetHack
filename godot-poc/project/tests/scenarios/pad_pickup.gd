extends Scenario
## The floor menu should land on the named action. Split a stack and
## take it from the ground, using the visible controller prompts.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Liriel-Mon-Hum-Fem-Neu", "ground/pickup-pile-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	await press_pad(JOY_BUTTON_B)
	var bar := game.hud.action_bar
	await screenshot("floor-options")
	expect(bar._pad_action.get("id") == "pickup" and not bar.keycaps.search.visible, "only pickup has the primary button")
	expect(not game.hud.pile_peek.visible or not "Drag" in game.hud.pile_peek._tip.text, "the floor preview follows the controller")
	await press_pad(JOY_BUTTON_LEFT_STICK)
	var menu := game.dialogs.active as ContextMenu
	var focus := get_viewport().gui_get_focus_owner()
	await screenshot("food-focus")
	if not expect(menu != null and focus != null and focus.get_meta("action", "") == "eat-floor", "L3 highlights the food action"):
		return
	await press_pad(JOY_BUTTON_B)
	await press_pad(JOY_BUTTON_A)
	var floor_view := game.dialogs.active as ContainerScreen
	if not expect(floor_view != null, "A opens the three stacks"):
		return
	for i in 3:
		var row := get_viewport().gui_get_focus_owner() as ItemRow
		if row and row.quantity_spin.visible and row.quantity_spin.max_value == 3:
			var id := int(row.item.objectId)
			await press_pad(JOY_BUTTON_LEFT_SHOULDER)
			expect(row.quantity_spin.value == 2 and floor_view._amounts.get(id) == 2, "the bumper marks two arrows")
			expect("LB" in floor_view._status.text and "Pick up 2" in floor_view._status.text, "count and controls are visible")
			await screenshot("two-arrows")
			await press_pad(JOY_BUTTON_RIGHT_SHOULDER)
			expect(row.quantity_spin.value == 3 and not floor_view._amounts.has(id), "the whole stack can be restored")
			await press_pad(JOY_BUTTON_LEFT_SHOULDER)
			expect(game.state.status.turn() == turn, "setting quantities never spends time")
			await press_pad(JOY_BUTTON_X, 0.8)
			await screenshot("one-left")
			var arrows := game.state.inventory.filter(func(item: Dictionary) -> bool: return ItemText.display_name(item).contains("arrow"))
			expect(arrows.size() == 1 and arrows[0].quantity == 2, "the engine moved two arrows")
			return
		await press_pad(JOY_BUTTON_DPAD_DOWN)
	await screenshot("no-focus")
	fail("The arrow stack was out of reach")
