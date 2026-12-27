extends Scenario
## This lock and key are known. Use the key without a direction puzzle,
## then leave NetHack's actual yes/no question to the player.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Reyna-Val-Hum-Fem-Law", "container/locked-chest-unlock-open-context-on-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	var lock := _button("locked-box")
	if not expect(lock != null, "the known lock is on the action bar"):
		return
	await click_control(lock)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and menu._buttons[0].get_meta("action") == "unlock-box", "the known key comes first"):
		return
	expect(menu._buttons.size() == 4 and not menu._scroll.get_v_scroll_bar().visible, "only the four box actions, all visible")
	await screenshot("use-key")
	var turn := game.state.status.turn()
	mark()
	await click_control(menu._buttons[0])
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "shim_yn_function" and "unlock" in str(e.get("query", "")).to_lower(), "unlocking question")
	await get_tree().create_timer(0.35).timeout
	await screenshot("confirm")
	var ask := game.dialogs.active as QuestionDialog
	if not expect(ask != null and game.state.status.turn() == turn, "waiting for confirmation before using the key"):
		return
	expect(_choice(ask, "Unlock") != null and _choice(ask, "Skip box") == null, "no skip button for just one chest")
	expect(ask._default_button == _choice(ask, "Cancel") and "n" in ask.choices, "Cancel is the default and n remains a native answer")
	mark()
	await click_control(ask._default_button)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.28).timeout
	expect(game.state.status.turn() == turn and _button("locked-box") != null, "cancel leaves the lock and turn untouched")
	var again := await _use_key()
	if not expect(again != null and _choice(again, "Unlock") != null, "the same chest can be unlocked after canceling"):
		return
	mark()
	await click_control(_choice(again, "Unlock"))
	await wait_for_command_prompt()
	await get_tree().create_timer(0.38).timeout
	var success := game.world.floaters.get_children().any(func(node: Node) -> bool:
		return node.get_meta("number_at", Wayfinding.NONE) == game.state.map.hero and node.get_child(0).text == "Unlocked")
	expect(success, "the confirmed unlock is visible above the chest")
	await screenshot("unlocked")
	var open := _button("loot")
	note("box after key %s" % str(game.state.map.pile(game.state.map.hero)).left(122))
	if not expect(open != null and _button("locked-box") == null, "open returns once the chest unlocks"):
		return
	mark()
	await click_control(open)
	await get_tree().create_timer(0.65).timeout
	var view := game.dialogs.active as ContainerScreen
	await screenshot("contents")
	if not expect(view != null and view.contents.size() == 2, "the player can see the dagger and ration"):
		return
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.4).timeout
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await _two_boxes()


func _use_key() -> QuestionDialog:
	await click_control(_button("locked-box"))
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and menu._buttons[0].get_meta("action") == "unlock-box", "the key is still available"):
		return null
	mark()
	await click_control(menu._buttons[0])
	await wait_for_named("shim_yn_function")
	await get_tree().create_timer(0.32).timeout
	return game.dialogs.active as QuestionDialog


func _two_boxes() -> void:
	await start_fixture("Reyna-Val-Hum-Fem-Law", "container/two-locks")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	var first := await _ask_about_boxes()
	if not expect(first != null and _choice(first, "Skip box") != null, "multiple boxes offer Skip box"):
		return
	var name := first.title_label.text
	await screenshot("first-lock")
	mark()
	await click_control(_choice(first, "Skip box"))
	await wait_for_named("shim_yn_function")
	await get_tree().create_timer(0.32).timeout
	var second := game.dialogs.active as QuestionDialog
	if not expect(second != null and second.title_label.text != name, "Skip box offers the next lock"):
		return
	expect(_choice(second, "Skip box") == null and "n" in second.choices, "there is no third box to skip to, but n still works")
	await screenshot("second-lock")
	mark()
	await type_text("q")
	await wait_for_command_prompt()
	expect(game.state.status.turn() == turn, "quitting at the next lock preserves the turn")
	first = await _ask_about_boxes()
	if not expect(first != null and _choice(first, "Skip box") != null, "using the key again starts with the first box"):
		return
	mark()
	await type_text("n")
	await wait_for_named("shim_yn_function")
	await get_tree().create_timer(0.25).timeout
	second = game.dialogs.active as QuestionDialog
	if not expect(second != null and _choice(second, "Skip box") == null, "a native n also advances the box prompt"):
		return
	mark()
	await type_text("n")
	await wait_for_command_prompt()
	expect(game.state.status.turn() == turn + 1, "a final manual n still spends the native turn")


func _ask_about_boxes() -> QuestionDialog:
	var key := game.state.inventory[0] as Dictionary
	mark()
	await type_text("a")
	await wait_for_named("shim_yn_function")
	await type_text(char(int(key.selector)))
	await wait_for_named("shim_yn_function")
	await type_text(".")
	await wait_for_named("shim_yn_function")
	await get_tree().create_timer(0.4).timeout
	return game.dialogs.active as QuestionDialog


func _choice(ask: QuestionDialog, label: String) -> Button:
	for button in ask.find_children("*", "Button", true, false):
		if button.text.begins_with(label):
			return button
	return null


func _button(id: String) -> Button:
	for child in game.hud.action_bar._context_box.get_children():
		if child.get_meta("action_id", "") == id:
			return child
	return null
