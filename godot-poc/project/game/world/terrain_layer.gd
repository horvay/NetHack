class_name TerrainLayer
extends Node2D
## Draws everything on the map that does not move: painted floors, corridors
## and walls, contact shadows, feature art (doors, stairs, altars...), traps
## and objects. Monsters and the hero are ActorLayer sprites; liquids are
## LiquidLayer; beams and explosions are EffectLayer.

const TILE := 32
const PILE_BADGE_COLOR := Color(0.95, 0.82, 0.5, 0.9)

var state: GameState
var resolver := TileResolver.shared()
var painter := TerrainPainter.shared()
## Per-cell Terrain kind, rebuilt on each redraw.
var kinds := PackedInt32Array()
## Terrain.classify result per cell, rebuilt on each redraw.
var infos: Array = []
var liquid_cells: Array[Vector2i] = []
var glow_cells: Array[Dictionary] = []
var unseen_marks: Dictionary[Vector2i, Texture2D] = {}
## A creature can completely cover an object. These are only items
## already drawn or remembered by the player.
var covered_items: Dictionary[Vector2i, Dictionary] = {}
## Furniture the hero is standing on. StairsBadges paints a small
## version at the other boot, clear of anything left on the floor.
var underfoot_feature: Texture2D
var high_contrast := false
## Cells whose object isn't drawn yet: a replayed throw lands there later.
var held_back: Dictionary = {}

signal painted


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func refresh() -> void:
	queue_redraw()


func kind_at(pos: Vector2i) -> int:
	if not MapModel.in_bounds(pos) or kinds.is_empty():
		return Terrain.Kind.NONE
	return kinds[MapModel.index_of(pos)]


func _classify_all() -> void:
	kinds.resize(MapModel.WIDTH * MapModel.HEIGHT)
	infos.resize(kinds.size())
	for i in kinds.size():
		var cell: Variant = state.map.cells[i]
		var info: Dictionary = Terrain.classify(cell) if cell != null and state.map.is_explored(Vector2i(i % MapModel.WIDTH, i / MapModel.WIDTH)) else {"kind": Terrain.Kind.NONE, "cmap": -1}
		infos[i] = info
		kinds[i] = info.kind


func _draw() -> void:
	if state == null:
		return
	_classify_all()
	liquid_cells.clear()
	glow_cells.clear()
	unseen_marks.clear()
	covered_items.clear()
	underfoot_feature = null
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			_draw_ground(Vector2i(x, y))
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			_draw_contents(Vector2i(x, y))
	if high_contrast:
		_draw_overlays()
	painted.emit()


## Accessibility (high contrast): bright wall edges, and outlines around
## creatures (red hostile, green tame). Symbols live in SymbolLayer.
func _draw_overlays() -> void:
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			var pos := Vector2i(x, y)
			var cell := state.map.cell(pos)
			if cell.is_empty():
				continue
			var rect := _rect(pos)
			var kind := kind_at(pos)
			if kind == Terrain.Kind.WALL:
				draw_rect(rect, Color(1, 1, 1, 0.14))
				draw_rect(rect.grow(-1), Color(1.0, 0.97, 0.85, 0.9), false, 2.0)
			elif kind == Terrain.Kind.DOOR_CLOSED or kind == Terrain.Kind.DOOR_OPEN:
				draw_rect(rect.grow(-2), Color(1.0, 0.8, 0.35, 0.9), false, 2.0)
			elif str(cell.get("actorId", "")) != "" and str(cell.get("actorId", "")) != "hero":
				draw_rect(rect.grow(-1), Color(1.0, 0.4, 0.3, 0.85) if not (int(cell.get("glyphFlags", 0)) & 0x10) else Color(0.4, 1.0, 0.5, 0.85), false, 2.0)


func _rect(pos: Vector2i) -> Rect2:
	return Rect2(pos * TILE, Vector2(TILE, TILE))


func _draw_ground(pos: Vector2i) -> void:
	var kind := kind_at(pos)
	var rect := _rect(pos)
	match kind:
		Terrain.Kind.NONE, Terrain.Kind.STONE:
			return
		Terrain.Kind.WALL:
			_draw_wall(pos, rect)
			return
		Terrain.Kind.CORRIDOR:
			draw_texture_rect(TerrainPainter.pick(painter.corridors, pos), rect, false)
			for dir: Vector2i in Wayfinding.CARDINAL:
				if kind_at(pos + dir) not in [Terrain.Kind.NONE, Terrain.Kind.STONE] or dir == state.wayfinding.passage_edges.get(pos, Vector2i.ZERO):
					continue
				draw_texture_rect(TerrainPainter.pick(painter.verges[dir], pos), rect, false)
				if dir == Vector2i.DOWN:
					draw_texture_rect(painter.foundation, Rect2(rect.position + Vector2.DOWN * TILE, rect.size), false)
		Terrain.Kind.WATER, Terrain.Kind.LAVA:
			liquid_cells.append(pos)
			return
		Terrain.Kind.AIR:
			return
		Terrain.Kind.ICE:
			draw_texture_rect(TerrainPainter.pick(painter.floors, pos), rect, false, Color(0.75, 0.95, 1.15))
		_:
			draw_texture_rect(TerrainPainter.pick(painter.floors, pos), rect, false)
	if kind == Terrain.Kind.DOORWAY:
		# Two jambs and a worn sill distinguish a passage from solid wall.
		var horizontal := kind_at(pos + Vector2i.LEFT) == Terrain.Kind.WALL or kind_at(pos + Vector2i.RIGHT) == Terrain.Kind.WALL
		var along := Vector2.RIGHT if horizontal else Vector2.DOWN
		var across := Vector2.DOWN if horizontal else Vector2.RIGHT
		for n in [0, 29]:
			var p: Vector2 = rect.position + along * n
			draw_rect(Rect2(p, along * 3 + across * TILE), Color("272634"))
			for t in [1, 26]:
				draw_rect(Rect2(p + across * t, along * 3 + across * 5), Color("c1965a"))
		for t in [5, 25]:
			draw_rect(Rect2(rect.position + across * t + along * 3, along * 26 + across), Color("977b56"))
	# Walls cast soft contact shadows onto the ground beside them.
	if kind_at(pos + Vector2i.UP) == Terrain.Kind.WALL:
		draw_texture_rect(painter.shadows["n"], rect, false)
	if kind_at(pos + Vector2i.LEFT) == Terrain.Kind.WALL:
		draw_texture_rect(painter.shadows["w"], rect, false)
	if kind_at(pos + Vector2i.RIGHT) == Terrain.Kind.WALL:
		draw_texture_rect(painter.shadows["e"], rect, false)


func _draw_wall(pos: Vector2i, rect: Rect2) -> void:
	var below := kind_at(pos + Vector2i.DOWN)
	var above := kind_at(pos + Vector2i.UP)
	var left := kind_at(pos + Vector2i.LEFT)
	var right := kind_at(pos + Vector2i.RIGHT)
	var corner := (above == Terrain.Kind.WALL or below == Terrain.Kind.WALL) and (left == Terrain.Kind.WALL or right == Terrain.Kind.WALL)
	if below in [Terrain.Kind.NONE, Terrain.Kind.STONE]:
		draw_texture_rect(painter.foundation, Rect2(rect.position + Vector2.DOWN * TILE, rect.size), false)
	if Terrain.is_walkable(below):
		draw_texture_rect(TerrainPainter.pick(painter.wall_faces, pos), rect, false)
		# Decorative recessed lamps on lit, visible masonry only. An even
		# cadence independent of what lies on the other side of the wall.
		if pos.x % 5 == 2 and state.map.is_visible(pos) and state.map.is_lit(pos + Vector2i.DOWN) and below == Terrain.Kind.FLOOR:
			draw_texture_rect(painter.post, rect, false)
			_wall_lamp(rect.get_center())
			glow_cells.append({"pos": pos, "kind": "wall"})
		return
	draw_texture_rect(TerrainPainter.pick(painter.wall_tops, pos), rect, false)
	if Terrain.is_walkable(above):
		draw_texture_rect(painter.rims["n"], rect, false)
	if Terrain.is_walkable(left):
		draw_texture_rect(painter.rims["w"], rect, false)
	if Terrain.is_walkable(right):
		draw_texture_rect(painter.rims["e"], rect, false)
	if corner:
		draw_texture_rect(painter.post, rect, false, Color("d6d7e4"))


func _wall_lamp(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-5, -7), Vector2(10, 17)), Color("1b1718"))
	draw_rect(Rect2(at + Vector2(-3, -8), Vector2(6, 19)), Color("1b1718"))
	draw_rect(Rect2(at + Vector2(-3, -6), Vector2(6, 12)), Color("a04e26"))
	draw_rect(Rect2(at + Vector2(-2, -5), Vector2(4, 10)), Color("ffb73e"))
	draw_rect(Rect2(at + Vector2(-1, -3), Vector2(2, 7)), Color("fff4b9"))
	for y in [-5, 3, 7]:
		draw_rect(Rect2(at + Vector2(-5, y), Vector2(10, 1)), Color("6d3b25"))
	draw_rect(Rect2(at + Vector2(-6, 6), Vector2(12, 1)), Color("e89341"))
	draw_rect(Rect2(at + Vector2(-5, 8), Vector2(10, 1)), Color("9d6435"))


func _draw_contents(pos: Vector2i) -> void:
	var cell := state.map.cell(pos)
	if cell.is_empty() or not state.map.is_explored(pos):
		return
	var rect := _rect(pos)
	var info: Dictionary = infos[MapModel.index_of(pos)]
	var cmap: int = info.cmap
	# Feature art: doors, stairs, altars, fountains...
	var feature := _feature_asset(pos, info)
	if cmap in [25, 26, 29, 30]:
		# Staircases are painted (TerrainPainter): up and down read apart.
		draw_texture_rect(painter.stairs_up if cmap in [25, 29] else painter.stairs_down, rect, false)
		glow_cells.append({"pos": pos, "kind": "descent" if cmap in Terrain.DESCENTS else "stairs"})
	elif feature != "":
		if pos == state.map.hero and not state.map.blind and cmap in [33, 34, 35, 36, 37]:
			underfoot_feature = resolver.texture(feature)
		else:
			draw_texture_rect(resolver.texture(feature), rect, false)
		if Terrain.STAIRS.has(cmap):
			glow_cells.append({"pos": pos, "kind": "descent" if cmap in Terrain.DESCENTS else "stairs"})
		elif cmap == 37 or cmap == 36:
			glow_cells.append({"pos": pos, "kind": "fountain"})
		elif cmap == 33:
			glow_cells.append({"pos": pos, "kind": "altar"})
	if info.kind == Terrain.Kind.LAVA:
		glow_cells.append({"pos": pos, "kind": "lava"})
	var has_cmap := cell.has("cmapIndex") and cell.get("cmapIndex") != null
	if has_cmap and cmap < 49:
		return  # pure terrain, already drawn
	if has_cmap and cmap >= 74:
		return  # beams, explosions: EffectLayer; swallow frame: engulf view
	if str(cell.get("actorId", "")) != "":
		# Someone stands here: what is under them, drawn just as it is when
		# nobody stands on it. A known trap first (its art is the square's
		# own when the square is empty)…
		if cmap >= 49 and cmap <= 73 and not has_cmap:
			var trap := {"char": str(cell.get("backgroundChar", "^")), "glyph": int(cell.get("backgroundGlyph", -1)), "cmapIndex": cmap,
				"semanticKind": "trap", "semanticName": cell.get("backgroundSemanticName", ""), "semanticKnown": true}
			var trap_art := resolver.asset_for_cell(trap, state.character)
			if trap_art != "":
				draw_texture_rect(resolver.texture(trap_art), rect.grow(-1), false)
		# …then the object under them.
		var under := object_under(cell)
		if str(cell.get("actorId", "")) == "hero":
			# NetHack redraws a square only when its glyph changes, and the
			# hero's doesn't after a drop, eating floor food or a corpse
			# rotting away; the bridge's pile snapshot for it is always
			# current.
			var here := state.map.pile(pos)
			# StairsBadges paints the item or stack count at the hero's
			# foot. A second full-sized sprite can look like a held weapon.
			if not state.map.blind:
				return
			under = pile_item_cell(here[0]) if not here.is_empty() else {}
		elif not state.map.blind and state.map.is_visible(pos) and not held_back.has(pos):
			if under.is_empty():
				under = state.map.covered_boxes.get(pos, {})
			if not under.is_empty():
				covered_items[pos] = under
			return
		if not under.is_empty() and not held_back.has(pos):
			_draw_object(under, pos, rect, feature)
		return
	if held_back.has(pos):
		return  # a thrown object still in flight in the replay
	_draw_object(cell, pos, rect, feature)


## An object on the floor: corpses on their side over a stain, statues on a
## plinth, the rest as they are; a badge when several things lie here.
func _draw_object(cell: Dictionary, pos: Vector2i, rect: Rect2, feature: String) -> void:
	var main := resolver.asset_for_cell(cell, state.character)
	if main == "" or main == feature:
		return
	var style := object_style(cell)
	var tex := resolver.object_texture(main, style)
	if tex == null:
		return
	if cell.get("semanticKind") == "invisible":
		# A remembered location uses the public question-mark sprite.
		# Keep that symbol readable above the fog, like the stair markers.
		unseen_marks[pos] = tex
		return
	var pile := state.map.pile(pos)
	var several := int(cell.get("glyphFlags", 0)) & 0x80 != 0 or pile.size() > 1
	if several:
		# Several things lie here: the ones under the top item peek out
		# behind it (or, when the hero hasn't seen them, its shadows).
		_draw_pile_backs(pile, tex, rect)
		rect = Rect2(rect.position + Vector2(-1, 3), rect.size * 0.9)
	match style:
		"corpse", "statue":
			draw_texture_rect(tex, rect, false)
		_:
			# Leave a gutter around loot so the figure standing next to it
			# reads first. Large obstacles still occupy their full square.
			var inset := 1 if main in ["boulder", "chest", "large-box", "ice-box"] else 4
			var item_rect := rect.grow(-inset)
			if cell.get("semanticKind") == "trap":
				# Leave the top left clear for the warning triangle.
				item_rect.position += Vector2(3, 3)
			draw_texture_rect(tex, Rect2(item_rect.position + Vector2.DOWN, item_rect.size), false, Color(0, 0, 0, 0.45))
			# An empty box on top does not mean the whole pile is empty.
			var mark := box_mark(cell) if not several and main in ["chest", "large-box", "ice-box"] else ""
			draw_texture_rect(tex, item_rect, false, Color("acb7bf") if mark == "empty" else Color.WHITE)
			if not mark.is_empty():
				_draw_box_mark(rect.position + Vector2(25, 25), mark)
	if several and pos != state.map.hero:
		# The skull, unknown-item mark and stairs use the top right.
		var below := style in ["corpse", "distant"] or feature != ""
		draw_pile_badge(self, Vector2(pos * TILE) + Vector2(TILE - 5.5, TILE - 5.5 if below else 5.5), pile.size())


## Use only NetHack's public description. A player-given name such
## as "empty" says nothing about the contents.
static func box_mark(cell: Dictionary) -> String:
	if ItemText.box_name(cell).is_empty():
		return ""
	var label := ItemText.box_description(cell)
	if " locked " in label:
		return "locked"
	if " empty " in label and " trapped " not in label:
		return "empty"
	return ""


func _draw_box_mark(at: Vector2, mark: String) -> void:
	draw_circle(at, 6.0, Color("0b151f"), true, -1, true)
	if mark == "locked":
		draw_arc(at + Vector2.UP, 2.0, PI, TAU, 12, UiTheme.GOLD, 1.5, true)
		draw_rect(Rect2(at - Vector2(3, 1), Vector2(6, 4)), UiTheme.GOLD)
		draw_circle(at + Vector2.DOWN, 0.85, UiTheme.WELL)
	else:
		draw_polyline(PackedVector2Array([at + Vector2(-3, 0), at + Vector2(-1, 2), at + Vector2(3, -2)]), UiTheme.TEAL, 1.8, true)


static func object_style(cell: Dictionary) -> String:
	var kind := str(cell.get("semanticKind", "")).to_lower()
	var flags := int(cell.get("glyphFlags", 0))
	if kind == "statue" or flags & 0x40:
		return "statue"
	if kind == "corpse" or flags & 0x02:
		return "corpse"
	if kind not in ["object", "item"]:
		return "plain"
	# Far away a book can be reported as simply "spellbook spellbook".
	# Use only this public distinction, never the glyph's underlying type.
	if cell.get("semanticKnown") == false and not cell.has("objectId"):
		var noun := str(TileResolver.CLASS_NAMES.get(cell.get("char", ""), ""))
		var appearance := str(cell.get("semanticAppearance", ""))
		if noun != "" and appearance in [noun, noun + " " + noun]:
			return "distant"
	# Pack entries and covered objects give only the species in semanticName.
	# Ignore player nicknames, including a ration named "corpse".
	var label := str(cell.get("text", cell.get("displayName", ""))).to_lower()
	label = label.get_slice(" named ", 0).get_slice(" called ", 0)
	if "statue of " in label or "statues of " in label:
		return "statue"
	if " corpse" in label or label.begins_with("corpse"):
		return "corpse"
	return "plain"


## A ground-pile item as a map cell, for the resolver.
static func pile_item_cell(item: Dictionary) -> Dictionary:
	var ch := str(item.get("objectClass", ""))
	if ch == "" and int(item.get("glyphChar", 0)) > 32:
		ch = char(int(item.get("glyphChar", 0)))
	var object := {
		"char": ch if ch != "" else " ",
		"semanticKind": item.get("semanticKind", "object"),
		"semanticName": item.get("semanticName", ""),
		"semanticKnown": item.get("semanticKnown", true),
		"semanticAppearance": item.get("semanticAppearance", ""),
		"displayName": item.get("displayName", ""),
		"glyphFlags": 0,
	}
	if item.has("glyph"):
		object["glyph"] = int(item.glyph)
	return object


## The object under a creature or the hero, as a cell of its own (empty
## when nothing lies there).
static func object_under(cell: Dictionary) -> Dictionary:
	if not cell.has("objectLayerGlyph") and not cell.has("objectLayerChar"):
		return {}
	var object := {
		"char": str(cell.get("objectLayerChar", " ")),
		"glyph": int(cell.get("objectLayerGlyph", -1)),
		"semanticKind": cell.get("objectLayerSemanticKind", "object"),
		"semanticName": cell.get("objectLayerSemanticName", ""),
		"semanticKnown": cell.get("objectLayerSemanticKnown", true),
		"semanticAppearance": cell.get("objectLayerSemanticAppearance", ""),
		"displayName": cell.get("objectLayerDisplayName", ""),
		"glyphFlags": int(cell.get("objectLayerGlyphFlags", 0)),
	}
	# The same art as when nobody stands on it: the resolver picks a
	# corpse's or statue's art by kind.
	var style := object_style(object)
	if style != "plain":
		object["semanticKind"] = style
	return object


## The second and third things of a pile, smaller and darker, offset up and
## to the right behind the top item. Unknown contents: shadows of the top.
func _draw_pile_backs(pile: Array, top: Texture2D, rect: Rect2) -> void:
	var backs: Array[Texture2D] = []
	for item in pile.slice(1, 3):
		var art := ItemText.icon(item, state)
		if art:
			backs.append(art)
	if backs.is_empty():
		# One offset silhouette is enough for an unknown pile. A second
		# copy can look like another item on the neighboring square.
		backs = [top]
	for i in range(backs.size() - 1, -1, -1):
		var size := rect.size * (0.72 - 0.06 * i)
		var at := rect.position + Vector2(rect.size.x - size.x - 1.0, 2.0 - 2.0 * i)
		var shade := 0.82 - 0.14 * i if pile.size() > 1 else 0.3
		draw_texture_rect(backs[i], Rect2(at, size), false, Color(shade, shade, shade, 0.97))


## A gold counter for the stacks here, or "+" for an unknown pile.
static func draw_pile_badge(canvas: CanvasItem, at: Vector2, count: int) -> void:
	canvas.draw_circle(at, 5.2, Color(0, 0, 0, 0.7))
	canvas.draw_circle(at, 4.4, PILE_BADGE_COLOR)
	var text := str(count) if count > 1 else "+"
	var font := UiTheme.bold_font()
	var size := 8 if text.length() == 1 else 6
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	canvas.draw_string(font, at + Vector2(-width / 2.0, size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("1a1206"))


func _feature_asset(pos: Vector2i, info: Dictionary) -> String:
	var cmap: int = info.cmap
	var kind: int = info.kind
	if Terrain.FEATURE_ASSETS.has(cmap):
		if cmap == 21 or cmap == 24:
			return "engraving"
		return Terrain.FEATURE_ASSETS[cmap]
	match kind:
		Terrain.Kind.DOOR_CLOSED:
			return "closed-door"
		Terrain.Kind.DOOR_OPEN:
			var horizontal_walls := kind_at(pos + Vector2i.LEFT) == Terrain.Kind.WALL or kind_at(pos + Vector2i.RIGHT) == Terrain.Kind.WALL
			return "open-horizontal-door" if horizontal_walls else "open-vertical-door"
		Terrain.Kind.BARS:
			return "iron-bars"
		Terrain.Kind.TREE:
			return "tree"
	return ""
