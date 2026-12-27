extends Scenario
## A player opened Cast on a newt and saw their kitten highlighted.
## Stage the two creatures in the same positions beside the Wizard.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Kestrel-Wiz-Hum-Fem-Neu", "monster/newt-and-kitten")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var newt := start + Vector2i.LEFT
	var kitten := start + Vector2i.UP
	var power := state.status.energy()
	await screenshot("starting-room")
	if not expect(state.map.cell(newt).get("semanticName") == "newt" and CellActions.is_pet(state.map.cell(kitten)), "the hostile newt and friendly kitten both start in reach"):
		return
	await click_cell(newt, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "the newt has a square menu"):
		return
	var cast := menu._buttons.filter(func(b: Button) -> bool: return b.get_meta("action", "") == "cast")
	if not expect(cast.size() == 1, "a single casting choice"):
		return
	mark()
	await click_control(cast[0])
	await wait_for_named("shim_select_menu")
	await get_tree().create_timer(0.25).timeout
	var spells := game.dialogs.active as SpellsScreen
	if not expect(spells != null, "a choice of spells"):
		return
	var bolt := spells.find_child("Spell_force_bolt", true, false) as Button
	await click_control(bolt)
	await get_tree().create_timer(0.35).timeout
	await screenshot("selected-newt")
	expect(game.world._hovered == newt and not game.world._blocked_aim and game.world.compass.visible, "aim starts on the creature that opened the spell menu")
	expect(game.dialogs.banner_label.text.contains("Click") and game.hud.inspector._intent.text.contains("west"), "the preview shows the direction and waits for a click")
	expect(state.status.energy() == power and state.status.turn() == 1, "the spell has not been cast")
	# A tall aim banner used to mask the name above the target.
	get_window().size = Vector2i(1280, 720)
	app.settings.minimap_size = "large"
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await settle_camera()
	await hover_cell(kitten)
	await get_tree().create_timer(0.32).timeout
	var card := game.hud.inspector
	expect(card.visible and not game.dialogs.banner.get_global_rect().intersects(card.get_global_rect()), "the entire inspection card clears the aiming controls")
	expect(not card.get_global_rect().has_point(game.world.screen_of_cell(kitten)), "the creature stays in view")
	await screenshot("small-aim")
	expect(game.world._hovered == kitten and state.status.turn() == 1, "the pointer can still choose another target")
	mark()
	await click_cell(newt)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.35).timeout
	await screenshot("confirmed")
	expect(state.status.energy() == power - 5 and state.status.turn() == 2, "one confirmed direction casts once")
	expect(state.messages.entries.any(func(e: Dictionary) -> bool: return "kill the newt" in e.text), "the newt was hit")
	expect(game.input_router._spell_target == Wayfinding.NONE and state.wayfinding.pets.size() == 1, "a later cast starts fresh and the kitten is safe")
