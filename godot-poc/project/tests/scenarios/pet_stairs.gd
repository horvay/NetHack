extends Scenario
## Reproduce a player returning for a kitten they left upstairs. Naming
## takes no turn. Waiting advances play without committing to the stairs.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Brunhild-Val-Hum-Fem-Law", "pet/downstairs")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var ways := state.wayfinding
	var home := state.map.hero
	if not expect(ways.pets == [home + Vector2i(5, 0)], "one visible pet across the room"):
		return
	var wait := _action("wait-pet")
	if not expect(wait != null and wait.text.contains("Wait for kitten") and wait.icon != null, "a nearby action shows the pet"):
		return
	expect(CommandCatalog.search("pet").any(func(c: Dictionary) -> bool: return c.id == "name"), "pet finds the naming command")
	expect("alone" in _action("stairs").text and "stay behind" in _action("stairs").tooltip_text, "the stair button warns about leaving the kitten")
	await screenshot("downstairs")
	var stairs := _action("stairs").get_global_rect().get_center()
	await press_pad(JOY_BUTTON_B)
	var cap := _action("wait-pet").get_node_or_null("Shortcut") as Label
	expect(cap != null and cap.visible and cap.text == "L3", "the pet wait has a controller badge")
	await screenshot("pad-wait")
	await press_pad(JOY_BUTTON_LEFT_STICK)
	var menu := game.dialogs.active as ContextMenu
	var focus := get_viewport().gui_get_focus_owner()
	if not expect(menu and focus and focus.get_meta("action", "") == "wait-pet", "L3 lands on waiting instead of taking the stairs"):
		await screenshot("missing-wait")
		return
	expect(menu._projection == game.world.get_canvas_transform(), "menu outline tracks the live camera")
	var side := game.world.camera.zoom * WorldView.TILE
	var kitten := Rect2(game.world.screen_of_cell(ways.pets[0]) - side / 2, side)
	expect(not menu._panel.get_global_rect().intersects(kitten), "keep the kitten in sight while deciding whether to wait")
	await screenshot("wait-selected")
	await press_pad(JOY_BUTTON_B)
	await hover_cell(home)
	await get_tree().create_timer(0.3).timeout
	await _wait_once(_action("wait-pet"))
	var turn := state.status.turn()
	var pos := ways.pets[0]
	var actor := str(state.map.cell(pos).actorId)
	await click_cell(pos, MOUSE_BUTTON_RIGHT)
	var name_pet := _naming_button()
	if not expect(name_pet != null and name_pet.text.contains("Name pet"), "name a visible pet from its square"):
		return
	await screenshot("pet-actions")
	mark()
	await click_control(name_pet)
	await wait_for_named("shim_getlin", 3)
	var line := game.dialogs.active as LineDialog
	if not expect(line != null and line._query.to_lower().contains("kitten"), "the real name prompt opens for this kitten"):
		return
	await type_text("Miso")
	await screenshot("name-kitten")
	expect(line._target_projection == game.world.get_canvas_transform(), "a moving camera keeps the pet outline in place")
	expect(line.field.right_icon and not line.card.get_global_rect().has_point(game.world.screen_of_cell(pos)), "the naming prompt shows the selected pet beside the field and on the map")
	mark()
	await press(KEY_ENTER, 13)
	await wait_for_command_prompt()
	if not expect(state.pet_names.get(actor) == "Miso" and state.status.turn() == turn, "a new name appears immediately, without spending a turn"):
		return
	await hover_cell(pos)
	await get_tree().create_timer(0.35).timeout
	expect(game.hud.inspector.title.text == "Miso (kitten)", "hover shows the chosen name and species")
	expect(_action("wait-pet") != null and _action("wait-pet").text.contains("Wait for Miso"), "the stairs action names Miso too")
	var path := state.wayfinding.path_to(state.wayfinding.beside(pos))
	expect(not path.is_empty() and "Walk alongside" in game.hud.inspector._intent.text and game.hud.inspector._route == path, "aim for the floor beside the kitten")
	await screenshot("miso")
	await click_cell(pos, MOUSE_BUTTON_RIGHT)
	var rename := _naming_button()
	if not expect(rename != null and rename.text.contains("Rename pet"), "can change a name"):
		return
	mark()
	await click_control(rename)
	await wait_for_named("shim_getlin", 3)
	mark()
	await press(KEY_ESCAPE)
	await wait_for_command_prompt()
	expect(state.pet_names.get(actor) == "Miso" and state.status.turn() == turn, "cancel keeps the name and the turn")
	for i in 20:
		if _action("wait-pet") == null:
			break
		await _wait_once(_action("wait-pet"))
	if not expect(ways.pets.size() == 1 and (ways.pets[0] - home).length_squared() <= 2 and _action("wait-pet") == null, "the action disappears once Miso is alongside"):
		return
	await settle_camera()
	expect("alone" not in _action("stairs").text, "the warning clears when Miso is close enough")
	await screenshot("together")
	expect(_action("stairs").get_global_rect().get_center().is_equal_approx(stairs),
			"the stairs stay under the pointer when Miso catches up")
	mark()
	await click_control(_action("stairs"))
	await wait_for_command_prompt()
	var arrival := state.status.turn()
	expect(game.hud.action_bar._guarded_press.distance_to(stairs) < 1, "the arrival protects the original stair press")
	await click_at(stairs)
	await settle_camera()
	expect(state.status.turn() == arrival, "a second tap cannot reverse the descent")
	expect(state.map.depth == 2 and state.pet_names.get(actor) == "Miso", "NetHack brings Miso downstairs")
	var notice := game.hud.feed._notice
	expect(not is_instance_valid(notice) or not "last seen" in notice.text, "a pet in sight never gets a separation note")
	for i in 3:
		await _wait_once(game.hud.action_bar._buttons.wait)
	expect(state.map.depth == 2, "the repeated stair click did not queue an ascent")
	await screenshot("waiting-below")


func _wait_once(button: Button) -> void:
	var turn := game.state.status.turn()
	var since := events.size()
	mark()
	await click_control(button)
	await wait_for_command_prompt()
	var label: Label = game.hud._stat_labels.T
	note("Wait at turn %d, now %s" % [turn, label.text])
	expect(label.text == "Turn %d" % (turn + 1) and label.is_visible_in_tree(), "the visible turn counter advances")
	expect(commands_run(46, since).size() == 1, "one click sends exactly one wait")
	expect(game.hud._wait_flash != null, "the completed wait is acknowledged")


func _action(id: String) -> Button:
	for b in game.hud.action_bar._context_box.get_children():
		if b.get_meta("action_id", "") == id:
			return b
	return null


func _naming_button() -> Button:
	var menu := game.dialogs.active as ContextMenu
	if menu:
		for b in menu._buttons:
			if b.get_meta("action") == "name-pet":
				return b
	return null
