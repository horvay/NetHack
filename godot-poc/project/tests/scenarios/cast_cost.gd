extends Scenario
## Anwen aimed at a creature off the firing line and right-clicked.
## A preview must stay on the live menu, including after a declined hit.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Anwen-Wiz-Elf-Fem-Cha", "3141")
	await press(KEY_ESCAPE)
	var hero := game.state.map.hero
	var power := game.state.status.energy()
	var turn := game.state.status.turn()
	var hp := game.state.status.hp()
	var off_line := hero + Vector2i(-4, -1)
	await settle_camera()
	await click_cell(off_line, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "the hostile creature opens an action menu"):
		return
	var choices := menu._buttons.filter(func(b: Button) -> bool: return b.get_meta("action", "") == "cast")
	await screenshot("creature-actions")
	if not expect(choices.size() == 1, "a spellcaster can open Cast from the monster"):
		return
	if not await _aim(choices[0]):
		return
	var beginning := events.size()
	expect(game.world._hovered == off_line and game.world._blocked_aim, "opening Cast from a creature previews the original square even when out of line")
	await hover_cell(off_line)
	await screenshot("out-of-line", 0.22)
	expect(game.world._blocked_aim and game.hud.inspector._intent.text == "Out of line", "a misaligned monster does not look targetable")
	await click_cell(off_line)
	await _settle()
	expect(game.state.request.kind == "menu" and game.input_router.input_kind() == "direction", "misaligned click spends nothing")
	await click_cell(hero + Vector2i.LEFT)
	await _settle()
	if not expect(game.dialogs.blocking_modal() != null, "an attack on the visible kitten needs consent"):
		return
	await screenshot("guard-kitten")
	await press(KEY_ESCAPE)
	await _settle()
	await click_cell(hero)
	await _settle()
	if not expect(game.dialogs.blocking_modal() != null, "aiming a damaging spell at yourself needs consent"):
		return
	var shield := game.dialogs.blocking_modal() as ConfirmDialog
	expect(not shield.card.get_global_rect().has_point(game.world.screen_of_cell(hero)), "the threatened hero stays visible")
	await screenshot("guard-self")
	await press(KEY_ESCAPE)
	await _settle()
	mark()
	await click_cell(off_line, MOUSE_BUTTON_RIGHT)
	await wait_for_command_prompt()
	await _settle()
	_check_free(hero, turn, hp, power)
	expect(not events.slice(beginning).any(_direction), "the engine never started a cast")
	await screenshot("free-cancel")
	for cancel in ["escape", "button"]:
		if not await _aim():
			return
		mark()
		if cancel == "escape":
			await press(KEY_ESCAPE)
		else:
			await click_control(game.dialogs.banner_chips.get_child(-1))
		await wait_for_command_prompt()
		await _settle()
		_check_free(hero, turn, hp, power)
	# Classic keyboard selection remains the native choice and direction.
	mark()
	await type_text("Za")
	await wait_for_event(_direction, "classic direction prompt")
	await _settle()
	expect(game.input_router.spent_magic() == "cast" and game.dialogs.banner_label.text.contains("Spell committed"), "native spell prompt does not advertise a free cancellation")
	expect(game.dialogs.banner_label.text.contains("Force bolt") and game.state.status.energy() == power - 5, "the direction prompt names the spell and shows the paid cost")
	await hover_cell(hero + Vector2i.RIGHT)
	await screenshot("classic-aim")
	await click_cell(off_line, MOUSE_BUTTON_RIGHT)
	await _settle()
	expect(game.state.request.kind == "direction", "right-click cannot discharge a committed spell at the hero")
	await press(KEY_RIGHT)
	await wait_for_command_prompt()
	await _settle()
	expect(game.state.status.energy() == power - 5 and game.state.status.turn() == turn + 1, "one real force bolt spent five Power and one turn")
	expect(game.state.map.hero == hero, "no movement escaped the spell menu")
	await screenshot("cast")


func _aim(from_menu: Button = null) -> bool:
	var capture := from_menu != null
	mark()
	await click_control(from_menu if capture else game.hud.action_bar._buttons.cast)
	await wait_for_named("shim_select_menu")
	await _settle()
	var spells := game.dialogs.active as SpellsScreen
	if not expect(spells != null and spells.mode == "cast", "Cast opens the real choice"):
		return false
	if capture:
		await screenshot("spells")
	var bolt := spells.find_child("Spell_force_bolt", true, false) as Button
	if not expect(bolt != null, "force bolt present"):
		return false
	await click_control(bolt)
	await _settle()
	return expect(game.world.compass.visible and game.dialogs.banner.visible and not game.dialogs.owns_input() and game.state.request.kind == "menu", "preview keeps the menu pending")


func _check_free(hero: Vector2i, turn: int, hp: int, power: int) -> void:
	expect(game.state.status.turn() == turn and game.state.status.hp() == hp and game.state.status.energy() == power, "cancel spent no time, HP or Power")
	expect(game.state.map.hero == hero and not game.world.compass.visible and game.input_router.prepared_magic.is_empty(), "aim cleared and hero unmoved")


func _direction(event: Dictionary) -> bool:
	return event.get("promptPurpose") == "prompt.direction" and event.get("lifecycle") == "opened"


func _settle() -> void:
	await get_tree().create_timer(0.3).timeout
