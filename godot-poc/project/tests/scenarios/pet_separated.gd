extends Scenario
## Leave while the kitten is across the room, then go back up. The
## notice reports the last sighting, never a pet's current hidden location.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Lark-Val-Hum-Fem-Law", "pet/downstairs")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var stairs := game.hud.action_bar._context_box.get_children().filter(func(button: Button) -> bool: return button.get_meta("action_id", "") == "stairs")
	if not expect(stairs.size() == 1, "can go downstairs"):
		return
	mark()
	await click_control(stairs[0])
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.depth == 2 and state.wayfinding.pets.is_empty(), "the kitten did not appear downstairs")
	await screenshot("last-floor")
	var notice := game.hud.feed._notice
	expect(is_instance_valid(notice) and notice.text == "Kitten last seen · Depth 1", "brief last sighting at the new stairs")
	mark()
	await press(KEY_COMMA, 60, true)
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.depth == 1 and not state.wayfinding.pets.is_empty(), "the kitten is back in view")
	notice = game.hud.feed._notice
	expect(not is_instance_valid(notice) or not notice.has_meta("pet"), "the pet note clears immediately on reunion")
	await screenshot("return")
