class_name CharacterCreation
extends CanvasLayer
## One page, with a legal and playable choice ready from the start.
## Controls stay in the tree when a choice changes, preserving pad focus.

const DEFAULTS := {"role": "Val", "race": "Hum", "gender": "Fem", "align": "Neu", "name": ""}

var app: App
var selection := DEFAULTS.duplicate()
var root := Control.new()
var role_grid := GridContainer.new()
var portrait := HeroPortrait.new()
var role_title := UiTheme.section("")
var role_blurb := UiTheme.caption("", UiTheme.INK, 21)
var role_meta := UiTheme.caption("", UiTheme.TEAL, 18)
var _gear := HBoxContainer.new()
var _gear_icons: Array[TextureRect] = []
var _gear_names: Array[Label] = []
var _gear_join := UiTheme.caption("", UiTheme.GOLD, 18)
var name_field := LineEdit.new()
var seed_field := LineEdit.new()
var warning := UiTheme.caption("", UiTheme.WARN)
var begin := Button.new()
var _start_key := UiTheme.keycap()
var back := Button.new()
var _role_heading := UiTheme.section("Role")
var _role_buttons := {}
var _choices := {}
var _margin := MarginContainer.new()
var _outer := VBoxContainer.new()
var _row := HBoxContainer.new()
var _heading := UiTheme.section("Choose your hero")
var _left := PanelContainer.new()
var _right := PanelContainer.new()
var _fields := VBoxContainer.new()
var _shuffle := Button.new()
var _roll := Button.new()
var _form_note := UiTheme.caption("", UiTheme.INK_DIM)
var _reserved := {}
var _typed_name := false


func setup(p_app: App) -> void:
	app = p_app
	_reserved = _save_names(app.session.catalog())
	selection.name = available_name(_reserved, selection.gender)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.theme()
	add_child(root)
	root.add_child(DungeonBackdrop.new())
	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_margin)
	_margin.add_child(_outer)
	var header := HBoxContainer.new()
	_outer.add_child(header)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_heading)
	back.custom_minimum_size = Vector2(110, 42)
	back.pressed.connect(app.show_title)
	header.add_child(back)
	_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_outer.add_child(_row)
	_row.add_child(_left)
	_build_roles()
	_build_portrait()
	_row.add_child(_right)
	_build_fields()
	_device_hints(GamepadRouter.active)
	root.resized.connect(_layout)
	_layout()
	_refresh()
	var initial: Button = _role_buttons[selection.role] if GamepadRouter.active else begin
	initial.grab_focus.call_deferred()


func _build_roles() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	_left.add_child(box)
	box.add_child(_role_heading)
	role_grid.columns = 2
	role_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(role_grid)
	for role in CharacterOptions.ROLE_ORDER:
		var button := Button.new()
		button.toggle_mode = true
		button.draw.connect(_draw_chosen_role.bind(button))
		button.pressed.connect(_pick.bind("role", role))
		_role_buttons[role] = button
		role_grid.add_child(button)
	_shuffle.text = "Surprise me"
	_shuffle.tooltip_text = "Choose a random hero"
	_shuffle.icon = TileResolver.shared().texture("crystal-ball")
	_shuffle.pressed.connect(_randomize)
	role_grid.add_child(_shuffle)
	for button in role_grid.get_children():
		button.expand_icon = true
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.size_flags_vertical = Control.SIZE_EXPAND_FILL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _build_portrait() -> void:
	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 8)
	_row.add_child(middle)
	portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(portrait)
	for label in [role_title, role_meta, role_blurb]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_constant_override("outline_size", 4)
		label.add_theme_color_override("font_outline_color", Color("030b10be"))
		middle.add_child(label)
	_gear.alignment = BoxContainer.ALIGNMENT_CENTER
	_gear.add_theme_constant_override("separation", 7)
	# Warm light behind thin dark bows and staves on the dungeon floor.
	var glow := GradientTexture2D.new()
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	glow.gradient = Gradient.new()
	glow.gradient.colors = PackedColorArray([Color("edd7ae91"), Color("ebc98500")])
	for i in 2:
		if i == 1:
			_gear.add_child(_gear_join)
		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(32, 32)
		var lit := TextureRect.new()
		lit.texture = glow
		lit.custom_minimum_size = Vector2(38, 38)
		lit.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_gear.add_child(lit)
		lit.add_child(icon)
		icon.size = icon.custom_minimum_size
		icon.position = (lit.custom_minimum_size - icon.size) / 2.0
		_gear_icons.append(icon)
		var label := UiTheme.caption("", UiTheme.INK, 18)
		_gear.add_child(label)
		_gear_names.append(label)
	middle.add_child(_gear)


func _build_fields() -> void:
	_right.add_child(_fields)
	_fields.add_child(UiTheme.section("Name"))
	var name_row := HBoxContainer.new()
	_fields.add_child(name_row)
	name_field.max_length = 24
	name_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_field.text = selection.name
	name_field.select_all_on_focus = true
	name_field.placeholder_text = "Hero name"
	name_field.text_changed.connect(func(value: String) -> void:
		selection.name = value
		_typed_name = true
		_check_name())
	name_row.add_child(name_field)
	_roll.text = "Random"
	_roll.tooltip_text = "Pick an unused name"
	_roll.pressed.connect(_random_name)
	name_row.add_child(_roll)
	warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fields.add_child(warning)
	_choice_row("Race", "race", CharacterOptions.RACES)
	_choice_row("Gender", "gender", CharacterOptions.GENDERS)
	_choice_row("Alignment", "align", CharacterOptions.ALIGNS)
	_form_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fields.add_child(_form_note)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_fields.add_child(gap)
	_fields.add_child(UiTheme.section("Dungeon seed"))
	seed_field.placeholder_text = "Optional  ·  blank for random"
	seed_field.clear_button_enabled = true
	_fields.add_child(seed_field)
	begin.name = "Begin"
	begin.text = "Begin the descent"
	_start_key.text = "Start"
	_start_key.add_theme_font_size_override("font_size", 16)
	begin.add_child(_start_key)
	_start_key.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	UiTheme.icon_button(begin, "stairs-down-action-icon", 28)
	UiTheme.accent_button(begin)
	begin.add_theme_font_override("font", UiTheme.heading_font())
	begin.pressed.connect(_begin)
	_fields.add_child(begin)


func _device_hints(pad: bool) -> void:
	back.text = "Back  B" if pad else "Back"
	_role_heading.text = "Role   ·   A  Select" if pad else "Role"
	_start_key.visible = pad


func _input(event: InputEvent) -> void:
	if GamepadRouter.is_pad_input(event):
		_device_hints(true)
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		_device_hints(false)


func _choice_row(title: String, field: String, options: Dictionary) -> void:
	_fields.add_child(UiTheme.section(title))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	_fields.add_child(row)
	var buttons := {}
	for key in options:
		var button := Button.new()
		button.text = options[key].label if field == "race" else options[key]
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_pick.bind(field, key))
		buttons[key] = button
		row.add_child(button)
	_choices[field] = buttons


func _layout() -> void:
	var view := root.size
	var short := view.y < 770
	var narrow := view.x < 1380
	var margin := 16 if short else clampi(roundi(view.x * 0.03), 24, 88)
	for side in ["left", "right", "top", "bottom"]:
		_margin.add_theme_constant_override("margin_" + side, margin)
	_outer.add_theme_constant_override("separation", 9 if short else 22)
	_row.add_theme_constant_override("separation", 12 if narrow else 32)
	_heading.add_theme_font_size_override("font_size", 30 if short else 44)
	_left.custom_minimum_size.x = maxf(326, view.x * 0.30)
	_right.custom_minimum_size.x = maxf(348, view.x * 0.27)
	for panel in [_left, _right]:
		UiTheme.frame(panel, 12 if narrow else 22)
	var spacing := 5 if short else 10
	role_grid.add_theme_constant_override("h_separation", spacing)
	role_grid.add_theme_constant_override("v_separation", spacing)
	_fields.add_theme_constant_override("separation", 6 if short else 13)
	role_title.add_theme_font_size_override("font_size", 29 if short else 39)
	role_meta.add_theme_font_size_override("font_size", 17 if narrow else 20)
	role_blurb.add_theme_font_size_override("font_size", 18 if narrow else 22)
	role_blurb.custom_minimum_size.y = 40 if short else 58
	for label in _gear_names:
		label.add_theme_font_size_override("font_size", 16 if narrow else 19)
	for button in role_grid.get_children():
		button.add_theme_font_size_override("font_size", 16 if narrow else 20)
		button.add_theme_constant_override("icon_max_width", 29 if narrow else 54)
		button.add_theme_constant_override("h_separation", 6 if narrow else 10)
		_compact(button, narrow)
	for group in _choices.values():
		for button in group.values():
			button.custom_minimum_size.y = 38 if short else 51
			button.add_theme_font_size_override("font_size", 16 if narrow else 18)
			_compact(button, narrow)
	seed_field.add_theme_font_size_override("font_size", 16 if narrow else 18)
	for field in [name_field, seed_field, _roll]:
		field.custom_minimum_size.y = 38 if short else 48
	begin.custom_minimum_size.y = 49 if short else 66
	begin.add_theme_font_size_override("font_size", 19 if narrow else 24)


func _compact(button: Button, on: bool) -> void:
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		if not on and state in ["normal", "disabled"]:
			button.remove_theme_stylebox_override(state)
			continue
		var style := UiTheme.theme().get_stylebox("pressed" if state == "hover_pressed" else state, "Button").duplicate() as StyleBoxFlat
		if on:
			style.content_margin_left = 5
			style.content_margin_right = 5
		if state == "hover":
			# Hover can land on another role when this screen opens.
			# Reserve the teal outline for keyboard and controller focus.
			style.border_color = Color("40545c")
			style.bg_color = Color("243740")
		elif state in ["pressed", "hover_pressed"]:
			style.border_color = UiTheme.GOLD
			style.border_width_left = 5
			style.bg_color = Color("3e3321" if state == "pressed" else "554429")
		button.add_theme_stylebox_override(state, style)


func _draw_chosen_role(button: Button) -> void:
	if not button.button_pressed:
		return
	var center := Vector2(button.size.x - 14, 14)
	button.draw_circle(center, 8, UiTheme.GOLD, true, -1, true)
	var tick := PackedVector2Array([center + Vector2(-4, 0), center + Vector2(-1, 3), center + Vector2(4, -3)])
	button.draw_polyline(tick, Color("281c0d"), 2.3, true)


func _pick(field: String, value: String) -> void:
	selection[field] = value
	selection = CharacterOptions.normalize(selection)
	_refresh()


func _refresh() -> void:
	var resolver := TileResolver.shared()
	for role in _role_buttons:
		var button: Button = _role_buttons[role]
		var sample := CharacterOptions.normalize({"role": role, "race": selection.race, "gender": selection.gender})
		button.icon = resolver.texture(resolver.player_avatar_id(sample))
		button.text = _role_label(sample)
		_selected(button, role == selection.role)
	var allowed := {
		"race": CharacterOptions.races_for(selection.role),
		"gender": CharacterOptions.genders_for(selection.role),
		"align": CharacterOptions.aligns_for(selection.role, selection.race)
	}
	for field in _choices:
		var group: Dictionary = _choices[field]
		var playable: Array = allowed[field]
		for key in group:
			var button: Button = group[key]
			var index := playable.find(key)
			button.disabled = index < 0
			button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
			# Skip unavailable races in the same row. Godot's nearest
			# control across an empty gap can be the name field or Back.
			button.focus_neighbor_left = button.get_path_to(group[playable[index - 1]]) if index > 0 else NodePath()
			button.focus_neighbor_right = button.get_path_to(group[playable[index + 1]]) if index >= 0 and index + 1 < playable.size() else ^"."
			button.tooltip_text = "Unavailable for this role and race" if button.disabled else ""
			if field == "race" and not button.disabled:
				button.tooltip_text = CharacterOptions.RACES[key].trait
			if field == "align" and not button.disabled:
				button.tooltip_text = "Alignment determines your god and which altars match your faith."
			_selected(button, key == selection[field])
	portrait.show_character(selection)
	var role_info: Dictionary = CharacterOptions.ROLES[selection.role]
	role_title.text = _role_label(selection)
	role_meta.text = "Recommended for a first game" if selection.role == "Val" else "%s start" % role_info.difficulty
	role_blurb.text = role_info.blurb
	var gear := CharacterOptions.starting_gear(selection)
	_gear_join.text = "or" if selection.role == "Bar" else " · "
	for i in gear.size():
		_gear_icons[i].texture = resolver.texture(gear[i])
		var item := str(gear[i]).replace("-", " ")
		if gear[i] == "two-handed-sword":
			item = "two-handed sword"
		elif gear[i] in ["pick-axe", "battle-axe"]:
			item = gear[i]
		elif gear[i] == "yumi":
			item = "yumi (bow)"
		_gear_names[i].text = ItemText.sentence(item)
	_form_note.text = CharacterOptions.RACES[selection.race].trait
	_check_name()


func _selected(button: Button, selected: bool) -> void:
	button.set_pressed_no_signal(selected)
	button.add_theme_color_override("font_pressed_color", UiTheme.GOLD)
	button.add_theme_color_override("font_hover_pressed_color", UiTheme.GOLD.lightened(0.28))


static func _role_label(hero: Dictionary) -> String:
	if hero.gender == "Fem" and hero.role in ["Cav", "Pri"]:
		return "Cavewoman" if hero.role == "Cav" else "Priestess"
	return CharacterOptions.ROLES[hero.role].label


static func _save_names(catalog: SaveCatalog) -> Dictionary:
	var names := {}
	for save in catalog.saves():
		names[str(save.name)] = true
	return names


## Never offer an occupied name. If the entire list is taken, a numbered
## alternative still produces a valid NetHack name.
static func available_name(reserved: Dictionary, gender: String, previous := "") -> String:
	var names := CharacterOptions.NAMES_FEM if gender == "Fem" else CharacterOptions.NAMES_MAL
	var start := randi() % names.size()
	for offset in names.size():
		var candidate: String = names[(start + offset) % names.size()]
		if not reserved.has(candidate) and candidate != previous:
			return candidate
	var base: String = names[start]
	var suffix := 2
	while reserved.has(base + str(suffix)) or previous == base + str(suffix):
		suffix += 1
	return base + str(suffix)


func _random_name() -> void:
	_typed_name = false
	selection.name = available_name(_reserved, selection.gender, selection.name)
	name_field.text = selection.name
	_check_name()


func _check_name() -> bool:
	var hero_name := str(selection.name).strip_edges()
	warning.text = ""
	if RegEx.create_from_string(SaveCatalog.NEW_NAME_PATTERN).search(hero_name) == null:
		warning.text = "Use 1–24 letters, digits or underscores."
	elif _reserved.has(hero_name):
		warning.text = "That hero has a save. Pick another name or go back to continue."
	warning.visible = warning.text != ""
	_form_note.visible = not warning.visible
	begin.disabled = warning.visible
	return not begin.disabled


func _randomize() -> void:
	var role: String = CharacterOptions.ROLE_ORDER.pick_random()
	selection = CharacterOptions.normalize({"role": role, "race": CharacterOptions.races_for(role).pick_random(),
		"gender": CharacterOptions.genders_for(role).pick_random(), "name": selection.name})
	selection.align = CharacterOptions.aligns_for(selection.role, selection.race).pick_random()
	if not _typed_name:
		_random_name()
	_refresh()


func _begin() -> void:
	_reserved = _save_names(app.session.catalog())
	if not _check_name():
		return
	selection.name = str(selection.name).strip_edges()
	app.start_game(CharacterOptions.spec(selection), seed_field.text.strip_edges())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_B: app.show_title()
			JOY_BUTTON_START: _begin()
			_: return
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ENTER, KEY_KP_ENTER:
				_begin()
			KEY_ESCAPE:
				app.show_title()
			_:
				return
	else:
		return
	get_viewport().set_input_as_handled()
