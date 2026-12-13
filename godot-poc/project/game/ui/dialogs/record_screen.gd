class_name RecordScreen
extends DocumentCard
## Three of NetHack's documents, each styled for what it is, with NetHack's
## own words:
##   - conduct (#conduct): each voluntary challenge a medal;
##   - chronicle (#chronicle): a timeline of the run, turn by turn;
##   - lore (the opening "It is written in the Book of …"): an illustrated page;
##   - an Oracle consultation: NetHack's opening line, then the parchment.
## Any key closes it, as NetHack's window.

var kind := ""  # "conduct", "chronicle", "lore"
var entries: Array = []


static func kind_of(lines: Array) -> String:
	if lines.is_empty():
		return ""
	var first := str(lines[0].get("text", "")).strip_edges()
	if first.begins_with("Voluntary challenges"):
		return "conduct"
	if first.begins_with("Logged events") or first.begins_with("Major events"):
		return "chronicle"
	if first.begins_with("It is written in the Book of"):
		return "lore"
	if first.begins_with("The Oracle ") and first.ends_with(":"):
		return "oracle"
	return ""


func setup(lines: Array, p_kind: String, hero := {}) -> void:
	kind = p_kind
	match kind:
		"conduct":
			_conduct(lines)
		"chronicle":
			_chronicle(lines)
		"lore":
			_lore(lines, hero)
		"oracle":
			# NetHack's own opening line ("The Oracle meditates for a moment
			# and then intones:") above the consultation's parchment.
			card_width = 860.0
			set_title("The Oracle", str(lines[0].get("text", "")).strip_edges())
			_parchment(lines.slice(1))
	var close_button := add_footer_button("Continue  Esc" if kind in ["lore", "oracle"] else "Close  Esc", close, kind == "lore")
	set_meta("safe_focus", close_button)


func _conduct(lines: Array) -> void:
	card_width = 760.0
	set_title("Conduct", "The challenges you have kept so far.")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	scroll_body(grid, mini(570, ceili((lines.size() - 1) / 2.0) * 62))
	for line in lines.slice(1):
		var text := str(line.get("text", "")).strip_edges()
		if text == "":
			continue
		entries.append(text)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(310, 52)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiTheme.panel_style(Color(UiTheme.GOLD, 0.08), Color(UiTheme.GOLD, 0.45), 10, 1, 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		var medal := Label.new()
		medal.text = "✦"
		medal.custom_minimum_size = Vector2(26, 0)
		medal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		medal.add_theme_font_size_override("font_size", 22)
		medal.add_theme_color_override("font_color", UiTheme.GOLD)
		row.add_child(medal)
		var label := Label.new()
		label.text = text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_font_size_override("font_size", 16)
		row.add_child(label)
		grid.add_child(card)


func _chronicle(lines: Array) -> void:
	card_width = 820.0
	set_title("Chronicle", "The story of this run so far.")
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	body.add_child(scroll)
	var row_re := RegEx.create_from_string("^\\s*(\\d+):\\s*(.*)$")
	for line in lines.slice(1):
		var m := row_re.search(str(line.get("text", "")))
		if m == null:
			continue
		entries.append({"turn": int(m.get_string(1)), "text": m.get_string(2)})
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		var turn := Label.new()
		turn.text = "T %s" % m.get_string(1)
		turn.custom_minimum_size = Vector2(90, 0)
		turn.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		turn.add_theme_font_override("font", UiTheme.bold_font())
		turn.add_theme_font_size_override("font_size", 15)
		turn.add_theme_color_override("font_color", UiTheme.GOLD)
		row.add_child(turn)
		var dot := Label.new()
		dot.text = "●"
		dot.add_theme_color_override("font_color", Color(UiTheme.GOLD, 0.6))
		row.add_child(dot)
		var label := Label.new()
		label.text = m.get_string(2)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_font_size_override("font_size", 17)
		row.add_child(label)
		list.add_child(row)
	fit_height(scroll, mini(560, 34 * entries.size() + 10))


func _lore(lines: Array, hero: Dictionary) -> void:
	card_width = 1020.0
	title_label.visible = false
	entries = MessageLog.paragraphs(lines)
	var spread := HBoxContainer.new()
	spread.add_theme_constant_override("separation", 24)
	body.add_child(spread)
	var portrait_column := VBoxContainer.new()
	portrait_column.alignment = BoxContainer.ALIGNMENT_CENTER
	portrait_column.add_theme_constant_override("separation", 6)
	portrait_column.custom_minimum_size.x = 298
	spread.add_child(portrait_column)
	var portrait := HeroPortrait.new()
	portrait.custom_minimum_size = Vector2(0, 294)
	portrait.show_character(hero)
	portrait_column.add_child(portrait)
	var name := UiTheme.section(str(hero.get("name", "")))
	name.add_theme_font_size_override("font_size", 26)
	name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name.clip_text = true
	portrait_column.add_child(name)
	var role := str(CharacterOptions.ROLES.get(hero.get("role", ""), {}).get("label", "Adventurer"))
	var who := UiTheme.caption(role, UiTheme.INK_DIM, 18)
	who.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_column.add_child(who)
	var page := PanelContainer.new()
	page.add_theme_stylebox_override("panel", UiTheme.inset_style(22))
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spread.add_child(page)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fit_height(scroll, 390, 180)
	page.add_child(scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 17)
	scroll.add_child(column)
	for i in entries.size():
		var part := UiTheme.caption(str(entries[i]), UiTheme.INK, 20)
		part.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		part.add_theme_constant_override("line_spacing", 3)
		if i == 0:
			part.add_theme_font_override("font", UiTheme.heading_font())
			part.add_theme_font_size_override("font_size", 22)
			part.add_theme_color_override("font_color", UiTheme.GOLD)
		column.add_child(part)
	var hint := UiTheme.caption(GamepadRouter.hint("Click to move   ·   Right-click for actions   ·   Open Inventory to equip gear",
		"Left stick to move   ·   A for actions   ·   X for inventory"), UiTheme.INK_DIM, 17)
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(hint)


func _parchment(lines: Array) -> void:
	var parchment := PanelContainer.new()
	var style := UiTheme.panel_style(Color("e9dcb8"), Color("8a6a3a"), 6, 3, 0)
	style.set_content_margin_all(28)
	parchment.add_theme_stylebox_override("panel", style)
	body.add_child(parchment)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	entries = MessageLog.paragraphs(lines)
	fit_height(scroll, clampf(95.0 + " ".join(entries).length() * 0.37, 140, 470), 286)
	parchment.add_child(scroll)
	var text := Label.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text.text = "\n\n".join(entries)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text.add_theme_font_override("font", UiTheme.body_font())
	text.add_theme_font_size_override("font_size", 22)
	text.add_theme_constant_override("line_spacing", 4)
	text.add_theme_color_override("font_color", Color("3a2a14"))
	scroll.add_child(text)
