extends Scenario
## The last tile a controller player saw was southeast, but its corridor
## ran east. A step straight east bumped into rock.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Vale-Val-Hum-Fem-Law", "map/dark-elbow")
	await press_pad(JOY_BUTTON_B)
	await settle_camera()
	var state := game.state
	var ways := state.wayfinding
	var start := state.map.hero
	var goal := start + Vector2i.ONE
	var bend := game.hud.action_bar._context_box.get_children().filter(func(b: Button) -> bool: return b.get_meta("action_id", "") == "bend")
	note("Starting at %s with %s and %s" % [start, ways.passages, ways.bend_path(start)])
	await screenshot("elbow")
	if not expect(ways.passages.get(goal) == Vector2i.RIGHT and ways.bend_path(start) == [goal], "only one diagonal step is known"):
		return
	expect(ways.passage_direction(goal).is_equal_approx(Vector2.ONE.normalized()), "both maps show southeast, never east through rock")
	if not expect(bend.size() == 1 and bend[0].text.ends_with("↘") and bend[0].get_node("Shortcut").text == "Left stick", "the button shows the actual direction"):
		return
	var turn := state.status.turn()
	mark()
	await click_control(bend[0])
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == goal and state.status.turn() == turn + 1, "one step reaches the marker and stops")
	await screenshot("around-corner")
	# The original Travel cursor can go anywhere. Only known squares
	# get route dots. Travel beyond them may stop with no game message.
	mark()
	await type_text("_")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("getposPurpose") == "travel", "the travel cursor")
	var mini := game.hud.minimap
	await press_pad(JOY_BUTTON_DPAD_RIGHT, 0.25)
	note("initial travel %s at %s with %s" % [state.cursor, state.map.hero, mini._preview])
	await screenshot("travel-step")
	expect(mini._preview == [goal + Vector2i.RIGHT] and game.world._route_target == state.cursor, "the Travel cursor shows a reachable step")
	for i in 3:
		await press_pad(JOY_BUTTON_DPAD_DOWN)
	await get_tree().create_timer(0.24).timeout
	await screenshot("travel-dark")
	expect(mini._preview.is_empty() and mini._title.text == "Unexplored" and game.world._route_target == Wayfinding.NONE, "no route dots through darkness")
	var target := state.cursor
	mark()
	await press_pad(JOY_BUTTON_A)
	await wait_for_command_prompt()
	await settle_camera()
	var notice := game.hud.feed._notice
	note("After travel to %s at %s with %s, %s" % [target, state.map.hero, notice.text if is_instance_valid(notice) else "no notice", state.messages.recent(2)])
	expect(state.map.hero != target and is_instance_valid(notice) and notice.text.begins_with("Travel stopped"), "a short stop has a receipt")
	await screenshot("travel-end")
