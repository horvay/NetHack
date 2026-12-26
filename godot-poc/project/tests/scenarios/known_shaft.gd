extends Scenario
## A player had to answer two reversed prompts to step onto a known
## shaft and hunt through Commands for a way down.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	for native: bool in [true, false]:
		if not native:
			session.stop_game()
			await wait_for_game_end()
			if app.has_node("EndScreen"):
				app.get_node("EndScreen").queue_free()
			app.settings.extra_options = "paranoid_confirmation:-trap"
		await start_fixture("Lyra-Ran-Elf-Fem-Cha", "trap/known-shafts")
		await press(KEY_ESCAPE)
		await settle_camera()
		var state := game.state
		var origin := state.map.hero
		var turn := state.status.turn()
		expect(state.request.get("confirms_trap") == native, "the command reports the current trap preference")
		await click_cell(origin + Vector2i.RIGHT)
		var step := _option("step")
		await screenshot("step-choice")
		if not expect(step != null and "trap door" in step.text, "step onto the known trap door is a deliberate choice"):
			return
		mark()
		await click_control(step)
		await _settle()
		var question := game.dialogs.active as QuestionDialog
		var guard := game.dialogs.blocking_modal() as ConfirmDialog
		await screenshot("native" if native else "fallback")
		if native:
			if not expect(question != null and guard == null, "only the native question opens"):
				return
			expect(question.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == QuestionDialog.FALL_RISK), "known shaft shows the fall risk")
			var deny := question._safe_button
			expect(deny != null and deny.get_index() == 0 and "Cancel" in deny.text, "both warnings keep their safe choice on the left")
			await click_control(deny)
			await wait_for_command_prompt()
		else:
			if not expect(guard != null and question == null, "only the front end asks with the native guard off"):
				return
			expect(not guard.card.get_global_rect().has_point(game.world.screen_of_cell(origin + Vector2i.RIGHT)), "the warning leaves the trap door visible")
			await click_control(guard.footer.get_child(0))
		await _settle()
		expect(state.status.turn() == turn and state.map.hero == origin, "declining the step is free")
		await click_cell(origin)
		var jump := _option("descend-shaft")
		await screenshot("my-tile")
		expect(CellDescriber.ground_under_hero(state).to_lower() == "hole", "the menu identifies a known hole")
		if not expect(jump != null and "hole" in jump.text, "the tile menu offers descent through the known hole"):
			return
		await click_control(jump)
		await _settle()
		guard = game.dialogs.blocking_modal() as ConfirmDialog
		if not expect(guard != null, "a deliberate descent warns of falling"):
			return
		await screenshot("risk")
		expect(not guard.card.get_global_rect().has_point(game.world.screen_of_cell(origin)), "the hero stays visible above the jump choice")
		await click_control(guard.footer.get_child(0))
		await _settle()
		expect(state.status.turn() == turn and state.map.hero == origin, "canceling the jump is free")
		var button := _action("descend-shaft")
		if not expect(button != null, "there is also a descent button"):
			return
		await click_control(button)
		await _settle()
		guard = game.dialogs.blocking_modal() as ConfirmDialog
		if not expect(guard != null, "using the button also warns"):
			return
		var hp := state.status.hp()
		mark()
		await click_control(guard.footer.get_child(-1))
		await wait_for_command_prompt()
		await settle_camera()
		await get_tree().create_timer(0.95).timeout
		await screenshot("landing")
		var change := state.status.hp() - hp
		expect(change < 0 and game.hud.feed._lines[-1].text == "Reached depth %d · %d HP" % [state.map.depth, change], "the damage remains readable after the fade")
		expect(state.map.depth > 1 and _action("descend-shaft") == null, "the native descent reached a new floor")


func _option(id: String) -> Button:
	var menu := game.dialogs.active as ContextMenu
	if menu:
		for button in menu._buttons:
			if button.get_meta("action", "") == id:
				return button
	return null


func _action(id: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == id:
			return button
	return null


func _settle() -> void:
	await get_tree().create_timer(0.33).timeout
