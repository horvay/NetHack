class_name ContextMenu
extends Control
## The same menu opens from a right click, the hero or the Here button.

signal closed

var screen: GameScreen
var cell: Vector2i
var _panel: PanelContainer
var _buttons: Array[Button] = []
var _at: Vector2
var _scroll: ScrollContainer
var _list: VBoxContainer


func setup(game_screen: GameScreen, p_cell: Vector2i, actions: Array[Dictionary], at: Vector2) -> void:
	screen = game_screen
	cell = p_cell
	_at = at
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiTheme.theme()
	_panel = PanelContainer.new()
	UiTheme.frame(_panel, 14)
	add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	_panel.add_child(column)
	var info := CellDescriber.describe(screen.state, cell)
	var title := UiTheme.caption(str(info.get("title", "")), UiTheme.GOLD, 20)
	title.add_theme_font_override("font", UiTheme.bold_font())
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	for line in info.get("lines", []):
		var detail := UiTheme.caption(line)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.max_lines_visible = 3
		detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		column.add_child(detail)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	column.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	_scroll.add_child(_list)
	if cell == screen.state.map.hero:
		actions.append({"id": "inventory", "label": "Pack & equipment", "primary": false, "keys": "i"})
	# Keep a safe first choice and put risky alternatives last. The menu
	# order is separate from the controller's one-button default action.
	actions.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _priority(a) < _priority(b))
	for i in actions.size():
		var action: Dictionary = actions[i]
		var button := Button.new()
		button.set_meta("action", action.id)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 40)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var number := "%d    " % (i + 1) if i < 9 and Motion.key_hints() and not GamepadRouter.active else ""
		button.text = number + str(action.label)
		var danger := str(action.get("danger", ""))
		if danger != "":
			button.add_theme_color_override("font_color", UiTheme.BAD if danger == "serious" else UiTheme.WARN)
			button.tooltip_text = "Asks first" if Motion.confirm_dangerous() else ""
		elif i == 0:
			UiTheme.accent_button(button, UiTheme.TEAL)
		button.pressed.connect(_run.bind(action))
		_list.add_child(button)
		_buttons.append(button)
	var cancel := Button.new()
	cancel.text = GamepadRouter.hint("Close  Esc", "Close  B")
	cancel.focus_mode = Control.FOCUS_ALL
	cancel.custom_minimum_size.y = 36
	cancel.pressed.connect(close)
	column.add_child(cancel)
	if _buttons.size() and _priority(actions[0]) == 3:
		set_meta("safe_focus", cancel)
	resized.connect(_place)
	_list.minimum_size_changed.connect(_place, CONNECT_DEFERRED)


static func _priority(action: Dictionary) -> int:
	if str(action.get("danger", "")) != "":
		return 3
	if action.primary or action.id == "step":
		return 0
	if action.id == "look-here":
		return 1
	return 2


func _ready() -> void:
	_place()
	_place.call_deferred()
	_panel.modulate.a = 0.0
	_panel.create_tween().tween_property(_panel, "modulate:a", 1.0, 0.1)


func _place() -> void:
	if not is_inside_tree():
		return
	var view := get_viewport_rect().size
	var height := minf(_list.get_combined_minimum_size().y, view.y - 216.0)
	_scroll.custom_minimum_size = Vector2(346, height)
	_panel.reset_size()
	var gap := 16.0 * screen.world.camera.zoom.x + 10.0
	# Favor the side away from the hero. Where the pointer is close to
	# the edge, clear both the selected square and the hero if possible.
	var hero := screen.world.screen_of_cell(screen.state.map.hero)
	var point := screen.world.screen_of_cell(cell)
	var outer_left := minf(_at.x, point.x) - _panel.size.x - gap
	var outer_right := maxf(_at.x, point.x) + gap
	var left := minf(outer_left, hero.x - _panel.size.x - gap)
	var right := maxf(outer_right, hero.x + gap)
	var limit := maxf(12.0, view.x - _panel.size.x - 12.0)
	var x := right if right <= limit and (point.x >= hero.x or left < 12) else left
	if x < 12 and right > limit:
		x = outer_right if outer_right <= limit else outer_left
	var y := clampf(_at.y - 24, 12, maxf(12, view.y - _panel.size.y - 126))
	_panel.position = Vector2(clampf(x, 12.0, limit), y)


func _run(action: Dictionary) -> void:
	close()
	screen.dialogs.confirm_action(action, screen.input_router.run_cell_action.bind(cell, action))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if not _panel.get_global_rect().has_point(event.global_position):
			close()
			accept_event()


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	var index := int(event.keycode - KEY_1)
	if index >= 0 and index < mini(9, _buttons.size()):
		_buttons[index].pressed.emit()
		return true
	# The arrows, Tab, Enter and Space go on to the focused row; any other
	# key is swallowed so it never runs as a command behind the menu.
	if InputRouter.is_navigation(event) or event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		return false
	return true


func close() -> void:
	if is_queued_for_deletion():
		return
	closed.emit()
	queue_free()
