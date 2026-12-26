extends Scenario
## The Wizard can put a spell in an occupied quick slot without dropping
## an item or firing the spell. A controller uses that same shortcut.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.number_pad = true
	app.apply_ui_scale()
	await start_game("Rune-Wiz-Elf-Fem-Cha", "3141")
	await press(KEY_ESCAPE)
	var power := game.state.status.energy()
	var hero := game.state.map.hero
	var index := 0
	var ids := game.quick_items.ids
	await type_text("i")
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "open inventory"):
		return
	for tile in pack._slots:
		var free := ids.find(0)
		if free < 0:
			break
		if not ids.has(int(tile.item.objectId)) and pack._pack.get_global_rect().encloses(tile.get_global_rect()):
			await drag_between(tile.get_global_rect().get_center(), pack.quick_bar.buttons[free].get_global_rect().get_center())
			await _settle()
	if not expect(not ids.has(0), "filled the five quick slots with real items"):
		return
	var original := ids.duplicate()
	await click_control(pack.get_meta("safe_focus"))
	await _settle()
	mark()
	await click_control(game.hud.action_bar._buttons.cast)
	await wait_for_named("shim_select_menu")
	await _settle()
	var cast := game.dialogs.active as SpellsScreen
	var pin := cast.find_child("Pin_force_bolt", true, false) as Button if cast else null
	if not expect(pin != null and pin.text.begins_with("Replace"), "filled slots offer replacement"):
		return
	await click_control(pin)
	await _settle()
	await screenshot("replace")
	if not expect(is_instance_valid(cast._replacements) and cast._replacements.visible and original == ids, "no silent overwrite"):
		return
	await click_control(cast._replacements.buttons[index])
	await _settle()
	expect(not cast._replacements.visible and game.quick_items.spell_at(index) == "force bolt" and ids.slice(1) == original.slice(1), "only the chosen slot changed")
	expect(not game.quick_items.find_item(original[index]).is_empty(), "the item remains in inventory")
	await click_control(cast.get_meta("safe_focus"))
	await wait_for_command_prompt()
	await _settle()
	# Switch input devices after pinning.
	for value in [0.9, 0.0]:
		var trigger := InputEventJoypadMotion.new()
		trigger.axis = JOY_AXIS_TRIGGER_LEFT
		trigger.axis_value = value
		Input.parse_input_event(trigger)
		await _settle()
	var quick := game.dialogs.active as QuickItemMenu
	await screenshot("quick-spell")
	if not expect(quick != null and quick._detail.text == "Aim force bolt  ·  5 Power", "the trigger shows the spell in slot one"):
		return
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_named("shim_select_menu")
	await _settle()
	await screenshot("pad-aim")
	if not expect(game.input_router.prepared_magic.get("name") == "force bolt", "A previews the learned spell"):
		return
	await press_pad(JOY_BUTTON_B)
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.map.hero == hero and game.state.status.energy() == power and game.state.status.turn() == 1, "B cancels for free")
	await press(KEY_F3)
	await _settle()
	mark()
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.map.hero == hero and game.state.status.energy() == power - 5 and game.state.status.turn() == 2, "one D-pad direction in number_pad mode casts exactly once")
	expect(game.hud.action_bar.quick.buttons[index].tooltip_text.contains("Need 5 Power"), "the bar shows the shortfall after a cast")
	await screenshot("pad-cast")
	var remaining := game.state.status.energy()
	mark()
	await click_control(game.hud.action_bar._buttons.rest)
	for i in 4:
		await wait_for_command_prompt()
	await _settle()
	var recovered := game.state.status.energy() - remaining
	var result := game.hud.feed._notice
	await screenshot("power-recovered")
	var beside := hero + Vector2i.RIGHT
	expect(CellActions.is_pet(game.state.map.cell(beside)) and game.state.map.covered_boxes.has(beside), "the kitten covers a previously visible chest")
	expect(game.world._anim_nodes.is_empty() and game.world.terrain.held_back.is_empty(), "stationary loot never flies in front of a pet")
	expect(recovered > 0 and is_instance_valid(result) and ("+%d Power" % recovered) in result.text, "Rest reports the actual Power regained")
	var current := game.state.status.energy()
	var tooltip := game.hud.action_bar.quick.buttons[index].tooltip_text
	expect(tooltip.contains("Aim") if current >= 5 else tooltip.contains("%d available" % current), "the shortcut follows current Power even below the threshold")


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
