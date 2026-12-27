extends Scenario
## Hints can be muted before the first encounter, dismissed for future
## runs and made available again without losing the current position.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	await start_fixture("Echo-Val-Hum-Fem-Law", "map/hidden-exit")
	await press(KEY_ESCAPE)
	await _settle()
	var tip := game.hud.exploration_tip
	var row := await _settings_row()
	if not expect(row != null, "picture hints are in the Play tab"):
		return
	expect(row.get_child(1).disabled, "there is no history to clear on a new install")
	await click_control(row.get_child(0))
	await _close_settings()
	expect(not Settings.load_or_default().exploration_tips, "turning hints off persists")
	await get_tree().create_timer(ExplorationTip.ARRIVAL_SECONDS + 0.65).timeout
	var rail := game.hud.action_bar._context_box
	expect(rail.get_child_count() == 1 and rail.get_child(0).text == "Walk to wall" and game.state.status.turn() == 1, "the action appears on its own with pictures disabled")
	await screenshot("muted-action")
	expect(game.state.wayfinding.stalled and not tip.visible and app.settings.seen_tips.is_empty(), "a muted hint was neither displayed nor spent")
	var turn := game.state.status.turn()
	row = await _settings_row()
	await click_control(row.get_child(-1))
	await _close_settings()
	if not expect(tip.visible and tip._active == "secrets", "enabling tips works in this room"):
		return
	expect(not tip.get_global_rect().intersects(game.hud.hero_card.get_global_rect()) and not tip.get_global_rect().intersects(game.hud.minimap.get_global_rect()), "the pictures fit at maximum interface and minimap size")
	await settle_camera()
	var room := game.state.wayfinding.current_room().grow(1)
	var corner := game.world.screen_of_cell(room.position) - game.world.camera.zoom * (0.5 * WorldView.TILE)
	var frame := Rect2(corner, Vector2(room.size) * WorldView.TILE * game.world.camera.zoom)
	expect(not tip.get_global_rect().intersects(frame) and not game.hud.hero_card.get_global_rect().intersects(frame) and not game.hud.minimap.get_global_rect().intersects(frame), "automatic framing keeps all four walls clear of the top controls")
	await screenshot("first-hint")
	await click_control(tip.dismiss)
	await _settle()
	expect(not tip.visible and Settings.load_or_default().seen_tips.has("secrets"), "dismissal persists")
	row = await _settings_row()
	await _close_settings()
	expect(not tip.visible, "returning to a stalled room does not nag")
	row = await _settings_row()
	await click_control(row.get_child(-1))
	expect(not row.get_child(1).disabled, "the player can reset seen hints")
	await screenshot("muted")
	await click_control(row.get_child(1))
	await _settle()
	expect(app.settings.exploration_tips and app.settings.seen_tips.is_empty() and not tip.visible, "show again re-arms the hint but it waits behind the dialog")
	await _close_settings()
	expect(tip.visible and Settings.load_or_default().seen_tips.size() == 1, "one new display after reset")
	expect(game.state.status.turn() == turn and game.state.is_waiting_for_command(), "all hint controls are free")
	# A player can spend the first few trips on loot before trying a wall.
	for i in 10:
		mark()
		await press(KEY_UP if i % 2 == 0 else KEY_DOWN)
		await wait_for_command_prompt()
	await click_control(game.hud.action_bar._buttons.inventory)
	await _settle()
	expect(not tip.visible and game.dialogs.active is InventoryScreen, "the hint stays out of the pack")
	await press(KEY_ESCAPE)
	await _settle()
	expect(tip.visible and tip._active == "secrets" and game.state.wayfinding.searched.is_empty(), "the picture lasts until the first real attempt")
	await screenshot("after-pack")


func _settings_row() -> HBoxContainer:
	game.input_router.open_ui("settings")
	await _settle()
	var view := game.dialogs.active as SettingsScreen
	if view == null:
		return null
	await click_control(view.tabs.Play)
	await _settle()
	for child in view._pages.Play.get_children():
		if child is HBoxContainer and child.get_child(0) is Label and child.get_child(0).text == "First-time picture hints":
			return child
	return null


func _close_settings() -> void:
	await click_control(game.dialogs.active.get_meta("safe_focus"))
	await _settle()


func _settle() -> void:
	await get_tree().create_timer(0.35).timeout
