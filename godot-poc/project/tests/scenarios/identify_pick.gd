extends Scenario
## Reading a scroll of identify (fixture: unidentified potions, a ring, a
## wand, gems): "What would you like to identify first?" is a pick-any item
## grid (ItemPickScreen). Choose one at a time by mouse. Esc on the
## second scroll's grid declines at once.


func _wait_pick() -> ItemPickScreen:
	var deadline := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < deadline and not game.dialogs.active is ItemPickScreen:
		await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout
	return game.dialogs.active as ItemPickScreen


func _back_to_prompt() -> void:
	# By state, not events: Esc only while something is open or asked.
	for i in 12:
		if game.state.is_waiting_for_command() and game.dialogs.active == null:
			return
		if game.dialogs.active != null or not game.state.is_waiting_for_command():
			await press(KEY_ESCAPE)
		await get_tree().create_timer(0.3).timeout
	expect(game.state.is_waiting_for_command() and game.dialogs.active == null, "back at the command prompt")


func run() -> void:
	await start_fixture("Brunhild-Val-Hum-Fem-Law", "object/identify-pack")
	await press(KEY_ESCAPE)
	var scroll: Array = game.state.inventory.filter(func(i: Dictionary) -> bool: return ItemText.display_name(i).contains("identify"))
	if not expect(not scroll.is_empty(), "the fixture carries a scroll of identify"):
		return
	var turn := game.state.status.turn()
	await click_control(game.hud.action_bar._buttons.inventory)
	await get_tree().create_timer(0.28).timeout
	var pack := game.dialogs.active as InventoryScreen
	if not expect(pack != null, "the player can inspect a bottle first"):
		return
	for tile in pack._slots:
		if tile.item.get("publicClass") == "potion":
			await click_control(tile)
			break
	await get_tree().create_timer(0.22).timeout
	var find := pack._detail.find_child("ShowIdentify", true, false) as Button
	if not expect(find != null and pack._detail.find_child("Unidentified", true, false) != null, "unknown effect and a link to a known scroll"):
		return
	expect(find.has_theme_color_override("font_color") and not pack._detail.find_child("Action_quaff", true, false).has_theme_color_override("font_color"), "highlight looking for the scroll instead of drinking the unknown potion")
	await screenshot("unknown-effect")
	await click_control(find)
	await get_tree().create_timer(0.26).timeout
	if not expect(pack.selected.objectId == scroll[0].objectId and game.state.status.turn() == turn and int(pack.selected.quantity) == 2, "the scroll is selected without reading it"):
		return
	await screenshot("found-scroll")
	mark()
	await click_control(pack._detail.find_child("Action_read", true, false))
	var pick := await _wait_pick()
	if pick == null:
		note("NetHack identified everything at once (no menu this seed): %s" % [game.state.messages.recent(4).map(func(m: Dictionary) -> String: return str(m.get("text", "")))])
		expect(game.state.messages.recent(8).any(func(m: Dictionary) -> bool: return str(m.get("text", "")).contains("potion of")), "the scroll identified the pack")
		return
	expect(pick.how == ItemPickScreen.PICK_ANY and pick.title_label.text.begins_with("What would you like to identify"), "identify is a pick-any grid (%s)" % pick.title_label.text)
	if not expect(pick.slots.size() >= 2 and pick._confirm_button.disabled, "Identify needs one explicit choice"):
		return
	expect(pick.slots.all(func(s: InventorySlot) -> bool: return s.checkable and not s.is_selected), "all choices start unchecked")
	await screenshot("choose")
	await click_control(pick.slots[0])
	await click_control(pick.slots[1])
	await get_tree().create_timer(0.2).timeout
	var before := ItemText.display_name(pick.slots[1].item)
	expect(pick.slots[1].is_selected and not pick.slots[0].is_selected and pick.picks.size() == 1, "clicking another item replaces the first choice")
	expect(pick._summary.text == before and not pick._confirm_button.disabled, "the actual choice is named by Identify")
	expect(pick._detail.text.strip_edges().is_empty(), "the checked item is named only once")
	var selected_letter := char(int(pick.slots[1].item.selector))
	await screenshot("identify-picked")
	await click_control(pick._confirm_button)
	await get_tree().create_timer(0.8).timeout
	var said := game.state.messages.recent(6).map(func(m: Dictionary) -> String: return str(m.get("text", "")))
	note("identified: %s (was %s)" % [said, before])
	expect(said.any(func(t: String) -> bool: return t.begins_with(selected_letter + " - ") and t.contains("potion of")), "Confirm identifies the picked potion (%s)" % [said])
	await _back_to_prompt()
	await screenshot("identified")

	# The second scroll: Esc on the grid declines, as tty (no "Choose an item;
	# use ESC to decline." nagging), back at the command prompt.
	mark()
	await type_text("r")
	await get_tree().create_timer(0.5).timeout
	await type_text(char(int(scroll[0].get("selector", 0))))
	var again := await _wait_pick()
	if again != null:
		await type_text(",")
		expect(again.picks.size() == again.slots.size() and again._summary.text.begins_with("First · "), "classic select-all previews the native first choice")
		await type_text("-")
		expect(again.picks.is_empty() and again._confirm_button.disabled, "classic clear resets Identify")
		await press(KEY_ESCAPE)
		await wait_for_command_prompt()
		await get_tree().create_timer(0.4).timeout
		var lines := game.state.messages.recent(4).map(func(m: Dictionary) -> String: return str(m.get("text", "")))
		expect(not lines.any(func(t: String) -> bool: return t.begins_with("Choose an item")) and not game.dialogs.active is ItemPickScreen, "Esc declines at once (%s)" % [lines])
	else:
		note("the second scroll identified everything at once")
