extends Scenario
## Zapping an item that doesn't ask where must never leak a movement
## key into the next turn. Firing goes straight to the direction prompt.


func run() -> void:
	await start_fixture("Rei-Val-Hum-Fem-Law", "equipment/aimed-shortcuts")
	await press(KEY_ESCAPE)
	await _settle()
	var hero := game.state.map.hero
	var turn := game.state.status.turn()
	var bar := game.hud.action_bar.quick
	await type_text("i")
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "pack opened"):
		return
	for tile in pack._slots:
		var title := ItemText.display_name(tile.item)
		var index := 3 if title.contains("digging") else 4 if title.contains("light") else -1
		if index >= 0:
			await drag_between(tile.get_global_rect().get_center(), pack.quick_bar.buttons[index].get_global_rect().get_center())
			await _settle()
			expect(pack.selected == tile.item and tile.is_selected, "dragging to Quick Items also selects the dragged wand")
	await screenshot("quiver-and-wands")
	await click_control(pack.get_meta("safe_focus"))
	await _settle()
	if not expect(bar.buttons[0].get_meta("verb") == "fire" and bar.buttons[3].get_meta("verb") == "zap" and bar.buttons[4].get_meta("verb") == "zap", "ready to fire or zap"):
		return
	expect(not "aim" in bar.buttons[4].tooltip_text and "aim" in bar.buttons[3].tooltip_text, "only the digging wand advertises aim")
	expect(not ItemActions.undirected_wand({"publicClass": "wand", "semanticKnown": false, "semanticName": "light"}), "no hint based on unconfirmed names")
	await _aim(4, Vector2i.RIGHT, false, "light")
	if not expect(game.state.map.hero == hero and game.state.status.turn() == turn + 1, "light uses one turn and ignores the direction"):
		return
	await _aim(0, Vector2i(1, -1), true, "diagonal")
	if not expect(game.state.map.hero == hero and game.state.status.turn() == turn + 2 and int(game.quick_items.item_at(0).get("quantity", 12)) < 12, "a real arrow fired and its count updated"):
		return
	await _aim(3, Vector2i.RIGHT * 3, true, "dig-east")
	expect(game.state.map.hero == hero and game.state.status.turn() == turn + 3 and game.state.is_waiting_for_command(), "one turn spent digging")
	await screenshot("after-zap")


func _aim(index: int, delta: Vector2i, directional: bool, label: String) -> void:
	await settle_camera()
	var since := events.size()
	var target := game.state.map.hero + delta
	var key := game.state.direction_key(InputRouter.aim_step(delta))
	var button := game.hud.action_bar.quick.buttons[index]
	mark()
	await drag_between(button.get_global_rect().get_center(), game.world.screen_of_cell(target), label)
	await wait_for_command_prompt(4.0)
	await _settle()
	var directions := events_named("bridge_prompt_answer", since).filter(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.direction")
	if directional:
		expect(directions.size() == 1 and int(directions[0].keycode) == key.unicode_at(0), "one answer to the direction question")
	else:
		expect(directions.is_empty(), "no unsolicited direction")
	expect(not game.world.compass.visible and not game.dialogs.owns_input(), "the map is ready again")


func _settle() -> void:
	await get_tree().create_timer(0.42).timeout
