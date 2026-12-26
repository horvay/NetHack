extends Scenario
## A controller player saw Guide but no way to get there. Open the
## guide, navigate the tabs and change devices without spending a turn.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Nila-Val-Hum-Fem-Law", "777")
	await press_pad(JOY_BUTTON_B)
	await settle_camera()
	var bar := game.hud.action_bar
	var turn := game.state.status.turn()
	if not expect(bar.guide.text.contains("RT+X"), "the guide shortcut is visible"):
		await screenshot("no-shortcut")
		return
	await _trigger(1.0)
	expect(not bar.keycaps.inventory.visible, "the normal X action steps back while RT is held")
	await screenshot("trigger")
	await press_pad(JOY_BUTTON_X, 0.3)
	await _trigger(0.0)
	var guide := game.dialogs.active as HelpScreen
	if not expect(guide != null and guide._page == 0 and guide._pad, "RT+X opens the guide"):
		await screenshot("no-guide")
		return
	var names := ["", "pack", "controller", "map", "survival"]
	for index in range(1, 5):
		await press_pad(JOY_BUTTON_DPAD_RIGHT, 0.25)
		await screenshot(names[index])
		if not expect(guide._page == index and guide._tabs.get_child(index).has_focus(), "one press shows " + names[index]):
			return
		var page := guide._legend as Control if index == 3 else guide._reference as Control
		note("page %d total %s in %s" % [index, page.size, guide._scroll.size])
		expect(page.visible and page.size.y <= guide._scroll.size.y and page.size.x <= guide._scroll.size.x, "the whole page fits at largest scale")
	await click_control(guide._tabs.get_child(2))
	await screenshot("keyboard")
	expect(not guide._pad and guide._page == 2 and guide.footer.get_child(-1).text.contains("Esc"), "a click shows keyboard controls and Esc")
	await click_control(guide._reference.filters.get_child(1))
	expect(guide._reference.size.y <= guide._scroll.size.y, "the item shortcuts fit too")
	await screenshot("classic-keys")
	await click_control(guide._reference.filters.get_child(2))
	await screenshot("list-keys")
	await click_control(guide._tabs.get_child(1))
	await screenshot("mouse-pack")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.2).timeout
	expect(game.state.status.turn() == turn and not game.dialogs.owns_input(), "no command went to NetHack")


func _trigger(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_TRIGGER_RIGHT
	event.axis_value = value
	Input.parse_input_event(event)
	await get_tree().process_frame
	await get_tree().process_frame
