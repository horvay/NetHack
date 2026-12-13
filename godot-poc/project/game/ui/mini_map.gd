class_name MiniMap
extends PanelContainer
## The whole level at a glance: explored terrain, stairs, the hero and the
## creatures in sight. Click a spot to travel there. The explored part fills
## the panel (zoomed up to MAX_CELL px per cell) rather than sitting tiny in
## an 80x21 grid.

const VIEW := Vector2(330, 132)
const SIZES := {"small": 0.7, "medium": 1.0, "large": 1.45}
const MAX_CELL := 15.0
const COLORS := {
	Terrain.Kind.FLOOR: Color("565d5b"), Terrain.Kind.CORRIDOR: Color("514940"), Terrain.Kind.WALL: Color("94aaa7"),
	Terrain.Kind.DOORWAY: Color("8a7a5e"), Terrain.Kind.DOOR_OPEN: Color("b07a3c"), Terrain.Kind.DOOR_CLOSED: Color("c4863c"),
	Terrain.Kind.WATER: Color("2f6aa6"), Terrain.Kind.LAVA: Color("e0602a"), Terrain.Kind.ICE: Color("9fd8ef"),
	Terrain.Kind.TREE: Color("3f7a3a"), Terrain.Kind.BARS: Color("8090a0"), Terrain.Kind.FEATURE: Color("565d5b"),
	Terrain.Kind.DRAWBRIDGE: Color("8a6a40"), Terrain.Kind.CLOUD: Color("8a8a8a"), Terrain.Kind.AIR: Color("90c0e0"),
}

var screen: GameScreen
var _canvas: Control
var _title: Button
var closer: Button
var farther: Button
var _image: Image
var _texture: ImageTexture
var _dirty := true
var _pulse := 0.0
## Pixels per map cell, and where cell (0, 0) lands on the canvas.
var _scale := VIEW.x / MapModel.WIDTH
## The canvas size (Settings > Minimap).
var view := VIEW
var _origin := Vector2.ZERO


## Resizes to Settings > Minimap.
func apply_size() -> void:
	var size_name := App.instance.settings.minimap_size if App.instance else "medium"
	view = (VIEW * float(SIZES.get(size_name, 1.0))).round()
	if is_inside_tree():
		var window := get_viewport_rect().size
		var compact := window.y < 800 or window.x < 1370
		if compact:
			view *= 0.72
		view *= minf(1.0, window.x * 0.30 / view.x)
		view = view.round()
		if compact:
			view.y = roundf(view.y * 0.84)
		UiTheme.frame(self, 8 if compact else 12, 18)
		offset_top = 10 if compact else 16
	if _canvas:
		_canvas.custom_minimum_size = view
	reset_size()
	offset_left = -offset_top - size.x
	offset_right = -offset_top
	_dirty = true
	size_changed.emit()


## The panel changed size (the level banner keeps below it).
signal size_changed


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	UiTheme.frame(self, 12, 18)
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	anchor_left = 1.0
	anchor_right = 1.0
	offset_right = -18
	offset_top = 16
	apply_size.call_deferred()
	screen.get_viewport().size_changed.connect(apply_size)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	add_child(column)
	_title = Button.new()
	_title.focus_mode = Control.FOCUS_NONE
	_title.flat = true
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.add_theme_font_override("font", UiTheme.heading_font())
	_title.add_theme_font_size_override("font_size", 16)
	_title.add_theme_color_override("font_color", UiTheme.GOLD)
	_title.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_title.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_title.pressed.connect(screen.world.toggle_overview)
	var tools := HBoxContainer.new()
	column.add_child(tools)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools.add_child(_title)
	for sign_text in ["−", "+"]:
		var zoom := Button.new()
		zoom.text = sign_text
		zoom.custom_minimum_size = Vector2(30, 28)
		zoom.add_theme_font_size_override("font_size", 20)
		zoom.add_theme_stylebox_override("normal", UiTheme.inset_style(1))
		var hover := UiTheme.button_style(UiTheme.PANEL_RAISED, UiTheme.GOLD)
		hover.set_content_margin_all(1)
		zoom.add_theme_stylebox_override("hover", hover)
		zoom.add_theme_stylebox_override("pressed", hover)
		zoom.focus_mode = Control.FOCUS_NONE
		zoom.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tools.add_child(zoom)
		if sign_text == "+":
			closer = zoom
			zoom.tooltip_text = "Zoom in"
			zoom.pressed.connect(screen.world.zoom_in)
		else:
			farther = zoom
			zoom.tooltip_text = "Zoom out"
			zoom.pressed.connect(screen.world.zoom_out)
	screen.world.view_changed.connect(_caption)
	_canvas = Control.new()
	_canvas.custom_minimum_size = view
	_canvas.clip_contents = true
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.tooltip_text = "Click a distant explored square to travel"
	_canvas.mouse_default_cursor_shape = Control.CURSOR_CROSS
	_canvas.draw.connect(_draw_map)
	_canvas.gui_input.connect(_on_input)
	column.add_child(_canvas)
	_image = Image.create_empty(MapModel.WIDTH, MapModel.HEIGHT, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)
	screen.state.map_changed.connect(func() -> void: _dirty = true)
	screen.state.status_changed.connect(func() -> void: _dirty = true)


func _process(delta: float) -> void:
	_pulse += delta
	if _dirty:
		_dirty = false
		_rebuild()
	_canvas.queue_redraw()


func _caption() -> void:
	var level := screen.state.level_name(true)
	var home := screen.world.away_from_hero()
	var room := view.x - 78
	var level_width := UiTheme.heading_font().get_string_size(level, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var label := level if level_width <= room else "Map  ·  " + screen.state.level_name()
	if room < 128:
		label = screen.state.level_name()
	_title.text = ("Center hero" if room >= 120 else "Center") if home else label
	_title.tooltip_text = level + ("  ·  Return to your hero" if home else "  ·  Click for the full map. Drag the dungeon to pan.")
	_title.add_theme_color_override("font_color", UiTheme.TEAL if home else UiTheme.GOLD)


func _rebuild() -> void:
	var state := screen.state
	_caption()
	_image.fill(Color(0, 0, 0, 0))
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			var pos := Vector2i(x, y)
			var cell := state.map.cell(pos)
			if cell.is_empty() or not state.map.is_explored(pos):
				continue
			var info := Terrain.classify(cell)
			var color: Color = COLORS.get(info.kind, Color(0, 0, 0, 0))
			if Terrain.STAIRS.has(info.cmap):
				color = UiTheme.GOLD
			elif info.cmap in [33, 36, 37]:
				color = Color("7fb8ff")
			if not state.map.is_visible(pos) and color.a > 0:
				color = color.darkened(0.45)
			var actor := str(cell.get("actorId", ""))
			if actor != "" and actor != "hero":
				color = Color("5af08c") if int(cell.get("glyphFlags", 0)) & 0x10 else Color("ff5a4a")
			elif str(cell.get("semanticKind", "")) in ["object", "item"] and not cell.has("cmapIndex"):
				color = Color("e8d27a")
			_image.set_pixel(x, y, color)
	_texture.update(_image)
	_fit()


## Frames the explored area (plus a margin) in the panel.
func _fit() -> void:
	var state := screen.state
	var bounds := Rect2i(state.map.hero if state.map.hero.x >= 0 else Vector2i.ZERO, Vector2i.ONE)
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			if state.map.is_explored(Vector2i(x, y)):
				bounds = bounds.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
	bounds = bounds.grow(2).intersection(Rect2i(0, 0, MapModel.WIDTH, MapModel.HEIGHT))
	_scale = clampf(minf(view.x / bounds.size.x, view.y / bounds.size.y), view.x / MapModel.WIDTH, MAX_CELL * view.x / VIEW.x)
	_origin = (view - Vector2(bounds.size) * _scale) / 2.0 - Vector2(bounds.position) * _scale


## A map cell's centre on the minimap canvas.
func local_of_cell(cell: Vector2i) -> Vector2:
	return _origin + (Vector2(cell) + Vector2(0.5, 0.5)) * _scale


func _draw_map() -> void:
	_canvas.draw_rect(Rect2(Vector2.ZERO, view), UiTheme.WELL)
	# Faint chart lines sit behind the explored area.
	for col in range(1, int(view.x / 22.0)):
		_canvas.draw_line(Vector2(col * 22, 0), Vector2(col * 22, view.y), Color(UiTheme.LINE, 0.14))
	for row in range(1, int(view.y / 22.0)):
		_canvas.draw_line(Vector2(0, row * 22), Vector2(view.x, row * 22), Color(UiTheme.LINE, 0.14))
	_canvas.draw_texture_rect(_texture, Rect2(_origin, Vector2(MapModel.WIDTH, MapModel.HEIGHT) * _scale), false)
	var hero := screen.state.map.hero
	if hero.x >= 0:
		var center := local_of_cell(hero)
		var r := 3.0 + (sin(_pulse * 4.0) if Motion.enabled() else 0.0)
		_canvas.draw_arc(center, r + 3.0, 0, TAU, 24, UiTheme.GOLD, 1.5, true)
		_canvas.draw_circle(center, r + 1.5, Color(0, 0, 0, 0.6))
		_canvas.draw_circle(center, r, Color.WHITE)


func _on_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var cell := Vector2i(((event.position - _origin) / _scale).floor())
		# Travel only: a click on or next to the hero would act on that square
		# (stairs, throne, fountain) or step and attack.
		var near := maxi(absi(cell.x - screen.state.map.hero.x), absi(cell.y - screen.state.map.hero.y)) <= 1
		if screen.input_router.can_use_map_actions() and screen.state.map.is_explored(cell) and not near:
			screen.send_map_click(cell)
		elif screen.state.request.get("kind") == "map_target":
			screen.send_map_click(cell)
