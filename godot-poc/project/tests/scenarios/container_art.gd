extends Scenario
## Follow the shape of each container from the floor to the item card,
## action bar and contents panel. A change of art must not identify bags.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	app.settings.show_key_hints = false
	await start_fixture("Miri-Val-Dwa-Fem-Law", "container/storeroom")
	if failures.size():
		return
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var start := state.map.hero
	var resolver := TileResolver.shared()
	var pack_icon := resolver.texture("inventory-action-icon")
	expect(pack_icon != null and game.hud.action_bar._buttons.inventory.icon == pack_icon, "Inventory uses the backpack")
	expect(pack_icon != resolver.texture("sack"), "a carried sack has a different silhouette from Inventory")
	var positions := {
		"chest": start + Vector2i(-2, -1),
		"large-box": start + Vector2i(0, -1),
		"ice-box": start + Vector2i(2, -1),
	}
	await screenshot("storeroom")
	var turn := state.status.turn()
	for id: String in positions:
		var pos: Vector2i = positions[id]
		var cell := state.map.cell(pos)
		var art := resolver.asset_for_cell(cell)
		expect(id == art and TerrainLayer.object_style(cell) == "plain", "the public glyph shows " + id)
		await hover_cell(pos)
		await get_tree().create_timer(0.52).timeout
		var card := game.hud.inspector
		var banner := game.hud.level_banner
		expect(card._icon.texture == resolver.texture(id), "the card shows " + id)
		var detail := "Contents unknown" if id == "ice-box" else "1 item inside"
		expect(card.lines.get_child_count() > 0 and card.lines.get_child(0).text == detail, "the card shows " + detail)
		var noun: String = {"chest": "chest", "large-box": "box", "ice-box": "ice box"}[id]
		expect(card._intent.text.begins_with("Walk to " + noun), "the walk action names the same " + noun)
		expect(card.visible and card.size.is_equal_approx(card.get_combined_minimum_size()) and card.size.y < 215, "the first box name fits its card")
		expect(not banner.visible or banner.modulate.a == 0 or not card.get_global_rect().intersects(banner.get_global_rect()), "the level banner leaves the name clear")
		for other: Vector2i in positions.values():
			var center := game.world.screen_of_cell(other)
			var tile := Rect2(center, Vector2.ZERO).grow(WorldView.TILE * game.world.camera.zoom.x * 0.5)
			expect(not card.get_global_rect().intersects(tile), "comparing containers leaves every lid in view")
		await screenshot(id)
	expect(state.status.turn() == turn, "looking is free")
	for id: String in ["chest", "large-box"]:
		if not await _walk_to(positions[id]):
			return
		var open := _action("loot")
		var pickup := _action("pickup")
		var noun := "chest" if id == "chest" else "box"
		if not expect(open and pickup and open.text.begins_with("Open " + noun) and pickup.text.begins_with("Pick up " + noun), "the two actions name the " + noun):
			return
		expect(absi(open.get_index() - pickup.get_index()) == 1, "the two actions sit together")
		expect(pickup.icon == resolver.texture("pickup-action-icon"), "only Open uses the box picture")
		await screenshot("on-" + id)
		if not expect(open != null and open.icon == resolver.texture(id), "the open action matches " + id):
			return
		var view := await _open_box(open)
		if view == null:
			return
		var item := "apple" if id == "large-box" else "dagger"
		expect(view.contents.size() == 1 and item in ItemText.display_name(view.contents[0]), "contents of " + id)
		expect(view.find_children("*", "TextureRect", true, false).any(func(node: TextureRect) -> bool:
			return node.texture == resolver.texture(id)), "the panel keeps the " + id + " icon")
		await screenshot("inside-" + id)
		if id == "chest":
			await _transfer(view, view._left.get_child(0), 0)
			_expect_receipt("a dagger")
		await press(KEY_ESCAPE)
		await get_tree().create_timer(0.42).timeout
	var chest := state.map.cell(positions.chest)
	note("box after emptying " + str(chest.get("displayName")))
	expect(TerrainLayer.box_mark(chest) == "empty", "an emptied chest looks different on returning")
	expect(TerrainLayer.box_mark(state.map.cell(positions["ice-box"])).is_empty(), "an unchecked ice box has no mark")
	var named := chest.duplicate()
	named.displayName = "a chest named empty locked chest"
	expect(TerrainLayer.box_mark(named).is_empty(), "nicknames say nothing about contents or locks")
	await hover_cell(positions.chest)
	var details := game.hud.inspector.lines
	expect(details.get_child_count() > 0 and details.get_child(0).text == "Empty", "the check and card agree")
	await screenshot("looted")
	await _restock(positions.chest, start)
	if failures.size() or not await _walk_to(positions["ice-box"]):
		return
	var open_ice := _action("loot")
	if not expect(open_ice != null and open_ice.text.begins_with("Open ice box"), "the ice box is distinct from the crate"):
		return
	var ice := await _open_box(open_ice)
	if ice == null or not expect(ice.contents.is_empty(), "we now know the ice box is empty"):
		return
	await screenshot("ice-contents")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.42).timeout
	if not await _walk_to(start + Vector2i(3, 1)):
		return
	var take := _action("pickup")
	if not expect(take != null, "the key can be picked up"):
		return
	var pickup_point := take.get_global_rect().get_center()
	mark()
	await click_control(take)
	await wait_for_command_prompt()
	var pickup_turn := state.status.turn()
	await click_at(pickup_point)
	await get_tree().create_timer(0.32).timeout
	expect(state.status.turn() == pickup_turn and state.map.hero == start + Vector2i(3, 1), "a second pickup click cannot start a walk")
	_expect_receipt("a key")
	await hover_cell(positions["ice-box"])
	var checked := state.map.cell(positions["ice-box"])
	note("checked ice box " + str(checked.get("displayName")))
	expect(TerrainLayer.box_mark(checked) == "empty", "an inspected empty ice box shows a check too")
	await screenshot("key")
	await _identify_bag()
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.35).timeout
	if not await _walk_to(start + Vector2i(-3, 1)):
		return
	var offer := game.feedback._callout
	if not expect(is_instance_valid(offer) and offer.is_visible_in_tree(), "travel offers the coins"):
		return
	for pos: Vector2i in positions.values():
		var tile := Rect2(game.world.screen_of_cell(pos), Vector2.ZERO).grow(WorldView.TILE * game.world.camera.zoom.x / 2.0)
		expect(not offer.get_global_rect().intersects(tile), "the gold button leaves the container visible")
	await screenshot("gold-beside-chest")


func _walk_to(at: Vector2i) -> bool:
	mark()
	await click_cell(at)
	await wait_for_command_prompt()
	await settle_camera()
	return expect(game.state.map.hero == at, "walked to " + str(at))


func _open_box(open: Button) -> ContainerScreen:
	if not expect(open != null, "can open the container"):
		return null
	await click_control(open)
	for frame in 90:
		if game.dialogs.active is ContainerScreen:
			break
		await get_tree().process_frame
	var view := game.dialogs.active as ContainerScreen
	expect(view != null, "the contents panel opened")
	await get_tree().create_timer(0.35).timeout
	return view


func _transfer(view: ContainerScreen, row: ItemRow, count: int) -> void:
	await click_control(row, true)
	for frame in 120:
		if not view._busy and view.contents.size() == count:
			return
		await get_tree().process_frame
	expect(false, "the dagger moved between the chest and the pack")


func _expect_receipt(item: String) -> void:
	var found := game.state.messages.entries.any(func(entry: Dictionary) -> bool:
		return entry.text.ends_with(" - " + item + ".") and entry.get("caption") == "Picked up " + item + ".")
	expect(found, "the feed names the action and history keeps the raw line for " + item)


func _restock(at: Vector2i, start: Vector2i) -> void:
	if not await _walk_to(at):
		return
	var view := await _open_box(_action("loot"))
	if view == null or not expect(view.contents.is_empty(), "the check means the box is empty"):
		return
	var dagger: ItemRow
	for row in view._right.get_children():
		if row is ItemRow and "dagger" in row._name.text.to_lower():
			dagger = row
	if not expect(dagger != null, "the dagger can be put back"):
		return
	await _transfer(view, dagger, 1)
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.42).timeout
	if not await _walk_to(start):
		return
	await hover_cell(at)
	var chest := game.state.map.cell(at)
	expect("containing 1 item" in chest.displayName and TerrainLayer.box_mark(chest).is_empty(), "the empty check disappears after putting an item back")
	await screenshot("refilled")


func _identify_bag() -> void:
	var state := game.state
	var resolver := TileResolver.shared()
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.35).timeout
	var bags := state.inventory.filter(func(item: Dictionary) -> bool: return item.get("semanticAppearance") == "bag")
	await screenshot("pack")
	# The fixture's second plain bag is the bag of holding. The player
	# must first use a real scroll to distinguish it from the sack.
	if not expect(bags.size() == 2, "two unrecognized bags"):
		return
	var original := ItemText.icon(bags[0], state)
	expect(original != null and original == ItemText.icon(bags[1], state), "both bags share the same public appearance")
	expect(original not in [resolver.texture("bag-of-holding"), resolver.texture("bag-of-tricks")], "no magic is implied")
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "the inventory is open"):
		return
	var marked := pack._slots.filter(func(slot: InventorySlot) -> bool: return slot.pinned and slot.item.get("semanticAppearance") == "bag")
	expect(marked.size() == 1 and marked[0].item.objectId == bags[0].objectId, "the pin distinguishes the first bag without identifying either one")
	var target := int(bags[1].objectId)
	for slot in pack._slots:
		if slot.item.get("publicClass") == "scroll":
			await click_control(slot)
			break
	var read := pack._detail.find_child("Action_read", true, false) as Button
	if not expect(read != null, "read the scroll from its card"):
		return
	var turn := state.status.turn()
	mark()
	await click_control(read)
	for frame in 90:
		if game.dialogs.active is ItemPickScreen or (game.dialogs.active == null and state.status.turn() > turn and state.is_waiting_for_command()):
			break
		await get_tree().process_frame
	var picker := game.dialogs.active as ItemPickScreen
	if picker != null:
		await get_tree().create_timer(0.38).timeout
		for slot in picker.slots:
			if int(slot.item.get("objectId", -1)) == target or slot.item.get("selector", -1) == bags[1].selector:
				await click_control(slot)
				break
		if not expect(not picker._confirm_button.disabled, "choose the second bag"):
			return
		await click_control(picker._confirm_button)
	await get_tree().create_timer(0.85).timeout
	for _step in 4:
		if state.is_waiting_for_command() and game.dialogs.active == null:
			break
		await press(KEY_ESCAPE)
		await get_tree().create_timer(0.25).timeout
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.38).timeout
	pack = game.dialogs.active as InventoryScreen
	if not expect(pack != null, "can return to the pack after reading"):
		return
	var found := false
	var tricks := false
	for slot in pack._slots:
		if slot.item.get("semanticName") == "bag of tricks":
			tricks = ItemText.icon(slot.item, state) == resolver.texture("bag-of-tricks")
		if int(slot.item.get("objectId", -1)) == target:
			found = slot.item.get("semanticName") == "bag of holding" and ItemText.icon(slot.item, state) == resolver.texture("bag-of-holding")
			await click_control(slot)
	expect(found, "identification reveals the bag of holding icon")
	expect(tricks, "the bag of tricks keeps its own icon")
	await screenshot("identified")


func _action(id: String) -> Button:
	for action in game.hud.action_bar._context_box.get_children():
		if action.get_meta("action_id", "") == id:
			return action
	return null
