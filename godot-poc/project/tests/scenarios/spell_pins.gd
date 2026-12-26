extends Scenario
## Spell shortcuts track learned spells through reordering and a real
## save, independent of any physical spellbook in the pack.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Elva-Wiz-Elf-Fem-Cha", "3141")
	await press(KEY_ESCAPE)
	var power := game.state.status.energy()
	var turn := game.state.status.turn()
	var index := game.quick_items.ids.find(0)
	mark()
	await click_control(game.hud.action_bar._buttons.cast)
	var cast := await _spells("cast")
	if not cast:
		return
	var pin := cast.find_child("Pin_force_bolt", true, false) as Button
	if not expect(index >= 0 and pin != null, "force bolt can be pinned to a free slot"):
		return
	await click_control(pin)
	await _settle()
	expect(game.quick_items.spell_at(index) == "force bolt" and pin.text.begins_with("Unpin"), "pinned the spell without casting")
	await screenshot("pinned")
	await click_control(cast.get_meta("safe_focus"))
	await wait_for_command_prompt()
	await _settle()
	var button := game.hud.action_bar.quick.buttons[index]
	expect(button.tooltip_text.begins_with("Force bolt"), "the shortcut identifies the spell")
	await screenshot("bolt-on-bar")
	mark()
	await click_at(button.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	var book := await _spells("view")
	if not book:
		return
	mark()
	await click_control(book.find_child("Spell_force_bolt", true, false))
	var swap := await _spells("swap")
	if not swap:
		return
	mark()
	await click_control(swap.find_child("Spell_protection", true, false))
	book = await _spells("view")
	if not book:
		return
	expect(book.rows[1].name == "force bolt" and book.rows[1].selector == "b", "force bolt moved to the second letter")
	await screenshot("new-letter")
	mark()
	await click_control(book.get_meta("safe_focus"))
	await wait_for_command_prompt()
	await _settle()
	mark()
	await click_control(button)
	await wait_for_named("shim_select_menu")
	await _settle()
	if not expect(game.input_router.prepared_magic.get("selector") == "b" and game.world.compass.visible, "the pin looks up the spell in the new order"):
		return
	await screenshot("aim")
	await click_cell(game.state.map.hero + Vector2i.RIGHT, MOUSE_BUTTON_RIGHT)
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.status.turn() == turn and game.state.status.energy() == power, "pinning, reordering, aiming and cancelling cost no turn")
	mark()
	await type_text("S")
	await wait_for_named("shim_yn_function")
	await type_text("y")
	await wait_for_game_end()
	await _settle()
	var saved := session.catalog().saves().filter(func(s: Dictionary) -> bool: return s.name == "Elva")
	if not expect(saved.size() == 1, "saved Elva"):
		return
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	mark()
	game = app.continue_game(saved[0])
	await wait_for_command_prompt()
	await _settle()
	expect(game.quick_items.spell_at(index) == "force bolt", "the pin survived the save")
	expect(game.hud.action_bar.quick.buttons[index].tooltip_text.contains("5 Power"), "the saved bar still shows the cost before opening a menu")
	await screenshot("restored")
	mark()
	await press(KEY_F3 + index)
	await wait_for_named("shim_select_menu")
	await _settle()
	if not expect(game.input_router.prepared_magic.get("selector") == "b", "F-key uses the restored shortcut"):
		return
	await click_cell(game.state.map.hero + Vector2i.RIGHT)
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.status.energy() == power - 5 and game.state.status.turn() == turn + 1, "one real cast on the restored run")
	expect(game.hud.action_bar.quick.buttons[index].tooltip_text.contains("Need 5 Power"), "the pinned spell signals low power")
	await screenshot("low-power")
	mark()
	await click_control(game.hud.action_bar.quick.buttons[index])
	cast = await _spells("cast")
	if not cast:
		return
	expect(game.input_router.prepared_magic.is_empty(), "low Power leaves the menu open")
	await click_control(cast.find_child("Spell_force_bolt", true, false))
	await _settle()
	if not expect(game.dialogs.active == cast and game.state.status.turn() == turn + 1, "a dimmed spell cannot waste a turn"):
		return
	await screenshot("need-power")
	await click_control(cast.find_child("Pin_force_bolt", true, false))
	await _settle()
	expect(game.quick_items.spell_at(index) == "" and game.quick_items.ids[index] == 0, "unpin frees the slot")


func _spells(mode: String) -> SpellsScreen:
	await wait_for_named("shim_select_menu")
	await _settle()
	var spells := game.dialogs.active as SpellsScreen
	if not expect(spells != null and spells.mode == mode, "expected %s menu" % mode):
		return null
	return spells


func _settle() -> void:
	await get_tree().create_timer(0.35).timeout
