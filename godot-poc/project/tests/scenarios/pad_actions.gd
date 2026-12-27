extends Scenario
## A should do exactly what its badge says, even with several options on
## one square. Opening and unlocking a box take priority over lifting it.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Morwen-Sam-Hum-Fem-Law", "container/locked-chest-unlock-open-context-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	await press_pad(JOY_BUTTON_B)
	var turn := game.state.status.turn()
	if not expect(_primary("locked-box"), "A sits on the lock instead of pickup or Search"):
		return
	await screenshot("box-actions")
	await press_pad(JOY_BUTTON_A)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and menu._buttons[0].get_meta("action") == "unlock-box" and menu._buttons[0].has_focus(), "A opens the box menu on Unlock with key"):
		return
	await screenshot("use-key")
	await press_pad(JOY_BUTTON_A)
	var ask := game.dialogs.active as QuestionDialog
	if not expect(ask != null and game.state.status.turn() == turn, "unlocking still waits for the real confirmation"):
		return
	var labels := ask.body.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text)
	expect(labels == ["Unlock", "Cancel"] and ask.footer.get_child_count() > 0, "the pad shows just the lock action and Cancel (%s)" % str(labels))
	expect(ask.choices == ["y", "n", "q"] and ask.default_choice == "q", "the native answers and safe default remain available")
	await screenshot("confirm")
	mark()
	await press_pad(JOY_BUTTON_B)
	await wait_for_command_prompt()
	if not expect(_primary("locked-box") and not game.dialogs.owns_input(), "B backs out without lifting or opening the chest"):
		return
	await press_pad(JOY_BUTTON_A)
	await press_pad(JOY_BUTTON_A)
	if not expect(game.dialogs.active is QuestionDialog, "the player can choose to try again"):
		return
	await press_pad(JOY_BUTTON_DPAD_LEFT)
	await press_pad(JOY_BUTTON_DPAD_LEFT)
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.4).timeout
	if not expect(_primary("loot"), "A moves to the Open action after the key succeeds"):
		return
	await screenshot("unlocked")
	await press_pad(JOY_BUTTON_A, 0.7)
	var view := game.dialogs.active as ContainerScreen
	expect(view != null and view.contents.size() == 2, "A opens the chest and reveals both items")
	expect(game.state.map.pile(game.state.map.hero).size() == 1, "the chest stayed on the ground")
	if not expect(view != null and view._left.get_child(0).has_focus() and "X  Take out" in view._status.text, "first item is ready to take with X"):
		return
	await screenshot("contents")
	await press_pad(JOY_BUTTON_A)
	expect(view._selected_out.size() == 1, "A marks an item")
	await press_pad(JOY_BUTTON_X, 0.8)
	expect(view.contents.size() == 1 and view._left.get_child(0).has_focus(), "X takes the item and leaves the next one focused")
	await screenshot("taken")


func _primary(id: String) -> bool:
	var bar := game.hud.action_bar
	if bar.keycaps.search.visible:
		return false
	var seen := ""
	for child in bar._context_box.get_children():
		var cap := child.get_node_or_null("Shortcut") as Label
		if cap and cap.visible and cap.text == "A":
			if not seen.is_empty():
				return false
			seen = child.get_meta("action_id")
	return seen == id
