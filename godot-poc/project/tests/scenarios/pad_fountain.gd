extends Scenario
## The first controller tester who found a fountain used My tile to
## reach the drink action. Show that route and leave drinking optional.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Astrid-Ran-Elf-Fem-Cha", "terrain/fountain-dip-current")
	await press(KEY_ESCAPE)
	await settle_camera()
	await press_pad(JOY_BUTTON_B)
	var bar := game.hud.action_bar
	var action: Button
	for button in bar._context_box.get_children():
		if button.get_meta("action_id", "") == "quaff-fountain":
			action = button
	if not expect(action != null and action.get_node("Shortcut").text == "L3", "the fountain points to L3"):
		await screenshot("square")
		return
	expect(bar.keycaps.search.visible and bar.keycaps.search.text == "A", "A never drinks from a fountain")
	expect(action.text == "Fountain options…" and not bar.here.visible, "L3 has a single menu label and never advertises a direct drink")
	expect(action.icon != null and game.world.terrain.underfoot_feature == TileResolver.shared().texture("fountain"), "the same fountain is visible on the dock and at Astrid's foot")
	await screenshot("fountain")
	var turn := game.state.status.turn()
	await press_pad(JOY_BUTTON_LEFT_STICK)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and menu._buttons.any(func(button: Button) -> bool: return "Drink from fountain" in button.text), "L3 includes Drink from fountain"):
		return
	var focus := get_viewport().gui_get_focus_owner()
	expect(focus and focus.has_node("Shortcut") and focus.get_node("Shortcut").is_visible_in_tree() and not bar.is_visible_in_tree(), "only the highlighted choice has A")
	var side := game.world.camera.zoom * WorldView.TILE
	var tile := Rect2(game.world.screen_of_cell(game.state.map.hero) - side / 2, side)
	expect(not menu._panel.get_global_rect().intersects(tile), "the menu clears the whole selected tile")
	await screenshot("options")
	await press_pad(JOY_BUTTON_B)
	expect(bar.is_visible_in_tree() and game.state.status.turn() == turn and not game.dialogs.owns_input(), "browsing a fountain restores the dock and costs no turns")

	mark()
	await press_pad(JOY_BUTTON_Y)
	var palette := game.dialogs.active as CommandPalette
	if not expect(palette != null, "Y opens Commands"):
		return
	# Dismiss the palette and trigger native travel as a keyboard user
	# could, changing back to the controller for the position prompt.
	await press_pad(JOY_BUTTON_B)
	await type_text("_")
	await get_tree().create_timer(0.35).timeout
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	expect(game.state.request.get("kind") == "map_target", "the D-pad moves the native cursor")
	expect(not game.hud.feed._lines.any(func(label: Label) -> bool: return "For instructions type" in label.text), "the keyboard-only help line is gone after switching to the pad")
	await screenshot("travel")
	await press_pad(JOY_BUTTON_B)
	expect(game.state.status.turn() == turn, "cancelling travel costs no turn")
