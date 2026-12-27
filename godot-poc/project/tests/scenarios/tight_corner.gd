extends Scenario
## A Ranger saw a walkable diagonal but only got the reason for the
## blockage with the keyboard. Let NetHack decide if the load fits.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Vale-Val-Hum-Fem-Law", "map/tight-corner")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var gap := start + Vector2i.ONE
	var far := gap + Vector2i.RIGHT
	var axes := state.inventory.filter(func(i: Dictionary) -> bool: return "battle-axe" in ItemText.display_name(i))
	if not expect(axes.size() == 1 and state.map.is_explored(gap), "the bend and the gear are known"):
		note("load %s, gap %s" % [state.inventory, state.map.cell(gap)])
		await screenshot("setup")
		return
	expect(state.map.is_explored(far) and state.wayfinding.path_to(far).is_empty(), "the tile beyond the bend is visible but has no clear route")
	mark()
	await click_cell(far)
	await wait_for_command_prompt()
	await settle_camera()
	var notice := game.hud.feed._notice
	expect(state.map.hero == start and is_instance_valid(notice) and "No clear route" in notice.text, "travel gives feedback even when it cannot get started")
	await screenshot("travel")
	await hover_cell(gap)
	await get_tree().create_timer(0.42).timeout
	await screenshot("corner")
	var before := state.status.turn()
	mark()
	await click_cell(gap)
	await wait_for_command_prompt()
	await settle_camera()
	var card := game.feedback._callout
	note("attempt %s to %s, turn %d to %d, %s" % [start, state.map.hero, before, state.status.turn(), state.messages.recent(2)])
	expect(state.map.hero == start and state.status.turn() == before, "a failed squeeze costs no turn")
	expect(is_instance_valid(card) and card.visible and card.get_meta("cell") == gap and "too much" in card.get_child(0).text.to_lower(), "the native reason appears next to the blocked square")
	await screenshot("too-heavy")
	mark()
	await type_text("d")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and str(e.get("query", "")).to_lower().contains("drop"), "what to drop")
	await type_text(char(int(axes[0].selector)))
	await wait_for_command_prompt()
	await settle_camera()
	before = state.status.turn()
	mark()
	await click_cell(gap)
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == gap and state.status.turn() == before + 1, "the same click crosses the gap with less gear")
	expect(not is_instance_valid(game.feedback._callout), "the old warning has cleared")
	await screenshot("through")
