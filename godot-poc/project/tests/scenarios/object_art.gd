extends Scenario
## Inspect the actual cached textures at normal and enlarged scale on
## dungeon stone and on a light checkerboard. Include the living subject.

const EXAMPLES := [
	["red-mold", "plain", "Red mold"], ["red-mold", "statue", "Statue"],
	["newt", "plain", "Newt"], ["newt", "corpse", "Corpse"],
	["baby-orange-dragon", "plain", "Baby orange dragon"], ["baby-green-dragon", "plain", "Baby green dragon"],
	["spellbook-class-icon", "distant", "Distant spellbook"], ["parchment-spellbook", "plain", "Parchment cover"],
]

var art: Array[Texture2D] = []


func run() -> void:
	get_window().size = Vector2i(1920, 1080)
	await get_tree().process_frame
	expect(get_viewport().get_visible_rect().size == Vector2(1920, 1080), "the whole sheet fits at one physical pixel per art pixel")
	var resolver := TileResolver.shared()
	for example in EXAMPLES:
		var icon := resolver.object_texture(example[0], example[1])
		if not expect(icon != null and icon.get_size() == Vector2(32, 32), "%s has a tile" % example[2]):
			return
		var sprite := icon.get_image()
		expect(sprite.detect_alpha() != Image.ALPHA_NONE and sprite.get_used_rect().has_area(), "%s has real transparent and visible pixels" % example[2])
		if example[0] == "baby-orange-dragon":
			var green := 0
			for y in sprite.get_height():
				for x in sprite.get_width():
					var c := sprite.get_pixel(x, y)
					if c.a > 0.0 and c.g > maxf(c.r, c.b) + 0.06:
						green += 1
			expect(green == 0 and sprite.get_pixel(11, 26).a == 1.0, "clean feet without erasing the orange toes")
			expect(sprite.get_region(Rect2i(21, 25, 11, 3)).get_used_rect().size == Vector2i.ZERO, "no detached shadow under the tail")
		art.append(icon)
	var sheet := Control.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.draw.connect(_draw_samples.bind(sheet))
	add_child(sheet)
	for i in EXAMPLES.size():
		var caption := UiTheme.caption(EXAMPLES[i][2], UiTheme.INK, 20)
		caption.position = _origin(i) + Vector2(0, 316)
		caption.size.x = 384
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sheet.add_child(caption)
	await screenshot("scale-and-alpha", 0.4)


func _origin(i: int) -> Vector2:
	return Vector2(48 + (i % 4) * 480, 104 + floori(i / 4.0) * 530)


func _draw_samples(sheet: Control) -> void:
	sheet.draw_rect(Rect2(Vector2.ZERO, sheet.size), Color("0d181e"))
	var floors := TerrainPainter.shared().floors
	for i in art.size():
		var origin := _origin(i)
		sheet.draw_texture_rect(floors[i % floors.size()], Rect2(origin, Vector2(192, 192)), false)
		for y in 8:
			for x in 8:
				var at := origin + Vector2(192 + x * 24, y * 24)
				sheet.draw_rect(Rect2(at, Vector2(24, 24)), Color("eeeeee" if (x + y) % 2 else "b8b8b8"))
		for offset in [0, 192]:
			sheet.draw_texture_rect(art[i], Rect2(origin + Vector2(offset, 0), Vector2(192, 192)), false)
		for side in [64, 32, 16]:
			var center := origin + Vector2(96 if side == 64 else 210 if side == 32 else 288, 253)
			var area := Rect2(center - Vector2.ONE * (side * 0.5), Vector2.ONE * side)
			sheet.draw_texture_rect(floors[i % floors.size()], area, false)
			sheet.draw_texture_rect(art[i], area, false)
