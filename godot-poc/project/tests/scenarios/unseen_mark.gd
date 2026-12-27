extends Scenario
## A remembered silhouette is not a live target. The inspected square
## should make clear that moving toward it can start an attack.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	await start_fixture("Aster-Val-Hum-Fem-Law", "monster/unseen")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var spot := state.map.hero + Vector2i.LEFT
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.3).timeout
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "the pack opens"):
		return
	mark()
	for slot in pack._slots:
		if "blindness" in ItemText.display_name(slot.item):
			await click_control(slot, true)
			break
	await wait_for_command_prompt()
	for i in 5:
		if state.map.cell(spot).get("semanticKind") == "invisible":
			break
		mark()
		await click_control(game.hud.action_bar._buttons.wait)
		await wait_for_command_prompt()
	await get_tree().create_timer(0.5).timeout
	var turn := state.status.turn()
	expect(game.world.terrain.unseen_marks.has(spot), "the public silhouette stays legible over the fog")
	await hover_cell(spot)
	await screenshot("silhouette")
	if not expect(state.map.blind and state.map.cell(spot).get("semanticKind") == "invisible", "an actual remembered creature mark"):
		return
	expect(state.wayfinding.path_to(spot).is_empty(), "no travel preview through a remembered creature")
	var inspector := game.hud.inspector
	expect(inspector.title.text == "Unseen creature" and inspector._intent.text == "Step or attack", "hover allows for an empty square")
	await click_cell(spot, MOUSE_BUTTON_RIGHT)
	var menu := game.dialogs.active as ContextMenu
	if not expect(menu != null, "the unseen mark has an action menu"):
		return
	await screenshot("last-position")
	var step: Button
	for b in menu._buttons:
		if b.get_meta("action") == "step":
			step = b
	if not expect(step != null and step.text.contains("Step or attack") and state.status.turn() == turn, "the possible attack is clear before acting"):
		return
	mark()
	await click_control(step)
	await wait_for_command_prompt()
	await screenshot("result")
	expect(state.status.turn() == turn + 1, "NetHack resolves one attempt")
