class_name StackAmount
extends HBoxContainer
## Count control for a real stack. Editing the number never sends a command.
## Each button is large enough to press without aiming at a spin box arrow.

signal value_changed(amount: int)

var minimum: Button
var maximum: Button
var field: LineEdit
var max_value := 1:
	set(limit):
		max_value = maxi(limit, 1)
		field.custom_minimum_size.x = maxf(50, 22 + str(max_value).length() * 11)
		value = mini(value, max_value)
var value := 1:
	set(amount):
		var previous := value
		value = clampi(amount, 1, max_value)
		_sync()
		if value != previous:
			value_changed.emit(value)


func _init() -> void:
	add_theme_constant_override("separation", 2)
	mouse_filter = Control.MOUSE_FILTER_STOP
	minimum = _button("−", "Move one fewer", -1)
	field = LineEdit.new()
	field.select_all_on_focus = true
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	field.expand_to_text_length = false
	field.max_length = 10
	field.tooltip_text = "Enter an amount"
	field.add_theme_font_size_override("font_size", 17)
	field.add_theme_constant_override("minimum_character_width", 2)
	field.text_changed.connect(_typed)
	field.text_submitted.connect(func(_text: String) -> void: field.release_focus())
	field.focus_exited.connect(_sync)
	add_child(field)
	maximum = _button("+", "Move one more", 1)
	max_value = 1


func _button(text: String, tip: String, step: int) -> Button:
	var button := Button.new()
	button.text = text
	button.tooltip_text = tip
	button.custom_minimum_size = Vector2(36, 36)
	button.focus_mode = Control.FOCUS_CLICK
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(func() -> void: value += step)
	add_child(button)
	return button


func _typed(text: String) -> void:
	if text.is_empty():
		return
	if not text.is_valid_int():
		_sync()
		return
	value = text.to_int()


func _sync() -> void:
	if field.text != str(value):
		field.text = str(value)
		field.caret_column = field.text.length()
	minimum.disabled = value <= 1
	maximum.disabled = value >= max_value
	field.add_theme_color_override("font_color", UiTheme.TEAL if value < max_value else UiTheme.INK)
