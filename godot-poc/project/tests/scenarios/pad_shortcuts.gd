extends Scenario
## Real controller events drive the quick items. A held analog control
## must not spill out of the choice or aim into a walking command.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.apply_ui_scale()
	await start_fixture("Ari-Val-Hum-Fem-Law", "equipment/aimed-shortcuts")
	await press(KEY_ESCAPE)
	await _settle()
	var turn := game.state.status.turn()
	var start := game.state.map.hero
	var since := events.size()
	await _trigger()
	var menu := game.dialogs.active as QuickItemMenu
	if not expect(menu != null and menu.buttons[0].has_focus(), "LT opens Quick items with the first shortcut selected"):
		return
	await screenshot("fire")
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	if not expect(menu.buttons[1].has_focus() and menu._detail.text.contains("digging"), "D-pad previews the wand from its visible description"):
		return
	await screenshot("wand")
	await press_pad(JOY_BUTTON_X)
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack.selected.get("objectId") == game.quick_items.ids[1], "X inspects the highlighted shortcut"):
		return
	expect(get_viewport().gui_get_focus_owner() is InventorySlot, "inspection focuses the chosen item")
	await screenshot("inspect")
	expect(pack._detail.get_global_rect().end.y <= pack._detail_scroll.get_global_rect().end.y, "all wand actions fit at maximum interface size")
	await press_pad(JOY_BUTTON_A)
	expect(get_viewport().gui_get_focus_owner().name == "Action_zap", "A goes to the action without using it")
	expect(pack._item_header.visible and pack._item_header.get_global_rect().end.y <= pack._detail_scroll.get_global_rect().position.y, "the wand stays in view above its actions")
	expect("Zap" in pack._status.text and "Back" in pack._status.text and pack._close_button.text == "Close", "the hints describe activation and returning to the grid")
	await screenshot("action")
	await press_pad(JOY_BUTTON_DPAD_UP)
	if not expect(get_viewport().gui_get_focus_owner().name == "Pin" and "Unpin" in pack._status.text, "the last pack action can remove the pin"):
		await screenshot("pin-focus")
		return
	await press_pad(JOY_BUTTON_A)
	expect("Pin shortcut" in pack._status.text and game.quick_items.item_at(1).is_empty(), "the hint changes even though focus stays put")
	await press_pad(JOY_BUTTON_A)
	expect("Unpin" in pack._status.text and game.quick_items.ids[1] == pack.selected.objectId, "pinning immediately offers Unpin")
	await screenshot("repinned")
	await press_pad(JOY_BUTTON_B)
	expect(get_viewport().gui_get_focus_owner() is InventorySlot, "B steps back into the pack")
	await press_pad(JOY_BUTTON_B)
	await _trigger()
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	menu = game.dialogs.active as QuickItemMenu
	if not expect(menu != null and menu.buttons[2].has_focus() and menu._detail.text.contains("slot 3"), "empty shortcuts offer assignment"):
		return
	expect(menu.subtitle_label.text.ends_with("Assign"), "A offers assignment when the shortcut is empty")
	await screenshot("empty")
	await press_pad(JOY_BUTTON_A)
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack._pick_quick == 2, "A assigns an empty slot"):
		return
	if not expect(get_viewport().gui_get_focus_owner() is InventorySlot, "assignment starts in the pack"):
		return
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	if not expect(ItemText.display_name(pack.selected).contains("light"), "moving the selection previews the wand of light"):
		return
	expect(pack._close_button.text == "Close" and "Cancel" in pack._status.text, "B only advertises cancellation while choosing a shortcut")
	expect(pack.quick_bar.preview_item.objectId == pack.selected.objectId and game.quick_items.item_at(2).is_empty(), "the preview follows focus without assigning anything")
	await screenshot("assign")
	await press_pad(JOY_BUTTON_A)
	expect(ItemText.display_name(game.quick_items.item_at(2)).contains("light"), "A pins the wand without zapping it")
	await screenshot("pinned")
	await press_pad(JOY_BUTTON_B)
	await _trigger()
	await _axis(JOY_AXIS_LEFT_X, 1.0)
	await press_pad(JOY_BUTTON_B)
	await _settle()
	await _axis(JOY_AXIS_LEFT_X, 0.0)
	expect(commands_run(0, since).is_empty() and game.state.map.hero == start and game.state.status.turn() == turn, "no movement, commands or turns while inspecting and canceling with the stick held")
	await _trigger()
	await press_pad(JOY_BUTTON_A)
	if not expect(game.state.request.get("kind") == "direction" and not game.dialogs.owns_input(), "A on Fire asks for a direction"):
		return
	await _trigger()
	expect(game.state.request.get("kind") == "direction" and not game.dialogs.owns_input(), "the trigger cannot replace a direction prompt")
	expect("May fire several" in game.dialogs._pad_hint and "Stick or D-pad" in game.dialogs._pad_hint, "aim shows the possible volley and the controls that fire it")
	var labels := game.dialogs.banner_chips.get_children().map(func(button: Button) -> String: return button.text)
	expect("Ceiling  LB" in labels and "Floor  RB" in labels, "directions above and below cannot be confused with north and south")
	expect(not game.hud.action_bar.keycaps.search.visible and not game.hud.action_bar.keycaps.inventory.visible, "only active aiming controls show pad badges")
	await screenshot("aim")
	mark()
	await _axis(JOY_AXIS_LEFT_X, 1.0)
	await wait_for_command_prompt()
	await _settle()
	await _settle()
	await _axis(JOY_AXIS_LEFT_X, 0.0)
	expect(game.state.status.turn() == turn + 1 and game.state.map.hero == start, "one shot and no movement from a held stick")
	expect(int(game.quick_items.item_at(0).get("quantity", 0)) == 11, "the quiver lost one arrow")
	expect(game.hud.action_bar.keycaps.search.visible and game.hud.action_bar.keycaps.inventory.visible, "the map actions return after aiming")
	await screenshot("fired")
	await _axis(JOY_AXIS_LEFT_X, 1.0)
	await _axis(JOY_AXIS_LEFT_X, 0.0)
	await _settle()
	expect(game.state.map.hero == start + Vector2i.RIGHT, "a fresh tilt walks normally")


func _trigger() -> void:
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.88)
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.55)
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.82)
	await _axis(JOY_AXIS_TRIGGER_LEFT, 0.0)
	await _settle()


func _axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
