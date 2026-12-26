extends Scenario
## A known trap always needs a separate disarm decision.
## A soft bag has neither box traps nor locks.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	# This is the prompt from the natural dungeon run.
	expect(QuestionDialog.labels_for("There is a locked large box here.  Check it for traps?").y == "Check for traps", "unknown traps get a check, not a promise to disarm")
	await _known_box()
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await start_fixture("Lark-Val-Hum-Fem-Law", "container/empty-bag-on-hero")
	await press(KEY_ESCAPE)
	await click_cell(game.state.map.hero, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "opened the menu on the sack"):
		return
	var choices := menu._buttons.map(func(b: Button) -> String: return b.get_meta("action", ""))
	expect("loot" in choices and not "untrap-here" in choices and not "force" in choices, "a sack has no lock or box trap")
	await screenshot("sack")


func _known_box() -> void:
	await start_fixture("Lark-Val-Hum-Fem-Law", "container/locked-trapped-chest-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	var dock := game.hud.action_bar._context_box.get_children().map(func(b: Node) -> String: return b.get_meta("action_id", ""))
	expect("untrap-here" in dock and not "loot" in dock, "offer disarming before opening a known trapped box")
	var bar := game.hud.action_bar
	expect(not bar._rail.get_global_rect().intersects(bar._dock.get_global_rect()), "the box icon fits above the shortcuts")
	await click_cell(game.state.map.hero, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "opened the action menu on the box"):
		return
	expect(menu._buttons[0].text.contains("Disarm box"), "the known trap is clear on the menu")
	expect(menu._buttons.any(func(button: Button) -> bool: return "Open trapped" in button.text), "the lock does not hide the known trap")
	expect(not bar.is_visible_in_tree(), "the action row stays hidden under the box menu")
	await screenshot("box-actions")
	for b in menu._buttons:
		if b.get_meta("action", "") != "untrap-here":
			continue
		var since := events.size()
		mark()
		await click_control(b)
		await get_tree().create_timer(0.35).timeout
		var answers := events_named("bridge_prompt_answer", since)
		expect(answers.size() == 1 and answers[0].promptPurpose == "prompt.direction" and int(answers[0].keycode) == 46, "only Here was supplied to the direction prompt")
		var question := game.dialogs.active as QuestionDialog
		await screenshot("check-traps")
		if not expect(question != null and question._labels.y == "Disarm" and "box" in question.request.query, "the known trap's disarm question stays open"):
			return
		expect(game.state.status.turn() == turn, "the box has not been checked yet")
		mark()
		await click_control(question.get_meta("safe_focus"))
		await wait_for_command_prompt()
		expect(game.state.status.turn() == turn, "cancelling costs no turn")
		await screenshot("cancelled")
		return
	fail("no trap check offered on a locked box")
