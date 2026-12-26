class_name LineDialog
extends ModalCard
## NetHack's getlin: a line of text (names, engravings, wishes, counts).

var screen: GameScreen
var field: LineEdit


func setup(game_screen: GameScreen, request: Dictionary) -> void:
	screen = game_screen
	card_width = 600.0
	_query = str(request.get("query", "")).strip_edges()
	var inscribing := _can_inscribe(_query)
	if inscribing:
		set_title(ItemText.sentence(_query.trim_prefix("What do you want to ").trim_suffix(" here?")))
	else:
		set_title(_query, hint_for(_query))
	if _query.to_lower().contains("want to pray"):
		body.add_child(UiTheme.caption(QuestionDialog.PRAYER_RISK, UiTheme.WARN, 19))
	# What just happened, for questions that follow a message.
	var recent := screen.state.messages.recent(1)
	var q := _query.to_lower()
	if not recent.is_empty() and not q.begins_with("for what do you wish") and not q.begins_with("what do you want to call ") and not q.begins_with("what do you want to name "):
		var context := Label.new()
		context.text = "\n".join(recent.map(func(e: Dictionary) -> String: return str(e.text)))
		context.theme_type_variation = "CaptionLabel"
		context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		context.custom_minimum_size = Vector2(560, 0)
		body.add_child(context)
	field = LineEdit.new()
	field.custom_minimum_size = Vector2(560, 46)
	field.max_length = 79
	field.placeholder_text = GamepadRouter.hint("Your inscription…" if inscribing else "Type here…", "")
	field.text_submitted.connect(func(_t: String) -> void: submit())
	body.add_child(field)
	_warning = Label.new()
	_warning.theme_type_variation = "CaptionLabel"
	_warning.add_theme_color_override("font_color", UiTheme.WARN)
	_warning.visible = false
	body.add_child(_warning)
	field.text_changed.connect(func(text: String) -> void:
		var plain := true
		for i in text.length():
			if text.unicode_at(i) < 32 or text.unicode_at(i) > 126:
				plain = false
		_warning.text = "Accents and special characters will be dropped."
		_warning.visible = not plain)
	if inscribing:
		var word := Button.new()
		word.text = "Elbereth"
		word.custom_minimum_size = Vector2(152, 44)
		word.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN | Control.SIZE_EXPAND
		word.pressed.connect(func() -> void:
			field.text = word.text
			field.caret_column = field.text.length()
			field.text_changed.emit(field.text)
			if not GamepadRouter.active:
				field.grab_focus())
		if GamepadRouter.active:
			body.add_child(word)
		else:
			footer.add_child(word)
	if GamepadRouter.active:
		_build_pad_keyboard()
	set_meta("safe_focus", _first_key if _first_key else field)
	if GamepadRouter.active:
		var type_key := UiTheme.caption("A  Select", UiTheme.TEAL, 18)
		type_key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		footer.add_child(type_key)
	add_footer_button("Cancel  Esc", _cancel)
	add_footer_button(GamepadRouter.hint("OK  Enter", "OK  Start"), submit, true)


var _first_key: Button
var _shift := false


## An optional word from the field guide. Appending to an existing
## inscription or marking a headstone would not have the same effect.
static func _can_inscribe(query: String) -> bool:
	var q := query.to_lower()
	if not q.ends_with(" here?"):
		return false
	for verb in ["write in", "engrave in", "burn into", "melt into", "scribble on", "scrawl on"]:
		if q.begins_with("what do you want to %s the " % verb):
			return true
	return false


## Pad players type with an on-screen keyboard (D-pad moves, A types).
func _build_pad_keyboard() -> void:
	var grid := GridContainer.new()
	grid.columns = 10
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	body.add_child(grid)
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 4)
	body.add_child(controls)
	var keys := "qwertyuiopasdfghjkl'zxcvbnm-.+1234567890"
	for key in keys.split("") + PackedStringArray(["Shift", "Space", "Del"]):
		var button := Button.new()
		button.text = key
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size = Vector2(44, 44)
		button.focus_mode = Control.FOCUS_ALL
		button.pressed.connect(_pad_key.bind(key, grid))
		if key.length() == 1:
			grid.add_child(button)
		else:
			controls.add_child(button)
		if _first_key == null:
			_first_key = button


func _pad_key(key: String, grid: GridContainer) -> void:
	match key:
		"Shift":
			_shift = not _shift
			for button in grid.get_children():
				if (button as Button).text.length() == 1:
					(button as Button).text = (button as Button).text.to_upper() if _shift else (button as Button).text.to_lower()
		"Space":
			field.text += " "
		"Del":
			field.text = field.text.substr(0, maxi(0, field.text.length() - 1))
		_:
			field.text += key.to_upper() if _shift else key
	field.caret_column = field.text.length()


var _query := ""
var _warning: Label


## A line of help for the common text prompts.
static func hint_for(query: String) -> String:
	# Syntax help only: what to type, never what is a good idea (no spoilers).
	var q := query.to_lower()
	if q.begins_with("for what do you wish"):
		return "Try a quantity and an item, like “2 blessed scrolls”."
	if _can_inscribe(query):
		return ""
	if q.contains("genocide"):
		return "Name a kind of creature (or a class letter, when asked for a class)."
	if q.begins_with("call ") or q.contains("name ") or q.contains(" name") or q.contains("what do you want to call"):
		return ""
	if q.contains("how many") or q.contains("count"):
		return "Type a number."
	if q.contains("what monster") or q.contains("what type of monster"):
		return "Name a kind of creature."
	return ""


func submit() -> void:
	if _closing:
		return
	var text := field.text.strip_edges()
	if text == "" and _query.to_lower().begins_with("for what do you wish"):
		# An empty answer would throw the wish away.
		field.placeholder_text = GamepadRouter.hint("Name your wish or press Esc to give it up", "Name your wish or press B to give it up")
		field.add_theme_color_override("font_placeholder_color", UiTheme.WARN)
		return
	var safe := ""
	for i in text.length():
		var code := text.unicode_at(i)
		if code >= 32 and code <= 126:
			safe += text[i]
	screen.send_keys(safe + "\n")
	close()


func _cancel() -> void:
	screen.send_keycode(27)
	close()


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		_cancel()
		return true
	return false
