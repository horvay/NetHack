extends Scenario
## Two release-core journeys start here. The Archeologist digs to a
## generated room containing loot and a hidden trap. The test runner
## pairs seed 74 with the original full-moon calendar.

func enter_dug_room() -> bool:
	get_window().size = Vector2i(1600, 900)
	await start_game("Indy-Arc-Dwa-Mal-Law", "74")
	await press(KEY_ESCAPE)
	var pick := ""
	for item in game.state.inventory:
		if "pick-axe" in ItemText.display_name(item).to_lower():
			pick = char(int(item.selector))
	if not expect(not pick.is_empty(), "started with a pick-axe"):
		return false
	mark()
	await press(KEY_UP)
	await wait_for_command_prompt()
	var map := game.state.map
	var ways := game.state.wayfinding
	for i in 8:
		if map.depth >= 3:
			break
		mark()
		await type_text("a")
		await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and "apply" in str(e.get("query", "")).to_lower(), "apply prompt")
		await type_text(pick)
		await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and "dig" in str(e.get("query", "")).to_lower(), "dig direction")
		await type_text(">")
		await wait_for_command_prompt()
	await get_tree().create_timer(1.45).timeout
	note("depth %d at %s, room %s, threats %s doors %s openings %s" % [map.depth, map.hero, ways.current_room(), ways.threatened, ways.doors, ways.openings])
	return expect(map.depth == 3, "reached the third floor with the pick-axe")
