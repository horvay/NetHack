extends Scenario
## No diagonal jumps out of a nearly empty backpack.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Ash-Ran-Hum-Fem-Neu", "equipment/archer-lane")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.3).timeout
	var turn := game.state.status.turn()
	await press_pad(JOY_BUTTON_X)
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack._slots.size() <= pack._grid.columns, "one pack row"):
		return
	var start := get_viewport().gui_get_focus_owner() as InventorySlot
	if not expect(start != null and start.item == pack.selected, "first stack selected"):
		return
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	expect(pack.floor_strip.manage.has_focus() and "Pick up & drop" in pack._status.text, "Down goes to the floor panel below the grid")
	await screenshot("floor-control")
	await press_pad(JOY_BUTTON_DPAD_UP)
	expect(start.has_focus() and pack.selected == start.item, "Up returns to the same stack")
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	var second := get_viewport().gui_get_focus_owner() as InventorySlot
	if not expect(second != null and second != start and pack.selected == second.item, "Right changes stacks"):
		return
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	await press_pad(JOY_BUTTON_DPAD_UP)
	expect(second.has_focus() and pack.selected == second.item, "Up remembers the new column")
	await screenshot("back-in-pack")
	await press_pad(JOY_BUTTON_A)
	expect(pack._detail.is_ancestor_of(get_viewport().gui_get_focus_owner()), "A enters the item actions")
	await press_pad(JOY_BUTTON_B)
	expect(second.has_focus(), "B returns to the last selected stack")
	await press_pad(JOY_BUTTON_B)
	expect(not game.dialogs.owns_input() and game.state.status.turn() == turn, "no inventory actions or spent turns")
