extends Scenario
## A locked door has an explicit controller action. A opens choices.
## Only a second deliberate press can pick the lock or kick the door.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Rowan-Ran-Gno-Fem-Neu", "door/locked-door-corridor")
	await press_pad(JOY_BUTTON_B)
	var state := game.state
	var here := state.map.hero
	var door := here + Vector2i.RIGHT
	var bar := game.hud.action_bar
	mark()
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	# Decline the engine's automatic offer to use the lock pick.
	if state.request.get("kind") == "yn":
		await press_pad(JOY_BUTTON_B)
	await wait_for_command_prompt()
	await _settle()
	if not expect(bar.known_lock(door) and _action("Unlock or kick"), "known door has a controller badge"):
		await screenshot("unknown-lock")
		return
	await screenshot("two-choices")
	var before := state.status.turn()
	await press_pad(JOY_BUTTON_A)
	expect(_focused("unlock") and state.status.turn() == before, "the key is the safe first choice")
	await screenshot("pick-or-kick")
	await press_pad(JOY_BUTTON_B)
	var tool := CellActions._unlock_tool(state)
	mark()
	game.input_router.execute_item(int(tool.item.objectId), "drop")
	await wait_for_command_prompt()
	await _settle()
	if not expect(state.map.hero == here and _action("Kick it open"), "without a tool the kick has a visible A badge"):
		await screenshot("no-kick")
		return
	await screenshot("kick-ready")
	before = state.status.turn()
	await press_pad(JOY_BUTTON_A)
	if not expect(_focused("kick") and state.status.turn() == before, "choosing a door does not automatically kick it"):
		await screenshot("focus")
		return
	await screenshot("choose-kick")
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	await _settle()
	expect(state.status.turn() == before + 1 and state.map.hero == here, "a single kick")
	if bar.known_lock(door):
		var notice := game.hud.feed._notice
		expect(is_instance_valid(notice) and notice.text == "Still locked" and _action("Kick it open"), "failed kick has feedback and offers a retry")
	else:
		expect(not _action("Kick it open"), "a broken door loses its shortcut")
	await screenshot("result")


func _action(label: String) -> bool:
	for button in game.hud.action_bar._context_box.get_children():
		var key := button.get_node_or_null("Shortcut") as Label
		if button.visible and button.text.begins_with(label) and key and key.visible and key.text == "A":
			return true
	return false


func _focused(id: String) -> bool:
	var button := get_viewport().gui_get_focus_owner()
	return game.dialogs.active is ContextMenu and button != null and button.get_meta("action", "") == id


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
