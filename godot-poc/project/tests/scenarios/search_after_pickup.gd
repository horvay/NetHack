extends Scenario
## The counted search must stay where the player aimed it as a floor
## item disappears and the action row gets shorter.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Indy-Arc-Dwa-Mal-Law", "map/wall-loot")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var at := state.map.hero + Vector2i.LEFT * 4
	mark()
	await click_cell(at)
	await wait_for_command_prompt()
	await settle_camera()
	await get_tree().create_timer(3.2).timeout
	await screenshot("before")
	var search := _button("search-many")
	var take := _button("pickup")
	if not expect(search != null and take != null and state.map.hero == at, "both search and pickup are available"):
		return
	var place := search.get_global_rect().get_center()
	mark()
	await click_control(take)
	await wait_for_command_prompt()
	await settle_camera()
	await screenshot("after")
	search = _button("search-many")
	if not expect(search != null and search.get_global_rect().get_center().is_equal_approx(place) and _button("pickup") == null, "the search stays put when the potion is picked up"):
		return
	var turn := state.status.turn()
	mark()
	await click_at(place)
	await wait_for_command_prompt()
	await screenshot("counted")
	expect(state.map.hero == at and state.status.turn() == turn + 10, "the original point still searches ten times")


func _button(id: String) -> Button:
	for b in game.hud.action_bar._context_box.get_children():
		if b.get_meta("action_id", "") == id:
			return b
	return null
