class_name ModalCard
extends Control
## Base for centered dialogs: dims the world, animates in, and lays out a
## title, a body and a footer row of buttons. Subclasses fill `body`.

signal closed

var card: PanelContainer
var title_label: Label
var subtitle_label: Label
var body: VBoxContainer
var footer: HBoxContainer
var dim: ColorRect
var center: CenterContainer
var card_width := 560.0
var dim_alpha := 0.45
var _closing := false
var _appear: Tween
var _target_projection := Transform2D.IDENTITY


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiTheme.theme()
	dim = ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.02, dim_alpha)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	card = PanelContainer.new()
	UiTheme.frame(card, 18, 30)
	center.add_child(card)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	card.add_child(column)
	title_label = Label.new()
	title_label.theme_type_variation = "HeaderLabel"
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(title_label)
	subtitle_label = Label.new()
	subtitle_label.theme_type_variation = "CaptionLabel"
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.visible = false
	column.add_child(subtitle_label)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	column.add_child(body)
	footer = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.add_theme_constant_override("separation", 8)
	column.add_child(footer)


func _ready() -> void:
	resized.connect(_fit_width)
	_fit_width()
	dim.color.a = dim_alpha
	card.pivot_offset = card.size / 2.0
	modulate.a = 0.0
	card.scale = Vector2(0.96, 0.96) if Motion.enabled() else Vector2.ONE
	_appear = create_tween().set_parallel()
	_appear.tween_property(self, "modulate:a", 1.0, 0.14)
	_appear.tween_property(card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _fit_width() -> void:
	var width := minf(card_width, get_viewport_rect().size.x - 40.0)
	card.custom_minimum_size.x = width
	title_label.custom_minimum_size.x = width - 40


## Keep the header and footer on screen even when increasing interface
## size mid-game. Only a panel's scrolling middle needs to shrink.
func fit_height(control: Control, preferred: float, reserved := 210.0) -> void:
	var fit := func() -> void:
		control.custom_minimum_size.y = minf(preferred, maxf(92, get_viewport_rect().size.y - reserved))
	ready.connect(fit)
	resized.connect(fit)


## A scrolling body leaves the title and actions within reach. Every
## focused control in the contents stays visible when using a pad or Tab.
func scroll_body(content: Control, preferred: float, reserved := 210.0) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	fit_height(scroll, preferred, reserved)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	body.add_child(scroll)
	return scroll


## Keep the chosen creature in sight while naming a pet or deciding
## whether to attack. A large on-screen keyboard may need the whole view.
func avoid_target(screen: GameScreen, target: Vector2i, color := UiTheme.WARN) -> void:
	# The target can be one of several identical creatures in the lane.
	dim.draw.connect(func() -> void:
		var size_on_map := screen.world.camera.zoom * WorldView.TILE
		var rect := Rect2(screen.world.screen_of_cell(target) - size_on_map * 0.5, size_on_map)
		dim.draw_rect(rect, Color("11131ccc"), false, 5.0)
		dim.draw_rect(rect, color, false, 2.5))
	dim.queue_redraw()
	# The title initially wraps at width zero. Measure once the
	# container has laid out the card, and again if its height changes.
	var place := _place_by_target.bind(screen, target)
	card.resized.connect(place)
	get_tree().process_frame.connect(_track_target.bind(screen, target))
	place.call_deferred()


func _track_target(screen: GameScreen, target: Vector2i) -> void:
	if is_inside_tree() and not is_queued_for_deletion() and screen.world.get_canvas_transform() != _target_projection:
		_place_by_target(screen, target)


func _place_by_target(screen: GameScreen, target: Vector2i) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	_target_projection = screen.world.get_canvas_transform()
	dim.queue_redraw()
	var hero := screen.world.screen_of_cell(screen.state.map.hero)
	var other := screen.world.screen_of_cell(target)
	var gap := 16.0 * screen.world.camera.zoom.y + 12
	var above := minf(hero.y, other.y) - gap
	var below := maxf(hero.y, other.y) + gap
	var view := get_viewport_rect().size
	var fits_above := card.size.y + 12 <= above
	var fits_below := card.size.y + 12 <= view.y - below
	# On a compact screen the gap between the HUD panels is off-center.
	# If a wide minimap closes it, prefer the free space below the pair.
	var left := screen.hud.hero_card.get_global_rect().end.x + 10.0
	var right := screen.hud.minimap.get_global_rect().position.x - 10.0
	var fits_gap := card.size.x <= right - left
	var use_top := fits_above and (not fits_below or (fits_gap and above > view.y - below))
	center.offset_bottom = above - view.y if use_top else 0.0
	center.offset_top = below if fits_below and not use_top else 0.0
	center.offset_left = left if use_top and fits_gap else 0.0
	center.offset_right = right - view.x if use_top and fits_gap else 0.0


func set_title(text: String, subtitle := "") -> void:
	title_label.text = text
	subtitle_label.text = subtitle
	subtitle_label.visible = subtitle != ""


func add_footer_button(text: String, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	# Pad players see the pad's buttons instead of keys.
	if GamepadRouter.active:
		text = text.replace("  Esc", "  B").replace("  Enter", "  A")
	button.text = text
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(110, 42)
	if primary:
		UiTheme.accent_button(button)
	button.pressed.connect(callback)
	footer.add_child(button)
	return button


func close() -> void:
	if _closing or is_queued_for_deletion():
		return
	_closing = true
	# The host releases the question immediately. Its fading children must
	# neither take the next click nor submit a second answer.
	mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	set_process_input(false)
	if _appear and _appear.is_valid():
		_appear.kill()
	closed.emit()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.1)
	tween.tween_callback(queue_free)


## Subclasses handle keys here; return true when consumed.
func handle_key(_event: InputEventKey) -> bool:
	return false
