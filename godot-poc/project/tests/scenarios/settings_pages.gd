extends Scenario
## Real clicks through the whole card at minimum window size. A reset
## changes scale and audio, undo must restore everything while the game
## keeps waiting for exactly the same input.

var view: SettingsScreen


func run() -> void:
	get_window().size = Vector2i(1280, 720)
	app.settings.ui_scale = 1.5
	app.apply_ui_scale()
	await start_game("Reed-Val-Hum-Fem-Law", "1001")
	await press(KEY_ESCAPE)
	await _settle()
	var turn := game.state.status.turn()
	var since := events.size()
	game.input_router.open_ui("settings")
	await _settle()
	view = game.dialogs.active as SettingsScreen
	if not expect(view != null, "settings opened"):
		return
	await _tab("Play")
	await click_control(_row("Space waits a turn").get_child(0))
	await click_control(_row("Movement keys").get_child(2))
	await click_control(_row("Autopickup").get_child(2))
	await _settle()
	expect(app.settings.rest_on_space and app.settings.number_pad and app.settings.autopickup == "all" and not game.state.number_pad, "the row label toggles its switch and next-game options don't change this run")
	await screenshot("play")
	await _tab("Display")
	await click_control(_row("Minimap").get_child(1))
	await _settle()
	expect(app.settings.minimap_size == "small", "small minimap")
	await screenshot("display")
	await _tab("Accessibility")
	await click_control(_row("High-contrast map").get_child(1))
	await click_control(_row("Show classic map symbols").get_child(0))
	await _settle()
	expect(app.settings.high_contrast and app.settings.ascii_overlay, "both accessibility choices applied")
	await screenshot("accessibility")
	await _tab("Audio")
	var slider := _row("Music").get_child(1) as HSlider
	await click_at(slider.get_global_rect().position + slider.size * Vector2(0.25, 0.5))
	await _settle()
	var music := app.settings.music_volume
	expect(absf(music - 0.25) < 0.05, "mouse changed music volume to about one quarter")
	await screenshot("audio")
	await _tab("Advanced")
	var field: LineEdit
	for candidate in view._pages.Advanced.get_children():
		if candidate is LineEdit:
			field = candidate
	if not expect(field != null, "the advanced field is visible"):
		return
	await click_control(field)
	await type_text("pettype:cat")
	await _settle()
	expect(app.settings.extra_options == "pettype:cat", "extra options retained")
	await screenshot("advanced")
	for control in view.footer.get_children():
		if control is Button and control.text.begins_with("Reset"):
			await click_control(control)
			break
	await _settle()
	expect(view._undo_button.visible and app.settings.ui_scale == 1.0 and not app.settings.high_contrast and not app.settings.number_pad and app.settings.extra_options == "", "reset changes all pages")
	await screenshot("reset")
	await click_control(view._undo_button)
	await _settle()
	expect(not view._undo_button.visible and view._page == "Advanced" and app.settings.ui_scale == 1.5 and app.settings.high_contrast and app.settings.number_pad and app.settings.minimap_size == "small" and app.settings.extra_options == "pettype:cat" and app.settings.music_volume == music, "one press undoes the reset on every page")
	await screenshot("restored")
	await click_control(view.get_meta("safe_focus"))
	await _settle()
	var saved := Settings.load_or_default()
	expect(saved.extra_options == "pettype:cat" and saved.ascii_overlay and saved.ui_scale == 1.5 and saved.music_volume == music, "the restored settings persisted")
	expect(not game.dialogs.owns_input() and events_named("bridge_command", since).is_empty() and game.state.status.turn() == turn, "no clicks reached the game")
	await screenshot("saved-in-play")
	var walls := game.state.wayfinding.current_room().grow(1)
	var nw := game.world.screen_of_cell(walls.position)
	var ne := game.world.screen_of_cell(Vector2i(walls.end.x - 1, walls.position.y))
	expect(not game.hud.hero_card.get_global_rect().has_point(nw)
			and not game.hud.minimap.get_global_rect().has_point(ne),
			"corner glyphs clear both panels at 150%%, %s and %s" % [nw, ne])


func _tab(page: String) -> void:
	await click_control(view.tabs[page])
	await _settle()
	expect(view._pages[page].visible and get_viewport().get_visible_rect().grow(1).encloses(view.card.get_global_rect()), "%s fits" % page)


func _row(label: String) -> HBoxContainer:
	for child in view._pages[view._page].get_children():
		if child is HBoxContainer and child.get_child(0) is Label and child.get_child(0).text == label:
			return child
	fail("no row " + label)
	return null


func _settle() -> void:
	await get_tree().create_timer(0.38).timeout
