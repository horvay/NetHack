class_name QuickAim
extends Control
## The map is a drop target only during an aimed shortcut drag. The HUD
## stays above it, so rearranging shortcuts cannot accidentally fire one.
## Releasing over unexplored terrain never starts a command.

var screen: GameScreen
var _banner := PanelContainer.new()
var _label := UiTheme.caption("", UiTheme.INK, 18)
var _aiming := false
var _pointer := Vector2.ZERO


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.offset_top = 20
	_banner.offset_bottom = 66
	_banner.offset_left = -174
	_banner.offset_right = 174
	UiTheme.frame(_banner, 12, 20)
	add_child(_banner)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.add_child(_label)
	_banner.hide()
	mouse_exited.connect(_clear_aim)
	screen.state.request_changed.connect(func(_request: Dictionary) -> void: _stop())


# Track the position that actually triggered the drop. A viewport can
# receive a mouse event without the system pointer moving (e.g. touch).
func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_pointer = event.position


func _notification(what: int) -> void:
	if not is_inside_tree():
		return
	if what == NOTIFICATION_DRAG_BEGIN:
		var data: Variant = get_viewport().gui_get_drag_data()
		if data is Dictionary and data.has("aim") and screen.input_router.can_use_map_actions():
			_aiming = true
			screen.hud.action_bar.set_aiming(true)
			screen.input_router.clear_hover()
			mouse_filter = Control.MOUSE_FILTER_STOP
	elif what == NOTIFICATION_DRAG_END:
		_stop()


func _clear_aim() -> void:
	if _aiming:
		_banner.hide()
		screen.world.preview_direction(Vector2i(-1, -1), false)


func _stop() -> void:
	if not _aiming:
		return
	_clear_aim()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aiming = false
	screen.hud.action_bar.set_aiming(false)


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not _aiming or not data is Dictionary or not data.has("aim") or screen.dialogs.owns_input():
		return false
	var cell := screen.world.cell_at_screen(_pointer)
	var needs_direction: bool = not (data.aim == "zap" and ItemActions.undirected_wand(data.inventory_slot))
	var reason := screen.input_router.aim_obstacle(cell) if needs_direction else ""
	var valid := reason == ""
	if not MapModel.in_bounds(cell) or not screen.state.map.is_explored(cell):
		_clear_aim()
		return false
	screen.world.preview_direction(cell if needs_direction else screen.state.map.hero, needs_direction, valid)
	_banner.offset_top = 30.0 if screen.danger.panel.visible else 20.0
	screen.hud.place_banner(_banner, 348.0)
	_banner.show()
	if not needs_direction:
		_label.text = "Release to light the area" if data.inventory_slot.semanticName == "light" else "Release to use this wand"
	elif valid:
		var direction := screen.input_router.direction_name(InputRouter.aim_step(cell - screen.state.map.hero))
		_label.text = "Release to %s %s" % [str(data.aim).to_lower(), direction]
	else:
		_label.text = reason + "\nRelease here to cancel."
	_label.add_theme_color_override("font_color", UiTheme.TEAL if valid else UiTheme.INK_DIM)
	return valid


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not _aiming:
		return
	_stop()
	screen.input_router.aim_quick(data, screen.world.cell_at_screen(_pointer))
