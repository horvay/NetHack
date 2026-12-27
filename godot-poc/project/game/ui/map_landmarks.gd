class_name MapLandmarks
extends HBoxContainer
## Browse places the hero has seen. Selecting a place only points at it.
## Walking uses one native click and never opens a door or takes the stairs.

signal selection_changed

const GROUPS := {
	"down": "Stairs down", "passage": "Passage", "door": "Door", "up": "Stairs up",
}

var screen: GameScreen
var buttons := {}
var walk: Button
var back: Button
var _heading: Label
var _places := {}
var selected := Wayfinding.NONE
var destination := Wayfinding.NONE


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	name = "Landmarks"
	hide()
	add_theme_constant_override("separation", 7)
	walk = _button("Travel")
	UiTheme.accent_button(walk, UiTheme.TEAL)
	walk.custom_minimum_size.x = 164
	walk.pressed.connect(travel)
	_heading = UiTheme.caption("Find", UiTheme.INK, 17)
	_heading.add_theme_constant_override("outline_size", 5)
	add_child(_heading)
	for kind: String in GROUPS:
		var button := _button(kind.capitalize())
		buttons[kind] = button
		button.pressed.connect(_select_next.bind(kind))
		if kind == "door":
			UiTheme.icon_button(button, "closed-door", 24)
		else:
			StairsBadges.button_marker(button, kind)
	back = _button("Back")
	back.pressed.connect(screen.world.center_hero)
	screen.world.view_changed.connect(refresh)
	screen.state.map_changed.connect(refresh)
	screen.state.request_changed.connect(func(_request: Dictionary) -> void: refresh())
	screen.input_router.move_mode_changed.connect(func(_mode: String) -> void: refresh())


func _button(id: String) -> Button:
	var button := Button.new()
	button.name = id
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size.y = 42
	button.add_theme_font_size_override("font_size", 17)
	add_child(button)
	return button


func refresh() -> void:
	var state := screen.state
	visible = screen.world.is_overview() and not state.map.blind and screen.input_router.can_use_map_actions() \
			and screen.input_router.move_mode == "walk"
	if not visible:
		clear_selection()
		return
	var ways := state.wayfinding
	_places = {"down": [], "passage": ways.passages.keys(), "door": ways.doors.duplicate(), "up": []}
	for pos: Vector2i in ways.stairs:
		_places["down" if ways.stairs[pos] in Terrain.DESCENTS else "up"].append(pos)
	if not _all().has(selected):
		selected = Wayfinding.NONE
	_show_selection()


func _all() -> Array:
	var cells := []
	for kind: String in GROUPS:
		cells.append_array(_places[kind])
	return cells


func cycle(step: int) -> void:
	var cells := _all()
	if cells.is_empty():
		return
	var at := cells.find(selected)
	if at < 0 and step < 0:
		at = 0
	_select(cells[posmod(at + step, cells.size())])


func _select_next(kind: String) -> void:
	var cells: Array = _places[kind]
	if not cells.is_empty():
		_select(cells[(cells.find(selected) + 1) % cells.size()])


func _select(pos: Vector2i) -> void:
	screen.input_router.clear_hover()
	screen.world.refit_overview()
	selected = pos
	_show_selection()


func clear_selection() -> void:
	if selected == Wayfinding.NONE:
		return
	selected = Wayfinding.NONE
	destination = Wayfinding.NONE
	screen.world.mark_landmark(selected, destination)
	if visible:
		_show_selection()


func _goal() -> Vector2i:
	if selected == Wayfinding.NONE:
		return Wayfinding.NONE
	var ways := screen.state.wayfinding
	if ways.doors.has(selected):
		var delta := (selected - screen.state.map.hero).abs()
		if maxi(delta.x, delta.y) == 1:
			return screen.state.map.hero
		return ways.beside(selected)
	if selected in ways.stairs or selected in ways.passages:
		return selected
	return Wayfinding.NONE


func _show_selection() -> void:
	var state := screen.state
	var find := GamepadRouter.hint("F9   Find", "LB / RB   Find") if Motion.key_hints() else "Find"
	_heading.text = "No landmarks yet" if _all().is_empty() else find
	for kind: String in GROUPS:
		var button: Button = buttons[kind]
		var cells: Array = _places[kind]
		button.visible = not cells.is_empty()
		if not button.visible:
			continue
		var index := cells.find(selected)
		var label: String = GROUPS[kind]
		if index >= 0 and state.wayfinding.stairs.get(selected) in [27, 28, 31, 32]:
			label = label.replace("Stairs", "Ladder")
		button.text = label
		if cells.size() > 1:
			button.text += ("  %d/%d" % [index + 1, cells.size()]) if index >= 0 else "  ×%d" % cells.size()
		button.tooltip_text = "Show next " + label.to_lower() if cells.size() > 1 else ""
		button.add_theme_stylebox_override("normal", UiTheme.button_style(
				Color("194539") if index >= 0 else UiTheme.PANEL_SOLID, UiTheme.TEAL if index >= 0 else UiTheme.LINE))
		button.add_theme_color_override("font_color", UiTheme.TEAL if index >= 0 else UiTheme.INK)
	back.text = "Back"
	destination = _goal()
	var steps := state.wayfinding.path_to(destination).size()
	walk.visible = selected != Wayfinding.NONE
	walk.disabled = steps == 0 or state.can_struggle
	walk.mouse_default_cursor_shape = Control.CURSOR_ARROW if walk.disabled else Control.CURSOR_POINTING_HAND
	walk.tooltip_text = ""
	if selected != Wayfinding.NONE:
		if destination == state.map.hero:
			walk.text = "Beside you" if destination != selected else "You’re here"
		elif state.can_struggle:
			walk.text = "Trapped"
		elif steps == 0:
			walk.text = "No clear route"
		else:
			var shortcut := GamepadRouter.hint("F10  ", "A  ") if Motion.key_hints() else ""
			walk.text = shortcut + ("Travel · 1 step" if steps == 1 else "Travel · %d steps" % steps)
			walk.tooltip_text = "Walk to the mark on this floor"
	screen.world.mark_landmark(selected, destination)
	selection_changed.emit()


func travel() -> void:
	if not walk.is_visible_in_tree() or walk.disabled or screen.dialogs.owns_input() \
			or not screen.input_router.can_use_map_actions() or screen.state.can_struggle:
		return
	var goal := _goal()
	if goal != destination or screen.state.wayfinding.path_to(goal).is_empty():
		refresh()
		return
	screen.input_router.cancel_automation()
	screen.world.center_hero()
	screen.send_map_click(goal)
