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
var _buttons: Dictionary = {}
var _tip: Label
var here: Button
var guide: Button
var mode_button: Button
var rest_count: SpinBox

const ACTIONS := [
	{"id": "inventory", "label": "Inventory", "key": "i", "ui": "inventory", "art": "sack", "tip": "Manage your pack, equipment and quick items"},
	{"id": "search", "label": "Search", "key": "s", "keys": "s", "art": "brass-lantern", "tip": "Spend one turn searching nearby squares for secrets"},
	{"id": "wait", "label": "Wait", "key": ".", "keys": ".", "art": "wait-action-icon", "tip": "Stand still for one turn"},
	{"id": "rest", "label": "Rest", "key": "", "tip": "Search for the number of turns below. A monster or event may interrupt you."},
	{"id": "cast", "label": "Cast", "key": "Z", "keys": "Z", "art": "wand-class-icon", "tip": "Cast a spell"},
	{"id": "spells", "label": "Spells", "key": "+", "keys": "+", "art": "spellbook-class-icon", "tip": "Review and arrange your spells"},
	{"id": "look", "label": "Look", "key": ";", "ui": "look", "art": "lenses", "tip": "Look closely at a square"},
	{"id": "map", "label": "Map", "key": "Tab", "ui": "overview", "art": "magic-mapping-scroll", "tip": "Toggle the full level view"},
	{"id": "commands", "label": "Commands", "key": "F8", "ui": "palette", "art": "book-of-the-dead", "tip": "Find any command by name"},
	{"id": "menu", "label": "Menu", "key": "Esc", "ui": "game_menu", "art": "", "tip": "Settings, messages, saving and more"},
]
const PAD_KEYS := {"inventory": "X", "commands": "Y", "menu": "Start", "map": "Back", "look": "R3"}
const ACTION_ART := {"pickup": "pickup-action-icon", "loot": "chest", "open": "open-door-action-icon",
	"pay": "gold-piece", "lock-unlock": "skeleton-key", "lock-kick": "low-boots", "eat-floor": "food-class-icon"}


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
	UiTheme.frame(_dock, 12)
	center.add_child(_dock)
	var row := HBoxContainer.new()
	_row = row
	row.add_theme_constant_override("separation", 7)
	_dock.add_child(row)
	quick = QuickBar.new()
	quick.setup(screen)
	for spec in ACTIONS:
		var button := _make_button("", "", false)
		button.name = str(spec.id).capitalize()
		button.tooltip_text = spec.tip
		button.pressed.connect(_on_pressed.bind(spec))
		_buttons[spec.id] = button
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
		row.add_child(button)
		if spec.id == "inventory":
			UiTheme.accent_button(button, UiTheme.TEAL)
			button.set_drag_forwarding(Callable(), _can_take_here, _take_here)
			row.add_child(quick)
			_separator(row)
			mode_button = _make_button("", "", false)
			_tile(mode_button, "movement-hint-icon")
			mode_button.pressed.connect(_choose_mode)
			mode_button.draw.connect(func() -> void:
				var p := Vector2(mode_button.size.x - 13, 14)
				mode_button.draw_polyline(PackedVector2Array([p + Vector2(-4, 3), p, p + Vector2(4, 3)]), UiTheme.GOLD, 2.0, true))
			row.add_child(mode_button)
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
	here = _make_button("Here…", "", false)
	here.tooltip_text = "Actions on your square. You can also click your hero."
	here.pressed.connect(func() -> void:
		if screen.input_router.can_use_map_actions():
			screen.dialogs.open_context_menu(screen.state.map.hero, here.get_global_rect().position))
	_rail.add_child(here)
	guide = _make_button("", "", false)
	guide.tooltip_text = "Field guide and game manual"
	guide.pressed.connect(func() -> void: screen.input_router.open_ui("help"))
	_rail.add_child(guide)
	resized.connect(_layout)
	_layout.call_deferred()
	screen.state.spells_changed.connect(_layout)
	screen.state.request_changed.connect(func(_r: Dictionary) -> void: _refresh_context())
	screen.state.map_changed.connect(_refresh_context)
	screen.state.message_added.connect(_on_message)
	screen.state.hero_moved.connect(func(_f: Vector2i, _t: Vector2i) -> void: lock_actions.clear())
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


func _tile(button: Button, asset: String) -> void:
	button.custom_minimum_size = Vector2(72, 76)
	button.add_theme_constant_override("v_separation", 4)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	if asset != "":
		UiTheme.icon_button(button, asset, 36)
	else:
		# Reserve icon space above the text for a familiar three-line menu.
		var space := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
		button.icon = ImageTexture.create_from_image(space)
		button.draw.connect(func() -> void:
			var x := button.size.x * 0.5
			for y in [18, 27, 36]:
				button.draw_line(Vector2(x - 13, y), Vector2(x + 13, y), UiTheme.GOLD, 3.0, true))


func _layout() -> void:
	if not is_inside_tree():
		return
	var width := get_viewport_rect().size.x
	var compact := width < 1550
	_row.add_theme_constant_override("separation", 4 if compact else 7)
	quick.custom_minimum_size.x = clampf((width - 440) * 0.355, 304 if width < 1140 else 322, 458)
	_buttons.cast.visible = screen.state.known_spells != 0
	# Keep Wait and Cast within reach even with the largest interface.
	# The movement menu and minimap also offer Look and Map.
	_buttons.spells.visible = _buttons.cast.visible and width >= 1470
	_buttons.look.visible = width >= 1360
	_buttons.map.visible = width >= 1260
	guide.visible = width >= 1200
	for spec in ACTIONS:
		var button: Button = _buttons[spec.id]
		button.add_theme_font_size_override("font_size", 16 if compact else 17)
	relabel()
	_last_context_key = ""
	_refresh_context()


func _hint_key(spec: Dictionary) -> String:
	return str(PAD_KEYS.get(spec.id, "")) if GamepadRouter.active else str(spec.key)


func relabel() -> void:
	guide.text = "Guide  F1" if Motion.key_hints() and not GamepadRouter.active else "Guide"
	quick._queue_refresh()
	# Keep each button alive through a change of input device, especially
	# the first click after the player puts down the controller.
	for spec in ACTIONS:
		var key := _hint_key(spec)
		if is_inside_tree():
			var width := get_viewport_rect().size.x
			if (width < 1190 and spec.id in ["commands", "menu", "search"]) or (width < 1110 and spec.id in ["cast", "inventory", "wait"]):
				key = ""
		_buttons[spec.id].text = spec.label if key == "" or not Motion.key_hints() else "%s  %s" % [spec.label, key]
	for button in _context_box.get_children():
		if button is Button and button.has_meta("action_label"):
			button.text = _context_text(str(button.get_meta("action_label")), str(button.get_meta("action_keys")))
	_show_tip()


func _context_text(label: String, keys: String) -> String:
	var hint := keys if keys.length() == 1 and keys.unicode_at(0) >= 32 and not GamepadRouter.active else ""
	return label if hint == "" or not Motion.key_hints() else "%s  %s" % [label, hint]


func _make_button(text: String, key: String, primary: bool) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size = Vector2(0, 42)
	button.text = _context_text(text, key)
	button.add_theme_font_size_override("font_size", 17)
	if primary:
		UiTheme.accent_button(button)
	return button


func _on_pressed(spec: Dictionary) -> void:
	if spec.id != "map" and not screen.input_router.can_use_map_actions():
		screen.hud.feed.flash_notice("Finish the current prompt first.")
		return
	if spec.has("ui"):
		screen.input_router.open_ui(spec.ui)
	elif spec.id == "rest":
		screen.input_router.send_counted(int(rest_count.value), "s")
	elif spec.has("keys"):
		screen.input_router.send_command(str(spec["keys"]))


func _choose_mode() -> void:
	if screen.input_router.can_use_map_actions():
		screen.input_router.open_ui("movement")


func _show_mode(mode: String) -> void:
	var spec: Array = MovementMenu.MODES[mode]
	mode_button.text = "Fight" if mode == "fight" else spec[0]
	UiTheme.icon_button(mode_button, spec[1], 36)
	mode_button.tooltip_text = spec[2] + " Click to choose how to move." + ("" if mode == "walk" else " Esc returns to Walk.")
	var color := UiTheme.INK if mode == "walk" else (UiTheme.GOLD if mode == "run" else UiTheme.BAD)
	mode_button.add_theme_color_override("font_color", color)
	if mode == "walk":
		mode_button.remove_theme_stylebox_override("normal")
	else:
		mode_button.add_theme_stylebox_override("normal", UiTheme.button_style(UiTheme.PANEL_SOLID.lerp(color, 0.2), color))
	if _tip:
		_show_tip()


func _add_rest_count(stack: VBoxContainer) -> void:
	rest_count = SpinBox.new()
	rest_count.min_value = 1
	rest_count.max_value = 999
	rest_count.value = 20
	rest_count.custom_arrow_step = 5
	rest_count.suffix = "turns"
	rest_count.custom_minimum_size = Vector2(112, 36)
	rest_count.tooltip_text = "Set how many turns to rest with the arrows or scroll wheel"
	rest_count.focus_mode = Control.FOCUS_NONE
	var line := rest_count.get_line_edit()
	line.add_theme_font_size_override("font_size", 16)
	line.editable = false
	line.add_theme_stylebox_override("read_only", UiTheme.inset_style(5))
	line.add_theme_color_override("font_uneditable_color", UiTheme.INK)
	line.focus_mode = Control.FOCUS_NONE
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	stack.add_child(rest_count)


func _show_tip() -> void:
	_tip.visible = Motion.key_hints() and screen.state.status.turn() <= 15 and _context_box.get_child_count() == 0 and size.x >= 1360
	_tip.text = GamepadRouter.hint("Click to move   ·   Right-click for actions", "Left stick to move   ·   A for actions   ·   LT for quick items")
	if screen.input_router.move_mode != "walk":
		_tip.visible = not GamepadRouter.active and size.x >= 1360 and _context_box.get_child_count() == 0
		_tip.text = "Click to run   ·   Esc to walk" if screen.input_router.move_mode == "run" else "Click to attack once   ·   Esc to cancel"


var _last_context_key := ""
const MAX_CONTEXT := 3
## Follow-ups offered after NetHack reports a lock ("This door is locked").
var lock_actions: Array[Dictionary] = []


func _run_action(action: Dictionary) -> void:
	if not screen.input_router.can_use_map_actions():
		return
	screen.dialogs.confirm_action(action, screen.input_router.run_cell_action.bind(screen.state.map.hero, action))


## A wielded weapon #force accepts (src/lock.c u_have_forceable_weapon):
## not launchers, missiles, whips, flails or unicorn horns.
static func _forces_locks(item: Dictionary) -> bool:
	var text := str(item.get("text", "")).to_lower()
	# Wielded, however NetHack words it ("weapon in", "wielded in",
	# "tethered to"): the wielded bit of wornMask.
	if int(item.get("wornMask", 0)) & 0x100 == 0 or str(item.get("publicClass", "weapon")) not in ["weapon", "tool"]:
		return false
	return RegEx.create_from_string("\\b(bow|yumi|sling|crossbow|arrows?|ya|bolts?|darts?|shuriken|throwing stars?|boomerang|(bull)?whip|flail|grappling hook|rubber hose|unicorn horn)\\b").search(text) == null


static var RESOLVED_LOCK := RegEx.create_from_string("succeed in (picking|unlocking|forcing)|crashes open|you break open|door opens|shatters|totally destroyed|you open the|you unlock")


func _on_message(entry: Dictionary) -> void:
	# Lines restored with a saved game's history are not news.
	if entry.get("history", false):
		return
	var text := str(entry.text).to_lower()
	# The lock is dealt with: picked, forced, kicked in, or the door is open.
	if not lock_actions.is_empty() and RESOLVED_LOCK.search(text) != null:
		lock_actions.clear()
		_last_context_key = ""
		_refresh_context()
		return
	if not text.contains("locked"):
		return
	var level := App.instance.settings.contextual_prompts if App.instance else "full"
	var tool := CellActions._unlock_tool(screen.state)
	# Settings > Locked-door suggestions: off, or only with an unlocking tool.
	if level == "off" or (level == "essential" and tool.is_empty()):
		return
	if text.contains("this door is locked") or text.contains("door is locked"):
		lock_actions.clear()
		# The door the hero just bumped, when we know it; else every
		# neighbouring closed door.
		var deltas: Array = GameState.DIRECTION_ORDER
		var bumped: Vector2i = screen.state.last_direction
		if Terrain.classify(screen.state.map.cell(screen.state.map.hero + bumped)).kind == Terrain.Kind.DOOR_CLOSED:
			deltas = [bumped]
		for delta in deltas:
			var cell: Vector2i = screen.state.map.hero + delta
			if Terrain.classify(screen.state.map.cell(cell)).kind == Terrain.Kind.DOOR_CLOSED:
				var dir := screen.state.direction_key(delta)
				if not tool.is_empty():
					lock_actions.append({"id": "lock-unlock", "label": "Unlock with " + str(tool.name), "keys": "a" + str(tool.letter) + dir, "command": "a" + str(tool.letter), "dir": dir, "primary": true})
				lock_actions.append({"id": "lock-kick", "label": "Kick it open", "keys": char(4) + dir, "command": char(4), "dir": dir, "primary": true})
		_last_context_key = ""
		_refresh_context()
	elif text.contains("turns out to be locked") or text.contains("is locked"):
		lock_actions.clear()
		# #force needs a wielded weapon (src/lock.c doforce).
		if screen.state.inventory.any(_forces_locks):
			lock_actions.append({"id": "lock-force", "label": "Force the lock", "keys": "#force\n", "primary": true})
		if not tool.is_empty():
			lock_actions.append({"id": "lock-unlock", "label": "Unlock with " + str(tool.name), "keys": "a" + str(tool.letter) + ".", "command": "a" + str(tool.letter), "dir": ".", "primary": true})
		_last_context_key = ""
		_refresh_context()

func _refresh_context() -> void:
	var state := screen.state
	var actions: Array[Dictionary] = []
	_rail.visible = state.is_waiting_for_command() and screen.input_router.manual_count < 0 and state.map.hero.x >= 0
	if _rail.visible:
		actions.append_array(lock_actions)
		for action in CellActions.for_cell(state, state.map.hero):
			# Ending a run belongs in the full square menu, never on the dock.
			if action.id == "stairs" and not action.has("danger"):
				actions.append(action)
			elif action.id in ["pickup", "loot", "quaff-fountain", "offer", "read-here", "sit", "eat-floor"]:
				actions.append(action)
		for action in CellActions.neighbour_actions(state):
			if lock_actions.is_empty() or action.id != "open":
				actions.append(action)
	var key := ",".join(actions.map(func(a: Dictionary) -> String: return str(a.id) + str(a.label) + str(a.keys)))
	var pile := state.map.pile(state.map.hero)
	if pile.size() == 1:
		key += "|" + str(pile[0].get("objectId", 0)) + ItemText.display_name(pile[0])
	if key == _last_context_key:
		_show_tip()
		return
	_last_context_key = key
	for child in _context_box.get_children():
		_context_box.remove_child(child)
		child.queue_free()
	# Leave enough room for the message log, even at the largest UI scale.
	var limit := MAX_CONTEXT if size.x >= 1450 else 2
	var overflow: Array[Dictionary] = []
	if actions.size() > limit:
		overflow = actions.slice(limit - 1)
		actions = actions.slice(0, limit - 1)
	for action in actions:
		var danger := str(action.get("danger", ""))
		var button := _make_button("", "", danger == "")
		button.set_meta("action_label", str(action.label))
		button.set_meta("action_keys", str(action.keys))
		button.text = _context_text(str(action.label), str(action.keys))
		var art := str(ACTION_ART.get(action.id, ""))
		if action.id == "stairs":
			art = "stairs-down-action-icon" if action.keys == ">" else "stairs-up-action-icon"
		if art != "":
			UiTheme.icon_button(button, art)
		if action.id == "pickup" and pile.size() == 1 and int(pile[0].get("objectId", 0)) > 0:
			button.set_meta("floor_id", int(pile[0].objectId))
			button.icon = ItemText.icon(pile[0], state)
			button.tooltip_text = ItemText.display_name(pile[0]) + "\nClick to pick up or drag to a quick slot to pin"
			button.set_drag_forwarding(PilePeek.start_drag.bind(screen, button, pile[0]), Callable(), Callable())
		if danger != "":
			button.add_theme_color_override("font_color", UiTheme.BAD if danger == "serious" else UiTheme.WARN)
		button.pressed.connect(_run_action.bind(action))
		button.mouse_entered.connect(screen.input_router.clear_hover)
		_context_box.add_child(button)
		if Motion.enabled():
			button.modulate.a = 0.0
			button.create_tween().tween_property(button, "modulate:a", 1.0, 0.14)
	if not overflow.is_empty():
		var more := _make_button("More…  %d" % overflow.size(), "", false)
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
	_show_tip()
