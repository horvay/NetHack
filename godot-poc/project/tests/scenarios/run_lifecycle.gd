extends Scenario
## The whole life of a run through the real UI: title screen, character
## creation (pick a Wizard by clicking), play, save and exit with S, the
## "your hero rests" screen, Continue from the title, then quit through
## #quit — NetHack's closing questions are answered by the chronicle and
## the end screen shows the disclosed possessions and conduct.

const NAME := "GodotLifeTest"


func run() -> void:
	_remove_old_save()
	app.show_title()
	await screenshot("title")
	await click_control(app.title.menu.get_child(0))
	await get_tree().create_timer(0.32).timeout
	var creation := app.title as CharacterCreation
	if not expect(creation != null, "New adventure opens character creation"):
		return
	await click_control(creation._role_buttons.Wiz)
	await click_control(creation._choices.race.Elf)
	expect(creation.selection.align == "Cha", "the elven Wizard is chaotic")
	creation.name_field.text = NAME
	creation.selection.name = NAME
	creation.seed_field.text = "4242"
	creation._refresh()
	await screenshot("creation-wizard")
	mark()
	await click_control(creation.begin)
	game = app.game
	await wait_for_command_prompt()
	expect(game.state.character.get("role") == "Wiz", "began as a Wizard")
	await press(KEY_ESCAPE)
	for key in [KEY_RIGHT, KEY_DOWN]:
		await press(key)
		await wait_for_command_prompt()
	# Change the order on the HUD and verify the same objects return after S.
	var ids := game.quick_items.ids
	var source := -1
	for i in ids.size():
		if ids[i] != 0:
			source = i
			break
	if expect(source >= 0 and ids.has(0), "the Wizard has a shortcut and a free slot"):
		var bar := game.hud.action_bar.quick
		var id: int = ids[source]
		await drag_between(bar.buttons[source].get_global_rect().get_center(), bar.buttons.back().get_global_rect().get_center())
		expect(ids.back() == id and ids[source] == 0, "the shortcut was moved to F7")
	var before_save := ids.duplicate()
	await screenshot("playing")

	# Save and exit with the classic S key.
	await type_text("S")
	var really := await wait_for_event(func(e: Dictionary) -> bool: return str(e.get("query", "")).to_lower().contains("save"), "save confirmation")
	expect(not really.is_empty(), "NetHack asks to confirm saving")
	await screenshot("save-question")
	await _answer_question("Save and exit")
	var saved := await wait_for_game_end(20.0)
	expect(saved.get("reason") == "exit", "save ends the run cleanly")
	await screenshot("saved", 1.4)
	var end := app.get_node_or_null("EndScreen") as EndScreen
	expect(end != null and end.outcome == "saved", "end screen recognises a save, got %s" % (end.outcome if end else "none"))
	if not expect(end._camp != null and end._camp.visible and not end._scroll.visible, "the save opens on a picture of camp"):
		return
	var saved_turn := game.state.status.turn()
	var camp_labels := end._camp.find_children("*", "Label", true, false)
	expect(camp_labels.any(func(label: Label) -> bool: return label.text.ends_with("Turn %d" % saved_turn)), "the summary has the real save turn")
	expect(camp_labels.any(func(label: Label) -> bool: return label.text == game.state.level_name()), "the location is the one just saved")
	await click_control(end._tabs.get_child(1))
	expect(end._scroll.visible and not end._camp.visible and not end._content.text.is_empty(), "Full log is one click away")
	await screenshot("saved-log")
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await get_tree().create_timer(0.35).timeout
	await click_control(end._tabs.get_child(0))
	await screenshot("saved-compact")
	expect(end._camp.visible and not end._scroll.visible, "the summary can be reopened")
	expect(get_viewport().get_visible_rect().encloses(end._buttons.get_global_rect()), "the save actions fit at maximum interface scale")
	var saves := app.session.catalog().saves()
	expect(saves.any(func(s: Dictionary) -> bool: return s.name == NAME), "the save appears in the save catalog")
	await click_control(end._buttons.get_child(0))
	await get_tree().create_timer(0.35).timeout
	if not expect(app.title is TitleScreen, "Back to title from the saved summary"):
		return

	# Continue from the title screen. The largest UI still fits both the
	# picker and the end of the run.
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await get_tree().create_timer(0.4).timeout
	await screenshot("title-continue")
	var title := app.title as TitleScreen
	await press_pad(JOY_BUTTON_DPAD_DOWN)
	expect(title.menu.get_child(1).has_focus(), "Saved heroes follows Continue")
	await press_pad(JOY_BUTTON_A)
	await get_tree().create_timer(0.35).timeout
	var picker := title.root.get_child(-1) as SavePicker
	if not expect(picker != null, "Saved heroes opens the picker"):
		return
	await screenshot("saved-heroes")
	for button in picker.find_children("*", "Button", true, false):
		if button.text == "Delete":
			await click_control(button)
			break
	await get_tree().create_timer(0.36).timeout
	var confirm := title.root.get_child(-1) as ConfirmDialog
	if not expect(confirm != null and confirm.get_meta("safe_focus").has_focus(), "deletion asks first, with Cancel focused"):
		return
	await screenshot("delete-question")
	await click_control(confirm.get_meta("safe_focus"))
	await get_tree().create_timer(0.32).timeout
	expect(title.root.get_child(-1) == picker and app.session.catalog().saves().size() == saves.size(), "Cancel preserves the picker and save")
	await press_pad(JOY_BUTTON_B)
	await get_tree().create_timer(0.32).timeout
	expect(title.menu.get_child(1).has_focus(), "B restores focus to Saved heroes after cancelling deletion")
	mark()
	var save: Dictionary = saves.filter(func(s: Dictionary) -> bool: return s.name == NAME)[0]
	expect(save.character.get("role") == "Wiz", "save catalog reads the hero's role from the save: %s" % save.character)
	await click_control(app.title.menu.get_child(0))
	game = app.game
	await wait_for_command_prompt()
	expect(game.state.messages.entries.any(func(e: Dictionary) -> bool: return str(e.text).to_lower().contains("welcome back")), "NetHack welcomes the hero back")
	expect(game.quick_items.ids == before_save, "same shortcuts after Continue (%s and %s)" % [before_save, game.quick_items.ids])
	await screenshot("continued")

	# Quit; the chronicle answers the closing questions.
	await type_text("#")
	await wait_for_event(func(e: Dictionary) -> bool: return e.get("promptPurpose") == "prompt.extendedCommand" and e.get("lifecycle") == "opened", "extended command prompt")
	await type_text("quit")
	await press(KEY_ENTER)
	await wait_for_event(func(e: Dictionary) -> bool: return str(e.get("query", "")).contains("Really quit"), "quit confirmation")
	await screenshot("quit-question")
	await _answer_question("End run")
	var ended := await wait_for_game_end(30.0)
	expect(ended.get("reason") == "exit", "quit ends the run")
	await screenshot("quit-end", 1.6)
	end = app.get_node_or_null("EndScreen") as EndScreen
	expect(end != null and end.outcome == "quit", "end screen shows a quit")
	var view := get_viewport().get_visible_rect().grow(1)
	for box in [end._tabs, end._buttons]:
		for b in box.get_children():
			expect(view.encloses(b.get_global_rect()), "summary button %s fits at 150%%" % b.text)
	expect(end._scroll.size.y >= 112, "the chronicle has room to read (%s)" % end._scroll.size)
	var chronicle: Dictionary = game.state.chronicle
	expect(chronicle.has("possessions") and not (chronicle.possessions as Array).is_empty(), "possessions were disclosed: %s" % [chronicle.keys()])
	expect(chronicle.has("conduct"), "conduct was disclosed")
	expect(end._record.has("points"), "the final score comes from NetHack's xlogfile record (%s)" % [end._record])
	var tab_names: Array = end._tabs.get_children().map(func(b: Button) -> String: return b.text)
	expect(tab_names.has("Full log") and not tab_names.has("Last moments"), "a quit shows the full log but no last moments: %s" % [tab_names])
	for button in end._tabs.get_children():
		if button.text == "Full log":
			await click_control(button)
	await screenshot("quit-full-log", 0.4)
	app.settings.ui_scale = 1.0
	app.apply_ui_scale()
	get_window().size = Vector2i(1920, 1080)
	await screenshot("quit-wide", 0.6)


func _remove_old_save() -> void:
	for save in app.session.catalog().saves():
		if save.name == NAME:
			DirAccess.remove_absolute(save.path)


func _answer_question(action: String) -> void:
	var dialog := game.dialogs.active as QuestionDialog
	if not expect(dialog != null and dialog.default_choice == "n" and dialog._default_button.has_focus(), "Keep playing has focus"):
		return
	for button in dialog.find_children("*", "Button", true, false):
		if button.text.begins_with(action):
			await click_control(button)
			return
	fail("Missing action " + action)
