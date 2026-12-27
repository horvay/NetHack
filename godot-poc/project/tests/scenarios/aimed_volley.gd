extends Scenario
## A fresh Ranger expected one shot. Set the limit at the actual aim
## prompt. Switching to a single shot must leave the turn and ammo alone.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	for pad in [false, true]:
		if pad:
			session.stop_game()
			await wait_for_game_end()
			if app.has_node("EndScreen"):
				app.get_node("EndScreen").queue_free()
		await _aim(pad)


func _aim(pad: bool) -> void:
	app.settings.number_pad = pad
	await start_fixture("Ash-Ran-Hum-Fem-Cha", "equipment/aimed-shortcuts")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	var count := int(ItemText.equipped(game.state, 0x200).quantity)
	var dialogs := game.dialogs
	await press(KEY_F, 102)
	await _settle()
	if not expect(game.input_router.input_kind() == "direction" and "May fire several" in dialogs.banner_label.text, "the aiming strip mentions a possible volley"):
		return
	var limit := dialogs.banner_chips.get_child(0) as Button
	expect("Fire one" in limit.text, "one shot available before choosing the direction")
	expect(not dialogs.banner.get_global_rect().intersects(game.hud.minimap.get_global_rect()), "the aiming choice clears the large map")
	var shot_rect := limit.get_global_rect()
	await screenshot("keypad-fire" if pad else "fire")
	if pad:
		await press_pad(JOY_BUTTON_X)
	else:
		await click_control(limit)
	await _settle()
	if not expect(game.input_router.input_kind() == "direction" and game.input_router.single_shot and "Fire one" in dialogs.banner_label.text, "aim remains active with a one-shot limit"):
		note("request %s, banner %s" % [game.state.request, dialogs.banner_label.text])
		await screenshot("failed-switch")
		return
	var volley := dialogs.banner_chips.get_child(0) as Button
	var cancel := dialogs.banner_chips.get_child(-1) as Button
	note("shot %s, volley %s, cancel %s" % [shot_rect, volley.get_global_rect(), cancel.get_global_rect()])
	if not pad:
		expect(shot_rect.is_equal_approx(volley.get_global_rect()), "the volley switch stays under the pointer")
	expect(is_equal_approx(volley.position.y, cancel.position.y), "all four buttons fit in the narrow aiming strip")
	await screenshot("pad-limit" if pad else "limit")
	for i in 2:
		if pad:
			await press_pad(JOY_BUTTON_X)
		else:
			await click_control(dialogs.banner_chips.get_child(0))
		await _settle()
		if i == 0:
			expect(not game.input_router.single_shot and "May fire several" in dialogs.banner_label.text, "normal volleys remain available")
			var fire_one := dialogs.banner_chips.get_child(0) as Button
			expect(is_equal_approx(fire_one.position.y, dialogs.banner_chips.get_child(-1).position.y), "switching back keeps Cancel on the same row")
			if pad:
				await screenshot("pad-volley")
	expect(game.state.status.turn() == turn and ItemText.equipped(game.state, 0x200).quantity == count, "changing the limit spends nothing")
	mark()
	if pad:
		await press_pad(JOY_BUTTON_DPAD_RIGHT)
	else:
		await click_cell(game.state.map.hero + Vector2i.RIGHT)
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.status.turn() == turn + 1 and ItemText.equipped(game.state, 0x200).quantity == count - 1, "one new direction, one arrow, one turn")
	await screenshot("pad-shot" if pad else "shot")


func _settle() -> void:
	await get_tree().create_timer(0.45).timeout
