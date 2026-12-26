extends Scenario
## A quick-item drag should spend a turn only on a real drop along one
## of the eight directions. No map movement, unsolicited attacks, or aim
## keys typed past a skipped prompt.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.apply_ui_scale()
	await start_fixture("Aya-Val-Hum-Fem-Law", "pet/attitude-trio-around-hero")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.34).timeout
	var bar := game.hud.action_bar.quick
	var shortcut := bar.buttons[4]
	await click_control(shortcut)
	await get_tree().create_timer(0.34).timeout
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "clicking F7 lets us assign a shortcut"):
		return
	for tile in pack._slots:
		if ItemText.display_name(tile.item).contains("dagger"):
			await click_control(tile)
			break
	await click_control(pack.get_meta("safe_focus"))
	await get_tree().create_timer(0.4).timeout
	await settle_camera()
	if not expect(shortcut.get_meta("verb") == "throw", "the equipped dagger has a Throw shortcut"):
		return
	var hero := game.state.map.hero
	var turn := game.state.status.turn()
	var id: int = game.quick_items.ids[4]
	var since := events.size()
	var from := shortcut.get_global_rect().get_center()
	await drag_between(from, game.world.screen_of_cell(hero + Vector2i.LEFT), "pet-protected")
	await drag_between(from, game.world.screen_of_cell(hero + Vector2i.UP))
	await drag_between(from, game.world.screen_of_cell(hero))
	await drag_between(from, game.world.screen_of_cell(hero + Vector2i(2, -1)), "off-axis")
	await get_tree().create_timer(0.34).timeout
	if not expect(game.state.status.turn() == turn and commands_run(0, since).is_empty()
			and game.quick_items.ids[4] == id, "self, kitten, peaceful lichen and off-axis drags are free"):
		return
	expect(not game.world.compass.visible, "there is no pending aim")
	mark()
	var east := game.state.direction_key(Vector2i.RIGHT)
	await drag_between(from, game.world.screen_of_cell(hero + Vector2i.RIGHT), "throw-east")
	await wait_for_command_prompt(4.0)
	await get_tree().create_timer(0.55).timeout
	var answers := events_named("bridge_prompt_answer", since)
	expect(answers.any(func(e: Dictionary) -> bool:
		return e.get("promptPurpose") == "prompt.direction" and int(e.get("keycode", 0)) == east.unicode_at(0)), "only the requested east direction goes to the engine")
	expect(game.quick_items.find_item(id).is_empty() and game.quick_items.ids[4] == 0, "NetHack threw the actual dagger")
	expect(game.state.status.turn() == turn + 1 and game.state.map.hero == hero, "one turn, no movement")
	expect(not game.world.compass.visible and not game.dialogs.owns_input(), "the map is ready again")
	await screenshot("thrown")
