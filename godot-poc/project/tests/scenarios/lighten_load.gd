extends Scenario
## The load badge brings the player to the pack side of the floor screen.
## Looking or changing one's mind must be free.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Brunhild-Val-Hum-Fem-Law", "ground/heavy-pile-near-burdened")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var turn := state.status.turn()
	var pile := state.map.pile(state.map.hero).size()
	var badge := game.hud.conditions_row.get_node_or_null("Status_Burdened") as Control
	await screenshot("loaded")
	if not expect(badge != null, "the hero is burdened"):
		return
	await click_control(badge)
	await get_tree().create_timer(0.4).timeout
	var view := game.dialogs.active as ContainerScreen
	if not expect(view and view.source == "ground", "badge opens the pack and floor"):
		return
	var focused := get_viewport().gui_get_focus_owner() as ItemRow
	expect(focused and focused.get_parent() == view._right, "focus starts in the pack, away from the heavy floor pile")
	expect(view._selected_in.is_empty() and view._selected_out.is_empty() and view._move_in.disabled, "no stack is selected by default")
	expect("Drop" in view.title_label.text, "the heading matches the badge")
	await screenshot("compare")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.35).timeout
	expect(state.status.turn() == turn and state.map.pile(state.map.hero).size() == pile, "nothing dropped on inspection")
	await click_control(badge)
	await get_tree().create_timer(0.4).timeout
	view = game.dialogs.active as ContainerScreen
	if not expect(view != null, "reopened"):
		return
	for child in view._right.get_children():
		if child is ItemRow and "splint mail" in child._name.text:
			await click_control(child)
			break
	await screenshot("drop-one")
	await click_control(view._move_in)
	var deadline := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < deadline and state.map.pile(state.map.hero).size() == pile:
		await get_tree().process_frame
	await get_tree().create_timer(0.35).timeout
	expect(state.map.pile(state.map.hero).size() == pile + 1, "only the selected armor moved")
	expect(state.status.encumbrance().is_empty(), "the lighter pack clears the condition")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.35).timeout
	expect(not game.hud.conditions_row.has_node("Status_Burdened"), "the shortcut leaves with the condition")
	await screenshot("lighter")
