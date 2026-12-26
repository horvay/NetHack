extends Scenario
## Never fire, drop or spend a turn after cancelling a drag. Other input
## during the gesture can't move the hero or start a second action.


func run() -> void:
	await start_fixture("Dawn-Val-Hum-Fem-Law", "equipment/aimed-shortcuts")
	await press(KEY_ESCAPE)
	await _settle()
	var start := game.state.map.hero
	var turn := game.state.status.turn()
	var since := events.size()
	var id: int = game.quick_items.ids[0]
	await type_text("i")
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "pack opens"):
		return
	var tile := pack._slots[1]
	var floor_point := pack.floor_strip.items.get_global_rect().get_center()
	await drag_to(tile.get_global_rect().get_center(), floor_point)
	if not expect(get_viewport().gui_is_dragging(), "a drop gesture is in progress"):
		return
	await press(KEY_D, 100)
	expect(get_viewport().gui_is_dragging() and game.dialogs.active == pack, "a key cannot also drop the selection")
	await press(KEY_ESCAPE)
	await release_drag(floor_point)
	await _settle()
	if not expect(game.dialogs.active == pack and not get_viewport().gui_is_dragging() and pack._drag_hint.is_empty(), "Esc cancels only the gesture"):
		return
	await screenshot("pack-intact")
	await press(KEY_ESCAPE)
	await _settle()
	var from := game.hud.action_bar.quick.buttons[0].get_global_rect().get_center()
	var to := game.world.screen_of_cell(start + Vector2i.RIGHT * 2)
	for cancel in ["keyboard", "mouse", "pad"]:
		await drag_to(from, to)
		await _settle()
		expect(get_viewport().gui_is_dragging() and game.world.compass.visible and not game.hud.level_banner.visible, "aim preview before " + cancel)
		expect(not game.hud.action_bar._context_box.visible and "cancel" in game.hud.action_bar._tip.text, "aim replaces nearby actions with cancellation")
		if cancel == "keyboard":
			await screenshot("aim-preview")
			await press(KEY_LEFT)
			await press(KEY_ESCAPE)
		elif cancel == "mouse":
			await click_at(to, MOUSE_BUTTON_RIGHT)
		else:
			for index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_B]:
				for down in [true, false]:
					var event := InputEventJoypadButton.new()
					event.button_index = index
					event.pressed = down
					Input.parse_input_event(event)
					await get_tree().process_frame
		await release_drag(to)
		expect(game.hud.action_bar._context_box.visible and game.hud.action_bar.here.visible, "releasing restores nearby actions")
		await _settle()
		expect(not get_viewport().gui_is_dragging() and not game.dialogs.owns_input() and not game.world.compass.visible, "clean cancellation with " + cancel)
		expect(game.state.status.turn() == turn and game.state.map.hero == start and game.quick_items.ids[0] == id and commands_run(0, since).is_empty(), "no action after " + cancel)
	await screenshot("map-intact")


func _settle() -> void:
	await get_tree().create_timer(0.38).timeout
