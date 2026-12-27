class_name MovementMenu
extends Control
## Choose what a map click will do, or start a direct map action.
## Opening and dismissing this menu never sends an engine command.

signal closed
var screen: GameScreen
var buttons := {}
var _panel := PanelContainer.new()

const MODES := {
	"walk": ["Walk", "movement-hint-icon", "Step or travel to a square."],
	"run": ["Long run", "speed-boots", "Follow bends. Can pass side paths."],
	"fight": ["Fight once", "long-sword", "Strike a neighboring square."],
}


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiTheme.theme()
	UiTheme.frame(_panel, 14)
	add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	_panel.add_child(column)
	var top := HBoxContainer.new()
	column.add_child(top)
	var title := UiTheme.section("Map clicks")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	var cancel := Button.new()
	cancel.text = GamepadRouter.hint("Close  Esc", "Close  B")
	cancel.custom_minimum_size.y = 36
	cancel.pressed.connect(close)
	top.add_child(cancel)
	for id in MODES:
		var spec: Array = MODES[id]
		var button := _button(id, spec[0], spec[1])
		column.add_child(button)
		button.custom_minimum_size = Vector2(362, 63)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.text += "\n" + spec[2]
		button.add_theme_font_size_override("font_size", 17)
		if screen.input_router.move_mode == id:
			UiTheme.accent_button(button, UiTheme.TEAL)
			set_meta("safe_focus", button)
		elif id == "fight":
			button.add_theme_color_override("font_color", UiTheme.BAD)
	column.add_child(HSeparator.new())
	var actions := HBoxContainer.new()
	column.add_child(actions)
	actions.add_child(_button("travel", "Travel…", "boots"))
	actions.add_child(_button("look", "Look…", "lenses"))
	actions.add_child(_button("overview", "Map", "magic-mapping-scroll"))
	resized.connect(_place)
	_panel.resized.connect(_place)


func _button(id: String, title: String, art: String) -> Button:
	var button := Button.new()
	UiTheme.icon_button(button, art, 32)
	button.text = title
	button.custom_minimum_size.y = 44
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_choose.bind(id))
	buttons[id] = button
	return button


func _ready() -> void:
	_place()
	_place.call_deferred()
	if Motion.enabled():
		_panel.modulate.a = 0
		_panel.create_tween().tween_property(_panel, "modulate:a", 1.0, 0.1)


func _place() -> void:
	if not is_inside_tree():
		return
	var at := screen.hud.action_bar.mode_button.get_global_rect()
	var y := maxf(12, at.position.y - _panel.size.y - 20)
	var hero := screen.hud.hero_card.get_global_rect()
	var left := hero.end.x + 8 if y < hero.end.y else 12.0
	var right := maxf(12, size.x - _panel.size.x - 12)
	_panel.position = Vector2(clampf(at.get_center().x - _panel.size.x / 2.0, minf(left, right), right), y)


func _choose(id: String) -> void:
	close()
	var router := screen.input_router
	if not router.can_use_map_actions():
		return
	if MODES.has(id):
		router.move_mode = id
	elif id == "travel":
		router.send_command("_")
	else:
		router.open_ui(id)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and not _panel.get_global_rect().has_point(event.global_position):
		close()
		accept_event()


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	return false


func close() -> void:
	if not is_queued_for_deletion():
		closed.emit()
		queue_free()
