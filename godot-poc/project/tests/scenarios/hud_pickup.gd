extends Scenario
## Pick up by dragging while staying on the map. The corner list is a
## view of real "Things that are here", including their actual object ids.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	await start_fixture("Lotte-Val-Hum-Fem-Law", "ground/pile-east-with-bag")
	await press(KEY_ESCAPE)
	await _settle()
	var start := game.state.map.hero
	var east := start + Vector2i.RIGHT
	await _step(east)
	var peek := game.hud.pile_peek
	var dock := game.hud.action_bar
	if not expect(peek.visible and peek._list.get_child_count() == 4, "all four stacks are listed"):
		return
	var item := _stack(east, "arrow")
	var id := int(item.get("objectId", 0))
	var source := _row(id)
	if not expect(id > 0 and source != null, "found the actual row for the arrows"):
		return
	var turn := game.state.status.turn()
	var since := events.size()
	var rect := peek.get_global_rect()
	expect(get_viewport().get_visible_rect().encloses(rect) and not rect.intersects(game.hud.minimap.get_global_rect()) and not rect.intersects(dock._rail.get_global_rect()), "list fits between the controls")
	peek._scroll.ensure_control_visible(source)
	await _settle()
	# A reader can pause, then drag from the same place. The former
	# five-second deadline made that gesture pan the map instead.
	await get_tree().create_timer(5.2).timeout
	expect(peek.visible and source.is_visible_in_tree(), "the loot list stays actionable without a timer")
	await screenshot("at-your-feet")
	await drag_between(_center(source), game.world.screen_of_cell(start))
	await _settle()
	expect(game.state.status.turn() == turn and game.state.map.hero == east and commands_run(0, since).is_empty() and peek.visible, "dropping outside the dock is free and doesn't walk")
	mark()
	await drag_between(_center(source), _center(dock.quick.buttons[3]), "pick-and-pin")
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.quick_items.ids[3] == id and int(game.quick_items.item_at(3).get("quantity", 0)) == 11, "all eleven arrows now on the dock")
	expect(game.state.map.pile(east).size() == 3 and not peek.visible and not game.dialogs.owns_input(), "only the arrows were picked up")
	expect(game.state.status.turn() == turn + 1 and commands_run(44, since).size() == 1, "one pickup and no second command")
	expect(dock.quick.buttons[3].get_meta("verb") == "quiver", "a stack of arrows offers to ready it")
	await screenshot("pinned")
	mark()
	await click_control(dock.quick.buttons[3])
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(dock.quick.buttons[3].get_meta("verb") == "fire" and game.quick_items.ids[3] == id and game.state.map.hero == east, "Ready changes to Fire on the same shortcut")
	await screenshot("readied")
	await _step(start)
	await _step(east)
	var dagger := _stack(east, "dagger")
	source = _row(int(dagger.get("objectId", 0)))
	if not expect(peek.visible and source != null, "new list on return"):
		return
	peek._scroll.ensure_control_visible(source)
	await _settle()
	turn = game.state.status.turn()
	mark()
	await drag_between(_center(source), _center(dock._buttons.inventory), "pick-into-pack")
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(not game.quick_items.find_item(int(dagger.objectId)).is_empty() and not game.quick_items.ids.has(int(dagger.objectId)), "Inventory collects without pinning")
	expect(game.state.status.turn() == turn + 1 and not game.dialogs.owns_input(), "another single turn and still playing")
	await _step(start)
	var south := start + Vector2i.DOWN
	await _step(south)
	var apple := _stack(south, "apple")
	var pickup: Button
	for button in dock._context_box.get_children():
		if button.get_meta("floor_id", -1) == int(apple.get("objectId", 0)):
			pickup = button
	if not expect(pickup != null and not peek.visible, "a lone item uses the Pick up button"):
		return
	turn = game.state.status.turn()
	mark()
	await drag_between(_center(pickup), _center(dock.quick.buttons[4]), "single-stack")
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.state.status.turn() == turn + 1 and game.quick_items.ids[4] == int(apple.objectId) and game.state.map.pile(south).is_empty(), "single apple safely picked up and pinned")
	expect(dock.quick.buttons[4].get_meta("verb") == "eat" and not game.dialogs.owns_input(), "Eat is available without eating")
	await screenshot("apple-ready")


func _stack(square: Vector2i, word: String) -> Dictionary:
	for item in game.state.map.pile(square):
		if word in ItemText.display_name(item):
			return item
	return {}


func _row(id: int) -> Button:
	for row in game.hud.pile_peek._list.get_children():
		if row.get_meta("floor_id", -1) == id:
			return row
	return null


func _step(cell: Vector2i) -> void:
	mark()
	await click_cell(cell)
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.state.map.hero == cell, "moved to %s" % cell)


func _center(control: Control) -> Vector2:
	return control.get_global_rect().get_center()


func _settle() -> void:
	await get_tree().create_timer(0.43).timeout
