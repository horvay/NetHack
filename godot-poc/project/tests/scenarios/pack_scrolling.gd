extends Scenario
## Reach offscreen pack letters without a scroll wheel or a keyboard.
## A drag that crosses the scroll edge onto a shortcut stays local.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Tala-Wiz-Hum-Fem-Neu", "1001")
	await press(KEY_ESCAPE)
	await _settle()
	await click_control(game.hud.action_bar._buttons.inventory)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack._slots.size() == 13 and pack._grid.columns == 2, "the full Wizard pack in two columns"):
		return
	var since := events.size()
	var turn := game.state.status.turn()
	var cloak := pack._slots[1].get_child(0) as Label
	expect(cloak.get_line_count() == 2 and cloak.get_visible_line_count() == 2, "the entire cloak name can be read")
	var area := pack._pack.get_global_rect()
	expect(area.encloses(pack._slots[5].get_global_rect()), "the compact pack shows three complete rows before scrolling")
	var item := pack._slots[0].item
	var other := pack._slots[-1].item
	var from := pack._slots[0].get_global_rect().get_center()
	var to := Vector2(from.x, area.end.y - 12.0)
	await screenshot("top")
	expect(pack._pack.scroll_vertical == 0 and area.encloses(pack._slots[0].get_global_rect()), "all of the initial selection is visible")
	await drag_to(from, to)
	await _wait_scroll(pack, true)
	await screenshot("holding-at-bottom")
	expect(pack._slots[-1].swap_target and "a ↔ m" in pack._status.text, "the visual hint targets the last tile")
	expect(pack._slots[-1].get_global_rect().has_point(to), "last tile scrolled to the mouse")
	expect(commands_run(0, since).is_empty(), "no action while held")
	mark()
	await release_drag(to)
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.quick_items.find_item(int(item.objectId)).get("selector") == other.selector, "first item now has the last letter")
	expect(game.quick_items.find_item(int(other.objectId)).get("selector") == item.selector, "last item now has the first letter")
	expect(game.state.status.turn() == turn, "#adjust costs no turn")
	if not expect(game.dialogs.active == pack, "the pack stayed open"):
		return
	var bottom := pack._slots[-1]
	pack._pack.ensure_control_visible(bottom)
	await _settle()
	from = bottom.get_global_rect().get_center()
	to = Vector2(from.x, area.position.y + 16.0)
	await drag_to(from, to)
	await _wait_scroll(pack, false)
	await screenshot("holding-at-top")
	var pin := pack.quick_bar.buttons[4].get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = _window_point(pin)
	motion.global_position = motion.position
	motion.relative = _window_point(pin) - _window_point(to)
	motion.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(motion)
	await _settle()
	await release_drag(pin)
	await _settle()
	expect(game.quick_items.ids[4] == int(bottom.item.objectId) and pack._pack.scroll_vertical == 0, "pinning after scrolling up worked")
	await click_at(pack._slots[0].get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await _settle()
	if expect(is_instance_valid(pack._popup), "context actions opened"):
		expect(get_viewport().get_visible_rect().encloses(pack._popup.get_global_rect()), "the pointer menu fits")
		await screenshot("pointer-menu")
		await click_control(pack._search)
		await _settle()
		expect(not is_instance_valid(pack._popup), "clicking outside the menu closed it")
	await type_text("cloak")
	await _settle()
	expect(pack._slots.size() == 1 and pack._slots[0].item.objectId == cloak_id(), "filter returns just the cloak")
	expect("Swapping" not in pack._status.text, "filtering clears old swap messages")
	await screenshot("filter")
	await type_text("x")
	await _settle()
	var clear := pack._detail.find_child("ClearFilters", true, false) as Button
	if not expect(pack._slots.is_empty() and clear != null, "an empty search offers to show all items"):
		return
	await screenshot("no-results")
	await click_control(clear)
	await _settle()
	expect(pack._slots.size() == 13 and not pack.selected.is_empty() and pack._search.text == "" and pack.category == "all", "one click restores the whole pack and selection")
	# Search can retain the previous choice if it also matches. Moving out
	# of the search field should never focus one result and act on another.
	await press(KEY_F, 0, false, true)
	await type_text("ring")
	await _settle()
	if not expect(pack._slots.size() == 2, "the search finds both rings"):
		return
	await press(KEY_DOWN)
	await press(KEY_RIGHT)
	expect(pack._slots[1].has_focus() and pack.selected == pack._slots[1].item, "focus and actions move together to the second ring")
	await press(KEY_F, 0, false, true)
	await press(KEY_ENTER)
	expect(pack._slots[0].has_focus() and pack.selected == pack._slots[0].item, "Enter in search selects and focuses the first ring")
	expect(game.state.status.turn() == turn, "organizing is free")


func cloak_id() -> int:
	for item in game.state.inventory:
		if "cloak" in ItemText.display_name(item).to_lower():
			return int(item.objectId)
	return -1


func _wait_scroll(pack: InventoryScreen, down: bool) -> void:
	var bar := pack._pack.get_v_scroll_bar()
	var deadline := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < deadline:
		if pack._pack.scroll_vertical >= bar.max_value - bar.page - 1.0 if down else pack._pack.scroll_vertical == 0:
			return
		await get_tree().process_frame
	fail("held near %s, got %d of %d" % ["bottom" if down else "top", pack._pack.scroll_vertical, roundi(bar.max_value - bar.page)])


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
