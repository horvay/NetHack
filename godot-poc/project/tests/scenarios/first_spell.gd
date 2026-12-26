extends Scenario
## The mouse should find the same buttons when Sigrun learns her
## first spell, including when only Cast fits.


func run() -> void:
	get_window().size = Vector2i(1440, 810)
	await start_fixture("Sigrun-Ran-Elf-Fem-Cha", "object/first-spellbook")
	await press(KEY_ESCAPE)
	await settle_camera()
	var bar := game.hud.action_bar
	var before := _positions(bar)
	await screenshot("before")
	expect(game.state.known_spells == 0 and bar._buttons.cast.disabled and not bar.keycaps.cast.visible, "no misleading shortcut before learning a spell")
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await _settle()
	var small := _positions(bar)
	expect(not bar._buttons.spells.visible, "the narrow view has one magic slot")
	await screenshot("compact")
	await click_control(bar._buttons.inventory)
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null and pack._slots.size() == 1, "there is one book in the pack"):
		return
	await click_control(pack._slots[0])
	await _settle()
	var study := pack.find_child("Action_study", true, false) as Button
	await screenshot("book")
	if not expect(study != null and study.is_visible_in_tree(), "the book offers Study"):
		return
	mark()
	await click_control(study)
	await wait_for_command_prompt()
	await _settle()
	await screenshot("learned")
	expect(game.state.known_spells == 1 and not bar._buttons.cast.disabled and bar.keycaps.cast.visible, "the new spell unlocks Cast")
	expect(small == _positions(bar), "compact buttons are still in place")
	app.settings.ui_scale = 1.0
	app.apply_ui_scale()
	get_window().size = Vector2i(1440, 810)
	await _settle()
	await screenshot("ready")
	if not expect(before == _positions(bar), "the same coordinates still work after learning a spell"):
		note(str([before, _positions(bar)]))
	await click_control(bar._buttons.cast)
	await _settle()
	await screenshot("cast")
	expect(game.dialogs.active is SpellsScreen, "clicking the newly lit slot opens actual casting")


func _positions(bar: ActionBar) -> Dictionary:
	var points := {}
	for key in bar._buttons:
		var button: Button = bar._buttons[key]
		if button.is_visible_in_tree():
			points[key] = button.get_global_rect()
	points.quick = bar.quick.get_global_rect()
	return points


func _settle() -> void:
	await get_tree().create_timer(0.42).timeout
