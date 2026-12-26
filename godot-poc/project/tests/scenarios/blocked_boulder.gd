extends Scenario
## A light hero can step onto the same square as an immovable boulder.
## Keep the monster's identity hidden until the engine actually draws it.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.ui_scale = 1.2
	app.apply_ui_scale()
	await start_fixture("Liriel-Val-Dwa-Fem-Law", "ground/blocked-boulder")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var rock := state.map.hero + Vector2i.RIGHT
	var beyond := rock + Vector2i.RIGHT
	await hover_cell(rock)
	await screenshot("before")
	expect(not state.messages.entries.any(func(e: Dictionary) -> bool: return "jackal" in e.text.to_lower()), "no clue from staging the monster")
	expect(CellActions.click_intent(state, rock).id == "push" and not state.map.is_visible(beyond), "there is only a visible rock")
	mark()
	await click_cell(rock)
	await wait_for_command_prompt()
	await settle_camera()
	var pile := state.map.pile(state.map.hero)
	if not expect(state.map.hero == rock and pile.size() == 1 and CellActions.is_boulder(pile[0]), "the rock stayed put"):
		return
	await screenshot("beside", 0.3)
	expect(not is_instance_valid(game.feedback._push_label), "squeezing past does not count as pushing")
	expect(state.messages.entries.any(func(e: Dictionary) -> bool: return e.text.begins_with("Perhaps that's why")), "the full report is still in history")
	var feed := game.hud.feed._lines.map(func(l: Label) -> String: return l.text)
	note("feed %s" % [feed])
	expect(feed.has("You hear a monster behind the boulder.") and feed.has("You squeeze in beside the boulder."), "cause and outcome together in the live feed")
	expect(not game.hud.action_bar._context_box.get_children().any(func(b: Button) -> bool: return b.get_meta("action_id", "") == "pickup"), "no suggestion to pick up a boulder")
	await click_cell(rock, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if expect(menu != null and menu._buttons.any(func(b: Button) -> bool: return b.text.contains("Try to lift boulder")), "the attempt is still possible"):
		await screenshot("actions")
