extends Scenario
## Indy tried pushing the blocked rock three times before guessing
## that a pick could break it. Use only the rock to find both actions.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Indy-Arc-Dwa-Mal-Law", "ground/dig-boulder")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var hero := state.map.hero
	var rock := hero + Vector2i.RIGHT
	# Leave the dagger in the alternate slot.
	mark()
	await type_text("x")
	await wait_for_command_prompt()
	await settle_camera()
	var turn := state.status.turn()
	if not expect(not state.map.is_visible(rock + Vector2i.RIGHT) and CellActions.click_intent(state, rock).id == "push", "the blocked route looks ordinary"):
		return
	await click_cell(rock, MOUSE_BUTTON_RIGHT)
	await screenshot("choices")
	expect(game.dialogs.active._preview_push, "the initial push points past the boulder")
	var wield := _choice("ready-pick")
	if not expect(wield != null and "1 turn" in wield.text, "the rock offers to equip the pick first"):
		note(str(CellActions.for_cell(state, rock)))
		return
	mark()
	await click_control(wield)
	await wait_for_command_prompt()
	await settle_camera()
	if not expect(state.status.turn() == turn + 1 and CellActions._is_pick(ItemText.equipped(state, 0x100)) and CellActions.is_boulder(state.map.cell(rock)), "one turn to equip with no dig"):
		return
	mark()
	await click_cell(rock)
	await wait_for_command_prompt()
	await settle_camera()
	await hover_cell(rock)
	await screenshot("blocked")
	var half := game.world.camera.zoom * WorldView.TILE * 0.5
	var beyond := Rect2(game.world.screen_of_cell(rock + Vector2i.RIGHT) - half, 2 * half)
	expect(not game.hud.inspector.get_global_rect().intersects(beyond), "keep the full square beyond the blocked rock visible")
	if not expect(state.map.hero == hero and state.blocked_boulder == rock and CellActions.click_intent(state, rock).id == "boulder-options", "only the failed push offers alternatives"):
		return
	var dock := game.hud.action_bar._context_box.get_children().filter(func(b: Button) -> bool: return b.get_meta("action_id", "") == "boulder-options")
	if not expect(dock.size() == 1 and "Dig or push" in dock[0].text, "the blocked push changes on the action bar"):
		return
	turn = state.status.turn()
	await click_control(dock[0])
	await screenshot("dig-first")
	expect(not game.dialogs.active._preview_push, "the dig targets only the boulder")
	if not expect(_choice("dig-boulder") != null and _choice("push") != null and game.dialogs.active._buttons[0] == _choice("dig-boulder"), "the pick comes before retrying the push"):
		return
	var hover := InputEventMouseMotion.new()
	hover.position = _window_point(_choice("push").get_global_rect().get_center())
	hover.global_position = hover.position
	Input.parse_input_event(hover)
	await screenshot("retry")
	expect(game.dialogs.active._preview_push, "the arrow returns on hovering the retry")
	await press(KEY_ESCAPE)
	await click_cell(rock)
	var dig := _choice("dig-boulder")
	if not expect(dig != null and "pick-axe" in dig.text.to_lower() and state.status.turn() == turn, "a repeated map click is a choice, not a shove"):
		return
	var stale := CellActions.boulder_tool(state, rock)
	mark()
	await click_control(dig)
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("broken")
	if not expect(state.map.hero == hero and not CellActions.is_boulder(state.map.cell(rock)) and state.blocked_boulder == Wayfinding.NONE, "the boulder is gone and the hero stayed put"):
		note(str(state.messages.recent(6)))
		return
	turn = state.status.turn()
	game.input_router.run_cell_action(rock, stale)
	await get_tree().create_timer(0.3).timeout
	expect(state.status.turn() == turn and state.is_waiting_for_command(), "a stale dig cannot strike a creature")
	if not CellActions._hostile(state, rock):
		mark()
		await click_cell(rock)
		await wait_for_command_prompt()
		await settle_camera()
	var foe := state.map.hero + Vector2i.RIGHT
	await hover_cell(foe)
	await screenshot("pick-in-hand")
	if not expect(not CellActions.alternate_weapon(state).is_empty() and CellActions.click_intent(state, foe).id == "attack", "a pick can strike with one click even with a dagger available"):
		return
	turn = state.status.turn()
	var origin := state.map.hero
	mark()
	await click_cell(foe)
	await get_tree().create_timer(0.4).timeout
	await screenshot("strike")
	expect(state.map.hero == origin and state.status.turn() == turn + 1 and state.is_waiting_for_command() and not game.dialogs.active, "one click spends a turn attacking with the pick")


func _choice(id: String) -> Button:
	var menu := game.dialogs.active as ContextMenu
	if menu:
		for b in menu._buttons:
			if b.get_meta("action", "") == id:
				return b
	return null
