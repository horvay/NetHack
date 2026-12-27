extends Scenario
## Aster found a locked chest barehanded. Even the sling on the floor
## could not pry it open. Learn the lock through a real loot attempt.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.show_key_hints = false
	await start_fixture("Aster-Val-Hum-Fem-Law", "container/covered-lock")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var open := _button("loot")
	if not expect(open != null and _button("locked-box") == null, "an unknown lock looks like an ordinary chest"):
		return
	var pile := state.map.pile(state.map.hero)
	expect(pile.size() == 1 and not "locked" in pile[0].displayName, "the first pile discloses no lock")
	expect(TerrainLayer.box_mark(pile[0]).is_empty(), "the sprite does not reveal an unknown lock")
	var open_point := open.get_global_rect().get_center()
	await screenshot("untried")
	mark()
	await click_control(open)
	await wait_for_event(func(e: Dictionary) -> bool: return "turns out to be locked" in str(e.get("text", "")), "the native locked chest message")
	await wait_for_command_prompt()
	await get_tree().create_timer(0.38).timeout
	note("after loot %s" % str(state.map.pile(state.map.hero)).left(130))
	var locked := _button("locked-box")
	await screenshot("discovered")
	if not expect(locked != null and _button("loot") == null, "Open chest changes to Locked chest"):
		return
	expect(locked.icon == ItemText.icon(pile[0], state), "the unopened chest keeps its own icon without promising a key")
	expect(locked.get_global_rect().has_point(open_point), "a repeat click explores the lock instead of picking up the chest")
	var turn := state.status.turn()
	await click_control(locked)
	var force := _force_button()
	if not expect(force != null and force.disabled and "wield" in force.text, "the weapon requirement is visible before trying to force"):
		return
	await screenshot("empty-hands")
	await click_control(force)
	expect(game.dialogs.active is ContextMenu and state.status.turn() == turn, "no command issued for the unavailable action")
	await press(KEY_ESCAPE)
	await _wield("sling")
	await click_cell(state.map.hero, MOUSE_BUTTON_RIGHT)
	force = _force_button()
	expect(force != null and force.disabled and not state.can_force_lock, "a launcher cannot force the lock either")
	await screenshot("sling")
	await press(KEY_ESCAPE)
	await _wield("dagger")
	if not expect(_button("locked-box") != null, "the lock survives an equipment change"):
		return
	await click_control(_button("locked-box"))
	force = _force_button()
	if not expect(force != null and not force.disabled and state.can_force_lock, "a wielded dagger enables forcing"):
		return
	await screenshot("dagger")
	mark()
	await click_control(force)
	await wait_for_named("shim_yn_function")
	await get_tree().create_timer(0.35).timeout
	await screenshot("pry")
	var question := game.dialogs.active as QuestionDialog
	if expect(question != null and question._labels.y.contains("Pry"), "the real risk prompt remains in charge"):
		await press(KEY_ESCAPE)
		await wait_for_command_prompt()
		var at := state.map.hero
		mark()
		await click_cell(at + Vector2i.RIGHT)
		await wait_for_command_prompt()
		await hover_cell(at)
		expect(state.map.hero != at and TerrainLayer.box_mark(state.map.cell(at)) == "locked", "the lock stays visible after stepping away")
		await screenshot("known-lock")


func _wield(kind: String) -> void:
	var items := game.state.inventory.filter(func(item: Dictionary) -> bool: return item.get("semanticName") == kind)
	if not expect(items.size() == 1, "the pack holds the " + kind):
		return
	mark()
	await type_text("w")
	await wait_for_named("shim_yn_function")
	await type_text(char(int(items[0].selector)))
	await wait_for_command_prompt()
	await get_tree().create_timer(0.32).timeout
	expect(ItemText.equipped(game.state, 0x100).get("semanticName") == kind, "wielded " + kind)


func _button(id: String) -> Button:
	for child in game.hud.action_bar._context_box.get_children():
		if child.get_meta("action_id", "") == id:
			return child
	return null


func _force_button() -> Button:
	var menu := game.dialogs.active as ContextMenu
	if menu != null:
		for button in menu._buttons:
			if button.get_meta("action", "") == "force":
				return button
	return null
