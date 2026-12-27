extends Scenario
## Vale's mouse-only route. A player can reach the last room, then start
## searching immediately, without ever wandering back and forth.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Vale-Val-Hum-Fem-Law", "map/last-room")
	await click_control(game.dialogs.active.footer.get_child(-1))
	await settle_camera()
	var state := game.state
	var map := state.map
	var first := map.hero
	var ways := state.wayfinding
	var tip := game.hud.exploration_tip
	var search: Button = game.hud.action_bar._buttons.search
	await _search_once(search)
	expect(not tip.visible and not ways.stalled, "searching with a visible door does not suggest secrets")
	var retried := false
	for offset in [3, 7]:
		var door := first + Vector2i(offset, 0)
		if not expect(ways.doors.has(door), "an ordinary door is in sight"):
			return
		for i in 6:
			if not ways.doors.has(door):
				break
			note("At %s, click %s (%s)" % [map.hero, door, CellActions.click_intent(state, door).label])
			mark()
			if state.resisted_door == door:
				var buttons := game.hud.action_bar._context_box.get_children().filter(func(b: Button) -> bool: return b.get_meta("action_id", "") == "open" and "Try door again" in b.text)
				await hover_cell(door)
				if not retried:
					await screenshot("try-again")
				if not expect(buttons.size() == 1 and "Try door again" in game.hud.inspector._intent.text, "a resisted door offers another try on the map and the dock"):
					return
				retried = true
				await click_control(buttons[0])
			else:
				await click_cell(door)
			await wait_for_command_prompt(3)
			await get_tree().create_timer(0.45).timeout
		if not expect(not ways.doors.has(door), "reached and opened the door"):
			return
		expect(state.resisted_door == Wayfinding.NONE, "opening the door retires the retry")
		if offset == 3:
			note("Walk to the far end of the corridor")
			mark()
			await click_cell(door + Vector2i.RIGHT * 3)
			await wait_for_command_prompt()
			await settle_camera()
	expect(retried, "the fixture exercised the alternate open action")
	note("Cross to the last room")
	var end := first + Vector2i(12, 0)
	mark()
	await click_cell(end - Vector2i(2, 0))
	await wait_for_command_prompt()
	await settle_camera()
	if not expect(map.hero == end - Vector2i(2, 0) and not tip.visible, "the last room, reached directly"):
		note("hero %s desired %s, wandering %d, openings %s, doors %s" % [map.hero, end - Vector2i(2, 0), ways._stale_steps, ways.openings, ways.doors])
		return
	await _search_once(search)
	await get_tree().create_timer(0.35).timeout
	expect(ways.stalled and tip.visible and tip._active == "secrets", "first unproductive search with no visible route brings up the picture")
	await screenshot("tried-search")
	mark()
	await click_cell(end - Vector2i.RIGHT)
	await wait_for_command_prompt()
	await settle_camera()
	for i in 3:
		if ways.doors.has(end):
			break
		await _search_once(search)
	await get_tree().create_timer(0.3).timeout
	await screenshot("repeat-here")
	if not ways.doors.has(end):
		expect(ways.searched.get(end, 0) == 3 and ways.stalled, "three searches marked beside the wall")
		expect(game.hud.feed._lines[-1].text == "Searched 3 turns · Try a new wall", "only this position counts toward the prompt to explore another wall")


func _search_once(search: Button) -> void:
	var before := game.state.status.turn()
	mark()
	await click_control(search)
	await wait_for_command_prompt()
	var label: Label = game.hud._stat_labels.T
	note("Search at turn %d, status %d, %s" % [before, game.state.status.turn(), label.text])
	expect(label.text == "Turn %d" % (before + 1), "one search updates the counter")
