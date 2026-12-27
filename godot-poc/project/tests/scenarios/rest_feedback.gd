extends Scenario
## Rest uses native counted search. The HUD names the action the player
## chose and keeps engine news visible even when interrupted.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Aria-Val-Hum-Fem-Law", "status/resting")
	await press(KEY_ESCAPE)
	await _adjust_duration()
	var hp := game.state.status.hp()
	var elapsed := await _rest()
	var gain := game.state.status.hp() - hp
	expect(elapsed == 20 and gain > 0, "NetHack healed the resting hero")
	expect(_result() == "Rested 20 turns · +%d HP" % gain, "the HUD reports actual recovery (%s)" % _result())
	_check_hp_label(gain)
	await screenshot("recovered", 0.15)
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.apply_ui_scale()
	await start_fixture("Aria-Val-Hum-Fem-Law", "monster/vanquish-four")
	await press(KEY_ESCAPE)
	await _maximum_duration()
	hp = game.state.status.hp()
	elapsed = await _rest()
	expect(elapsed > 0 and elapsed < 20, "nearby monsters cut the rest short")
	expect(_result().begins_with("Rest interrupted · %d of 20 turns" % elapsed), "a shorter rest identifies the interruption (%s)" % _result())
	var feed := game.hud.feed
	expect(not feed._lines.is_empty() and not feed._lines[-1].text.contains("searching"), "the native interruption leaves room for the attack in the feed")
	expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return e.text == "You stop searching."), "original message kept in history")
	_check_hp_label(game.state.status.hp() - hp)
	await screenshot("interrupted", 0.12)


func _adjust_duration() -> void:
	await settle_camera()
	var control := game.hud.action_bar.rest_count
	var start := game.state.status.turn()
	await hover_cell(game.state.map.hero + Vector2i.RIGHT * 2)
	await get_tree().create_timer(0.36).timeout
	expect(game.hud.inspector.visible, "a map hover is active before changing the duration")
	await click_control(control.more)
	await get_tree().create_timer(0.2).timeout
	expect(control.value == 21 and not game.hud.inspector.visible, "plus adds one turn and clears the old map hover")
	await screenshot("longer")
	await click_control(control.less)
	expect(control.value == 20, "minus takes one turn off")
	await click_at(control.count.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_UP)
	expect(control.value == 25, "the wheel still adjusts by five")
	await click_control(control.count)
	await get_tree().create_timer(0.24).timeout
	var menu := control.choices
	expect(menu.visible, "the duration offers presets")
	expect(menu.position.y + menu.size.y < control.get_screen_position().y, "the popup stays clear of the count")
	await screenshot("durations")
	var top := Vector2(menu.position) + Vector2(menu.size.x / 2.0, menu.size.y / float(menu.item_count) * 0.5)
	await click_at(top)
	await get_tree().create_timer(0.2).timeout
	if not expect(not menu.visible and control.value == 1 and control.less.disabled, "selecting one turn disables minus"):
		await press(KEY_ESCAPE)
	await click_control(control.count)
	await get_tree().create_timer(0.2).timeout
	await click_at(top + Vector2.DOWN * (3.0 * menu.size.y / float(menu.item_count)))
	await get_tree().create_timer(0.2).timeout
	expect(not menu.visible and control.value == 20, "20 turns can be chosen again")
	await click_at(control.count.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_UP)
	await click_at(control.count.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_DOWN)
	expect(control.value == 20 and game.state.status.turn() == start, "changing length spends no game turns")


func _maximum_duration() -> void:
	await settle_camera()
	var counter := game.hud.action_bar.rest_count
	await click_control(counter.count)
	await get_tree().create_timer(0.2).timeout
	var menu := counter.choices
	if not expect(menu.visible, "presets open at the largest UI scale"):
		return
	var bottom := Vector2(menu.position) + Vector2(menu.size.x * 0.5, menu.size.y * (1.0 - 0.5 / menu.item_count))
	await click_at(bottom)
	await get_tree().create_timer(0.3).timeout
	if not expect(not menu.visible and counter.value == 999 and counter.more.disabled, "choosing 999 disables plus"):
		await press(KEY_ESCAPE)
	expect(get_viewport().get_visible_rect().encloses(game.hud.action_bar._dock.get_global_rect()), "the widest count fits on the smallest display")
	await screenshot("maximum")
	counter.value = 20


func _check_hp_label(delta: int) -> void:
	var column := game.feedback._hp_label
	var active := game.world.floaters.get_children().filter(func(node: Node) -> bool:
		return node.get_meta("number_at", Vector2i(-1, -1)) == game.state.map.hero and not node.is_queued_for_deletion())
	expect(active.size() == 1 and is_instance_valid(column), "one HP total on the hero")
	if is_instance_valid(column):
		expect(column.get_child(0).text == "%+d HP" % delta, "the number matches the full health change")


func _rest() -> int:
	await get_tree().create_timer(0.25).timeout
	var turn := game.state.status.turn()
	mark()
	await click_control(game.hud.action_bar._buttons.rest)
	for i in (4 if game.state.number_pad else 3):
		await wait_for_command_prompt()
	await get_tree().create_timer(0.12).timeout
	return game.state.status.turn() - turn


func _result() -> String:
	var label := game.hud.feed._notice
	return label.text if is_instance_valid(label) else ""
