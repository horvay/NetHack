extends Scenario
## Searching from a corridor end outlines blank squares, too. Feedback
## should acknowledge the same attempts there without revealing terrain.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Liriel-Ran-Elf-Fem-Cha", "map/dark-elbow")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var ways := state.wayfinding
	var start := state.map.hero
	var rock := start + Vector2i.RIGHT
	var bend := start + Vector2i.ONE
	var walls := ways._walls.duplicate()
	var open := ways.openings.duplicate()
	var dark := state.map.cell(rock).duplicate(true)
	expect(Terrain.classify(dark).kind == Terrain.Kind.STONE, "the corridor ends against bare rock")
	expect(ways.searched.is_empty(), "no tally before a search")
	var button: Button = game.hud.action_bar._buttons.search
	for i in 3:
		mark()
		await click_control(button)
		await wait_for_command_prompt()
		if i == 0:
			await screenshot("first-try")
	await screenshot("three-tries")
	expect(ways.searched.get(rock, 0) == 3, "the three searches covered the blank square")
	expect(not ways.searched.has(bend), "a passage stays clear")
	expect(not ways.searched.has(rock + Vector2i.RIGHT), "no tallies beyond reach")
	expect(walls == ways._walls and open == ways.openings and state.map.cell(rock) == dark, "attempts do not reveal a wall or close off a route")
	await hover_cell(bend)
	await screenshot("after-search")
	expect(ways.bend_path(start) == [bend], "the diagonal exit remains available")
