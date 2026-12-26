extends Scenario
## Each playable combination through the game's resolver, on the actual
## dungeon floor and a high-contrast checker for matte/edge inspection.

var _checker: Texture2D


func run() -> void:
	var resolver := TileResolver.shared()
	var ids := {}
	for role in CharacterOptions.ROLE_ORDER:
		for race in CharacterOptions.races_for(role):
			for gender in CharacterOptions.genders_for(role):
				var id := resolver.player_avatar_id({"role": role, "race": race, "gender": gender})
				expect(not ids.has(id), "unique portrait for %s %s %s" % [race, role, gender])
				ids[id] = true
	expect(ids.size() == 54, "each playable combination has a portrait")
	var light := Image.create_empty(2, 2, false, Image.FORMAT_RGB8)
	light.fill(Color("efefef"))
	light.set_pixel(1, 0, Color("bababa"))
	light.set_pixel(0, 1, Color("bababa"))
	_checker = ImageTexture.create_from_image(light)
	var sheet := Control.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sheet.draw.connect(_backgrounds.bind(sheet))
	add_child(sheet)
	var names := ids.keys()
	names.sort()
	for page in range(0, names.size(), 9):
		for child in sheet.get_children():
			child.queue_free()
		for i in mini(9, names.size() - page):
			var id: String = names[page + i]
			var tex := resolver.portrait(id)
			if not expect(tex != null and tex.get_width() >= 640 and tex.get_image().detect_alpha() != Image.ALPHA_NONE, "%s has high-resolution alpha art" % id):
				continue
			var origin := Vector2(i % 3 * 640, floori(i / 3.0) * 360)
			for j in 2:
				var figure := TextureRect.new()
				figure.texture = tex
				figure.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				figure.position = origin + Vector2(j * 320, 0)
				figure.size = Vector2.ONE * 320
				sheet.add_child(figure)
			var label := UiTheme.caption(id, UiTheme.INK, 21)
			label.add_theme_font_override("font", UiTheme.body_font())
			label.position = origin + Vector2(12, 326)
			sheet.add_child(label)
		await screenshot("portraits-%02d" % (page + 1), 0.3)
	# Check face placement for every role at the compact Gear board crop.
	sheet.queue_free()
	var medallions := GridContainer.new()
	medallions.columns = 9
	medallions.set_anchors_preset(Control.PRESET_CENTER)
	medallions.grow_horizontal = Control.GROW_DIRECTION_BOTH
	medallions.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(medallions)
	for id in names:
		var portrait := TextureRect.new()
		portrait.texture = resolver.portrait(id)
		portrait.custom_minimum_size = Vector2.ONE * 166
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		portrait.material = HeroPortrait.medallion(id)
		medallions.add_child(portrait)
	await screenshot("gear-medallions", 0.3)
	for i in names.size():
		var portrait := medallions.get_child(i) as TextureRect
		portrait.material = null
		var bust := HeroPortrait.bust(names[i], portrait.texture)
		expect(Rect2(Vector2.ZERO, portrait.texture.get_size()).encloses(bust.region), "crop stays inside " + names[i])
		portrait.texture = bust
	await screenshot("hero-cards", 0.3)


func _backgrounds(sheet: Control) -> void:
	var floors := TerrainPainter.shared().floors
	for i in 9:
		var origin := Vector2(i % 3 * 640, floori(i / 3.0) * 360)
		for y in 5:
			for x in 5:
				var rect := Rect2(origin + Vector2(x, y) * 64, Vector2(64, 64))
				sheet.draw_texture_rect(floors[(x + y + i) % floors.size()], rect, false)
				rect.position.x += 320
				sheet.draw_texture_rect(_checker, rect, false)
