extends Scenario
## Attacking by mouse must not silently start travel or bash with a bow.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Ash-Ran-Hum-Fem-Neu", "equipment/archer-lane")
	await press(KEY_ESCAPE)
	await _settle()
	var state := game.state
	var hero := state.map.hero
	var turn := state.status.turn()
	var target := hero + Vector2i(4, 0)
	expect(game.hud.hand_label.text.contains("Bow") and game.hud.hand_icon.texture != null, "main hand is visible")
	expect(CellActions.fire_at(state, hero + Vector2i(-4, 0)).is_empty(), "never aim across a peaceful creature")
	expect(CellActions.fire_at(state, hero + Vector2i(-2, 0)).is_empty(), "no shortcut for a peaceful creature")
	expect(CellActions.fire_at(state, hero + Vector2i(3, -2)).is_empty(), "never round a direction for a targeted shot")
	# The same place can show Follow passage when a foe comes into view.
	# A click there should never turn into a silent swing with the bow.
	var choices := game.hud.action_bar._context_box.get_children().filter(func(b: Button) -> bool: return b.get_meta("action_id", "") == "melee")
	if not expect(choices.size() == 1 and choices[0].text == "Fight…" and is_zero_approx(choices[0].get_node("Direction").rotation), "the adjacent bow action is a choice"):
		await screenshot("missing-choice")
		return
	var motion := InputEventMouseMotion.new()
	motion.position = _window_point(choices[0].get_global_rect().get_center())
	motion.global_position = motion.position
	Input.parse_input_event(motion)
	await _settle()
	expect(game.world._hovered == hero + Vector2i.DOWN, "hovering the attack button marks that enemy")
	expect(game.hud.inspector.visible and choices[0].tooltip_text == "", "one preview links the attack button to this creature")
	await screenshot("close-choice")
	await click_control(choices[0])
	await _settle()
	expect(game.dialogs.active is ContextMenu and state.status.turn() == turn, "no attack under the travel button")
	await press(KEY_ESCAPE)
	await _settle()
	await press(KEY_F, 102)
	await _settle()
	var labels := game.dialogs.banner_chips.get_children().map(func(b: Button) -> String: return b.text)
	expect("Ceiling  <" in labels and "Floor  >" in labels, "vertical shots are distinct from north and south")
	await screenshot("vertical-targets")
	await press(KEY_ESCAPE)
	await _settle()
	expect(state.status.turn() == turn, "cancel preserves the turn")
	await click_cell(hero + Vector2i.DOWN, MOUSE_BUTTON_RIGHT)
	await _settle()
	var nearby := game.dialogs.active as ContextMenu
	if not expect(nearby != null, "adjacent creature menu opens"):
		return
	expect(_button(nearby, "attack").text.contains("Bash with bow"), "the melee choice names the bow")
	expect(_button(nearby, "fire-target") != null, "a shot is available even at close range")
	await screenshot("close-quarters")
	await press(KEY_ESCAPE)
	await _settle()
	await hover_cell(target)
	await screenshot("line-of-fire")
	var since := events.size()
	await click_cell(target)
	await _settle()
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null and state.status.turn() == turn, "a distant hostile gives a choice without moving"):
		note("target %s intent %s" % [state.map.cell(target).get("actionAffordances", []), CellActions.click_intent(state, target)])
		return
	var fire := _button(menu, "fire-target")
	if not expect(fire != null and fire.text.contains("Fire arrows"), "offer the ready ammunition"):
		return
	expect(menu._clear_shot and menu.cell == target, "the line to the chosen enemy stays visible while choosing")
	await screenshot("choose-attack")
	mark()
	await click_control(fire)
	await wait_for_command_prompt()
	await _settle()
	var answers := events_named("bridge_prompt_answer", since).filter(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.direction")
	expect(answers.size() == 1 and int(answers[0].keycode) == state.direction_key(Vector2i.RIGHT).unicode_at(0), "the direction is sent only when asked")
	expect(state.map.hero == hero and state.status.turn() == turn + 1 and int(ItemText.equipped(state, 0x200).get("quantity", 12)) < 12, "arrows spent, one turn and no travel")
	await screenshot("shot")
	var dagger := state.inventory.filter(func(item: Dictionary) -> bool: return ItemText.card_name(item) == "Dagger")
	if not expect(dagger.size() == 1, "a dagger is in the pack"):
		return
	mark()
	await type_text("x")
	await wait_for_command_prompt()
	await _settle()
	expect(game.hud.hand_label.text == "Unarmed", "the hero stows the bow")
	mark()
	game.input_router.execute_item(int(dagger[0].objectId), "wield")
	await wait_for_command_prompt()
	await _settle()
	expect(game.hud.hand_label.text.contains("Dagger") and CellActions.melee_label(state) == "Attack with dagger", "the HUD and melee choice follow the equipped weapon")
	var bow := ItemText.equipped(state, 0x400)
	if not expect(not bow.is_empty(), "the bow is the alternate"):
		return
	game.quick_items.assign(1, int(bow.objectId))
	await _settle()
	var swap := game.hud.action_bar.quick.buttons[1]
	expect(swap.tooltip_text.begins_with("Swap to bow"), "the swap destination is the bow")
	mark()
	await click_control(swap)
	await wait_for_command_prompt()
	await _settle()
	expect(game.hud.hand_label.text.contains("Bow") and swap.tooltip_text.begins_with("Swap to dagger"), "after swapping, the shortcut and main hand are distinct")
	await screenshot("swapped")
	var marked := {}
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") != "melee":
			continue
		var badge := button.get_node("Direction") as Control
		var center := badge.get_global_transform() * badge.pivot_offset
		expect(button.get_global_rect().grow(-13).has_point(center), "the direction badge fits within the attack button")
		var point := _window_point(button.get_global_rect().get_center())
		motion = InputEventMouseMotion.new()
		motion.position = point
		motion.global_position = point
		Input.parse_input_event(motion)
		await _settle()
		var delta := game.world._hovered - hero
		expect(Vector2.DOWN.rotated(badge.rotation).is_equal_approx(Vector2(delta).normalized()) and not marked.has(delta), "each arrow points to its own target")
		marked[delta] = true
	expect(marked.size() >= 2, "two nearby enemies have distinct buttons")
	await screenshot("multiple-targets")
	await _single_shot()


func _single_shot() -> void:
	session.stop_game()
	await wait_for_game_end()
	if app.has_node("EndScreen"):
		app.get_node("EndScreen").queue_free()
	get_window().size = Vector2i(1280, 720)
	app.settings.number_pad = true
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Ash-Ran-Hum-Fem-Neu", "equipment/archer-lane")
	await press(KEY_ESCAPE)
	await _settle()
	var state := game.state
	var hero := state.map.hero
	var turn := state.status.turn()
	var since := events.size()
	await click_cell(hero + Vector2i(4, 0))
	await _settle()
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "an aimed shot opens the choices at large scale"):
		return
	var one := _button(menu, "fire-one-target")
	var tile := WorldView.TILE * game.world.camera.zoom
	var down := Rect2(game.world.screen_of_cell(hero + Vector2i(6, 2)) - tile * 0.5, tile)
	expect(not menu._panel.get_global_rect().intersects(down), "the compact attack menu leaves the stairs in view")
	await screenshot("one-arrow")
	if not expect(one != null and one.is_visible_in_tree(), "a targeted single shot is a direct choice"):
		return
	mark()
	await click_control(one)
	await wait_for_command_prompt()
	await _settle()
	var answers := events_named("bridge_prompt_answer", since).filter(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.direction")
	expect(answers.size() == 1 and int(answers[0].keycode) == state.direction_key(Vector2i.RIGHT).unicode_at(0), "the shot uses the selected direction with number pad")
	expect(state.status.turn() == turn + 1 and state.map.hero == hero and ItemText.equipped(state, 0x200).get("quantity") == 11, "one arrow fired without traveling")
	await screenshot("one-spent")


func _button(menu: ContextMenu, id: String) -> Button:
	for button in menu._buttons:
		if button.get_meta("action") == id:
			return button
	return null


func _settle() -> void:
	await get_tree().create_timer(0.32).timeout
