class_name HelpScreen
extends ModalCard
## The field guide: how to play, every control, what the screen is showing,
## and the survival lore new heroes learn the hard way.

const BASICS := [
	["stairs", "Find the stairs down", "Walk onto the stairs, then choose Go down."],
	["secrets", "No exits in sight?", "Search beside walls. Gold marks show attempts. You can try again."],
	["doorways", "Through a doorway", "Step straight in and out. Turn once you’re clear."],
]
const PAGES := [
	["Basics", "Walk, right-click, inspect, actions here, hidden doors, secret passages"],
	["Pack", "Equip, dragging and dropping, shortcuts, pin, swap letters, pick up, amounts, aim"],
	["Controls", "Mouse, keyboard, controller, gamepad, movement, direction, arrows, run, pause, A, RT, trigger, shortcuts, keys, quick items"],
	["Map", "Stairs down, stairs up, passage, known trap, bear trap, stuck, web, pit, struggle, item pile, stacks, searched wall, rings, pet, peaceful, hostile, pan, zoom, overview, route, memory"],
	["Survival", "Food, healing, attack, danger, potion, scroll, wand, shop, Elbereth, survival"],
]

var screen: GameScreen
var _basics: VBoxContainer
var _legend := FieldLegend.new()
var _reference := FieldReference.new()
var _device_hint: Label
var _pad := false
var _tabs: HBoxContainer
var _scroll: ScrollContainer
var _manual: TextEdit
var _manual_bar: HBoxContainer
var _sections: OptionButton
var _matches: Label
var _search: LineEdit
var _page := 0


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	card_width = 940.0
	set_title("Field guide")
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 6)
	body.add_child(_tabs)
	for i in PAGES.size() + 1:
		var button := Button.new()
		button.text = PAGES[i][0] if i < PAGES.size() else "Manual"
		button.custom_minimum_size = Vector2(0, 42)
		button.focus_mode = Control.FOCUS_ALL
		button.pressed.connect(_show.bind(i))
		button.focus_entered.connect(_browse.bind(i))
		_tabs.add_child(button)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.add_child(spacer)
	_search = LineEdit.new()
	_search.placeholder_text = "Search the guide…"
	_search.custom_minimum_size = Vector2(228, 40)
	_search.text_submitted.connect(_find)
	_tabs.add_child(_search)
	var scroll := ScrollContainer.new()
	_scroll = scroll
	fit_height(scroll, 560, 230)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_manual = TextEdit.new()
	_manual.editable = false
	fit_height(_manual, 560, 274)
	_manual.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_manual.add_theme_font_override("font", UiTheme.body_font())
	_manual.add_theme_font_size_override("font_size", 18)
	_manual.add_theme_color_override("font_readonly_color", UiTheme.INK)
	_manual.add_theme_stylebox_override("read_only", UiTheme.panel_style(Color("0b0c11"), Color(1, 1, 1, 0.06), 6, 1, 0))
	_manual.add_theme_color_override("search_result_color", Color(UiTheme.GOLD, 0.35))
	_manual.add_theme_color_override("search_result_border_color", UiTheme.GOLD)
	_manual.add_theme_color_override("selection_color", Color(UiTheme.GOLD, 0.45))
	_manual.visible = false
	# Manual tools: jump to a section, and where the search is.
	_manual_bar = HBoxContainer.new()
	_manual_bar.add_theme_constant_override("separation", 10)
	_manual_bar.visible = false
	body.add_child(_manual_bar)
	_sections = OptionButton.new()
	_sections.custom_minimum_size = Vector2(520, 38)
	_sections.fit_to_longest_item = false
	_sections.item_selected.connect(func(index: int) -> void:
		var line := _sections.get_item_id(index)
		_manual.set_caret_line(line)
		_manual.set_line_as_first_visible(line))
	_manual_bar.add_child(_sections)
	_matches = Label.new()
	_matches.theme_type_variation = "CaptionLabel"
	_manual_bar.add_child(_matches)
	body.add_child(_manual)
	scroll.add_child(_reference)
	_pad = GamepadRouter.active
	_basics = _build_basics()
	scroll.add_child(_basics)
	scroll.add_child(_legend)
	add_footer_button("Close  Esc", close, true)
	_show(0)


func _controls() -> String:
	return GamepadRouter.hint("Click to walk    ·    Right-click for actions    ·    Click your hero for actions here",
			"Left stick  Move    ·    A  Marked action    ·    L3  My tile    ·    Y  Commands")


func _process(_delta: float) -> void:
	if _pad == GamepadRouter.active or _closing:
		return
	_pad = GamepadRouter.active
	_device_hint.text = _controls()
	footer.get_child(-1).text = GamepadRouter.hint("Close  Esc", "Close  B")
	_legend.relabel()
	if _page in [1, 2]:
		_show(_page)


func _browse(index: int) -> void:
	if GamepadRouter.active and _page != index:
		_show(index)


func _build_basics() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
	var top := UiTheme.caption(_controls(), UiTheme.TEAL, 19)
	_device_hint = top
	top.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.custom_minimum_size.y = 44
	page.add_child(top)
	for example in BASICS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 28)
		var pictures := CenterContainer.new()
		pictures.custom_minimum_size = Vector2(304, 0)
		if example[0] == "stairs":
			var photo := TextureRect.new()
			photo.texture = preload("res://assets/guide/stairs.png")
			photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			photo.custom_minimum_size = Vector2(160, 120)
			pictures.add_child(photo)
		else:
			var pair := FieldPhotos.new()
			pair.show_pair(example[0], 136)
			pictures.add_child(pair)
		row.add_child(pictures)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		words.add_theme_constant_override("separation", 6)
		var title := UiTheme.caption(example[1], UiTheme.GOLD, 23)
		title.add_theme_font_override("font", UiTheme.bold_font())
		words.add_child(title)
		var detail := UiTheme.caption(example[2], UiTheme.INK, 20)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(detail)
		row.add_child(words)
		page.add_child(HSeparator.new())
		page.add_child(row)
	var foot := UiTheme.caption("The dungeon waits for you to act. Death is permanent.", UiTheme.INK_DIM, 18)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.custom_minimum_size.y = 42
	page.add_child(foot)
	return page


func _show(index: int, section := 0) -> void:
	_page = index
	var manual := index >= PAGES.size()
	_scroll.visible = not manual
	_scroll.scroll_vertical = 0
	_basics.visible = index == 0
	_legend.visible = index == 3
	_reference.visible = index in [1, 2, 4]
	_manual.visible = manual
	_manual_bar.visible = manual
	if manual:
		if _manual.text == "":
			# NetHack's Guidebook, reflowed by tools/clean_guidebook.py.
			_manual.text = FileAccess.get_file_as_string("res://assets/text/manual.txt")
			var heading := RegEx.create_from_string("^(\\d+)(\\.\\d+)?\\.\\s\\s(\\S.*)$")
			for line in _manual.get_line_count():
				var found := heading.search(_manual.get_line(line))
				if found:
					var sub := found.get_string(2) != ""
					_sections.add_item(("      " if sub else "") + _manual.get_line(line), line)
	elif _reference.visible:
		_reference.show_page(index, section)
	for i in PAGES.size() + 1:
		var button: Button = _tabs.get_child(i)
		if i == index:
			button.add_theme_stylebox_override("normal", UiTheme.button_style(Color("2c2414"), Color(UiTheme.GOLD, 0.85), 6))
		else:
			button.remove_theme_stylebox_override("normal")


## Enter in the search box: in the manual, jump to the next match; on the
## guide pages, open the first page that mentions the words.
func _find(query: String) -> void:
	var needle := query.strip_edges()
	if needle == "":
		return
	if _page < PAGES.size():
		for example in BASICS:
			if needle.to_lower() in " ".join(example.slice(1)).to_lower():
				_show(0)
				return
		for i in PAGES.size():
			if str(PAGES[i][1]).to_lower().contains(needle.to_lower()):
				_show(i)
				return
		var match_page := FieldReference.find_page(needle.to_lower())
		if match_page.x >= 0:
			_show(match_page.x, match_page.y)
			return
		_show(PAGES.size())
	var from_line := _manual.get_caret_line()
	var from_col := _manual.get_caret_column() + 1
	if from_col > _manual.get_line(from_line).length():
		from_line = (from_line + 1) % maxi(1, _manual.get_line_count())
		from_col = 0
	var found := _manual.search(needle, 0, from_line, from_col)
	if found.x < 0:
		found = _manual.search(needle, 0, 0, 0)
	_manual.set_search_text(needle)
	_count_matches(needle, found)
	if found.x >= 0:
		_manual.select(found.y, found.x, found.y, found.x + needle.length())
		_manual.set_caret_line(found.y)
		_manual.set_caret_column(found.x)
		_manual.center_viewport_to_caret()


## "3 of 17 matches" for the search in the manual.
func _count_matches(needle: String, current: Vector2i) -> void:
	var total := 0
	var index := 0
	var lower := needle.to_lower()
	for line in _manual.get_line_count():
		var text := _manual.get_line(line).to_lower()
		var at := text.find(lower)
		while at >= 0:
			total += 1
			if line == current.y and at == current.x:
				index = total
			at = text.find(lower, at + 1)
	_matches.text = ("%d of %d %s" % [index, total, "match" if total == 1 else "matches"]) if total > 0 else "No matches"
	# Keep the section list on the section the match is in.
	for i in range(_sections.item_count - 1, -1, -1):
		if _sections.get_item_id(i) <= current.y:
			_sections.select(i)
			break


func handle_key(event: InputEventKey) -> bool:
	if _search.has_focus():
		if event.keycode == KEY_ESCAPE:
			_search.release_focus()
			return true
		return false
	match event.keycode:
		KEY_ESCAPE:
			close()
			return true
		KEY_LEFT, KEY_RIGHT:
			if not (get_viewport().gui_get_focus_owner() is OptionButton):
				_show(clampi(_page + (1 if event.keycode == KEY_RIGHT else -1), 0, PAGES.size()))
				return true
	return false
