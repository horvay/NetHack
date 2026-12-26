extends Scenario
## Clicking a fountain, clicking a potion and typing q are three
## distinct choices, even when they all start on the same square.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Liriel-Ran-Elf-Fem-Cha", "terrain/fountain-dip-current")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	var action := _drink_button()
	if not expect(action != null, "a quiet fountain offers a drink"):
		return
	mark()
	await click_control(action)
	await _settle()
	var question := game.dialogs.active as QuestionDialog
	if not expect(question != null and question.default_choice == "n" and question.find_child("FountainRisk", true, false) != null, "one native question keeps No and explains the risk"):
		await screenshot("no-question")
		return
	await screenshot("risk")
	await click_control(question._default_button)
	await _settle()
	if not expect(game.state.is_waiting_for_command() and not game.dialogs.owns_input() and game.state.status.turn() == turn, "No keeps the turn and closes the fountain action"):
		note("after No %s" % game.state.request)
		await screenshot("after-no")
		return
	await screenshot("declined")
	mark()
	await type_text("q")
	await _settle()
	await type_text("n")
	await _settle()
	expect(game.dialogs.active is QuestionDialog or game.dialogs.active is ItemPickScreen, "the keyboard still gets the normal inventory choice")
	await screenshot("native-choice")
	await press(KEY_ESCAPE)
	await wait_for_command_prompt()
	await _settle()
	await click_control(game.hud.action_bar._buttons.inventory)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "inventory opened"):
		return
	for tile in pack._slots:
		if tile.item.publicClass == "potion":
			await click_control(tile)
			break
	var drink := pack._detail.find_child("Action_quaff", true, false) as Button
	if not expect(drink != null, "selected a potion"):
		return
	await screenshot("bottle")
	mark()
	await click_control(drink)
	await wait_for_command_prompt(3)
	await _settle()
	expect(game.state.status.turn() == turn + 1 and game.state.inventory.all(func(item: Dictionary) -> bool: return item.publicClass != "potion"), "drank the bottle on the fountain")
	await screenshot("drank-potion")
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	await start_fixture("Liriel-Ran-Elf-Fem-Cha", "terrain/guarded-fountain")
	await press(KEY_ESCAPE)
	await settle_camera()
	expect(game.state.wayfinding.threatened and _drink_button() == null, "no suggested drink while a monster is visible")
	await screenshot("threat")
	await click_cell(game.state.map.hero, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	expect(menu != null and menu._buttons.any(func(b: Button) -> bool: return b.get_meta("action", "") == "quaff-fountain"), "My tile keeps the fountain available")
	await screenshot("all-options")


func _drink_button() -> Button:
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == "quaff-fountain":
			return button
	return null


func _settle() -> void:
	await get_tree().create_timer(0.4).timeout
