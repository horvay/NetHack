extends Scenario
## A player tried to scroll the overview with Right, Right, Up. The
## directions should browse the map without walking the hero.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_game("Brunhild-Val-Hum-Fem-Law", "1001")
	await press(KEY_ESCAPE)
	await settle_camera()
	var start := game.state.map.hero
	var turn := game.state.status.turn()
	var since := events.size()
	await press_pad(JOY_BUTTON_BACK, 0.45)
	var bar := game.hud.action_bar
	if not expect(game.world.is_overview() and bar._browsing and not bar.keycaps.search.visible, "the map has its own cursor and controls"):
		return
	for button in [JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_RIGHT, JOY_BUTTON_DPAD_UP]:
		await press_pad(button, 0.13)
	expect(game.state.map.hero == start and game.state.status.turn() == turn, "the map directions were free")
	await screenshot("browse")
	await press_pad(JOY_BUTTON_B)
	expect(not game.world.away_from_hero() and not bar._browsing and not game.hud.inspector.visible, "back restored the ordinary view")
	await press_pad(JOY_BUTTON_BACK, 0.45)
	for i in 3:
		await press_pad(JOY_BUTTON_DPAD_LEFT, 0.14)
	var goal := start + Vector2i.LEFT * 3
	expect(game.world._hovered == goal and game.hud.inspector.visible, "the same path as a map click is previewed")
	expect(game.hud.inspector._intent.text.begins_with("A  ") and game.hud.inspector._route.size() == 3, "A marks the destination three steps away")
	expect(commands_run(0, since).is_empty() and game.state.status.turn() == turn, "no native command was sent to browse")
	await screenshot("walk-here")
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	await settle_camera()
	expect(game.state.map.hero == goal and not game.world.away_from_hero(), "A walked to the chosen square and restored the view")
	await screenshot("arrival")

	# The same pin can alternate between two weapons. LT must show what
	# will go into the main hand just like the map shortcut does.
	var original := ItemText.equipped(game.state, 0x100)
	var spare := ItemText.equipped(game.state, 0x400)
	var index := game.quick_items.ids.find(int(spare.get("objectId", -1)))
	if not expect(index >= 0 and not original.is_empty(), "this Valkyrie has an alternate weapon on the dock"):
		return
	await _trigger()
	if not expect(game.dialogs.active is QuickItemMenu, "LT opens shortcuts after travel"):
		return
	for i in index:
		await press_pad(JOY_BUTTON_DPAD_RIGHT, 0.15)
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	await _trigger()
	var quick := game.dialogs.active as QuickItemMenu
	var name := "Swap to " + ItemText.card_name(original).to_lower()
	if not expect(quick and quick.buttons[index].has_focus() and quick._detail.text == name, "LT names the weapon that will be equipped (%s)" % name):
		return
	expect(quick.buttons[index].icon == ItemText.icon(original, game.state) and bar.quick.buttons[index].tooltip_text.begins_with(name), "the destination matches the dock")
	await screenshot("swap-back")
	await press_pad(JOY_BUTTON_X)
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack and pack.selected.objectId == original.objectId, "X inspects the weapon shown on Swap"):
		return
	var editor := pack.quick_bar.buttons[index]
	expect(editor.get_children().any(func(c: Node) -> bool: return c is Label and c.text == "In hand"), "the editor identifies the pinned source as the current weapon")
	expect(game.quick_items.item_at(index).objectId == spare.objectId, "inspecting the destination never changes the saved pin")
	await screenshot("inspect-weapon")


func _trigger() -> void:
	for value in [1.0, 0.0]:
		var event := InputEventJoypadMotion.new()
		event.axis = JOY_AXIS_TRIGGER_LEFT
		event.axis_value = value
		Input.parse_input_event(event)
		await get_tree().process_frame
	await get_tree().create_timer(0.36).timeout
