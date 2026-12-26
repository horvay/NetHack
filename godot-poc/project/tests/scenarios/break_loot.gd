extends Scenario
## Anwen's broken box. NetHack can drop items that have never been
## inspected, so the hero still needs to look at the ground.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Ari-Val-Hum-Fem-Law", "container/break-loot")
	await press(KEY_ESCAPE)
	await settle_camera()
	var hero := game.state.map.hero
	var before := game.state.status.turn()
	await click_cell(hero, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "the chest has a square menu"):
		return
	var force := menu._buttons.filter(func(b: Button) -> bool: return b.get_meta("action", "") == "force")
	if not expect(force.size() == 1, "the square menu offers Force its lock"):
		return
	mark()
	await click_control(force[0])
	await wait_for_named("shim_yn_function")
	await _settle()
	var dialog := game.dialogs.active as QuestionDialog
	await screenshot("risk")
	if not expect(dialog != null and dialog._labels.y == "Bash open", "pick-axe bashes, despite its name"):
		return
	expect(game.state.status.turn() == before, "risk is visible before time passes")
	var buttons := dialog.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text.begins_with("Bash open"))
	if not expect(buttons.size() == 1, "one destructive choice"):
		return
	mark()
	await click_control(buttons[0])
	await wait_for_command_prompt()
	await _settle()
	var turn := game.state.status.turn()
	note("Bashing took %d turns" % (turn - before))
	await screenshot("broken")
	if not expect(game.state.debris_here and _action("debris") != null, "destruction offers a look at the ground"):
		return
	expect(game.state.map.pile(hero).is_empty() and _action("pickup") == null, "no hint of surviving objects until the hero looks")
	mark()
	await click_control(_action("debris"))
	await wait_for_command_prompt()
	await _settle()
	await screenshot("survivor")
	expect(not game.state.debris_here and _action("debris") == null, "the check is done")
	if not expect(_action("pickup") != null and game.state.map.pile(hero).size() == 1, "the dagger is available to pick up"):
		return
	expect(game.state.status.turn() == turn, "a sighted look cost no turn")
	mark()
	await click_control(_action("pickup"))
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.map.pile(hero).is_empty() and game.state.inventory.any(func(i: Dictionary) -> bool: return ItemText.display_name(i).contains("dagger")), "the hero picked up the dagger")
	await screenshot("recovered")


func _action(id: String) -> Button:
	for b in game.hud.action_bar._context_box.get_children():
		if b.get_meta("action_id", "") == id:
			return b
	return null


func _settle() -> void:
	await get_tree().create_timer(0.35).timeout
