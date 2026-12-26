extends Scenario
## Vale reached the last room in two long walks, then stopped. No need
## to know Search exists, or to waste a turn, to get the picture.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Vale-Val-Hum-Fem-Law", "map/last-room")
	await click_control(game.dialogs.active.footer.get_child(-1))
	await settle_camera()
	var state := game.state
	var hero := state.map.hero
	var tip := game.hud.exploration_tip
	var ways := state.wayfinding
	var pause := ExplorationTip.PAUSE_SECONDS + 0.6
	await get_tree().create_timer(pause).timeout
	expect(not tip.visible and not ways.stalled and not app.settings.seen_tips.has("secrets"), "no timer at the starting stairs")
	for offset in [3, 7]:
		var door := hero + Vector2i(offset, 0)
		for i in 5:
			if not ways.doors.has(door):
				break
			mark()
			await click_cell(door)
			await wait_for_command_prompt()
			await settle_camera()
		if not expect(not ways.doors.has(door), "walked up to the door and opened it"):
			return
		mark()
		await click_cell(door + Vector2i(3, 0))
		await wait_for_command_prompt()
		await settle_camera()
		if offset == 3:
			await get_tree().create_timer(pause).timeout
			expect(not ways.stalled and not tip.visible, "the second visible door is still a way forward")
	var turn := state.status.turn()
	note("Last room on turn %d at %s · %d steps · focused %s" % [turn, state.map.hero - hero, ways._stale_steps, get_window().has_focus()])
	expect(not tip.visible and not ways.stalled, "entering the room does not immediately interrupt")
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(pause).timeout
	if not expect(game.dialogs.active is InventoryScreen and not app.settings.seen_tips.has("secrets"), "time looking at equipment never spends the hint"):
		return
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.5).timeout
	await screenshot("before")
	await get_tree().create_timer(pause).timeout
	note("Timer %f, ready %s · %s" % [tip._pause, ways.can_hint_after_pause(), ways.openings])
	await screenshot("idle-help")
	if not expect(tip.visible and tip._active == "secrets" and ways.stalled, "first quiet pause offers a search before any attempt"):
		return
	expect(game.hud.action_bar._context_box.get_children().any(func(b: Button) -> bool: return b.get_meta("action_id", "") == "next-wall"), "there is an action to get to the wall")
	expect(turn == state.status.turn() and ways.searched.is_empty(), "no turns or attempts spent")
	await click_control(tip.dismiss)
	await get_tree().create_timer(pause).timeout
	expect(not tip.visible and Settings.load_or_default().seen_tips.has("secrets"), "dismissing and waiting does not repeat the picture")
	await screenshot("one-time")
