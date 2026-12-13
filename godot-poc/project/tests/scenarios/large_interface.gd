extends Scenario
## The smallest window with the largest interface, including the spell
## controls that a Valkyrie doesn't start with.
func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await _settle()
	await start_game("Tala-Wiz-Hum-Fem-Neu", "1001")
	await _settle()
	note("window %s, layout %s" % [get_window().size, get_viewport().get_visible_rect().size])
	if expect(game.dialogs.active is RecordScreen, "opening story on screen"):
		_fits(game.dialogs.active.card, "introduction")
	await screenshot("introduction")
	await press(KEY_ESCAPE)
	await _settle()
	for key in game.hud.action_bar._buttons:
		var button: Control = game.hud.action_bar._buttons[key]
		if button.is_visible_in_tree():
			_fits(button, key)
	_fits(game.hud.hero_card, "hero")
	_fits(game.hud.minimap, "map")
	await screenshot("playing")
	for panel in ["inventory", "help", "history", "palette", "settings", "game_menu"]:
		game.input_router.open_ui(panel)
		await _settle()
		var active := game.dialogs.active
		if not expect(is_instance_valid(active), "%s opens" % panel):
			continue
		var card: Control = active.card if active is ModalCard else active._card
		_fits(card, panel)
		if active is InventoryScreen:
			for slot in active.gear.buttons:
				_fits(active.gear.buttons[slot], slot)
			_fits(active.floor_strip, "ground")
		await screenshot(panel)
		await press(KEY_ESCAPE)
		await _settle()
		if game.dialogs.owns_input():
			await press(KEY_ESCAPE)
			await _settle()
	await type_text("D")
	await _settle()
	var floor_view := game.dialogs.active as ContainerScreen
	if expect(floor_view != null, "D gives access to the floor"):
		_fits(floor_view.card, "drop")
		_fits(floor_view._move_in, "drop action")
		expect(floor_view._right.get_parent().size.y > 180, "several rows fit in the scrolling list")
		await screenshot("transfers")
		await press(KEY_ESCAPE)
		await _settle()
	await type_text("Z")
	await _settle()
	if game.dialogs.active is ModalCard:
		_fits(game.dialogs.active.card, "cast")
		await screenshot("spells")
		await press(KEY_ESCAPE)
	app.settings.ui_scale = 1.0
	app.apply_ui_scale()
	get_window().size = Vector2i(1920, 1080)


func _fits(control: Control, what: String) -> void:
	var view := get_viewport().get_visible_rect().grow(1)
	var rect := control.get_global_rect()
	expect(view.encloses(rect), "%s fits (%s in %s)" % [what, rect, view])


func _settle() -> void:
	await get_tree().create_timer(0.35).timeout
