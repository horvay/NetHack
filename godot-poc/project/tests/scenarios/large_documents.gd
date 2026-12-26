extends Scenario
## Long documents have a readable, scrollable middle with reachable actions
## at the largest UI scale on the smallest supported screen.


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await get_tree().process_frame
	await start_game("Tala-Wiz-Hum-Fem-Neu", "1001")
	await press(KEY_ESCAPE)
	await get_tree().create_timer(0.3).timeout
	for item in [
		["attributes", "\u0018", CharacterSheet],
		["discoveries", "\\", CodexScreen],
		["skills", "#enhance\n", SkillsScreen],
		["conduct", "#conduct\n", RecordScreen],
		["overview", "\u000f", OverviewScreen],
		["options", "O", OptionsScreen],
		["name", "C", ChoiceScreen],
		["look", "/", ChoiceScreen],
		["guides", "?", ChoiceScreen],
	]:
		mark()
		var label: String = item[0]
		game.input_router.send_command(item[1])
		var limit := Time.get_ticks_msec() + 4000
		while Time.get_ticks_msec() < limit and not is_instance_of(game.dialogs.active, item[2]):
			await get_tree().process_frame
		await get_tree().create_timer(0.38).timeout
		var dialog := game.dialogs.active as ModalCard
		if expect(dialog != null and is_instance_of(dialog, item[2]), "%s opens (%s)" % [label, dialog]):
			var view := get_viewport().get_visible_rect().grow(1)
			var rect := dialog.card.get_global_rect()
			expect(view.encloses(rect), "%s fits (%s in %s)" % [label, rect, view])
			for button in dialog.footer.get_children():
				if button is Button and button.visible:
					expect(view.encloses(button.get_global_rect()), "%s footer button %s fits" % [label, button.text])
			if dialog is CodexScreen:
				_check_books(dialog)
			await screenshot(label, 0.15)
			if label == "guides":
				var last: Button = dialog.choices[-1].button
				last.grab_focus()
				await get_tree().create_timer(0.25).timeout
				expect(dialog.body.get_global_rect().grow(1).encloses(last.get_global_rect()), "Last guide scrolls into view")
				await screenshot("last-guide", 0.15)
		for i in 4:
			if game.state.is_waiting_for_command() and not game.dialogs.owns_input():
				break
			await press(KEY_ESCAPE)
			await get_tree().create_timer(0.24).timeout
		if not expect(game.state.is_waiting_for_command() and not game.dialogs.owns_input(), "Esc returns from %s" % label):
			break
	expect(game.state.status.turn() == 1, "Looking through documents is free")


func _check_books(codex: CodexScreen) -> void:
	for book in ["force bolt", "confuse monster", "magic missile", "sleep"]:
		var card := codex.find_child("Disc_spellbook_of_" + book.replace(" ", "_"), true, false)
		if not expect(card != null, "there is a discovery for " + book):
			continue
		var art := card.find_child("ItemArt", true, false) as TextureRect
		var file: String = book.replace(" ", "-") + ("" if book == "force bolt" else "-spellbook") + ".png"
		expect(art.texture.resource_path.ends_with("/" + file), "%s has its own spellbook art, got %s" % [book, art.texture.resource_path])
