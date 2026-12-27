class_name ActionBar
extends Control
## The position of a frequently used command should never depend on which
## square the hero just stepped onto. Nearby actions get their own row.

var screen: GameScreen
var quick: QuickBar
var _dock: PanelContainer
var _rail: HBoxContainer
var _row: HBoxContainer
var _context_box: HBoxContainer
var landmarks: MapLandmarks
var _buttons: Dictionary = {}
var keycaps: Dictionary = {}
var _tip: Label
var _aiming := false
var _browsing := false
var _pad_action: Dictionary = {}
var _tile_shortcut := ""
var _trigger_actions := {}
var _route_preview_held := false
var _guarded_press := Vector2.INF
var _guarded_until := 0
var _repeat_action := ""
var here: Button
var guide: Button
var mode_button: Button
var run_button: Button
var rest_count: RestCounter

const ACTIONS := [
	{"id": "inventory", "label": "Inventory", "key": "i", "ui": "inventory", "art": "inventory-action-icon", "tip": "Manage your pack, equipment and quick items"},
	{"id": "search", "label": "Search", "key": "s", "keys": "s", "art": "brass-lantern", "tip": "Spend one turn searching nearby squares for secrets"},
	{"id": "wait", "label": "Wait", "key": ".", "keys": ".", "art": "wait-action-icon", "tip": "Stand still for one turn"},
	{"id": "rest", "label": "Rest", "key": "", "tip": "Rest to recover Health and Power. Danger can interrupt you."},
	{"id": "cast", "label": "Cast", "key": "Z", "keys": "Z", "art": "wand-class-icon", "tip": "Cast a spell"},
	{"id": "spells", "label": "Spells", "key": "+", "keys": "+", "art": "spellbook-class-icon", "tip": "Review and arrange your spells"},
	{"id": "look", "label": "Look", "key": ";", "ui": "look", "art": "lenses", "tip": "Look closely at a square"},
	{"id": "map", "label": "Map", "key": "Tab", "ui": "overview", "art": "magic-mapping-scroll", "tip": "Full map · Find known stairs, doors and passages"},
	{"id": "commands", "label": "Commands", "key": "F8", "ui": "palette", "art": "book-of-the-dead", "tip": "Find any command by name"},
	{"id": "menu", "label": "Menu", "key": "Esc", "ui": "game_menu", "art": "", "tip": "Settings, messages, saving and more"},
]
const TILE_MENUS := {"quaff-fountain": "Fountain options…", "quaff-sink": "Sink options…", "sit": "Throne options…", "offer": "Altar options…",
	"descend-shaft": "Descent options…", "eat-floor": "Food options…", "read-here": "Inscription…", "debris": "Debris…"}
const PAD_KEYS := {"inventory": "X", "commands": "Y", "menu": "Start", "map": "Back", "look": "R3", "cast": "RT+RB", "spells": "RT+LB"}
const ACTION_ART := {"quaff-fountain": "fountain", "quaff-sink": "sink", "sit": "throne", "offer": "altar",
	"push": "boulder", "boulder-options": "boulder", "follow": "speed-boots", "bend": "low-boots", "debris": "pickup-action-icon", "search-many": "brass-lantern", "next-wall": "low-boots", "pickup": "pickup-action-icon", "loot": "chest", "locked-box": "chest", "open": "open-door-action-icon", "locked-door": "open-door-action-icon",
	"untrap-here": "chest", "pay": "gold-piece", "lock-unlock": "skeleton-key", "lock-kick": "low-boots", "eat-floor": "food-class-icon", "descend-shaft": "stairs-down-action-icon"}


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -114
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -8
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_dock = PanelContainer.new()
	UiTheme.frame(_dock, 10, 22)
	var tray := _dock.get_theme_stylebox("panel") as StyleBoxFlat
	tray.bg_color = Color("0a141cfa")
	tray.border_color = Color("967343")
	center.add_child(_dock)
	var row := HBoxContainer.new()
	_row = row
	row.add_theme_constant_override("separation", 7)
	_dock.add_child(row)
	quick = QuickBar.new()
	quick.setup(screen)
	for spec in ACTIONS:
		var button := _make_button("", false)
		button.name = str(spec.id).capitalize()
		button.text = spec.label
		button.tooltip_text = spec.tip
		var keycap := UiTheme.keycap()
		button.add_child(keycap)
		keycaps[spec.id] = keycap
		button.pressed.connect(_on_pressed.bind(spec))
		_buttons[spec.id] = button
		if spec.id == "search":
			button.mouse_entered.connect(screen.world.show_search_area.bind(true))
			button.mouse_exited.connect(screen.world.show_search_area.bind(false))
		if spec.id == "rest":
			var stack := VBoxContainer.new()
			row.add_child(stack)
			button.custom_minimum_size = Vector2(0, 36)
			button.size_flags_vertical = Control.SIZE_EXPAND_FILL
			stack.add_child(button)
			_add_rest_count(stack)
			continue
		if spec.id == "look":
			_separator(row)
		_tile(button, spec.art)
		if spec.id == "commands":
			_set_tile_style(button, UiTheme.GOLD)
		row.add_child(button)
		if spec.id == "inventory":
			_set_tile_style(button, UiTheme.TEAL)
			button.set_drag_forwarding(Callable(), _can_take_here, _take_here)
			row.add_child(quick)
			_separator(row)
			var movement := VBoxContainer.new()
			movement.add_theme_constant_override("separation", 3)
			row.add_child(movement)
			mode_button = _movement_button(movement, "Walk")
			mode_button.pressed.connect(_choose_mode)
			mode_button.draw.connect(_mode_arrow)
			run_button = _movement_button(movement, "Run")
			run_button.pressed.connect(_toggle_run)
			screen.input_router.move_mode_changed.connect(_show_mode)
			_show_mode(screen.input_router.move_mode)

	_rail = HBoxContainer.new()
	_rail.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_rail.offset_right = -20
	_rail.offset_top = -53
	_rail.offset_bottom = -11
	_rail.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_rail.alignment = BoxContainer.ALIGNMENT_END
	_rail.add_theme_constant_override("separation", 8)
	_rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rail)
	_tip = UiTheme.caption("", UiTheme.INK_DIM, 17)
	_tip.add_theme_constant_override("outline_size", 6)
	_rail.add_child(_tip)
	_context_box = HBoxContainer.new()
	_context_box.add_theme_constant_override("separation", 8)
	_context_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rail.add_child(_context_box)
	here = _make_button("My tile", false)
	here.tooltip_text = "Actions on your square. You can also click your hero."
	here.pressed.connect(open_here)
	_rail.add_child(here)
	guide = _make_button("", false)
	guide.tooltip_text = "Field guide and game manual"
	guide.pressed.connect(func() -> void: screen.input_router.open_ui("help"))
	_rail.add_child(guide)
	landmarks = MapLandmarks.new()
	landmarks.setup(screen)
	for button in [landmarks.back, landmarks.walk]:
		button.gui_input.connect(_remember_press.bind(button))
	_rail.add_child(landmarks)
	landmarks.visibility_changed.connect(_show_tip)
	landmarks.selection_changed.connect(_show_tip)
	resized.connect(_layout)
	_layout.call_deferred()
	screen.state.spells_changed.connect(_layout)
	screen.state.request_changed.connect(_after_request)
	screen.state.map_changed.connect(_refresh_context)
	screen.world.cell_hovered.connect(_highlight_attack)
	screen.state.message_added.connect(_on_message)
	screen.state.hero_moved.connect(func(_f: Vector2i, _t: Vector2i) -> void:
		lock_actions.clear()
		_locked_steps.clear()
		_opening = Wayfinding.NONE)
	relabel()


func _can_take_here(_at: Vector2, data: Variant) -> bool:
	return PilePeek.can_take(screen, data)


func _take_here(_at: Vector2, data: Variant) -> void:
	screen.input_router.take_from_hud(int(data.floor_id))


func _separator(row: HBoxContainer) -> void:
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(1, 56)
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.color = Color(UiTheme.BRASS, 0.65)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(line)


func _set_tile_style(button: Button, accent := Color.TRANSPARENT) -> void:
	var color := UiTheme.GOLD if accent.a == 0 else accent
	var normal := UiTheme.button_style(Color("14222b"), Color("253742"), 5)
	if accent.a > 0:
		button.add_theme_font_override("font", UiTheme.bold_font())
		button.add_theme_color_override("font_color", color.lightened(0.22))
		normal.bg_color = UiTheme.WELL.lerp(accent, 0.13)
		normal.border_color = Color(accent, 0.55)
	var hover := UiTheme.button_style(UiTheme.PANEL_RAISED.lerp(color, 0.18), Color(color, 0.9), 5)
	var pressed := UiTheme.button_style(UiTheme.PANEL_RAISED.lerp(color, 0.32), color, 5)
	for box: StyleBoxFlat in [normal, hover, pressed]:
		box.content_margin_left = 9
		box.content_margin_right = 9
		box.content_margin_top = 10
		box.content_margin_bottom = 6
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)


func _tile(button: Button, asset: String) -> void:
	button.custom_minimum_size = Vector2(76, 80)
	_set_tile_style(button)
	button.expand_icon = true
	button.add_theme_constant_override("v_separation", 4)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	if asset != "":
		UiTheme.icon_button(button, asset, 40)
	else:
		# Reserve icon space above the text for a familiar three-line menu.
		var space := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
		button.icon = ImageTexture.create_from_image(space)
		button.draw.connect(func() -> void:
			var x := button.size.x * 0.5
			for y in [24, 32, 40]:
				button.draw_line(Vector2(x - 13, y), Vector2(x + 13, y), UiTheme.GOLD, 3.0, true))


func _layout() -> void:
	if not is_inside_tree():
		return
	var width := get_viewport_rect().size.x
	var compact := width < 1550
	_row.add_theme_constant_override("separation", 4 if compact else 7)
	quick.custom_minimum_size.x = clampf((width - 440) * 0.355, 304 if width < 1140 else 322, 458)
	# Learning the first spell lights up the same slots. Keep Inventory
	# and the whole row in place even while the pointer is on a button.
	_buttons.spells.visible = width >= 1470
	_buttons.look.visible = width >= 1360
	_buttons.map.visible = width >= 1260
	guide.visible = not _aiming
	for spec in ACTIONS:
		var button: Button = _buttons[spec.id]
		if spec.id in ["cast", "spells"]:
			button.disabled = screen.state.known_spells == 0
			button.tooltip_text = "Study a spellbook first" if button.disabled else spec.tip
			button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
			button.mouse_default_cursor_shape = Control.CURSOR_ARROW if button.disabled else Control.CURSOR_POINTING_HAND
		button.add_theme_font_size_override("font_size", 16 if compact else 17)
	relabel()
	_last_context_key = ""
	_refresh_context()


func _hint_key(spec: Dictionary) -> String:
	if not _rail.visible or _aiming or _buttons[spec.id].disabled:
		return ""
	if not GamepadRouter.active:
		if spec.id == "menu" and screen.input_router.move_mode != "walk":
			return ""
		return str(spec.key)
	if _browsing and spec.id in ["cast", "spells"]:
		return ""
	if _route_preview_held and spec.id == "inventory":
		return ""
	if _route_preview_held and not _browsing:
		if spec.id == "commands":
			return ""
		if spec.id == "search" and _trigger_actions.has("search-many"):
			return ""
	if spec.id == "search" and not _browsing and _pad_action.is_empty():
		return "A"
	return str(PAD_KEYS.get(spec.id, ""))


func relabel() -> void:
	if landmarks.visible:
		landmarks.refresh()
	guide.text = "Guide"
	if Motion.key_hints() and (GamepadRouter.active or size.x >= 1200):
		guide.text = GamepadRouter.hint("Guide  F1", "Guide  RT+X")
	quick._queue_refresh()
	# Keep each button alive through a change of input device, especially
	# the first click after the player puts down the controller.
	_refresh_keycaps()
	for button in _context_box.get_children():
		if button.has_meta("alternate_kick"):
			button.visible = not GamepadRouter.active
		if button.has_node("Shortcut"):
			_fit_shortcut(button)
	_show_tip()
	if not _trigger_actions.is_empty():
		_sync_route_preview.call_deferred()


func _refresh_keycaps() -> void:
	for spec in ACTIONS:
		var key := _hint_key(spec)
		var cap: Label = keycaps[spec.id]
		cap.text = key
		if spec.id == "search":
			_primary_badge(cap)
		cap.visible = key != "" and Motion.key_hints()
		cap.reset_size()
		if spec.id in ["cast", "spells"]:
			# Give the two-button shortcut its own row above the icon.
			var pad := cap.visible and GamepadRouter.active
			if pad:
				cap.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 2)
			else:
				cap.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 3)
			for style in ["normal", "hover", "pressed"]:
				_buttons[spec.id].get_theme_stylebox(style).content_margin_top = 22 if pad else 10


## Keep punctuation keys separate from the verb. A comma at the end
## of an item name otherwise looks like part of the name.
func _add_shortcut(button: Button, keys: String, pad_key: String) -> void:
	var key := keys if keys.length() == 1 and keys.unicode_at(0) >= 33 else ""
	if key == "" and pad_key == "":
		return
	var cap := UiTheme.keycap()
	cap.name = "Shortcut"
	cap.set_meta("keyboard", key)
	cap.set_meta("pad", pad_key)
	cap.set_meta("label", button.text)
	button.add_child(cap)
	for style in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(style, button.get_theme_stylebox(style).duplicate())
	_fit_shortcut(button)


# The same bright badge follows the controller's primary action between
# the dock and the square the hero occupies.
static func _primary_badge(cap: Label) -> void:
	var primary := GamepadRouter.active and cap.text == "A"
	cap.add_theme_color_override("font_color", UiTheme.WELL if primary else Color("edcf9b"))
	cap.get_theme_stylebox("normal").bg_color = UiTheme.TEAL if primary else Color("071016e6")


func _fit_shortcut(button: Button) -> void:
	var cap := button.get_node("Shortcut") as Label
	cap.text = GamepadRouter.hint(cap.get_meta("keyboard"), cap.get_meta("pad"))
	_primary_badge(cap)
	if cap.get_meta("pad") == "L3":
		button.text = GamepadRouter.hint(cap.get_meta("label"), TILE_MENUS.get(button.get_meta("action_id"), cap.get_meta("label")))
	if button.has_meta("ranged_choice"):
		button.text = GamepadRouter.hint(button.get_meta("ranged_choice"), cap.get_meta("label"))
	if button.has_meta("door_options"):
		button.text = GamepadRouter.hint(cap.get_meta("label"), button.get_meta("door_options"))
	cap.visible = Motion.key_hints() and not cap.text.is_empty()
	cap.add_theme_font_size_override("font_size", 19 if cap.text == "," else 15)
	cap.reset_size()
	cap.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 8)
	var right := cap.size.x + 16 if cap.visible else 12.0
	# Reserve the longer wording from the start. Repeating Search and
	# walking to the next or an earlier wall keep the same two targets.
	match button.get_meta("action_id", ""):
		"search-many": button.custom_minimum_size.x = 232.0 + right
		"next-wall": button.custom_minimum_size.x = 155.0 + right
	var direction := button.get_node_or_null("Direction") as Control
	if direction:
		var half := direction.pivot_offset
		direction.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
		direction.offset_left = -right - 2.0 * half.x + 4.0
		direction.offset_right = -right + 4.0
		direction.offset_top = -half.y
		direction.offset_bottom = half.y
		right += 2.0 * half.x + 4.0
	for style in ["normal", "hover", "pressed"]:
		button.get_theme_stylebox(style).content_margin_right = right


func _make_button(text: String, primary: bool) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size = Vector2(0, 42)
	button.text = text
	button.add_theme_font_size_override("font_size", 17)
	if primary:
		UiTheme.accent_button(button)
	return button


func _on_pressed(spec: Dictionary) -> void:
	if spec.id != "map" and not screen.input_router.can_use_map_actions():
		screen.hud.feed.prompt_hint("Finish the current prompt first.")
		return
	if spec.has("ui"):
		screen.input_router.open_ui(spec.ui)
	elif spec.id == "rest":
		screen.input_router.send_rest(int(rest_count.value))
	elif spec.has("keys"):
		screen.input_router.send_command(str(spec["keys"]))


func _movement_button(stack: VBoxContainer, label: String) -> Button:
	var button := _make_button(label, false)
	button.custom_minimum_size = Vector2(95, 36)
	button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 16)
	stack.add_child(button)
	return button


func _toggle_run() -> void:
	if screen.input_router.can_use_map_actions():
		screen.input_router.move_mode = "rush" if screen.input_router.move_mode == "walk" else "walk"


func _choose_mode() -> void:
	if screen.input_router.can_use_map_actions():
		screen.input_router.open_ui("movement")


func _show_mode(mode: String) -> void:
	var active := mode != "walk"
	var spec: Array = MovementMenu.MODES["run" if mode == "rush" else mode]
	mode_button.text = "Run" if mode == "rush" else "Long run" if mode == "run" else mode.capitalize()
	mode_button.tooltip_text = (spec[2] if mode != "rush" else "Run straight once.") + " Click for movement options."
	if mode == "run":
		mode_button.icon = null
	else:
		UiTheme.icon_button(mode_button, spec[1], 22)
	run_button.text = "Cancel" if active else "Run"
	run_button.tooltip_text = "Return to Walk" if active else "Run straight once. Stop at forks, bends or danger."
	if active:
		run_button.icon = null
	else:
		UiTheme.icon_button(run_button, "speed-boots", 23)
	var color := UiTheme.BAD if mode == "fight" else UiTheme.GOLD
	mode_button.add_theme_color_override("font_color", color if active else UiTheme.INK)
	for button in [mode_button, run_button]:
		_set_tile_style(button)
		if active and button == mode_button:
			button.add_theme_stylebox_override("normal", UiTheme.button_style(UiTheme.PANEL_SOLID.lerp(color, 0.2), color))
		for key in ["normal", "hover", "pressed"]:
			var box: StyleBoxFlat = button.get_theme_stylebox(key)
			box.set_content_margin_all(3)
			if button == mode_button:
				box.content_margin_right = 14
	if _tip:
		_refresh_keycaps()
		_show_tip()


func _mode_arrow() -> void:
	var p := Vector2(mode_button.size.x - 9, mode_button.size.y / 2 - 2)
	mode_button.draw_polyline(PackedVector2Array([p + Vector2(-4, 4), p, p + Vector2(4, 4)]), UiTheme.GOLD, 2.0, true)


func _add_rest_count(stack: VBoxContainer) -> void:
	rest_count = RestCounter.new()
	stack.add_child(rest_count)
	for button in [rest_count.less, rest_count.count, rest_count.more]:
		button.mouse_entered.connect(screen.input_router.clear_hover)


var _tip_covered := false


func set_tip_covered(covered: bool) -> void:
	_tip_covered = covered
	_show_tip()


func set_browsing(on: bool) -> void:
	_browsing = on
	relabel()


func set_aiming(aiming: bool) -> void:
	_aiming = aiming
	_refresh_keycaps()
	_show_tip()


var _cursor_here := true


func set_map_cursor(cell: Vector2i) -> void:
	var at_hero := cell == screen.state.map.hero or cell == Wayfinding.NONE
	if _cursor_here != at_hero:
		_cursor_here = at_hero
		_show_tip()


## Many players stay in the overview between moves. Keep the same button
## for what they just landed on, especially when a trap interrupts travel.
func map_primary() -> Dictionary:
	if not landmarks.visible or _pad_action.is_empty():
		return {}
	if GamepadRouter.active and not _cursor_here:
		return {}
	if landmarks.selected != Wayfinding.NONE and (GamepadRouter.active or _pad_action.id != "struggle"):
		return {}
	if _pad_action.id in ["struggle", "pickup", "loot", "locked-box", "stairs"]:
		return _pad_action
	return {}


func _show_tip() -> void:
	var standard := not (_browsing or _aiming or landmarks.visible)
	var local := map_primary()
	_context_box.visible = standard or not local.is_empty()
	for button in _context_box.get_children():
		if standard:
			# Following a marker is a separate travel command. While
			# choosing a run direction it can imply a different destination.
			var follow: bool = button.get_meta("action_id", "") == "follow"
			button.visible = not (follow and screen.input_router.running()) \
					and (not GamepadRouter.active or not button.has_meta("alternate_kick"))
		else:
			var id := str(button.get_meta("action_id", ""))
			button.visible = not local.is_empty() and (id == local.id or (local.id == "stairs" and id == "wait-pet"))
	var named_menu := GamepadRouter.active and _tile_shortcut != ""
	here.visible = standard and not named_menu
	here.text = "My tile  L3" if GamepadRouter.active and Motion.key_hints() else "My tile"
	guide.visible = standard
	if landmarks.visible:
		_tip.hide()
		return
	if _browsing:
		_tip.text = "D-pad  Browse   ·   L3  Options   ·   B  Back"
		_tip.visible = Motion.key_hints()
		return
	if _aiming:
		_tip.text = "Right-click to cancel"
		_tip.show()
		return
	if _tip_covered:
		_tip.hide()
		return
	_tip.visible = Motion.key_hints() and screen.state.status.turn() <= 6 and _context_box.get_child_count() == 0 and size.x >= 1360
	_tip.text = GamepadRouter.hint("Click the floor to walk   ·   Right-click for actions", "Left stick  Move   ·   A  Search   ·   LT  Quick items")
	if screen.input_router.move_mode != "walk":
		_tip.visible = not GamepadRouter.active and size.x >= 1360 and _context_box.get_child_count() == 0
		_tip.text = "Click to attack once   ·   Esc to cancel" if screen.input_router.move_mode == "fight" else "Choose a direction   ·   Esc to cancel"


var _last_context_key := ""
const MAX_CONTEXT := 3
## Follow-ups offered after NetHack reports a lock ("This door is locked").
var lock_actions: Array[Dictionary] = []
var _locked_steps: Array[Vector2i] = []
var _opening := Wayfinding.NONE
var _walking_route := false
var _arrived_by_route := false
var _heading := Vector2i.ZERO
var _route_press := Vector2.INF


## A route can disappear under a stationary pointer. Its next click
## must not start map travel to whatever tile took the button's place.
func _remember_press(event: InputEvent, button: Button) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = button.get_global_transform() * event.position
		var id := str(button.get_meta("action_id", ""))
		if button == landmarks.walk or button == landmarks.back or id == "stairs" or (landmarks.visible and id == "pickup"):
			guard_repeat(point)
		elif id in ["pickup", "search-many"]:
			guard_repeat(point, id)
		elif id == "struggle":
			_guarded_press = point
			_guarded_until = 0
			_repeat_action = ""
		else:
			_route_press = point


func guard_repeat(point: Vector2, same_action := "") -> void:
	_repeat_action = same_action
	_guarded_press = point
	_guarded_until = Time.get_ticks_msec() + 800


func _input(event: InputEvent) -> void:
	# Absorb a quick repeat on a button that just disappeared. Moving
	# the pointer or changing input method cancels the grace period.
	if _guarded_press != Vector2.INF:
		if (_guarded_until > 0 and Time.get_ticks_msec() >= _guarded_until) \
				or (event is InputEventMouse and event.position.distance_to(_guarded_press) > 8.0) \
				or event is InputEventKey or event is InputEventJoypadButton:
			_guarded_press = Vector2.INF
		elif event is InputEventMouseMotion and _guarded_until > 0 and event.button_mask == 0:
			# A repeat can send motion at the very same point. Do not
			# preview a walk to the tile behind the vanished button.
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and (_guarded_until > 0 or not screen.state.can_struggle) and event.pressed:
			# Repeating Search is valid until it becomes Open door. Likewise
			# a second pickup must not start a walk after the item is gone.
			if _repeat_action != "":
				for button in _context_box.get_children():
					if button.get_meta("action_id", "") == _repeat_action and button.is_visible_in_tree() and button.get_global_rect().has_point(event.position):
						return
			get_viewport().set_input_as_handled()
	if _route_press == Vector2.INF:
		return
	if (event is InputEventMouse and event.position.distance_to(_route_press) > 8.0) \
			or event is InputEventKey or event is InputEventJoypadButton:
		_route_press = Vector2.INF


func over_finished_route(pos: Vector2) -> bool:
	return _arrived_by_route and pos.distance_to(_route_press) <= 8.0


func _after_request(request: Dictionary) -> void:
	if request.get("kind") == "command":
		if not screen.state.can_struggle and _guarded_press != Vector2.INF and _guarded_until == 0:
			_guarded_until = Time.get_ticks_msec() + 800
		_arrived_by_route = _walking_route
		_walking_route = false
		if not _arrived_by_route:
			_heading = Vector2i.ZERO
			_route_press = Vector2.INF
	_refresh_context()


## A lock is known from NetHack's message only when its direction is
## unambiguous. A different closed door still offers the ordinary Open.
func known_lock(cell: Vector2i) -> bool:
	if lock_actions.is_empty() or App.instance.settings.contextual_prompts == "off":
		return false
	var dir := screen.state.direction_key(cell - screen.state.map.hero)
	if dir == "" or Terrain.classify(screen.state.map.cell(cell)).kind != Terrain.Kind.DOOR_CLOSED:
		return false
	return lock_actions.all(func(action: Dictionary) -> bool: return action.get("dir", "") == dir)


## RT+A searches the highlighted walls. RT+Y follows the offered
## route. Its destination is always known before the first step.
func hold_route_preview(held: bool) -> void:
	_route_preview_held = held
	_refresh_keycaps()
	if not _trigger_actions.is_empty():
		_sync_route_preview()


func _sync_route_preview() -> void:
	if not is_inside_tree() or not screen.hud.minimap:
		return
	var mini := screen.hud.minimap
	var walk: Dictionary = _trigger_actions.get("route", {})
	if GamepadRouter.active and not _browsing and not walk.is_empty() and (_route_preview_held or walk.primary) and screen.input_router.can_use_map_actions():
		mini.preview_route(walk.destination, walk.id)
	else:
		for id in ["next-wall", "follow", "bend"]:
			mini.clear_action_preview(id)


func use_trigger_shortcut(id: String) -> bool:
	if not _trigger_actions.has(id) or _browsing:
		return false
	_run_action(_trigger_actions[id])
	return true


func open_here() -> void:
	if screen.input_router.can_use_map_actions():
		screen.dialogs.open_context_menu(screen.state.map.hero, here.get_global_rect().position, false, _tile_shortcut if GamepadRouter.active else "")


## The A badge and the action come from the same visible choice. An
## adjacent arrow describes a movement, never a reason to move on A.
func press_primary() -> void:
	if not screen.input_router.can_use_map_actions():
		return
	if _pad_action.is_empty():
		screen.input_router.send_command("s")
	else:
		_run_action(_pad_action)


func _preview_attack(target: Vector2i) -> void:
	if not screen.input_router.can_use_map_actions():
		return
	screen.world.set_hovered(target, true)
	if screen.input_router.move_mode == "walk":
		screen.hud.inspector.show_cell(target, screen.world.screen_of_cell(target))


## Keep the nearby attacks in place. While previewing a specific enemy
## on the map, let its own highlight take precedence over other targets.
func _highlight_attack(cell: Vector2i) -> void:
	var aiming := CellActions._hostile(screen.state, cell)
	for button in _context_box.get_children():
		if button.has_meta("target"):
			button.self_modulate = Color("c0c8ce") if aiming and button.get_meta("target") != cell else Color.WHITE


func _run_action(action: Dictionary) -> void:
	if not screen.input_router.can_use_map_actions():
		return
	if action.id == "boulder-options":
		var dest: Vector2i = action.destination
		var intent := CellActions.click_intent(screen.state, dest)
		if intent.id == "boulder-options":
			screen.dialogs.open_context_menu(dest, screen.world.screen_of_cell(dest))
		elif intent.id == "push":
			screen.dialogs.open_context_menu(dest, screen.world.screen_of_cell(dest), false, "look")
		return
	if action.get("backtrack", false):
		var mark: Vector2i = action.destination
		screen.dialogs.open_context_menu(mark, screen.world.screen_of_cell(mark))
		return
	if action.id in ["follow", "bend", "next-wall"]:
		_walking_route = true
		_heading = action.get("step", Vector2i.ZERO)
	if action.id == "melee" and action.get("choose_attack", false):
		# A passage button can become an attack under the pointer. Offer
		# the same shot or melee choice as clicking the creature itself.
		if CellActions.can_melee(screen.state, action.destination, action.actor):
			screen.dialogs.open_context_menu(action.destination, screen.world.screen_of_cell(action.destination))
		return
	if action.id == "open":
		_opening = action.destination
	elif action.id == "locked-box":
		var here_cell := screen.state.map.hero
		screen.dialogs.open_context_menu(here_cell, screen.world.screen_of_cell(here_cell), true)
		return
	elif action.id == "locked-door":
		if known_lock(action.destination):
			screen.dialogs.open_context_menu(action.destination, screen.world.screen_of_cell(action.destination))
		return
	screen.dialogs.confirm_action(action, screen.input_router.run_cell_action.bind(screen.state.map.hero, action))


static var RESOLVED_LOCK := RegEx.create_from_string("succeed in (picking|unlocking|forcing)|crashes open|you break open|door opens|shatters|totally destroyed|you open the|you unlock")


func _on_message(entry: Dictionary) -> void:
	# Lines restored with a saved game's history are not news.
	if entry.get("history", false):
		return
	var text := str(entry.text).to_lower()
	# The lock is dealt with: picked, forced, kicked in, or the door is open.
	if not _locked_steps.is_empty() and RESOLVED_LOCK.search(text) != null:
		_locked_steps.clear()
		lock_actions.clear()
		_opening = Wayfinding.NONE
		_last_context_key = ""
		_refresh_context()
		return
	if text in ["thwack!!", "whammm!!"] and _locked_steps.size() == 1 and known_lock(screen.state.map.hero + _locked_steps[0]):
		screen.hud.feed.flash_notice("Still locked")
		return
	if not text.contains("door is locked"):
		return
	# Remember the door, not the letter of an item in the pack.
	_locked_steps.clear()
	var state := screen.state
	var bumped := state.last_direction
	if Terrain.classify(state.map.cell(state.map.hero + bumped)).kind == Terrain.Kind.DOOR_CLOSED:
		_locked_steps.append(bumped)
	else:
		for delta in GameState.DIRECTION_ORDER:
			if Terrain.classify(state.map.cell(state.map.hero + delta)).kind == Terrain.Kind.DOOR_CLOSED:
				_locked_steps.append(delta)
	_last_context_key = ""
	_refresh_context()


func _refresh_lock_actions() -> void:
	lock_actions.clear()
	if _locked_steps.is_empty():
		return
	var state := screen.state
	var tool := CellActions._unlock_tool(state)
	var level := App.instance.settings.contextual_prompts
	if level == "off" or (level == "essential" and tool.is_empty()):
		return
	for delta in _locked_steps:
		if Terrain.classify(state.map.cell(state.map.hero + delta)).kind != Terrain.Kind.DOOR_CLOSED:
			continue
		var dir := state.direction_key(delta)
		if not tool.is_empty():
			var unlock := CellActions._dir_act("lock-unlock", "Unlock with " + tool.name, "a" + tool.letter, dir, true)
			unlock.tool = tool.item
			lock_actions.append(unlock)
		if state.form_can_kick:
			lock_actions.append(CellActions._dir_act("lock-kick", "Kick it open", char(4), dir, true))


## Keep a forward step in its old position when another path appears.
## At a new fork, favor a single step over committing to a longer run.
func _passage_priority(action: Dictionary) -> int:
	if _arrived_by_route and action.step == _heading:
		return 0
	if action.get("backtrack", false):
		return 3
	return 1 if action.destination == screen.state.map.hero + action.step else 2


func _refresh_context() -> void:
	var state := screen.state
	var actions: Array[Dictionary] = []
	var was_ready := _rail.visible
	_rail.visible = state.is_waiting_for_command() and screen.input_router.manual_count < 0 and state.map.hero.x >= 0
	# Direction and target prompts own the buttons until they resolve.
	if was_ready != _rail.visible:
		relabel()
	if _rail.visible:
		_refresh_lock_actions()
		# A second click on the same door should offer choices. Keep
		# the neighboring runs in their original places and never put
		# a kick under the pointer. Keyboard bumps keep their shortcuts.
		var keep_door := _opening != Wayfinding.NONE and known_lock(_opening)
		if not keep_door:
			actions.append_array(lock_actions)
		for action in CellActions.for_cell(state, state.map.hero):
			# Ending a run belongs in the full square menu, never on the dock.
			if action.id == "struggle":
				actions.push_front(action)
			elif action.id == "stairs" and not action.has("danger"):
				actions.push_front(action)
			elif action.id == "loot" and not action.has("danger"):
				# Keep the box under the pointer. A second click after a
				# locked result should never pick up a heavy chest.
				var box := action
				if action.has("locked_name"):
					box = {"id": "locked-box", "label": action.locked_name + "…", "keys": "", "primary": true}
				actions.insert(1 if not actions.is_empty() and actions[0].id == "stairs" else 0, box)
			elif action.id in ["untrap-here", "pickup"] and action.primary:
				actions.append(action)
			elif action.id in ["quaff-fountain", "quaff-sink"] and not state.wayfinding.threatened:
				actions.append(action)
			elif action.id in ["debris", "wait-pet", "offer", "read-here", "sit", "eat-floor", "descend-shaft"]:
				actions.append(action)
		# Place runs against the fixed end of the row. A lock changing
		# state or a door disappearing cannot move a run under a click.
		var runs: Array[Dictionary] = []
		for action in CellActions.neighbour_actions(state):
			if state.can_struggle and action.id in ["follow", "bend", "pass-pet", "next-wall", "search-many"]:
				continue
			if action.id in ["follow", "bend"]:
				if _arrived_by_route and _heading != Vector2i.ZERO and action.step == -_heading:
					action["backtrack"] = true
					action.label = "Turn back… " + str(CellActions.ARROWS[action.step])
					action.tip = "Choose how to retrace your steps."
				runs.append(action)
				continue
			# Repeated clicks on Step into passage must stop at a newly
			# revealed boulder. Keep explicit pushes on the map unchanged.
			if action.id == "push" and state.blocked_boulder == action.destination and not CellActions.boulder_tool(state, action.destination).is_empty():
				action.id = "boulder-options"
				action.label = action.label.replace("Push boulder", "Dig or push…")
				action.keys = ""
			elif action.id == "push" and _arrived_by_route:
				action.id = "boulder-options"
				action.label = action.label.replace("Push boulder", "Boulder…")
				action.keys = ""
			if action.id == "open" and keep_door and action.destination == _opening:
				action = {"id": "locked-door", "label": action.label.replace("Open door", "Locked door…"),
					"keys": "", "destination": _opening, "primary": true}
			elif action.id == "open" and lock_actions.any(func(a: Dictionary) -> bool: return a.get("dir") == action.dir):
				continue
			actions.append(action)
		runs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return _passage_priority(a) < _passage_priority(b))
		actions.append_array(runs)
	var key := ",".join(actions.map(func(a: Dictionary) -> String: return str(a.id) + str(a.label) + str(a.keys) + str(a.get("tip", "")) + str(a.get("step", "")) + str(a.get("primary", false)) + str(a.get("destination", "")) + str(a.get("actor", "")) + str(a.get("choose_attack", false))))
	var pile := state.map.pile(state.map.hero)
	if pile.size() == 1:
		key += "|" + str(pile[0].get("objectId", 0)) + ItemText.display_name(pile[0])
	if key == _last_context_key:
		_show_tip()
		return
	_last_context_key = key
	_pad_action = {}
	_tile_shortcut = ""
	_trigger_actions.clear()
	for child in _context_box.get_children():
		_context_box.remove_child(child)
		child.queue_free()
	# Leave enough room for the message log, even at the largest UI scale.
	var companion := actions.any(func(a: Dictionary) -> bool: return a.id == "wait-pet")
	var searching_room := state.wayfinding.stalled and actions.any(func(a: Dictionary) -> bool: return a.id == "next-wall")
	var limit := MAX_CONTEXT if size.x >= 1450 or searching_room or companion else 2
	var overflow: Array[Dictionary] = []
	if actions.size() > limit:
		overflow = actions.slice(limit - 1)
		actions = actions.slice(0, limit - 1)
	# Keep stairs beside My tile when a nearby door, loot or pet
	# adds a choice. At a wall keep Search where Walk to wall was.
	var anchored: Button
	var unique_route := actions.filter(func(a: Dictionary) -> bool: return a.id in ["follow", "bend", "next-wall"]).size() == 1
	var on_stairs := actions.any(func(a: Dictionary) -> bool: return a.id == "stairs")
	var searching := actions.any(func(a: Dictionary) -> bool: return a.id == "search-many")
	# Keep Pick up beside Open for a box, or by My tile for food.
	var opening := actions.any(func(a: Dictionary) -> bool: return a.id in ["loot", "locked-box"])
	var anchor_id := "stairs" if on_stairs else "search-many" if searching else "pickup"
	if opening and anchor_id == "pickup":
		anchor_id = ""
	for action in actions:
		var danger := str(action.get("danger", ""))
		var accent := danger == ""
		if companion:
			accent = action.id == "wait-pet"
		elif on_stairs and not searching_room:
			accent = action.id == "stairs"
		elif (searching_room and action.id == "stairs") or (opening and action.id == "pickup"):
			accent = false
		elif action.id in ["search-many", "next-wall", "pass-pet"]:
			accent = action.primary
		var button := _make_button(str(action.label), accent)
		button.set_meta("action_id", str(action.id))
		if action.id in ["open", "locked-door", "loot", "locked-box"]:
			button.custom_minimum_size.x = 184
		var art := str(ACTION_ART.get(action.id, ""))
		if action.id == "stairs":
			# The return staircase can appear under the very same pointer.
			button.gui_input.connect(_remember_press.bind(button))
			if action.has("usual_label"):
				button.tooltip_text = action.tip
				button.add_theme_color_override("font_color", UiTheme.WARN)
			StairsBadges.button_marker(button, "down" if action.keys == ">" else "up")
		elif action.id == "melee":
			art = TileResolver.shared().asset_for_cell(state.map.cell(action.destination), state.character)
			button.text = action.short
			# Make adjacent targets distinct even when their art is identical.
			var step: Vector2i = action.destination - state.map.hero
			var direction := Control.new()
			direction.name = "Direction"
			direction.mouse_filter = Control.MOUSE_FILTER_IGNORE
			direction.custom_minimum_size = Vector2(30, 30)
			direction.pivot_offset = direction.custom_minimum_size / 2.0
			direction.rotation = Vector2.DOWN.angle_to(Vector2(step))
			direction.draw.connect(StairsBadges.draw_arrow.bind(direction, direction.pivot_offset, true, 13.0, UiTheme.GOLD))
			button.add_child(direction)
			button.set_meta("target", action.destination)
			if action.get("choose_attack", false):
				button.set_meta("ranged_choice", "Fight…")
		elif action.id == "pass-pet":
			art = TileResolver.shared().asset_for_cell(state.map.cell(action.destination), state.character)
		elif action.id == "struggle":
			art = str(action.art)
			button.tooltip_text = "Try to break free. Each attempt takes a turn."
			button.gui_input.connect(_remember_press.bind(button))
		elif action.id == "wait-pet":
			art = str(action.art)
			button.tooltip_text = "Wait one turn. Pets can follow from an adjacent square."
		if art != "":
			UiTheme.icon_button(button, art)
		if action.id == "lock-unlock":
			button.icon = ItemText.icon(action.tool, state)
		if action.id in ["loot", "locked-box", "untrap-here"]:
			var boxes := screen.dialogs.containers_here()
			if boxes.size() == 1:
				button.icon = ItemText.icon(boxes[0], state)
		if action.id == "read-here":
			button.tooltip_text = action.get("tip", "")
		if action.id == "lock-kick":
			button.tooltip_text = "It may take several kicks."
		if action.id == "follow":
			button.tooltip_text = action.tip
		if action.id in ["follow", "bend", "next-wall"]:
			button.gui_input.connect(_remember_press.bind(button))
			if anchored == null and action.id != "next-wall":
				anchored = button
			# At close zoom the far marker may only fit on the minimap.
			var mini := screen.hud.minimap
			button.mouse_entered.connect(mini.preview_route.bind(action.destination, action.id))
			button.mouse_exited.connect(mini.clear_action_preview.bind(action.id))
			button.tree_exiting.connect(mini.clear_action_preview.bind(action.id))
		if action.id == "search-many":
			button.gui_input.connect(_remember_press.bind(button))
			button.tooltip_text = "Try again. A marked wall can still hide a door." if state.wayfinding.revisiting(state.map.hero) else "Search all 8 neighbors for up to 10 turns."
			button.mouse_entered.connect(screen.world.show_search_area.bind(true))
			button.mouse_exited.connect(screen.world.show_search_area.bind(false))
			button.tree_exiting.connect(screen.world.show_search_area.bind(false))
		if action.id == "pickup":
			button.gui_input.connect(_remember_press.bind(button))
		if action.id == "pickup" and pile.size() == 1 and int(pile[0].get("objectId", 0)) > 0:
			button.set_meta("floor_id", int(pile[0].objectId))
			# Reserve the container picture for Open. Keep the pickup arrow
			# on the separate action that carries the entire box.
			if not opening:
				button.icon = ItemText.icon(pile[0], state)
			var description := ItemText.display_name(pile[0]) + "\nClick to pick up or drag to a quick slot to pin"
			# A Struggle button can turn into a pickup beneath the
			# pointer. Wait for the pointer to return before covering the dock.
			if _guarded_press != Vector2.INF:
				button.mouse_exited.connect(button.set_tooltip_text.bind(description), CONNECT_ONE_SHOT)
			else:
				button.tooltip_text = description
			button.set_drag_forwarding(PilePeek.start_drag.bind(screen, button, pile[0]), Callable(), Callable())
		if danger != "":
			button.add_theme_color_override("font_color", UiTheme.BAD if danger == "serious" else UiTheme.WARN)
		button.pressed.connect(_run_action.bind(action))
		button.mouse_entered.connect(screen.input_router.clear_hover)
		if action.id == "melee":
			# Two identical enemies can have adjacent buttons. Highlight
			# the exact creature before committing to the attack.
			button.mouse_entered.connect(_preview_attack.bind(action.destination))
			button.mouse_exited.connect(screen.input_router.clear_hover)
		_context_box.add_child(button)
		# Push already shows the movement arrow. A lone "l" beside
		# the arrow looks like another piece of the symbol.
		# Stairs and boxes precede picking up objects on the same tile.
		# Never make leaving the dungeon or a known hazard the default.
		var pad_primary: bool = _pad_action.is_empty() and danger == "" and action.id in ["struggle", "stairs", "loot", "locked-box", "untrap-here", "pickup", "locked-door"]
		if pad_primary:
			_pad_action = action
		# A first press on a known lock offers a choice, never a kick.
		# The same button keeps its original mouse action on device changes.
		if _locked_steps.size() == 1 and action.id in ["lock-unlock", "lock-kick"]:
			if _pad_action.is_empty():
				_pad_action = {"id": "locked-door", "destination": state.map.hero + _locked_steps[0]}
				pad_primary = true
				var label := "Unlock or kick…" if lock_actions.size() > 1 else str(action.label) + "…"
				button.set_meta("door_options", label)
			elif _pad_action.id == "locked-door" and action.id == "lock-kick":
				button.set_meta("alternate_kick", true)
				button.visible = not GamepadRouter.active
		if action.id in ["melee", "open", "push", "pass-pet"]:
			_add_shortcut(button, "", "Left stick")
		elif action.id in ["follow", "bend"]:
			if action.destination == state.map.hero + action.step:
				_add_shortcut(button, "", "Left stick")
			elif unique_route:
				_trigger_actions.route = action
				_add_shortcut(button, "", "RT+Y")
		else:
			var pad_key := "A" if pad_primary else ""
			if _tile_shortcut == "" and (TILE_MENUS.has(action.id) or (action.id in ["wait-pet", "pickup"] and not pad_primary)):
				_tile_shortcut = action.id
				pad_key = "L3"
			elif action.id in ["next-wall", "search-many"]:
				_trigger_actions["search-many" if action.id == "search-many" else "route"] = action
				pad_key = "RT+A" if action.id == "search-many" else "RT+Y"
			_add_shortcut(button, str(action.keys), pad_key)
		if action.id == "stairs":
			# The pet may step alongside between two clicks. Reserve the
			# usual width so the controls do not slide across the pointer.
			button.custom_minimum_size.x = 242
		if action.id == anchor_id:
			anchored = button
		if Motion.enabled():
			button.modulate.a = 0.0
			button.create_tween().tween_property(button, "modulate:a", 1.0, 0.14)
	if not overflow.is_empty():
		var more := _make_button("More…  %d" % overflow.size(), false)
		var popup := PopupMenu.new()
		popup.theme = UiTheme.theme()
		for i in overflow.size():
			popup.add_item(str(overflow[i].label), i)
		popup.id_pressed.connect(func(id: int) -> void: _run_action(overflow[id]))
		more.add_child(popup)
		more.pressed.connect(func() -> void:
			popup.reset_size()
			popup.popup(Rect2i(Vector2i(more.get_screen_position()) - Vector2i(0, popup.size.y + 8), Vector2i.ZERO)))
		_context_box.add_child(more)
	if anchored:
		_context_box.move_child(anchored, -1)
	if GamepadRouter.active:
		_refresh_keycaps()
		if not _trigger_actions.is_empty():
			_sync_route_preview.call_deferred()
	_show_tip()
