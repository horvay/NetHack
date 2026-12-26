extends Scenario
## Controller play with real joypad events: walk with the left stick, open
## the pack with X and back out with B, open the palette with Y and move
## focus with the D-pad, then press A on the level-1 up staircase — which
## must NOT leave the dungeon (that is never a default action).


func run() -> void:
	await start_game("Brunhild-Val-Hum-Fem-Law", "1001")
	await press(KEY_ESCAPE)
	var start := game.state.map.hero
	await _stick(Vector2(-1, 0))
	await get_tree().create_timer(0.5).timeout
	await _stick(Vector2.ZERO)
	await wait_for_command_prompt()
	# A held stick emits several steps. The first matching event can
	# precede the last step, so wait for that step to finish as well.
	await get_tree().process_frame
	for frame in 90:
		if game.state.is_waiting_for_command():
			break
		await get_tree().process_frame
	expect(game.state.is_waiting_for_command(), "the last stick step has finished")
	note("stick walk %s -> %s" % [start, game.state.map.hero])
	expect(game.state.map.hero != start, "the left stick walks the hero")
	var bag: Button = game.hud.action_bar._buttons["inventory"]
	expect(bag.text == "Inventory" and game.hud.action_bar.keycaps.inventory.visible and game.hud.action_bar.keycaps.inventory.text == "X" and game.hud.action_bar.keycaps.menu.visible and game.hud.action_bar.keycaps.menu.text == "Start", "the action bar shows pad buttons once the pad is used (%s)" % bag.text)

	var before_pause := events.size()
	await _button(JOY_BUTTON_START)
	await get_tree().create_timer(0.25).timeout
	if expect(game.dialogs.active is GameMenu, "Start pauses"):
		expect(game.dialogs.active.buttons.resume.has_focus(), "Resume is the safe choice")
		await screenshot("pad-menu")
		await _button(JOY_BUTTON_B)
		await get_tree().create_timer(0.25).timeout
		var sent := commands_run(0, before_pause).map(func(e: Dictionary) -> int: return int(e.keycode))
		expect(not game.dialogs.owns_input() and sent.is_empty(), "B resumes without sending input (keys %s)" % [sent])
	await _button(JOY_BUTTON_X)
	expect(game.dialogs.active is InventoryScreen, "X opens the pack")
	await screenshot("pad-inventory")
	await _button(JOY_BUTTON_B)
	await get_tree().create_timer(0.2).timeout
	expect(not game.dialogs.owns_input(), "B closes the pack")

	await _button(JOY_BUTTON_Y)
	expect(game.dialogs.active is CommandPalette, "Y opens the command palette")
	expect(game.dialogs.active._buttons[game.dialogs.active._selected].has_focus(), "Y starts on the first safe command")
	await _button(JOY_BUTTON_DPAD_DOWN)
	var focused := get_viewport().gui_get_focus_owner()
	expect(focused != null and game.dialogs.active.is_ancestor_of(focused), "the D-pad moves focus inside the dialog")
	await screenshot("pad-palette")
	await _button(JOY_BUTTON_B)
	await get_tree().create_timer(0.2).timeout

	# Walk back onto the up stairs. Leave is never the default.
	if game.state.map.hero != start:
		mark()
		game.session.send_map_click(start, 1)
		await wait_for_command_prompt()
	await get_tree().create_timer(0.25).timeout
	var bar := game.hud.action_bar
	expect(bar.keycaps.search.visible and bar.keycaps.search.text == "A", "A is on Search while on the exit")
	var turn := game.state.status.turn()
	_cursor_before_a = events.size()
	# On dungeon level 1 the up stairs lead out of the dungeon: A must never
	# take them by default; it searches instead.
	mark()
	await _button(JOY_BUTTON_A)
	await wait_for_command_prompt()
	var asked := events.slice(_cursor_before_a).any(func(e: Dictionary) -> bool: return e.get("name") == "shim_yn_function")
	expect(not asked, "A on the level-1 stairs does not offer to leave the dungeon")
	expect(game.state.map.depth == 1, "still in the dungeon")
	expect(game.state.status.turn() == turn + 1 and game.state.map.hero == start, "A searched in place")
	await screenshot("pad-safe-stairs")

	# The run-ending action is kept off the main bar. Open the full menu,
	# then use B to back out of the confirmation without sending anything.
	expect(not bar._context_box.get_children().any(func(c: Node) -> bool: return c is Button and c.text.contains("Leave the dungeon")), "the dock keeps the exit off the main path")
	expect(bar.here.text.contains("L3"), "My tile shows the stick button")
	await press_pad(JOY_BUTTON_LEFT_STICK)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "L3 opens actions on this square"):
		return
	await screenshot("stairs-menu")
	expect(not menu._buttons[0].text.contains("Leave the dungeon"), "the exit is never the default")
	var leave: Button = null
	for child in menu._buttons:
		if child.text.contains("Leave the dungeon"):
			leave = child
	if expect(leave != null, "the stairs offer Leave the dungeon"):
		for i in menu._buttons.size():
			if leave.has_focus():
				break
			await press_pad(JOY_BUTTON_DPAD_DOWN, 0.1)
		if not expect(leave.has_focus(), "D-pad can reach Leave"):
			return
		await press_pad(JOY_BUTTON_A)
		var confirm := game.dialogs.blocking_modal()
		if not expect(confirm is ConfirmDialog, "leaving asks for confirmation"):
			return
		var cancel := get_viewport().gui_get_focus_owner() as Button
		expect(cancel != null and cancel.text == "Cancel  B", "the focused safe answer says B")
		await screenshot("pad-confirm-leave")
		var since := events.size()
		await _button(JOY_BUTTON_B)
		await get_tree().create_timer(0.3).timeout
		expect(game.dialogs.blocking_modal() == null, "B closed the Are you sure? card")
		expect(commands_run(0, since).is_empty() and game.state.map.depth == 1, "and nothing was sent to NetHack")

	# Text from a pad: engrave in the dust (E, then - for fingers), take the
	# "Elbereth" suggestion and confirm, with no keyboard at all.
	mark()
	game.send_keys("E")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and str(e.get("query", "")).to_lower().contains("write with"), "write with what")
	game.send_keys("-")
	var line_event := await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "shim_getlin", "the engrave text prompt")
	await get_tree().create_timer(0.3).timeout
	var line := game.dialogs.active as LineDialog
	if expect(line != null and line._first_key != null, "the text prompt shows an on-screen keyboard for the pad"):
		expect(line._first_key.has_focus(), "the first key has controller focus")
		var chip: Button = null
		for node in line.find_children("*", "Button", true, false):
			if (node as Button).text == "Elbereth":
				chip = node
		expect(chip != null, "engraving suggests Elbereth")
		await screenshot("pad-keyboard", 0.2)
		if chip:
			await _button(JOY_BUTTON_DPAD_UP)
			expect(chip.has_focus(), "Up from the keyboard reaches the suggested word")
			await _button(JOY_BUTTON_A)
		expect(line.field.text == "Elbereth", "A on the suggestion fills it in (%s)" % line.field.text)
		var ok: Button = null
		for node in line.footer.get_children():
			if node is Button and (node as Button).text.begins_with("OK"):
				ok = node
		expect(ok != null and ok.text.ends_with(" Start"), "the keyboard has a separate button for submitting")
		await _button(JOY_BUTTON_START)
		await wait_for_command_prompt()
		expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return str(e.text).to_lower().contains("write in the dust")), "the hero wrote in the dust")
		# Again from the keyboard: Enter at "add to the current engraving?"
		# gives NetHack's default (Yes, add), as in tty; it never wipes the
		# Elbereth out.
		mark()
		await type_text("E")
		await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and str(e.get("query", "")).to_lower().contains("write with"), "write with what")
		await type_text("-")
		var add := await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "shim_yn_function" and str(e.get("query", "")).to_lower().contains("add to the current"), "add to the current engraving?")
		expect(str(add.get("default", "")) == "y", "the bridge sends NetHack's default answer (%s)" % add.get("default", ""))
		await get_tree().create_timer(0.3).timeout
		var question := game.dialogs.active as QuestionDialog
		expect(question != null and question.default_choice == "y", "the question knows its default is Yes")
		await screenshot("engrave-add-default")
		await press(KEY_ENTER, 13)
		await wait_for_event(func(e: Dictionary) -> bool: return e.get("name") == "shim_getlin", "what to add")
		await get_tree().create_timer(0.2).timeout
		await type_text("x")
		await press(KEY_ENTER, 13)
		await wait_for_command_prompt()
		var said := game.state.messages.entries.map(func(e: Dictionary) -> String: return str(e.text).to_lower())
		expect(said.any(func(t: String) -> bool: return t.contains("add to the writing")), "Enter added to the engraving")
		expect(not said.any(func(t: String) -> bool: return t.contains("wipe out")), "and wiped nothing out")
	# Back on the keyboard: the bar shows the keys again.
	await press(KEY_SHIFT, 0, true)
	expect(game.hud.action_bar.keycaps.inventory.visible and game.hud.action_bar.keycaps.inventory.text == "i", "a key press brings the keyboard hints back (%s)" % game.hud.action_bar._buttons["inventory"].text)


var _cursor_before_a := 0


func _button(index: JoyButton) -> void:
	for pressed in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = index
		event.pressed = pressed
		Input.parse_input_event(event)
		await get_tree().process_frame


func _stick(value: Vector2) -> void:
	for axis in [[JOY_AXIS_LEFT_X, value.x], [JOY_AXIS_LEFT_Y, value.y]]:
		var event := InputEventJoypadMotion.new()
		event.axis = axis[0]
		event.axis_value = axis[1]
		Input.parse_input_event(event)
	await get_tree().process_frame
