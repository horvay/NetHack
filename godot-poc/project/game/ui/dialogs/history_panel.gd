class_name HistoryPanel
extends ModalCard
## Every message of the run, grouped by turn: searchable, filterable by
## kind, selectable and copyable. Also keeps what the plain feed doesn't:
## the opening lore and every question NetHack asked.

const FILTERS := [["all", "All"], ["combat", "Combat"], ["danger", "Danger"], ["loot", "Loot"],
	["magic", "Magic"], ["speech", "Speech"], ["question", "Questions"], ["lore", "Lore"]]

var screen: GameScreen
var search: LineEdit
var text: RichTextLabel
var scroll: ScrollContainer
var filter := "all"
var _chips: HBoxContainer
var _shown := PackedStringArray()
var _copy_button: Button
var _count: Label


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	card_width = 900.0
	set_title("Message history")
	body.add_theme_constant_override("separation", 10)
	search = LineEdit.new()
	search.placeholder_text = "Search messages, questions and lore…"
	search.clear_button_enabled = true
	search.tooltip_text = "Search this run   ·   Ctrl+F"
	search.custom_minimum_size = Vector2(0, 42)
	search.text_changed.connect(func(_t: String) -> void: _render())
	body.add_child(search)
	_chips = HBoxContainer.new()
	_chips.add_theme_constant_override("separation", 6)
	body.add_child(_chips)
	for spec in FILTERS:
		var chip := Button.new()
		chip.text = spec[1]
		chip.toggle_mode = true
		chip.focus_mode = Control.FOCUS_ALL
		chip.custom_minimum_size = Vector2(0, 34)
		chip.button_pressed = spec[0] == filter
		chip.pressed.connect(func() -> void:
			filter = spec[0]
			for other in _chips.get_children():
				(other as Button).button_pressed = other == chip
			_render())
		_chips.add_child(chip)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fit_height(scroll, 560, 304)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiTheme.inset_style(12))
	body.add_child(panel)
	panel.add_child(scroll)
	text = RichTextLabel.new()
	text.bbcode_enabled = true
	text.fit_content = true
	# Drag to select, Ctrl+C or right-click to copy.
	text.selection_enabled = true
	text.context_menu_enabled = true
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("line_separation", 4)
	text.add_theme_font_override("normal_font", UiTheme.body_font())
	text.add_theme_font_override("bold_font", UiTheme.bold_font())
	text.add_theme_font_override("italics_font", UiTheme.italic_font())
	text.add_theme_font_size_override("normal_font_size", 18)
	text.add_theme_font_size_override("bold_font_size", 15)
	text.add_theme_font_size_override("italics_font_size", 18)
	text.add_theme_color_override("default_color", UiTheme.INK)
	scroll.add_child(text)
	_count = UiTheme.caption("")
	_count.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_count)
	add_footer_button("Latest", _latest)
	_copy_button = add_footer_button("Copy shown", _copy)
	set_meta("safe_focus", add_footer_button("Close  Esc", close, true))
	_render()


func _ready() -> void:
	super._ready()
	await get_tree().process_frame
	_latest()


func _latest() -> void:
	scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_F and event.ctrl_pressed:
		search.grab_focus()
		search.select_all()
		return true
	if search.has_focus() and event.keycode == KEY_ESCAPE:
		search.release_focus()
		return true
	if event.keycode in [KEY_PAGEUP, KEY_PAGEDOWN]:
		scroll.scroll_vertical += int(scroll.size.y * 0.9) * (-1 if event.keycode == KEY_PAGEUP else 1)
		return true
	if not search.has_focus() and event.keycode in [KEY_HOME, KEY_END]:
		if event.keycode == KEY_END:
			_latest()
		else:
			scroll.scroll_vertical = 0
		return true
	return false


func _render() -> void:
	var needle := search.text.strip_edges().to_lower()
	var out := PackedStringArray()
	_shown = PackedStringArray()
	var last_turn := -999
	for entry in screen.state.messages.entries:
		if needle != "" and not str(entry.text).to_lower().contains(needle):
			continue
		if filter != "all" and str(entry.get("category", "info")) != filter:
			continue
		if int(entry.turn) != last_turn:
			last_turn = int(entry.turn)
			if not out.is_empty():
				out.append("")
			var heading := "TURN %d" % last_turn if last_turn > 0 else "PROLOGUE"
			out.append("[color=#f1c579][b]%s[/b][/color]" % heading)
		var line := UiTheme.highlight_matches(str(entry.text), needle)
		var category := str(entry.get("category", "info"))
		match category:
			"question":
				line = "[color=#a6dad3]?  %s[/color]" % line
			"lore":
				line = "[i][color=#dacba8]%s[/color][/i]" % line
			_:
				var color := UiTheme.BAD.lightened(0.15) if entry.urgent else MessageLog.category_color(category)
				line = "[color=#%s]%s[/color]" % [color.to_html(false), line]
		out.append(line)
		_shown.append(str(entry.text))
	text.text = "\n".join(out) if not out.is_empty() else "[color=#afbdc0]No entries match. Try another category or clear the search.[/color]"
	_count.text = "%d %s" % [_shown.size(), "entry" if _shown.size() == 1 else "entries"]
	_copy_button.disabled = _shown.is_empty()
	_copy_button.text = "Copy shown"
	scroll.scroll_vertical = 0


## Copies the selection if there is one, else every message shown.
func _copy() -> void:
	var selected := text.get_selected_text()
	DisplayServer.clipboard_set(selected if selected != "" else "\n".join(_shown))
	_copy_button.text = "Copied"
