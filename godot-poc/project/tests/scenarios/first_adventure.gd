extends Scenario
## The smallest window at maximum interface size, from the title to the
## first step. Use the controls a new player sees without typing any keys.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	app.show_title()
	await _settle()
	var title := app.title as TitleScreen
	_fits(title.menu, "title menu")
	await screenshot("fresh-install")
	var first: Button = title.menu.get_child(0)
	# The caption at the right edge is part of the very first click.
	await click_at(first.get_global_rect().position + first.size * Vector2(0.86, 0.5))
	await _settle()
	var creation := app.title as CharacterCreation
	if not expect(creation != null, "New adventure opens the hero chooser"):
		return
	_fits(creation.begin, "Begin")
	_fits(creation._shuffle, "Surprise me")
	_fits(creation.back, "Back")
	_fits(creation.name_field, "Name")
	_fits(creation.role_blurb, "Role description")
	_fits(creation._gear, "Starting gear")
	expect(creation._gear_names[0].text == "Spear" and creation._gear_names[1].text == "Small shield", "starting weapon and shield shown")
	expect(creation._role_buttons.size() == CharacterOptions.ROLES.size(), "all roles are present")
	expect(creation._choices.gender.Mal.disabled and not creation._choices.gender.Fem.disabled, "the Valkyrie is female")
	# The pointer may already rest over another role after New adventure.
	var hover := InputEventMouseMotion.new()
	hover.position = _window_point(creation._role_buttons.Ran.get_global_rect().get_center())
	hover.global_position = hover.position
	Input.parse_input_event(hover)
	await screenshot("recommended-hero")
	expect(creation._role_buttons.Ran.tooltip_text.is_empty(), "another role’s advice cannot cover the selected portrait")
	expect(creation._role_buttons.Ran.is_hovered() and not creation._role_buttons.Ran.button_pressed and creation._role_buttons.Val.button_pressed, "the checked role stays selected under another hover")
	await click_control(creation._choices.race.Dwa)
	await _settle()
	expect(creation.selection.align == "Law" and creation._choices.align.Neu.disabled, "dwarven Valkyrie is lawful")
	var old_name: String = creation.selection.name
	await click_control(creation._roll)
	expect(creation.selection.name != old_name, "random name button offers a different name")
	var spear := creation._gear_icons[0].texture
	expect(spear == TileResolver.shared().texture("dwarvish-spear"), "the starting spear reflects the race")
	await screenshot("dwarven-valkyrie")
	mark()
	await click_control(creation.begin)
	game = app.game
	if not expect(game != null, "begin starts the selected character"):
		return
	await wait_for_command_prompt()
	await _settle()
	if not expect(game.dialogs.active is RecordScreen, "the reader opens"):
		return
	expect(game.state.character.race == "Dwa" and game.state.character.role == "Val", "same choice in the engine")
	await screenshot("arrival")
	await click_control(game.dialogs.active.footer.get_child(-1))
	await _settle()
	expect(not game.dialogs.owns_input(), "Continue shows the map")
	await settle_camera()
	var hero := game.state.map.hero
	var turn := game.state.status.turn()
	var target := Vector2i(-1, -1)
	for delta in GameState.DIRECTION_ORDER:
		var cell := game.state.map.cell(hero + delta)
		if Terrain.classify(cell).kind == Terrain.Kind.FLOOR and cell.get("semanticKind", "") not in ["monster", "pet"]:
			target = hero + delta
			break
	if expect(target.x >= 0, "there is an adjacent floor tile"):
		mark()
		await click_cell(target)
		await wait_for_command_prompt(4.0)
		expect(game.state.map.hero == target and game.state.status.turn() == turn + 1, "one click in the dungeon walks one step")
		expect(ItemText.icon(ItemText.equipped(game.state, 0x100), game.state) == spear, "the preview shows the same spear as the live game")
		await screenshot("first-step")
	await click_control(game.hud.action_bar._buttons.inventory)
	await _settle()
	expect(game.dialogs.active is InventoryScreen, "the HUD is clickable")
	await screenshot("pack")


func _fits(control: Control, what: String) -> void:
	var rect := control.get_global_rect()
	expect(get_viewport().get_visible_rect().grow(1).encloses(rect), "%s fits (%s)" % [what, rect])


func _settle() -> void:
	await get_tree().create_timer(0.34).timeout
