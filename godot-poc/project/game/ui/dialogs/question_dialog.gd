class_name QuestionDialog
extends ModalCard
## NetHack's yn_function: yes/no questions, multiple-choice questions, and
## item questions ("What do you want to eat? [fg or ?*]"), which become a
## picker showing the matching inventory items with their art. The classic
## letter keys work as typed.

const CHOICE_LABELS := {
	"y": "Yes", "n": "No", "q": "Cancel", "a": "All", "l": "Left hand", "r": "Right hand",
	"-": "Nothing / bare hands", "?": "List choices", "*": "Show everything", "#": "Count",
}

var screen: GameScreen
var request: Dictionary
var choices: Array[String] = []
var item_mode := false
var default_choice := ""
var _safe_button: Button
var _labels: Dictionary = CHOICE_LABELS
var _trap_step := false
var _search: LineEdit
var _first_match: ItemRow
var _default_button: Button


func setup(game_screen: GameScreen, p_request: Dictionary) -> void:
	screen = game_screen
	request = p_request
	var parsed := parse(str(request.get("query", "")), str(request.get("choices", "")))
	choices.assign(parsed.choices)
	item_mode = parsed.item_mode
	# NetHack's own default (sent by the bridge) over one written in the text.
	default_choice = str(request.get("default", "")) if str(request.get("default", "")) != "" else parsed.default
	card_width = 640.0 if item_mode else 520.0
	set_title(parsed.question)
	_labels = labels_for(parsed.question)
	var text := str(parsed.question).to_lower()
	_trap_step = choices == ["y", "n"] and (text.begins_with("really step into that ") or text.begins_with("really step onto that "))
	if _trap_step:
		_labels.merge({"n": "Cancel", "y": "Step"}, true)
	if item_mode:
		_build_item_picker(parsed)
	else:
		# A question is a sentence: body type reads better than the
		# heading face, and the card sits below the hero, not on them.
		title_label.add_theme_font_override("font", UiTheme.body_font())
		title_label.add_theme_font_size_override("font_size", 24)
		title_label.add_theme_color_override("font_color", UiTheme.INK)
		if parsed.question.to_lower().begins_with("really quit"):
			set_title("Quit without saving?", "This ends the run. Choose Keep playing to go back and save instead.")
		elif parsed.question.to_lower() == "really save?":
			set_title("Save and exit?", "You can continue this adventure from the title screen.")
		elif parsed.question.to_lower().ends_with("here; force its lock?"):
			var name := str(parsed.question).trim_prefix("There is ").trim_suffix(" here; force its lock?")
			match request.get("force_method", ""):
				"pry":
					set_title(ItemText.sentence(name), "Prying can break your blade.")
					_labels.y = "Pry open"
				"bash":
					set_title(ItemText.sentence(name), "Bashing can destroy the box and its contents.")
					_labels.y = "Bash open"
		# Keep questions out of the player's way, with room for long choices.
		if _is_floor_meal(text):
			card_width = 560.0
			ready.connect(avoid_target.bind(screen, screen.state.map.hero))
		else:
			resized.connect(_place_question)
			ready.connect(_place_question)
			card.resized.connect(_place_question)
		if _is_floor_meal(text):
			var warning := ItemActions.food_warning(screen.state, text)
			if warning != "":
				var risk := UiTheme.caption(warning, UiTheme.WARN, 19)
				risk.name = "FoodRisk"
				risk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				body.add_child(risk)
		elif parsed.question.to_lower().contains("want to pray"):
			_build_prayer_facts()
		elif parsed.question.to_lower() in ["really step into that hole?", "really step onto that trap door?", "really step into that trap door?"]:
			var risk := UiTheme.caption(FALL_RISK, UiTheme.WARN, 19)
			risk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			body.add_child(risk)
		elif parsed.question.to_lower() in ["drink from the fountain?", "drink from the sink?"]:
			var sink: bool = parsed.question.to_lower() == "drink from the sink?"
			var risk := UiTheme.caption("The water can scald you." if sink else "May summon monsters.", UiTheme.WARN, 19)
			risk.name = "SinkRisk" if sink else "FountainRisk"
			body.add_child(risk)
		_build_choices(text)
	var cancel: Button = null
	# Cancel only when no answer already says "no" (Esc still cancels).
	if item_mode or not (choices.has("n") or choices.has("q")):
		cancel = add_footer_button("Cancel  Esc", _cancel)
	# Enter answers like tty: NetHack's default, else the safe "no".
	var safe: Button = _default_button if _default_button else (_safe_button if _safe_button else cancel)
	if safe:
		set_meta("safe_focus", safe)


func _place_question() -> void:
	# CenterContainer shifts by half the top inset. Leave the bottom
	# controls clear even when the question wraps at large UI sizes.
	var offset := 290.0 if _labels.y in ["Check for traps", "Disarm", "Try to disarm"] else 260.0
	center.offset_top = clampf(get_viewport_rect().size.y - card.size.y - 260, 0, offset)


static func _is_floor_meal(question: String) -> bool:
	return question.ends_with(" here; eat it?") or question.ends_with(" here; eat one?")


static func is_box_lock(question: String) -> bool:
	return question.ends_with(" here; unlock it?") or question.ends_with(" here; lock it?") or question.ends_with(" here; pick its lock?")


static func _is_direct_lock(question: String) -> bool:
	return question in ["unlock it?", "lock it?"] or question.begins_with("unlock it with ") or question.begins_with("lock it with ")


## Answer labels that say what each letter does for this question (shop
## offers and bills read very differently from a plain yes/no).
static func labels_for(question: String) -> Dictionary:
	var q := question.to_lower()
	var labels := CHOICE_LABELS.duplicate()
	if _is_floor_meal(q):
		labels.merge({"y": "Eat", "n": "Skip", "q": "Cancel"}, true)
	elif q in ["drink from the fountain?", "drink from the sink?"]:
		labels.y = "Drink"
	elif q.ends_with("write with?"):
		labels["-"] = "Use bare hands"
	elif q.begins_with("really quit"):
		labels.merge({"y": "End run", "n": "Keep playing"}, true)
	elif q == "really save?":
		labels.merge({"y": "Save and exit", "n": "Keep playing"}, true)
	elif is_box_lock(q):
		labels.y = "Pick lock" if q.ends_with("pick its lock?") else "Unlock" if q.ends_with("unlock it?") else "Lock"
		labels.n = "Skip box"
	elif _is_direct_lock(q):
		labels.y = "Unlock" if q.begins_with("unlock") else "Lock"
	elif q.ends_with("here; force its lock?"):
		labels.merge({"y": "Force lock", "n": "Skip", "q": "Cancel"}, true)
	elif q.ends_with("check it for traps?"):
		labels.merge({"y": "Check for traps", "n": "Skip", "q": "Cancel"}, true)
	elif q == "disarm it?":
		labels.merge({"y": "Try to disarm", "q": "Leave it"}, true)
	elif q.begins_with("disarm this "):
		labels.merge({"y": "Disarm", "n": "Skip", "q": "Cancel"}, true)
	elif q.ends_with("sell it?") or q.contains("sell them?"):
		labels.merge({"y": "Sell", "n": "Don't sell", "a": "Sell all the rest", "q": "Stop selling"}, true)
	elif q.contains("in credit for"):
		labels.merge({"y": "Take the credit", "n": "Don't sell", "a": "Credit for all", "q": "Stop selling"}, true)
	elif q.begins_with("itemized billing"):
		labels.merge({"y": "One item at a time", "n": "Pay for everything", "m": "Choose from a list", "q": "Not now"}, true)
	elif q.ends_with("pay?"):
		labels.merge({"y": "Pay", "n": "Not this one", "q": "Stop paying"}, true)
	return labels


## Splits a NetHack question into its text, selectable letters and extras.
static func parse(query: String, raw_choices: String) -> Dictionary:
	var question := query.strip_edges()
	var default := ""
	var default_regex := RegEx.create_from_string("\\s*\\(([^)]{1})\\)\\s*$")
	var dm := default_regex.search(question)
	if dm:
		default = dm.get_string(1)
		question = question.substr(0, dm.get_start()).strip_edges()
	var bracket := ""
	var bm := RegEx.create_from_string("\\s*\\[([^\\]]*)\\]\\s*$").search(question)
	if bm:
		bracket = bm.get_string(1)
		question = question.substr(0, bm.get_start()).strip_edges()
	elif raw_choices.strip_edges() == "":
		# "Adjust letter to what [d-zA-Z] (? see used letters)?": the
		# choices can sit mid-sentence.
		bm = RegEx.create_from_string("\\s*\\[([^\\]]*)\\]").search(question)
		if bm:
			bracket = bm.get_string(1)
			question = (question.substr(0, bm.get_start()) + question.substr(bm.get_end())).strip_edges()
	var letters: Array[String] = []
	var extras: Array[String] = []
	var item_mode := false
	if raw_choices.strip_edges() != "":
		for ch in raw_choices:
			if ch == "\u001b" or ch == " ":
				continue
			if not letters.has(ch):
				letters.append(ch)
	elif bracket != "":
		item_mode = true
		var parts := bracket.split(" or ", false, 1)
		letters = expand_selectors(parts[0])
		if parts.size() > 1:
			for ch in parts[1].strip_edges():
				extras.append(ch)
	return {"question": question, "choices": letters, "extras": extras, "default": default, "item_mode": item_mode}


static func expand_selectors(text: String) -> Array[String]:
	var result: Array[String] = []
	var s := text.strip_edges().replace(" ", "")
	var i := 0
	while i < s.length():
		var ch := s[i]
		if i + 2 < s.length() and s[i + 1] == "-" and ch != "-":
			var a := ch.unicode_at(0)
			var b := s[i + 2].unicode_at(0)
			for code in range(a, b + 1):
				result.append(char(code))
			i += 3
			continue
		result.append(ch)
		i += 1
	return result


func _build_choices(question: String) -> void:
	var grid := HFlowContainer.new()
	grid.alignment = FlowContainer.ALIGNMENT_END
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	body.add_child(grid)
	# Match the fallback and jump dialogs. The native letters, default
	# and Escape handling stay unchanged.
	var displayed := choices.duplicate()
	if _trap_step:
		displayed.reverse()
	elif displayed == ["y", "n", "q"] and default_choice == "q" and is_box_lock(question):
		# Unlike Cancel, n tries the next box and can spend a turn.
		# Ignore loose items and bags when deciding whether to offer Skip.
		var boxes := screen.state.map.pile(screen.state.map.hero).filter(func(item: Dictionary) -> bool:
			return item.get("semanticName") in ["chest", "large box"])
		if boxes.size() <= screen.dialogs.skipped_boxes + 1:
			displayed.erase("n")
	elif displayed == ["y", "n", "q"] and default_choice == "q" and _is_direct_lock(question):
		displayed.erase("n")
	elif question == "disarm it?" and displayed == ["y", "n", "q"]:
		# After discovery, n and q both leave the trap in place.
		# Both manual keys still work. Keep the engine's default.
		displayed.erase("n")
	for ch in displayed:
		var label: String = _labels.get(ch, ch)
		var button := Button.new()
		button.theme_type_variation = "ChoiceButton"
		button.focus_mode = Control.FOCUS_ALL
		button.text = "%s   %s" % [label, ch] if label != ch and not GamepadRouter.active and Motion.key_hints() else label
		button.custom_minimum_size = Vector2(150, 60 if default_choice in choices else 52)
		grid.add_child(button)
		if ch == "y" and (_trap_step or label in ["End run", "Try to disarm"]):
			button.add_theme_color_override("font_color", UiTheme.BAD)
		if ch == default_choice:
			# NetHack's default has a warm fill and
			# "default" under the label.
			button.add_theme_stylebox_override("normal", UiTheme.button_style(Color("3a2e14"), Color(1, 1, 1, 0.07), 8))
			for style in ["normal", "hover", "pressed"]:
				var background := button.get_theme_stylebox(style).duplicate() as StyleBox
				background.content_margin_bottom = 23
				button.add_theme_stylebox_override(style, background)
			var caption := UiTheme.caption("Default", UiTheme.GOLD, 15)
			caption.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
			caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			caption.offset_top = -26
			caption.offset_bottom = -4
			button.add_child(caption)
			_default_button = button
		if ch == "n" or (ch == default_choice and default_choice != "y" and _safe_button == null):
			_safe_button = button
		button.pressed.connect(_answer.bind(ch))
	if GamepadRouter.active and (choices.has("n") or choices.has("q")):
		footer.add_child(UiTheme.caption("A  Choose   ·   B  Cancel", UiTheme.INK_DIM, 17))


func _build_item_picker(parsed: Dictionary) -> void:
	var question := str(parsed.question).to_lower()
	var firing := question == "what do you want to fire?"
	var ammo := {}
	if firing or question == "what do you want to ready?":
		ammo = ItemActions.ammunition(ItemText.equipped(screen.state, 0x100), screen.state)
		if not ammo.is_empty():
			body.add_child(ItemRow.ammunition_line(ammo, true))
			if firing:
				set_title("Choose a projectile")
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(600, mini(440, 60 * maxi(1, choices.size()) + 8))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	var by_letter := {}
	for item in screen.state.inventory:
		by_letter[char(int(item.get("selector", 0)))] = item
	var known := choices.filter(func(ch: String) -> bool: return by_letter.has(ch)).size()
	if choices.size() > 12 and known * 2 < choices.size():
		# Mostly free letters ("Adjust letter to what?"): a compact grid of
		# keys, with the ones already in use marked.
		scroll.custom_minimum_size = Vector2(600, 0)
		scroll.get_parent().remove_child(scroll)
		scroll.queue_free()
		var grid := HFlowContainer.new()
		grid.add_theme_constant_override("h_separation", 4)
		grid.add_theme_constant_override("v_separation", 4)
		grid.custom_minimum_size = Vector2(600, 0)
		body.add_child(grid)
		for ch in choices:
			var key := Button.new()
			key.text = ch
			key.custom_minimum_size = Vector2(40, 40)
			key.focus_mode = Control.FOCUS_ALL
			if by_letter.has(ch):
				key.tooltip_text = "In use: " + ItemText.display_name(by_letter[ch])
				key.add_theme_color_override("font_color", UiTheme.GOLD)
			key.pressed.connect(_answer.bind(ch))
			grid.add_child(key)
		for ch in parsed.extras:
			add_footer_button("%s  %s" % [_labels.get(ch, ch), ch], _answer.bind(ch))
		return
	scroll.follow_focus = true
	fit_height(scroll, scroll.custom_minimum_size.y, 252 if choices.size() >= 10 else 210)
	# Long lists get a search box (the classic letters still work).
	if choices.size() >= 10:
		var search := LineEdit.new()
		_search = search
		search.placeholder_text = "Search items…   ( / )"
		search.clear_button_enabled = true
		search.custom_minimum_size = Vector2(0, 40)
		body.add_child(search)
		body.move_child(search, scroll.get_index())
		var empty := Button.new()
		empty.name = "ClearSearch"
		empty.text = "No matching items · Show all"
		empty.visible = false
		empty.pressed.connect(func() -> void:
			search.clear()
			search.grab_focus())
		list.add_child(empty)
		search.text_changed.connect(func(text: String) -> void:
			var needle := text.strip_edges().to_lower()
			_first_match = null
			for child in list.get_children():
				if child is ItemRow:
					child.visible = child.matches_search(needle)
					if child.visible and not _first_match:
						_first_match = child
			empty.visible = not _first_match
			scroll.scroll_vertical = 0)
	for ch in choices:
		var row := ItemRow.new()
		if by_letter.has(ch):
			row.setup_item(by_letter[ch], screen.state)
			if not ammo.is_empty():
				row.mark_ammunition(ammo.kind, firing)
			# A stack offers a count, like typing 3a (mouse and pad players).
			var quantity := int(by_letter[ch].get("quantity", 1))
			if quantity > 1:
				row.set_stack(quantity)
				row.always_show_quantity = true
		else:
			row.setup_plain(ch, _labels.get(ch, "Choice " + ch))
		row.pressed.connect(_answer_row.bind(row, ch))
		list.add_child(row)
		if not _first_match:
			_first_match = row
	if choices.is_empty():
		var none := Label.new()
		none.text = "You have nothing suitable — but you can still pick from everything."
		none.theme_type_variation = "CaptionLabel"
		list.add_child(none)
	for ch in parsed.extras:
		add_footer_button("%s  %s" % [_labels.get(ch, ch), ch], _answer.bind(ch))


func _answer_row(row: ItemRow, ch: String) -> void:
	var count := row.chosen_quantity()
	_answer((str(count) if count > 0 else "") + ch)


func _answer(ch: String) -> void:
	screen.send_keys(ch)
	close()


## A cancel answers q or n when a real yes/no question offers them (the
## bridge would map Escape the same way, as tty does). Item questions list
## inventory letters as choices: there q or n would USE an item, so they
## always cancel with Escape.
func _cancel() -> void:
	if item_mode or str(request.get("choices", "")).strip_edges() == "":
		screen.send_keycode(27)
	elif choices.has("q"):
		screen.send_keys("q")
	elif choices.has("n"):
		screen.send_keys("n")
	else:
		screen.send_keycode(27)
	close()


func handle_key(event: InputEventKey) -> bool:
	var focused := get_viewport().gui_get_focus_owner()
	# Typing into the picker's search box stays in the box.
	if focused is LineEdit and is_ancestor_of(focused):
		if event.keycode == KEY_ESCAPE:
			if focused == _search:
				_search.clear()
			focused.release_focus()
			return true
		if focused == _search and event.keycode in [KEY_DOWN, KEY_ENTER, KEY_KP_ENTER]:
			if _first_match:
				_first_match.grab_focus()
			return true
		return false
	if InputRouter.is_navigation(event):
		return false  # the arrows move the highlight, they never answer
	# Enter presses the highlighted answer; with none, NetHack's default.
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER] and focused is Button and is_ancestor_of(focused):
		return false
	var text := InputRouter.key_to_nethack(event)
	if text == "":
		return false
	if text == char(27):
		_cancel()
		return true
	if text == "/" and _search:
		_search.grab_focus()
		return true
	if text == "\n" and default_choice != "":
		_answer(default_choice)
		return true
	# Classic: any typed key goes to NetHack, which decides if it is valid.
	screen.send_keys(text)
	if choices.has(text) or text in ["?", "*", "-"]:
		close()
	return true


const FALL_RISK := "You may fall to a lower level and lose health."
const PRAYER_RISK := "Prayer takes 3 turns. Enemies may still hit you."


## Before praying: the hero's hit points and current states, and when they
## last prayed (from the message log). Never the prayer timeout or luck.
func _build_prayer_facts() -> void:
	# Only facts the player can read anyway: no judgement of what NetHack
	# counts as trouble (its thresholds are hidden and easy to misstate).
	var status := screen.state.status
	var hp := status.number(StatusModel.Field.HP)
	var hp_max := status.number(StatusModel.Field.HPMAX)
	var states: Array = StatusEffects.current(status).map(func(effect: Dictionary) -> String: return str(effect.label))
	var last := ""
	var god := ""
	var prayed := RegEx.create_from_string("(?i)you begin praying to (.+?)\\.")
	for entry in screen.state.messages.entries:
		var m := prayed.search(str(entry.get("text", "")))
		if m:
			god = m.get_string(1)
			last = "turn %d" % int(entry.get("turn", 0))
	var box := VBoxContainer.new()
	box.name = "PrayerFacts"
	var risk := UiTheme.caption(PRAYER_RISK, UiTheme.WARN, 19)
	risk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	risk.add_theme_font_override("font", UiTheme.bold_font())
	box.add_child(risk)
	box.add_theme_constant_override("separation", 4)
	var lines: Array = []
	lines.append("Hit points %d of %d%s" % [hp, hp_max, ("   ·   " + ", ".join(states)) if not states.is_empty() else ""])
	lines.append(("You last prayed%s on %s." % [(" to " + god) if god != "" else "", last]) if last != "" else "No previous prayer in your log.")
	for text in lines:
		var label := Label.new()
		label.text = text
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 17)
		label.add_theme_color_override("font_color", UiTheme.INK_DIM)
		box.add_child(label)
	body.add_child(box)
