extends Scenario
## A repeat click after a refused open must never run down a passage
## or kick by accident. Exercise the exact point the player used.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Kestrel-Wiz-Hum-Fem-Neu", "door/junction")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var origin := state.map.hero
	var bar := game.hud.action_bar
	var rail := bar._context_box
	var open: Button
	var runs: Array[Button] = []
	for b in rail.get_children():
		if b.get_meta("action_id", "") == "open":
			open = b
		if b.get_meta("action_id", "") == "follow":
			runs.append(b)
	note("nearby %s, passages %s" % [rail.get_children().map(func(b: Button) -> String: return b.text), state.wayfinding.passages])
	await screenshot("junction")
	if not expect(open != null and runs.size() >= 1, "the door shares the row with a passage"):
		return
	var pointer := open.get_global_rect().get_center()
	var path := runs[0].get_global_rect()
	mark()
	await click_at(pointer)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.3).timeout
	await screenshot("locked")
	var turn := state.status.turn()
	expect(bar.known_lock(origin + Vector2i(-1, 1)), "the door is locked")
	expect(rail.get_children().any(func(b: Button) -> bool: return b.get_meta("action_id", "") == "follow" and b.get_global_rect().is_equal_approx(path)), "a passage is still where it was")
	await click_at(pointer)
	await get_tree().create_timer(0.3).timeout
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and menu.cell == origin + Vector2i(-1, 1), "a second click at that point offers the door choices"):
		return
	await screenshot("door-options")
	expect(state.map.hero == origin and state.status.turn() == turn, "no free kick or unintended run")
	for b in menu._buttons:
		if b.get_meta("action") == "kick":
			mark()
			await click_control(b)
			await wait_for_command_prompt()
			await get_tree().create_timer(0.34).timeout
			expect(state.map.hero == origin and state.status.turn() == turn + 1, "one explicit kick, one turn")
			await screenshot("kick")
			expect(rail.get_children().any(func(option: Button) -> bool: return option.get_meta("action_id", "") == "follow" and option.get_global_rect().is_equal_approx(path)), "the full passage control stays put after the kick")
			return
	fail("no option to kick the door")
