class_name SettingsScreen
extends ModalCard
## Settings that alter future adventures are separate from controls that
## take effect immediately. Only the selected page scrolls.

const PAGES := {
	"Play": "movement-hint-icon",
	"Display": "brass-lantern",
	"Accessibility": "lenses",
	"Audio": "wooden-harp",
	"Advanced": "skeleton-key",
}

var screen: GameScreen
var settings: Settings
var tabs := {}
var _pages := {}
var _page := "Play"
var _scroll: ScrollContainer
var _fullscreen: CheckButton
var _undo := {}
var _undo_button: Button


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	settings = App.instance.settings if App.instance else Settings.load_or_default()
	card_width = 1050.0
	set_title("Settings")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	body.add_child(row)
	var nav := VBoxContainer.new()
	nav.custom_minimum_size.x = 202
	nav.add_theme_constant_override("separation", 8)
	row.add_child(nav)
	var well := PanelContainer.new()
	well.add_theme_stylebox_override("panel", UiTheme.inset_style(19))
	well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(well)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	well.add_child(_scroll)
	for key in PAGES:
		var tab := Button.new()
		tab.text = key
		UiTheme.icon_button(tab, PAGES[key], 32)
		tab.add_theme_constant_override("h_separation", 13)
		tab.custom_minimum_size.y = 56
		tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tab.pressed.connect(_show_page.bind(key))
		nav.add_child(tab)
		tabs[key] = tab
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 10)
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_scroll.add_child(list)
		_pages[key] = list
	_play(_pages.Play)
	_display(_pages.Display)
	_accessibility(_pages.Accessibility)
	_audio(_pages.Audio)
	_advanced(_pages.Advanced)
	_show_page(_page)
	var note := UiTheme.caption("Changes save when you close Settings.")
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(note)
	_undo_button = add_footer_button("Undo reset", _undo_reset)
	_undo_button.visible = not _undo.is_empty()
	add_footer_button("Reset to defaults", _reset)
	var done := add_footer_button("Close  Esc", _done, true)
	set_meta("safe_focus", done)
	if not settings.changed.is_connected(_sync_fullscreen):
		settings.changed.connect(_sync_fullscreen)
	if not resized.is_connected(_fit_scroll):
		resized.connect(_fit_scroll)
	if is_inside_tree():
		_fit_scroll()


func _ready() -> void:
	super._ready()
	_fit_scroll()


func _fit_scroll() -> void:
	_scroll.custom_minimum_size.y = clampf(get_viewport_rect().size.y - 216, 290, 468)


func _show_page(key: String) -> void:
	_page = key
	for name in tabs:
		var active: bool = name == key
		_pages[name].visible = active
		var tab: Button = tabs[name]
		if active:
			UiTheme.accent_button(tab, UiTheme.TEAL)
		else:
			tab.remove_theme_font_override("font")
			tab.remove_theme_color_override("font_color")
			tab.remove_theme_stylebox_override("normal")
			tab.remove_theme_stylebox_override("hover")
	_scroll.scroll_vertical = 0


func _play(list: VBoxContainer) -> void:
	list.add_theme_constant_override("separation", 7)
	list.add_child(UiTheme.section("While you play"))
	list.add_child(_toggle("Ask before dangerous actions", settings.confirm_dangerous, func(on: bool) -> void: settings.confirm_dangerous = on))
	var tips := _toggle("First-time picture hints", settings.exploration_tips, func(on: bool) -> void: settings.exploration_tips = on)
	var reset_tips := Button.new()
	reset_tips.text = "Show again"
	reset_tips.tooltip_text = "Show hints again the next time you get stuck"
	reset_tips.disabled = settings.seen_tips.is_empty()
	reset_tips.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	reset_tips.pressed.connect(func() -> void:
		settings.seen_tips = PackedStringArray()
		(tips.get_child(-1) as CheckButton).button_pressed = true
		reset_tips.disabled = true)
	tips.add_child(reset_tips)
	tips.move_child(reset_tips, 1)
	list.add_child(tips)
	list.add_child(_choice("Locked-door suggestions", [["full", "Always"], ["essential", "With a key"], ["off", "Off"]], settings.contextual_prompts,
		func(v: String) -> void: settings.contextual_prompts = v))
	list.add_child(HSeparator.new())
	list.add_child(UiTheme.section("Starting with your next game"))
	var pickup := _choice("Autopickup", [["gold", "Gold only"], ["all", "Useful items"], ["everything", "Everything"], ["off", "Off"]], settings.autopickup,
		func(v: String) -> void: settings.autopickup = v)
	pickup.get_child(2).tooltip_text = "Gold, scrolls, potions, wands, rings, amulets and spellbooks"
	list.add_child(pickup)
	list.add_child(_choice("Movement keys", [["classic", "Arrows & hjkl"], ["numpad", "Number pad"]], "numpad" if settings.number_pad else "classic",
		func(v: String) -> void: settings.number_pad = v == "numpad"))
	list.add_child(_toggle("Space waits a turn", settings.rest_on_space, func(on: bool) -> void: settings.rest_on_space = on))


func _display(list: VBoxContainer) -> void:
	list.add_child(UiTheme.section("Map and interface"))
	list.add_child(_slider("Interface size", 75, 150, roundi(settings.ui_scale * 100), func(v: float) -> void:
		settings.ui_scale = v / 100.0
		if App.instance:
			App.instance.apply_ui_scale()))
	list.add_child(_slider("Default zoom", -1, WorldView.ZOOMS.size() - 1, settings.default_zoom, func(v: float) -> void:
		settings.default_zoom = int(v)
		if screen:
			screen.world.set_zoom_index(int(v)), true))
	list.add_child(_choice("Minimap", [["small", "Small"], ["medium", "Medium"], ["large", "Large"]], settings.minimap_size, func(v: String) -> void:
		settings.minimap_size = v
		if screen:
			screen.hud.minimap.apply_size()))
	list.add_child(HSeparator.new())
	var fullscreen_row := _toggle("Fullscreen  (F11)", settings.fullscreen, func(on: bool) -> void:
		settings.fullscreen = on
		if App.instance:
			App.instance.apply_fullscreen())
	list.add_child(fullscreen_row)
	_fullscreen = fullscreen_row.get_child(1)
	list.add_child(_toggle("Show keys on buttons", settings.show_key_hints, func(on: bool) -> void:
		settings.show_key_hints = on
		if screen:
			screen.hud.action_bar.relabel()))
	list.add_child(_toggle("Always show the full status", settings.detailed_status, func(on: bool) -> void:
		settings.detailed_status = on
		if screen:
			screen.hud._refresh_details_visibility()))


func _sync_fullscreen() -> void:
	if is_instance_valid(_fullscreen):
		_fullscreen.set_pressed_no_signal(settings.fullscreen)
		_style_switch(_fullscreen)


func _accessibility(list: VBoxContainer) -> void:
	list.add_child(UiTheme.section("Visibility"))
	list.add_child(_toggle("High-contrast map", settings.high_contrast, func(on: bool) -> void:
		settings.high_contrast = on
		_refresh_world()))
	list.add_child(_toggle("Show classic map symbols", settings.ascii_overlay, func(on: bool) -> void:
		settings.ascii_overlay = on
		_refresh_world()))
	list.add_child(_description("Overlay NetHack’s letters and symbols on the map. High contrast outlines walls and replaces the cave backdrop with a solid color."))
	list.add_child(HSeparator.new())
	list.add_child(UiTheme.section("Motion"))
	list.add_child(_toggle("Reduced motion", settings.reduced_motion, func(on: bool) -> void:
		settings.reduced_motion = on
		_refresh_world()))
	list.add_child(_toggle("Screen shake", settings.screen_shake, func(on: bool) -> void: settings.screen_shake = on))
	list.add_child(_description("Reduced motion also suppresses screen shake."))


func _audio(list: VBoxContainer) -> void:
	list.add_child(UiTheme.section("Volume"))
	list.add_child(_slider("Master volume", 0, 100, roundi(settings.master_volume * 100), func(v: float) -> void:
		settings.master_volume = v / 100.0
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(settings.master_volume, 0.0001)))))
	list.add_child(_slider("Music", 0, 100, roundi(settings.music_volume * 100), func(v: float) -> void:
		settings.music_volume = v / 100.0
		if App.instance and App.instance.music:
			App.instance.music.apply_settings()))
	list.add_child(_toggle("Dungeon sounds", settings.game_sounds, func(on: bool) -> void: settings.game_sounds = on))
	list.add_child(_toggle("Interface sounds", settings.interface_sounds, func(on: bool) -> void: settings.interface_sounds = on))
	if App.instance and App.instance.music:
		list.add_child(HSeparator.new())
		list.add_child(_now_playing(App.instance.music))


func _advanced(list: VBoxContainer) -> void:
	list.add_child(UiTheme.section("Starting with your next game"))
	list.add_child(UiTheme.caption("Extra NetHack options", UiTheme.INK, 19))
	var extra := LineEdit.new()
	extra.text = settings.extra_options
	extra.placeholder_text = "paranoid_confirmation:pray, pickup_burden:burdened"
	extra.clear_button_enabled = true
	extra.custom_minimum_size.y = 44
	extra.text_changed.connect(func(text: String) -> void: settings.extra_options = text)
	list.add_child(extra)
	list.add_child(_description("Enter options separated by commas, as in an OPTIONS= line. This game uses this field in place of .nethackrc. The Play tab controls autopickup, movement and Space. Menu style stays full."))
	list.add_child(HSeparator.new())
	list.add_child(UiTheme.section("Troubleshooting"))
	list.add_child(_toggle("Diagnostics log for bug reports", settings.keep_diagnostics, func(on: bool) -> void: settings.keep_diagnostics = on))


func _description(text: String) -> Label:
	var label := UiTheme.caption(text, UiTheme.INK_DIM, 17)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _row(label_text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 42
	var label := UiTheme.caption(label_text, UiTheme.INK, 19)
	label.custom_minimum_size.x = 256
	row.add_child(label)
	return row


func _choice(label_text: String, options: Array, current: String, on_change: Callable) -> Control:
	var row := _row(label_text)
	var buttons: Array[Button] = []
	for option in options:
		var button := Button.new()
		button.text = option[1]
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_size_override("font_size", 17)
		button.toggle_mode = true
		button.button_pressed = option[0] == current
		button.focus_mode = Control.FOCUS_ALL
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_stylebox_override("pressed", UiTheme.button_style(Color("163535"), Color(UiTheme.TEAL, 0.85), 6))
		buttons.append(button)
		button.pressed.connect(func() -> void:
			for other in buttons:
				other.button_pressed = other == button
			on_change.call(option[0]))
		row.add_child(button)
	return row


func _toggle(label_text: String, current: bool, on_change: Callable) -> Control:
	var row := _row(label_text)
	var label := row.get_child(0) as Label
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var check := CheckButton.new()
	check.button_pressed = current
	check.custom_minimum_size = Vector2(106, 40)
	check.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	check.focus_mode = Control.FOCUS_ALL
	check.toggled.connect(func(on: bool) -> void:
		_style_switch(check)
		on_change.call(on))
	_style_switch(check)
	row.add_child(check)
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			check.grab_focus()
			check.button_pressed = not check.button_pressed
			row.accept_event())
	return row


func _style_switch(check: CheckButton) -> void:
	var on := check.button_pressed
	check.text = "On" if on else "Off"
	var style := UiTheme.button_style(Color("173334") if on else UiTheme.PANEL_RAISED, Color("487d78") if on else Color("384852"))
	for state in ["normal", "pressed"]:
		check.add_theme_stylebox_override(state, style)
		check.add_theme_color_override("font_" + state + "_color", UiTheme.TEAL if on else UiTheme.INK_DIM)
	check.add_theme_color_override("font_color", UiTheme.TEAL if on else UiTheme.INK_DIM)


func _slider(label_text: String, low: int, high: int, current: int, on_change: Callable, zoom := false) -> Control:
	var row := _row(label_text)
	var value_label := UiTheme.caption("", UiTheme.TEAL, 19)
	value_label.custom_minimum_size.x = 65
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = 1
	slider.value = current
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.focus_mode = Control.FOCUS_ALL
	for kind in ["slider", "grabber_area", "grabber_area_highlight"]:
		var track := StyleBoxFlat.new()
		track.set_corner_radius_all(4)
		track.bg_color = Color("32434a") if kind == "slider" else (UiTheme.TEAL if kind.ends_with("highlight") else Color("418f84"))
		track.content_margin_top = 4
		track.content_margin_bottom = 4
		slider.add_theme_stylebox_override(kind, track)
	var show_value := func(v: float) -> void:
		if zoom:
			value_label.text = "Auto" if v < 0 else "%s×" % WorldView.ZOOMS[int(v)]
		else:
			value_label.text = "%d%%" % int(v)
	show_value.call(current)
	slider.value_changed.connect(show_value)
	slider.value_changed.connect(on_change)
	row.add_child(slider)
	row.add_child(value_label)
	return row


## Which music take plays, and (in the repo checkout) a button that lists it
## for regeneration and plays another.
func _now_playing(music: MusicDirector) -> Control:
	var tracks := VBoxContainer.new()
	var row := _row("Now playing")
	tracks.add_child(row)
	var label := Label.new()
	label.name = "NowPlaying"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_color_override("font_color", UiTheme.GOLD)
	row.add_child(label)
	var show := func(_track := "", _path := "") -> void:
		if is_instance_valid(label):
			var stem := music.take_stem()
			label.text = "Nothing" if music.current == "" else (stem if stem != "" else music.current)
			label.tooltip_text = label.text
	show.call()
	music.take_started.connect(show)
	label.tree_exiting.connect(func() -> void: music.take_started.disconnect(show))
	if music.can_reject():
		var previous := _row("Last rejected")
		var old_take := UiTheme.caption("", UiTheme.INK_DIM, 18)
		old_take.name = "LastRejected"
		old_take.clip_text = true
		old_take.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		old_take.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		previous.add_child(old_take)
		previous.hide()
		tracks.add_child(previous)
		var reject := Button.new()
		reject.name = "RejectTake"
		reject.text = "Reject this take"
		reject.focus_mode = Control.FOCUS_ALL
		reject.tooltip_text = "Lists it in asset-generation/outputs/music/rejected.txt and plays another."
		reject.pressed.connect(func() -> void:
			var stem := music.reject_take()
			if not stem.is_empty():
				old_take.text = stem
				old_take.tooltip_text = stem
				previous.show())
		row.add_child(reject)
	return tracks


func _refresh_world() -> void:
	if screen:
		screen.world.apply_settings()


func _reset() -> void:
	if _undo.is_empty():
		for property in settings.get_property_list():
			if property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and property.name != "load_error":
				_undo[property.name] = settings.get(property.name)
	settings.reset_to_defaults()
	_rebuild()


func _undo_reset() -> void:
	for key in _undo:
		settings.set(key, _undo[key])
	_undo.clear()
	_rebuild()


func _rebuild() -> void:
	_save()
	if App.instance:
		App.instance.apply_ui_scale()
		App.instance.apply_fullscreen()
		if App.instance.music:
			App.instance.music.apply_settings()
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(settings.master_volume, 0.0001)))
	if screen:
		screen.world.set_zoom_index(settings.default_zoom)
		screen.hud.minimap.apply_size()
		screen.hud.action_bar.relabel()
	_refresh_world()
	# Rebuild in place so this card keeps the input through a resize.
	for box in [body, footer]:
		for child in box.get_children():
			box.remove_child(child)
			child.queue_free()
	tabs.clear()
	_pages.clear()
	setup(screen)
	GamepadRouter.focus_dialog.call_deferred(self)


func _done() -> void:
	_save()
	close()


func _save() -> void:
	if not settings.save() and screen:
		screen.hud.feed.flash_notice("Your settings couldn't be saved; they last until you quit.")


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		_done()
		return true
	# Tab, arrows, Space and Enter work the focused control.
	return false
