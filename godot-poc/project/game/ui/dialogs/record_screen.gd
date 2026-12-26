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
var _quest: Control
var _legend: Control
var _read: Button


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
	var caption := GamepadRouter.hint("Enter the dungeon", "Enter the dungeon  A") if kind == "lore" else ("Continue  Esc" if kind == "oracle" else "Close  Esc")
	var close_button := add_footer_button(caption, _dismiss, kind == "lore")
	if kind == "lore":
		close_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	set_meta("safe_focus", close_button)


func _dismiss() -> void:
	# Closing disables the card's mouse filter immediately. Consume the
	# press first so the map underneath cannot also start a walk.
	accept_event()
	close()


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
	# Make the first move clear at a glance. Keep the original, complete
	# Book of the hero's god one click away, and in the message history.
	_quest = _quest_cover(hero)
	body.add_child(_quest)
	_read = add_footer_button("Read backstory", _toggle_legend)
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(space)
	var spread := HBoxContainer.new()
	_legend = spread
	_legend.hide()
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


func _toggle_legend() -> void:
	_quest.visible = not _quest.visible
	_legend.visible = not _quest.visible
	_read.text = "Back to quest" if _legend.visible else "Read backstory"


func _quest_cover(hero: Dictionary) -> Control:
	var cover := PanelContainer.new()
	cover.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	fit_height(cover, 480, 162)
	var copy := UiTheme.illustration(cover, preload("res://assets/scenery/amulet.png"), 54)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 9)
	copy.add_child(line)
	var avatar := TextureRect.new()
	avatar.texture = TileResolver.shared().texture(TileResolver.shared().player_avatar_id(hero))
	avatar.custom_minimum_size = Vector2(40, 40)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line.add_child(avatar)
	var role: String = CharacterOptions.ROLES.get(hero.get("role", ""), {}).get("label", "Adventurer")
	var who := UiTheme.caption("%s   ·   %s" % [hero.get("name", ""), role], UiTheme.INK, 20)
	who.clip_text = true
	who.custom_minimum_size.x = 404
	who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.add_child(who)
	var title := UiTheme.section("The Amulet\nof Yendor")
	title.add_theme_font_size_override("font_size", 49)
	title.add_theme_constant_override("line_spacing", -8)
	copy.add_child(title)
	var call := UiTheme.caption("Moloch hid it deep in the underworld.\nRecover it for your god.", UiTheme.INK, 22)
	call.add_theme_font_override("font", UiTheme.italic_font())
	copy.add_child(call)
	var rule := HSeparator.new()
	rule.custom_minimum_size = Vector2(358, 24)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	copy.add_child(rule)
	var goal := HBoxContainer.new()
	goal.add_theme_constant_override("separation", 12)
	var stair := TextureRect.new()
	stair.texture = TerrainPainter.shared().stairs_down
	stair.custom_minimum_size = Vector2(36, 36)
	stair.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	goal.add_child(stair)
	stair.draw.connect(func() -> void: StairsBadges.draw_arrow(stair, Vector2(30, 6), true, 7, StairsBadges.DOWN))
	var words := UiTheme.caption("Find the stairs down", UiTheme.TEAL, 24)
	words.add_theme_font_override("font", UiTheme.bold_font())
	goal.add_child(words)
	copy.add_child(goal)
	return cover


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
