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
	mark()
	await type_text("y")
	await wait_for_command_prompt()
	await get_tree().create_timer(0.38).timeout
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
	expect(view != null and view.contents.size() == 2, "the player can see the dagger and ration")


func _button(id: String) -> Button:
	for child in game.hud.action_bar._context_box.get_children():
		if child.get_meta("action_id", "") == id:
			return child
	return null
