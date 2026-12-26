extends Scenario
## Choosing Pray should yield a single informed decision. Verify both the
## engine's default yes/no and the client fallback for paranoid_confirmation:-pray.


func run() -> void:
	for native in [true, false]:
		if not native:
			session.stop_game()
			await wait_for_game_end()
			if app.has_node("EndScreen"):
				app.get_node("EndScreen").queue_free()
			app.settings.extra_options = "paranoid_confirmation:-pray"
		await start_game("Lark-Val-Hum-Fem-Law", "1001")
		await press(KEY_ESCAPE)
		var start := game.state.status.turn()
		expect(game.state.request.get("confirms_prayer") == native, "the real command prompt exposes the current preference")
		await click_control(game.hud.action_bar._buttons.commands)
		await get_tree().create_timer(0.3).timeout
		var commands := game.dialogs.active as CommandPalette
		if not expect(commands != null, "the Commands button opened"):
			return
		await click_control(commands.search)
		await type_text("pray")
		await get_tree().create_timer(0.2).timeout
		if not expect(not commands._buttons.is_empty() and commands._buttons[0].text == "Pray", "find Pray by name"):
			return
		mark()
		await click_control(commands._buttons[0])
		await get_tree().create_timer(0.4).timeout
		if native:
			var question := game.dialogs.active as QuestionDialog
			if not expect(question != null and game.dialogs.blocking_modal() == null, "only the native question opens"):
				return
			expect(question.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == QuestionDialog.PRAYER_RISK), "the prompt explains the risk")
			await screenshot("prayer")
			await type_text("n")
			await wait_for_command_prompt()
		else:
			var guard := game.dialogs.blocking_modal() as ConfirmDialog
			if not expect(guard != null and not game.dialogs.active is QuestionDialog, "one UI warning with native confirmation off"):
				return
			expect(guard.subtitle_label.text == QuestionDialog.PRAYER_RISK, "the fallback carries the same warning")
			await screenshot("prayer-fallback")
			await click_control(guard.footer.get_child(0))
		await get_tree().create_timer(0.3).timeout
		expect(game.state.status.turn() == start and not game.dialogs.owns_input(), "cancelling is free and leaves no second question")
