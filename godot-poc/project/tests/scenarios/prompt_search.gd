extends Scenario
## A long native item question keeps its real letters. Searching can be
## undone with the mouse or Esc, and pressing Down selects the first match.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Tala-Wiz-Hum-Fem-Neu", "1001")
	await press(KEY_ESCAPE)
	var turn := game.state.status.turn()
	mark()
	await type_text("d")
	await wait_for_event(func(e: Dictionary) -> bool: return str(e.get("query", "")).begins_with("What do you want to drop"), "the drop question")
	await get_tree().create_timer(0.4).timeout
	var picker := game.dialogs.active as QuestionDialog
	if not expect(picker != null and picker._search != null, "the long item prompt includes a search box"):
		await screenshot("unexpected-prompt")
		return
	var since := events.size()
	await screenshot("choose-item")
	await click_control(picker._search)
	await type_text("typo")
	await get_tree().create_timer(0.2).timeout
	var clear := picker.find_child("ClearSearch", true, false) as Button
	if not expect(clear and clear.is_visible_in_tree() and not picker._first_match, "one click can restore all the items"):
		await screenshot("no-clear")
		return
	await screenshot("no-match")
	await click_control(clear)
	await get_tree().create_timer(0.2).timeout
	expect(picker._search.text.is_empty() and picker._first_match and not clear.visible, "the list came back")
	await type_text("marker")
	await press(KEY_ESCAPE)
	expect(picker._search.text.is_empty() and not picker._search.has_focus(), "escape clears search without answering")
	await press(KEY_SLASH, 47)
	await type_text("marker")
	await press(KEY_DOWN)
	var row := get_viewport().gui_get_focus_owner() as ItemRow
	if not expect(row and "marker" in ItemText.display_name(row.item).to_lower(), "focus reached the marker"):
		await screenshot("unexpected-focus")
		return
	await screenshot("marker")
	expect(game.state.status.turn() == turn and events_named("bridge_prompt_answer", since).is_empty(), "only browsing so far")
	var id := int(row.item.objectId)
	mark()
	await press(KEY_ENTER)
	await wait_for_command_prompt(5)
	expect(game.state.status.turn() == turn + 1 and game.quick_items.find_item(id).is_empty(), "dropped just the marker")
	await screenshot("dropped")
