extends Scenario
## A gnomish Ranger can fire their starting bolts, empty the quiver,
## and drop both stacks. The hand-thrown choices must stay accessible.


func run() -> void:
	get_window().size = Vector2i(1366, 768)
	await start_game("Pip-Ran-Gno-Fem-Neu", "1001")
	await press(KEY_ESCAPE)
	await settle_camera()
	var state := game.state
	var launcher := ItemText.equipped(state, 0x100)
	note("initial " + str(state.inventory.map(func(i: Dictionary) -> String: return ItemText.display_name(i))))
	if ItemActions.launcher(launcher) != "crossbow":
		mark()
		await type_text("x")
		await wait_for_command_prompt()
		await _settle()
		launcher = ItemText.equipped(state, 0x100)
	if not expect(ItemActions.launcher(launcher) == "crossbow", "the crossbow is wielded"):
		return
	if ItemText.equipped(state, 0x200).is_empty():
		var bolts := state.inventory.filter(func(item: Dictionary) -> bool: return "bolt" in ItemText.display_name(item))
		if not expect(bolts.size() > 0, "starting ammunition"):
			return
		await _pick("Q", bolts[0])
	await _inspect("ready")
	mark()
	await type_text("Q")
	await _settle()
	await type_text("-")
	await wait_for_command_prompt()
	await _settle()
	if not expect(ItemText.equipped(state, 0x200).is_empty(), "empty the quiver"):
		return
	await _inspect("in-pack")
	await _chooser("choose-ammo")
	for i in range(4):
		var bolts := state.inventory.filter(func(item: Dictionary) -> bool: return "bolt" in ItemText.display_name(item))
		if bolts.is_empty():
			break
		await _pick("d", bolts[0])
	await _inspect("empty")
	await _chooser("out-of-bolts")
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.settings.show_key_hints = false
	app.apply_ui_scale()
	await _settle()
	await _inspect("larger-type")
	await _chooser("compact-no-bolts")
	mark()
	await type_text("x")
	await wait_for_command_prompt()
	await _settle()
	await _inspect("stowed")


func _pick(key: String, item: Dictionary) -> void:
	mark()
	await type_text(key)
	await _settle()
	await type_text(char(int(item.selector)))
	await wait_for_command_prompt()
	await _settle()


func _inspect(caption: String) -> void:
	await type_text("i")
	await _settle()
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "open pack"):
		return
	for tile in pack._slots:
		if ItemActions.launcher(tile.item) == "crossbow":
			await click_control(tile)
			await _settle()
			break
	expect(ItemActions.launcher(pack.selected) == "crossbow", "inspect a launcher")
	var toss := pack._detail.find_child("Action_throw", true, false) as Button
	expect(toss != null and toss.text.begins_with("Throw crossbow"), "the weapon itself would be thrown")
	if caption == "larger-type":
		var last := pack._detail.get_child(-1) as Control
		note("compact panel ends at %s, last row ends at %s" % [pack._detail_scroll.get_global_rect().end.y, last.get_global_rect().end.y])
		expect(pack._detail_scroll.get_global_rect().end.y >= last.get_global_rect().end.y, "all actions fit at large type")
	var supply := pack._detail.get_node_or_null("Ammunition/Supply") as Label
	if expect(supply != null, "the launcher shows a supply line"):
		expect(get_viewport().get_visible_rect().encloses(supply.get_global_rect()), "the ammunition counts fit")
		match caption:
			"ready":
				expect("Bolts" in supply.text and "51 ready" in supply.text and "32 spare" in supply.text, "separate ready and reserve stacks")
			"in-pack":
				expect("Bolts" in supply.text and "83 in pack" in supply.text, "empty quiver with bolts in pack")
			_:
				expect(supply.text == "No bolts in pack", "no ammunition after dropping the bolts")
				for button in pack.floor_strip.items.get_children():
					var art := button.get_child(0) as TextureRect
					var count := button.get_child(-1) as Label
					expect(count != null and art != null and not art.get_global_rect().intersects(count.get_global_rect()), "stack counts clear both bolt icons")
	await screenshot(caption)
	await press(KEY_ESCAPE)
	await _settle()


func _chooser(caption: String) -> void:
	var turn := game.state.status.turn()
	mark()
	await type_text("f")
	await _settle()
	var picker := game.dialogs.active as QuestionDialog
	await screenshot(caption)
	if not expect(picker != null and picker.item_mode, "select a missile"):
		return
	var methods := picker.find_children("Method", "Label", true, false).map(func(b: Label) -> String: return b.text)
	expect("Throw" in methods and ("Shoot" in methods) == (caption == "choose-ammo"), "shot and thrown options are distinct")
	var supply := picker.body.get_node_or_null("Ammunition/Supply") as Label
	expect(supply != null and "Crossbow" in supply.text and "bolts" in supply.text.to_lower(), "the prompt names the weapon and projectile")
	expect(get_viewport().get_visible_rect().grow(1).encloses(picker.card.get_global_rect()), "the prompt fits")
	await press(KEY_ESCAPE)
	await wait_for_command_prompt()
	await _settle()
	expect(turn == game.state.status.turn() and ItemText.equipped(game.state, 0x200).is_empty(), "cancel changes no equipment or turns")


func _settle() -> void:
	await get_tree().create_timer(0.35).timeout
