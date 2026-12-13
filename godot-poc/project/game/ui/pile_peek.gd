class_name PilePeek
extends PanelContainer
## NetHack's "Things that are here" list. Click anywhere to manage the
## pile, or drag a known row straight to the pack or a shortcut.

var screen: GameScreen
var _list: VBoxContainer
var _scroll: ScrollContainer
var _title: Label
var _tip: Label
var _time_left := 0.0
var _hover := false


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	UiTheme.frame(self, 12, 16)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_right = -22
	offset_bottom = -180
	mouse_filter = Control.MOUSE_FILTER_STOP
	_hide()
	tooltip_text = "Click to choose what to pick up"
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	add_child(column)
	_title = UiTheme.caption("", UiTheme.GOLD, 17)
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.clip_text = true
	column.add_child(_title)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	_scroll.add_child(_list)
	_tip = UiTheme.caption("", UiTheme.TEAL, 15)
	column.add_child(_tip)
	mouse_entered.connect(func() -> void: _hover = true)
	mouse_exited.connect(func() -> void: _hover = false)
	screen.state.pile_shown.connect(_show_lines)
	screen.state.hero_moved.connect(func(_f: Vector2i, _t: Vector2i) -> void: _hide())
	screen.state.pile_changed.connect(func(cell: Vector2i) -> void:
		if cell == screen.state.map.hero:
			_hide())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_open()
		accept_event()


func _open() -> void:
	if screen.input_router.can_use_map_actions() and not screen.dialogs.owns_input():
		_hide()
		screen.dialogs.open_ground()


func _show_lines(lines: Array, feature: String = "") -> void:
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var items := screen.state.map.pile(screen.state.map.hero)
	var draggable := false
	if not items.is_empty():
		for item in items:
			_add_row(ItemText.display_name(item), item)
			draggable = draggable or int(item.get("objectId", 0)) > 0
	else:
		for line in lines:
			var message := str(line.get("text", "")).strip_edges()
			if message != "":
				_add_row(message)
	var count := _list.get_child_count()
	if count == 0:
		_hide()
		return
	_title.text = "At your feet  ·  %d %s" % [count, "stack" if count == 1 else "stacks"]
	tooltip_text = (feature + "\n" if feature != "" else "") + "Click to choose what to pick up"
	_tip.text = "Drag to Inventory or a quick slot" if draggable else "Click to choose what to pick up"
	_scroll.scroll_vertical = 0
	_hover = false
	_time_left = 5.0
	modulate.a = 0.0 if Motion.enabled() else 1.0
	show()
	fit()
	set_process(true)


func fit() -> void:
	if not visible:
		return
	var view := get_viewport_rect().size
	var height := view.y - 180 - screen.hud.minimap.get_global_rect().end.y - 102
	_scroll.custom_minimum_size.x = clampf(view.x * 0.24, 258.0, 340.0)
	_scroll.custom_minimum_size.y = minf(_list.get_combined_minimum_size().y, maxf(42.0, height))
	reset_size()
	position = view - size - Vector2(22, 180)


func _add_row(message: String, item: Dictionary = {}) -> void:
	var row := Button.new()
	row.focus_mode = Control.FOCUS_NONE
	row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.alignment = HORIZONTAL_ALIGNMENT_LEFT
	row.text = message
	row.tooltip_text = message
	row.clip_text = true
	row.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.custom_minimum_size.y = 36
	row.add_theme_font_size_override("font_size", 17)
	row.add_theme_constant_override("h_separation", 8)
	var style := UiTheme.inset_style(3)
	row.add_theme_stylebox_override("normal", style)
	row.pressed.connect(_open)
	if not item.is_empty():
		row.icon = ItemText.icon(item, screen.state)
		row.add_theme_constant_override("icon_max_width", 28)
		row.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var id := int(item.get("objectId", 0))
		if id > 0:
			row.set_meta("floor_id", id)
			row.set_drag_forwarding(start_drag.bind(screen, row, item), Callable(), Callable())
	_list.add_child(row)


## The single-stack Pick up button uses the same drag as these rows.
static func start_drag(_at: Vector2, game: GameScreen, source: Button, item: Dictionary) -> Variant:
	var data := {"hud_floor": true, "floor_id": int(item.get("objectId", 0)), "floor_item": item, "cell": game.state.map.hero}
	if not can_take(game, data):
		return null
	source.set_drag_preview(UiTheme.drag_preview(item, game.state))
	return data


static func can_take(game: GameScreen, data: Variant) -> bool:
	if not data is Dictionary or not data.has("hud_floor") or data.cell != game.state.map.hero \
			or not game.input_router.can_use_map_actions() or game.dialogs.owns_input():
		return false
	return int(data.floor_id) > 0 and game.state.map.pile(data.cell).any(
		func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == int(data.floor_id))


func _process(delta: float) -> void:
	if screen.dialogs.owns_input():
		hide()
		return
	if not visible:
		show()
		fit()
	if _hover or get_viewport().gui_is_dragging():
		_time_left = maxf(_time_left, 2.0)
	else:
		_time_left -= delta
	if _time_left <= 0.0:
		_hide()
	elif Motion.enabled():
		modulate.a = minf(modulate.a + delta * 8, minf(_time_left * 3.0, 1.0))
	else:
		modulate.a = 1.0


func _hide() -> void:
	hide()
	set_process(false)
