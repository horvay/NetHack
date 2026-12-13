class_name HeroPortrait
extends Control
## Frame a painted character with the same compass as the gear board.
## The frame is drawn at the actual display size, independent of the art.

var art := TextureRect.new()
var _glow: GradientTexture2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	_glow = GradientTexture2D.new()
	_glow.width = 256
	_glow.height = 256
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_glow.gradient = Gradient.new()
	_glow.gradient.offsets = PackedFloat32Array([0.0, 0.46, 0.79, 1.0])
	_glow.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.49), Color(1, 1, 1, 0.09), Color.TRANSPARENT])
	resized.connect(_layout)


func show_character(character: Dictionary) -> void:
	var resolver := TileResolver.shared()
	var id := resolver.player_avatar_id(character)
	art.texture = resolver.portrait(id)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if resolver.assets.get(id, {}).get("portrait", false) else CanvasItem.TEXTURE_FILTER_NEAREST
	_layout()


func _layout() -> void:
	art.size = size * 0.93
	art.position = (size - art.size) * 0.5
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var w := minf(size.x, size.y)
	if w < 1:
		return
	var r := w * 0.436
	var light := Color("dfab60")
	draw_texture_rect(_glow, Rect2(c - Vector2.ONE * w * 0.68, Vector2.ONE * w * 1.36), false, Color("439c9b77"))
	draw_texture_rect(_glow, Rect2(c - Vector2(w * 0.56, w * 0.25), Vector2.ONE * w * 1.12), false, Color("e3a551a5"))
	for factor in [0.7, 0.9, 0.975, 1.0]:
		draw_arc(c, r * factor, 0, TAU, 144, Color(light, 0.24 if factor < 0.95 else 0.48), 1.2, true)
	for i in 72:
		var d := Vector2.RIGHT.rotated(TAU * i / 72.0)
		var t := d.orthogonal()
		var at := c + d * r
		if i % 9 == 0:
			var length := 0.10 if i % 18 == 0 else 0.052
			var points := PackedVector2Array([at + d * r * length, at + t * r * 0.021, at - d * r * length, at - t * r * 0.021])
			draw_colored_polygon(points, Color(UiTheme.GOLD, 0.85))
			draw_circle(at, maxf(1, r * 0.014), UiTheme.WELL)
		else:
			draw_line(at - d * r * (0.084 if i % 3 == 0 else 0.047), at - d * r * 0.026, Color(light, 0.68), 1.2, true)
	var bottom := c + Vector2.DOWN * (w * 0.46)
	draw_texture_rect(_glow, Rect2(bottom - Vector2(0.43, 0.093) * w, Vector2(0.86, 0.186) * w), false, Color(0, 0, 0, 0.9))
