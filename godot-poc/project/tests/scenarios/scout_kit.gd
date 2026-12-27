extends Scenario
## A known hazard, a ration and a creature share a small room.
## Fire one bolt across it and follow the same icon out of the pack.


func run() -> void:
	get_window().size = Vector2i(1920, 1080)
	app.settings.show_key_hints = false
	await start_fixture("Pip-Ran-Gno-Fem-Neu", "equipment/scout-kit")
	if failures.size():
		return
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var hero := state.map.hero
	var turn := state.status.turn()
	var tiles := TileResolver.shared()
	var objects := {
		Vector2i(-2, -1): "dart-trap",
		Vector2i.UP: "falling-rock-trap",
		Vector2i(2, -1): "squeaky-board",
		Vector2i(-3, 1): "shrieker",
		Vector2i(3, 1): "violet-fungus",
		Vector2i.DOWN: "cram-ration",
	}
	await screenshot("scout")
	for delta: Vector2i in objects:
		var point := hero + delta
		var id: String = objects[delta]
		var cell := state.map.cell(point)
		expect(state.map.is_visible(point) and tiles.asset_for_cell(cell) == id, "floor art for " + id)
		await hover_cell(point)
		await get_tree().create_timer(0.35).timeout
		var card := game.hud.inspector
		expect(card.visible and card._icon.texture == tiles.texture(id), "matching hover art for " + id)
		if delta.y < 0:
			expect(state.wayfinding.traps.has(point), "the minimap marks " + id)
			expect(card.lines.visible == (id == "squeaky-board"), "only the board needs a hazard caption")
		await screenshot(id, 0.1)
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.4).timeout
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "opened the pack"):
		return
	var bolt := tiles.texture("crossbow-bolt")
	# The bridge supplies the effect name for a known wand in the
	# inventory, and the full label can also appear on the map.
	var full := {"semanticKind": "object", "char": "/", "semanticKnown": true, "semanticName": "wand of magic missile"}
	expect(tiles.asset_for_cell(full) == "wand-of-magic-missile", "the full wand label has its own art")
	full.semanticKnown = false
	expect(tiles.asset_for_cell(full) == "wand-class-icon", "unknown wands stay anonymous")
	var seen := {}
	for slot in pack._slots:
		var icon := ItemText.icon(slot.item, state)
		for id in ["cram-ration", "magic-missile", "crossbow-bolt"]:
			if icon == tiles.texture(id):
				seen[id] = slot
	if not expect(seen.size() == 3, "found provisions, wand and ammunition in the pack, got %s" % str(seen.keys())):
		return
	await click_control(seen["magic-missile"])
	await screenshot("wand")
	await click_control(seen["crossbow-bolt"])
	await screenshot("bolts")
	var one := pack._detail.find_child("Action_fire-one", true, false) as Button
	if not expect(one != null and state.status.turn() == turn, "reviewing the room and quiver costs no turns"):
		return
	await click_control(one)
	await get_tree().create_timer(0.42).timeout
	if not expect(state.request.get("kind") == "direction", "aim a single bolt"):
		return
	mark()
	await click_cell(hero + Vector2i.RIGHT)
	var airborne := false
	var deadline := Time.get_ticks_msec() + 3500
	while not airborne and Time.get_ticks_msec() < deadline:
		for node in game.world._anim_nodes:
			if node is Sprite2D and node.texture == bolt:
				airborne = true
				expect(Vector2.LEFT.rotated(node.rotation).is_equal_approx(Vector2.RIGHT), "the steel tip leads the shot")
				break
		if not airborne:
			await get_tree().process_frame
	var landings := game.world.terrain.held_back.keys()
	if expect(airborne, "the projectile uses the quiver icon"):
		for cell: Vector2i in landings:
			expect(not game.hud.minimap._contacts.has(cell), "no loot dot for a bolt still in flight")
		await screenshot("one-bolt", 0.0)
	await wait_for_command_prompt()
	expect(ItemText.equipped(state, 0x200).get("quantity") == 11 and state.status.turn() == turn + 1, "one bolt in one turn")
	# A new command can be ready while the shot is still playing.
	# Check the first frame after landing, before another minimap tick.
	deadline = Time.get_ticks_msec() + 3500
	while not game.world.terrain.held_back.is_empty() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	expect(not landings.is_empty() and game.world.terrain.held_back.is_empty(), "the shot reaches an empty floor tile")
	for cell: Vector2i in landings:
		expect(game.hud.minimap._contacts.get(cell) == "item", "the dot appears when the bolt lands")
	await screenshot("eleven-left", 0.0)
