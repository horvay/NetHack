extends Scenario
## A quantity chosen in the pack applies both to the Drop button and to
## dragging the same card to the ground. Leave the rest in the quiver.

var pack: InventoryScreen


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.apply_ui_scale()
	await start_fixture("Ari-Val-Hum-Fem-Law", "equipment/aimed-shortcuts")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.35).timeout
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.4).timeout
	pack = game.dialogs.active as InventoryScreen
	var turn := game.state.status.turn()
	var hero := game.state.map.hero
	var since := events.size()
	var tile := _tile()
	if not expect(tile != null and int(tile.item.quantity) == 12, "the quiver holds a dozen arrows"):
		return
	var id := int(tile.item.objectId)
	await click_control(tile)
	await get_tree().create_timer(0.35).timeout
	if not expect(is_instance_valid(pack._count_spin), "a drop count is available"):
		return
	var field := pack._count_spin.field
	pack._detail_scroll.ensure_control_visible(field)
	await get_tree().process_frame
	await click_control(field)
	await press(KEY_A, 1, false, true)
	await type_text("4")
	await press(KEY_ENTER)
	if not expect(pack._count_spin.value == 4 and commands_run(0, since).is_empty(), "entering 4 sends nothing"):
		await screenshot("count-field")
		return
	var organize := pack._detail.find_child("Action_adjust", true, false) as Button
	expect(organize != null and pack._detail_scroll.get_global_rect().encloses(organize.get_global_rect()), "the last two actions fit above the scroll boundary")
	await screenshot("choose-four")
	mark()
	var target := pack.floor_strip.get_global_rect().get_center()
	await drag_to(tile.get_global_rect().get_center(), target)
	await screenshot("drag-four")
	expect("Drop 4 of 12" in pack._facts.text and "arrow" in pack._facts.text.to_lower(), "the carried amount and item stay together in the header")
	expect(pack.floor_strip.manage.text == "Drop 4", "the drop target confirms the selected amount")
	await release_drag(target)
	await wait_for_command_prompt(7)
	await get_tree().create_timer(0.45).timeout
	if not expect(game.dialogs.active == pack and _stack(id, 8, 4), "four dropped and eight still quivered"):
		await screenshot("dropped")
		return
	expect(game.state.status.turn() == turn + 1 and game.state.map.hero == hero, "the count never moved the hero")
	expect("Drop 4 of 12" not in pack._facts.text, "dropping restores the pack summary")
	await screenshot("eight-left")
	await click_control(_tile())
	await get_tree().create_timer(0.3).timeout
	var drop := pack._detail.find_child("Action_drop", true, false) as Button
	pack._detail_scroll.ensure_control_visible(drop)
	await get_tree().process_frame
	await click_control(pack._count_spin.minimum)
	expect(drop.text == "Drop 7", "the button echoes the chosen amount")
	mark()
	await click_control(drop)
	await wait_for_command_prompt(7)
	await get_tree().create_timer(0.4).timeout
	expect(_stack(id, 1, 11) and game.state.status.turn() == turn + 2, "Drop 7 merged the arrows, leaving one ready")
	await screenshot("one-ready")


func _stack(id: int, held: int, dropped: int) -> bool:
	var item := game.quick_items.find_item(id)
	var pile := game.state.map.pile(game.state.map.hero)
	note("holding %s, floor %s" % [ItemText.display_name(item), pile.map(ItemText.display_name)])
	return int(item.get("quantity", 0)) == held and int(item.get("wornMask", 0)) & 0x200 != 0 \
		and pile.size() == 1 and int(pile[0].get("quantity", 0)) == dropped


func _tile() -> InventorySlot:
	for tile in pack._slots:
		if ItemText.display_name(tile.item).contains("arrow"):
			return tile
	return null
