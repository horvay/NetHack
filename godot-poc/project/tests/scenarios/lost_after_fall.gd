extends Scenario
## A fall can separate the hero from a companion without either end
## of the trip being a staircase. A last sighting is still useful.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_fixture("Liv-Val-Hum-Fem-Law", "pet/hole")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	expect(state.wayfinding.pets.size() == 1, "the kitten is in the room")
	await screenshot("before-jump")
	var jump: Button
	for button in game.hud.action_bar._context_box.get_children():
		if button.get_meta("action_id", "") == "descend-shaft":
			jump = button
	if not expect(jump != null, "jump offered"):
		return
	await click_control(jump)
	await get_tree().create_timer(0.35).timeout
	var guard := game.dialogs.blocking_modal() as ConfirmDialog
	if not expect(guard != null, "a separate decision to jump"):
		return
	mark()
	await click_control(guard.footer.get_child(-1))
	await wait_for_command_prompt()
	await settle_camera()
	await get_tree().create_timer(0.85).timeout
	await screenshot("landing")
	var notice := game.hud.feed._notice
	expect(state.map.depth > 1 and state.wayfinding.pets.is_empty(), "the kitten is out of sight")
	expect(is_instance_valid(notice) and notice.text == "Kitten last seen · Depth 1", "the last sighting survives the fall")
	expect("HP" in game.hud.feed._lines[-1].text, "the landing damage is also visible")
