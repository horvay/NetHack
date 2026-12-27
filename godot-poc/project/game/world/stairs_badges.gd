class_name StairsBadges
extends Node2D
## Share markers between both maps. An item or creature can hide a whole
## staircase, or a trap the hero has already found.

const TILE := 32
const AT_FOOT := Vector2(8, 25)
const DOWN := Color("70f0e1")
var terrain: TerrainLayer
## The direction selector owns the corners of the hero's tile while
## aiming. Keep every adjacent item, stair and hazard visible.
var aiming := false
var state: GameState


func _ready() -> void:
	z_index = 4
	terrain.painted.connect(queue_redraw)
	# Dropping or picking up an item need not redraw the hero's glyph.
	state.pile_changed.connect(func(cell: Vector2i) -> void:
		if cell == state.map.hero:
			queue_redraw())


func _draw() -> void:
	for pos: Vector2i in terrain.unseen_marks:
		var tint := Color("c7d8f2c0") if not state.map.is_visible(pos) or state.map.blind else Color.WHITE
		draw_texture_rect(terrain.unseen_marks[pos], Rect2(Vector2(pos * TILE) + Vector2(4, 4), Vector2(24, 24)), false, tint)
	if not state.map.blind:
		if not aiming and terrain.underfoot_feature and not state.wayfinding.traps.has(state.map.hero):
			var foot := Vector2(state.map.hero * TILE) + Vector2(25, 25)
			draw_circle(foot, 7.0, Color("0a191a"))
			draw_arc(foot, 6.7, 0, TAU, 20, Color(UiTheme.TEAL, 0.85), 0.65, true)
			draw_texture_rect(terrain.underfoot_feature, Rect2(foot - Vector2(6, 6), Vector2(12, 12)), false)
		var pile := state.map.pile(state.map.hero)
		if not aiming and pile.size() > 1:
			TerrainLayer.draw_pile_badge(self, Vector2(state.map.hero * TILE) + AT_FOOT, pile.size())
		elif not aiming and pile.size() == 1:
			# The actor may hide the whole sprite. Keep a single object
			# visible at the hero's feet until it actually leaves the floor.
			var item := ItemText.icon(pile[0], state)
			if item:
				_draw_item_at_foot(state.map.hero, item, TerrainLayer.object_style(pile[0]) == "corpse")
		for pos: Vector2i in terrain.covered_items:
			var under := terrain.covered_items[pos]
			var id := terrain.resolver.asset_for_cell(under, state.character)
			var style := TerrainLayer.object_style(under)
			var art := terrain.resolver.object_texture(id, style)
			if art:
				_draw_item_at_foot(pos, art, style == "corpse")
		for pos: Vector2i in state.wayfinding.last_seen:
			draw_paw(self, ActorLayer.cell_center(pos), 9.0)
		for pos: Vector2i in state.wayfinding.traps:
			if aiming and pos == state.map.hero:
				continue
			# Keep the warning by a creature's feet, clear of its face.
			var occupied := str(state.map.cell(pos).get("actorId", "")) != ""
			var corner := Vector2(24.5, 25) if occupied else Vector2(7.5, 8)
			draw_hazard(self, Vector2(pos * TILE) + corner, 5.8 if occupied else 6.0, state.map.is_visible(pos))
		for pos: Vector2i in state.wayfinding.passages:
			# Mark the last visible tile. The empty space beyond it
			# stays empty, even if there is actually a turn or wall.
			var direction := state.wayfinding.passage_direction(pos)
			var cell := state.map.cell(pos)
			var item: bool = cell.get("semanticKind", "") in MapModel.FLOOR_ITEMS
			var occupied: bool = item or Terrain.classify(cell).kind in [Terrain.Kind.DOORWAY, Terrain.Kind.DOOR_OPEN]
			var center := ActorLayer.cell_center(pos)
			# An object often extends down to the floor. Use the top
			# corner opposite the pile count. Keep the archway clear.
			if item:
				center += Vector2(-9.0, -9.0)
			else:
				center += Vector2(-7.0, 6.0) if occupied else -direction * 1.5
			draw_passage(self, center, direction, 3.25 if occupied else 5.0, state.map.is_visible(pos))
	for pos: Vector2i in state.wayfinding.stairs:
		if aiming and pos == state.map.hero:
			continue
		var down: bool = state.wayfinding.stairs[pos] in Terrain.DESCENTS
		var color := DOWN if down else UiTheme.GOLD
		if not state.map.is_visible(pos):
			color = color.darkened(0.26)
		# Attach the marker to the step at the actor's feet. Above a
		# creature, an up arrow reads like a suggestion to walk north.
		var occupied := str(state.map.cell(pos).get("actorId", "")) != ""
		var radius := 6.3 if down else 5.6
		var corner := Vector2(TILE - 7, 7)
		if occupied:
			# Tuck the badge below the boot or hem. Keep it on this
			# square so it can't be mistaken for a nearby passage.
			radius = 4.9
			corner = Vector2(TILE - 5.5, TILE - 5.5)
		draw_arrow(self, Vector2(pos * TILE) + corner, down, radius, color)


func _draw_item_at_foot(pos: Vector2i, item: Texture2D, corpse: bool) -> void:
	var foot := Vector2(pos * TILE) + AT_FOOT
	draw_circle(foot, 7.0, Color("a19278") if corpse else Color("101619ee"))
	draw_arc(foot, 6.5, 0, TAU, 20, Color(UiTheme.GOLD, 0.8), 0.6, true)
	if corpse:
		draw_texture_rect(item, Rect2(foot - Vector2(7, 9), Vector2(14, 14)), false)
	else:
		draw_texture_rect(item, Rect2(foot - Vector2(6, 6), Vector2(12, 12)), false)


## An open ring around a print, distinct from a living creature.
static func draw_paw(canvas: CanvasItem, center: Vector2, r: float) -> void:
	var tint := Color("99d1b4")
	canvas.draw_circle(center, r + 0.6, Color("0a191a"))
	canvas.draw_arc(center, r, -0.32, 1.6 * PI, 24, Color(tint, 0.75), maxf(0.7, r * 0.095), true)
	canvas.draw_circle(center + Vector2(0, 0.28) * r, r * 0.35, tint, true, -1, true)
	for offset: Vector2 in [Vector2(-0.46, -0.2), Vector2(0, -0.46), Vector2(0.46, -0.2)]:
		canvas.draw_circle(center + offset * r, r * 0.18, tint, true, -1, true)


static func draw_hazard(canvas: CanvasItem, center: Vector2, r: float, lit: bool) -> void:
	var ink := Color("241317")
	var amber := Color("ff9054") if lit else Color("b97042")
	var tip := center + Vector2(0, -r)
	var triangle := PackedVector2Array([tip, center + Vector2(r, r * 0.74), center + Vector2(-r, r * 0.74), tip])
	canvas.draw_polyline(triangle, ink, r * 0.44, true)
	canvas.draw_colored_polygon(triangle, amber)
	canvas.draw_line(center + Vector2(0, -r * 0.43), center + Vector2(0, r * 0.16), ink, r * 0.24, true)
	canvas.draw_circle(center + Vector2(0, r * 0.42), r * 0.13, ink, true, -1, true)


## Dock actions and landmark buttons repeat the glyph from the map.
static func button_marker(button: Button, kind: String) -> void:
	button.icon = ImageTexture.create_from_image(Image.create_empty(24, 24, false, Image.FORMAT_RGBA8))
	button.draw.connect(func() -> void:
		var center := Vector2(24, button.size.y * 0.5)
		if kind == "passage":
			draw_passage(button, center, Vector2.RIGHT, 5.3, true)
		else:
			draw_arrow(button, center, kind == "down", 10, DOWN if kind == "down" else UiTheme.GOLD))


static func draw_arrow(canvas: CanvasItem, center: Vector2, down: bool, radius: float, color: Color) -> void:
	var v := Vector2.DOWN if down else Vector2.UP
	var size := radius * 0.56
	var tip := center + v * size
	var width := radius * 0.28
	canvas.draw_circle(center, radius + 0.6, Color("071015"))
	canvas.draw_arc(center, radius, 0, TAU, 24, Color(color, 0.82), radius * 0.105, true)
	canvas.draw_line(center - v * size, tip, color, width, true)
	canvas.draw_polyline(PackedVector2Array([center - Vector2.RIGHT * size, tip, center + Vector2.RIGHT * size]), color, width, true)


## A push shows the direction of the attempt. It says nothing about
## whether NetHack will allow the boulder to move.
static func draw_push(canvas: CanvasItem, center: Vector2, step: Vector2, unit: float) -> void:
	var axis := step.normalized() * (unit * 0.18)
	var mid := center + step * (unit * 0.52)
	var side := axis.orthogonal() * 0.8
	var tip := mid + axis
	var shaft := PackedVector2Array([mid - axis, tip])
	var head := PackedVector2Array([mid + side, tip, mid - side])
	for shadow in [true, false]:
		var width := unit * (0.15 if shadow else 0.075)
		var color := Color("081115") if shadow else UiTheme.GOLD
		canvas.draw_polyline(shaft, color, width, true)
		canvas.draw_polyline(head, color, width, true)


static func draw_passage(canvas: CanvasItem, center: Vector2, direction: Vector2, size: float, lit: bool) -> void:
	# A southbound trail must never read like the stairs down.
	var forward := direction.normalized()
	var side := forward.orthogonal()
	var color := Color("b2cdff") if lit else Color("8da0cd")
	var ink := Color("081128")
	for foot: float in [-1.0, 1.0]:
		var at := center + (forward * (0.26 + 0.72 * foot) + side * 0.69 * foot) * size
		var axis := (forward + side * foot * 0.16).normalized() * size
		var heel := at - axis * 0.79
		var toe := at + axis * 0.55
		canvas.draw_line(heel - axis * 0.2, toe + axis * 0.26, ink, size * 1.28, true)
		canvas.draw_circle(toe, size * 0.46, color, true, -1, true)
		canvas.draw_line(toe, at - axis * 0.13, color, size * 0.90, true)
		canvas.draw_line(heel + axis * 0.19, heel - axis * 0.18, color, size * 0.73, true)
		canvas.draw_circle(heel - axis * 0.17, size * 0.34, color, true, -1, true)


## Keep the same line on hover and while choosing an attack. The
## world uses tile coordinates and the menu uses scaled screen pixels.
static func draw_ray(canvas: CanvasItem, hero: Vector2, target: Vector2, tile_size: float, color: Color) -> void:
	var unit := hero.direction_to(target)
	var scale := tile_size / WorldView.TILE
	var start := hero + unit * 12.0 * scale
	var finish := target - unit * 10.0 * scale
	canvas.draw_line(start, finish, Color(0.02, 0.04, 0.06, 0.85), 3.0 * scale, true)
	canvas.draw_dashed_line(start, finish, color, 1.25 * scale, 4.0 * scale, true, true)
	var side := unit.orthogonal() * 3.0 * scale
	var base := finish - unit * 4.0 * scale
	canvas.draw_polyline(PackedVector2Array([base + side, finish, base - side]), color, 1.6 * scale, true)


## An alternate firing square or the first visible obstruction, drawn
## in map coordinates on hover and in screen coordinates on a menu.
static func draw_shot(canvas: CanvasItem, hero: Vector2, target: Vector2, mark: Vector2, unit: float, blocked: bool) -> void:
	var color := UiTheme.WARN if blocked else UiTheme.TEAL
	var ink := Color("071016ef")
	var start := hero if blocked else mark
	var end := mark if blocked else target
	var direction := start.direction_to(end)
	var ray_from := start + direction * unit * 0.37
	var ray_to := end - direction * unit * 0.41
	var stroke := maxf(unit * 0.048, 1.0)
	canvas.draw_line(ray_from, ray_to, ink, stroke * 2.2, true)
	canvas.draw_dashed_line(ray_from, ray_to, color, stroke, unit * 0.14, true, true)
	var frame := Rect2(mark - Vector2.ONE * unit * 0.45, Vector2.ONE * unit * 0.9)
	canvas.draw_rect(frame, ink, false, stroke * 2.2)
	canvas.draw_rect(frame, color, false, stroke)
	if blocked:
		var x := mark + Vector2(0.33, 0.33) * unit
		canvas.draw_circle(x, unit * 0.21, ink, true, -1, true)
		for axis in [Vector2.ONE, Vector2(1, -1)]:
			var offset: Vector2 = axis * unit * 0.094
			canvas.draw_line(x - offset, x + offset, color, stroke * 1.4, true)
	else:
		var arrow := hero.direction_to(mark)
		var tip := mark + arrow * unit * 0.16
		var base := tip - arrow * unit * 0.22
		var wing := arrow.orthogonal() * unit * 0.19
		var points := PackedVector2Array([base - wing, tip, base + wing])
		canvas.draw_polyline(points, ink, stroke * 3.3, true)
		canvas.draw_polyline(points, color, stroke * 1.8, true)


static func draw_search_marks(canvas: CanvasItem, center: Vector2, turns: int, nearby := false) -> void:
	# Reserve exact counts for nearby walls and previews. At a distance
	# distinguish repeated ten-turn searches with up to three strokes.
	var ink := Color("160f0b")
	var gold := UiTheme.GOLD.lightened(0.15)
	if nearby and turns > 1:
		var font := UiTheme.bold_font()
		var text := "×%d" % turns if turns < 100 else "99+"
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		var at := center + Vector2(-width * 0.5, 4)
		canvas.draw_rect(Rect2(center - Vector2(width * 0.5 + 2, 6.5), Vector2(width + 4, 14)), Color("140e0aeb"))
		canvas.draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 3, ink)
		canvas.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, gold)
		return
	var axis := Vector2(3.5, -6)
	var strokes := clampi(floori(turns / 10.0), 1, 3)
	for i in strokes:
		var mark := center + Vector2((i - (strokes - 1) * 0.5) * 4.8, 0)
		canvas.draw_line(mark - axis * 0.66, mark + axis * 0.66, ink, 3.9, true)
		canvas.draw_line(mark - axis * 0.5, mark + axis * 0.5, gold, 1.8, true)
