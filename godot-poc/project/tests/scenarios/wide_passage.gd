extends Scenario
## Two adjacent corridors once looked like a wall at the edge of sight.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Vale-Val-Hum-Fem-Law", "map/wide-passage")
	await press_pad(JOY_BUTTON_B)
	await settle_camera()
	var state := game.state
	var ways := state.wayfinding
	var home := state.map.hero
	for i in 6:
		mark()
		await press_pad(JOY_BUTTON_DPAD_RIGHT)
		await wait_for_command_prompt()
	await settle_camera()
	var top := home + Vector2i(7, 0)
	var bottom := top + Vector2i.DOWN
	await screenshot("edge")
	if not expect(ways.passages.size() == 1 and ways.passage_ahead(Vector2i.RIGHT) == top, "one marker in the hero's lane"):
		return
	expect(ways.passage_edges.get(bottom) == Vector2i.RIGHT, "no stone trim across the other lane")
	expect(not ways.can_hint_after_pause() and ways.bend_path(state.map.hero).is_empty(), "no secret door or corner prompt")
	mark()
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("change-lane")
	if not expect(ways.passages.size() == 1 and ways.passage_ahead(Vector2i.RIGHT) == bottom, "switching lanes moves the marker"):
		return
	var beyond := bottom + Vector2i.RIGHT
	expect(not state.map.is_explored(beyond) and ways.path_to(beyond).is_empty(), "no route beyond sight")
	var turn := state.status.turn()
	mark()
	await click_cell(bottom)
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("further")
	expect(state.map.hero == bottom and state.status.turn() == turn + 1, "one click takes exactly one step")
	expect(ways.passage_ahead(Vector2i.RIGHT) == beyond and state.map.is_explored(beyond), "light reveals the next marker")
