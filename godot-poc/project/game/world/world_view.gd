class_name WorldView
extends Node2D
## The living dungeon: terrain, liquids, actors, fog of war and effects,
## followed by a smooth camera. Rebuilds at most once per frame, however many
## map events arrived.

signal cell_clicked(cell: Vector2i, button: int)
signal cell_hovered(cell: Vector2i)
signal view_changed
## The terrain and minimap release a missile on the same beat.
signal landings_changed

const TILE := 32
const ZOOMS := [0.75, 1.0, 1.5, 2.0, 2.5, 3.0, 4.0]

var state: GameState
var backdrop_material: ShaderMaterial
var terrain: TerrainLayer
var liquids: Node2D
var glow: EffectLayer
var actors: ActorLayer
var fog: ColorRect
var symbols: SymbolLayer
## Overview only: a pulsing marker so the hero is found at a glance.
var beacon: Node2D
var effects: EffectLayer
## Normal-blend layer for floating combat text (effects is additive).
var floaters: EffectLayer
var camera: Camera2D
var hover_marker: Node2D
var reticle: Node2D
var compass: Node2D
var engulf: Sprite2D
var _engulf_time := 0.0

var _dirty := true
var _vision_image: Image
var _vision_texture: ImageTexture
const NORMAL_ZOOM := 4
var _zoom_index := NORMAL_ZOOM
var _auto_zoom := false
var _fit_entry := true
var _shake := 0.0
var _hovered := Vector2i(-1, -1)
var _walk_preview := false
var _run_preview := false
var _search_hover := false
var _search_pulse := 0.0
var _search_tween: Tween
var _overview := false
var _panned := false
var _camera_tween: Tween
var _bounds := Rect2i()
var _snap := true
var _entering_level := false
var _anchor := Vector2.INF
var _framed_cell := Wayfinding.NONE
var _room := Rect2i()
var left_panel := Rect2()
var right_panel := Rect2()


var _anim_serial := 0
var _anim_nodes: Array[Node] = []


func setup(game_state: GameState) -> void:
	state = game_state
	state.map_changed.connect(func() -> void: _dirty = true)
	state.animation_ready.connect(_play_animation)
	state.level_changed.connect(_on_level_changed)
	state.hero_moved.connect(func(_from: Vector2i, _to: Vector2i) -> void:
		if _panned:
			center_hero())

	terrain = TerrainLayer.new()
	terrain.state = state
	add_child(terrain)

	liquids = Node2D.new()
	var liquid_material := ShaderMaterial.new()
	liquid_material.shader = load("res://game/world/liquid.gdshader")
	liquids.material = liquid_material
	liquids.draw.connect(_draw_liquids)
	add_child(liquids)

	glow = EffectLayer.new()
	glow.state = state
	var add_material := CanvasItemMaterial.new()
	add_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add_material
	add_child(glow)
	terrain.painted.connect(func() -> void:
		glow.set_ambient(terrain.glow_cells)
		liquids.queue_redraw())

	actors = ActorLayer.new()
	actors.state = state
	add_child(actors)

	_vision_image = Image.create_empty(MapModel.WIDTH, MapModel.HEIGHT, false, Image.FORMAT_RGB8)
	_vision_texture = ImageTexture.create_from_image(_vision_image)
	fog = ColorRect.new()
	fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fog.size = Vector2(MapModel.WIDTH * TILE, MapModel.HEIGHT * TILE)
	var fog_material := ShaderMaterial.new()
	fog_material.shader = load("res://game/world/fog.gdshader")
	fog_material.set_shader_parameter("vision_tex", _vision_texture)
	fog_material.set_shader_parameter("map_cells", Vector2(MapModel.WIDTH, MapModel.HEIGHT))
	fog.material = fog_material
	add_child(fog)
	var stairs := StairsBadges.new()
	stairs.terrain = terrain
	stairs.state = state
	add_child(stairs)
	symbols = SymbolLayer.new()
	symbols.state = state
	add_child(symbols)
	beacon = Node2D.new()
	beacon.visible = false
	beacon.z_index = 3 # Beneath the stair, trap and item markers.
	beacon.draw.connect(_draw_beacon)
	add_child(beacon)

	hover_marker = Node2D.new()
	hover_marker.draw.connect(_draw_hover)
	state.searched.connect(hover_marker.queue_redraw)
	add_child(hover_marker)
	reticle = Node2D.new()
	reticle.draw.connect(_draw_reticle)
	reticle.visible = false
	add_child(reticle)
	compass = Node2D.new()
	compass.draw.connect(_draw_compass)
	compass.visible = false
	add_child(compass)
	compass.visibility_changed.connect(func() -> void:
		stairs.aiming = compass.visible
		stairs.queue_redraw())
	state.request_changed.connect(func(request: Dictionary) -> void:
		reticle.visible = str(request.get("kind", "")) == "map_target"
		reticle.queue_redraw()
		_blocked_aim = false
		compass.visible = str(request.get("kind", "")) == "direction"
		hover_marker.queue_redraw()
		compass.queue_redraw()
		if (compass.visible or reticle.visible) and _panned:
			center_hero())
	state.cursor_moved.connect(func(cell: Vector2i) -> void:
		if reticle.visible:
			reticle.queue_redraw()
			camera.position = _clamped_camera_target(Vector2(cell * TILE)))

	effects = EffectLayer.new()
	effects.state = state
	var beam_material := CanvasItemMaterial.new()
	beam_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	effects.material = beam_material
	add_child(effects)
	floaters = EffectLayer.new()
	floaters.state = state
	add_child(floaters)
	actors.actor_vanished.connect(func(_id: String, cell: Vector2i, texture: Texture2D, was_visible: bool) -> void:
		if was_visible:
			effects.puff(cell, texture))

	engulf = Sprite2D.new()
	engulf.visible = false
	engulf.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(engulf)
	# The hero can move above the fog layer when blind. Targeting and
	# effects must still draw on top of the hero.
	for overlay in [hover_marker, reticle, compass, effects, floaters, engulf]:
		overlay.z_index = 2

	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 15.0
	add_child(camera)
	camera.make_current()
	if App.instance:
		var initial := App.instance.settings.default_zoom
		_auto_zoom = initial == -1
		if not _auto_zoom:
			_zoom_index = clampi(initial, 0, ZOOMS.size() - 1)
	_apply_zoom(false)
	get_viewport().size_changed.connect(_refit)
	apply_settings()


func _process(delta: float) -> void:
	if state == null:
		return
	if _dirty:
		_dirty = false
		_rebuild()
	var hero := actors.hero_node()
	if hero:
		var hero_cell := hero.position / TILE - Vector2(0.5, 0.5)
		(fog.material as ShaderMaterial).set_shader_parameter("hero_cell", hero_cell)
		if not _overview and not _panned and not reticle.visible:
			camera.position = _follow_target(hero.position)
			if _snap:
				_snap = false
				camera.reset_smoothing()
		if beacon.visible:
			beacon.position = hero.position
			beacon.queue_redraw()
	(fog.material as ShaderMaterial).set_shader_parameter("blind", 1.0 if state.map.blind else 0.0)
	if engulf.visible:
		_engulf_time += delta
		var pulse := 3.4 + sin(_engulf_time * 3.0) * 0.18
		engulf.scale = Vector2(pulse, pulse)
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta * 3.5)
		camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _shake * 6.0
	else:
		camera.offset = Vector2.ZERO


## Frame a room once on entry. Opening a door or spotting a distant
## monster leaves the square under the pointer still, even when the known
## map grows. A long travel replay waits until the hero reaches the room.
func _follow_target(hero: Vector2) -> Vector2:
	var tile := Vector2i((hero / TILE).floor())
	var entered := tile == state.map.hero and tile != _framed_cell
	if entered:
		_framed_cell = tile
		if not _room.has_point(tile):
			_room = state.wayfinding.current_room()
			if _room.has_area() and not state.map.blind:
				_anchor = (Vector2(_room.position) + Vector2(_room.size) * 0.5) * TILE
	if _auto_zoom and _fit_entry and _room.has_area() and right_panel.has_area():
		_fit_entry = false
		var index := _entry_zoom()
		if index != _zoom_index:
			_zoom_index = index
			_apply_zoom(false)
	var window := get_viewport_rect().size
	var short := window.y < 760
	var view := window / camera.zoom
	var drift := (view * (Vector2(0.14, 0.085) if short else Vector2(0.22, 0.135))).min(Vector2(5, 2.5) * TILE)
	if _anchor == Vector2.INF:
		_anchor = hero
	if _room.has_point(tile):
		var half := Vector2(_room.size - Vector2i.ONE) * (0.5 * TILE)
		drift = drift.max(half.min(view * Vector2(0.265, 0.18)))
	elif tile == state.map.hero:
		# At a passage bend, the previous room can pull the hero nearly
		# off the side. Leave space ahead for the newly visible doorway.
		drift = drift.min(view * Vector2(0.103, 0.09))
	_anchor = _anchor.clamp(hero - drift, hero + drift)
	var lift := 10.0 if short else 30.0
	# On entering a corridor, leave room for the entire footprint at
	# either edge. Keep the camera still if vision changes mid-turn.
	if entered and not _room.has_area() and not state.map.blind:
		var span := view.x * 0.5 - TILE * 0.65
		var lo := hero.x - drift.x
		var hi := hero.x + drift.x
		for pos: Vector2i in state.wayfinding.passages:
			if pos.y == tile.y and absf(pos.x - tile.x) * TILE <= span:
				var x := ActorLayer.cell_center(pos).x
				lo = maxf(lo, x - span)
				hi = minf(hi, x + span)
		_anchor.x = clampf(_anchor.x, lo, hi)
		if Terrain.classify(state.map.cell(tile)).kind in [Terrain.Kind.DOORWAY, Terrain.Kind.DOOR_OPEN]:
			var clearance := _doorway_clearance(_anchor + Vector2(0, lift / camera.zoom.y), window)
			_anchor.y = maxf(hero.y - drift.y, _anchor.y - clearance)
	var target := _anchor + Vector2(0, lift / camera.zoom.y)
	if _room.has_point(tile):
		target = _frame_walls(target, window)
	# At high zoom the full room may not fit. Keep the hero and at
	# least the next step above the dock while following movement.
	var below := maxf(0.0, (0.5 * window.y - 174.0) / camera.zoom.y - 1.55 * TILE)
	target.y = maxf(target.y, hero.y - below)
	return target


## A door is outside both rooms. On the step onto its threshold,
## keep visible loot clear of the HUD without reacting to hover or to
## changes in vision while standing still. Leave the normal leash in charge.
func _doorway_clearance(target: Vector2, window: Vector2) -> float:
	var size := camera.zoom * TILE
	var nudge := 0.0
	for cell: Vector2i in state.wayfinding.visible_items:
		var center := window * 0.5 + (ActorLayer.cell_center(cell) - target) * camera.zoom
		var rect := Rect2(center - size * 0.5, size)
		for panel: Rect2 in [left_panel, right_panel]:
			if panel.has_area() and panel.grow(6).intersects(rect):
				nudge = maxf(nudge, panel.end.y + 8.0 - rect.position.y)
	return minf(nudge, 1.5 * size.y) / camera.zoom.y


## Keep the room between the HUD corners or below them. At a large
## zoom protect the centers of the tiles even if the masonry won't fit.
## Use fixed room bounds, never new information behind an opened door.
func _frame_walls(target: Vector2, window: Vector2) -> Vector2:
	var span := Vector2(_room.size + Vector2i(2, 2)) * TILE * camera.zoom
	var margin := (window - span) * 0.5
	if margin.x < 0 or margin.y < 68.0 or not right_panel.has_area():
		return target
	var center := (Vector2(_room.position) + Vector2(_room.size) * 0.5) * TILE
	var top_left := margin + (center - target) * camera.zoom
	var left := left_panel.end.x + 8.0
	var right := right_panel.position.x - 8.0
	var top := minf(top_left.y, window.y - 176.0 - span.y)
	if right - left < span.x:
		# Clearing the shorter panel usually frees enough width. Leave
		# the opposite corner clear by sliding sideways when possible.
		var under := minf(left_panel.end.y, right_panel.end.y) + 6.0
		if window.x - 8.0 - left < span.x and right - 8.0 < span.x:
			under = maxf(left_panel.end.y, right_panel.end.y) + 6.0
		var dock := 130.0 if window.y < 760.0 else 146.0
		top = maxf(top, minf(under, window.y - dock - span.y))
	if top >= left_panel.end.y + 4:
		left = 8.0
	if top >= right_panel.end.y + 4:
		right = window.x - 8.0
	var spill := maxf(0, (span.x - (right - left)) * 0.5)
	var x := clampf(top_left.x, left - spill, right + spill - span.x)
	var offset := Vector2(clampf(x, 0.0, window.x - span.x), top) - top_left
	# Allow a full corner to clear the larger text settings while
	# keeping at least one tile of free space in front of the hero.
	var leash := camera.zoom * TILE * Vector2(2, 1)
	return target - offset.clamp(-leash, leash) / camera.zoom


func _rebuild() -> void:
	hover_marker.queue_redraw()
	var previous := _bounds
	_bounds = explored_bounds()
	if _overview and not previous.encloses(_bounds):
		_fit_overview(Motion.enabled())
	terrain.refresh()
	if _entering_level:
		# The last batch of a run can include steps from the old floor.
		skip_animation()
	actors.sync(_entering_level)
	_entering_level = false
	var hero := actors.hero_node()
	if hero:
		# Blindness hides the surroundings, never your own position.
		hero.z_index = 1 if state.map.blind else 0
	effects.sync_beams()
	_update_vision()
	_sync_engulf()


## Swallowed: NetHack draws the engulfer as a frame of special glyphs
## around the hero; show the creature itself closing around them.
func _sync_engulf() -> void:
	var hero := state.map.hero
	var engulfer := ""
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var c := state.map.cell(hero + Vector2i(dx, dy))
			var cmap := int(c.get("cmapIndex", -1)) if c.has("cmapIndex") and c.get("cmapIndex") != null else -1
			if (cmap >= 88 and cmap <= 95) or str(c.get("semanticKind", "")) == "engulfment":
				var id := TileResolver.shared().asset_for_semantic_name(c.get("semanticName", ""), "monster")
				if id != "":
					engulfer = id
				elif engulfer == "":
					engulfer = "?"
	var swallowed := engulfer != "" and hero.x >= 0
	engulf.visible = swallowed
	if swallowed:
		engulf.texture = TileResolver.shared().texture(engulfer) if engulfer != "?" else null
		engulf.position = Vector2(hero * TILE) + Vector2(TILE, TILE) * 0.5
		engulf.modulate = Color(1.0, 0.75, 0.75, 0.82)


func _update_vision() -> void:
	var count := MapModel.WIDTH * MapModel.HEIGHT
	var bytes := PackedByteArray()
	bytes.resize(count * 3)
	var vision := state.map.vision
	for i in count:
		var v := vision[i]
		var cell: Variant = state.map.cells[i]
		var explored := cell != null and (str(cell.get("char", " ")) != " " or str(cell.get("semanticKind", "")) not in ["", "unexplored", "nothing"])
		bytes[i * 3] = 255 if v & MapModel.VISION_SEEN else 0
		bytes[i * 3 + 1] = 255 if v & MapModel.VISION_LIT else 0
		bytes[i * 3 + 2] = 255 if explored or v & MapModel.VISION_SEEN else 0
	_vision_image.set_data(MapModel.WIDTH, MapModel.HEIGHT, false, Image.FORMAT_RGB8, bytes)
	_vision_texture.update(_vision_image)


func _draw_liquids() -> void:
	for pos in terrain.liquid_cells:
		var lava := terrain.kind_at(pos) == Terrain.Kind.LAVA
		liquids.draw_rect(Rect2(pos * TILE, Vector2(TILE, TILE)), Color(1.0 if lava else 0.0, 0, 0))


func _clamped_camera_target(target: Vector2) -> Vector2:
	var view := get_viewport_rect().size / camera.zoom
	var map_size := Vector2(MapModel.WIDTH, MapModel.HEIGHT) * TILE
	var result := target
	for axis in 2:
		if view[axis] >= map_size[axis]:
			result[axis] = map_size[axis] / 2.0
		else:
			result[axis] = clampf(target[axis], view[axis] / 2.0 - TILE, map_size[axis] - view[axis] / 2.0 + TILE)
	return result


# Only public branch names change the surrounding scenery. Never infer
# an approaching special room, the direction of a passage or a secret.
const BACKGROUNDS := {
	"Gnomish Mines": preload("res://assets/scenery/mines.png"),
	"Gehennom": preload("res://assets/scenery/underworld.png"),
	"Dungeons of Doom": preload("res://assets/scenery/vault.png"),
}


func _on_level_changed(_depth: int) -> void:
	_entering_level = true
	_fit_entry = true
	_anchor = Vector2.INF
	_framed_cell = Wayfinding.NONE
	_room = Rect2i()
	if backdrop_material:
		var branch := state.map.dungeon.trim_prefix("The ")
		backdrop_material.set_shader_parameter("cavern", BACKGROUNDS.get(branch, preload("res://assets/scenery/chasm.png")))
	if _panned or _overview:
		center_hero()
	# Snap once the new hero and the explored bounds have both arrived.
	_snap = true


## Live display settings: symbols overlay and high contrast.
func apply_settings() -> void:
	var settings := App.instance.settings if App.instance else null
	if settings == null:
		return
	if backdrop_material:
		backdrop_material.set_shader_parameter("still", settings.reduced_motion)
		backdrop_material.set_shader_parameter("high_contrast", settings.high_contrast)
	camera.position_smoothing_enabled = not settings.reduced_motion
	symbols.enabled = settings.ascii_overlay
	var fog_material := fog.material as ShaderMaterial
	fog_material.set_shader_parameter("memory_brightness", 0.72 if settings.high_contrast else 0.56)
	fog_material.set_shader_parameter("torch_radius", 5.5 if settings.high_contrast else 4.5)
	fog_material.set_shader_parameter("still", settings.reduced_motion)
	terrain.high_contrast = settings.high_contrast
	terrain.refresh()


func shake(strength := 1.0) -> void:
	if App.instance and (not App.instance.settings.screen_shake or App.instance.settings.reduced_motion):
		return
	_shake = maxf(_shake, strength)


## Pick a scale for the first room on a floor. Keep it for exploration
## so opening a door or passing between rooms never changes tile size.
## At least 1.5x even for sprawling floors. Overview fits the entire map.
func _entry_zoom() -> int:
	if not _room.has_area() or not right_panel.has_area():
		return NORMAL_ZOOM
	var window := get_viewport_rect().size
	var scale := App.instance.settings.ui_scale if App.instance else 1.0
	var space := right_panel.position.x - left_panel.end.x - 16
	var bottom := 130 if window.y < 760 else 146
	for index in range(NORMAL_ZOOM, 2, -1):
		var unit := TILE * float(ZOOMS[index]) / scale
		var room := Vector2(_room.size + Vector2i(2, 2)) * unit
		var top := 118.0 if room.x <= space else maxf(left_panel.end.y, right_panel.end.y) + 6
		if room.x <= window.x - 16 and room.y + top + bottom <= window.y + unit * 0.25:
			return index
	return 2


func set_zoom_index(index: int) -> void:
	_auto_zoom = index == -1
	_zoom_index = _entry_zoom() if _auto_zoom else clampi(index, 0, ZOOMS.size() - 1)
	if _overview:
		center_hero()
	else:
		_apply_zoom(true)


func zoom_in() -> void:
	if _overview:
		center_hero()
		return
	set_zoom_index(_zoom_index + 1)


func zoom_out() -> void:
	if not _overview:
		set_zoom_index(maxi(0, _zoom_index - 1))


## The interface-size slider enlarges controls without magnifying the
## map underneath them. The wheel and zoom buttons control tile size.
func _normal_zoom() -> float:
	var scale := App.instance.settings.ui_scale if App.instance else 1.0
	return float(ZOOMS[_zoom_index]) / scale


func _refit() -> void:
	_fit_entry = true
	if _overview:
		_fit_overview(false)
	else:
		_apply_zoom(false)


func toggle_overview() -> void:
	if _overview or _panned:
		center_hero()
		return
	_overview = true
	beacon.visible = true
	_fit_overview(Motion.enabled())
	view_changed.emit()


## Selecting a landmark after a drag should bring its marker back into view.
func refit_overview() -> void:
	if _overview and _panned:
		_panned = false
		_fit_overview(Motion.enabled())


func _fit_overview(animated: bool) -> void:
	# Leave enough room above and below for both corners of the HUD.
	var bounds := explored_bounds().grow(1)
	var window := get_viewport_rect().size
	var top := 153 if window.y < 800 else 214
	var bottom := 178
	var view := window - Vector2(48, top + bottom)
	var fit := minf(view.x / (bounds.size.x * TILE), view.y / (bounds.size.y * TILE))
	fit = minf(fit, _normal_zoom())
	var center := (Vector2(bounds.position) + Vector2(bounds.size) / 2.0) * TILE + Vector2(0, (bottom - top) * 0.5 / fit)
	_stop_camera_tween()
	if not animated:
		camera.zoom = Vector2(fit, fit)
		camera.position = center
		camera.reset_smoothing()
		return
	_camera_tween = create_tween().set_parallel()
	_camera_tween.tween_property(camera, "zoom", Vector2(fit, fit), 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_camera_tween.tween_property(camera, "position", center, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func is_panned() -> bool:
	return _panned


func away_from_hero() -> bool:
	return _panned or _overview


## A drag moves only the camera. Clamp to the known area plus a margin so
## even a room against the edge can be pulled out from under the HUD.
func pan_to(target: Vector2) -> void:
	_stop_camera_tween()
	if not _panned:
		_panned = true
		beacon.visible = true
		view_changed.emit()
	var margin := get_viewport_rect().size * 0.25 / camera.zoom
	var bounds := Rect2(_bounds)
	camera.position = target.clamp(bounds.position * TILE - margin, bounds.end * TILE + margin)
	camera.reset_smoothing()


func center_hero() -> void:
	_overview = false
	_panned = false
	beacon.visible = false
	_apply_zoom(true)
	# Position smoothing trails a long pan. Finish it with the zoom
	# transition so the next click has a stable target.
	if _camera_tween and _camera_tween.is_valid():
		_camera_tween.tween_callback(camera.reset_smoothing)
	else:
		_snap = true
	view_changed.emit()


func _stop_camera_tween() -> void:
	if _camera_tween and _camera_tween.is_valid():
		_camera_tween.kill()


## The explored part of the level, in cells (the hero's cell at least).
func explored_bounds() -> Rect2i:
	var bounds := Rect2i(state.map.hero, Vector2i.ONE)
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			if state.map.is_explored(Vector2i(x, y)):
				bounds = bounds.expand(Vector2i(x, y)).expand(Vector2i(x + 1, y + 1))
	return bounds


func _draw_beacon() -> void:
	var scale := 1.0 / maxf(camera.zoom.x, 0.05)
	var t := fmod(Time.get_ticks_msec() / 1000.0, 1.4) / 1.4 if Motion.enabled() else 0.28
	var radius := maxf(15.0, 11.0 * scale) + 18.0 * t * scale
	beacon.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(1.0, 0.85, 0.4, 1.0 - t), 3.0 * scale)
	if camera.zoom.x < 0.65:
		beacon.draw_circle(Vector2.ZERO, 3.0 * scale, UiTheme.GOLD)


func is_overview() -> bool:
	return _overview


func _apply_zoom(animated: bool) -> void:
	_stop_camera_tween()
	var z := _normal_zoom()
	if animated and Motion.enabled():
		_camera_tween = create_tween()
		_camera_tween.tween_property(camera, "zoom", Vector2(z, z), 0.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		camera.zoom = Vector2(z, z)


func cell_at_screen(screen_position: Vector2) -> Vector2i:
	var world := get_canvas_transform().affine_inverse() * screen_position
	return Vector2i(floori(world.x / TILE), floori(world.y / TILE))


func screen_of_cell(cell: Vector2i) -> Vector2:
	return get_canvas_transform() * (Vector2(cell * TILE) + Vector2(TILE, TILE) * 0.5)


func set_hovered(cell: Vector2i, walk := false, running := false) -> void:
	if cell == _hovered and _walk_preview == walk and _run_preview == running:
		return
	_hovered = cell
	_walk_preview = walk
	_run_preview = running
	cell_hovered.emit(cell)
	hover_marker.queue_redraw()
	if compass.visible:
		compass.queue_redraw()


var _blocked_aim := false


func preview_direction(cell: Vector2i, enabled: bool, valid := true) -> void:
	_blocked_aim = enabled and not valid
	compass.visible = enabled or state.request.get("kind") == "direction"
	set_hovered(cell)
	compass.queue_redraw()


var _landmark := Wayfinding.NONE
var _landmark_goal := Wayfinding.NONE


func mark_landmark(cell: Vector2i, destination: Vector2i) -> void:
	_landmark = cell
	_landmark_goal = destination
	hover_marker.queue_redraw()


## Frame the feature itself. The walk to a closed door ends one square short.
func _draw_landmark() -> void:
	var center := ActorLayer.cell_center(_landmark)
	var unit := maxf(1.0, 1.0 / camera.zoom.x)
	var size := maxf(TILE * 0.5, 10.0 * unit)
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var point := center + corner * size
		var edge := PackedVector2Array([point - Vector2(corner.x, 0) * size * 0.64, point,
				point - Vector2(0, corner.y) * size * 0.64])
		hover_marker.draw_polyline(edge, UiTheme.WELL, 4.0 * unit)
		hover_marker.draw_polyline(edge, UiTheme.TEAL, 2.0 * unit)


var _route_target := Wayfinding.NONE
var _preview_walls := false


func preview_route(destination: Vector2i, walls := false) -> void:
	_route_target = destination
	_preview_walls = walls
	hover_marker.queue_redraw()


func show_search_area(enabled: bool) -> void:
	_search_hover = enabled
	hover_marker.queue_redraw()


func pulse_search() -> void:
	if _search_tween and _search_tween.is_valid():
		_search_tween.kill()
	_search_tween = create_tween()
	if Motion.enabled():
		_search_tween.tween_method(_set_pulse, 1.0, 0.0, 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		_set_pulse(0.8)
		_search_tween.tween_interval(0.35)
		_search_tween.tween_callback(_set_pulse.bind(0.0))


func _set_pulse(value: float) -> void:
	_search_pulse = value
	hover_marker.queue_redraw()


func _draw_search_area(origin: Vector2i, preview := false) -> void:
	# Mark all eight cells equally, even bare rock and unexplored squares.
	# The hero's reach is public. The contents of those squares aren't.
	for step: Vector2i in GameState.DIRECTION_ORDER:
		var pos := origin + step
		if pos.x <= 0 or not MapModel.in_bounds(pos):
			continue
		var box := Rect2(pos * TILE, Vector2.ONE * TILE).grow(-1.0)
		var dark: bool = not state.map.is_explored(pos) or Terrain.classify(state.map.cell(pos)).kind == Terrain.Kind.STONE
		var dead_end := origin == state.map.hero and state.wayfinding.at_passage_end()
		if preview and not (dead_end and dark):
			if state.map.is_explored(pos) and Terrain.classify(state.map.cell(pos)).kind == Terrain.Kind.WALL:
				hover_marker.draw_rect(box, Color(UiTheme.GOLD, 0.13))
				hover_marker.draw_rect(box, Color(UiTheme.GOLD, 0.65), false, 0.9)
			continue
		# Show coverage in dark dead ends only while the search squares
		# are drawn. A floating marker in the dark would imply a wall.
		var tally := int(state.wayfinding.searched.get(pos, 0))
		if tally and dark:
			StairsBadges.draw_search_marks(hover_marker, ActorLayer.cell_center(pos), tally, not _overview)
		var strength := maxf(_search_pulse, 0.7 if _search_hover else 0.48)
		hover_marker.draw_rect(box, Color(UiTheme.GOLD, 0.19 * strength))
		hover_marker.draw_rect(box, Color(UiTheme.GOLD, 0.96 * strength), false, 0.9)
		if Motion.enabled() and _search_pulse > 0.0:
			hover_marker.draw_rect(box.grow(-10.0 * _search_pulse), Color(UiTheme.INK, _search_pulse), false, 0.7)


func _draw_walk(intent: Dictionary) -> void:
	var destination: Vector2i = intent.get("destination", _hovered)
	var path := state.wayfinding.path_to(destination)
	var previous := ActorLayer.cell_center(state.map.hero)
	for pos in path:
		var center := ActorLayer.cell_center(pos)
		# Weapons and helms can extend right to the tile boundary.
		# Start the trail on the far side of the hero's outline.
		var dot := previous.lerp(center, 0.66 if pos == path[0] else 0.5)
		hover_marker.draw_circle(dot, 2.4, Color("061216bb"))
		hover_marker.draw_circle(dot, 1.48, UiTheme.TEAL)
		if pos != destination:
			hover_marker.draw_circle(center, 2.7, Color("061216c8"))
			hover_marker.draw_circle(center, 1.8, UiTheme.TEAL)
		elif destination != _hovered:
			if state.wayfinding.passages.has(destination):
				var frame := Rect2(center - Vector2(15, 15), Vector2(30, 30))
				hover_marker.draw_rect(frame, Color("061216bb"), false, 2.4)
				hover_marker.draw_rect(frame, UiTheme.TEAL, false, 1.25)
			else:
				hover_marker.draw_arc(center, 8, 0, TAU, 24, UiTheme.TEAL, 1.4, true)
		previous = center


func _draw_search_marks() -> void:
	for pos: Vector2i in state.wayfinding.searched:
		if not state.map.is_explored(pos) or Terrain.classify(state.map.cell(pos)).kind != Terrain.Kind.WALL:
			continue
		# An amber chalk mark means "tried here", never "nothing here".
		var delta := (pos - state.map.hero).abs()
		var nearby := maxi(delta.x, delta.y) == 1
		if _preview_walls and _route_target != Wayfinding.NONE:
			var there := (pos - _route_target).abs()
			nearby = nearby or maxi(there.x, there.y) == 1
		StairsBadges.draw_search_marks(hover_marker, ActorLayer.cell_center(pos), int(state.wayfinding.searched[pos]), nearby and not _overview)


func _draw_hover() -> void:
	var can_walk: bool = not compass.visible and not reticle.visible and state.request.get("kind") == "command" and not state.map.blind
	var intent := {}
	if can_walk and _walk_preview and state.map.can_point_at(_hovered):
		intent = CellActions.click_intent(state, _hovered)
		if intent.id in ["travel", "approach"] or (intent.id == "step" and intent.has("destination")):
			_draw_walk(intent)
	var searching: bool = _search_hover or _search_pulse > 0 or intent.get("id") == "search"
	if can_walk and (state.wayfinding.can_suggest_search() or searching):
		_draw_search_marks()
	if can_walk and searching:
		_draw_search_area(state.map.hero)
	elif can_walk and state.wayfinding.can_suggest_search() and _route_target == Wayfinding.NONE and intent.is_empty():
		# Keep the same wall outlines when a previewed walk ends. The
		# pointer can stay over the dock without another motion event.
		_draw_search_area(state.map.hero, true)
	if (can_walk or reticle.visible) and _route_target != Wayfinding.NONE:
		if _preview_walls and state.wayfinding.stalled:
			_draw_search_area(_route_target, true)
		_draw_walk({"destination": _route_target})
	if can_walk and _overview and _landmark != Wayfinding.NONE:
		if _route_target == Wayfinding.NONE and intent.is_empty() and _landmark_goal != Wayfinding.NONE:
			_draw_walk({"destination": _landmark_goal})
		_draw_landmark()
	# Keep the cursor visible while crossing gaps in the explored map.
	var browsing := _overview and GamepadRouter.active and MapModel.in_bounds(_hovered)
	if not browsing and not state.map.can_point_at(_hovered):
		return
	var rect := Rect2(_hovered * TILE, Vector2(TILE, TILE))
	var color := UiTheme.TEAL if reticle.visible or intent.get("id") == "travel" else UiTheme.GOLD
	if intent.get("enemy", false):
		color = UiTheme.BAD
	elif intent.get("id") in ["attack", "target"]:
		color = UiTheme.BAD
		if intent.get("clear", false):
			_draw_ray(hover_marker, state.map.hero, _hovered, UiTheme.GOLD)
		else:
			_draw_shot_hint(intent)
	if compass.visible:
		var step := InputRouter.aim_step(_hovered - state.map.hero)
		var dir := "." if step == Vector2i.ZERO else state.direction_key(step)
		color = UiTheme.TEAL if state.offers_direction(str(state.request.get("query", "")), dir) else UiTheme.BAD
		if not InputRouter.in_line(_hovered - state.map.hero):
			color = UiTheme.BAD
	if _blocked_aim:
		color = UiTheme.BAD
		if CellActions._hostile(state, _hovered):
			_draw_shot_hint(CellActions.shot_obstacle(state, _hovered))
	hover_marker.draw_rect(rect.grow(-1), Color(color, 0.12))
	hover_marker.draw_rect(rect.grow(-1), Color(color, 0.70), false, 1.0)
	for corner in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var at: Vector2 = rect.position + corner * rect.size
		var d: Vector2 = Vector2.ONE - corner * 2
		hover_marker.draw_polyline(PackedVector2Array([at + Vector2(6 * d.x, 0), at, at + Vector2(0, 6 * d.y)]), color, 1.5)
	if can_walk and _run_preview and _hovered != state.map.hero:
		# The click picks a direction, not a destination.
		var heading := InputRouter.aim_step(_hovered - state.map.hero)
		var step := Vector2(heading)
		var forward := step.normalized()
		var side := forward.orthogonal() * 4.5
		var edge := ActorLayer.cell_center(state.map.hero) + step * TILE * 0.5
		# The small chevrons describe the mapped stretch. Fade before
		# the edge and leave the last square free for its footprint.
		var known := state.wayfinding.run_corridor(heading)
		for i in range(1, known.size() - 1):
			var center := ActorLayer.cell_center(known[i])
			var base := center - forward * 1.5
			var points := PackedVector2Array([base + side * 0.65, center + forward * 1.5, base - side * 0.65])
			var strength := minf(0.95, (known.size() - 1 - i) * 0.29)
			hover_marker.draw_polyline(points, Color(Color("081115"), strength), 3.2, true)
			hover_marker.draw_polyline(points, Color(UiTheme.GOLD, strength), 1.6, true)
		for gap: float in [4.0, 9.0]:
			var tip := edge + gap * forward
			var base := tip - forward * 3.8
			var points := PackedVector2Array([base + side, tip, base - side])
			hover_marker.draw_polyline(points, Color("081115"), 4.0, true)
			hover_marker.draw_polyline(points, UiTheme.GOLD, 2.0, true)
	if intent.get("id") == "push":
		StairsBadges.draw_push(hover_marker, rect.get_center(), Vector2(_hovered - state.map.hero), TILE)


func _draw_shot_hint(intent: Dictionary) -> void:
	var cell: Vector2i = intent.get("blocker", intent.get("position", Wayfinding.NONE))
	if cell == Wayfinding.NONE:
		return
	var offset := Vector2.ONE * TILE * 0.5
	StairsBadges.draw_shot(hover_marker, Vector2(state.map.hero * TILE) + offset, Vector2(_hovered * TILE) + offset,
			Vector2(cell * TILE) + offset, TILE, intent.has("blocker"))


## Animated brackets around NetHack's cursor while it asks for a position.
func _draw_reticle() -> void:
	var cell := state.cursor
	if not MapModel.in_bounds(cell):
		return
	var rect := Rect2(cell * TILE, Vector2(TILE, TILE)).grow(3)
	var color := Color(UiTheme.GOLD, 0.95)
	var arm := 9.0
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		var sx := 1.0 if corner.x == rect.position.x else -1.0
		var sy := 1.0 if corner.y == rect.position.y else -1.0
		reticle.draw_line(corner, corner + Vector2(arm * sx, 0), color, 2.0)
		reticle.draw_line(corner, corner + Vector2(0, arm * sy), color, 2.0)
	reticle.draw_rect(rect.grow(-3), Color(UiTheme.GOLD, 0.12))


# --- NetHack's animation beats ------------------------------------------------------
# NetHack draws a thrown object's flight, a beam's path, an explosion or a
# multi-step walk as glyphs separated by delay_output beats, then restores
# the map. The whole sequence arrives in one frame; GameState records the
# beats and this replays them. The final state is already on screen, so a
# key press simply cuts the replay short.

const BEAT := 0.045


func skip_animation() -> void:
	_anim_serial += 1
	_clear_anim_nodes()
	_release_landings()
	actors.finish_path()


func _clear_anim_nodes() -> void:
	for node in _anim_nodes:
		if is_instance_valid(node):
			node.queue_free()
	_anim_nodes.clear()


func _play_animation(frames: Array) -> void:
	# Reduced motion: no replay; the settled map already shows the outcome.
	if not Motion.enabled():
		return
	_anim_serial += 1
	var serial := _anim_serial
	_clear_anim_nodes()
	_release_landings()
	# The hero's path through the beats (travel, running).
	var path: Array[Vector2i] = []
	for frame in frames:
		var at: Vector2i = frame.hero
		if at.x >= 0 and (path.is_empty() or path[-1] != at):
			path.append(at)
	if path.size() > 1:
		# A long journey can end in combat. Keep the hero in sync with
		# the minimap and damage indicators by bounding the total replay.
		actors.walk_path("hero", path, minf(BEAT * 1.6, 0.42 / (path.size() - 1)))
	var headings := _prepare_flight(frames)
	# Cells that show something transient: different from the settled map.
	var shown := {}
	var any_transient := false
	for frame in frames:
		for index in frame.cells:
			var event: Dictionary = frame.cells[index]
			var settled: Variant = state.map.cells[index]
			var same := settled != null and int(settled.get("glyph", -1)) == int(event.get("glyph", -2))
			# Restoring sight can repaint the entire floor between beats.
			# Only an object in flight or an effect belongs above the map.
			var missile: bool = headings.has(index) and int(event.get("glyph", -1)) == headings[index].glyph
			if same or not (missile or EffectLayer.is_flash(_beat_cmap(event))):
				shown.erase(index)
			else:
				shown[index] = event
				any_transient = true
		if not any_transient:
			continue
		_draw_beat(shown, headings)
		await get_tree().create_timer(BEAT * (2.0 if _is_explosion(shown) else 1.0)).timeout
		if serial != _anim_serial:
			return
	_clear_anim_nodes()
	_release_landings()


static func _is_flying_object(event: Dictionary) -> bool:
	return event.get("semanticKind") in ["object", "corpse", "statue"] and str(event.get("actorId", "")) == ""


static func _beat_cmap(event: Dictionary) -> int:
	return int(event.cmapIndex) if event.get("cmapIndex") != null else -1


## A thrown or fired object is already in its landing cell on the settled
## map: keep it out of sight there until the replayed flight arrives.
## Read the direction from consecutive glyphs so a missile fired at the
## hero also points the right way, without inferring an unseen shooter.
func _prepare_flight(frames: Array) -> Dictionary:
	var last := {}
	var headings := {}
	var previous := {}
	for frame in frames:
		var current := {}
		for index in frame.cells:
			var event: Dictionary = frame.cells[index]
			if not _is_flying_object(event):
				continue
			var glyph := int(event.get("glyph", -1))
			var cell := Vector2i(index % MapModel.WIDTH, index / MapModel.WIDTH)
			current[glyph] = cell
			# A pet walking over a chest can uncover it many times during
			# rest. Require motion between beats before painting an object
			# over an actor or hiding a possible landing on the floor.
			var from: Vector2i = previous.get(glyph, cell)
			var step := cell - from
			if step.length_squared() in [1, 2]:
				var flight := {"direction": Vector2(step), "glyph": glyph}
				headings[MapModel.index_of(from)] = flight
				headings[index] = flight
				last[glyph] = cell
		previous = current
	for glyph in last:
		var at: Vector2i = last[glyph]
		for dy in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var cell: Vector2i = at + Vector2i(dx, dy)
				if int(state.map.cell(cell).get("glyph", -2)) == glyph:
					terrain.held_back[cell] = true
	if not terrain.held_back.is_empty():
		terrain.refresh()
		landings_changed.emit()
	return headings


## Pixel artists drew most tips toward the upper right. Bolts, darts
## and a few other weapons use different orientations in the tile set.
static func _flight_angle(id: String, heading: Vector2) -> float:
	if heading != Vector2.ZERO:
		if id == "crossbow-bolt":
			return heading.angle() - PI
		if id in ["dart", "silver-arrow", "stiletto", "ya"]:
			return heading.angle() - 3.0 * PI / 4.0
		if id.ends_with("arrow") or id.ends_with("dagger") or id.ends_with("spear") \
				or id in ["aklys", "athame", "javelin", "knife"]:
			return heading.angle() + PI / 4.0
	return 0.0


func _release_landings() -> void:
	if not terrain.held_back.is_empty():
		terrain.held_back.clear()
		terrain.refresh()
		landings_changed.emit()


func _is_explosion(shown: Dictionary) -> bool:
	for index in shown:
		var cmap: Variant = shown[index].get("cmapIndex")
		if cmap != null and int(cmap) >= 96:
			return true
	return false


func _draw_beat(shown: Dictionary, headings: Dictionary) -> void:
	_clear_anim_nodes()
	var resolver := TileResolver.shared()
	for index in shown:
		var event: Dictionary = shown[index]
		var cell := Vector2i(index % MapModel.WIDTH, index / MapModel.WIDTH)
		var center := Vector2(cell * TILE) + Vector2(TILE, TILE) * 0.5
		var cmap := _beat_cmap(event)
		var color := EffectLayer.nethack_color(int(event.get("color", 7)))
		if EffectLayer.is_flash(cmap):
			var dir := Vector2.ZERO
			match cmap:
				74: dir = Vector2(0, 1)
				75: dir = Vector2(1, 0)
				76: dir = Vector2(1, 1)
				77: dir = Vector2(1, -1)
			if dir != Vector2.ZERO:
				var streak := Line2D.new()
				streak.width = 7.0
				streak.default_color = color.lightened(0.35)
				streak.points = PackedVector2Array([center - dir * TILE * 0.55, center + dir * TILE * 0.55])
				var add := CanvasItemMaterial.new()
				add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
				streak.material = add
				floaters.add_child(streak)
				_anim_nodes.append(streak)
			var glow := Sprite2D.new()
			glow.texture = effects._glow_texture
			glow.position = center
			var size := 1.6 if cmap >= 96 else 1.0
			glow.scale = Vector2.ONE * size
			glow.modulate = Color(color.lightened(0.2), 0.9)
			var add_glow := CanvasItemMaterial.new()
			add_glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			glow.material = add_glow
			floaters.add_child(glow)
			_anim_nodes.append(glow)
			continue
		# A flying object uses its own art.
		var id := resolver.asset_for_cell(event, state.character)
		var tex := resolver.texture(id)
		if tex == null:
			continue
		var sprite := Sprite2D.new()
		sprite.texture = tex
		sprite.position = center
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var heading: Vector2 = headings[index].direction
		sprite.rotation = _flight_angle(id, heading)
		floaters.add_child(sprite)
		_anim_nodes.append(sprite)
		var trail := Sprite2D.new()
		trail.texture = effects._glow_texture
		trail.position = center - heading.normalized() * 6.0
		trail.scale = Vector2(0.6, 0.6)
		trail.modulate = Color(1, 0.95, 0.8, 0.35)
		var add_trail := CanvasItemMaterial.new()
		add_trail.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		trail.material = add_trail
		floaters.add_child(trail)
		_anim_nodes.append(trail)


## Direction prompts: a chevron in each of the 8 directions around the hero
## (or only those NetHack lists),
## brighter where something is (a creature, a door), plus the hover cell.
func _draw_ray(canvas: Node2D, origin: Vector2i, end: Vector2i, color: Color) -> void:
	StairsBadges.draw_ray(canvas, ActorLayer.cell_center(origin), ActorLayer.cell_center(end), TILE, color)


func _draw_compass() -> void:
	var hero := state.map.hero
	if hero.x < 0:
		return
	var center := Vector2(hero * TILE) + Vector2(TILE, TILE) * 0.5
	var query := str(state.request.get("query", ""))
	var delta := _hovered - hero
	var pointing := MapModel.in_bounds(_hovered)
	var aim := InputRouter.aim_step(delta) if not _blocked_aim and pointing else Vector2i.ZERO
	if aim != Vector2i.ZERO and state.offers_direction(query, state.direction_key(aim)):
		# The visible line shows the actual snapped direction. It says
		# nothing about range, unseen squares or whether the attack will hit.
		var distance := maxi(absi(delta.x), absi(delta.y))
		var last := hero
		var color := UiTheme.TEAL
		for i in range(1, distance + 1):
			var tile := hero + aim * i
			if not state.map.is_explored(tile):
				break
			last = tile
			if CellActions.is_friendly(state.map.cell(tile)):
				color = UiTheme.WARN
			var rect := Rect2(tile * TILE, Vector2(TILE, TILE)).grow(-1)
			compass.draw_rect(rect, Color(color, 0.15))
			compass.draw_rect(rect, Color(color, 0.85 if i == distance else 0.44), false, 1.0)
		if last != hero:
			_draw_ray(compass, hero, last, color)
	for dir in GameState.DIRECTION_ORDER:
		# Only the directions NetHack offers, when it lists them ([>]).
		if not state.offers_direction(query, state.direction_key(dir)):
			continue
		var cell: Vector2i = hero + dir
		var c := state.map.cell(cell)
		var interesting: bool = state.map.is_explored(cell) and (str(c.get("actorId", "")) != "" or Terrain.classify(c).kind in [Terrain.Kind.DOOR_CLOSED, Terrain.Kind.DOOR_OPEN])
		# Leave enough room for a marker in the adjacent square.
		var tip := center + Vector2(dir) * TILE * 0.38
		var normal := Vector2(dir).normalized()
		var side := Vector2(-normal.y, normal.x) * 3.5
		var active: bool = dir == aim
		# Ivory tips stay visible on the gold stairs and hero ring.
		var color := UiTheme.TEAL if active else Color(UiTheme.INK, 0.46 if pointing else 1.0)
		var arrow := PackedVector2Array([tip - side, tip + normal * 2.5, tip + side])
		compass.draw_polyline(arrow, Color("09131a98" if pointing and not active else "071016"), 4.2, true)
		compass.draw_polyline(arrow, color, 1.8, true)
		# In prepared aim, a gold outline on every nearby creature
		# looks like a selection, including friendly pets.
		if interesting and not pointing and state.request.get("kind") == "direction":
			compass.draw_rect(Rect2(cell * TILE, Vector2(TILE, TILE)).grow(-1), Color(UiTheme.GOLD, 0.6), false, 1.5)
