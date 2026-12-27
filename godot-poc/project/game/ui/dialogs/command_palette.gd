class_name CommandPalette
extends ModalCard
## Searchable command list. In "ui" mode it lists the curated catalog (with
## categories, keys and danger badges); in "extcmd" mode it answers
## NetHack's extended-command prompt from the live command list.

var screen: GameScreen
var mode := "ui"
var search: LineEdit
var list: VBoxContainer
var entries: Array = []
var _buttons: Array[Button] = []
var _selected := 0
var _category := "All"
var _categories: Dictionary = {}
var _summary: Label
var _scroll: ScrollContainer

const CATEGORY_ART := {
	"All": "book-of-the-dead", "Items": "inventory-action-icon", "Equipment": "armor-class-icon",
	"Magic": "spellbook-class-icon", "Dungeon": "stairs-down-action-icon",
	"Character": "lenses", "Game": "brass-lantern"
}

## Most recent first, shared across palette openings.
static var recent: Array[String] = []


const ROW_HEIGHT := 42
const ROW_GAP := 4


func setup(game_screen: GameScreen, p_mode: String) -> void:
	screen = game_screen
	mode = p_mode
	card_width = 960.0 if mode == "ui" else 790.0
	set_title("Commands" if mode == "ui" else "Extended command")
	search = LineEdit.new()
	search.placeholder_text = "Search by action, item or key…" if mode == "ui" else "Type a command name…"
	search.clear_button_enabled = true
	search.custom_minimum_size = Vector2(0, 46)
	search.text_changed.connect(_refresh)
	search.text_submitted.connect(func(_t: String) -> void: _run_selected())
	body.add_child(search)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	body.add_child(columns)
	if mode == "ui":
		var sidebar := VBoxContainer.new()
		sidebar.add_theme_constant_override("separation", 6)
		columns.add_child(sidebar)
		for category in ["All"] + CommandCatalog.CATEGORIES:
			var button := Button.new()
			button.text = str(category)
			button.name = str(category)
			button.custom_minimum_size = Vector2(192, 42)
			button.toggle_mode = true
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.pressed.connect(_pick_category.bind(category))
			UiTheme.icon_button(button, CATEGORY_ART[category], 26)
			sidebar.add_child(button)
			_categories[category] = button
	var well := PanelContainer.new()
	well.add_theme_stylebox_override("panel", UiTheme.inset_style(7))
	well.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(well)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	# Headings and actions share a baseline. Open on complete rows at
	# each scale so a clipped next action never looks like a choice.
	var fit := func() -> void:
		var rows := floori((get_viewport_rect().size.y - 254 + ROW_GAP) / (ROW_HEIGHT + ROW_GAP))
		_scroll.custom_minimum_size.y = clampi(rows, 7, 12) * (ROW_HEIGHT + ROW_GAP) - ROW_GAP
	ready.connect(fit)
	resized.connect(fit)
	well.add_child(_scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", ROW_GAP)
	_scroll.add_child(list)
	_summary = UiTheme.caption("", UiTheme.INK_DIM, 16)
	_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary.clip_text = true
	footer.add_child(_summary)
	add_footer_button("Cancel  Esc", _cancel)
	if mode == "extcmd":
		screen.state.extcmd_catalog_changed.connect(func() -> void: _refresh(search.text))
	_refresh("")


func _pick_category(category: String) -> void:
	_category = category
	search.text = ""
	_refresh("")
	if not GamepadRouter.active:
		search.grab_focus()


func _source() -> Array:
	if mode == "ui":
		if search.text.strip_edges() != "":
			# The curated catalog first, then any other extended command
			# NetHack offers that matches.
			var found := CommandCatalog.search(search.text)
			var covered := {}
			for command in found:
				covered[str(command.get("keys", "")).trim_prefix("#").trim_suffix("\n")] = true
			for command in _extended_matches(search.text):
				if not covered.has(str(command.label)):
					var copy: Dictionary = command.duplicate()
					copy["keys"] = "#" + str(command.keys)
					found.append(copy)
			return found
		if _category != "All":
			return CommandCatalog.COMMANDS.filter(func(command: Dictionary) -> bool: return command.cat == _category)
		var result := []
		# Actions for the hero's own square come first.
		# The hero's square, the squares around it (doors, shopkeepers...) and
		# lock follow-ups: everything the action bar offers, for pad and keys.
		var here: Array = CellActions.for_cell(screen.state, screen.state.map.hero)
		var locks: Array = screen.hud.action_bar.lock_actions
		# The lock follow-ups first; "Open door" would only repeat "locked".
		here = locks + here
		for action in CellActions.neighbour_actions(screen.state):
			if locks.is_empty() or action.id != "open":
				here.append(action)
		var risky := []
		var walls := []
		for action in here:
			if action.id == "rest" or action.get("disabled", false):
				continue
			var entry := {"id": "here-" + str(action.id), "label": action.label, "cat": "Available here", "key": readable_keys(str(action.get("command", action.keys))),
				"keys": action.keys, "danger": str(action.get("danger", "")), "action": action}
			if entry.danger != "":
				risky.append(entry)
			elif GamepadRouter.active and action.id in ["next-wall", "search-many"]:
				# Y opens the highlighted wall action. A separate press
				# confirms each walk or search. Never start one on open.
				if action.primary:
					walls.push_front(entry)
				else:
					walls.append(entry)
			else:
				result.append(entry)
		result = walls + result
		result.append_array(risky)
		for id in recent:
			for command in CommandCatalog.COMMANDS:
				if command.id == id:
					var copy: Dictionary = command.duplicate()
					copy["cat"] = "Recent"
					result.append(copy)
		for command in CommandCatalog.COMMANDS:
			result.append(command)
		return result
	return _extended_matches(search.text)


const WIZMODECMD := 0x4
const CMD_NOT_AVAILABLE := 0x10
const INTERNALCMD := 0x40


## NetHack's extended commands matching needle: exact name, then name
## prefix, then description. Wizard-mode, internal and unavailable
## commands and the one-character "#"/"?" entries are left out.
func _extended_matches(text: String) -> Array:
	var needle := text.strip_edges().to_lower().trim_prefix("#")
	var ranked := [[], [], []]
	for command in screen.state.extcmd_catalog:
		var name := str(command.get("name", ""))
		var desc := str(command.get("description", ""))
		if name.length() < 2 or int(command.get("flags", 0)) & (WIZMODECMD | CMD_NOT_AVAILABLE | INTERNALCMD):
			continue
		var entry := {"label": name, "desc": desc, "keys": name + "\n", "key": "#" + name}
		if needle == "" or name.to_lower().begins_with(needle):
			ranked[0 if name.to_lower() == needle else 1].append(entry)
		elif desc.to_lower().contains(needle):
			ranked[2].append(entry)
	return ranked[0] + ranked[1] + ranked[2]


func _refresh(_text: String) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	if not search.text.strip_edges().is_empty():
		_category = "All"
	for category in _categories:
		_categories[category].set_pressed_no_signal(category == _category)
	entries = _source()
	if mode == "ui" and not screen.state.form_can_kick:
		entries = entries.filter(func(c: Dictionary) -> bool: return c.get("id") != "kick" and c.get("keys") != "#kick\n")
	_scroll.scroll_vertical = 0
	if entries.is_empty():
		var empty := UiTheme.caption("No matching actions. Try another name or choose a category." if mode == "ui" else "Press Enter to send this name to NetHack.")
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.custom_minimum_size.y = 84
		list.add_child(empty)
	_buttons.clear()
	_selected = 0
	var last_cat := ""
	for i in entries.size():
		var command: Dictionary = entries[i]
		if mode == "ui" and search.text.strip_edges() == "" and str(command.get("cat", "")) != last_cat:
			last_cat = str(command.get("cat", ""))
			var heading := UiTheme.section(last_cat)
			heading.custom_minimum_size.y = ROW_HEIGHT
			heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			heading.add_theme_font_size_override("font_size", 16)
			list.add_child(heading)
		var button := Button.new()
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.custom_minimum_size = Vector2(0, ROW_HEIGHT)
		var danger := str(command.get("danger", ""))
		var color := UiTheme.BAD if danger == "serious" else (UiTheme.WARN if danger == "caution" else UiTheme.INK)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.text = str(command.label)
		button.tooltip_text = button.text
		button.clip_text = true
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.add_theme_font_size_override("font_size", 18)
		for style in ["font_color", "font_hover_color", "font_focus_color"]:
			button.add_theme_color_override(style, color)
		var desc := str(command.get("desc", ""))
		if desc != "":
			button.text += "   ·   " + desc
			button.tooltip_text = desc
		elif mode == "ui" and Motion.key_hints() and not GamepadRouter.active:
			var key := UiTheme.caption(str(command.get("key", "")), UiTheme.GOLD, 16)
			key.set_anchors_preset(Control.PRESET_FULL_RECT)
			key.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			key.offset_right = -14
			key.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(key)
		button.pressed.connect(_run.bind(command))
		button.focus_entered.connect(_focus_row.bind(i))
		list.add_child(button)
		_buttons.append(button)
	_summary.text = GamepadRouter.hint("↑ ↓ to browse   ·   Enter to choose", "D-pad to browse   ·   A to choose") if not entries.is_empty() else ""
	# Enter must never run a dangerous command by default.
	while _selected < entries.size() and str(entries[_selected].get("danger", "")) != "":
		_selected += 1
	if _selected == entries.size():
		_selected = -1
	# The host checks that this panel is still open before it focuses a
	# control. A command may already have opened a confirmation this frame.
	set_meta("safe_focus", _buttons[_selected] if GamepadRouter.active and _selected >= 0 else search)
	_highlight()
	# Search spans both columns. Down from it must lead to the actions
	# even when a category button is geometrically closer.
	if mode == "ui" and not _buttons.is_empty():
		var first := _buttons[maxi(_selected, 0)]
		search.focus_neighbor_bottom = search.get_path_to(first)
		for category in _categories:
			var tab: Button = _categories[category]
			tab.focus_neighbor_right = tab.get_path_to(first)
		for i in _buttons.size():
			var button := _buttons[i]
			button.focus_neighbor_left = button.get_path_to(_categories[_category])
			button.focus_neighbor_top = button.get_path_to(_buttons[i - 1] if i > 0 else search)
			if i + 1 < _buttons.size():
				button.focus_neighbor_bottom = button.get_path_to(_buttons[i + 1])


func _focus_row(index: int) -> void:
	_selected = index
	_highlight()


func _highlight() -> void:
	for i in _buttons.size():
		var button := _buttons[i]
		if i == _selected:
			button.add_theme_stylebox_override("normal", UiTheme.button_style(Color("163637"), Color(UiTheme.TEAL, 0.7)))
			if i > 0:
				_scroll.ensure_control_visible.call_deferred(button)
			else:
				_scroll.scroll_vertical = 0
		else:
			button.remove_theme_stylebox_override("normal")


func _run_selected() -> void:
	if mode == "extcmd" and entries.is_empty():
		screen.send_keys(search.text.strip_edges() + "\n")
		close()
		return
	if _selected >= 0 and _selected < entries.size():
		_run(entries[_selected])


## Keys as a player reads them: control characters as ^D, no newline.
static func readable_keys(keys: String) -> String:
	var out := ""
	for ch in keys.replace("\n", ""):
		var code := ch.unicode_at(0)
		out += ("^" + char(code + 64)) if code < 32 else ch
	return out


func _run(command: Dictionary) -> void:
	close()
	if mode == "extcmd":
		screen.send_keys(str(command["keys"]))
		return
	var id := str(command.get("id", ""))
	if id != "" and not id.begins_with("here-"):
		recent.erase(id)
		recent.push_front(id)
		if recent.size() > 6:
			recent.resize(6)
	# Callbacks are bound to the router: this palette is already closing.
	var router := screen.input_router
	if command.has("ui"):
		router.open_ui(str(command.ui))
	elif command.has("action"):
		# A square action runs like the action bar's (containers, travel...).
		screen.dialogs.confirm_action(command.action, router.run_cell_action.bind(screen.state.map.hero, command.action))
	elif id in ["pickup", "drop-many"]:
		screen.dialogs.open_ground(DialogHost.GroundMode.MANAGE if id == "drop-many" else DialogHost.GroundMode.PICK_UP)
	elif id in ["save", "quit"]:
		# Use the same NetHack confirmation as the pause menu.
		router.send_command(str(command["keys"]))
	elif id == "rest":
		router.send_rest(int(command.count))
	else:
		screen.dialogs.confirm_action(command, router.send_command.bind(str(command["keys"])))


func _cancel() -> void:
	if mode == "extcmd":
		screen.send_keycode(27)
	close()


func handle_key(event: InputEventKey) -> bool:
	if event.ctrl_pressed and event.keycode == KEY_F:
		search.grab_focus()
		search.select_all()
		return true
	if not search.has_focus() and event.keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		return false
	match event.keycode:
		KEY_ESCAPE:
			_cancel()
			return true
		KEY_DOWN:
			_selected = mini(_selected + 1, entries.size() - 1)
			_highlight()
			return true
		KEY_UP:
			_selected = maxi(_selected - 1, 0)
			_highlight()
			return true
	return false
