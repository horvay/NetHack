extends Scenario
## Reproduce a silent attack after multi-square travel. A force-fight
## prefix can retain a run. A menu attack on a visible enemy should
## take one turn, exactly like clicking the enemy directly.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Aster-Val-Hum-Fem-Law", "monster/kobold-after-travel")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var origin := state.map.hero + Vector2i.LEFT * 2
	var target := origin + Vector2i.LEFT
	await hover_cell(target)
	var card := game.hud.inspector
	expect("Move closer" in card._intent.text and card._route.size() == 2 and card._route[-1] == origin, "preview a clear walk beside the enemy")
	await screenshot("approach")
	mark()
	await click_cell(target)
	await wait_for_command_prompt()
	await get_tree().create_timer(0.55).timeout
	if not expect(state.map.hero == origin and state.status.turn() == 3, "native travel stops beside the sleeping monster"):
		return
	var foe := origin + Vector2i.LEFT
	var enemy := str(state.map.cell(foe).get("actorId", ""))
	if not expect(enemy != "" and game.hud.hand_label.text == "Unarmed", "an enemy is beside the unarmed hero"):
		return
	expect(game.feedback._target_named(origin, "you hit the hill giant!").x < 0, "no strike on the wrong creature")
	await press_pad(JOY_BUTTON_B, 0.25)
	var bar := game.hud.action_bar
	var button := bar._context_box.get_child(0) as Button
	if not expect(button != null and button.text == "Attack" and Vector2.DOWN.rotated(button.get_node("Direction").rotation).is_equal_approx(Vector2.LEFT) and button.icon != null and button.get_node("Shortcut").text == "Left stick", "an adjacent enemy shows the direction to attack"):
		await screenshot("missing-attack")
		return
	var badge := button.get_node("Direction") as Control
	var center := badge.get_global_transform() * badge.pivot_offset
	expect(button.get_global_rect().grow(-13).has_point(center) and center.x + 13 < button.get_node("Shortcut").get_global_rect().position.x, "the direction arrow clears the stick label and fits in the attack button")
	await screenshot("stick-attack")
	var choice := CellActions.neighbour_actions(state).filter(func(a: Dictionary) -> bool: return a.id == "melee")[0] as Dictionary
	var stale := choice.duplicate()
	stale.actor = "gone"
	game.input_router.run_cell_action(origin, stale)
	await press_pad(JOY_BUTTON_Y, 0.25)
	var palette := game.dialogs.active as CommandPalette
	if not expect(palette != null and palette.entries.any(func(entry: Dictionary) -> bool: return entry.id == "here-melee" and entry.label == "Attack unarmed ←"), "Available here also offers the attack"):
		await screenshot("missing-command")
		return
	await screenshot("attack-command")
	await press_pad(JOY_BUTTON_B)
	expect(state.status.turn() == 3, "stale actions and browsing cannot spend a turn")
	await click_cell(foe, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "the right click gives a choice"):
		return
	var attack: Button
	for b in menu._buttons:
		if b.get_meta("action") == "attack":
			attack = b
	if not expect(attack != null and attack.text.contains("Attack unarmed"), "the action names the attack"):
		return
	await screenshot("attack-action")
	for i in 3:
		if state.map.cell(foe).get("actorId") != enemy:
			break
		if i == 2:
			app.settings.reduced_motion = true
		var turn := state.status.turn()
		var first := state.messages.serial
		mark()
		if i == 0:
			await click_control(attack)
		elif i == 2:
			await click_control(bar._context_box.get_child(0))
		else:
			await click_cell(foe)
		await wait_for_command_prompt()
		await screenshot("blow-%d" % (i + 1), 0.09)
		var recent := state.messages.recent(8).filter(func(e: Dictionary) -> bool: return e.serial > first)
		note("action %d at turn %d: %s" % [i, turn, recent.map(func(e: Dictionary) -> String: return str(e.text))])
		expect(state.map.hero == origin and state.status.turn() == turn + 1, "one attack, no travel")
		expect(not recent.is_empty(), "the result is visible in the feed")
		var hit := recent.any(func(e: Dictionary) -> bool: return e.text.begins_with("You hit"))
		var missed := recent.any(func(e: Dictionary) -> bool: return e.text.begins_with("You miss"))
		if hit or missed:
			var results := game.world.floaters.get_children().filter(func(node: Node) -> bool: return node.get_meta("strike_at", Wayfinding.NONE) == foe and node.visible)
			expect(results.size() == 1 and results[0].get_child(0).text == ("Hit" if hit else "Miss"), "only the current attack result is shown over the foe")
			expect(game.world.actors.actors.hero.sprite.flip_h, "the hero faces the opponent on the left")
			if i == 2 and not results.is_empty():
				expect(not Motion.enabled() and results[0].get_child(0).scale == Vector2.ONE * 0.5, "the reduced-motion result appears at reading size")
			var hp := game.feedback._hp_label
			if is_instance_valid(hp) and hp.visible and not results.is_empty():
				expect(absf(hp.position.y - results[0].position.y) >= 12, "the blow and the hero's HP change occupy separate lines")
		await get_tree().create_timer(0.36).timeout
	await screenshot("afterwards")
