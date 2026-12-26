extends Scenario
## On a sealed floor a new player may not move at all. Give them
## longer to look around. The picture must cost no turns or searches.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Aster-Val-Hum-Fem-Law", "map/hidden-exit")
	var state := game.state
	var tip := game.hud.exploration_tip
	await click_control(game.dialogs.active.footer.get_child(-1))
	await get_tree().create_timer(ExplorationTip.PAUSE_SECONDS + 0.4).timeout
	expect(not tip.visible and not state.wayfinding.stalled, "time to look around first")
	await screenshot("first-look")
	await get_tree().create_timer(ExplorationTip.ARRIVAL_SECONDS - ExplorationTip.PAUSE_SECONDS + 0.6).timeout
	await screenshot("sealed-room")
	expect(tip.visible and tip._active == "secrets" and not game.dialogs.owns_input(), "a sealed starting room gets the picture even before the first step")
	expect(state.status.turn() == 1 and not state.wayfinding.walked_on_floor and state.wayfinding.searched.is_empty(), "no action taken for the player")
	var rail := game.hud.action_bar._context_box
	if not expect(rail.get_child_count() == 1 and rail.get_child(0).text == "Walk to wall", "a single suggested action"):
		return
	var dest := state.wayfinding.next_wall()
	mark()
	await click_control(rail.get_child(0))
	await wait_for_command_prompt()
	await settle_camera()
	expect(state.map.hero == dest and state.wayfinding.searched.is_empty(), "the walk doesn't spend a search")
	await screenshot("beside-wall")
	var turn := state.status.turn()
	var world := game.world
	var original := world.camera.zoom.x
	get_window().size = Vector2i(1920, 1080)
	await get_tree().create_timer(0.65).timeout
	await settle_camera()
	expect(world._auto_zoom and world.camera.zoom.x > original, "the room fills more space on a large display")
	await screenshot("larger-window")
	var full := world.camera.zoom.x
	await click_control(game.hud.minimap.closer)
	await get_tree().create_timer(0.5).timeout
	expect(not world._auto_zoom and world.camera.zoom.x > full, "the map buttons take over from automatic framing")
	var manual := world._zoom_index
	get_window().size = Vector2i(1280, 720)
	await get_tree().create_timer(0.65).timeout
	await settle_camera()
	expect(world._zoom_index == manual and state.status.turn() == turn, "a resize respects the player's chosen tile size and costs no turns")
	await screenshot("manual-zoom")
