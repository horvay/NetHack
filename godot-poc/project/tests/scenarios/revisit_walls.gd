extends Scenario
## Solid walls guarantee a complete circuit without scripting search rolls.
## A second pass must be discoverable even when we disable all picture hints.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.settings.exploration_tips = false
	app.apply_ui_scale()
	await start_fixture("Lark-Val-Hum-Fem-Law", "map/walled-room")
	await press(KEY_ESCAPE)
	var ways := game.state.wayfinding
	var map := game.state.map
	for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
		mark()
		await click_cell(map.hero + dir)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.22).timeout
	if not expect(ways.stalled and not game.hud.exploration_tip.visible, "the contextual choices are independent of hints"):
		return
	var revisited := false
	for i in 12:
		var walk := _button("next-wall")
		var dest := ways.next_wall()
		if not expect(walk != null and dest != Wayfinding.NONE, "a real walk is available"):
			return
		revisited = walk.text.begins_with("Revisit wall")
		if revisited:
			expect(game.hud.feed._lines.filter(func(line: Label) -> bool: return line.get_meta("search", false)).size() <= 1, "one result while searching across successive positions")
			expect(ways.searched.size() >= 20, "the first circuit covered the wall faces")
			var hover := InputEventMouseMotion.new()
			hover.position = _window_point(walk.get_global_rect().get_center())
			hover.global_position = hover.position
			Input.parse_input_event(hover)
			await get_tree().create_timer(0.22).timeout
			expect(game.world._preview_walls and game.world._route_target == dest, "the number preview belongs to the next search location")
			await screenshot("marked-walls")
		mark()
		await click_control(walk)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.38).timeout
		var search := _button("search-many")
		if not expect(search != null and map.hero == dest, "approaching consumes only movement"):
			return
		if revisited:
			expect(search.text == "Search again · 10 turns", "the button invites another attempt")
			await screenshot("second-pass")
		if i == 0:
			await screenshot("fresh-wall")
		var search_rect := search.get_global_rect()
		var walk_rect := _button("next-wall").get_global_rect()
		var turn := game.state.status.turn()
		mark()
		await click_control(search)
		for j in 4:
			await wait_for_command_prompt()
		await get_tree().create_timer(0.25).timeout
		if i == 0 or revisited:
			note("Search %s to %s, walk %s to %s" % [search_rect, _button("search-many").get_global_rect(), walk_rect, _button("next-wall").get_global_rect()])
		expect(_button("search-many").get_global_rect().is_equal_approx(search_rect), "the search target stays put on repeat")
		expect(_button("next-wall").get_global_rect().is_equal_approx(walk_rect), "the next wall is still in the same place")
		if i == 0:
			await screenshot("search-again")
		expect(map.hero == dest and game.state.status.turn() - turn == 10, "number-pad search commits ten turns without stepping")
		expect(ways.revisiting(dest) and not game.hud.exploration_tip.visible, "gold marks stay available without a popup")
		if revisited:
			for step: Vector2i in Wayfinding.STEPS:
				var pos := dest + step
				if ways.searched.has(pos):
					expect(ways.searched[pos] >= 20, "a second pass updates the tally")
					await hover_cell(pos)
					await screenshot("repeat-tally")
					var box := game.hud.inspector.get_global_rect()
					expect(not box.intersects(game.hud.minimap.get_global_rect()) and not box.intersects(game.hud.hero_card.get_global_rect()), "the count is clear of the corner panels")
					await _inspect_wall(pos)
					break
			break
	if not expect(revisited, "a marked wall can be chosen again"):
		return
	expect("marks" not in app.settings.seen_tips, "disabled assistance never spends the tally reminder")
	# A player already familiar with searching can still get stuck here.
	app.settings.remember_tip("secrets")
	app.settings.exploration_tips = true
	for i in 4:
		mark()
		await click_control(game.hud.action_bar._buttons.search)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.28).timeout
		var last := game.hud.feed._lines[-1].text
		if "Marked walls" in last:
			expect(not is_instance_valid(game.feedback._callout), "a new search clears the look result")
			expect(not game.hud.exploration_tip.visible, "the result line needs no second popup")
			await screenshot("try-again")
			break
	if not expect("marks" in Settings.load_or_default().seen_tips, "a first exhausted circuit explains the tally once"):
		return
	mark()
	await click_control(game.hud.action_bar._buttons.search)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.28).timeout
	expect(not ("Marked walls" in game.hud.feed._lines[-1].text), "further tries have ordinary results")
	var log := game.state.messages.entries
	expect(log.filter(func(entry: Dictionary) -> bool: return "Marked walls" in str(entry.get("caption", ""))).size() == 1, "the first pass only")
	expect(log.filter(func(entry: Dictionary) -> bool: return entry.has("search_turns")).size() > 3, "full history keeps the individual attempts")


func _inspect_wall(cell: Vector2i) -> void:
	var turn := game.state.status.turn()
	await click_cell(cell, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "the wall has a context menu"):
		return
	for button in menu._buttons:
		if button.get_meta("action", "") == "look":
			mark()
			await click_control(button)
			await wait_for_command_prompt()
			await screenshot("look-at-wall")
			var callout := game.feedback._callout
			expect(is_instance_valid(callout) and callout.get_meta("cell") == cell, "the answer stays on the chosen wall")
			var caption := game.hud.feed._lines[-1].text
			expect("wall" in caption.to_lower() and " or " not in caption, "the feed shows only the actual finding (%s)" % caption)
			expect(game.state.status.turn() == turn, "looking at a wall costs no turn")
			return
	fail("no look action for the marked wall")


func _button(id: String) -> Button:
	for child in game.hud.action_bar._context_box.get_children():
		if child.get_meta("action_id", "") == id:
			return child
	return null
