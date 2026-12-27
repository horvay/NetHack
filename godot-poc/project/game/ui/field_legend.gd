class_name FieldLegend
extends VBoxContainer
## Examples use the dungeon's own tile painters and marker shapes. They
## also work on the title screen, before there's a map to inspect.

const EXAMPLES := [
	["down", "Stairs down", "Walk on, then descend"],
	["up", "Stairs up", "Return to a higher floor"],
	["passage", "Unexplored path", "Walk here to explore"],
	["trap", "Known trap", "Caught? Try Struggle"],
	["pile", "3 stacks", "Items on one square"],
	["searched", "Searched wall", "You can try again"],
	["pet", "Your pet", "Double green ring"],
	["peaceful", "Peaceful", "Dashed blue ring"],
	["hostile", "Hostile", "Red ring"],
]

var _rings := {}
var _controls := UiTheme.caption("", UiTheme.TEAL, 19)


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 16)
	add_child(grid)
	for example in EXAMPLES:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 14)
		grid.add_child(row)
		var sample := Control.new()
		sample.name = example[0]
		sample.custom_minimum_size = Vector2(64, 64)
		sample.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sample.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sample.draw.connect(_paint.bind(sample, example[0]))
		row.add_child(sample)
		var copy := VBoxContainer.new()
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_theme_constant_override("separation", 2)
		row.add_child(copy)
		var title := UiTheme.caption(example[1], UiTheme.INK, 21)
		title.add_theme_font_override("font", UiTheme.bold_font())
		copy.add_child(title)
		var detail := UiTheme.caption(example[2], UiTheme.INK_DIM, 17)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		copy.add_child(detail)
	add_child(HSeparator.new())
	relabel()
	for label in [_controls,
			UiTheme.caption("Dots trace a possible route. Blue-gray squares show what you remember.", UiTheme.INK_DIM, 18)]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(label)


func relabel() -> void:
	_controls.text = GamepadRouter.hint("Drag to pan    ·    Wheel to zoom    ·    Map → Find    ·    Travel to the mark",
			"Back  Map    ·    LB / RB  Find    ·    D-pad  Browse    ·    A  Choose    ·    B  Return")


func _paint(tile: Control, kind: String) -> void:
	var stone := TerrainPainter.shared()
	var art := TileResolver.shared()
	var rect := Rect2(0, 0, 32, 32)
	tile.draw_set_transform(Vector2.ZERO, 0, Vector2(2, 2))
	tile.draw_texture(stone.floors[0], Vector2.ZERO)
	match kind:
		"down", "up":
			var down := kind == "down"
			tile.draw_texture(stone.stairs_down if down else stone.stairs_up, Vector2.ZERO)
			StairsBadges.draw_arrow(tile, Vector2(25, 7), down, 6.3, StairsBadges.DOWN if down else UiTheme.GOLD)
		"passage":
			tile.draw_texture(stone.corridors[0], Vector2.ZERO)
			StairsBadges.draw_passage(tile, rect.get_center(), Vector2.RIGHT, 5.4, true)
		"trap":
			tile.draw_texture_rect(art.texture("pit"), rect.grow(-1), false)
			StairsBadges.draw_hazard(tile, Vector2(7, 7), 6.8, true)
		"pile":
			tile.draw_texture_rect(art.texture("dagger"), rect.grow(-3), false)
			TerrainLayer.draw_pile_badge(tile, Vector2(26.5, 5.5), 3)
		"searched":
			tile.draw_texture(stone.wall_faces[0], Vector2.ZERO)
			StairsBadges.draw_search_marks(tile, rect.get_center(), 1)
		_:
			if not _rings.has(kind):
				_rings[kind] = ActorLayer.make_ellipse(Color.WHITE, 0, kind == "peaceful", kind == "pet")
			var color := {"pet": ActorLayer.PET_RING, "peaceful": ActorLayer.PEACEFUL_RING, "hostile": Color("ff6755")}
			var sprite := {"pet": "kitten-pet", "peaceful": "shopkeeper", "hostile": "jackal"}
			tile.draw_texture(_rings[kind], Vector2(0, 20), Color(color[kind], 1.0))
			tile.draw_texture_rect(art.texture(sprite[kind]), rect.grow(-2), false)
			MiniMap.draw_contact(tile, Vector2(27, 5), kind, 3.8)
