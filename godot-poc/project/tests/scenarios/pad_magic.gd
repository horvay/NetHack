extends Scenario
## The two bumpers still zoom. With RT, they open the same live spell
## menus as + and Z. A focused card must never cast during navigation.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Liriel-Wiz-Elf-Fem-Cha", "3141")
	await press(KEY_ESCAPE)
	var power := game.state.status.energy()
	var turn := game.state.status.turn()
	var bar := game.hud.action_bar
	await _trigger(1)
	if not expect(bar.keycaps.cast.visible and bar.keycaps.cast.text == "RT+RB", "Cast has a shortcut even on a narrow screen"):
		return
	await screenshot("cast-key")
	await press_pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _trigger(0)
	var picker := game.dialogs.active as SpellsScreen
	if not expect(picker != null and picker.mode == "cast", "RT + RB opens Cast"):
		return
	var focus := get_viewport().gui_get_focus_owner()
	expect(focus != null and focus.name == "Spell_force_bolt", "first affordable spell selected")
	expect(picker.find_children("*", "Label", true, false).any(func(node: Label) -> bool: return node.text == "Temporary armor boost"), "Protection shows its effect")
	await screenshot("effect")
	await press_pad(JOY_BUTTON_B)
	await _trigger(1)
	await press_pad(JOY_BUTTON_LEFT_SHOULDER)
	await _trigger(0)
	picker = game.dialogs.active as SpellsScreen
	if not expect(picker != null and picker.mode == "view", "RT + LB opens the spellbook"):
		return
	await screenshot("spellbook")
	await press_pad(JOY_BUTTON_B)
	expect(game.state.status.energy() == power and game.state.status.turn() == turn, "browsing is free")
	await _trigger(1)
	await press_pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _trigger(0)
	await press_pad(JOY_BUTTON_A)
	expect(game.input_router.prepared_magic.get("name") == "force bolt" and game.world.compass.visible, "A aims the selected spell")
	await screenshot("point")
	await press_pad(JOY_BUTTON_B)
	expect(game.state.is_waiting_for_command() and game.state.status.energy() == power and game.state.status.turn() == turn, "cancel has no cost")


func _trigger(value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = JOY_AXIS_TRIGGER_RIGHT
	event.axis_value = value
	Input.parse_input_event(event)
	await get_tree().create_timer(0.18).timeout
