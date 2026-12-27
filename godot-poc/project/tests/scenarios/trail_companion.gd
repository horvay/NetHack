extends Scenario
## Replay the start of Liriel's adventure. The dog stops the first walk
## and falls behind in the dark. The next stone should need a real push.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_game("Liriel-Val-Dwa-Fem-Law", "17519337929819686876")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var home := state.map.hero
	var box := home + Vector2i(-7, 1)
	var ways := state.wayfinding
	if not expect(ways.pets == [home + Vector2i(-1, 1)] and ways.last_seen.is_empty(), "one dog in sight, no tracks"):
		return
	await hover_cell(box)
	await get_tree().create_timer(0.35).timeout
	await _walk(box)
	var callout := game.feedback._callout
	await screenshot("blocked", 0.28)
	if not expect(state.status.turn() == 2 and state.map.hero == home and is_instance_valid(callout) and callout.is_visible_in_tree(), "the dog interrupted the walk with a visible reason"):
		return
	var label := callout.find_children("*", "Label", true, false)[0] as Label
	expect("dog is in the way" in label.text, "the callout names the pet")
	var swap := callout.find_child("TakeAction", true, false) as Button
	expect(swap and "Swap" in swap.text, "the visible dog has a way past it")
	expect(not callout.get_global_rect().intersects(game.hud.minimap.get_global_rect()), "the pet action clears the minimap")
	expect(callout.size.y <= 64 and callout.size.x < 390, "the reason and any action fit on one line")
	await _walk(box)
	expect(state.map.hero == box and game.feedback._callout == null, "another click resumes travel and clears the reason")
	await _walk(home + Vector2i(-6, -1))
	await _walk(home + Vector2i(-7, -2))
	var seen := home + Vector2i(-6, -1)
	var turn := state.status.turn()
	if not expect(ways.pets == [seen], "the dog came around the bend"):
		return
	var dog := str(state.map.cell(seen).actorId)
	await screenshot("together", 0.21)
	var click_spot := Vector2.ZERO
	for i in 2:
		var marker := ways.passage_ahead(Vector2i.LEFT)
		var step := _action("follow")
		if not expect(marker == state.map.hero + Vector2i.LEFT and step != null and "Step" in step.text, "one known square means one step"):
			return
		mark()
		click_spot = step.get_global_rect().get_center()
		await click_control(step)
		await wait_for_command_prompt()
		await settle_camera()
		if not expect(state.map.hero == marker and state.status.turn() == turn + i + 1, "the action stops at the marker"):
			return
	var rock := state.map.hero + Vector2i.LEFT
	var options := _action("boulder-options")
	if not expect(options != null and CellActions.is_boulder(state.map.cell(rock)), "the rock is still ahead, awaiting a decision"):
		await screenshot("missing-boulder")
		return
	if not expect(ways.pets.is_empty() and ways.last_seen.has(seen), "the paw stays at the last visible position"):
		return
	await hover_cell(seen)
	await screenshot("last-seen")
	var description := CellDescriber.describe(state, seen)
	expect(description.lines.has("Little dog last seen · Turn %d" % turn), "the public sighting has the last turn")
	# The dog catches up along this corridor. No destination or actual
	# hidden position is read to find it.
	for i in 13:
		var push := _action("push")
		if i == 0:
			var before := state.status.turn()
			var feet := state.map.hero
			expect(options.get_global_rect().has_point(click_spot), "the next click hits the same part of the row")
			await click_at(click_spot)
			var menu := game.dialogs.active as ContextMenu
			await screenshot("choose-push")
			if not expect(menu != null and state.map.hero == feet and state.status.turn() == before, "a repeated walk click opens the boulder menu without pushing"):
				return
			var focus := get_viewport().gui_get_focus_owner()
			expect(focus == menu._buttons[0] and focus.get_meta("action", "") == "look", "the first choice and Enter both inspect the boulder")
			for button in menu._buttons:
				if button.get_meta("action") == "push":
					push = button
		if not expect(push != null, "there is a visible boulder to push"):
			return
		mark()
		await click_control(push)
		await wait_for_command_prompt()
		await settle_camera()
		if not ways.pets.is_empty():
			break
		var memory: Dictionary = ways._pet_sightings.get(dog, {})
		expect(memory.get("cell") == seen and memory.get("turn") == turn, "the memory never tracks movement in darkness")
		if state.map.actors().has(dog):
			expect(ways.last_seen.is_empty(), "infravision shows only the dog")
		else:
			expect(ways.last_seen.has(seen), "the paw remains on the last confirmed square")
	await screenshot("reunited")
	expect(not ways.pets.is_empty() and ways.last_seen.is_empty(), "sighting the same dog removes its past position")
	await _swap_after_stop()


func _swap_after_stop() -> void:
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	await start_game("Liriel-Val-Dwa-Fem-Law", "17519337929819686876")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var hero := state.map.hero
	await _walk(hero + Vector2i(-7, 1))
	var turn := state.status.turn()
	var offer := game.feedback._callout
	await screenshot("swap-choice")
	if not expect(is_instance_valid(offer) and offer.visible and state.wayfinding.pets.size() == 1, "one pet interrupts the trip"):
		return
	var pet: Vector2i = state.wayfinding.pets[0]
	var swap := offer.find_child("TakeAction", true, false) as Button
	if not expect(swap and CellActions.ARROWS[pet - hero] in swap.text, "the arrow points at this dog"):
		return
	mark()
	await click_control(swap)
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == pet and state.status.turn() == turn + 1 and not is_instance_valid(offer), "one step into the dog's square, without resuming travel")
	await screenshot("swapped")


func _action(id: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == id:
			return button
	return null


func _walk(cell: Vector2i) -> void:
	mark()
	await click_cell(cell)
	await wait_for_command_prompt()
	await settle_camera()
