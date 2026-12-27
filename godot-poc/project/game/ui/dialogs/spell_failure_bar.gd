class_name SpellFailureBar
extends Control
## This roll decides whether the spell is cast. Even a successful
## cast can miss a creature.

var failure := 0


func _ready() -> void:
	custom_minimum_size = Vector2(240, 12)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var color: Color = UiTheme.GOOD if failure < 25 else (UiTheme.WARN if failure < 60 else UiTheme.BAD)
	var text := "%d%% casting failure" % failure
	var label_width := ceilf(UiTheme.body_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)
	var track := Rect2(Vector2(0, 3), Vector2(minf(150.0, size.x - label_width - 10.0), 7))
	draw_rect(track, Color(1, 1, 1, 0.08))
	draw_rect(Rect2(track.position, Vector2(track.size.x * clampf(failure / 100.0, 0.0, 1.0), track.size.y)), color)
	draw_string(UiTheme.body_font(), Vector2(track.end.x + 10, 11), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, color)
