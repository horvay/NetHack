class_name CodexScreen
extends DocumentCard
## NetHack's discoveries (\ and `) as a codex: filter by object class,
## each discovery a card with its art, its name and the appearance it is
## known by ("runed dagger"), a mark for what the hero knew from the start
## (NetHack's "*"), and names the player gave ("called …"). Only what the
## discoveries list says. Any key or Esc closes it, as NetHack's window.

## NetHack's class headings and their map symbols (for the art).
const CLASS_SYMBOLS := {"weapons": ")", "armor": "[", "rings": "=", "amulets": "\"", "tools": "(", "comestibles": "%",
	"potions": "!", "scrolls": "?", "spellbooks": "+", "wands": "/", "coins": "$", "gems/stones": "*", "gems": "*",
	"boulders/statues": "`", "iron balls": "0", "chains": "_", "venoms": ".", "unique items": "(", "artifacts": ")"}

var screen: GameScreen
var groups: Array = []  # [{heading, symbol, entries: [{name, appearance, called, preknown, raw}]}]
const CATEGORY_ART := {
	")": "weapon-class-icon", "[": "armor-class-icon", "=": "ring-class-icon",
	"\"": "amulet-class-icon", "(": "tool-class-icon", "%": "food-class-icon",
	"!": "potion-class-icon", "?": "scroll-class-icon", "+": "spellbook-class-icon",
	"/": "wand-class-icon", "$": "gold-piece", "*": "gem-class-icon"
}

var search: LineEdit
var _classes: ScrollContainer
var _buttons: Array[Button] = []
var _category := -1
var _scroll: ScrollContainer
var _grid: GridContainer
var _none: Label
var _summary: Label


static func recognises(lines: Array) -> bool:
	if lines.is_empty():
		return false
	# \ "Discoveries, by order…"; ` "Discovered weapons…", or a class heading
	# first ("Unique items or Relics", "Artifacts").
	var first := str(lines[0].get("text", "")).strip_edges()
	return first.begins_with("Discoveries") or first.begins_with("Discovered ") or first in ["Unique items or Relics", "Unique items", "Relics", "Artifacts"]


func setup(game_screen: GameScreen, lines: Array) -> void:
	screen = game_screen
	_parse(lines)
	card_width = 1260.0
	var count := 0
	for g in groups:
		count += (g.entries as Array).size()
	set_title("Discoveries")
	_build(count)
	var close_button := add_footer_button("Close  Esc", close)
	set_meta("safe_focus", close_button)


func _parse(lines: Array) -> void:
	var current: Dictionary = {}
	var entry_re := RegEx.create_from_string("^(\\*\\s*)?(.+?)(?:\\s+\\((.+)\\))?$")
	for line in lines.slice(1):
		var text := str(line.get("text", "")).strip_edges()
		if text == "":
			continue
		var heading := text.to_lower()
		if int(line.get("attr", 0)) != 0 or CLASS_SYMBOLS.has(heading):
			current = {"heading": text, "symbol": str(CLASS_SYMBOLS.get(heading, "")), "entries": []}
			groups.append(current)
			continue
		if current.is_empty():
			continue
		var m := entry_re.search(text)
		if m == null:
			continue
		var name := m.get_string(2)
		var called := ""
		var cm := RegEx.create_from_string("^(.+?) called (.+)$").search(name)
		if cm:
			called = cm.get_string(2)
		(current.entries as Array).append({"name": name, "appearance": m.get_string(3), "called": called,
			"preknown": m.get_string(1) != "", "raw": text})


func _build(count: int) -> void:
	if count == 0:
		set_title("Discoveries", "Identified objects and names you give them will appear here.")
		return
	search = LineEdit.new()
	_classes = ScrollContainer.new()
	_scroll = ScrollContainer.new()
	_grid = GridContainer.new()
	search.placeholder_text = "Search names or appearances…"
	search.clear_button_enabled = true
	search.custom_minimum_size.y = 44
	search.text_changed.connect(_filter)
	body.add_child(search)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	body.add_child(row)
	_classes.custom_minimum_size.x = 224
	_classes.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_classes.follow_focus = true
	row.add_child(_classes)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	_classes.add_child(list)
	for i in range(-1, groups.size()):
		var button := Button.new()
		var label := "All" if i == -1 else str(groups[i].heading)
		var total := count if i == -1 else (groups[i].entries as Array).size()
		button.text = "%s  ·  %d" % [label, total]
		button.tooltip_text = button.text
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.toggle_mode = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 45
		UiTheme.icon_button(button, "inventory-action-icon" if i == -1 else CATEGORY_ART.get(groups[i].symbol, "crystal-ball"), 30)
		button.pressed.connect(_select.bind(i))
		list.add_child(button)
		_buttons.append(button)
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fit_height(_scroll, 548, 240)
	row.add_child(_scroll)
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 9)
	_grid.add_theme_constant_override("v_separation", 8)
	_scroll.add_child(_grid)
	_scroll.resized.connect(func() -> void: _grid.columns = 3 if _scroll.size.x >= 890 else 2)
	_none = UiTheme.caption("No matches in this category.", UiTheme.INK_DIM, 18)
	_scroll.add_child(_none)
	_summary = UiTheme.caption("")
	_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_summary)
	footer.add_child(UiTheme.caption("✦  Known from the start     ", UiTheme.GOLD))
	for i in groups.size():
		for entry in groups[i].entries:
			var panel := _card(entry, str(groups[i].symbol))
			panel.set_meta("class_index", i)
			_grid.add_child(panel)
	_select(-1)


func _select(index: int) -> void:
	_category = index
	for i in _buttons.size():
		_buttons[i].set_pressed_no_signal(i == index + 1)
	if _classes.is_inside_tree():
		_classes.ensure_control_visible(_buttons[index + 1])
	_filter(search.text)


func _filter(query: String) -> void:
	var terms := query.strip_edges().to_lower().split(" ", false)
	var shown := 0
	for panel in _grid.get_children():
		var matches: bool = _category == -1 or _category == int(panel.get_meta("class_index"))
		var raw := str(panel.get_meta("entry").raw).to_lower()
		for term in terms:
			matches = matches and raw.contains(term)
		panel.visible = matches
		shown += int(matches)
	_grid.visible = shown != 0
	_none.visible = shown == 0
	_scroll.scroll_vertical = 0
	_summary.text = "%d of %d known objects" % [shown, _grid.get_child_count()]


func _card(entry: Dictionary, symbol: String) -> Control:
	var panel := PanelContainer.new()
	panel.name = "Disc_%s" % str(entry.name).replace(" ", "_")
	panel.set_meta("entry", entry)
	panel.custom_minimum_size = Vector2(236, 74)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := UiTheme.panel_style(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.1), 10, 1, 0)
	style.content_margin_left = 8
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	panel.add_child(line)
	var icon := TextureRect.new()
	icon.name = "ItemArt"
	icon.custom_minimum_size = Vector2(44, 44)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var resolver := TileResolver.shared()
	var called := str(entry.called) != ""
	# A type only #called by the player: its appearance's art; else its own.
	var cell := {"char": symbol if symbol != "" else " ", "semanticKind": "object", "semanticKnown": not called,
		"semanticName": str(entry.name) if not called else "", "semanticAppearance": str(entry.appearance)}
	# Discoveries says "spellbook of sleep" where the inventory reports
	# "sleep". Try the shorter public name with its class still attached.
	if called and cell.semanticAppearance == "":
		cell.semanticAppearance = str(entry.name).get_slice(" called ", 0)
	var id := resolver.asset_for_cell(cell)
	if not called and id == TileResolver.CLASS_FALLBACK_ASSETS.get(symbol, "") and TileResolver.CLASS_NAMES.has(symbol):
		var prefix := str(TileResolver.CLASS_NAMES[symbol]) + " of "
		if str(entry.name).begins_with(prefix):
			cell.semanticName = str(entry.name).trim_prefix(prefix)
			id = resolver.asset_for_cell(cell)
	if id != "":
		icon.texture = resolver.texture(id)
	line.add_child(icon)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 1)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(words)
	var title := Label.new()
	title.text = str(entry.name).substr(0, 1).to_upper() + str(entry.name).substr(1)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_override("font", UiTheme.bold_font())
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", UiTheme.GOLD if called else UiTheme.INK)
	words.add_child(title)
	var sub := Label.new()
	var bits: Array = []
	if str(entry.appearance) != "":
		bits.append(str(entry.appearance))
	if bool(entry.preknown):
		line.add_child(UiTheme.caption("✦", UiTheme.GOLD, 17))
	sub.text = "   ·   ".join(bits)
	sub.add_theme_font_size_override("font_size", 15)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.visible = not bits.is_empty()
	sub.add_theme_color_override("font_color", UiTheme.INK_DIM)
	words.add_child(sub)
	return panel


func handle_key(event: InputEventKey) -> bool:
	if _buttons.is_empty() or event.keycode == KEY_ESCAPE:
		return super(event)
	if event.ctrl_pressed and event.keycode == KEY_F:
		search.grab_focus()
		search.select_all()
		return true
	if search.has_focus():
		return false
	# Tab and arrows move between classes. Other keys close NetHack's
	# window as usual, unless the player is typing in the search field.
	if event.pressed and event.keycode in [KEY_TAB, KEY_LEFT, KEY_RIGHT]:
		var step := -1 if event.keycode == KEY_LEFT or event.shift_pressed else 1
		_select(wrapi(_category + step, -1, groups.size()))
		_buttons[_category + 1].grab_focus()
		return true
	if event.keycode in [KEY_UP, KEY_DOWN, KEY_ENTER, KEY_KP_ENTER] and get_viewport().gui_get_focus_owner() in _buttons:
		return false
	return super(event)
