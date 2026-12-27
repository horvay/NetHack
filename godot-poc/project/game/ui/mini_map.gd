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
	Terrain.Kind.FLOOR: Color("455861"), Terrain.Kind.CORRIDOR: Color("657779"), Terrain.Kind.WALL: Color("93a6a4"),
	Terrain.Kind.DOORWAY: Color("8a7a5e"), Terrain.Kind.DOOR_OPEN: Color("b07a3c"), Terrain.Kind.DOOR_CLOSED: Color("eba44c"),
	Terrain.Kind.WATER: Color("2f6aa6"), Terrain.Kind.LAVA: Color("e0602a"), Terrain.Kind.ICE: Color("9fd8ef"),
	Terrain.Kind.TREE: Color("3f7a3a"), Terrain.Kind.BARS: Color("8090a0"), Terrain.Kind.FEATURE: Color("455861"),
	Terrain.Kind.DRAWBRIDGE: Color("8a6a40"), Terrain.Kind.CLOUD: Color("8a8a8a"), Terrain.Kind.AIR: Color("90c0e0"),
}

const CONTACT_COLORS := {
	"pet": Color("6bf09c"), "peaceful": Color("86caff"), "hostile": Color("ff6451"),
	"unknown": Color("baadc6"), "item": Color("ffdd91")
}

var screen: GameScreen
var _canvas: Control
var _hero_dot := Node2D.new()
var _title: Button
var closer: Button
var farther: Button
var _image: Image
var _texture: ImageTexture
var _masonry := {}
var _contacts := {}
var _near_contact := false
var _gates: Array[Vector2i] = []
var _dirty := true
var _pulse := 0.0
## Pixels per map cell, and where cell (0, 0) lands on the canvas.
var _scale := VIEW.x / MapModel.WIDTH
## The canvas size (Settings > Minimap).
var view := VIEW
var _origin := Vector2.ZERO
var _preview: Array[Vector2i] = []
var _preview_action := ""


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
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_title.add_theme_font_override("font", UiTheme.heading_font())
	_title.add_theme_font_size_override("font_size", 16)
	_title.add_theme_color_override("font_color", UiTheme.GOLD)
	_title.add_theme_stylebox_override("normal", UiTheme.inset_style(1))
	var highlight := UiTheme.button_style(UiTheme.PANEL_RAISED, UiTheme.TEAL)
	highlight.set_content_margin_all(1)
	_title.add_theme_stylebox_override("hover", highlight)
	_title.add_theme_stylebox_override("pressed", highlight)
	_title.draw.connect(_draw_expand)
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
	_canvas.mouse_default_cursor_shape = Control.CURSOR_CROSS
	_canvas.draw.connect(_draw_map)
	_canvas.gui_input.connect(_on_input)
	_canvas.mouse_exited.connect(_clear_preview)
	screen.state.request_changed.connect(func(_request: Dictionary) -> void:
		if screen.dialogs.is_travel_target() and not screen.state.map.blind:
			preview_route(screen.state.cursor, "travel")
		else:
			_clear_preview())
	column.add_child(_canvas)
	_hero_dot.draw.connect(_draw_hero)
	_canvas.add_child(_hero_dot)
	_image = Image.create_empty(MapModel.WIDTH, MapModel.HEIGHT, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)
	screen.state.map_changed.connect(func() -> void: _dirty = true)
	screen.state.status_changed.connect(func() -> void: _dirty = true)
	# A projectile can land after this frame's _process. Refresh now so
	# the floor sprite and its item dot appear on the same frame.
	screen.world.landings_changed.connect(_rebuild)


func _process(delta: float) -> void:
	_pulse += delta
	if _dirty:
		_rebuild()
	_hero_dot.queue_redraw()


## The heading opens the only full-map control on a narrow screen.
func _draw_expand() -> void:
	if screen.world.away_from_hero() or not _preview.is_empty():
		return
	var width := UiTheme.heading_font().get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	if width + 50 > _title.size.x:
		return
	var center := Vector2(14, _title.size.y / 2.0)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var point := center + corner * 6
		_title.draw_polyline(PackedVector2Array([point - Vector2(corner.x, 0) * 5, point,
				point - Vector2(0, corner.y) * 5]), UiTheme.TEAL, 2)


func _caption() -> void:
	if _preview_action == "travel" and _preview.is_empty() and screen.state.cursor != screen.state.map.hero:
		if screen.state.cursor in screen.state.wayfinding.pets:
			_title.text = "Pet in the way"
		else:
			_title.text = "No clear route" if screen.state.map.is_explored(screen.state.cursor) else "Unexplored"
		_title.add_theme_color_override("font_color", UiTheme.WARN)
		return
	if not _preview.is_empty():
		var lead := "Up to" if _preview_action == "follow" and _preview.size() > 1 else "Travel  · "
		var goal: Vector2i = _preview.back()
		var steps := "%d %s" % [_preview.size(), "step" if _preview.size() == 1 else "steps"]
		if screen.state.wayfinding.stairs.has(goal) and _preview_action in ["", "travel"]:
			var stairs := "Stairs down" if screen.state.wayfinding.stairs[goal] in Terrain.DESCENTS else "Stairs up"
			_title.text = stairs + ("  ·  " + steps if view.x > 300 else "")
		else:
			_title.text = lead + " " + steps
		_title.add_theme_color_override("font_color", UiTheme.TEAL)
		return
	var level := screen.state.level_name(true)
	var home := screen.world.away_from_hero()
	var room := view.x - 78
	# On narrow screens this heading is the Map button. Leave room
	# beside the name for the expand icon, even on named levels.
	var label := "Map · %d" % screen.state.map.depth if screen.state.map.depth > 0 else "Map"
	var short := screen.state.level_name()
	var choices := ["Full map  ·  " + short, "Map  ·  " + short, label]
	if get_viewport_rect().size.x >= 1260:
		choices.push_front(level)
	for candidate: String in choices:
		if UiTheme.heading_font().get_string_size(candidate, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 50 <= room:
			label = candidate
			break
	var center := GamepadRouter.hint("Center hero" if room >= 120 else "Center", "B  Center hero" if room >= 145 else "B  Center")
	_title.text = center if home else label
	if _show_other_routes():
		_title.text = "Other routes" if room >= 125 else "Routes"
		_title.tooltip_text = level + "  ·  View full map"
		_title.add_theme_color_override("font_color", UiTheme.TEAL)
		return
	_title.tooltip_text = level + ("  ·  Return to your hero" if home else "  ·  Full map and known landmarks")
	_title.add_theme_color_override("font_color", UiTheme.TEAL if home else UiTheme.GOLD)


## A long search here does not mean the wall is solid. If the map
## still has ordinary options, point them out without moving the hero.
func _show_other_routes() -> bool:
	return screen.state.wayfinding.has_other_routes() and not screen.world.away_from_hero() \
		and not screen.state.map.blind and _preview.is_empty()


func _rebuild() -> void:
	_dirty = false
	_canvas.queue_redraw()
	var state := screen.state
	_caption()
	_image.fill(Color(0, 0, 0, 0))
	_masonry.clear()
	_contacts.clear()
	_near_contact = false
	_gates.clear()
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			var pos := Vector2i(x, y)
			var cell := state.map.cell(pos)
			if cell.is_empty() or not state.map.is_explored(pos):
				continue
			var info := Terrain.classify(cell)
			var color: Color = COLORS.get(info.kind, Color(0, 0, 0, 0))
			if Terrain.STAIRS.has(info.cmap):
				color = StairsBadges.DOWN if info.cmap in Terrain.DESCENTS else UiTheme.GOLD
			elif info.cmap in [33, 36, 37]:
				color = Color("7fb8ff")
			elif info.kind == Terrain.Kind.FLOOR and (x + y) % 2 == 1:
				color = color.darkened(0.055)
			if not state.map.is_visible(pos) and color.a > 0:
				color = color.lerp(Color("101926"), 0.48)
			if info.kind == Terrain.Kind.WALL:
				_masonry[pos] = color
			elif info.kind == Terrain.Kind.DOOR_CLOSED:
				_gates.append(pos)
			var actor := str(cell.get("actorId", ""))
			if actor != "" and actor != "hero":
				if pos.distance_squared_to(state.map.hero) <= 2:
					_near_contact = true
				if CellActions.is_pet(cell):
					_contacts[pos] = "pet"
				elif CellActions.is_friendly(cell):
					_contacts[pos] = "peaceful"
				else:
					_contacts[pos] = "hostile" if CellActions._hostile(state, pos) else "unknown"
			elif cell.get("semanticKind") in MapModel.FLOOR_ITEMS and not cell.has("cmapIndex"):
				# Preserve the warning under loot and wait for flying items
				# to land before marking their final square.
				if not Terrain.is_hazard(info.cmap) and not screen.world.terrain.held_back.has(pos):
					_contacts[pos] = "item"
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


## During a short replay the engine already knows the destination.
## Draw the dot with the walking sprite. Clicks still use the real map.
func _hero_center() -> Vector2:
	var actor := screen.world.actors.hero_node()
	if is_instance_valid(actor) and Motion.enabled():
		return _origin + actor.position * (_scale / ActorLayer.TILE)
	return local_of_cell(screen.state.map.hero)


func _draw_map() -> void:
	_canvas.draw_rect(Rect2(Vector2.ZERO, view), UiTheme.WELL)
	# Faint chart lines sit behind the explored area.
	for col in range(1, int(view.x / 22.0)):
		_canvas.draw_line(Vector2(col * 22, 0), Vector2(col * 22, view.y), Color(UiTheme.LINE, 0.14))
	for row in range(1, int(view.y / 22.0)):
		_canvas.draw_line(Vector2(0, row * 22), Vector2(view.x, row * 22), Color(UiTheme.LINE, 0.14))
	_canvas.draw_texture_rect(_texture, Rect2(_origin, Vector2(MapModel.WIDTH, MapModel.HEIGHT) * _scale), false)
	_draw_structure()
	if _show_other_routes():
		var ways := screen.state.wayfinding
		for pos: Vector2i in ways.doors + ways.passages.keys():
			var at := local_of_cell(pos)
			var radius := clampf(_scale * 0.75, 6.2, 10)
			_canvas.draw_arc(at, radius, 0, TAU, 32, UiTheme.WELL, 3.6, true)
			_canvas.draw_arc(at, radius, 0, TAU, 32, UiTheme.TEAL, 1.8, true)
	for step in _preview:
		var dot := local_of_cell(step)
		var radius := clampf(_scale * 0.20, 1.2, 3.0)
		_canvas.draw_circle(dot, radius + 0.9, UiTheme.WELL)
		_canvas.draw_circle(dot, radius, UiTheme.TEAL)
	if not _preview.is_empty():
		var span := Vector2.ONE * maxf(_scale, 6.0)
		_canvas.draw_rect(Rect2(local_of_cell(_preview[-1]) - span * 0.5, span), UiTheme.TEAL, false, 1.3)
	var hero := screen.state.map.hero
	for pos: Vector2i in screen.state.wayfinding.last_seen:
		StairsBadges.draw_paw(_canvas, local_of_cell(pos), clampf(_scale * 0.6, 4.0, 6.3))
	for pos: Vector2i in screen.state.wayfinding.traps:
		if pos != hero and screen.state.map.cell(pos).get("actorId", "") == "":
			StairsBadges.draw_hazard(_canvas, local_of_cell(pos), clampf(_scale * 0.58, 3.6, 6.0), screen.state.map.is_visible(pos))
	for pos: Vector2i in screen.state.wayfinding.passages:
		if not _preview.is_empty() and _preview.back() == pos:
			continue
		var direction := screen.state.wayfinding.passage_direction(pos)
		StairsBadges.draw_passage(_canvas, local_of_cell(pos), direction, clampf(_scale * 0.45, 2.5, 5.2), true)
	for pos: Vector2i in screen.state.wayfinding.stairs:
		var down: bool = screen.state.wayfinding.stairs[pos] in Terrain.DESCENTS
		var radius := _hero_stair_radius() if pos == hero else clampf(_scale * 0.52, 4.5, 8.0)
		var center := local_of_cell(pos)
		if _contacts.has(pos):
			# One composite badge keeps the stairs visible under a pet
			# or monster. A separate dot would land on a neighboring cell.
			radius = clampf(_scale * 0.35, 3.7, 6.0)
			_canvas.draw_circle(center, radius + 3.1, UiTheme.WELL, true, -1, true)
			_canvas.draw_circle(center, radius + 2.4, CONTACT_COLORS[_contacts[pos]], true, -1, true)
		StairsBadges.draw_arrow(_canvas, center, down, radius, StairsBadges.DOWN if down else UiTheme.GOLD)
	# Contacts stay legible next to the stair badge and travel dots.
	for pos: Vector2i in _contacts:
		if not screen.state.wayfinding.stairs.has(pos):
			draw_contact(_canvas, local_of_cell(pos), _contacts[pos], clampf(_scale * 0.42, 2.0, 6.4))


func _hero_stair_radius() -> float:
	return clampf(_scale * 0.49, 2.8, 5.2) if _near_contact else 5.2


## At room scale give the walls a lip and doors a lit frame. Once
## the level fills the map the flat terrain colors carry the detail.
func _draw_structure() -> void:
	if _scale < 7.0:
		return
	var extent := Vector2.ONE * _scale
	for pos: Vector2i in _masonry:
		var wall := Rect2(local_of_cell(pos) - extent * 0.5, extent)
		var base: Color = _masonry[pos]
		_canvas.draw_rect(wall.grow(-0.5), base.darkened(0.38))
		_canvas.draw_rect(Rect2(wall.position + Vector2(1, 0.7), extent - Vector2(1.5, 2.8)), base)
		_canvas.draw_rect(Rect2(wall.position + Vector2(0.7, 0.4), Vector2(_scale - 1.5, 1.2)), base.lightened(0.32))
	for pos in _gates:
		var frame := Rect2(local_of_cell(pos) - extent * 0.5, extent)
		_canvas.draw_rect(frame.grow(-1.0), Color("382215"), false, 1.4)
		_canvas.draw_line(frame.get_center() - Vector2(0, _scale * 0.25),
				frame.get_center() + Vector2(0, _scale * 0.25), Color("382215"), 1.2)


## Shape and color both distinguish the pet, peaceful creatures and threats.
static func draw_contact(canvas: CanvasItem, center: Vector2, kind: String, radius: float) -> void:
	var ink := UiTheme.WELL
	match kind:
		"hostile":
			var points := PackedVector2Array([center + Vector2.UP * radius, center + Vector2.RIGHT * radius,
					center + Vector2.DOWN * radius, center + Vector2.LEFT * radius, center + Vector2.UP * radius])
			canvas.draw_polyline(points, ink, 2.4, true)
			canvas.draw_colored_polygon(points, CONTACT_COLORS[kind])
		"pet":
			canvas.draw_circle(center, radius + 0.9, ink, true, -1, true)
			canvas.draw_circle(center, radius, CONTACT_COLORS[kind], true, -1, true)
			if radius > 3.4:
				canvas.draw_arc(center, radius * 0.54, 0, TAU, 18, ink, 1.1, true)
		"peaceful":
			canvas.draw_circle(center, radius + 0.8, ink, true, -1, true)
			canvas.draw_arc(center, radius * 0.74, 0, TAU, 20, CONTACT_COLORS[kind], maxf(1.6, radius * 0.43), true)
		"unknown":
			canvas.draw_circle(center, radius, CONTACT_COLORS[kind], true, -1, true)
		"item":
			canvas.draw_circle(center, radius * 0.7, ink, true, -1, true)
			canvas.draw_circle(center, radius * 0.5, CONTACT_COLORS[kind], true, -1, true)


func _enter_tree() -> void:
	RenderingServer.frame_pre_draw.connect(_position_hero)


func _exit_tree() -> void:
	RenderingServer.frame_pre_draw.disconnect(_position_hero)


## Tweens advance after the minimap's draw commands have been queued.
## Move just the dot at render time so it and the sprite share a frame.
func _position_hero() -> void:
	_hero_dot.visible = screen.state.map.hero.x >= 0
	_hero_dot.position = _hero_center()


func _draw_hero() -> void:
	var r := 3.0 + (sin(_pulse * 4.0) if Motion.enabled() else 0.0)
	var hero := screen.state.map.hero
	if screen.state.wayfinding.stairs.has(hero) and _hero_dot.position.distance_to(local_of_cell(hero)) < 1.5:
		# Ring the stationary arrow once the walking sprite has arrived.
		_hero_dot.draw_arc(Vector2.ZERO, _hero_stair_radius() + 1.1, 0, TAU, 24, Color.WHITE, 1.4, true)
		if not _near_contact or _scale > 13:
			_hero_dot.draw_arc(Vector2.ZERO, r + 5.8, 0, TAU, 24, UiTheme.GOLD, 1.4, true)
		return
	if _near_contact and _scale < 10.0:
		var dot := clampf(_scale * 0.42, 1.7, 3.5)
		_hero_dot.draw_circle(Vector2.ZERO, dot + 1.2, UiTheme.GOLD, true, -1, true)
		_hero_dot.draw_circle(Vector2.ZERO, dot, Color.WHITE, true, -1, true)
		return
	_hero_dot.draw_arc(Vector2.ZERO, r + 3.0, 0, TAU, 24, UiTheme.GOLD, 1.5, true)
	_hero_dot.draw_circle(Vector2.ZERO, r + 1.5, Color(0, 0, 0, 0.6))
	_hero_dot.draw_circle(Vector2.ZERO, r, Color.WHITE)


func _clear_preview() -> void:
	if _preview.is_empty() and _preview_action == "":
		return
	_preview.clear()
	_preview_action = ""
	screen.world.preview_route(Wayfinding.NONE)
	_canvas.queue_redraw()
	_caption()


func preview_route(cell: Vector2i, action := "") -> void:
	_preview = screen.state.wayfinding.path_to(cell)
	_preview_action = action if action == "travel" or not _preview.is_empty() else ""
	screen.world.preview_route(cell if not _preview.is_empty() else Wayfinding.NONE, _preview_action == "next-wall")
	_canvas.queue_redraw()
	_caption()


func clear_action_preview(action: String) -> void:
	if _preview_action == action:
		_clear_preview()


func _on_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var cell := Vector2i(((event.position - _origin) / _scale).floor())
	if event is InputEventMouseMotion:
		_canvas.tooltip_text = screen.state.wayfinding.last_seen.get(cell, "")
		if (_contacts.has(cell) or screen.state.wayfinding.traps.has(cell)) and screen.state.map.is_visible(cell):
			var detail := CellDescriber.describe(screen.state, cell)
			_canvas.tooltip_text = str(detail.get("title", ""))
			if _contacts.get(cell, "") in ["hostile", "peaceful", "pet"]:
				_canvas.tooltip_text += "  ·  " + ItemText.sentence(_contacts[cell])
		var delta := (cell - screen.state.map.hero).abs()
		if maxi(delta.x, delta.y) > 1 and screen.input_router.can_use_map_actions() and not screen.state.map.blind:
			if screen.state.wayfinding.traps.has(cell):
				var intent := CellActions.click_intent(screen.state, cell)
				preview_route(intent.get("destination", Wayfinding.NONE))
			else:
				preview_route(cell)
		else:
			_clear_preview()
		# A travel preview already identifies the stairs in the title.
		if screen.state.wayfinding.stairs.has(cell) and _preview.is_empty():
			var down: bool = screen.state.wayfinding.stairs[cell] in Terrain.DESCENTS
			if _canvas.tooltip_text != "":
				_canvas.tooltip_text += "  ·  "
			_canvas.tooltip_text += "Stairs down" if down else "Stairs up"
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# Travel only: a click on or next to the hero would act on that square
		# (stairs, throne, fountain) or step and attack.
		var near := maxi(absi(cell.x - screen.state.map.hero.x), absi(cell.y - screen.state.map.hero.y)) <= 1
		if screen.input_router.can_use_map_actions() and screen.state.map.is_explored(cell) and not near:
			if screen.state.wayfinding.traps.has(cell):
				var intent := CellActions.click_intent(screen.state, cell)
				if intent.id == "approach":
					screen.input_router.run_cell_action(cell, intent)
			else:
				screen.send_map_click(cell)
		elif screen.state.request.get("kind") == "map_target":
			screen.send_map_click(cell)
