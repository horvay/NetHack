extends Scenario
## Repeated clicks at one position should never turn the hero around.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "map/opposite-passages")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var bar := game.hud.action_bar
	var pos := state.map.hero
	var turn := state.status.turn()
	var row := bar._context_box
	if not expect(row.get_child_count() == 2, "a step and an opposite run are visible together"):
		return
	var click: Vector2 = row.get_child(-1).get_global_rect().get_center()
	for i in 3:
		var forward := row.get_child(-1) as Button
		await screenshot("two-ways" if i == 0 else "forward-%d" % i)
		if not expect(forward != null and forward.text == "Step into passage ←" and forward.get_global_rect().has_point(click), "the same spot continues left at the new fork"):
			return
		mark()
		await click_at(click)
		await wait_for_command_prompt()
		await settle_camera()
		expect(state.map.hero == pos + Vector2i.LEFT * (i + 1), "each click takes one step west")
	await screenshot("turn-around")
	if not expect(row.get_child_count() == 1 and row.get_child(-1).get_global_rect().has_point(click), "now only the route back remains at the same spot"):
		return
	await click_at(click)
	await screenshot("choose-direction")
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and state.status.turn() == turn + 3 and state.map.hero == pos + Vector2i.LEFT * 3, "a fourth click cannot reverse the trip"):
		return
	expect(menu._buttons[0].has_focus(), "the first highlighted route also receives the keyboard choice")
	for option in menu._buttons:
		if option.get_meta("action") == "follow":
			mark()
			await click_control(option)
			await wait_for_command_prompt()
			await settle_camera()
			await screenshot("return")
			expect(state.map.hero.x > pos.x - 3, "the player can deliberately retrace the route")
			return
	fail("no choice to turn back")
