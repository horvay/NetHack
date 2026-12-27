class_name RestCounter
extends HBoxContainer
## Change the duration without giving a text field the game's movement keys.

const PRESETS := [1, 5, 10, 20, 50, 100, 200, 500, 999]

var value := 20:
	set(turns):
		value = clampi(turns, 1, 999)
		if is_node_ready():
			_refresh()

var less := Button.new()
var count := Button.new()
var choices := PopupMenu.new()
var more := Button.new()


func _ready() -> void:
	custom_minimum_size = Vector2(102, 36)
	add_theme_constant_override("separation", 1)
	less.text = "−"
	more.text = "+"
	less.tooltip_text = "One less turn"
	more.tooltip_text = "One more turn"
	count.tooltip_text = "Choose how many turns to rest"
	for button in [less, count, more]:
		add_child(button)
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_size_override("font_size", 15 if button == count else 19)
		button.custom_minimum_size.x = 54 if button == count else 23
		for kind in ["normal", "hover", "pressed", "disabled"]:
			var box := button.get_theme_stylebox(kind).duplicate() as StyleBox
			box.content_margin_left = 1
			box.content_margin_right = 1
			button.add_theme_stylebox_override(kind, box)
	count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	less.pressed.connect(func() -> void: value -= 1)
	more.pressed.connect(func() -> void: value += 1)
	choices.theme = UiTheme.theme()
	add_child(choices)
	for n in PRESETS:
		choices.add_item(_turns(n), n)
	choices.id_pressed.connect(func(n: int) -> void: value = n)
	count.pressed.connect(_choose_duration)
	_refresh()


func _choose_duration() -> void:
	# Open above Rest so a second click on the count cannot pick 999.
	choices.reset_size()
	var anchor := (get_parent() as Control).get_screen_position()
	choices.popup(Rect2i(Vector2i(anchor) - Vector2i(0, choices.size.y + 8), Vector2i.ZERO))


func _turns(n: int) -> String:
	return "1 turn" if n == 1 else "%d turns" % n


func _refresh() -> void:
	count.text = _turns(value)
	less.disabled = value == 1
	more.disabled = value == 999


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			value += 5 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -5
			accept_event()
