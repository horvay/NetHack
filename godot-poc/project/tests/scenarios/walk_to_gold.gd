extends Scenario
## Adjacent steps and distant travel have different pickup behavior.
## Let the native engine decide, and show where the coins actually are.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Lark-Val-Hum-Fem-Law", "ground/gold-walk")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var prior := state.inventory.map(func(item: Dictionary) -> int: return int(item.objectId))
	var origin := state.map.hero
	var near := origin + Vector2i.RIGHT
	var far := origin + 5 * Vector2i.RIGHT
	await hover_cell(near)
	await screenshot("nearby")
	mark()
	await click_cell(near)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.31).timeout
	expect(state.map.hero == near and state.status.number(StatusModel.Field.GOLD) == 7, "NetHack picked up the nearby gold")
	expect(game.hud.feed._lines[-1].text == "Picked up 7 gold.", "feed identifies a successful pickup")
	expect(_coins_at(near) == "+7", "the pickup rises over the new square")
	await hover_cell(far)
	await screenshot("collected-and-travel")
	expect(game.hud.inspector._hint.is_visible_in_tree() and game.hud.inspector._hint.text == "Pick up after travel", "the distant pile shows the two separate actions")
	mark()
	await click_cell(far)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.6).timeout
	await screenshot("after-travel")
	expect(_coins_at(far).is_empty(), "standing on a pile shows no gain")
	if not expect(state.map.hero == far and state.status.number(StatusModel.Field.GOLD) == 7, "travel ends on top of the coins"):
		return
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") != "pickup":
			continue
		expect(button.text == "Pick up 34 gold", "pickup names the remaining amount")
		var cap := button.get_node_or_null("Shortcut") as Label
		if not expect(cap != null and cap.text == "," and cap.is_visible_in_tree(), "the pickup key is separate from the amount"):
			return
		app.settings.show_key_hints = false
		game.hud.action_bar.relabel()
		await get_tree().create_timer(0.22).timeout
		expect(not cap.visible and button.text == "Pick up 34 gold", "the action stands alone with hints off")
		await screenshot("no-keys")
		mark()
		await click_control(button)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.24).timeout
		expect(state.map.pile(far).is_empty() and state.status.number(StatusModel.Field.GOLD) == 41, "the second pile moved to the purse")
		expect(game.hud.feed._lines[-1].text == "Picked up 34 gold.", "the feed reports only the amount received")
		expect(_coins_at(far) == "+34", "show what entered the purse, not its balance")
		await screenshot("both-piles")
		await press_pad(JOY_BUTTON_X, 0.48)
		var pack := game.dialogs.active as InventoryScreen
		if not expect(pack != null, "the pack opens on the controller"):
			return
		var shown := pack._grid.get_children().filter(func(slot: Control) -> bool: return slot is InventorySlot and not slot.item.is_empty())
		expect(shown.size() == 3 and shown[-1].item.publicClass == "coin", "the new gold sits after the original equipment")
		for i in prior.size():
			expect(int(shown[i].item.objectId) == prior[i], "the original pack slots have not shifted")
		await screenshot("purse")
		return
	fail("no pickup action")


func _coins_at(cell: Vector2i) -> String:
	for node in game.world.floaters.get_children():
		if node.get_meta("number_at", Wayfinding.NONE) == cell:
			var label := node.get_child(0) as Label
			if label and label.get_child_count() and label.get_child(0) is Sprite2D:
				return label.text
	return ""
