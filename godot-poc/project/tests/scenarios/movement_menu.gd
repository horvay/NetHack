extends Scenario
## All choices are reachable at maximum UI scale. No click can cycle into
## an attack. Fight is single-use, with the usual guard around friends.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.apply_ui_scale()
	await start_fixture("Aya-Val-Hum-Fem-Law", "pet/attitude-trio-around-hero")
	await press(KEY_ESCAPE)
	await settle_camera()
	var start := game.state.map.hero
	var turn := game.state.status.turn()
	var since := events.size()
	var bar := game.hud.action_bar
	await click_control(bar.mode_button)
	await _settle()
	var menu := game.dialogs.active as MovementMenu
	if not expect(menu != null and menu.buttons.walk.has_focus(), "the current choice has focus"):
		return
	var rect := menu._panel.get_global_rect()
	expect(not rect.intersects(game.hud.hero_card.get_global_rect()), "movement choices leave the turn count visible")
	expect(get_viewport().get_visible_rect().encloses(rect) and rect.end.y < bar.mode_button.get_global_rect().position.y, "the whole menu fits above the dock")
	await screenshot("choose")
	await click_at(Vector2(26, 195))
	await _settle()
	expect(not game.dialogs.owns_input() and game.input_router.move_mode == "walk", "click away to dismiss")
	await _choose("run")
	expect(game.input_router.move_mode == "run", "Run is selected explicitly")
	await press(KEY_ESCAPE)
	await _settle()
	expect(game.input_router.move_mode == "walk" and not game.dialogs.owns_input(), "Esc returns to Walk without opening a dialog")
	await _choose("overview")
	expect(game.world.is_overview(), "the compact dock can still show the overview")
	await _choose("overview")
	await settle_camera()
	expect(not game.world.is_overview(), "and return to the hero")
	await _choose("fight")
	var far := start + Vector2i(2, -1)
	if expect(game.state.map.is_explored(far), "a distant square is visible"):
		await click_cell(far)
		await _settle()
		expect(game.input_router.move_mode == "fight", "an invalid square does not consume Fight")
		await screenshot("too-far")
	for dir in [Vector2i.LEFT, Vector2i.UP]:
		if dir == Vector2i.UP:
			app.settings.minimap_size = "large"
			game.hud.minimap.apply_size()
			await settle_camera()
		await click_cell(start + dir)
		await _settle()
		var confirm := game.dialogs.blocking_modal() as ConfirmDialog
		if not expect(confirm != null and confirm.get_meta("safe_focus").has_focus(), "attacking a friendly asks first"):
			return
		expect(not confirm.card.get_global_rect().intersects(game.hud.hero_card.get_global_rect()), "the guard leaves the hero's health visible")
		expect(not confirm.card.get_global_rect().intersects(game.hud.minimap.get_global_rect()), "the guard clears the minimap")
		expect(get_viewport().get_visible_rect().encloses(confirm.card.get_global_rect()), "both answers stay on screen")
		var name := "kitten" if dir == Vector2i.LEFT else "lichen"
		expect(name in confirm.title_label.text.to_lower(), "the question names the " + name)
		for who in [start, start + dir]:
			expect(not confirm.card.get_global_rect().has_point(game.world.screen_of_cell(who)), "both participants stay visible")
		await screenshot("guard-kitten" if dir == Vector2i.LEFT else "guard-peaceful")
		await press(KEY_ESCAPE)
		await _settle()
		expect(game.input_router.move_mode == "walk" and not game.dialogs.owns_input(), "cancel restores Walk")
		await _choose("fight")
	expect(game.state.status.turn() == turn and events_named("bridge_command", since).is_empty()
		and events_named("bridge_map_click_accepted", since).is_empty(), "all canceled gestures are free")
	await hover_cell(start + Vector2i.RIGHT)
	await screenshot("hostile")
	mark()
	await click_cell(start + Vector2i.RIGHT)
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.status.turn() == turn + 1 and game.input_router.move_mode == "walk", "the one attack took a turn and returned to Walk")
	expect(commands_run("F".unicode_at(0), since).size() == 1 and game.state.map.hero == start, "one force-fight command, no travel")
	await screenshot("back-to-walk")
	for id in ["look", "travel"]:
		await _choose(id)
		if not expect(game.state.request.get("kind") == "map_target", "the map opened for " + id):
			return
		expect(game.dialogs.banner_label.text.begins_with(id.capitalize()), "the target shows " + id)
		expect(not bar.keycaps.wait.visible and not bar.keycaps.menu.visible, "targeting owns period and Escape")
		await screenshot(id)
		mark()
		await click_control(game.dialogs.banner_chips.get_child(-1))
		await wait_for_command_prompt()
		await _settle()
	expect(game.state.status.turn() == turn + 1, "canceling both map prompts costs nothing")


func _choose(id: String) -> void:
	await click_control(game.hud.action_bar.mode_button)
	await _settle()
	var menu := game.dialogs.active as MovementMenu
	if expect(menu != null and menu.buttons.has(id), "movement offers " + id):
		await click_control(menu.buttons[id])
		await _settle()


func _settle() -> void:
	await get_tree().create_timer(0.3).timeout
