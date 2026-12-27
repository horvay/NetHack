extends Scenario
## Real danger, two different foods and a third on the floor. Choosing
## a particular meal from the pack must never start with a different one.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.settings.show_key_hints = false
	app.apply_ui_scale()
	await start_fixture("Liv-Val-Hum-Fem-Law", "status/supplies")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var turn := state.status.turn()
	var alert := game.danger
	expect(game.quick_items.item_at(0).get("semanticName") == "food ration", "the starter shortcut pins a ration instead of a corpse")
	await screenshot("two-needs")
	if not expect(state.status.hunger() == "Hungry" and alert.action_button.visible and alert.action_button.text.contains("Healing"), "a healing potion is known, food is available"):
		note("status %s, %s, pack %s" % [state.status.hunger(), alert.alerts(), state.inventory])
		return
	expect(not alert.panel.get_global_rect().intersects(game.hud.minimap.get_global_rect()), "the potion shortcut clears the large map")
	await click_control(alert.action_button)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack and pack.selected.get("semanticName") == "healing", "review the identified potion before using it"):
		return
	await screenshot("inspect-healing")
	await press(KEY_ESCAPE)
	await _settle()
	expect(state.status.turn() == turn and state.status.hp() == 3, "inspection costs no turns or items")
	await press_pad(JOY_BUTTON_X)
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack and pack.selected.get("semanticName") == "healing", "X selects the same bottle"):
		return
	await press_pad(JOY_BUTTON_A)
	await screenshot("drink-choice")
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt(4)
	await _settle()
	if not expect(state.status.hp() > 4 and not alert.panel.visible, "drinking cures the injury enough to clear the warning"):
		return
	await screenshot("healed")
	var food := game.hud.conditions_row.get_node_or_null("Status_Hungry") as Control
	if not expect(food != null, "the hunger badge remains"):
		return
	turn = state.status.turn()
	await click_control(food)
	await _settle()
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack and pack.category == "food" and pack.selected.get("semanticName") == "food ration" and pack._slots.size() == 2, "the badge opens food with the ration selected"):
		return
	expect(not pack._status.text.begins_with("Empty"), "the pointer did not choose an empty equipment slot")
	await screenshot("choose-food")
	for tile in pack._slots:
		if ItemText.display_name(tile.item).contains("corpse"):
			await click_control(tile)
	var art := TileResolver.shared()
	expect(ItemText.icon(pack.selected, state) == art.object_texture("newt", "corpse"), "pack shows the fallen newt")
	expect(art.texture("newt") != art.object_texture("newt", "corpse"), "the original creature is unchanged")
	await screenshot("fallen-newt")
	await click_control(pack._detail.find_child("Action_eat", true, false))
	await _settle()
	var confirm := game.dialogs.blocking_modal() as ConfirmDialog
	if not expect(confirm != null and confirm.get_meta("safe_focus").has_focus(), "eating a corpse starts at Cancel"):
		return
	await screenshot("corpse-risk")
	await press(KEY_ESCAPE)
	await _settle()
	await press(KEY_ESCAPE)
	await _settle()
	expect(state.status.turn() == turn, "canceling did not eat anything")

	mark()
	await type_text("e")
	await _settle()
	if not expect(state.request.get("kind") == "yn" and "jackal" in state.request.get("query", ""), "plain e still starts with the floor"):
		return
	var floor_question := game.dialogs.active as QuestionDialog
	expect(floor_question != null and floor_question.body.has_node("FoodRisk"), "the floor question includes the corpse warning")
	await screenshot("classic-choice")
	if floor_question:
		var tile := Rect2(game.world.screen_of_cell(state.map.hero) - game.world.camera.zoom * 16, game.world.camera.zoom * 32)
		expect(not floor_question.card.get_global_rect().intersects(tile), "the meal choice clears the whole square")
	await type_text("q")
	await wait_for_command_prompt()
	await _settle()
	var before := events.size()
	await click_control(game.hud.conditions_row.get_node("Status_Hungry"))
	await _settle()
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null, "the pack reopened"):
		return
	mark()
	await click_control(pack._detail.find_child("Action_eat", true, false))
	await wait_for_command_prompt(4) # The menu prefix.
	await wait_for_command_prompt(4) # The completed meal.
	await _settle()
	await screenshot("ate-ration")
	expect(state.status.hunger() not in ["Hungry", "Weak"] and state.inventory.any(func(i: Dictionary) -> bool: return i.get("semanticName") == "food ration" and i.quantity == 2), "ate one ration")
	expect(events_named("shim_yn_function", before).all(func(e: Dictionary) -> bool: return "jackal" not in e.get("query", "")), "only manual eating asks about the corpse")
	expect(state.map.pile(state.map.hero).any(func(i: Dictionary) -> bool: return "jackal" in ItemText.display_name(i)), "the jackal stayed on the floor")


func _settle() -> void:
	await get_tree().create_timer(0.36).timeout
