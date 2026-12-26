extends Scenario
## From the HUD to equipment and a real pickup without knowing any keys.
## The same picker also lets returning players search by a case-sensitive key.


func run() -> void:
	await start_fixture("Kit-Val-Hum-Fem-Law", "ground/pickup-pile-on-hero")
	await press(KEY_ESCAPE)
	await _settle()
	var start := game.state.status.turn()
	var pile := game.hud.pile_peek
	expect(pile.visible and pile._title.text == "At your feet  ·  3 stacks", "a short heading fits above the pile")
	expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return "staircase up out of the dungeon" in e.text), "the complete terrain description remains in history")
	await screenshot("pile-on-stairs")
	await click_control(pile.dismiss)
	await _settle()
	expect(not pile.visible and game.state.status.turn() == start and not game.dialogs.owns_input(), "dismiss the floor list without opening a menu or passing a turn")
	var palette := await _commands()
	expect(not pile.visible, "a panel hides the pile")
	if palette == null:
		return
	await click_control(palette._categories.Equipment)
	await _settle()
	expect(palette._category == "Equipment" and palette.entries.all(func(entry: Dictionary) -> bool: return entry.cat == "Equipment"), "category limits the list")
	await screenshot("equipment")
	await click_control(palette._buttons[0])
	await _settle()
	if not expect(game.dialogs.active is EquipmentScreen, "Equipment opens the gear view"):
		return
	await screenshot("gear")
	await press(KEY_ESCAPE)
	await _settle()
	palette = await _commands()
	if palette == null:
		return
	await click_control(palette._categories.Items)
	await type_text("D")
	expect(palette.entries[0].id == "drop-many", "case-sensitive D finds Drop several before d")
	await press(KEY_BACKSPACE)
	await type_text("grab")
	await _settle()
	if not expect(not palette.entries.is_empty() and palette.entries[0].id == "pickup", "grab finds Pick up"):
		return
	await screenshot("search-by-alias")
	await click_control(palette._buttons[0])
	await _settle()
	var floor_view := game.dialogs.active as ContainerScreen
	if not expect(floor_view != null and floor_view.source == "ground", "pick up opens the ground panel"):
		return
	expect(game.state.status.turn() == start, "finding commands is free")
	await click_control(floor_view._left.get_child(0))
	await screenshot("choose-stack")
	mark()
	await click_control(floor_view._move_out)
	await wait_for_command_prompt(4.0)
	await _settle()
	expect(game.state.status.turn() == start + 1 and game.state.map.pile(game.state.map.hero).size() == 2, "exactly one stack was picked up in one turn")
	await screenshot("picked-up")


func _commands() -> CommandPalette:
	await click_control(game.hud.action_bar._buttons.commands)
	await _settle()
	expect(game.dialogs.active is CommandPalette, "Commands button opens the list")
	return game.dialogs.active as CommandPalette


func _settle() -> void:
	await get_tree().create_timer(0.30).timeout
