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
	expect(game.hud.inspector._hint.is_visible_in_tree() and game.hud.inspector._hint.text == "Pick up separately", "the distant pile shows the two separate actions")
	mark()
	await click_cell(far)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.6).timeout
	await screenshot("after-travel")
	expect(_coins_at(far).is_empty(), "standing on a pile shows no gain")
	var tag := game.feedback._callout
	expect(is_instance_valid(tag) and tag.visible and tag.find_child("Reason", true, false).text == "34 gold on the floor", "a brief arrival tag distinguishes gold on the floor")
	if is_instance_valid(tag):
		expect(not tag.get_global_rect().has_point(game.world.screen_of_cell(far)), "the tag clears the hero")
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
		expect(_coins_at(far) == "+34" and not is_instance_valid(tag), "collection retires the floor tag in favor of the amount received")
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
		await _pick_up_at_hero()
		return
	fail("no pickup action")


func _pick_up_at_hero() -> void:
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	await start_fixture("Lark-Val-Hum-Fem-Law", "ground/gold-walk")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var goal := state.map.hero + Vector2i.RIGHT * 5
	mark()
	await click_cell(goal)
	await wait_for_command_prompt()
	await settle_camera()
	var tag := game.feedback._callout
	if not expect(is_instance_valid(tag) and tag.is_visible_in_tree(), "travel offers the gold at the hero"):
		await screenshot("no-coins")
		return
	var take := tag.find_child("TakeAction", true, false) as Button
	if not expect(take and take.text == "Pick up", "the arrival message can pick up that stack"):
		return
	var hero := game.world.screen_of_cell(goal)
	expect(not tag.get_global_rect().intersects(Rect2(hero, Vector2.ZERO).grow(1.5 * WorldView.TILE * game.world.camera.zoom.x)), "the offer leaves all eight directions free")
	expect(not tag.get_global_rect().intersects(game.hud.minimap.get_global_rect()), "the entire minimap remains visible")
	await hover_cell(goal)
	await screenshot("at-your-feet")
	expect(take.is_visible_in_tree() and not game.hud.inspector.get_global_rect().intersects(tag.get_global_rect()), "the pointer can reach the button without losing the offer")
	var turn := state.status.turn()
	var button_point := take.get_global_rect().get_center()
	mark()
	await click_control(take)
	await wait_for_command_prompt()
	expect(state.map.hero == goal and state.status.turn() == turn + 1 and state.map.pile(goal).is_empty(), "the first click picks up the gold without moving")
	expect(game.hud.action_bar._guarded_press.distance_to(button_point) < 1, "the brief repeat guard covers this click")
	await click_at(button_point)
	await settle_camera()
	expect(state.map.hero == goal and state.status.turn() == turn + 1 and state.map.pile(goal).is_empty(), "one deliberate pickup without extra movement")
	expect(state.status.number(StatusModel.Field.GOLD) == 34 and not is_instance_valid(game.feedback._callout), "only this pile has entered the purse")
	expect(not game.hud.inspector.visible, "a stationary pointer does not preview travel through the vanished button")
	await screenshot("pocketed")
	await hover_cell(goal + Vector2i.DOWN)
	expect(game.hud.inspector.visible and game.hud.inspector._cell == goal + Vector2i.DOWN, "pointing elsewhere immediately restores the preview")
	await screenshot("next-step")
	var height := game.hud.hero_card.size.y
	for i in 5:
		mark()
		await click_control(game.hud.action_bar._buttons.wait)
		await wait_for_command_prompt()
	await get_tree().create_timer(0.3).timeout
	expect(state.status.turn() >= 10 and game.hud.hero_card.size.y == height, "the second turn digit does not resize the hero card")
	expect(game.hud.stats_row.get_line_count() == 1, "gold and turns fit in one row at the largest scale")
	await screenshot("two-digits")


func _coins_at(cell: Vector2i) -> String:
	for node in game.world.floaters.get_children():
		if node.get_meta("number_at", Wayfinding.NONE) == cell:
			var label := node.get_child(0) as Label
			if label and label.get_child_count() and label.get_child(0) is Sprite2D:
				return label.text
	return ""
