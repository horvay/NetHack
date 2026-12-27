class_name MessageFeed
extends VBoxContainer
## Recent messages stacked above the action bar. New lines slide in, older
## ones dim, everything fades back when the game goes quiet. The wheel
## scrolls back through recent messages; a click opens the full history.

signal history_requested

const VISIBLE := 4
const IDLE_FADE_AFTER := 9.0

var state: GameState
var _idle := 0.0
var _high_contrast := false
var _started_walking := false
var _lines: Array[Label] = []
var _unidentified_potions := {}


func setup(game_state: GameState) -> void:
	state = game_state
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = 22
	offset_bottom = -127
	offset_top = -127 - 211
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	anchor_right = 0.46
	offset_right = -18
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 2)
	mouse_filter = Control.MOUSE_FILTER_PASS
	state.message_added.connect(_on_message)
	state.rested.connect(flash_notice)
	state.hero_moved.connect(_on_move)
	state.wayfinding.pet_out_of_sight.connect(func(text: String, actor: String) -> void:
		flash_notice(text)
		_notice.set_meta("pet", actor))
	state.map_changed.connect(func() -> void:
		if not _lines.is_empty() and _lines[-1].has_meta("route_at") and (
				_lines[-1].get_meta("route_at") != state.map.hero or not state.wayfinding.can_suggest_search()):
			_render(false)
		if is_instance_valid(_notice) and _notice.has_meta("pet") and state.map.actors().has(_notice.get_meta("pet")):
			_clear_notice())
	state.request_changed.connect(func(_request: Dictionary) -> void: clear_prompt_hint())
	state.inventory_changed.connect(_bottle_changed)
	state.inventory_changed.connect(func() -> void:
		if is_instance_valid(_notice) and _notice.has_meta("empty_quiver") and not ItemText.equipped(state, 0x200).is_empty():
			_clear_notice())
	ready.connect(func() -> void: get_viewport().size_changed.connect(_render.bind(false)))
	tooltip_text = "Wheel: earlier messages  ·  Click: the full history  (F2)"


## Only the lines themselves are the feed: the empty rest of its box lets
## clicks and the wheel through to the map below.
## Faded lines (the game went quiet) let everything through until the
## pointer rests on them for a moment, which wakes the feed up.
func _over_text(at: Vector2, even_faded := false) -> bool:
	if modulate.a < 0.6 and not even_faded:
		return false
	for line in _lines + ([_back_hint] if is_instance_valid(_back_hint) else []):
		if is_instance_valid(line) and _text_rect(line).has_point(at):
			return true
	return false


## The part of a line covered by its text: a one-line label is only as wide
## as its words (the label itself spans the whole feed).
static func _text_rect(line: Label) -> Rect2:
	var rect := line.get_global_rect()
	if line.get_line_count() > 1:
		return rect
	var font := line.get_theme_font("font")
	var width := font.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.get_theme_font_size("font_size")).x
	rect.size.x = minf(rect.size.x, (width + 12.0) * line.get_global_transform().get_scale().x)
	return rect


func _has_point(point: Vector2) -> bool:
	return _over_text(get_global_transform() * point)


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			history_requested.emit()
		MOUSE_BUTTON_WHEEL_UP:
			scroll_back(1)
		MOUSE_BUTTON_WHEEL_DOWN:
			scroll_back(-1)
		_:
			return
	accept_event()


## How far the feed is scrolled back from the newest message (the wheel
## over the feed; 0 = live). Older than BACK_LIMIT lines: the history panel.
var back := 0
const BACK_LIMIT := 100


func _capacity() -> int:
	if not is_inside_tree():
		return VISIBLE
	# At maximum UI scale only one line of space remains above the
	# dock. Older messages remain one wheel notch or a click away.
	var height := get_viewport_rect().size.y
	return 1 if height < 660 else (2 if height < 800 else VISIBLE)


func scroll_back(step: int) -> void:
	var available := _groups(state.messages.recent(BACK_LIMIT)).size()
	back = clampi(back + step, 0, maxi(0, available - _capacity()))
	_idle = 0.0
	_render(false)


## Keep the greeting in History. Once play starts it can cover a
## passage or door for a long walk without any newer messages.
func _on_move(from: Vector2i, _to: Vector2i) -> void:
	if not _started_walking and from.x > 0:
		_started_walking = true
		if back == 0:
			_render(false)


func _on_message(entry: Dictionary) -> void:
	if entry.has("search_turns") and state.wayfinding.stalled:
		_note_marked_walls(entry)
	back = 0
	if not dimmed:
		modulate.a = 1.0
	_render(true)
	_idle = 0.0


## When the next destination is already marked too, a second pass
## can look futile. Use the result line once. No extra popup or turn.
func _note_marked_walls(entry: Dictionary) -> void:
	var settings := App.instance.settings
	if not settings.exploration_tips or "marks" in settings.seen_tips:
		return
	var ways := state.wayfinding
	# Save the reminder for visible walls. A dead end may have only
	# darkness beside it, and a pet may be blocking a fresh route.
	if ways.at_passage_end() or not ways.revisiting(state.map.hero):
		return
	var next := ways.next_wall()
	if next != Wayfinding.NONE and not ways.revisiting(next):
		return
	var duration := "1 turn" if entry.search_turns == 1 else "%d turns" % entry.search_turns
	entry.caption = "%s · Marked walls can still hide doors." % duration
	settings.remember_tip("marks")


## Consecutive repeats of a message as one line: [[entry, count], ...].
static func _groups(entries: Array[Dictionary]) -> Array:
	var groups := []
	for entry in entries:
		if not groups.is_empty() and str(groups[-1][0].text) == str(entry.text) \
				and groups[-1][0].get("search_at") == entry.get("search_at") \
				and groups[-1][0].get("caption") == entry.get("caption"):
			groups[-1][1] += 1
		else:
			groups.append([entry, 1])
	return groups


func relabel() -> void:
	if back == 0:
		_render(false)


func _render(animate: bool) -> void:
	var groups := _groups(state.messages.recent(BACK_LIMIT if back > 0 else VISIBLE * 4))
	# Show only the latest miss in a series. Each position still has
	# its own count and remains in scrollback and the full log.
	if back == 0:
		# The banner shows the actual cursor controls. Keep NetHack's
		# keyboard instruction in scrollback, away from later prompts.
		groups = groups.filter(func(group: Array) -> bool:
			var line := str(group[0].text)
			if _started_walking and (", welcome to NetHack!" in line or ", welcome back to NetHack!" in line):
				return false
			return line != "Where do you want to travel to?" and not line.begins_with("(For instructions type "))
		var found := false
		for i in range(groups.size() - 1, -1, -1):
			var entry: Dictionary = groups[i][0]
			# On arrival NetHack can describe the same floor item on
			# both sides of the greeting. Keep both lines in History.
			if entry.text.begins_with("You see here ") and i + 1 < groups.size():
				var next: Dictionary = groups[i + 1][0]
				if entry.text == next.text and entry.turn == next.turn:
					groups.remove_at(i)
					continue
			if entry.text in ["You find a hidden door.", "You find a hidden passage."]:
				found = true
				# An extra click after discovery really spends a turn.
				# Keep the cost without implying the discovery failed.
				if i + 1 < groups.size() and groups[i + 1][0].has("search_turns"):
					var extra: Array = groups[i + 1]
					var turns := int(extra[0].search_turns) * int(extra[1])
					var again: Dictionary = extra[0].duplicate()
					again.caption = "Searched again · %d %s" % [turns, "turn" if turns == 1 else "turns"]
					groups[i + 1] = [again, 1]
			elif entry.has("search_turns") and (found or (i + 1 < groups.size() and groups[i + 1][0].has("search_turns"))):
				groups.remove_at(i)
	var last := groups.size() - back
	var shown := groups.slice(maxi(0, last - _capacity()), last)
	# A repeat of the newest line only bumps its count (no new slide-in).
	var repeat: bool = animate and not _lines.is_empty() and not shown.is_empty() and is_instance_valid(_lines[-1]) \
		and _lines[-1].get_meta("base", "") == str(shown[-1][0].text) and int(shown[-1][1]) > int(_lines[-1].get_meta("count", 1))
	# Removed at once (not at the end of the frame), so the old lines never
	# share the layout with the new ones.
	for label in _lines:
		if is_instance_valid(label):
			remove_child(label)
			label.queue_free()
	_lines.clear()
	if is_instance_valid(_back_hint):
		remove_child(_back_hint)
		_back_hint.queue_free()
	for i in shown.size():
		var label := _make_label(shown[i][0], int(shown[i][1]))
		if back == 0 and i == shown.size() - 1 and shown[i][0].has("search_turns"):
			_suggest_route(label, shown[i][0], int(shown[i][1]))
		add_child(label)
		_lines.append(label)
		if i == shown.size() - 1 and animate:
			if repeat:
				label.modulate.a = 0.6
				label.create_tween().tween_property(label, "modulate:a", 1.0, 0.15)
			else:
				label.modulate.a = 0.65
				label.create_tween().tween_property(label, "modulate:a", 1.0, 0.12)
	if back > 0:
		_back_hint = Label.new()
		_back_hint.text = "▼  %d newer  —  scroll down to return" % back
		_back_hint.add_theme_font_override("font", UiTheme.italic_font())
		_back_hint.add_theme_font_size_override("font_size", 16)
		_back_hint.add_theme_color_override("font_color", UiTheme.GOLD)
		_back_hint.add_theme_constant_override("outline_size", 6)
		_back_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		_back_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_back_hint)
	if is_instance_valid(_notice):
		move_child(_notice, -1)
	_restyle()


## Change only the live result. The history retains the exact count and
## a discovery or first-pass reminder always takes precedence.
func _suggest_route(label: Label, entry: Dictionary, count: int) -> void:
	if entry.has("caption") or entry.search_at != state.map.hero or not App.instance.settings.exploration_tips:
		return
	var turns := count * int(entry.search_turns)
	if turns < Wayfinding.SUGGEST_ALTERNATIVE_AFTER:
		return
	var ways := state.wayfinding
	if ways.has_other_routes():
		label.set_meta("route_at", entry.search_at)
		label.text = "Searched %d turns · Other routes on map" % turns
	elif ways.stalled:
		var next := ways.next_wall()
		if next != Wayfinding.NONE and not ways.revisiting(next):
			label.set_meta("route_at", entry.search_at)
			label.text = "Searched %d turns · Try a new wall" % turns


var _back_hint: Label


func _make_label(entry: Dictionary, count: int) -> Label:
	var label := Label.new()
	label.set_meta("base", entry.text)
	label.set_meta("search", entry.has("search_turns"))
	label.set_meta("count", count)
	var caption := str(entry.get("caption", entry.text))
	label.text = caption if count == 1 else "%s  ×%d" % [caption, count]
	if count > 1 and entry.has("search_turns"):
		label.text = "Searched for %d turns. No luck yet." % (count * int(entry.search_turns))
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(100, 0)
	label.add_theme_font_size_override("font_size", 17 if get_viewport_rect().size.y < 800 else 19)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.add_theme_color_override("font_color", UiTheme.BAD.lightened(0.15) if entry.urgent else MessageLog.category_color(str(entry.get("category", "info"))))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _restyle() -> void:
	var count := _lines.size()
	for i in count:
		# Scrolled back, every line reads at full strength.
		var age := 0 if back > 0 else count - 1 - i
		var target := 1.0 if age == 0 else clampf(0.92 - age * 0.12, 0.35, 1.0)
		# A further click on Search should leave the actual discovery,
		# warning or hit above it more prominent than routine feedback.
		if back == 0 and count > 1 and _lines[-1].get_meta("search", false) and not _lines[-2].get_meta("search", false):
			if age == 0:
				target = 0.84
			elif age == 1:
				target = 1.0
		# Fade the lettering but keep its outline over bright floor tiles.
		var color := _lines[i].get_theme_color("font_color")
		_lines[i].add_theme_color_override("font_color", Color(color, 1.0 if _high_contrast else target))


## Set while a large panel covers the screen: the feed steps back.
var dimmed := false


var _rest := 0.0
## True while a dialog covers the game (set by the HUD): the feed then
## stays asleep under it.
var covered := Callable()


func _process(delta: float) -> void:
	# Settings preview can change while the same messages are on screen.
	if _high_contrast != App.instance.settings.high_contrast:
		_high_contrast = App.instance.settings.high_contrast
		_restyle()
	_idle += delta
	var under_dialog: bool = dimmed or (covered.is_valid() and covered.call())
	if modulate.a < 0.6 and not under_dialog and _over_text(get_global_mouse_position(), true):
		_rest += delta
		if _rest > 0.35:
			_idle = 0.0
			modulate.a = 0.7
	else:
		_rest = 0.0
	# While NetHack waits on a question the feed may hold its context: no
	# idle fade then.
	var asking := state != null and not (str(state.request.get("kind", "")) in ["command", "busy", ""])
	var fade := not _high_contrast and _idle > IDLE_FADE_AFTER and not asking and back == 0
	var target := 0.15 if dimmed else (0.45 if fade else 1.0)
	modulate.a = lerpf(modulate.a, target, minf(1.0, delta * (14.0 if target > modulate.a else 2.0)))


## When the bottle art changes on identification, connect the two names.
## Require the same public stack in consecutive inventory snapshots.
func _bottle_changed() -> void:
	var bottles := {}
	for item in state.inventory:
		var id := int(item.get("objectId", 0))
		if id <= 0 or item.get("publicClass") != "potion":
			continue
		var appearance := str(item.get("semanticAppearance", ""))
		if item.get("semanticKnown") == false and appearance.ends_with(" potions"):
			bottles[id] = appearance.left(-1)
		elif _unidentified_potions.has(id) and item.get("semanticKnown") == true and item.get("semanticName", "") != "":
			flash_notice("%s → %s" % [ItemText.sentence(_unidentified_potions[id]), ItemText.sentence(item.semanticName)])
	_unidentified_potions = bottles


var _notice: Label


func _clear_notice() -> void:
	if is_instance_valid(_notice):
		remove_child(_notice)
		_notice.queue_free()
		_notice = null


## An invalid answer can be corrected immediately. Retire the directions
## with the question even if the usual display time hasn't elapsed.
func prompt_hint(text: String) -> void:
	flash_notice(text)
	_notice.set_meta("prompt_hint", true)


func empty_quiver() -> void:
	flash_notice("Quiver empty")
	_notice.set_meta("empty_quiver", true)


func clear_prompt_hint() -> void:
	if is_instance_valid(_notice) and _notice.has_meta("prompt_hint"):
		_clear_notice()


## A transient UI hint (not a game message, never logged). The most
## recent one replaces its predecessor so it cannot bury the game log.
func flash_notice(text: String) -> void:
	_clear_notice()
	var label := Label.new()
	_notice = label
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = 3
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.text = text
	label.add_theme_font_override("font", UiTheme.italic_font())
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", UiTheme.GOLD)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	var tween := label.create_tween()
	tween.tween_interval(2.2)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(label.queue_free)
	_idle = 0.0
