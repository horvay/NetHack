extends Scenario
## An independent player stayed in the overview while exploring. Getting
## trapped or landing on treasure should not require closing the map.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Sigrun-Ran-Elf-Fem-Cha", "trap/caught")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var origin := state.map.hero
	var trap := origin + Vector2i.RIGHT
	var bar := game.hud.action_bar
	await click_control(game.hud.minimap._title)
	await settle_camera()
	await click_cell(trap)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "the trap has a menu"):
		return
	for button in menu._buttons:
		if button.get_meta("action", "") == "step":
			await click_control(button)
			break
	await _settle()
	if not expect(game.dialogs.active is QuestionDialog, "NetHack asks about the trap"):
		return
	mark()
	await type_text("y")
	await wait_for_command_prompt()
	await _settle()
	await screenshot("caught-on-map")
	if not expect(state.can_struggle and _shown("struggle") and not _shown("pickup") and game.world.is_overview(), "Struggle takes priority until free"):
		return
	var turn := state.status.turn()
	await press_pad(JOY_BUTTON_DPAD_LEFT)
	await _settle()
	expect(not _shown("struggle") and game.world._hovered == origin, "moving the cursor to a different square removes the local A shortcut")
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	await _settle()
	var stairs := origin + Vector2i(3, 2)
	expect(state.wayfinding.stairs.has(stairs) and not game.hud.inspector.get_global_rect().has_point(game.world.screen_of_cell(stairs)), "the nearby staircase remains in sight")
	await screenshot("pad-struggle")
	expect(game.hud.inspector._icon.texture is AtlasTexture, "the unarmed ranger shows her portrait instead of a bow")
	if not expect(_shown("struggle") and "Struggle" in game.hud.inspector._intent.text and state.status.turn() == turn, "the cursor and dock agree on A"):
		return
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	await _settle()
	if not expect(state.status.turn() == turn + 1 and state.can_struggle and game.world.is_overview(), "one controller attempt without leaving the map"):
		return
	var last := Vector2.ZERO
	for attempt in 12:
		var button := _shown("struggle")
		if not expect(button != null, "Struggle remains visible in the overview"):
			return
		last = button.get_global_rect().get_center()
		turn = state.status.turn()
		mark()
		await click_at(last)
		await wait_for_command_prompt()
		await _settle()
		expect(state.status.turn() == turn + 1 and state.map.hero == trap, "one turn per attempt")
		if not state.can_struggle:
			break
	turn = state.status.turn()
	await click_at(last)
	await _settle()
	await screenshot("pickup-on-map")
	var pickup := _shown("pickup")
	if not expect(pickup != null and state.status.turn() == turn and not state.map.pile(trap).is_empty(), "the repeated click cannot collect the item"):
		return
	# Simulate deliberately moving away and back to the new action.
	await hover_cell(origin)
	mark()
	await click_control(pickup)
	await wait_for_command_prompt()
	await _settle()
	expect(game.world.is_overview() and state.map.pile(trap).is_empty() and not _shown("pickup"), "the hero collected the ration on this map")
	await screenshot("collected")
	await click_control(bar.landmarks.back)
	await _settle()
	expect(not game.world.away_from_hero() and bar.here.visible, "normal controls return on exit")


func _shown(id: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.is_visible_in_tree() and button.get_meta("action_id", "") == id:
			return button
	return null


func _settle() -> void:
	await get_tree().create_timer(0.3).timeout
