extends Scenario
## Rest uses native counted search. The HUD names the action the player
## chose and keeps engine news visible even when interrupted.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Aria-Val-Hum-Fem-Law", "status/resting")
	await press(KEY_ESCAPE)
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
	hp = game.state.status.hp()
	elapsed = await _rest()
	expect(elapsed > 0 and elapsed < 20, "nearby monsters cut the rest short")
	expect(_result().begins_with("Rest interrupted · %d of 20 turns" % elapsed), "a shorter rest identifies the interruption (%s)" % _result())
	var feed := game.hud.feed
	expect(not feed._lines.is_empty() and not feed._lines[-1].text.contains("searching"), "the native interruption leaves room for the attack in the feed")
	expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return e.text == "You stop searching."), "original message kept in history")
	_check_hp_label(game.state.status.hp() - hp)
	await screenshot("interrupted", 0.12)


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
