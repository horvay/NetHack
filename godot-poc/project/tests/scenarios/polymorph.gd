extends Scenario
## Polymorph shows on the hero (real game from a bridge fixture): quaffing a
## potion of polymorph turns the hero into a monster; the map sprite, the HUD
## portrait and the character sheet show that monster, and the hero's own
## portrait comes back with their form.


func run() -> void:
	await start_fixture("Poly-Val-Hum-Fem-Law", "status/polymorph-potion")
	await press(KEY_ESCAPE)
	var resolver := TileResolver.shared()
	var own := resolver.player_avatar_id(game.state.character)
	expect(game.hud.portrait_asset == own, "the HUD shows the hero (%s)" % game.hud.portrait_asset)
	var form := ""
	for attempt in 3:
		await _quaff_polymorph()
		form = str(game.state.map.cell(game.state.map.hero).get("heroForm", ""))
		note("quaff %d: form '%s', HD %d" % [attempt, form, game.state.status.number(StatusModel.Field.HD)])
		if form != "":
			break
	if not expect(form != "", "a potion of polymorph turned the hero into a monster"):
		return
	var asset := resolver.asset_for_semantic_name(form, "monster")
	expect(asset != "" and asset != own, "%s has a tile (%s)" % [form, asset])
	expect(game.world.actors.actors.hero.asset == asset, "the map shows the hero as %s (%s)" % [form, game.world.actors.actors.hero.asset])
	expect(game.hud.portrait_asset == asset, "the HUD portrait is the %s (%s)" % [form, game.hud.portrait_asset])
	expect(game.hud._stat_labels["Lv"].text.begins_with("HD "), "the HUD shows hit dice (%s)" % game.hud._stat_labels["Lv"].text)
	await screenshot("polymorphed")
	if form == "fire elemental":
		await _check_kick(false, "without-legs")
	mark()
	game.send_keys(char(24))  # ^X
	await get_tree().create_timer(1.0).timeout
	expect(game.dialogs.active is CharacterSheet, "^X opens the character sheet (%s)" % game.dialogs.active)
	await screenshot("character-sheet")
	for i in 3:
		if game.dialogs.owns_input():
			await press(KEY_ESCAPE)
			await get_tree().create_timer(0.2).timeout

	# Sight returning repaints terrain during a delay_output sequence. A
	# floor redraw must never appear above the level as a spinning object.
	var aerial_sprites := []
	var watch := func(node: Node) -> void:
		if node is Sprite2D and not is_zero_approx(node.rotation):
			aerial_sprites.append(node.position)
	game.world.floaters.child_entered_tree.connect(watch)
	# Back in their own form (#monster isn't needed: wait out the polymorph).
	for i in 60:
		if game.state.map.cell(game.state.map.hero).get("heroForm", "") == "":
			break
		mark()
		game.send_keys("20s")
		await wait_for_command_prompt(10.0)
		for j in 3:
			if game.dialogs.owns_input():
				await press(KEY_ESCAPE)
				await get_tree().create_timer(0.2).timeout
	if expect(game.state.map.cell(game.state.map.hero).get("heroForm", "") == "", "the polymorph wore off (turn %s)" % game.state.status.text(StatusModel.Field.TIME)):
		expect(game.world.actors.actors.hero.asset == own and game.hud.portrait_asset == own, "the hero's own look is back (%s, %s)" % [game.world.actors.actors.hero.asset, game.hud.portrait_asset])
		expect(game.hud._stat_labels["Lv"].text == "Lv 1", "the HUD shows the experience level again (%s)" % game.hud._stat_labels["Lv"].text)
		await screenshot("own-form")
		await _check_kick(true, "legs-restored")
	game.world.floaters.child_entered_tree.disconnect(watch)
	expect(aerial_sprites.is_empty(), "no rotating tiles while sight returns (%s)" % [aerial_sprites])


func _check_kick(available: bool, label: String) -> void:
	var state := game.state
	var turn := state.status.turn()
	expect(state.form_can_kick == available, "the command prompt reflects the current form")
	var square := state.map.hero + Vector2i.RIGHT
	await click_cell(square, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "a square menu is available"):
		return
	var found := menu._buttons.any(func(b: Button) -> bool: return b.get_meta("action") == "kick")
	expect(found == available, "kick only appears when the hero has legs")
	await screenshot(label)
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.25).timeout
	await click_control(game.hud.action_bar._buttons.commands)
	await get_tree().create_timer(0.25).timeout
	var palette := game.dialogs.active as CommandPalette
	if not expect(palette != null, "the command list opens"):
		return
	await type_text("kick")
	found = palette.entries.any(func(e: Dictionary) -> bool: return e.get("id") == "kick" or e.get("keys") == "#kick\n")
	expect(found == available, "commands and shortcuts agree with the square menu")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.25).timeout
	expect(state.status.turn() == turn, "checking available actions has no cost")


func _quaff_polymorph() -> void:
	var potion := ""
	for item in game.state.inventory:
		if ItemText.display_name(item).contains("polymorph"):
			potion = char(int(item.selector))
	if potion == "":
		return
	mark()
	game.send_keys("q")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and e.get("name") != "bridge_command_prompt", "quaff question")
	game.send_keys(potion)
	for i in 4:
		await get_tree().create_timer(0.4).timeout
		if game.dialogs.owns_input():
			await press(KEY_ESCAPE)
	await wait_for_command_prompt(5.0)
	await get_tree().create_timer(0.5).timeout
