class_name CellInspector
extends PanelContainer
## A square's public description and what clicking will do right now.

var screen: GameScreen
var title: Label
var lines: VBoxContainer
var _cell := Vector2i(-1, -1)
var _at := Vector2.ZERO
var _icon: TextureRect
var _intent: Label
var _hint: Label


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UiTheme.panel_style(Color("0d1922f7"), UiTheme.BRASS, 7, 1, 12))
	visible = false
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	add_child(column)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	column.add_child(heading)
	_icon = _art(32)
	heading.add_child(_icon)
	title = UiTheme.caption("", UiTheme.GOLD, 20)
	title.add_theme_font_override("font", UiTheme.bold_font())
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	lines = VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	column.add_child(lines)
	_intent = UiTheme.caption("", UiTheme.TEAL, 17)
	_intent.add_theme_font_override("font", UiTheme.bold_font())
	column.add_child(_intent)
	_hint = UiTheme.caption("", UiTheme.INK_DIM, 15)
	column.add_child(_hint)


func _art(pixels: int) -> TextureRect:
	var art := TextureRect.new()
	art.custom_minimum_size = Vector2(pixels, pixels)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return art


func _wrap(label: Label, width: int) -> void:
	var font := label.get_theme_font("font")
	var wide := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x > width
	label.custom_minimum_size.x = width if wide else 0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wide else TextServer.AUTOWRAP_OFF


func show_cell(cell: Vector2i, screen_position: Vector2) -> void:
	_at = screen_position
	if cell != _cell:
		var info := CellDescriber.describe(screen.state, cell)
		if info.is_empty():
			hide_card()
			return
		_cell = cell
		title.text = info.title
		_wrap(title, 312)
		var resolver := TileResolver.shared()
		var known := screen.state.map.is_explored(cell)
		var data := screen.state.map.cell(cell) if known else {}
		var has_icon := str(data.get("actorId", "")) != "" or str(data.get("semanticKind", "")) in ["monster", "object", "item", "pet"]
		_icon.texture = resolver.texture(resolver.asset_for_cell(data, screen.state.character)) if has_icon else null
		_icon.visible = _icon.texture != null
		for child in lines.get_children():
			lines.remove_child(child)
			child.queue_free()
		for line in info.lines:
			var detail := UiTheme.caption(line)
			lines.add_child(detail)
			_wrap(detail, 352)
		var pile := screen.state.map.pile(cell) if known else []
		if pile.size() > 1 or (cell == screen.state.map.hero and not pile.is_empty()):
			for item in pile.slice(0, 7):
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				var art := _art(24)
				art.texture = ItemText.icon(item, screen.state)
				row.add_child(art)
				var label := UiTheme.caption(str(item.get("displayName", "")), UiTheme.INK, 16)
				row.add_child(label)
				lines.add_child(row)
				_wrap(label, 320)
			if pile.size() > 7:
				lines.add_child(UiTheme.caption("…and %d more" % (pile.size() - 7)))
		lines.visible = lines.get_child_count() > 0
		_show_intent(cell)
		reset_size()
	visible = true
	_place()


func _show_intent(cell: Vector2i) -> void:
	var delta := cell - screen.state.map.hero
	var kind := str(screen.state.request.get("kind", ""))
	var router := screen.input_router
	var state := screen.state
	_intent.visible = kind in ["map_target", "direction"] or router.can_use_map_actions()
	_hint.visible = _intent.visible
	_hint.text = "Right-click to cancel" if kind != "command" else "Right-click for actions"
	var label := ""
	var color := UiTheme.TEAL
	if kind == "direction":
		var step := InputRouter.aim_step(delta)
		var dir := "." if step == Vector2i.ZERO else state.direction_key(step)
		if state.offers_direction(str(state.request.get("query", "")), dir):
			label = "Aim " + router._direction_words(dir) if dir != "." else "Target yourself"
			if step != Vector2i.ZERO and step.x * delta.y != step.y * delta.x:
				_hint.text = "Aim follows the marked line  ·  Right-click cancels"
		else:
			label = "Direction unavailable"
			color = UiTheme.WARN
	elif kind == "map_target":
		label = "Choose this square"
	elif delta != Vector2i.ZERO and router.move_mode == "run":
		label = "Run " + router._direction_words(state.direction_key(InputRouter.aim_step(delta)))
		color = UiTheme.GOLD
	elif delta != Vector2i.ZERO and router.move_mode == "fight":
		if maxi(absi(delta.x), absi(delta.y)) == 1:
			label = "Attack here"
			color = UiTheme.BAD
		else:
			label = "Fight needs a neighboring square"
			color = UiTheme.WARN
	else:
		var intent := CellActions.click_intent(state, cell)
		label = str(intent.label)
		if intent.id == "attack":
			color = UiTheme.BAD
		elif intent.id == "feel":
			label += " " + router.direction_name(delta)
		elif intent.id == "travel":
			label += "   ·   %d squares away" % maxi(absi(delta.x), absi(delta.y))
		elif intent.id == "here":
			_hint.visible = false
	_intent.text = ("Click   ·   " if color != UiTheme.WARN else "") + label
	_intent.add_theme_color_override("font_color", color)


func _place() -> void:
	var view := get_viewport_rect().size
	var hero := screen.world.screen_of_cell(screen.state.map.hero)
	var half := 16.0 * screen.world.camera.zoom.x
	var hero_rect := Rect2(hero - Vector2(half, half), Vector2(half, half) * 2)
	# Keep the hovered tile and the hero uncovered. Prefer the side of the
	# pointer away from the hero, then flip if we hit a viewport edge.
	var right := _at.x + half + 12.0
	var left := _at.x - size.x - half - 12.0
	var x := right if _at.x >= hero.x else left
	if x < 10:
		x = right
	if x + size.x > view.x - 10:
		x = left
	var at := Vector2(x, _at.y - minf(45.0, size.y * 0.45))
	if Rect2(at, size).intersects(hero_rect):
		at.y = hero_rect.position.y - size.y - 14 if _at.y < hero.y else hero_rect.end.y + 14
	at.x = clampf(at.x, 10.0, maxf(10.0, view.x - size.x - 10.0))
	at.y = clampf(at.y, 10.0, maxf(10.0, view.y - size.y - 126.0))
	position = at


func refresh() -> void:
	if not visible or not MapModel.in_bounds(_cell):
		return
	var cell := _cell
	_cell = Vector2i(-1, -1)
	show_cell(cell, _at)


func hide_card() -> void:
	visible = false
	_cell = Vector2i(-1, -1)
