class_name MenuDialog
extends ModalCard
## NetHack menus (select_menu). PICK_NONE shows information, PICK_ONE picks
## on click, PICK_ANY toggles rows with optional counts and confirms. Item
## rows show art. Classic keys: letters toggle/pick, digits build a count,
## Enter confirms, Esc cancels. Long menus get a search box.

const PICK_NONE := 0
const PICK_ONE := 1
const PICK_ANY := 2

var screen: GameScreen
var request: Dictionary
var how := 0
var rows: Array[ItemRow] = []
## selector -> count (-1 = all)
var picks: Dictionary = {}
var search: LineEdit
var transfer := false
var _pickup := false
var _cancel_button: Button
var _pay_hint: Label
## A shopkeeper's "Pay for which items?" bill: rows carry prices.
var paying := false
var _pending_count := ""
var _list: VBoxContainer
var _summary: Label
var _confirm_button: Button

const TRANSFER_HEADINGS := {
	"ground.pickup": ["Pick up", "From the floor into your pack"],
	"container.takeOut": ["Take out", "From the container into your pack"],
	"container.putIn": ["Put in", "From your pack into the container"],
	"drop": ["Drop", "From your pack onto the floor"],
}


func setup(game_screen: GameScreen, p_request: Dictionary) -> void:
	screen = game_screen
	request = p_request
	how = int(request.get("how", 0))
	var items: Array = request.get("items", [])
	card_width = 700.0
	var prompt := str(request.get("prompt", "")).strip_edges()
	if prompt == "":
		# ? or * at "What do you want to eat?": NetHack titles that item
		# list with nothing; the question it came from says what it's for.
		var asked := screen.state.last_question().get_slice("[", 0).strip_edges()
		if how == PICK_ONE and asked.to_lower().begins_with("what do you want to"):
			prompt = asked
		else:
			prompt = "Choose" if how != PICK_NONE else "Information"
	var hint := ""
	match how:
		PICK_ONE:
			hint = "Click a choice or press its letter."
		PICK_ANY:
			hint = "Select any number, then confirm."
	var purpose := str(request.get("purpose", ""))
	var lower_prompt := prompt.to_lower()
	# NetHack's options menu: picking toggles each option (or asks for its
	# value); counts mean nothing there.
	var options_menu := lower_prompt.begins_with("set what options")
	if lower_prompt.begins_with("loot which"):
		hint = "Pick the containers to open, then confirm."
	if options_menu:
		hint = "Select options to change, then confirm."
	var transfer_key := purpose if TRANSFER_HEADINGS.has(purpose) else ("drop" if lower_prompt.contains("drop") and not lower_prompt.contains("type") and how == PICK_ANY else "")
	transfer = transfer_key != "" and how == PICK_ANY
	_pickup = transfer and transfer_key == "ground.pickup"
	paying = how == PICK_ANY and lower_prompt.begins_with("pay for which")
	if paying:
		card_width = 760.0
		set_title("Pay the shopkeeper")
		subtitle_label.visible = true
	elif transfer:
		var heading: Array = TRANSFER_HEADINGS[transfer_key]
		card_width = 820.0
		set_title(heading[0], heading[1])
	else:
		set_title(prompt, hint)
	if items.size() > 12 and how != PICK_NONE:
		search = LineEdit.new()
		search.placeholder_text = "Search…"
		search.custom_minimum_size = Vector2(0, 40)
		search.text_changed.connect(_filter)
		body.add_child(search)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(660, clampi(items.size() * 46 + 10, 80, 560))
	body.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	scroll.add_child(_list)
	var magic: Dictionary = screen.state.magic_rows.get(str(request.get("menu_id", "")), {})
	if not magic.is_empty():
		_build_magic(magic, items)
	else:
		for entry in items:
			_add_entry(entry)
	scroll.follow_focus = true
	fit_height(scroll, scroll.custom_minimum_size.y, 290 if search else 244)
	match how:
		PICK_NONE:
			add_footer_button("Close  Esc", _cancel, true)
		PICK_ONE:
			add_footer_button("Cancel  Esc", _cancel)
		PICK_ANY:
			if paying:
				_summary = subtitle_label
				_pay_hint = UiTheme.caption("")
				_pay_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				footer.add_child(_pay_hint)
			else:
				_summary = Label.new()
				_summary.theme_type_variation = "CaptionLabel"
				_summary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				footer.add_child(_summary)
				if not _pickup and not GamepadRouter.active:
					var toggle_hint := UiTheme.caption("Arrows + Space pick  ·  ")
					footer.add_child(toggle_hint)
					footer.move_child(toggle_hint, _summary.get_index())
			# Not in "what type of items?" menus: there, selecting everything
			# includes "Auto-select every relevant item" and acts at once.
			# Nor in the options menu: it would flip every option at once.
			if not _is_type_menu(lower_prompt) and not options_menu:
				add_footer_button("Select all", _select_all.bind(true))
			add_footer_button("Clear", _clear)
			_cancel_button = add_footer_button("Cancel  Esc", _cancel)
			var confirm_text := "Pay  Enter" if paying else (("%s  Enter" % TRANSFER_HEADINGS[transfer_key][0]) if transfer else "Confirm  Enter")
			_confirm_button = add_footer_button(confirm_text, _confirm, true)
	if _pickup or paying:
		var pad := screen.get_node_or_null("GamepadRouter") as GamepadRouter
		if pad:
			pad.pad_mode_changed.connect(_transfer_labels)
		_transfer_labels(GamepadRouter.active)
	# Preselected entries (MENU_ITEMFLAGS_SELECTED).
	for row in rows:
		if int(row.item.get("itemflags", 0)) & 0x1:
			_toggle(row, true)
	_update_summary()


func _add_entry(entry: Dictionary) -> void:
	var selector := int(entry.get("selector", 0))
	if selector == 0:
		var header := Label.new()
		header.text = str(entry.get("text", ""))
		var is_heading := int(entry.get("attr", 0)) != 0
		header.add_theme_font_override("font", UiTheme.heading_font() if is_heading else UiTheme.body_font())
		header.add_theme_font_size_override("font_size", 17 if is_heading else 18)
		header.add_theme_color_override("font_color", UiTheme.GOLD if is_heading else UiTheme.INK)
		header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		header.custom_minimum_size = Vector2(620, 0)
		if is_heading:
			var spacer := Control.new()
			spacer.custom_minimum_size = Vector2(0, 4)
			_list.add_child(spacer)
		_list.add_child(header)
		return
	var row := ItemRow.new()
	row.setup_menu_entry(entry)
	row.custom_minimum_size = Vector2(0, 50 if transfer else 44)
	if transfer:
		var stack := RegEx.create_from_string("^(\\d+) ").search(str(entry.get("text", "")))
		if stack:
			row.always_show_quantity = _pickup
			row.set_stack(int(stack.get_string(1)))
	if _pickup:
		row.gui_input.connect(_pickup_input.bind(row))
		row.quantity_spin.value_changed.connect(func(_amount: int) -> void:
			if not row.selected:
				_toggle(row, true)
			row.set_count(0)
			picks[char(int(row.item.selector))] = row.chosen_quantity()
			_update_summary())
	if how == PICK_ANY:
		row.set_checkable(true)
	if how == PICK_NONE:
		row.disabled = true
	row.pressed.connect(_on_row_pressed.bind(row))
	_list.add_child(row)
	rows.append(row)


## NetHack can reveal more objects after issuing the pickup command.
## Match the ordinary floor controls while answering its actual menu.
func _transfer_labels(pad: bool) -> void:
	_cancel_button.text = "Cancel  B" if pad else "Cancel  Esc"
	if paying:
		_pay_hint.text = ("A  Select" if pad else "Arrows + Space  Select") if Motion.key_hints() else ""
		_update_summary()
		return
	subtitle_label.text = "A  Select   ·   X  Pick up" if pad else "Click to select   ·   Double-click to take one stack"
	if pad and rows.any(func(row: ItemRow) -> bool: return row.stack_size > 1):
		subtitle_label.text += "   ·   LB −   RB +   Amount"
	_confirm_button.text = "Pick up" if pad else "Pick up  Enter"


func _pickup_input(event: InputEvent, row: ItemRow) -> void:
	if _closing or not is_same(request, screen.state.request):
		return
	if event is InputEventMouseMotion and _arrowed:
		_transfer_labels(false)
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_X:
			row.accept_event()
			_confirm(null if row.selected else row)
		elif row.quantity_spin.visible and event.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
			row.quantity_spin.value += -1 if event.button_index == JOY_BUTTON_LEFT_SHOULDER else 1
			row.accept_event()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
		row.accept_event()
		_confirm(row)


func _on_row_pressed(row: ItemRow) -> void:
	var selector := char(int(row.item.get("selector", 0)))
	if how == PICK_ONE:
		screen.send_keys(_pending_count + selector)
		close()
	elif how == PICK_ANY:
		_toggle(row, not row.selected)


func _toggle(row: ItemRow, on: bool) -> void:
	var selector := char(int(row.item.get("selector", 0)))
	row.selected = on
	if on:
		var count := int(_pending_count) if _pending_count != "" else -1
		if _pickup and row.stack_size > 1 and count > 0:
			row.quantity_spin.value = count
			count = row.chosen_quantity()
		picks[selector] = count
		row.set_count(count if count > 0 and not (_pickup and row.quantity_spin.visible) else 0)
	else:
		picks.erase(selector)
		row.set_count(0)
	_pending_count = ""
	_update_summary()


func _update_summary() -> void:
	if not _summary:
		return
	if paying:
		var chosen := 0
		var bill := 0
		for row in rows:
			var cost := ItemText.price(row.item)
			bill += cost
			if picks.has(char(int(row.item.get("selector", 0)))):
				chosen += cost
		var gold := screen.state.status.number(StatusModel.Field.GOLD)
		_summary.text = "Paying %d of %d gold  ·  You have %d gold" % [chosen, bill, gold]
		_confirm_button.disabled = picks.is_empty()
		_confirm_button.text = "Pay %d gold" % chosen if chosen > 0 else "Pay"
		if Motion.key_hints() and not GamepadRouter.active:
			_confirm_button.text += "  Enter"
		_confirm_button.tooltip_text = "Select items to pay for" if picks.is_empty() else "Unselected items stay on your bill"
		_summary.add_theme_color_override("font_color", UiTheme.BAD if chosen > gold else UiTheme.INK_DIM)
		return
	if _pickup:
		_confirm_button.disabled = picks.is_empty()
		if not picks.is_empty():
			var total := 0
			for row in rows:
				if row.selected:
					total += row.quantity_spin.value if row.stack_size > 1 else 1
			_summary.text = "1 item" if total == 1 else "%d items" % total
			return
	_summary.text = "%d selected" % picks.size() if not picks.is_empty() else "Nothing selected"


## from_button: the footer button never picks NetHack's "Auto-select every
## relevant item" row; the classic , key selects every row like tty.
func _select_all(from_button := false) -> void:
	for row in rows:
		if row.visible and not (from_button and str(row.item.get("text", "")).begins_with("Auto-select")):
			_toggle(row, true)


func _is_type_menu(lower_prompt: String) -> bool:
	return lower_prompt.contains("what type") or lower_prompt.contains("what kinds")


func _clear() -> void:
	for row in rows:
		_toggle(row, false)


func _confirm(only: ItemRow = null) -> void:
	var keys := ""
	for row in rows:
		var selector := char(int(row.item.get("selector", 0)))
		if row == only or (only == null and picks.has(selector)):
			var count: int = picks.get(selector, -1)
			var chosen := row.chosen_quantity()
			if chosen > 0:
				count = chosen
			keys += (str(count) if count > 0 else "") + selector
	screen.send_keys(keys + "\n")
	close()


func _cancel() -> void:
	screen.send_keycode(27)
	close()


func _filter(text: String) -> void:
	var needle := text.strip_edges().to_lower()
	for row in rows:
		row.visible = needle == "" or ItemText.display_name(row.item).to_lower().contains(needle)


## The player moved the highlight with the arrows in this menu.
var _arrowed := false


func handle_key(event: InputEventKey) -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit and is_ancestor_of(focused):
		if event.keycode == KEY_ESCAPE:
			focused.release_focus()
			return true
		if focused == search and event.keycode == KEY_ENTER and how == PICK_ANY:
			_confirm()
			return true
		return false
	if InputRouter.is_navigation(event):
		if _pickup:
			subtitle_label.text = "Arrows  Browse   ·   Space  Select"
		_arrowed = true
		return false  # the arrows move the highlight between rows
	# Enter on a highlighted row picks it (PICK_ONE). In a multi-pick menu
	# Enter always confirms, as in tty; Space toggles the row the player
	# arrowed onto (before any arrow, Space confirms as in tty).
	var on_row := focused is ItemRow and rows.has(focused)
	if on_row and ((how == PICK_ONE and event.keycode in [KEY_ENTER, KEY_KP_ENTER]) or (how == PICK_ANY and _arrowed and event.keycode == KEY_SPACE)):
		_on_row_pressed(focused as ItemRow)
		return true
	# A focused footer button (Cancel, Clear, Select all...) presses itself.
	if focused is Button and footer.is_ancestor_of(focused) and event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		return false
	var text := InputRouter.key_to_nethack(event)
	if text == "":
		return false
	if text == char(27):
		_cancel()
		return true
	if how == PICK_NONE:
		_cancel()
		return true
	if text == "\n" or (text == " " and how == PICK_ANY):
		if how == PICK_ANY:
			_confirm()
		else:
			_cancel()
		return true
	if text.is_valid_int():
		_pending_count += text
		return true
	if text == "/" and search:
		search.grab_focus()
		return true
	# NetHack's menu shortcuts, unless a row uses that key as its letter.
	if how == PICK_ANY and not _has_selector(text):
		if text in [",", "@", "."]:
			_select_all()
			return true
		if text in ["-", "\\"]:
			_clear()
			return true
	for row in rows:
		if char(int(row.item.get("selector", 0))) == text:
			_on_row_pressed(row)
			return true
	return true


## Spells and skills get rich rows from the bridge's typed data.
func _build_magic(magic: Dictionary, items: Array) -> void:
	var by_selector := {}
	for entry in items:
		var selector := int(entry.get("selector", 0))
		if selector > 0:
			by_selector[char(selector)] = entry
	card_width = 760.0
	if magic.kind == "spell":
		var prompt := str(request.get("prompt", "")).to_lower()
		var hint := "The spells you know."
		if prompt.contains("cast"):
			hint = "Choose a spell to cast."
		elif how != PICK_NONE:
			hint = "Pick a spell, then the letter to swap it with."
		set_title("Spellbook", hint)
	else:
		set_title("Skills", "Gold skills can be advanced now." if how != PICK_NONE else "Your training in weapons and magic.")
	# NetHack groups skills under headings (Fighting, Weapon, Spellcasting).
	var groups := {}
	var group := ""
	for entry in items:
		var text := str(entry.get("text", ""))
		if int(entry.get("selector", 0)) == 0 and int(entry.get("attr", 0)) != 0 and not text.begins_with(" "):
			group = text.strip_edges()
		elif group != "":
			var name := text.strip_edges()
			var bracket := name.find("[")
			groups[(name.substr(0, bracket) if bracket > 0 else name).strip_edges().to_lower()] = group
	var shown_group := ""
	var headers := 0
	for row_data in magic.rows:
		var row_group: String = groups.get(str(row_data.get("name", "")).strip_edges().to_lower(), "")
		if magic.kind != "spell" and row_group != "" and row_group != shown_group:
			shown_group = row_group
			headers += 1
			var heading := Label.new()
			heading.text = row_group.to_upper()
			heading.add_theme_font_override("font", UiTheme.heading_font())
			heading.add_theme_font_size_override("font_size", 15)
			heading.add_theme_color_override("font_color", UiTheme.GOLD)
			_list.add_child(heading)
		var selector := str(row_data.get("selector", ""))
		var entry: Dictionary = by_selector.get(selector, {"selector": selector.unicode_at(0) if selector != "" else 0, "text": str(row_data.get("name", ""))})
		var row := ItemRow.new()
		row.setup_menu_entry(entry)
		row.custom_minimum_size = Vector2(0, 56)
		if how == PICK_NONE or selector == "":
			row.disabled = true
		var detail := HBoxContainer.new()
		detail.add_theme_constant_override("separation", 12)
		detail.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
		detail.offset_left = -440 if magic.kind == "spell" else -360
		detail.offset_right = -14
		detail.offset_top = -14
		detail.offset_bottom = 14
		detail.alignment = BoxContainer.ALIGNMENT_END
		detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(detail)
		if magic.kind == "spell":
			row.setup_plain(selector, ItemText.sentence(str(row_data.get("name", ""))))
			_magic_label(detail, "Level %d" % int(row_data.get("level", 0)), UiTheme.INK_DIM)
			_magic_label(detail, "%d Pw" % int(row_data.get("pwCost", 0)), UiTheme.ENERGY.lightened(0.3))
			var fail := int(row_data.get("failure", 0))
			_magic_label(detail, "%d%% casting failure" % fail, UiTheme.GOOD if fail < 25 else (UiTheme.WARN if fail < 60 else UiTheme.BAD))
			_magic_label(detail, "memory " + str(row_data.get("status", "")), UiTheme.INK_FAINT)
		else:
			row.setup_plain(selector, ItemText.sentence(str(row_data.get("name", ""))))
			var can := bool(row_data.get("canAdvance", false))
			_magic_label(detail, str(row_data.get("currentRank", "")), UiTheme.INK)
			if can:
				_magic_label(detail, "→ %s" % str(row_data.get("nextRank", "")), UiTheme.GOLD)
				row.add_theme_color_override("font_color", UiTheme.GOLD)
		row.pressed.connect(_on_row_pressed.bind(row))
		_list.add_child(row)
		rows.append(row)
	# Size the list from the real row height (56 px rows, 32 px headings).
	var scroll := _list.get_parent() as ScrollContainer
	if scroll:
		scroll.custom_minimum_size.y = clampf(rows.size() * 58 + headers * 32 + 10, 80, 620)


func _magic_label(box: HBoxContainer, text: String, color: Color) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", color)
	box.add_child(label)


func _has_selector(text: String) -> bool:
	for row in rows:
		if char(int(row.item.get("selector", 0))) == text:
			return true
	return false
