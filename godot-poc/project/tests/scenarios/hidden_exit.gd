extends Scenario
## A first visit to a floor with no visible exit. Walk, search, open and
## descend using only the map and HUD. Nothing knows where the exit really
## is until the engine uncovers it.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Lark-Val-Hum-Fem-Law", "map/hidden-exit")
	var spawn := game.state.map.hero
	await click_control(game.dialogs.active.footer.get_child(-1))
	await get_tree().create_timer(0.4).timeout
	expect(game.state.map.hero == spawn and game.state.status.turn() == 1 and events_named("bridge_map_click_accepted", 0).is_empty(), "entering the dungeon never clicks through to the map")
	var map := game.state.map
	var start := map.hero
	var wall := start + Vector2i(7, 0)
	var tip := game.hud.exploration_tip
	var ways := game.state.wayfinding
	expect(not tip.visible and app.settings.seen_tips.is_empty(), "no interruption at spawn")
	expect(ways.doors.is_empty() and not ways.has_descent(), "neither a door nor a way down is known")
	expect(ways.openings.is_empty(), "the visible room has no unexplored opening")
	await press(KEY_TAB)
	var places := game.hud.action_bar.landmarks
	expect(places.visible and places.buttons.up.visible and not places.buttons.down.visible and not places.buttons.door.visible and not places.buttons.passage.visible, "the map presents only the known staircase")
	await press(KEY_F9)
	await screenshot("no-spoilers")
	expect(places.selected == spawn and places.walk.disabled, "a secret exit cannot be targeted")
	await press(KEY_TAB)
	await settle_camera()
	for i in 2:
		mark()
		await click_control(game.hud.action_bar._buttons.wait)
		await wait_for_command_prompt()
	expect(not ways.stalled, "waiting is not wandering")
	var since := events.size()
	await hover_cell(wall)
	var intent := CellActions.click_intent(game.state, wall)
	if not expect(intent.id == "approach" and intent.destination == wall + Vector2i.LEFT, "a distant wall offers to walk up to it"):
		return
	expect(ways.path_to(intent.destination).size() == 6, "the preview stops before the wall")
	expect(CellActions.click_intent(game.state, start + Vector2i(-5, 0)).label == intent.label, "ordinary and unrevealed walls look identical")
	await screenshot("walk-to-wall")
	mark()
	await click_cell(wall)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.65).timeout
	if not expect(map.hero == wall + Vector2i.LEFT and events_named("bridge_map_click_accepted", since).size() == 1 and commands_run(115, since).is_empty(), "one trip, no automatic search"):
		note("hero %s, wanted %s" % [map.hero, wall + Vector2i.LEFT])
		return
	expect(not tip.visible, "one long trip alone does not trigger a hint")
	for pos in [map.hero + Vector2i.DOWN, map.hero]:
		mark()
		await click_cell(pos)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.3).timeout
	note("stalled=%s doors=%s openings=%s" % [ways.stalled, ways.doors, ways.openings])
	await screenshot("picture-hint")
	if not expect(tip.visible and tip._active == "secrets" and not game.dialogs.owns_input(), "non-modal picture hint after wandering"):
		return
	expect(Settings.load_or_default().seen_tips.has("secrets"), "first encounter persists")
	expect(tip.photos.before.texture != tip.photos.after.texture, "both game frames shown")
	expect(not tip.get_global_rect().intersects(game.hud.hero_card.get_global_rect()) and not tip.get_global_rect().intersects(game.hud.minimap.get_global_rect()), "the hint fits between the corner panels")
	await hover_cell(wall)
	await screenshot("search-area")
	expect(CellActions.click_intent(game.state, wall).id == "search", "an adjacent wall offers a search")
	since = events.size()
	mark()
	await click_cell(wall)
	await wait_for_command_prompt()
	expect(map.hero == wall + Vector2i.LEFT and commands_run(115, since).size() == 1, "clicking an adjacent wall searches for a single turn")
	if ways.doors.is_empty():
		expect("No luck yet" in game.state.messages.recent(1)[0].text, "a miss is not a guarantee")
		expect(ways.searched.has(wall) and ways.searched.has(wall + Vector2i.UP) and ways.searched.has(wall + Vector2i.DOWN), "all three wall squares were tried, including the diagonals")
		expect(not ways.searched.has(wall + Vector2i.UP * 2), "nothing outside the search area marked")
		await hover_cell(wall)
		expect(_context("Search again · 10 turns") != null, "a mark makes it explicit that the wall can be tried again")
		await screenshot("search-missed")
	for attempt in 6:
		if not ways.doors.is_empty():
			break
		var repeated := _context("Search")
		if not expect(repeated != null, "a repeated search is an explicit choice"):
			return
		mark()
		await click_control(repeated)
		# NetHack asks for the next digit after 1 and 0, then
		# returns to the normal command prompt after the search.
		for i in 3:
			await wait_for_command_prompt()
		await get_tree().create_timer(0.2).timeout
	await get_tree().create_timer(0.4).timeout
	if not expect(Terrain.classify(map.cell(wall)).kind == Terrain.Kind.DOOR_CLOSED, "an actual search roll discovered the exit"):
		return
	expect(not tip.visible and not ways.stalled and _context("Search") == null, "the new door retires the hint and the repeat action")
	expect(not ways.has_descent(), "no view through the closed door")
	await screenshot("door-found")
	var discovery_turn := game.state.status.turn()
	mark()
	await click_control(game.hud.action_bar._buttons.search)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.25).timeout
	var log := game.state.messages.recent(3)
	var feed := game.hud.feed._lines
	expect(game.state.status.turn() == discovery_turn + 1 and log[-1].has("search_turns"), "the extra click still costs one turn and stays in history")
	expect(feed.any(func(l: Label) -> bool: return "find a hidden door" in l.text) and feed.all(func(l: Label) -> bool: return "No luck yet" not in l.text), "extra click never contradicts the discovery")
	expect(feed[-1].text == "Searched again · 1 turn", "the second click is accounted for")
	await screenshot("extra-search")
	var before := game.world.screen_of_cell(wall)
	mark()
	await click_cell(wall)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.65).timeout
	var down := wall + Vector2i(2, 0)
	expect(ways.has_descent() and ways.stairs.has(down), "the open door reveals the way down")
	expect(before.distance_to(game.world.screen_of_cell(wall)) < 1.0, "the camera stayed still as the new room appeared")
	await hover_cell(down)
	await screenshot("stairs-revealed")
	mark()
	await click_cell(down)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.75).timeout
	if not expect(map.hero == down and map.depth == 1, "travel stops on the stairs"):
		return
	await screenshot("go-down")
	var descend := _context("Go down")
	if not expect(descend != null, "the stair action is on the dock"):
		return
	mark()
	await click_control(descend)
	await wait_for_command_prompt()
	expect(map.depth == 2 and not ways.stalled and not tip.visible, "used the stairs to continue")
	expect(ways.searched.is_empty(), "search marks stay on the old floor")
	await screenshot("next-floor", 1.1)


func _context(prefix: String) -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button is Button and button.text.begins_with(prefix):
			return button
	return null
