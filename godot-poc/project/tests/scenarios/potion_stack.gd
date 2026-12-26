extends Scenario
## Two bottles of the same unidentified potion share the same public
## artwork as a single one. Only drinking it reveals what it does.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_fixture("Brunhild-Val-Hum-Fem-Law", "object/potion-stack")
	await press(KEY_ESCAPE)
	await settle_camera()
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.35).timeout
	# Descriptions from objects.h, on the public side of the shuffle.
	var resolver := TileResolver.shared()
	for colour in ["ruby", "pink", "orange", "yellow", "emerald", "dark green", "cyan", "sky blue",
			"brilliant blue", "magenta", "purple-red", "puce", "milky", "swirly", "bubbly", "smoky",
			"cloudy", "effervescent", "black", "golden", "brown", "fizzy", "dark", "white", "murky", "clear"]:
		var cell := {"char": "!", "semanticKind": "object", "semanticKnown": false, "semanticAppearance": colour + " potion"}
		var one := resolver.asset_for_cell(cell)
		cell.semanticAppearance += "s"
		var pair := resolver.asset_for_cell(cell)
		expect(one != "" and one == pair and not "class-icon" in pair, "%s bottle and pair have matching art (%s / %s)" % [colour, one, pair])
	var pack := game.dialogs.active as InventoryScreen
	var slot: InventorySlot
	for tile in pack._slots:
		if int(tile.item.get("quantity", 1)) == 2:
			slot = tile
	if not expect(slot != null and slot.item.get("semanticKnown") == false, "two unknown potions in one stack"):
		return
	var id := int(slot.item.objectId)
	var appearance := str(slot.item.semanticAppearance)
	var texture := ItemText.icon(slot.item, game.state)
	note("stack: %s / %s / %s" % [ItemText.display_name(slot.item), appearance, texture.resource_path])
	expect(not texture.resource_path.contains("class-icon"), "the stack has art for its appearance")
	await click_control(slot)
	await get_tree().create_timer(0.35).timeout
	var curse := pack._detail.find_child("Beatitude", true, false) as Label
	if not expect(curse != null and curse.text == "Cursed" and "drink" in curse.tooltip_text and not "heal" in curse.tooltip_text, "the known curse never reveals the potion"):
		return
	var effect := pack._detail.find_child("Unidentified", true, false) as Label
	expect(effect != null and effect.text.contains("unknown") and effect.tooltip_text.contains("scroll of identify"), "a blessing or curse is independent of a known effect")
	expect(pack._detail.find_child("ShowIdentify", true, false) == null, "no known scroll in this pack")
	await screenshot("two-unknown")
	var drink := pack._detail.find_child("Action_quaff", true, false) as Button
	if not expect(drink != null and not drink.has_theme_color_override("font_color"), "Drink is available without being highlighted"):
		return
	mark()
	await click_control(drink)
	await wait_for_command_prompt(3)
	await get_tree().create_timer(0.35).timeout
	var remaining := game.state.inventory.filter(func(item: Dictionary) -> bool: return int(item.objectId) == id)
	if not expect(remaining.size() == 1, "the other bottle stays in the pack"):
		return
	var item: Dictionary = remaining[0]
	note("remaining: %s / %s / %s / %s" % [ItemText.display_name(item), item.get("semanticAppearance"), item.get("semanticName"), item.get("semanticKnown")])
	expect(int(item.quantity) == 1 and item.semanticKnown and "healing" in ItemText.display_name(item), "NetHack has identified the remaining potion")
	var notice := game.hud.feed._notice
	expect(is_instance_valid(notice) and notice.text == ItemText.sentence(appearance.left(-1)) + " → Healing", "the new bottle design makes sense")
	await screenshot("discovered")
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.35).timeout
	pack = game.dialogs.active as InventoryScreen
	for tile in pack._slots:
		if int(tile.item.objectId) == id:
			await click_control(tile)
	await get_tree().create_timer(0.35).timeout
	curse = pack._detail.find_child("Beatitude", true, false) as Label
	if not expect(curse != null and curse.text == "Cursed  ·  Heals less" and curse.tooltip_text.is_empty(), "the known potion explains the curse beside the name"):
		return
	expect(pack._detail.find_child("Unidentified", true, false) == null, "the effect is known after identification")
	await screenshot("one-known")
	var hover := InputEventMouseMotion.new()
	hover.position = _window_point(curse.get_global_rect().get_center())
	hover.global_position = hover.position
	Input.parse_input_event(hover)
	await get_tree().create_timer(0.8).timeout
	expect(curse.is_visible_in_tree() and pack._detail.find_child("Pin", true, false).is_visible_in_tree(), "the short effect stays visible without a tooltip covering the actions")
