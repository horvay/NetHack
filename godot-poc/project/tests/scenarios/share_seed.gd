extends Scenario
## The menu's Copy seed should reproduce a fresh starting room with
## the same character and options, even when the seed field was blank.


func run() -> void:
	expect(App.normalize_seed("18446744073709551615") == "18446744073709551615" and App.normalize_seed("00089") == "89", "all 64 bits survive the decimal copy")
	var character := "Vale-Val-Hum-Fem-Law"
	await start_game(character, "")
	await press(KEY_ESCAPE)
	await settle_camera()
	var original := _starting_room()
	var number := game.state.seed
	var seeds := events_named("bridge_seed")
	note("%d engine seed requests, %s" % [seeds.size(), seeds.map(func(e: Dictionary) -> String: return str(e.get("source", "")))])
	if not expect(number != "", "a fresh adventure has a shareable seed"):
		return
	expect(not seeds.is_empty() and seeds.all(func(e: Dictionary) -> bool: return e.seed == number), "all startup requests agree on the chosen seed")
	await screenshot("random-start")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.32).timeout
	var menu := game.dialogs.active as GameMenu
	if not expect(menu != null, "the pause menu is available"):
		return
	var buttons := menu.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Copy seed")
	if not expect(buttons.size() == 1, "one copy control"):
		return
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		var previous := DisplayServer.clipboard_get()
		await click_control(buttons[0])
		expect(DisplayServer.clipboard_get() == number and buttons[0].text == "Copied", "the full number reaches the clipboard")
		DisplayServer.clipboard_set(previous)
	await screenshot("copied")
	await press(KEY_ESCAPE)
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await start_game(character, number)
	await press(KEY_ESCAPE)
	await settle_camera()
	await screenshot("same-room")
	expect(game.state.seed == number and _starting_room() == original, "the copied seed recreates the hero, room, nearby creatures and starting items")


func _starting_room() -> Array:
	var state := game.state
	var floor_plan := []
	for i in state.map.cells.size():
		var cell: Variant = state.map.cells[i]
		if cell != null:
			floor_plan.append([i, cell.get("semanticKind"), cell.get("semanticName"), cell.get("backgroundCmap")])
	return [state.map.hero, state.status.hp(), state.status.energy(), floor_plan,
		state.inventory.map(func(item: Dictionary) -> String: return ItemText.display_name(item))]
