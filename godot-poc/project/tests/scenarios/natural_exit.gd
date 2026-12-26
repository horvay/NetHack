extends "res://tests/support/dug_room.gd"
## Release-core field check. This seed has a lit room on the third floor
## reached with the Archeologist's ordinary pick-axe. Use only the HUD
## to find an exit on the freshly generated floor.


func run() -> void:
	if not await enter_dug_room():
		return
	var ways := game.state.wayfinding
	var map := game.state.map
	await screenshot("depth-three")
	if not expect(map.depth == 3 and ways.doors.is_empty() and ways.openings.is_empty() and not ways.has_descent(), "arrived in a generated room with no obvious exit"):
		return
	expect(not ways.stalled and not game.hud.exploration_tip.visible, "free to look around on arrival")
	for i in 5:
		mark()
		await click_cell(map.hero + Vector2i.LEFT)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.21).timeout
	await screenshot("natural-hint")
	if not expect(ways.stalled and game.hud.exploration_tip.visible, "real exploration triggers the hint"):
		return
	for i in 24:
		if not ways.stalled:
			break
		if i != 0:
			if not await _choose("next-wall", 1):
				return
			# The engine can find the secret during travel itself.
			# A search would no longer be offered in that case.
			if not ways.stalled:
				break
		if not await _choose("search-many", 3):
			return
		note("stop %d at %s, turn %d, walls tried %d" % [i + 1, map.hero, game.state.status.turn(), ways.searched.size()])
		if i == 0 and ways.stalled:
			await screenshot("working-around")
	await screenshot("outcome")
	expect(not ways.stalled and not game.hud.exploration_tip.visible, "a new route or threat retires the hint")
	expect(not ways.doors.is_empty() or not ways.openings.is_empty(), "the engine revealed a way out")
	expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return "find a hidden" in e.text), "the native engine reports a discovery")
	expect(not game.hud.action_bar._context_box.get_children().any(func(b: Node) -> bool: return b.get_meta("action_id", "") == "search-many"), "the search action has retired")


func _choose(id: String, prompts: int) -> bool:
	for child in game.hud.action_bar._context_box.get_children():
		if child.get_meta("action_id", "") != id:
			continue
		mark()
		await click_control(child)
		for i in prompts:
			await wait_for_command_prompt()
		await get_tree().create_timer(0.38).timeout
		return true
	fail("no contextual action %s at %s" % [id, game.state.map.hero])
	await screenshot("missing-action")
	return false
