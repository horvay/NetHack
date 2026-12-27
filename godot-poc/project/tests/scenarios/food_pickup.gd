extends Scenario
## Picking up a food item should use the same place as a weapon,
## even when Eat is added to the action row.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Lyra-Ran-Elf-Fem-Cha", "ground/food-pickup")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var target := start + Vector2i(4, 0)
	var pickup := _button("pickup")
	if not expect(pickup != null, "the dagger can be picked up"):
		return
	await screenshot("dagger")
	var place := pickup.get_global_rect().get_center()
	mark()
	await click_at(place)
	await wait_for_command_prompt()
	expect(state.map.pile(start).is_empty(), "the dagger is in the pack")
	mark()
	await click_cell(target)
	await wait_for_command_prompt()
	await settle_camera()
	await get_tree().create_timer(0.32).timeout
	await screenshot("ration")
	var food := _button("pickup")
	var eat := _button("eat-floor")
	if not expect(state.map.hero == target and food != null and eat != null, "the ration has two actions"):
		return
	expect(food.get_global_rect().has_point(place) and not eat.get_global_rect().has_point(place), "picking up both items uses the same click")
	var turn := state.status.turn()
	await click_control(eat)
	await get_tree().create_timer(0.4).timeout
	var guard := game.dialogs.active as QuestionDialog
	if not expect(guard != null and game.dialogs.blocking_modal() == null, "only the native meal question"):
		return
	expect(guard._labels.y == "Eat" and guard._labels.n == "Skip" and guard.default_choice == "n", "skip by default")
	expect(not guard.body.has_node("FoodRisk"), "a ration needs no general warning")
	await screenshot("eat-choice")
	expect(not guard.card.get_global_rect().has_point(game.world.screen_of_cell(target)), "the question leaves the tile visible")
	mark()
	await press(KEY_ESCAPE)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.3).timeout
	expect(state.status.turn() == turn, "canceling costs nothing")
	mark()
	await click_at(place)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.32).timeout
	await screenshot("picked-up")
	expect(state.map.pile(target).is_empty() and state.inventory.any(func(i: Dictionary) -> bool: return "food ration" in ItemText.display_name(i)), "the second click picked up the ration")


func _button(id: String) -> Button:
	for b in game.hud.action_bar._context_box.get_children():
		if b.get_meta("action_id", "") == id:
			return b
	return null
