extends Scenario
## Both wands are unknown. One will ask for a direction and one will
## not. Only NetHack knows which is which before release.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Liriel-Val-Hum-Fem-Law", "equipment/hidden-wands")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var hero := state.map.hero
	var start := state.status.turn()
	var wands := state.inventory.filter(func(i: Dictionary) -> bool: return i.get("publicClass") == "wand")
	if not expect(wands.size() == 2 and not wands[0].semanticKnown and not wands[1].semanticKnown, "two unidentified wands"):
		return
	var pet := hero + Vector2i.RIGHT
	expect(CellActions.is_pet(state.map.cell(pet)) and game.world.terrain.covered_items.has(pet), "a known pair of boots is marked under the kitten")
	await screenshot("covered-boots")
	var since := events.size()
	var quick := game.hud.action_bar.quick.buttons[0]
	await click_control(quick)
	await _settle()
	if not expect(_aiming(wands[0]), "an unknown wand keeps the actual item prompt open"):
		return
	await screenshot("no-charge-yet")
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	expect(game.dialogs.blocking_modal() != null, "a friendly target needs confirmation")
	await screenshot("guard-kitten")
	await press_pad(JOY_BUTTON_B)
	if not expect(_aiming(wands[0]), "still aiming after refusing"):
		return
	mark()
	await press_pad(JOY_BUTTON_B)
	await wait_for_command_prompt()
	expect(state.status.turn() == start and _directions(since).is_empty(), "cancel cannot spend a charge or answer a direction")
	await screenshot("free-cancel")
	await type_text("i")
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "open inventory"):
		return
	for slot in pack._slots:
		if slot.item.get("objectId") == wands[1].objectId:
			await click_control(slot)
			break
	await _settle()
	await click_control(pack.find_child("Action_zap", true, false))
	await _settle()
	if not expect(_aiming(wands[1]), "Zap in inventory gives the same preview for the other wand"):
		return
	await screenshot("inventory-aim")
	mark()
	await press_pad(JOY_BUTTON_DPAD_LEFT)
	await wait_for_command_prompt()
	expect(state.map.hero == hero and state.status.turn() == start + 1 and _directions(since).size() == 1, "one real direction for the probe")
	since = events.size()
	await click_control(quick)
	await _settle()
	if not expect(_aiming(wands[0]), "light still looks like any unknown wand"):
		return
	await screenshot("pad-or-mouse")
	mark()
	await click_cell(hero + Vector2i.LEFT)
	await wait_for_command_prompt()
	await _settle()
	expect(state.map.hero == hero and state.status.turn() == start + 2 and _directions(since).is_empty(), "light uses one turn and never leaks a move")
	await screenshot("after-light")
	# Preserve immediate native z followed by the item's classic letter.
	mark()
	await type_text("z")
	await wait_for_named("shim_yn_function")
	await type_text(char(int(wands[1].selector)))
	await _settle()
	expect(game.input_router.spent_magic() == "zap" and state.request.kind == "direction", "classic zap stays on NetHack's committed aiming path")
	await screenshot("classic")
	await press(KEY_ESCAPE)


func _aiming(wand: Dictionary) -> bool:
	return game.state.request.get("kind") == "yn" and game.input_router.prepared_magic.get("wand") == wand.objectId \
			and "1 charge" in game.dialogs._keyboard_hint and game.world.compass.visible and not game.dialogs.owns_input()


func _directions(since: int) -> Array:
	return events_named("bridge_prompt_answer", since).filter(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.direction")


func _settle() -> void:
	await get_tree().create_timer(0.35).timeout
