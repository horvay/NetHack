extends Scenario
## Approaching a distant boulder must never commit to a push.
## The menu, the nearby action and a direct step all mean the same thing.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Aster-Val-Hum-Fem-Law", "ground/boulder")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var rock := state.map.hero + 3 * Vector2i.RIGHT
	await hover_cell(rock)
	await screenshot("approach")
	var walk := CellActions.click_intent(state, rock)
	if not expect(walk.label == "Walk to boulder" and walk.id == "approach", "the preview stops beside the boulder"):
		return
	mark()
	await click_cell(rock)
	await wait_for_command_prompt()
	await settle_camera()
	if not expect(state.map.hero == rock + Vector2i.LEFT and state.status.turn() == 3, "two steps with no push"):
		return
	await hover_cell(rock)
	await screenshot("beside")
	var beyond := game.world.screen_of_cell(rock + Vector2i.RIGHT)
	var destination := Rect2(beyond, Vector2.ZERO).grow(0.5 * WorldView.TILE * game.world.camera.zoom.x)
	expect(not game.hud.inspector.get_global_rect().intersects(destination), "the label clears the push direction")
	await click_cell(rock, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "right click gives a choice"):
		return
	var push: Button
	for b in menu._buttons:
		if b.get_meta("action") == "push":
			push = b
	if not expect(push != null and push.text.contains("Push boulder") and state.status.turn() == 3, "a named action before spending a turn"):
		return
	await screenshot("push-action")
	expect(not menu._panel.get_global_rect().intersects(destination), "the menu clears the push direction")
	for step in 3:
		var turn := state.status.turn()
		mark()
		if step == 0:
			await click_control(push)
		elif step == 1:
			var buttons := game.hud.action_bar._context_box.get_children().filter(func(b: Button) -> bool: return b.get_meta("action_id", "") == "push")
			if not expect(buttons.size() == 1 and buttons[0].text.contains("Push boulder →"), "nearby action points the way"):
				return
			await click_control(buttons[0])
		else:
			await click_cell(rock)
		await wait_for_command_prompt()
		var cue := game.feedback._push_label
		if not expect(is_instance_valid(cue) and cue.get_meta("number_at") == rock + Vector2i.RIGHT, "every push marks the destination, even on a quiet turn"):
			return
		if step == 1:
			await screenshot("moving", 0.26)
		await settle_camera()
		if not expect(state.map.hero == rock and state.status.turn() == turn + 1, "one push, one turn"):
			return
		rock += Vector2i.RIGHT
		expect(CellActions.click_intent(state, rock).id == "push", "the boulder moved one square")
	await hover_cell(rock)
	await screenshot("pushed")
