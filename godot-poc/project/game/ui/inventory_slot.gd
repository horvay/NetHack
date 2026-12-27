class_name InventorySlot
extends Button
## One item in the inventory grid: art, its letter, stack size, a frame
## colored by what the hero knows (blessed/cursed), and for anything worn,
## wielded or in use a band naming where ("Body", "Left ring", "Quiver").

signal activated(slot: InventorySlot)
var named_card := false
var pinned := false:
	set(value):
		if pinned != value:
			pinned = value
			queue_redraw()
var checkable := false
var selector_available := true:
	set(value):
		if selector_available != value:
			selector_available = value
			queue_redraw()

const SIZE := 92.0

var item: Dictionary
var state: GameState
var swap_target := false:
	set(value):
		swap_target = value
		queue_redraw()
var is_selected := false:
	set(value):
		is_selected = value
		queue_redraw()


func setup(p_item: Dictionary, p_state: GameState) -> void:
	item = p_item
	state = p_state
	focus_mode = Control.FOCUS_ALL
	custom_minimum_size = Vector2(SIZE, SIZE)
	var place := ItemText.equip_place(item)
	tooltip_text = ItemText.display_name(item) + (("\n" + str(place.where)) if not place.is_empty() else "")
	flat = true


func show_name() -> void:
	named_card = true
	custom_minimum_size = Vector2(90, 126)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var label := UiTheme.caption(ItemText.card_name(item), ItemText.name_color(item), 16)
	label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	label.offset_top = -66
	label.offset_bottom = -24
	label.offset_left = 4
	label.offset_right = -4
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = 2
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_constant_override("line_spacing", 0)
	label.clip_text = true
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(label)
	if ItemText.equip_place(item).is_empty():
		var caption := ItemText.sentence(str(item.get("publicClass", "")))
		var owed := ItemText.unpaid(item)
		if owed:
			var price := ItemText.price(item)
			caption = "Unpaid · %d gold" % price if price > 0 else "Unpaid"
		var sub := UiTheme.caption(caption, UiTheme.WARN if owed else UiTheme.INK_FAINT, 14)
		if owed:
			sub.resized.connect(func() -> void:
				sub.text = "Unpaid" if sub.get_theme_font("font").get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > sub.size.x - 4 else caption)
		sub.clip_text = true
		sub.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		sub.offset_top = -24
		sub.offset_bottom = -4
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(sub)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.double_click and event.button_index == MOUSE_BUTTON_LEFT:
		activated.emit(self)
		accept_event()


## Put the brass pin beside the picture so it never covers the letter,
## beatitude, charges or stack count on a named inventory card.
func _draw_pin(at: Vector2) -> void:
	var edge := Color("241808")
	draw_set_transform(at, PI / 4.0)
	draw_line(Vector2(0, 2), Vector2(0, 10), edge, 4, true)
	draw_line(Vector2(0, 2), Vector2(0, 9), Color("ffeed2"), 1.6, true)
	var head := PackedVector2Array([Vector2(-4, -8), Vector2(4, -8), Vector2(4, -5),
		Vector2(3, -5), Vector2(3, -1), Vector2(6, 2), Vector2(6, 3), Vector2(-6, 3),
		Vector2(-6, 2), Vector2(-3, -1), Vector2(-3, -5), Vector2(-4, -5)])
	draw_colored_polygon(head, UiTheme.GOLD)
	draw_polyline(head + PackedVector2Array([head[0]]), edge, 1.4, true)
	draw_line(Vector2(-2, -6), Vector2(2, -6), Color("fff0ba"), 1.4, true)
	draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var frame := Color("374955")
	match ItemText.beatitude(item):
		"blessed":
			frame = Color(ItemText.BLESSED, 0.75)
		"cursed":
			frame = Color(ItemText.CURSED, 0.75)
		"uncursed":
			frame = Color(1, 1, 1, 0.28)
	var fill := UiTheme.PANEL_RAISED if named_card else UiTheme.WELL
	if swap_target or (is_hovered() and not get_viewport().gui_is_dragging()):
		fill = Color("2b4048")
		frame = UiTheme.TEAL
	var style := StyleBoxFlat.new()
	# Blessed and cursed tint the tile itself, so they read at a glance.
	match ItemText.beatitude(item):
		"blessed":
			fill = fill.lerp(ItemText.BLESSED, 0.10)
		"cursed":
			fill = fill.lerp(ItemText.CURSED, 0.12)
	style.bg_color = fill
	if checkable and is_selected:
		style.bg_color = style.bg_color.lerp(UiTheme.GOLD, 0.16)
	style.border_color = UiTheme.GOLD if is_selected else frame
	style.set_border_width_all(2 if is_selected or ItemText.beatitude(item) in ["blessed", "cursed"] else 1)
	if swap_target or has_focus():
		style.border_color = UiTheme.GOLD if checkable and is_selected else UiTheme.TEAL
		style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.anti_aliasing = true
	if ItemText.is_worn(item):
		style.shadow_color = Color(UiTheme.GOLD, 0.15)
		style.shadow_size = 3
	draw_style_box(style, rect)
	var icon := ItemText.icon(item, state)
	if icon:
		var icon_size := minf(50.0, size.y - 72.0) if named_card else 52.0
		var lift := 29.0 if named_card else (8.0 if not ItemText.equip_place(item).is_empty() else 0.0)
		draw_texture_rect(icon, Rect2((size - Vector2(icon_size, icon_size)) / 2.0 - Vector2(0, lift), Vector2(icon_size, icon_size)), false)
	var font := UiTheme.bold_font()
	var letter := char(int(item.get("selector", 0))) if selector_available else ""
	draw_string_outline(font, Vector2(7, 19), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 4, Color(0, 0, 0, 0.9))
	draw_string(font, Vector2(7, 19), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UiTheme.GOLD.lightened(0.15))
	# Blessed / uncursed / cursed, when known: a chip beside the letter.
	var buc := ItemText.beatitude(item)
	if buc != "":
		var chip_color: Color = ItemText.BLESSED if buc == "blessed" else (ItemText.CURSED if buc == "cursed" else Color("8a8f99"))
		var chip := Rect2(Vector2(22 if selector_available else 7, 7), Vector2(15, 15))
		var chip_style := StyleBoxFlat.new()
		chip_style.bg_color = Color(chip_color, 0.9)
		chip_style.set_corner_radius_all(4)
		draw_style_box(chip_style, chip)
		var mark := buc[0].to_upper()
		var mw := font.get_string_size(mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
		draw_string(font, Vector2(chip.position.x + (chip.size.x - mw) / 2.0, chip.position.y + 12), mark, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("101218"))
	# The known enchantment or charges, top right: green bonus, red penalty.
	var bonus := ItemText.known_bonus(item)
	if not bonus.is_empty():
		var value := int(bonus.value)
		var bonus_color := Color("7ee08f") if value > 0 else (Color("ff7a6b") if value < 0 and bonus.kind == "enchantment" else Color("c9c3b4"))
		var btext := str(bonus.text)
		var bw := font.get_string_size(btext, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		draw_string_outline(font, Vector2(size.x - bw - 7, 19), btext, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0, 0, 0, 0.9))
		draw_string(font, Vector2(size.x - bw - 7, 19), btext, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, bonus_color)
	if pinned:
		_draw_pin(Vector2(15, size.y - 68))
	var place := ItemText.equip_place(item)
	var quantity := int(item.get("quantity", 1))
	if quantity > 1:
		# Bottom right, or top right when the band takes the bottom.
		var q := str(quantity)
		var w := font.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		var at := Vector2(size.x - w - 7, size.y - 66 if named_card else (size.y - 26 if not place.is_empty() else size.y - 7))
		draw_string_outline(font, at, q, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0, 0, 0, 0.9))
		draw_string(font, at, q, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	if not place.is_empty():
		# Where it is, on a gold band across the bottom.
		var band := Rect2(Vector2(2, size.y - 22), Vector2(size.x - 4, 20))
		var band_style := StyleBoxFlat.new()
		band_style.bg_color = Color("3a2e12") if place.order < 20 else Color("1f2a35")
		band_style.corner_radius_bottom_left = 7
		band_style.corner_radius_bottom_right = 7
		draw_style_box(band_style, band)
		var tag := str(place.tag)
		var tag_size := 15 if named_card else 13
		var tw := font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, tag_size).x
		draw_string(font, Vector2((size.x - tw) / 2.0, size.y - 7), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, tag_size,
			UiTheme.GOLD.lightened(0.3) if place.order < 20 else Color("a9d4ff"))
	if checkable:
		# The outline follows keyboard focus. A check is a committed pick.
		var at := Vector2(7, size.y - (24 if place.is_empty() else 44))
		var rect_check := Rect2(at, Vector2(17, 17))
		draw_rect(rect_check, UiTheme.GOLD if is_selected else UiTheme.WELL)
		draw_rect(rect_check, UiTheme.GOLD if is_selected else UiTheme.INK_DIM, false, 1.8)
		if is_selected:
			draw_polyline(PackedVector2Array([at + Vector2(3, 9), at + Vector2(7, 13), at + Vector2(14, 4)]), UiTheme.WELL, 2.5, true)
