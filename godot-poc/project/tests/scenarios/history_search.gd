extends Scenario
## History uses the complete paragraphs and category colors in a narrow
## viewport. Searching through a real run must not type a move.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Tora-Val-Hum-Fem-Law", "777")
	await press(KEY_ESCAPE)
	await _settle()
	for key in ["o", "d", "w", "o"]:
		await type_text(key)
		await _settle()
		mark()
		await press(KEY_ESCAPE)
		await wait_for_command_prompt(5.0)
		await _settle()
	var since := events.size()
	var turn := game.state.status.turn()
	await press(KEY_F2)
	await _settle()
	var panel := game.dialogs.active as HistoryPanel
	if not expect(panel != null, "opened history"):
		return
	expect(get_viewport().get_visible_rect().encloses(panel.card.get_global_rect()), "all history controls fit")
	expect(panel.scroll.scroll_vertical > 0, "history opens at the latest turn")
	await screenshot("latest")
	await press(KEY_HOME)
	await _settle()
	expect(panel.scroll.scroll_vertical == 0, "Home reaches the beginning")
	await screenshot("prologue")
	await click_control(panel.footer.get_child(1))
	await _settle()
	expect(panel.scroll.scroll_vertical > 0, "Latest returns to recent messages")
	await press(KEY_F, 0, false, true)
	await type_text("most powerful")
	await _settle()
	expect(panel._shown.size() == 1 and "Amulet of Yendor" in panel._shown[0] and "[bgcolor=" in panel.text.text, "a phrase in the story finds a full paragraph")
	await screenshot("found-phrase")
	await click_control(panel._chips.get_child(6))
	await _settle()
	expect(panel.filter == "question" and panel._shown.is_empty() and panel._copy_button.disabled, "the search combines with a filter")
	await screenshot("empty-questions")
	await press(KEY_F, 0, false, true)
	await press(KEY_BACKSPACE)
	await _settle()
	expect(panel._shown.size() > 0 and "direction" in panel._shown[0], "the real direction question was saved")
	await screenshot("question")
	await press(KEY_ESCAPE)
	await press(KEY_ESCAPE)
	await _settle()
	expect(not game.dialogs.owns_input() and commands_run(0, since).is_empty() and game.state.status.turn() == turn, "editing, searching and closing are free")


func _settle() -> void:
	await get_tree().create_timer(0.33).timeout
