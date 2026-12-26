extends Scenario
## A player who picks Check for traps on the only chest already made
## that choice. A second box or a manual command still needs a prompt.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.show_key_hints = false
	var step := {"kind": "yn", "check_box": "chest"}
	for question in ["Disarm it?", "Disarm this chest", "There is a large box here.  Check it for traps?"]:
		expect(not InputRouter._step_matches(step, {"kind": "yn", "choices": "ynq", "query": question}), "keep " + question)
	await start_fixture("Lark-Val-Hum-Fem-Law", "container/unlocked-chest-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var turn := state.status.turn()
	var since := events.size()
	await _check()
	await screenshot("result")
	var answers := events_named("bridge_prompt_answer", since)
	if not expect(answers.size() == 2 and int(answers[0].keycode) == 46 and int(answers[1].keycode) == 121, "only Here and Yes to checking this chest"):
		note(str([answers, state.request, state.map.pile(state.map.hero)]))
		return
	expect(state.status.turn() == turn + 1 and state.is_waiting_for_command() and "find no traps" in state.messages.recent(1)[0].text, "NetHack checked the only chest once")
	mark()
	await type_text("#")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.extendedCommand" and e.get("lifecycle") == "opened", "extended command")
	await type_text("untrap")
	await press(KEY_ENTER, 13)
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.direction" and e.get("lifecycle") == "opened", "untrap direction")
	await type_text(".")
	await get_tree().create_timer(0.4).timeout
	await screenshot("manual")
	await _cancel_check(turn + 1)
	await _end()
	await start_fixture("Lark-Val-Hum-Fem-Law", "container/box-and-chest-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	turn = game.state.status.turn()
	since = events.size()
	await _check()
	await screenshot("two-boxes")
	expect(events_named("bridge_prompt_answer", since).size() == 1, "only the direction is known for a pile")
	await _cancel_check(turn)
	await _end()
	await _hidden_trap()


func _end() -> void:
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()


func _hidden_trap() -> void:
	await start_fixture("Lark-Val-Hum-Fem-Law", "container/hidden-box-trap")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	for attempt in 10:
		var since := events.size()
		await _check()
		var answers := events_named("bridge_prompt_answer", since)
		if not expect(answers.size() == 2 and int(answers[1].keycode) == 121, "check a single locked large box"):
			note(str(game.state.request))
			return
		if game.state.is_waiting_for_command():
			continue
		var question := game.dialogs.active as QuestionDialog
		await screenshot("trap-found")
		if not expect(question != null and question.request.query == "Disarm it?" and question._labels.y == "Try to disarm" and question._labels.q == "Leave it", "the engine found a trap and is waiting for the player"):
			return
		mark()
		await click_control(question.get_meta("safe_focus"))
		await wait_for_command_prompt()
		expect(game.state.status.turn() == turn + attempt + 1, "each check cost one turn")
		await click_cell(game.state.map.hero, MOUSE_BUTTON_RIGHT)
		await screenshot("trap-still-armed")
		expect("Disarm box" in game.dialogs.active._buttons[0].text, "the box still has its trap")
		return
	fail("the hidden trap was never detected")


func _check() -> void:
	await click_cell(game.state.map.hero, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if menu:
		for button in menu._buttons:
			if button.get_meta("action", "") == "untrap-here":
				mark()
				await click_control(button)
				await get_tree().create_timer(0.55).timeout
				return
	fail("no trap check on the menu")


func _cancel_check(turn: int) -> void:
	var question := game.dialogs.active as QuestionDialog
	if not expect(question != null and question._labels.y == "Check for traps", "leave the container choice to the player"):
		return
	mark()
	await click_control(question.get_meta("safe_focus"))
	await wait_for_command_prompt()
	expect(game.state.status.turn() == turn, "no turn spent declining")
