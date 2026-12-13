extends Scenario
## Open a carried sack from the new pack. Move several different amounts
## together, then stash only part of the quiver. Refusals put splits back.

var view: ContainerScreen


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Vale-Val-Hum-Fem-Law", "container/stacked-sack")
	await press(KEY_ESCAPE)
	await _settle()
	await type_text("i")
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "the pack is open"):
		return
	var since := events.size()
	for tile in pack._slots:
		if ItemText.display_name(tile.item).contains("bag"):
			await click_control(tile, true)
			break
	var limit := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < limit and not game.dialogs.active is ContainerScreen:
		await get_tree().process_frame
	await _settle()
	view = game.dialogs.active as ContainerScreen
	if not expect(view != null and view._can_split, "double-click opens the sack with quantity controls"):
		await screenshot("open-bag")
		return
	var turn := game.state.status.turn()
	var arrows := _find(view._left, "arrow")
	var apple := _find(view._left, "apple")
	var scroll := _find(view._left, "scroll")
	if not expect(arrows != null and apple != null and scroll != null and arrows.quantity_spin.visible and apple.quantity_spin.visible, "six arrows, three apples and a scroll"):
		await screenshot("check-contents")
		return
	await click_control(apple.quantity_spin.minimum)
	await click_control(scroll)
	await click_control(arrows.quantity_spin.minimum)
	await click_control(arrows.quantity_spin.minimum)
	await _settle()
	expect(view._selected_out.size() == 3 and view._amounts.size() == 2, "three rows, two partial stacks")
	expect(arrows._name.size.y >= 20 and arrows._name.get_visible_line_count() >= 1, "stack names render in narrow columns")
	await screenshot("three-stacks")
	mark()
	await drag_between(apple.get_global_rect().get_center(), view._right.get_parent().get_global_rect().get_center(), "take-selected")
	await _wait()
	if not expect(_count(view.contents, "arrow") == 2 and _count(view.contents, "apple") == 1 and _count(view.contents, "scroll") == 0 and _count(game.state.inventory, "arrow") == 4 and _count(game.state.inventory, "apple") == 2, "only the chosen amounts came out"):
		await screenshot("after-take")
		return
	# These two loadstones make Vale Burdened. In this fixture the
	# first action uses two clock ticks and the second uses just one.
	expect(game.state.status.encumbrance() == "Burdened" and game.state.status.turn() == turn + 2, "the first action keeps the burden penalty")
	expect(events_named("shim_container_transfer_queued", since).size() == 1, "one command for all three stacks")
	await screenshot("remaining")
	var darts := _find(view._right, "dart")
	arrows = _find(view._right, "arrow")
	if not expect(darts != null and arrows != null, "quivered darts and the four loose arrows"):
		return
	await click_control(darts.quantity_spin.minimum)
	await click_control(arrows.quantity_spin.minimum)
	await _settle()
	mark()
	await click_control(view._move_in)
	await _wait()
	expect(_count(view.contents, "arrow") == 5 and _count(game.state.inventory, "arrow") == 1, "arrows went back into the existing stack")
	expect(_count(view.contents, "dart") == 4 and _count(game.state.inventory, "dart") == 1 and int(_find(view._right, "dart").item.get("wornMask", 0)) & 0x200, "the last dart is still quivered")
	expect(events_named("shim_container_transfer_confirmed", since).size() == 2 and commands_run("a".unicode_at(0), since).size() == 1, "two moves, no re-opening the sack")
	expect(game.state.status.turn() == turn + 3, "one more turn spent stashing")
	await screenshot("stash-and-merge")
	var stones := _find(view._right, "loadstone")
	if not expect(stones != null and stones.quantity_spin.visible, "a stack NetHack will refuse"):
		return
	await click_control(stones.quantity_spin.minimum)
	mark()
	await click_control(view._move_in)
	await _wait()
	expect(_count(view.contents, "loadstone") == 0 and _count(game.state.inventory, "loadstone") == 2 and _find(view._right, "loadstone").quantity_spin.value == 2, "NetHack rejoined the refused split")
	expect(events_named("shim_container_transfer_rejected", since).size() == 1, "one refusal")
	await screenshot("refused-and-restored")
	# A stale count or an incomplete array must not move a whole stack.
	var before := game.state.status.turn()
	for quantities in [[999], [1, 1], [0]]:
		var first := events.size()
		mark()
		session.send_container_transfer(view.OUT, int(view.container.objectId), int(view.contents[0].objectId), view.session_id, [], quantities)
		await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "shim_container_transfer_rejected", "invalid amounts refused")
		await _settle()
		expect(events_named("shim_container_transfer_confirmed", first).is_empty() and game.state.status.turn() == before and _count(view.contents, "dart") == 4, "invalid counts are free and preserve the stack")


func _wait() -> void:
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.dialogs.active == view and not view._busy, "the same sack is ready")
	note("contents %s, pack %s, status %s" % [view.contents.map(ItemText.display_name), game.state.inventory.map(ItemText.display_name), view._status.text])


func _find(list: VBoxContainer, word: String) -> ItemRow:
	for row in list.get_children():
		if row is ItemRow and ItemText.display_name(row.item).contains(word):
			return row
	return null


func _count(items: Array, word: String) -> int:
	var result := 0
	for item in items:
		if ItemText.display_name(item).contains(word):
			result += int(item.get("quantity", 1))
	return result


func _settle() -> void:
	await get_tree().create_timer(0.42).timeout
