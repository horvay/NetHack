class_name TitleScreen
extends CanvasLayer
## Saved or interrupted runs take priority. A fresh installation also
## offers a one-click start with the same defaults as character creation.

var app: App
var root: Control
var menu: VBoxContainer
var status_label: Label
var _saves: Array[Dictionary] = []
var _checkpoints: Array[Dictionary] = []
var _backdrop := DungeonBackdrop.new()
var _column := VBoxContainer.new()
var _title := Label.new()
var _crest := Control.new()
var _tagline := Label.new()
var _gap := Control.new()
var _showcase := HeroPortrait.new()
var _primary: Button
var _links: HBoxContainer


func setup(p_app: App) -> void:
	app = p_app
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.theme()
	add_child(root)
	_backdrop.title = true
	root.add_child(_backdrop)
	root.add_child(_showcase)
	_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_column.add_theme_constant_override("separation", 0)
	root.add_child(_column)
	_crest.draw.connect(_ornament)
	_column.add_child(_crest)

	_title.text = "NetHack"
	_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_title.add_theme_font_override("font", UiTheme.heading_font())
	_title.add_theme_color_override("font_color", Color.WHITE)
	_title.add_theme_color_override("font_outline_color", Color("2a1813"))
	_title.add_theme_constant_override("outline_size", 4)
	_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.88))
	_title.add_theme_constant_override("shadow_offset_x", 0)
	_title.add_theme_constant_override("shadow_offset_y", 5)
	_title.add_theme_constant_override("shadow_outline_size", 9)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var gilt := ShaderMaterial.new()
	gilt.shader = preload("res://game/ui/title_gold.gdshader")
	_title.material = gilt
	_title.resized.connect(func() -> void: gilt.set_shader_parameter("height", maxf(_title.size.y, 1.0)))
	_column.add_child(_title)
	_tagline.text = "Seek the Amulet of Yendor in the Dungeons of Doom."
	_tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tagline.add_theme_font_override("font", UiTheme.italic_font())
	_tagline.add_theme_color_override("font_color", UiTheme.INK)
	_column.add_child(_tagline)
	_column.add_child(_gap)
	menu = VBoxContainer.new()
	_column.add_child(menu)
	status_label = UiTheme.caption("", UiTheme.WARN, 17)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_column.add_child(status_label)
	root.resized.connect(_layout)
	_build_menu()


func _ornament() -> void:
	var center := _crest.size * 0.5
	var radius := center.y
	var gold := UiTheme.GOLD
	for side: int in [-1, 1]:
		var d := Vector2.RIGHT * side
		var edge := center + d * radius * 1.6
		var point := center + d * center.x * 0.87
		_crest.draw_line(edge, point, Color(gold, 0.64), 1.0, true)
		_crest.draw_line(edge - Vector2.DOWN * 4, edge.lerp(point, 0.68) - Vector2.DOWN * 4, Color(gold, 0.32), 1.0, true)
		for p in [edge, point]:
			_crest.draw_colored_polygon(PackedVector2Array([p + d * 7, p + Vector2.UP * 3, p - d * 7, p + Vector2.DOWN * 3]), gold)
	var amulet := TileResolver.shared().texture("amulet-of-yendor")
	var extent := Vector2.ONE * radius
	_crest.draw_texture_rect(amulet, Rect2(center - extent, 2.0 * extent), false)


func _layout() -> void:
	var view := root.size
	var compact := view.y < 810
	var crowded := compact and menu.get_child_count() >= 5
	var width := clampf(view.x * 0.322, 460, 680)
	_column.offset_left = minf(view.x * 0.11, maxf(38, (view.x * 0.56 - width) * 0.5))
	_column.offset_right = _column.offset_left + width
	_showcase.size = Vector2.ONE * minf(view.x * 0.43, view.y * 0.81)
	_showcase.position = view * Vector2(0.733, 0.49) - _showcase.size * 0.5
	_crest.custom_minimum_size.y = 36 if crowded else (48 if compact else 64)
	_crest.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var font := UiTheme.heading_font()
	var font_size := floori(100.0 * width * 0.97 / font.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
	_title.add_theme_font_size_override("font_size", mini(font_size, 70 if crowded else 160))
	_tagline.add_theme_font_size_override("font_size", 18 if width < 540 else 22)
	_gap.custom_minimum_size.y = 14 if crowded else clampf(view.y * 0.048, 20, 60)
	menu.add_theme_constant_override("separation", 6 if compact else 12)
	for button in menu.get_children():
		if button is Button:
			button.custom_minimum_size.y = (44 if crowded else (56 if compact else 70)) + (6 if button == _primary else 0)
			button.add_theme_font_size_override("font_size", 19 if width < 535 else 23)
	_links.custom_minimum_size.y = 48 if compact else 66


func _build_menu() -> void:
	for child in menu.get_children():
		menu.remove_child(child)
		child.queue_free()
	var catalog := app.session.catalog()
	_saves = catalog.saves()
	_checkpoints = catalog.checkpoints()
	_showcase.hide()
	if not _saves.is_empty():
		var save: Dictionary = _saves[0]
		var role: String = CharacterOptions.ROLES.get(save.character.get("role", ""), {}).get("label", "adventurer")
		_add_button("Continue", "%s  ·  %s" % [save.name, role], "stairs-down-action-icon", func() -> void: app.continue_game(save), true)
		_showcase.show_character(save.character)
		_showcase.show()
		_add_button("Saved heroes", str(_saves.size()) + " saved", "magic-mapping-scroll", _show_saves)
	if not _checkpoints.is_empty():
		var newest: Dictionary = _checkpoints[0]
		var hero := str(newest.get("name", ""))
		_add_button("Recover " + (hero if hero != "" else "crashed game"), SaveCatalog.when(int(newest.modified)), "brass-lantern", func() -> void: _recover(newest), _saves.is_empty())
		if _saves.is_empty() and not (newest.get("character", {}) as Dictionary).is_empty():
			_showcase.show_character(newest.character)
			_showcase.show()
		_add_button("Crashed runs", "Recover or discard", "skeleton-key", _show_checkpoints)
	var fresh := _saves.is_empty() and _checkpoints.is_empty()
	_backdrop.show_citadel(not _showcase.visible)
	var choose := _add_button("New adventure", "Choose your hero", "stairs-down-action-icon" if fresh else "open-door-action-icon", app.show_character_creation, fresh)
	# On X11 the first click can focus the window between down and up.
	# This only opens the chooser, so accept the press immediately.
	choose.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	if fresh:
		var icon := TileResolver.shared().player_avatar_id(CharacterCreation.DEFAULTS)
		_add_button("Quick start", "Human Valkyrie", icon, _quick_start)
	_links = HBoxContainer.new()
	_links.add_theme_constant_override("separation", 10)
	menu.add_child(_links)
	_add_link("Settings", _open_overlay.bind(SettingsScreen))
	_add_link("Field guide", _open_overlay.bind(HelpScreen))
	_add_link("Quit", func() -> void: app.quit_handler.call())
	_layout()
	_primary.grab_focus.call_deferred()


func _quick_start() -> void:
	var character := CharacterCreation.DEFAULTS.duplicate()
	character.name = CharacterCreation.available_name(CharacterCreation._save_names(app.session.catalog()), character.gender)
	app.start_game(CharacterOptions.spec(character))


func _add_link(text: String, callback: Callable) -> void:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.custom_minimum_size.y = 42
	button.text = text
	button.flat = true
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_color_override("font_color", UiTheme.INK_DIM)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(callback)
	_links.add_child(button)


func _add_button(text: String, detail: String, art: String, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_override("font", UiTheme.heading_font())
	button.add_theme_constant_override("h_separation", 15)
	UiTheme.icon_button(button, art, 32)
	if primary:
		_primary = button
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.tooltip_text = text + "  ·  " + detail if detail != "" else text
	for state in ["normal", "hover", "pressed"]:
		var fill := Color("49341cfa") if primary else Color("0d1a22de")
		var trim := UiTheme.GOLD if primary else Color("617079")
		if state != "normal":
			fill = fill.lerp(trim, 0.18)
			trim = UiTheme.GOLD.lightened(0.35)
		var style := UiTheme.button_style(fill, trim, 5)
		style.content_margin_left = 20
		if detail != "":
			# Long hero names must leave room for the timestamp on the right.
			style.content_margin_right = minf(196, 34 + UiTheme.body_font().get_string_size(detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_color_override("font_color", UiTheme.GOLD.lightened(0.26) if primary else UiTheme.INK)
	if detail != "":
		var caption := UiTheme.caption(detail, Color("ffe1a5") if primary else UiTheme.INK_DIM, 17)
		caption.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
		caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caption.anchor_left = 0.56
		caption.offset_right = -20
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.add_child(caption)
	button.pressed.connect(callback)
	menu.add_child(button)
	return button


func _recover(checkpoint: Dictionary, overwrite_ok := false) -> void:
	# NetHack's recover replaces a save of the same hero without asking.
	var hero := str(checkpoint.get("name", ""))
	if NetHackSession.find_tool("recover") == "":
		status_label.text = "Recovery isn't available in this build."
		return
	if not overwrite_ok and hero != "":
		for save in app.session.catalog().saves():
			if str(save.name) == hero:
				var confirm := ConfirmDialog.new()
				confirm.setup("Replace %s's saved game?" % hero, "%s has a saved game from %s. Recovering the crashed run from %s replaces it." % [hero, SaveCatalog.when(int(save.modified)), SaveCatalog.when(int(checkpoint.modified))],
					"Recover anyway", func() -> void: _recover(checkpoint, true))
				root.add_child(confirm)
				GamepadRouter.focus_dialog.call_deferred(confirm)
				return
	var moved: Array[String] = []
	if overwrite_ok and hero != "":
		moved = app.session.catalog().set_aside_saves(hero)
	status_label.text = "Recovering…"
	var recovered := app.session.catalog().recover(str(checkpoint.base))
	if recovered == "":
		# Nothing may be lost on a failed recovery: the save goes back.
		app.session.catalog().restore_set_aside(moved)
		status_label.text = "That crashed run could not be recovered." + (" Your saved game is unchanged." if not moved.is_empty() else "")
	else:
		status_label.text = "Recovered. Continue your hero."
	_build_menu()


func _show_checkpoints() -> void:
	var card := ModalCard.new()
	card.card_width = 730.0
	card.set_title("Crashed runs", "NetHack keeps a crashed run so it can be recovered. Discarding one deletes it for good.")
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	card.scroll_body(list, mini(525, 68 * _checkpoints.size()), 248)
	for checkpoint in _checkpoints:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var label := Label.new()
		var hero := str(checkpoint.get("name", ""))
		var role := str(CharacterOptions.ROLES.get(str((checkpoint.get("character", {}) as Dictionary).get("role", "")), {}).get("label", ""))
		label.text = "%s%s   ·   %s" % [hero if hero != "" else "Unknown hero", (" the " + role) if role != "" else "", SaveCatalog.when(int(checkpoint.modified))]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(label)
		var recover := Button.new()
		recover.text = "Recover"
		recover.focus_mode = Control.FOCUS_ALL
		recover.pressed.connect(func() -> void:
			card.close()
			_recover(checkpoint))
		row.add_child(recover)
		var discard := Button.new()
		discard.text = "Discard"
		discard.focus_mode = Control.FOCUS_ALL
		discard.add_theme_color_override("font_color", UiTheme.BAD)
		discard.pressed.connect(func() -> void:
			var confirm := ConfirmDialog.new()
			confirm.setup("Discard %s's crashed run?" % (hero if hero != "" else "this"), "It can't be recovered afterwards.", "Discard", func() -> void:
				app.session.catalog().discard_checkpoint(str(checkpoint.base))
				card.close()
				_build_menu())
			root.add_child(confirm)
			GamepadRouter.focus_dialog.call_deferred(confirm))
		row.add_child(discard)
		row.custom_minimum_size.y = 60
		list.add_child(row)
	card.add_footer_button("Close  Esc", card.close, true)
	_show_card(card)


func _show_saves() -> void:
	var picker := SavePicker.new()
	picker.setup(_saves, func(save: Dictionary) -> void: app.continue_game(save))
	picker.on_deleted = func() -> void:
		_saves = app.session.catalog().saves()
		_build_menu()
	_show_card(picker)


func _open_overlay(kind: Script) -> void:
	var overlay: ModalCard = kind.new()
	overlay.setup(null)
	_show_card(overlay)


# The title has no in-game dialog host. Keep the controller inside the
# open card, then put focus back on the link that brought the player here.
func _show_card(card: ModalCard) -> void:
	var previous := get_viewport().gui_get_focus_owner()
	var mode := menu.focus_behavior_recursive
	menu.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	card.closed.connect(func() -> void:
		menu.focus_behavior_recursive = mode
		if is_instance_valid(previous) and menu.is_ancestor_of(previous) and previous.is_visible_in_tree():
			previous.grab_focus()
		elif is_instance_valid(_primary):
			_primary.grab_focus())
	root.add_child(card)
	GamepadRouter.focus_dialog.call_deferred(card)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		event = escape
	# The topmost card (the last child) gets the keys.
	var children := root.get_children()
	children.reverse()
	for child in children:
		if child is ModalCard and not child.is_queued_for_deletion() and event is InputEventKey and event.pressed:
			# Keys the card doesn't use go on to the GUI (focus navigation);
			# Esc closes a card that doesn't handle it.
			if DialogHost.route_key(child, event):
				get_viewport().set_input_as_handled()
			return
