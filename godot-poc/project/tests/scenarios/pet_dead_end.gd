extends Scenario
## A mouse player searched fourteen times because a kitten in the only
## exit made Walk to wall vanish. The unlit rock is searchable too.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "map/pet-dead-end")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var ways := state.wayfinding
	var end := state.map.hero
	var pet := end + Vector2i.LEFT
	note("passage %s, exit pet %s, openings %s, stalled %s" % [end, ways.passage_pet, ways.openings, ways.stalled])
	await screenshot("end")
	if not expect(ways.at_passage_end() and ways.passage_pet == pet, "a single visible pet occupies the return route"):
		return
	var turn := state.status.turn()
	await get_tree().create_timer(ExplorationTip.ARRIVAL_SECONDS + 0.55).timeout
	var swap := _button("pass-pet")
	var search := _button("search-many")
	await screenshot("search-or-swap")
	if not expect(ways.stalled and swap != null and search != null and _button("next-wall") == null, "offer a swap and counted search without routing through the kitten"):
		return
	expect(state.status.turn() == turn and "Search 10" in search.text, "the pause beside dark rock offers a search without spending a turn")
	expect(swap.icon != null and "←" in swap.text, "the swap shows the pet and direction")
	var action := CellActions.neighbour_actions(state).filter(func(a: Dictionary) -> bool: return a.id == "pass-pet")[0] as Dictionary
	var stale := action.duplicate()
	stale.actor = "old"
	var since := events.size()
	game.input_router.run_cell_action(end, stale)
	await get_tree().create_timer(0.25).timeout
	expect(commands_run(0, since).is_empty(), "a vanished pet cannot turn a swap into a step")
	mark()
	await click_control(swap)
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == pet and state.status.turn() == turn + 1, "one click swapped the hero and kitten")
	expect(_button("pass-pet") == null and _button("next-wall") != null, "the route to a wall is back")
	await screenshot("back-to-room")
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	app.settings.seen_tips.erase("secrets")
	await _resting_pet()


func _resting_pet() -> void:
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "map/resting-pet")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var ways := state.wayfinding
	var end := state.map.hero
	var turn := state.status.turn()
	var rock := end + Vector2i.RIGHT
	await get_tree().create_timer(ExplorationTip.ARRIVAL_SECONDS + 0.55).timeout
	expect(state.map.is_explored(rock) and Terrain.classify(state.map.cell(rock)).kind == Terrain.Kind.STONE, "the engine has identified rock at this end")
	await screenshot("kitten-asleep")
	expect(ways.passage_pet == end + Vector2i.LEFT and _button("pass-pet") == null, "a sleeping pet cannot swap places")
	await hover_cell(rock)
	expect("Search nearby" in game.hud.inspector._intent.text, "identified rock offers a search")
	mark()
	await click_cell(rock)
	await wait_for_command_prompt()
	await hover_cell(rock)
	expect(state.status.turn() == turn + 1 and "Search again" in game.hud.inspector._intent.text and "1 turn" in game.hud.inspector._intent.text, "a click on the outlined rock searched once")
	expect("Searched 1 turn" in game.hud.inspector._hint.text and "passage" in game.hud.inspector._hint.text, "the rock has a tally without promising a passage")
	await screenshot("search-on-map")
	var again := _button("search-many")
	if not expect(again != null and "again" in again.text, "the dark end still offers a count after one miss"):
		await screenshot("missing-count")
		return
	mark()
	await click_control(again)
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("counted-misses")
	var tip := game.hud.exploration_tip
	expect(tip.visible and "room wall next" in tip._hint.text, "the same picture suggests a fresh wall after a full pass")
	var back := _button("pass-pet")
	expect(back != null and "Step back" in back.text, "the awake kitten offers a way out")
	expect("marks" not in app.settings.seen_tips, "save the marked wall reminder for masonry")
	expect(state.status.turn() == turn + 11 and ways.searched.get(end + Vector2i.RIGHT, 0) == 11, "one attempt and a counted ten covered the rock")
	expect(state.map.hero == end and _button("search-many") != null, "misses never force travel")


func _button(id: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == id:
			return button
	return null
