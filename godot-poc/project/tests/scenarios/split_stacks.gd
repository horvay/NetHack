extends Scenario
## Real counts in both directions, including NetHack's no-menu single pile.
## The stepper and the drag select existing rows, never send an idle digit.

var view: ContainerScreen


func run() -> void:
	await start_fixture("Stack-Val-Hum-Fem-Law", "ground/pickup-pile-on-hero")
	await press(KEY_ESCAPE)
	await _settle()
	await type_text(",")
	await _settle()
	view = game.dialogs.active as ContainerScreen
	if not expect(view != null, "the known pile opens next to the pack"):
		return
	var turn := game.state.status.turn()
	var since := events.size()
	var arrows := _find(view._left, "arrow")
	var food := _find(view._left, "ration")
	if not expect(arrows != null and food != null and arrows.quantity_spin.visible and food.quantity_spin.visible, "both floor stacks have quantity controls"):
		return
	await click_control(arrows.quantity_spin.minimum)
	await click_control(food.quantity_spin.minimum)
	expect(arrows.selected and arrows.chosen_quantity() == 2 and food.selected and food.chosen_quantity() == 1, "two amounts selected by mouse")
	expect(game.state.status.turn() == turn and commands_run(0, since).is_empty(), "changing amounts costs nothing")
	await screenshot("choose-amounts")
	mark()
	await drag_between(arrows.get_global_rect().get_center(), view._right.get_parent().get_global_rect().get_center(), "drag-selected")
	await _wait(turn + 1)
	if not expect(_count(view.contents, "arrow") == 1 and _count(view.contents, "ration") == 1 and _count(game.state.inventory, "arrow") == 2 and _count(game.state.inventory, "ration") == 1, "each pile lost only the chosen amount"):
		return
	await screenshot("split-pickup")
	arrows = _find(view._right, "arrow")
	await click_control(arrows.quantity_spin.minimum)
	mark()
	await click_control(view._move_in)
	await _wait(turn + 2)
	expect(_count(view.contents, "arrow") == 2 and _count(game.state.inventory, "arrow") == 1, "one arrow dropped alongside the other arrow")
	await screenshot("split-drop")
	mark()
	await click_control(view._take_all_button)
	await _wait(turn + 3)
	expect(view.contents.is_empty() and _count(game.state.inventory, "arrow") == 3, "the whole pile went back into the pack")
	arrows = _find(view._right, "arrow")
	mark()
	await click_control(arrows, true)
	await _wait(turn + 4)
	if not expect(view.contents.size() == 1 and _count(view.contents, "arrow") == 3, "double-click dropped one whole stack"):
		return
	arrows = _find(view._left, "arrow")
	await click_control(arrows.quantity_spin.minimum)
	mark()
	await click_control(view._move_out)
	await _wait(turn + 5)
	expect(_count(view.contents, "arrow") == 1 and _count(game.state.inventory, "arrow") == 2, "counted pickup still works on a single automatically selected pile")
	await screenshot("counted-single-pile")


func _wait(turn: int) -> void:
	await wait_for_command_prompt(5.0)
	await _settle()
	expect(game.state.status.turn() == turn and game.dialogs.active == view and not view._busy, "one turn, same screen, ready again at %d" % turn)
	expect(not view._status.text.contains(" of ") and not view._status.text.contains("cancelled"), "the screen acknowledged the transfer (%s)" % view._status.text)
	note("floor %s, pack %s" % [view.contents.map(ItemText.display_name), game.state.inventory.map(ItemText.display_name)])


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
	await get_tree().create_timer(0.35).timeout
