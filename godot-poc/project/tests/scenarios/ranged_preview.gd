extends Scenario
## Keep the last arrow visible. Neither a bad angle nor aiming through
## a peaceful monster should spend it or force a new direction prompt.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Ash-Ran-Hum-Fem-Neu", "equipment/archer-lane")
	await press(KEY_ESCAPE)
	await _settle()
	var state := game.state
	var hero := state.map.hero
	var arrows := ItemText.equipped(state, 0x200)
	mark()
	game.input_router.execute_item(int(arrows.objectId), "drop", 11)
	await wait_for_command_prompt()
	await _settle()
	var turn := state.status.turn()
	var friend := hero + Vector2i(-2, 0)
	var behind := hero + Vector2i(-4, 0)
	var offset := hero + Vector2i(3, -2)
	var target := hero + Vector2i(4, 0)
	var contacts := game.hud.minimap._contacts
	expect(contacts.get(friend) == "peaceful" and contacts.get(behind) == "hostile", "the minimap distinguishes the two western newts")
	var pins := game.hud.action_bar.quick.buttons.filter(func(b: Button) -> bool: return b.get_meta("verb") == "fire")
	if not expect(pins.size() == 1 and pins[0].get_children().any(func(child: Node) -> bool: return child is Label and child.text == "1"), "last arrow has a count"):
		await screenshot("missing-count")
		return
	await hover_cell(behind)
	await _settle()
	expect(game.hud.inspector._hint.text.contains("Friendly"), "the obstruction is visible")
	await screenshot("blocked-by-friend")
	await click_cell(behind)
	await _settle()
	expect(game.dialogs.active is ContextMenu, "the square menu stays usable")
	await screenshot("approach")
	await press(KEY_ESCAPE)
	await _settle()
	await hover_cell(offset)
	await _settle()
	expect(game.hud.inspector._hint.text.contains("diagonally"), "a bad angle has a different explanation")
	await screenshot("move-into-line")
	await click_control(pins[0])
	await _settle()
	if not expect(game.input_router.direction_verb == "Fire" and state.request.get("kind") == "direction", "pin begins a real shot"):
		return
	var since := events.size()
	for cell: Vector2i in [offset, behind]:
		await hover_cell(cell)
		await _settle()
		expect(game.world._blocked_aim, "no projected shot in the wrong direction")
		await screenshot("bad-angle" if cell == offset else "blocked-shot")
		await click_cell(cell)
		await _settle()
		expect(not state.answer_pending and state.request.get("kind") == "direction" and state.status.turn() == turn, "re-aim without spending the turn")
	expect(events_named("bridge_prompt_answer", since).is_empty(), "no hidden answer")
	await hover_cell(friend)
	await click_cell(friend)
	await _settle()
	expect(game.dialogs.blocking_modal() is ConfirmDialog, "directly targeting the peaceful creature asks first")
	await screenshot("protect-ally")
	await press(KEY_ESCAPE)
	await _settle()
	await hover_cell(target)
	await _settle()
	expect(not game.world._blocked_aim and state.request.get("kind") == "direction", "cancel returns to aiming")
	await screenshot("clear-shot")
	mark()
	await click_cell(target)
	await wait_for_command_prompt()
	await _settle()
	expect(state.map.hero == hero and state.status.turn() == turn + 1 and ItemText.equipped(state, 0x200).is_empty(), "only the last click used the arrow")
	var notice := game.hud.feed._notice
	expect(is_instance_valid(notice) and notice.text == "Quiver empty", "the last shot explains the missing pin")
	await screenshot("empty")
	mark()
	await press(KEY_COMMA, 44)
	await wait_for_command_prompt(4)
	await _settle()
	if ItemText.equipped(state, 0x200).is_empty():
		var recovered := state.inventory.filter(func(item: Dictionary) -> bool: return ItemActions.prefers_quiver(item))
		if not expect(recovered.size() == 1, "the dropped stack was recovered"):
			await screenshot("recovery")
			return
		mark()
		game.input_router.execute_item(int(recovered[0].objectId), "quiver")
		await wait_for_command_prompt(4)
		await _settle()
	var ready := ItemText.equipped(state, 0x200)
	expect(int(ready.get("quantity", 0)) == 11 and game.hud.action_bar.quick.buttons[0].get_meta("verb") == "fire", "the new object returns to the original Fire pin")
	expect(not is_instance_valid(game.hud.feed._notice) or game.hud.feed._notice.text != "Quiver empty", "the empty notice clears when ammunition returns")
	await screenshot("arrows-back")
	var before := state.status.turn()
	await click_cell(offset)
	await _settle()
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and menu._buttons.front().get_meta("action") == "line-up", "a single sidestep is available"):
		await screenshot("no-step")
		return
	await screenshot("line-up")
	mark()
	await click_control(menu._buttons[0])
	await wait_for_command_prompt(4)
	await _settle()
	expect(state.map.hero == hero + Vector2i.RIGHT and state.status.turn() == before + 1, "a real one-square step")
	expect(not CellActions.fire_at(state, offset).is_empty() and ItemText.equipped(state, 0x200).quantity == 11, "shot lined up without firing")
	await hover_cell(offset)
	await _settle()
	await screenshot("in-line")


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
