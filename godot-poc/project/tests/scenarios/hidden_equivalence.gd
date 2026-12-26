extends Scenario
## Two real floors differ only in which wall hides a door. Before a
## discovery neither the inspector nor the suggested walking route may
## tell them apart. No debug peek or private terrain in production.


func run() -> void:
	var first := await _visit("map/hidden-exit")
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	var other := await _visit("map/hidden-exit-offset")
	expect(first.size() == 4 and first == other, "same hover labels, destinations, paths and tally with another hidden door")


func _visit(id: String) -> Array:
	await start_fixture("Lark-Val-Hum-Fem-Law", id)
	await press(KEY_ESCAPE)
	var origin := game.state.map.hero
	var ways := game.state.wayfinding
	for key in [KEY_DOWN, KEY_UP, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		mark()
		await press(key)
		await wait_for_command_prompt()
	await get_tree().create_timer(0.2).timeout
	var visits := []
	for i in 4:
		var target := ways.next_wall()
		var record := [target - origin, ways.path_to(target), ways.searched.duplicate()]
		for delta in [Vector2i(7, 1), Vector2i(7, 0)]:
			record.append(CellDescriber.describe(game.state, origin + delta))
			record.append(CellActions.click_intent(game.state, origin + delta))
		visits.append(record)
		if not expect(target != Wayfinding.NONE and ways.doors.is_empty(), "the door is still unrevealed on %s" % id):
			break
		if i == 3:
			break
		for action in ["Walk to wall" if i == 0 else "Next wall", "Search 10 turns"]:
			var choice: Button = null
			for child in game.hud.action_bar._context_box.get_children():
				if child is Button and child.text.begins_with(action):
					choice = child
			if not expect(choice != null, "the same contextual choice is available on %s" % id):
				return []
			mark()
			await click_control(choice)
			for prompt in (3 if action == "Search 10 turns" else 1):
				await wait_for_command_prompt()
			await get_tree().create_timer(0.22).timeout
	return visits
