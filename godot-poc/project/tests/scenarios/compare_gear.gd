extends Scenario
## A player found a spear, but had no basis for choosing it over a sword.
## Only known gear may show the type's intrinsic ratings.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.show_key_hints = false
	app.apply_ui_scale()
	await start_fixture("Liv-Val-Hum-Fem-Law", "equipment/gear-values")
	await press(KEY_ESCAPE)
	await settle_camera()
	var turn := game.state.status.turn()
	await type_text("i")
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "open the pack"):
		return
	await _select(pack, "orcish spear")
	await screenshot("spear")
	expect(GearComparison.ratings(pack.selected) == [Vector2i(1, 5), Vector2i(1, 8)], "base damage of the spear")
	expect(GearComparison.ratings(pack._equipped_rival(pack.selected)) == [Vector2i(1, 8), Vector2i(1, 12)], "the sword's base values exclude its +1")
	expect(pack._detail.has_node("Comparison"), "side-by-side damage")
	await _select(pack, "two-handed sword")
	expect(GearComparison.ratings(pack.selected) == [Vector2i(1, 12), Vector2i(3, 18)], "the additional two dice against large opponents count")
	await screenshot("extra-dice")
	await _select(pack, "leather armor")
	expect(GearComparison.ratings(pack.selected) == [2, 4] and GearComparison.ratings(pack._equipped_rival(pack.selected)) == [6, 6], "known enchantment adds protection")
	await screenshot("protection")
	await _select(pack, "boots")
	expect(not pack.selected.semanticKnown and not pack._detail.has_node("Comparison"), "no statistics for unidentified armor")
	await screenshot("unknown")
	await click_control(pack.gear.buttons["armor.cloak"])
	await _settle()
	var defense := pack._detail.find_child("Protection", true, false) as Label
	expect(defense != null and defense.text == "0 protection", "a known orcish cloak explains its lack of AC improvement right on the slot")
	await screenshot("worn-cloak")
	await _select(pack, "newt corpse")
	mark()
	await click_control(pack._detail.find_child("Lore", true, false))
	await get_tree().create_timer(0.75).timeout
	await screenshot("newt-entry")
	var reader := game.dialogs.active as TextWindowDialog
	if not expect(reader != null and "newt" in reader.title_label.text.to_lower(), "lookup shows the native species entry"):
		note(str(game.state.request).left(150))
		return
	await click_control(reader.footer.get_child(-1))
	await _settle()
	expect(game.dialogs.active == pack and "corpse" in ItemText.display_name(pack.selected) and game.state.status.turn() == turn, "return to the same newt without spending a turn")


func _select(pack: InventoryScreen, text: String) -> void:
	for tile in pack._slots:
		if text in ItemText.display_name(tile.item):
			pack._pack.ensure_control_visible(tile)
			await get_tree().process_frame
			await click_control(tile)
			await _settle()
			if text not in ItemText.display_name(pack.selected):
				fail("could not select " + text)
			return
	fail("missing " + text)


func _settle() -> void:
	await get_tree().create_timer(0.3).timeout
