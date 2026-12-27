class_name HeroPortrait
extends Control
## Frame a painted character with the same compass as the gear board.
## The frame is drawn at the actual display size, independent of the art.

const MEDALLION := preload("res://game/ui/hero_medallion.gdshader")
# Horizontal center and width of the portrait in normalized texture space.
const FRAMES := {
	"dwarf-caveman-female-avatar": Vector2(0.61, 0.47),
	"dwarf-caveman-male-avatar": Vector2(0.6, 0.49),
	"elf-wizard-female-avatar": Vector2(0.506, 0.47),
	"elf-wizard-male-avatar": Vector2(0.528, 0.47),
	"gnome-archeologist-male-avatar": Vector2(0.46, 0.56),
	"gnome-caveman-female-avatar": Vector2(0.58, 0.73),
	"gnome-caveman-male-avatar": Vector2(0.53, 0.60),
	"gnome-healer-female-avatar": Vector2(0.53, 0.49),
	"gnome-healer-male-avatar": Vector2(0.45, 0.6),
	"gnome-ranger-male-avatar": Vector2(0.53, 0.62),
	"gnome-wizard-female-avatar": Vector2(0.505, 0.51),
	"gnome-wizard-male-avatar": Vector2(0.523, 0.6),
	"human-barbarian-female-avatar": Vector2(0.57, 0.44),
	"human-barbarian-male-avatar": Vector2(0.53, 0.44),
	"human-caveman-female-avatar": Vector2(0.6, 0.43),
	"human-caveman-male-avatar": Vector2(0.6, 0.43),
	"human-healer-female-avatar": Vector2(0.51, 0.45),
	"human-healer-male-avatar": Vector2(0.515, 0.45),
	"human-knight-female-avatar": Vector2(0.565, 0.45),
	"human-knight-male-avatar": Vector2(0.55, 0.45),
	"human-monk-female-avatar": Vector2(0.56, 0.44),
	"human-monk-male-avatar": Vector2(0.52, 0.44),
	"human-priest-male-avatar": Vector2(0.54, 0.44),
	"human-ranger-male-avatar": Vector2(0.48, 0.46),
	"human-rogue-female-avatar": Vector2(0.4, 0.49),
	"human-rogue-male-avatar": Vector2(0.435, 0.49),
	"human-tourist-female-avatar": Vector2(0.545, 0.47),
	"human-tourist-male-avatar": Vector2(0.545, 0.47),
	"human-wizard-female-avatar": Vector2(0.51, 0.48),
	"human-wizard-male-avatar": Vector2(0.493, 0.48),
	"orc-barbarian-female-avatar": Vector2(0.6, 0.45),
	"orc-barbarian-male-avatar": Vector2(0.61, 0.45),
	"orc-rogue-female-avatar": Vector2(0.45, 0.49),
	"orc-wizard-female-avatar": Vector2(0.518, 0.47),
	"orc-wizard-male-avatar": Vector2(0.49, 0.48),
}

# A round frame can expose the tip of a spell even when the rectangular
# card clears it. Give the gear board its own centers and widths.
const WIZARD_MEDALLIONS := {
	"elf-wizard-female-avatar": Vector3(0.506, 0.3985, 0),
	"elf-wizard-male-avatar": Vector3(0.524, 0.47, 0),
	"gnome-wizard-female-avatar": Vector3(0.505, 0.4464, 0),
	"gnome-wizard-male-avatar": Vector3(0.523, 0.515, 0),
	"human-wizard-female-avatar": Vector3(0.51, 0.42, 0),
	"human-wizard-male-avatar": Vector3(0.493, 0.42, 0),
	"orc-wizard-female-avatar": Vector3(0.518, 0.39, 0),
	"orc-wizard-male-avatar": Vector3(0.49, 0.42, 0),
}

var art := TextureRect.new()
var _glow: GradientTexture2D


static func frame(asset: String) -> Vector3:
	var crop: Vector2 = FRAMES.get(asset, Vector2(0.5, 0.55))
	# The gnome's long club makes his art wider than it is tall.
	var top := 0.10 if asset == "gnome-caveman-male-avatar" else 0.0
	return Vector3(crop.x, crop.y, top)


static func bust(asset: String, painting: Texture2D) -> AtlasTexture:
	var crop := frame(asset)
	var narrow := asset in ["elf-wizard-female-avatar", "gnome-wizard-male-avatar"]
	var width := crop.y * (0.775 if narrow else 0.8)
	var portrait := AtlasTexture.new()
	portrait.atlas = painting
	var size := painting.get_size()
	portrait.region = Rect2(size * Vector2(crop.x - width * 0.5, crop.z), size * Vector2(width, 0.89 * crop.y))
	return portrait


static func medallion(asset: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = MEDALLION
	material.set_shader_parameter("framing", WIZARD_MEDALLIONS.get(asset, frame(asset)))
	return material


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
