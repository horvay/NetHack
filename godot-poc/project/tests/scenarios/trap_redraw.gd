extends "res://tests/support/dug_room.gd"
## Real actions from a first-time player's run. Finding the trap redraws
## the same floor and must leave the room and search marks visible.


func run() -> void:
	if not await enter_dug_room():
		return
	var map := game.state.map
	var hero := map.hero
	var trap := hero + Vector2i.LEFT
	var potion := hero + Vector2i(-3, 0)
	var gold := hero + Vector2i.UP
	var ways := game.state.wayfinding
	expect(not ways.traps.has(trap) and CellActions.click_intent(game.state, trap).id == "step", "no clue about the hidden trap")
	await hover_cell(potion)
	await screenshot("unknown-potion")
	expect(game.hud.inspector.title.text.to_lower() == "potion", "only the known item class is shown (%s)" % game.hud.inspector.title.text)
	await hover_cell(trap)
	await screenshot("corpse")
	var minimap := game.hud.minimap
	expect(minimap._contacts.get(trap) == "item", "only the visible corpse appears on the minimap")
	var dart := TileResolver.shared().texture("dart-trap")
	expect(dart != null and game.hud.inspector._icon.texture != dart, "the icon cannot betray a hidden trap")
	expect("corpse" in game.hud.inspector.title.text.to_lower(), "the gnome is clearly a corpse")
	mark()
	await type_text(";")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.mapTarget" and e.get("lifecycle") == "opened", "map target prompt")
	await click_cell(trap)
	await wait_for_command_prompt()
	var before := map.vision.duplicate()
	var since := events.size()
	mark()
	await click_cell(gold)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.45).timeout
	var clears := events_named("shim_clear_nhwindow", since).filter(func(e: Dictionary) -> bool: return e.window == 2)
	var grids := events_named("bridge_vision", since)
	note("%d map clears, %d new grids, same visibility %s" % [clears.size(), grids.size(), before == map.vision])
	expect(clears.size() > 0 and not grids.is_empty(), "the bridge resends sight even if the grid didn't change")
	expect(map.hero == gold and not map.blind and map.is_visible(map.hero) and map.is_visible(potion), "the room remains lit and in sight")
	expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return "find a dart trap" in e.text), "discovery caused a redraw")
	await screenshot("after-redraw")
	var found := game.state.status.turn()
	expect(ways.traps.get(trap, -1) == 50 and ways.path_to(trap).is_empty(), "the visible dart trap is excluded from route previews")
	await hover_cell(trap)
	await screenshot("revealed-hazard")
	var card := game.hud.inspector
	expect(not minimap._contacts.has(trap), "the warning replaces the minimap dot")
	var hover := InputEventMouseMotion.new()
	hover.position = minimap.local_of_cell(trap)
	minimap._on_input(hover)
	expect(minimap._canvas.tooltip_text == "Dart trap", "the minimap names the revealed danger")
	expect(card._icon.texture == dart, "the heading uses the known trap art, not the corpse")
	expect("corpse" in str(CellDescriber.describe(game.state, trap).lines), "the corpse is still listed")
	expect(not card.get_global_rect().has_point(game.world.screen_of_cell(potion)), "the potion stays in view")
	expect(game.hud.inspector._intent.text == "Trap options" and game.hud.inspector.title.text == "Dart trap", "the corpse no longer hides the hazard")
	await click_cell(trap)
	var options := game.dialogs.active as ContextMenu
	if not expect(options != null, "clicking a revealed trap pauses for a choice"):
		return
	var choices := options._buttons.map(func(b: Button) -> String: return b.get_meta("action", ""))
	expect(choices[0] == "look", "inspecting is the safe default")
	expect("untrap" in choices and "step" in choices and "look" in choices, "disarm, inspect and intentional step all available")
	await screenshot("trap-options")
	await press(KEY_ESCAPE)
	expect(map.hero == gold and game.state.status.turn() == found, "backing out costs no time")
	await hover_cell(potion)
	await screenshot("still-visible")
	expect(not str(CellDescriber.describe(game.state, potion).lines).contains("out of sight"), "a visible potion is not labeled remembered")
	mark()
	await click_cell(potion)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.42).timeout
	if not expect(map.hero == potion, "walked to the potion"):
		return
	var intent := CellActions.click_intent(game.state, trap)
	expect(intent.id == "approach" and intent.get("destination", trap) != trap, "a distant click stops beside a known trap")
	await hover_cell(trap)
	await screenshot("approach-trap")
	mark()
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == "pickup":
			await click_control(button)
			break
	await wait_for_command_prompt()
	expect(map.pile(potion).is_empty(), "picked up the potion")
	var lamp := 0
	for item in game.state.inventory:
		if "lamp" in ItemText.display_name(item).to_lower():
			lamp = int(item.objectId)
	mark()
	if not expect(lamp > 0 and game.input_router.execute_item(lamp, "apply"), "apply the lamp in the tester's pack"):
		return
	await wait_for_command_prompt()
	expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return "lamp is now on" in e.text), "the lamp is on")
	var turn := game.state.status.turn()
	mark()
	await click_control(game.hud.action_bar._buttons.rest)
	for i in 3:
		await wait_for_command_prompt()
	await get_tree().create_timer(0.2).timeout
	var result := game.hud.feed._notice
	if expect(is_instance_valid(result), "rest feedback is visible"):
		note("fast hero spent %d turns, %s" % [game.state.status.turn() - turn, result.text])
		expect(result.text.begins_with("Rested %d turns" % (game.state.status.turn() - turn)), "speed alone does not imply interruption")
	await screenshot("fast-rest")
