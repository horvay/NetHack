class_name ContextMenu
extends Control
## The same menu opens from a right click, the hero or the My tile button.

signal closed

var screen: GameScreen
var cell: Vector2i
var _panel: PanelContainer
var _buttons: Array[Button] = []
var _at: Vector2
var _scroll: ScrollContainer
var _list: VBoxContainer
var _push := Vector2.ZERO
var _preview_push := false
var _shot_mark := Wayfinding.NONE
var _shot_blocked := false
var _clear_shot := false
var _projection := Transform2D.IDENTITY


func setup(game_screen: GameScreen, p_cell: Vector2i, actions: Array[Dictionary], at: Vector2, box_only := false) -> void:
	screen = game_screen
	cell = p_cell
	_at = at
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiTheme.theme()
	_panel = PanelContainer.new()
	var compact := screen.get_viewport().get_visible_rect().size.y < 760
	UiTheme.frame(_panel, 10 if compact else 14)
	add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4 if compact else 6)
	_panel.add_child(column)
	var info := CellDescriber.describe(screen.state, cell)
	var intent := CellActions.click_intent(screen.state, cell)
	_clear_shot = intent.get("clear", false)
	if _clear_shot or intent.id in ["attack", "push", "boulder-options"] or actions.any(func(a: Dictionary) -> bool: return a.id == "follow"):
		var step := (cell - screen.state.map.hero).sign()
		info.title += "  ·  " + ItemText.sentence(screen.input_router.direction_name(step))
	if actions.any(func(a: Dictionary) -> bool: return a.id == "fire-target"):
		var cost := ItemActions.launcher_cost(ItemText.equipped(screen.state, 0x200), screen.state)
		if cost != "":
			info.lines.append(cost)
	if intent.get("obstacle", "") != "":
		info.lines.append(intent.obstacle)
		_shot_blocked = intent.has("blocker")
		_shot_mark = intent.get("blocker", intent.get("position", Wayfinding.NONE))
	if intent.id == "boulder-options":
		info.lines.append("Last push blocked")
		for action in actions:
			if action.id == "push":
				action.label = "Try pushing again"
				action.primary = false
	if screen.hud.action_bar.known_lock(cell):
		info.title = "Locked door"
		actions = actions.filter(func(a: Dictionary) -> bool: return a.id != "open")
		for action in actions:
			if action.id in ["unlock", "kick"]:
				action.primary = true
			if action.id == "kick":
				action.label = "Kick it open"
				action["tip"] = "It may take several kicks."
	# The lock button opens just the box. Right-click and My tile
	# keep the complete list of choices for the square.
	if box_only:
		info.lines = []
		actions = actions.filter(func(a: Dictionary) -> bool: return a.id in ["unlock-box", "untrap-here", "force", "loot"])
	for action in actions:
		if action.has("locked_name"):
			info.title = action.locked_name
			break
	var title := UiTheme.caption(str(info.get("title", "")), UiTheme.GOLD, 20)
	title.add_theme_font_override("font", UiTheme.bold_font())
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title)
	for line in info.get("lines", []):
		# The hero is named in the heading. Keep the floor details.
		if cell == screen.state.map.hero and line == screen.state.status.title().strip_edges():
			continue
		var detail := UiTheme.caption(line)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.max_lines_visible = 3
		detail.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		column.add_child(detail)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	column.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 4)
	_scroll.add_child(_list)
	if cell == screen.state.map.hero and not box_only:
		actions.append({"id": "inventory", "label": "Pack & equipment", "primary": false, "keys": "i"})
	# Keep a safe first choice and put risky alternatives last. The menu
	# order is separate from the controller's one-button default action.
	actions.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _priority(a) < _priority(b))
	for i in actions.size():
		var action: Dictionary = actions[i]
		var button := Button.new()
		button.set_meta("action", action.id)
		if action.id == "push":
			_push = Vector2(cell - screen.state.map.hero)
		button.tooltip_text = str(action.get("tip", ""))
		button.disabled = action.get("disabled", false)
		button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_ARROW if button.disabled else Control.CURSOR_POINTING_HAND
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(0, 40)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var number := "%d    " % (i + 1) if i < 9 and not button.disabled and Motion.key_hints() and not GamepadRouter.active else ""
		button.text = number + str(action.label)
		var danger := str(action.get("danger", ""))
		if danger != "":
			button.add_theme_color_override("font_color", UiTheme.BAD if danger == "serious" else UiTheme.WARN)
			button.tooltip_text = "Asks first" if Motion.confirm_dangerous() else ""
		elif i == 0 and not GamepadRouter.active:
			UiTheme.accent_button(button, UiTheme.TEAL)
		button.pressed.connect(_run.bind(action))
		_list.add_child(button)
		if GamepadRouter.active and Motion.key_hints() and not button.disabled:
			var badge := UiTheme.keycap()
			badge.name = "Shortcut"
			badge.text = "A"
			ActionBar._primary_badge(badge)
			badge.add_theme_font_size_override("font_size", 15)
			button.add_child(badge)
			badge.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT, Control.PRESET_MODE_MINSIZE, 10)
			badge.hide()
			button.focus_entered.connect(badge.show)
			button.focus_exited.connect(badge.hide)
			for style in ["normal", "hover", "pressed"]:
				var box := theme.get_stylebox(style, "Button").duplicate() as StyleBox
				box.content_margin_right = 38
				button.add_theme_stylebox_override(style, box)
		_buttons.append(button)
	var cancel := Button.new()
	cancel.text = GamepadRouter.hint("Close  Esc", "Close  B")
	cancel.focus_mode = Control.FOCUS_ALL
	cancel.custom_minimum_size.y = 36
	cancel.pressed.connect(close)
	column.add_child(cancel)
	if _buttons.size() and _priority(actions[0]) == 3:
		set_meta("safe_focus", cancel)
	resized.connect(_place)
	_list.minimum_size_changed.connect(_place, CONNECT_DEFERRED)


static func _priority(action: Dictionary) -> int:
	if str(action.get("danger", "")) != "":
		return 5 if action.id == "stairs" else 4
	if action.has("locked_name"):
		return 3
	if action.primary or action.id == "step":
		return 0
	if action.id in ["look-here", "cast"]:
		return 1
	return 2


func _ready() -> void:
	_place()
	_place.call_deferred()
	_panel.modulate.a = 0.0
	_panel.create_tween().tween_property(_panel, "modulate:a", 1.0, 0.1)


## A menu can open while the camera is still settling after travel.
## Follow the same transform as the map until it comes to rest.
func _process(_delta: float) -> void:
	if _projection != screen.world.get_canvas_transform():
		_place()
	if _push != Vector2.ZERO:
		# Keep the menu still, but preview only the selected action.
		var choice := get_viewport().gui_get_hovered_control()
		if GamepadRouter.active or not choice is Button:
			choice = get_viewport().gui_get_focus_owner()
		if not choice:
			choice = _buttons[0]
		var pushing := str(choice.get_meta("action", "")) == "push"
		if _preview_push != pushing:
			_preview_push = pushing
			queue_redraw()


func _draw() -> void:
	# The normal hover ends when the mouse moves onto the menu. Keep
	# the chosen square outlined until the player makes a choice.
	var size_on_map := screen.world.camera.zoom * WorldView.TILE
	var rect := Rect2(screen.world.screen_of_cell(cell) - size_on_map * 0.5, size_on_map)
	# Keep the outline outside sleep, item and trap markers.
	draw_rect(rect, Color("11131ccc"), false, 4.0)
	draw_rect(rect, UiTheme.GOLD, false, 2.0)
	if _preview_push:
		StairsBadges.draw_push(self, rect.get_center(), _push, size_on_map.x)
	if _clear_shot:
		StairsBadges.draw_ray(self, screen.world.screen_of_cell(screen.state.map.hero), rect.get_center(), size_on_map.x, UiTheme.GOLD)
	elif _shot_mark != Wayfinding.NONE:
		StairsBadges.draw_shot(self, screen.world.screen_of_cell(screen.state.map.hero), rect.get_center(),
				screen.world.screen_of_cell(_shot_mark), size_on_map.x, _shot_blocked)


func _place() -> void:
	if not is_inside_tree():
		return
	_projection = screen.world.get_canvas_transform()
	queue_redraw()
	var view := get_viewport_rect().size
	var height := _list.get_combined_minimum_size().y
	# A short attack menu can fit beside the firing lane and a
	# nearby stair even at maximum UI scale.
	var width := clampf(floorf(view.x * 0.28), 300.0, 346.0) if _clear_shot else 346.0
	_scroll.custom_minimum_size = Vector2(width, height)
	_panel.reset_size()
	var gap := 16.0 * screen.world.camera.zoom.x + 10.0
	# Favor the side away from the hero. Where the pointer is close to
	# the edge, clear both the selected square and the hero if possible.
	var hero := screen.world.screen_of_cell(screen.state.map.hero)
	var point := screen.world.screen_of_cell(cell)
	var outer_left := minf(_at.x, point.x) - _panel.size.x - gap
	var outer_right := maxf(_at.x, point.x) + gap
	outer_left += minf(_push.x, 0) * WorldView.TILE * screen.world.camera.zoom.x
	outer_right += maxf(_push.x, 0) * WorldView.TILE * screen.world.camera.zoom.x
	var left := minf(outer_left, hero.x - _panel.size.x - gap)
	var right := maxf(outer_right, hero.x + gap)
	var limit := maxf(12.0, view.x - _panel.size.x - 12.0)
	# Leave nearby threats visible when inspecting the hero's square.
	if cell == screen.state.map.hero:
		var extra := WorldView.TILE * screen.world.camera.zoom.x
		if right + extra <= limit or left - extra >= 12:
			right += extra
			left -= extra
	var x := right if right <= limit and (point.x >= hero.x or left < 12) else left
	if cell == screen.state.map.hero and left >= 12 and right <= limit and _actors_covered(left, gap) < _actors_covered(right, gap):
		# Keep the pet in view while choosing whether to wait for it.
		x = left
	if x < 12 and right > limit:
		x = outer_right if outer_right <= limit else outer_left
	x = clampf(x, 12.0, limit)
	if cell != screen.state.map.hero and (screen.state.map.cell(cell).get("actorId", "") != "" or screen.state.wayfinding.passages.has(cell)):
		# Give another creature or a staircase in the same lane a little
		# more room, without changing sides or moving over the target.
		var edge := x
		var outward := 1.0 if x > point.x else -1.0
		for actor in screen.world.actors.actors.values():
			if actor.node.visible:
				edge = _clear_square(edge, actor.cell, outward, gap)
		for stairs: Vector2i in screen.state.wayfinding.stairs:
			edge = _clear_square(edge, stairs, outward, gap)
		x = clampf(edge, 12.0, limit)
	# Reserve just the panels in this column. A menu beside My tile
	# can reach the dock. A menu over it must leave the action row free.
	var column := Rect2(x, 0, _panel.size.x, view.y)
	var bar := screen.hud.action_bar
	var top := 12.0
	var bottom := view.y - 12.0
	for hud: Control in [screen.hud.hero_card, screen.hud.minimap]:
		var region := hud.get_global_rect().grow(8)
		if hud.is_visible_in_tree() and column.intersects(region):
			top = maxf(top, region.end.y)
	for hud: Control in [bar._dock, bar._rail]:
		var region := hud.get_global_rect().grow(8)
		if hud.is_visible_in_tree() and column.intersects(region):
			bottom = minf(bottom, region.position.y)
	var overflow := _panel.size.y - (bottom - top)
	if overflow > 0.0:
		_scroll.custom_minimum_size.y = maxf(80.0, floorf(height - overflow))
		_panel.reset_size()
	var last := maxf(12.0, bottom - _panel.size.y)
	_panel.position = Vector2(x, clampf(_at.y - 24.0, minf(top, last), last))


func _actors_covered(x: float, gap: float) -> int:
	var count := 0
	for actor in screen.world.actors.actors.values():
		if actor.node.visible:
			var point := screen.world.screen_of_cell(actor.cell)
			if point.x >= x - gap and point.x <= x + _panel.size.x + gap and absf(point.y - _at.y) < _panel.size.y:
				count += 1
	return count


func _clear_square(x: float, square: Vector2i, side: float, gap: float) -> float:
	var point := screen.world.screen_of_cell(square)
	var near := x if side > 0 else x + _panel.size.x
	if absf(point.y - _at.y) < _panel.size.y and absf(point.x - near) <= 4.0 * gap:
		var distance := (point.x - near) * side + gap
		if distance > 0:
			return x + distance * side
	return x


func _run(action: Dictionary) -> void:
	close()
	screen.dialogs.confirm_action(action, screen.input_router.run_cell_action.bind(cell, action))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if not _panel.get_global_rect().has_point(event.global_position):
			close()
			accept_event()


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	var index := int(event.keycode - KEY_1)
	if index >= 0 and index < mini(9, _buttons.size()):
		if not _buttons[index].disabled:
			_buttons[index].pressed.emit()
		return true
	# The arrows, Tab, Enter and Space go on to the focused row; any other
	# key is swallowed so it never runs as a command behind the menu.
	if InputRouter.is_navigation(event) or event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		return false
	return true


func close() -> void:
	if is_queued_for_deletion():
		return
	closed.emit()
	queue_free()
