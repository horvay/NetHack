extends Scenario
## Browse known landmarks with all three input methods. Walking to a stair
## never descends and walking to a closed door stops on the near side.


func run() -> void:
	get_window().size = Vector2i(1600, 900)
	await start_fixture("Ada-Val-Hum-Fem-Law", "map/landmarks")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var down := start + Vector2i.RIGHT * 5
	var door := start + Vector2i.UP * 3
	var ways := state.wayfinding
	var bar := game.hud.action_bar
	var places := bar.landmarks
	var turn := state.status.turn()
	var since := events.size()
	expect(game.hud.feed._lines.any(func(line: Label) -> bool: return "welcome to NetHack!" in line.text), "the greeting is visible before the first walk")
	await click_control(bar._buttons.map)
	await screenshot("places")
	note("landmarks %s" % [places._places])
	if not expect(places.is_visible_in_tree() and places.walk.disabled and ways.has_descent() and ways.doors.size() == 2 and not ways.passages.is_empty(), "the map offers only observed landmarks"):
		return
	await click_control(places.buttons.door)
	expect(places.selected == door and places.destination == door + Vector2i.DOWN, "first door is approached from the room")
	await screenshot("first-door")
	await click_control(places.buttons.door)
	expect(places.selected == start + Vector2i(-2, 3), "a second click highlights the other door")
	await click_control(places.buttons.passage)
	expect(ways.passages.has(places.selected) and places.destination == places.selected, "the path stops at the known edge")
	await screenshot("passage")
	await click_control(places.back)
	expect(not game.world.is_overview() and places.selected == Wayfinding.NONE, "Back clears the preview")
	await press(KEY_TAB)
	await press(KEY_F9)
	await screenshot("down")
	expect(places.selected == down and places.walk.text.contains("5 steps"), "keyboard previews five steps to the down stair")
	expect(state.status.turn() == turn and events_named("bridge_map_click_accepted", since).is_empty() and commands_run(0, since).is_empty(), "browsing is free")
	mark()
	await press(KEY_F10)
	await wait_for_command_prompt()
	await settle_camera()
	if not expect(state.map.hero == down and state.map.depth == 1 and not game.world.is_overview(), "the walk ends at the stairs on the same floor"):
		return
	await screenshot("on-stairs")
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.minimap_size = "large"
	app.apply_ui_scale()
	await press_pad(JOY_BUTTON_BACK, 0.52)
	turn = state.status.turn()
	await press_pad(JOY_BUTTON_RIGHT_SHOULDER)
	expect(places.selected == down and places.walk.disabled and places.walk.text == "You’re here", "the current stair has no movement action")
	await press_pad(JOY_BUTTON_A)
	expect(state.map.hero == down and state.status.turn() == turn and game.world.is_overview(), "A on a disabled preview cannot descend")
	await screenshot("already-here")
	await press_pad(JOY_BUTTON_LEFT_SHOULDER)
	expect(places.selected == start + Vector2i.LEFT * 3 and not places.walk.disabled, "LB wraps to the up stairs")
	await screenshot("pad-return")
	expect(get_viewport().get_visible_rect().encloses(places.get_global_rect()) and not game.hud.feed.visible, "the map bar fits beside the log")
	await press_pad(JOY_BUTTON_DPAD_RIGHT)
	expect(game.world._hovered == start + Vector2i.LEFT * 2 and places.selected == Wayfinding.NONE, "free cursor starts at the last landmark")
	await press_pad(JOY_BUTTON_LEFT_SHOULDER)
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	await settle_camera()
	if not expect(state.map.hero == start + Vector2i.LEFT * 3 and state.map.depth == 1, "A walked to the up stair without leaving the dungeon"):
		return
	expect("Full map" in game.hud.minimap._title.text and not bar._buttons.map.visible, "the only compact map button names its action")
	await click_control(game.hud.minimap._title)
	await get_tree().create_timer(0.5).timeout
	await click_control(places.buttons.door)
	var stop := places.destination
	await screenshot("walk-to-door")
	mark()
	var press_at := places.walk.get_global_rect().get_center()
	await click_at(press_at)
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == stop and ways.doors.has(door), "the walk stopped in front of the closed door")
	turn = state.status.turn()
	await click_at(press_at)
	await get_tree().create_timer(0.2).timeout
	expect(state.status.turn() == turn and not game.dialogs.owns_input(), "the same click cannot use a new action under the cursor")
	expect(not game.hud.feed._lines.any(func(line: Label) -> bool: return "welcome to NetHack!" in line.text), "the greeting no longer overlaps the southern door")
	expect(state.messages.entries.any(func(entry: Dictionary) -> bool: return "welcome to NetHack!" in entry.text), "history still contains the greeting")
	await screenshot("beside-door")
