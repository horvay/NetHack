extends Scenario
## NetHack displays question marks in damaged words. Caption that clue
## without reconstructing a letter or altering the message history.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.show_key_hints = false
	await start_fixture("Aster-Val-Hum-Fem-Law", "map/walled-room")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	mark()
	await click_cell(state.map.hero + Vector2i.RIGHT)
	await wait_for_command_prompt()
	mark()
	game.send_keys("E")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("lifecycle") == "opened" and "write with" in str(e.get("query", "")).to_lower(), "engraving tool")
	game.send_keys("-")
	await wait_for_named("shim_getlin")
	await get_tree().create_timer(0.24).timeout
	await type_text("Fl?at?ng")
	await press(KEY_ENTER)
	await wait_for_command_prompt()
	mark()
	await type_text(":")
	await wait_for_command_prompt()
	await get_tree().create_timer(0.42).timeout
	var position := state.map.hero
	var read := state.messages.entries.filter(func(e: Dictionary) -> bool: return e.text.begins_with("You read: "))
	await screenshot("inscription")
	expect(not MessageLog.partly_legible("Should we go? Yes?"), "ordinary questions stay intact")
	if not expect(not read.is_empty(), "read the engraving in the dust"):
		return
	var actual := str(read.back().text).trim_prefix("You read: ")
	expect(read.back().get("caption", "") == "Partly legible · " + actual, "the hint leaves the original text intact")
	mark()
	await click_cell(position + Vector2i.DOWN)
	await wait_for_command_prompt()
	mark()
	await click_cell(position)
	await wait_for_command_prompt()
	await settle_camera()
	var words := str(state.map.cell(position).get("engravingText", ""))
	note("read %s, remembered “%s” on return" % [actual, words])
	for child in game.hud.action_bar._context_box.get_children():
		if child.get_meta("action_id") == "read-here":
			expect("Reread" in child.text and words != "" and words in child.tooltip_text, "the action previews exactly what the hero remembers")
			mark()
			await click_control(child)
			await wait_for_command_prompt()
			await get_tree().create_timer(0.35).timeout
			await screenshot("reread")
			return
	fail("missing action for the known inscription")
