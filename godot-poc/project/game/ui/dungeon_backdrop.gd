class_name DungeonBackdrop
extends Control
## An empty title looks across the chasm. When a hero is present the
## portrait stands between the two torches at the closer threshold.

var title := false
var tint := Color.WHITE
var _scenery := TextureRect.new()
var _shade := ShaderMaterial.new()
var _embers := CPUParticles2D.new()
var _citadel := false
var _motion := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scenery.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scenery.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scenery.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_scenery.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scenery.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_shade.shader = preload("res://game/ui/backdrop_vignette.gdshader")
	_shade.set_shader_parameter("title", title)
	_scenery.material = _shade
	_scenery.modulate = tint
	add_child(_scenery)
	show_citadel(title)
	_embers.amount = 86
	_embers.lifetime = 7.0
	_embers.preprocess = 7.0
	_embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_embers.direction = Vector2(-0.27, -1)
	_embers.spread = 27
	_embers.gravity = Vector2(0, -3)
	_embers.initial_velocity_min = 23.0
	_embers.initial_velocity_max = 83.0
	_embers.scale_amount_min = 1.4
	_embers.scale_amount_max = 3.0
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1.0, 0.7, 0.3, 0.0))
	ramp.add_point(0.15, Color(1.0, 0.69, 0.32, 0.94))
	ramp.set_color(1, Color(0.8, 0.24, 0.05, 0.0))
	_embers.color_ramp = ramp
	var glow := CanvasItemMaterial.new()
	glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_embers.material = glow
	add_child(_embers)
	resized.connect(_layout)
	_motion = not Motion.enabled()
	_process(0)


func show_citadel(enabled: bool) -> void:
	_citadel = enabled
	_scenery.texture = preload("res://assets/scenery/citadel.png") if enabled else preload("res://assets/scenery/threshold.png")
	_shade.set_shader_parameter("citadel", enabled)
	_layout()


func _layout() -> void:
	var image := _scenery.texture.get_size()
	var extent := image * maxf(size.x / image.x, size.y / image.y)
	_embers.emission_rect_extents = Vector2(extent.x * 0.038, 20)
	var torch := Vector2(0.928, 0.68) if _citadel else Vector2(0.931, 0.438)
	_embers.position = (size - extent) * 0.5 + torch * extent


func _process(_delta: float) -> void:
	if Motion.enabled() != _motion:
		_motion = Motion.enabled()
		_shade.set_shader_parameter("still", not _motion)
		_embers.visible = _motion
		_embers.speed_scale = 1.0 if _motion else 0.0
