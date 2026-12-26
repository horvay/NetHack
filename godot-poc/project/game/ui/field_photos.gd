class_name FieldPhotos
extends HBoxContainer
## Matching frames from tests/scenarios/guide_photos.gd. These are examples,
## not a view through a wall in the player's own game.

const PAIRS := {
	"secrets": [preload("res://assets/guide/wall.png"), preload("res://assets/guide/discovery.png")],
	"doorways": [preload("res://assets/guide/doorway.png"), preload("res://assets/guide/crossing.png")],
}
var before := TextureRect.new()
var after := TextureRect.new()


func _init() -> void:
	add_theme_constant_override("separation", 4)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for frame: TextureRect in [before, after]:
		frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if frame == after:
			var arrow := UiTheme.caption("→", UiTheme.GOLD, 20)
			arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			add_child(arrow)
		add_child(frame)


func show_pair(id: String, width: int) -> void:
	before.texture = PAIRS[id][0]
	after.texture = PAIRS[id][1]
	before.custom_minimum_size = Vector2(width, width * 0.75)
	after.custom_minimum_size = before.custom_minimum_size
