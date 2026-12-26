class_name EndScreen
extends CanvasLayer
## How the run ended, told properly: an epitaph for the fallen, a triumph
## for the ascended, a quiet "rest" for a saved game, plus the chronicle
## NetHack disclosed (possessions, attributes, foes vanquished, conduct...).

const HOW_WORDS := {
	0: "died", 1: "choked", 2: "was poisoned", 3: "starved", 4: "drowned", 5: "burned", 6: "dissolved",
	7: "was crushed", 8: "turned to stone", 9: "turned to slime", 10: "was genocided", 11: "met a panic",
	12: "was tricked", 13: "quit", 14: "escaped the dungeon", 15: "ascended",
}
const TABS := [
	["final_words", "Last moments"], ["possessions", "Possessions"], ["attributes", "Attributes"],
	["vanquished", "Vanquished"], ["genocided", "Genocided"], ["conduct", "Conduct"], ["overview", "Dungeon"],
	["achievements", "Achievements"], ["full_log", "Full log"],
]

var app: App
var outcome := "died"
var _content: RichTextLabel
var _camp: PanelContainer
var _tabs: HFlowContainer
var _scroll: ScrollContainer
var _buttons: HFlowContainer
var _margin := MarginContainer.new()
var _row := HBoxContainer.new()
var _hero := VBoxContainer.new()
var _column := VBoxContainer.new()
var _portrait := HeroPortrait.new()
var _name_label := Label.new()
var _headline_label := Label.new()
var _epitaph_label: Label
var _state: GameState
## NetHack's xlogfile record of this run (points, death, maxlvl...).
var _record: Dictionary = {}


func setup(p_app: App, summary: Dictionary) -> void:
	app = p_app
	layer = 30
	_state = summary.get("state")
	_record = summary.get("xlog", {})
	var info: Dictionary = _state.end_info if _state else {}
	var how := int(info.get("how", -1))
	var reason := str(summary.get("reason", ""))
	var code := int(summary.get("code", 0))
	var never_played := _state != null and not _state.prompted
	if _state and _state.start_failed_code != 0 or reason == "returned" or str(summary.get("error", "")) != "":
		outcome = "failed"
	elif how < 0 and reason == "exit" and code != 0 and never_played:
		# NetHack's own error() exit before the game began (e.g. declining
		# to take over a game in progress): a failed start, not a crash.
		outcome = "failed"
	elif how < 0 and (reason == "abort" or code != 0):
		outcome = "crashed"
	elif how < 0:
		if _state and _state.save_confirmed:
			outcome = "saved"
		else:
			outcome = "stopped"
	elif how == 15:
		outcome = "ascended"
	elif how == 14:
		outcome = "escaped"
	elif how == 13:
		outcome = "quit"
	else:
		outcome = "died"

	# The run is over: the end screen replaces the game's interface, and the
	# game screen stops taking input.
	if is_instance_valid(app.game):
		app.game.retire()
	# The tombstone's lament, the ascension's glory; quiet for the rest.
	if app.music:
		app.music.unfollow()
		if outcome == "ascended":
			app.music.sting("sting-ascend")
		app.music.play({"died": "death", "ascended": "ascension"}.get(outcome, ""))
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = UiTheme.theme()
	add_child(root)
	var backdrop := DungeonBackdrop.new()
	backdrop.tint = {"died": Color(1.0, 0.35, 0.25), "quit": Color(0.7, 0.7, 0.8), "saved": Color(0.6, 0.75, 1.0),
		"stopped": Color(0.7, 0.7, 0.8), "failed": Color(0.8, 0.5, 0.4), "crashed": Color(0.8, 0.5, 0.4), "escaped": Color(1.0, 0.9, 0.6), "ascended": Color(1.0, 0.92, 0.55)}[outcome]
	root.add_child(backdrop)

	_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(_margin)
	_margin.add_child(_row)
	_hero.add_theme_constant_override("separation", 7)
	_hero.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_child(_hero)
	var character: Dictionary = _state.character if _state else {}
	_portrait.show_character(character)
	if outcome in ["died", "quit"]:
		var gray := ShaderMaterial.new()
		gray.shader = preload("res://game/ui/grayscale.gdshader")
		_portrait.art.material = gray
	_hero.add_child(_portrait)
	_name_label.text = str(character.get("name", "The hero"))
	_name_label.theme_type_variation = "HeaderLabel"
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hero.add_child(_name_label)
	if _state:
		var title := _state.status.title()
		var rank := title.find(" the ")
		_hero_line(ItemText.sentence(title.substr(rank + 1) if rank >= 0 else title), UiTheme.INK)
		_hero_line(_identity(character), UiTheme.INK_DIM)
		if _state.seed != "":
			_hero_line("Dungeon seed  " + _state.seed, UiTheme.GOLD_DIM)

	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_row.add_child(_column)
	_headline_label.text = _headline(character)
	_headline_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_headline_label.add_theme_font_override("font", UiTheme.heading_font())
	_headline_label.add_theme_color_override("font_color", UiTheme.BAD.lightened(0.1) if outcome == "died" else UiTheme.GOLD)
	_headline_label.add_theme_constant_override("outline_size", 5)
	_headline_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.72))
	_column.add_child(_headline_label)
	if outcome != "saved":
		_epitaph_label = Label.new()
		_epitaph_label.text = _epitaph(info)
		_epitaph_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_epitaph_label.add_theme_font_override("font", UiTheme.italic_font())
		_column.add_child(_epitaph_label)
		if _state and _state.prompted:
			_column.add_child(_stats_strip(info))

	_tabs = HFlowContainer.new()
	_tabs.add_theme_constant_override("h_separation", 6)
	_tabs.add_theme_constant_override("v_separation", 6)
	_column.add_child(_tabs)
	var panel := PanelContainer.new()
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiTheme.frame(panel, 16)
	_column.add_child(panel)
	if outcome == "saved":
		_camp = _saved_summary()
		panel.add_child(_camp)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(_scroll)
	_content = RichTextLabel.new()
	_content.bbcode_enabled = true
	_content.fit_content = true
	_content.scroll_active = false
	_content.add_theme_font_override("bold_font", UiTheme.bold_font())
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_font_override("normal_font", UiTheme.body_font())
	_content.add_theme_font_size_override("normal_font_size", 19)
	_content.add_theme_color_override("default_color", UiTheme.INK)
	_scroll.add_child(_content)
	_build_tabs()

	_buttons = HFlowContainer.new()
	_buttons.add_theme_constant_override("h_separation", 10)
	_buttons.add_theme_constant_override("v_separation", 6)
	_column.add_child(_buttons)
	var checkpoints: Array = app.session.catalog().checkpoints() if outcome == "crashed" else []
	if not checkpoints.is_empty():
		_add_button("Recover this run", true, func() -> void:
			# The title's recovery: the tool check, the "replace the saved
			# game?" question and the messages.
			queue_free()
			app.show_title()
			if app.title is TitleScreen:
				(app.title as TitleScreen)._recover(checkpoints[0]))
	match outcome:
		"saved", "failed", "crashed", "stopped":
			_add_button("Back to title", checkpoints.is_empty(), func() -> void:
				queue_free()
				app.show_title())
			if outcome != "saved" and outcome != "failed":
				_add_button("New adventure", false, func() -> void:
					queue_free()
					app.show_character_creation())
		_:
			_add_button("New adventure", true, func() -> void:
				queue_free()
				app.show_character_creation())
			_add_button("Title screen", false, func() -> void:
				queue_free()
				app.show_title())
	_add_button("Quit", false, func() -> void: app.quit_handler.call())

	root.resized.connect(_layout.bind(root))
	_layout(root)
	if Motion.enabled():
		root.modulate.a = 0.0
		root.create_tween().tween_property(root, "modulate:a", 1.0, 0.48).set_trans(Tween.TRANS_SINE)


func _layout(root: Control) -> void:
	var compact := root.size.y < 810
	var gap := 20 if compact else 46
	var side := maxi(gap, int((root.size.x - 1660) * 0.5))
	var top := maxi(gap, int((root.size.y - 936) * 0.5))
	for edge in ["left", "right", "top", "bottom"]:
		_margin.add_theme_constant_override("margin_" + edge, side if edge in ["left", "right"] else top)
	_row.add_theme_constant_override("separation", gap)
	_column.add_theme_constant_override("separation", 8 if compact else 16)
	var width := minf(root.size.x - 2 * side, 1660)
	var hero_width := minf(0.29 * width, root.size.y * 0.51)
	_hero.custom_minimum_size.x = hero_width
	_portrait.custom_minimum_size.y = hero_width
	_name_label.add_theme_font_size_override("font_size", 26 if compact else 36)
	var font := UiTheme.heading_font()
	var scale := (width - hero_width - gap - 8) / maxf(1, font.get_string_size(_headline_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x)
	_headline_label.add_theme_font_size_override("font_size", clampi(floori(100 * scale), 28, 42 if compact else 62))
	if _epitaph_label:
		_epitaph_label.add_theme_font_size_override("font_size", 20 if compact else 25)
	for button in _tabs.get_children():
		button.add_theme_font_size_override("font_size", 16 if compact else 18)
		button.custom_minimum_size.y = 36 if compact else 44
	for button in _buttons.get_children():
		button.custom_minimum_size = Vector2(145 if compact else 198, 46 if compact else 56)


func _hero_line(text: String, color: Color) -> void:
	if text == "":
		return
	var line := UiTheme.caption(text, color, 18)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hero.add_child(line)


func _add_button(text: String, primary: bool, callback: Callable) -> void:
	var button := Button.new()
	button.name = text.replace(" ", "")
	button.text = text
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if primary:
		UiTheme.accent_button(button)
		button.grab_focus.call_deferred()
	button.pressed.connect(callback)
	_buttons.add_child(button)


## "Lawful female human Valkyrie", from the -u character spec.
func _identity(character: Dictionary) -> String:
	var selection := {"role": str(character.get("role", "")), "race": str(character.get("race", "")),
		"gender": str(character.get("gender", "")), "align": str(character.get("align", ""))}
	if not (CharacterOptions.ROLES.has(selection.role) and CharacterOptions.RACES.has(selection.race)
			and CharacterOptions.GENDERS.has(selection.gender) and CharacterOptions.ALIGNS.has(selection.align)):
		return ""
	return CharacterOptions.describe(selection)


func _headline(character: Dictionary) -> String:
	match outcome:
		"failed":
			return "The dungeon would not open"
		"crashed":
			return "The run was interrupted"
		"died":
			return "Here lies %s" % character.get("name", "a hero")
		"quit":
			return "The quest is abandoned"
		"saved":
			return "Your hero rests"
		"stopped":
			return "The run was left behind"
		"escaped":
			return "Escaped the dungeon"
		"ascended":
			return "Ascended to demigodhood!"
	return ""


static func start_error_text(code: int, lines: Array[String]) -> String:
	var reported := lines.filter(func(t: String) -> bool: return not t.strip_edges().is_empty())
	var detail := " ".join(reported.slice(maxi(0, reported.size() - 3)))
	if "Unable to open SYSCF_FILE" in detail:
		return "NetHack couldn’t open its game data. Check that playground/sysconf is installed and readable, then restart."
	var reason := " (code %d)" % code if code != 0 else ""
	var said := ("\nNetHack said: " + detail) if not detail.is_empty() else ""
	return "NetHack could not start this game%s. Check that no other copy is using the same hero, then try again.%s" % [reason, said]


func _epitaph(info: Dictionary) -> String:
	if outcome == "failed":
		return start_error_text(_state.start_failed_code, _state.start_messages) if _state else start_error_text(0, [])
	if outcome == "crashed":
		return "NetHack stopped unexpectedly. Its last checkpoint was kept, so the run can usually be recovered."
	if outcome == "stopped":
		return "This game was abandoned without saving."
	var killer := str(info.get("killer", "")).strip_edges()
	var how := int(info.get("how", 0))
	var where := (" at " + _state.level_name(true)) if _state else (" at depth %d" % int(info.depth) if info.has("depth") else "")
	var when := ", after %d turns" % int(info.moves) if info.has("moves") else ""
	if how < 10 and killer != "":
		# NetHack's own words for the death ("killed by a warg girl",
		# "choked on a lichen corpse"), as its tombstone gives them.
		return "%s%s%s%s." % [killer.substr(0, 1).to_upper(), killer.substr(1), where, when]
	return "%s %s%s%s." % [(_state.character.get("name", "The hero") if _state else "The hero"), HOW_WORDS.get(how, "fell"), where, when]


func _stats_strip(info: Dictionary) -> Control:
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 8)
	if _state == null:
		return strip
	var status := _state.status
	var facts := []
	if _record.has("points"):
		facts.append(["Score", str(_record.points)])
	facts.append_array([
		["Level", status.text(StatusModel.Field.XP)], ["Max HP", status.text(StatusModel.Field.HPMAX)],
		["Gold", status.text(StatusModel.Field.GOLD)], ["Depth", str(int(info.get("depth", _state.map.depth)))],
		["Turns", str(int(info.get("moves", status.turn())))],
	])
	for fact in facts:
		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.add_theme_stylebox_override("panel", UiTheme.inset_style(7))
		strip.add_child(tile)
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 2)
		tile.add_child(box)
		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.text = fact[0]
		label.theme_type_variation = "CaptionLabel"
		box.add_child(label)
		var value := Label.new()
		value.text = str(fact[1]) if str(fact[1]) != "" else "—"
		value.add_theme_font_override("font", UiTheme.heading_font())
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.add_theme_font_size_override("font_size", 24 if value.text.length() <= 6 else 18)
		value.add_theme_color_override("font_color", UiTheme.GOLD)
		box.add_child(value)
	return strip


func _saved_summary() -> PanelContainer:
	var cover := PanelContainer.new()
	cover.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var light: ShaderMaterial
	if Motion.enabled():
		light = ShaderMaterial.new()
		light.shader = preload("res://game/ui/campfire.gdshader")
	var body := UiTheme.illustration(cover, preload("res://assets/scenery/camp.png"), 32, light)
	body.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	body.custom_minimum_size.x = 256
	var status := _state.status
	var saved := UiTheme.caption("Game saved   ·   Turn %d" % status.turn(), UiTheme.TEAL, 19)
	saved.add_theme_font_override("font", UiTheme.bold_font())
	body.add_child(saved)
	var place := UiTheme.section(_state.level_name())
	place.add_theme_font_size_override("font_size", 34)
	place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(place)
	var branch := _state.map.dungeon.trim_prefix("The ")
	if branch != "" and not place.text.contains(branch):
		var region := UiTheme.caption(branch, UiTheme.INK, 23)
		region.add_theme_font_override("font", UiTheme.italic_font())
		region.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_child(region)
	body.add_child(HSeparator.new())
	var health := StatBar.new()
	health.set_values(status.hp(), status.hp_max())
	body.add_child(health)
	if status.energy_max() > 0:
		var power := StatBar.new(UiTheme.ENERGY, "Pw")
		power.set_values(status.energy(), status.energy_max())
		body.add_child(power)
	var stats := "Level %s    Armor %s    Gold %s" % [status.text(StatusModel.Field.XP), status.text(StatusModel.Field.AC), status.text(StatusModel.Field.GOLD)]
	var details := UiTheme.caption(stats, UiTheme.INK, 18)
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(details)
	return cover


func _add_tab(key: String, text: String) -> void:
	var button := Button.new()
	button.text = text
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.set_meta("tab", key)
	button.pressed.connect(_show.bind(key))
	_tabs.add_child(button)


func _build_tabs() -> void:
	var chronicle: Dictionary = _state.chronicle if _state else {}
	var first := ""
	if _camp:
		first = "summary"
		_add_tab(first, "Summary")
	for tab in TABS:
		var lines: Array = _lines_for(tab[0], chronicle)
		if lines.is_empty():
			continue
		if first == "":
			first = tab[0]
		_add_tab(tab[0], tab[1])
	if first != "":
		_show(first)
	else:
		_content.text = "No chronicle was recorded for this run."


func _lines_for(key: String, chronicle: Dictionary) -> Array:
	match key:
		"final_words":
			# Only a death has last moments; a save or quit just stops.
			if outcome not in ["died", "escaped", "ascended"]:
				return []
			var words: Array = chronicle.get("final_words", [])
			if words.is_empty() and _state:
				for entry in _state.messages.recent(12):
					words.append(entry.text)
			return words
		"full_log":
			var lines: Array = []
			if _state:
				var last_turn := -1
				for entry in _state.messages.entries:
					var turn := int(entry.turn)
					if turn <= 0:
						lines.append(str(entry.text))
					elif turn != last_turn:
						lines.append("T%d  ·  %s" % [turn, entry.text])
					else:
						lines.append("        " + str(entry.text))
					last_turn = turn
			return lines
	return chronicle.get(key, [])


func _show(key: String) -> void:
	if _camp:
		_camp.visible = key == "summary"
		_scroll.visible = not _camp.visible
	var chronicle: Dictionary = _state.chronicle if _state else {}
	var lines: Array = _lines_for(key, chronicle)
	var out := PackedStringArray()
	for raw in lines:
		var line := str(raw).replace("[", "[lb]")
		if line.begins_with("## "):
			out.append("\n[color=#e2b65f][b]%s[/b][/color]" % line.substr(3))
		elif line.ends_with(":") and not line.begins_with(" "):
			out.append("\n[color=#e2b65f][b]%s[/b][/color]" % line)
		else:
			out.append(line)
	_scroll.scroll_vertical = 0
	_content.text = "\n".join(out).strip_edges()
	for button: Button in _tabs.get_children():
		if button.get_meta("tab") == key:
			UiTheme.accent_button(button, UiTheme.TEAL)
		else:
			button.remove_theme_stylebox_override("normal")
			button.remove_theme_stylebox_override("hover")
			button.remove_theme_font_override("font")
			button.remove_theme_color_override("font_color")
