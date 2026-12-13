extends Scenario
## Move through a doorway while blind. A neighboring dark square gives
## only a direction, with the same result as one normal movement key.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.apply_ui_scale()
	await start_fixture("Runa-Val-Hum-Fem-Law", "status/near-hungry-with-potions")
	await _settle()
	if game.dialogs.active is RecordScreen:
		await click_control(game.dialogs.active.footer.get_child(-1))
		await _settle()
	await click_control(game.hud.action_bar._buttons.inventory)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "the pack is open"):
		return
	mark()
	for slot in pack._slots:
		if "blindness" in ItemText.display_name(slot.item):
			await click_control(slot, true)
			break
	await wait_for_command_prompt(5.0)
	await _settle()
	var map := game.state.map
	if not expect(map.blind, "NetHack reports blindness after drinking"):
		return
	expect(game.world.actors.hero_node().z_index > game.world.fog.z_index, "the hero stands above remembered terrain")
	var door := map.hero + Vector2i.LEFT
	mark()
	await click_cell(door)
	await wait_for_command_prompt(5.0)
	await _settle()
	var next := door + Vector2i.LEFT
	var far := next + Vector2i.LEFT
	if not expect(map.hero == door and not map.is_explored(next) and not map.is_explored(far), "two unseen squares beyond the doorway"):
		await screenshot("door")
		return
	var turn := game.state.status.turn()
	var since := events.size()
	var inspector := game.hud.inspector
	await hover_cell(far)
	await click_cell(far)
	await _settle()
	expect(not inspector.visible and map.hero == door and game.state.status.turn() == turn, "an unknown destination never starts travel")
	await hover_cell(next)
	await _settle()
	expect(inspector.visible and inspector.title.text == "Unexplored" and not inspector._icon.visible and not inspector.lines.visible, "the hover reveals no terrain, creature or object")
	expect("west" in inspector._intent.text, "the hint describes the direction")
	await screenshot("unseen-neighbor")
	await click_cell(next, MOUSE_BUTTON_RIGHT)
	await _settle()
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu and menu._buttons.size() == 2 and menu._buttons[0].get_meta("action") == "feel" and menu._buttons[1].get_meta("action") == "search", "only a step and a search are offered"):
		return
	var rect := menu._panel.get_global_rect()
	expect(not rect.has_point(game.world.screen_of_cell(door)) and not rect.has_point(game.world.screen_of_cell(next)), "the action list leaves both squares visible")
	await screenshot("unseen-actions")
	await click_at(Vector2(20, 290))
	await _settle()
	expect(not game.dialogs.owns_input() and commands_run(0, since).is_empty(), "inspecting a dark square is free")
	mark()
	await click_cell(next)
	await wait_for_command_prompt(5.0)
	await _settle()
	var key := game.state.direction_key(Vector2i.LEFT)
	expect(commands_run(key.unicode_at(0), since).size() == 1 and events_named("bridge_map_click_accepted", since).is_empty(), "one direction key without an assisted map click")
	expect(map.hero == next and game.state.status.turn() == turn + 1 and map.blind, "one step west while blind")
	await screenshot("one-step")


func _settle() -> void:
	await get_tree().create_timer(0.36).timeout
