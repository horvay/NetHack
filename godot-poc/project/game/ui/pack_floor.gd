class_name PackFloor
extends PanelContainer
## A strip of real stacks on the hero's square, always a drop target.
## The full floor screen remains available for selections and long piles.

signal pick_requested(id: int)
signal drop_requested(id: int, amount: int)
signal manage_requested

var screen: GameScreen
var items: HBoxContainer
var title: Label
var manage: Button
var compact := false:
	set(value):
		compact = value
		if items:
			_layout(screen.state.map.pile(screen.state.map.hero).size())


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	add_theme_stylebox_override("panel", UiTheme.inset_style())
	set_drag_forwarding(Callable(), _can_drop, _drop)
	var column := VBoxContainer.new()
	add_child(column)
	var row := HBoxContainer.new()
	column.add_child(row)
	title = UiTheme.section("At your feet")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	manage = Button.new()
	manage.text = "Pick up & drop"
	manage.tooltip_text = "Select several stacks or choose quantities"
	manage.pressed.connect(manage_requested.emit)
	manage.set_drag_forwarding(Callable(), _can_drop, _drop)
	row.add_child(manage)
	items = HBoxContainer.new()
	items.custom_minimum_size.y = 52
	items.add_theme_constant_override("separation", 6)
	column.add_child(items)
	screen.state.pile_changed.connect(_on_pile)
	screen.state.hero_moved.connect(func(_a: Vector2i, _b: Vector2i) -> void: refresh())
	refresh()


func _on_pile(cell: Vector2i) -> void:
	if cell == screen.state.map.hero:
		refresh()


func _layout(count: int) -> void:
	# Keep the whole strip as a drop target. On a short screen the empty
	# floor can share a single line with the button for managing stacks.
	items.visible = count > 0 or not compact
	title.text = "Drop here" if not items.visible else "At your feet" if count == 0 else "At your feet  ·  %d" % count


func refresh() -> void:
	for child in items.get_children():
		items.remove_child(child)
		child.queue_free()
	var pile := screen.state.map.pile(screen.state.map.hero)
	_layout(pile.size())
	if pile.is_empty():
		var text := UiTheme.caption("Drop items here")
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		items.add_child(text)
		return
	for item in pile.slice(0, 3):
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_build_stack(button, item)
		button.tooltip_text = "%s\nClick to pick up or drag to your pack, gear or a quick slot" % ItemText.display_name(item)
		var id := int(item.get("objectId", 0))
		button.set_meta("floor_id", id)
		button.pressed.connect(pick_requested.emit.bind(id))
		button.set_drag_forwarding(_drag.bind(item, button), _can_drop, _drop)
		items.add_child(button)
	if pile.size() > 3:
		var more := Button.new()
		more.text = "+%d" % (pile.size() - 3)
		more.pressed.connect(manage_requested.emit)
		more.set_drag_forwarding(Callable(), _can_drop, _drop)
		items.add_child(more)


## At large interface scales three names can share as little as 300px.
## Move the icon above the label and keep the quantity in its own corner.
func _build_stack(button: Button, item: Dictionary) -> void:
	var art := TextureRect.new()
	art.texture = ItemText.icon(item, screen.state)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(art)
	var full_name := ItemText.card_name(item)
	var text := UiTheme.caption(full_name, ItemText.name_color(item))
	text.clip_text = true
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.add_child(text)
	var quantity := int(item.get("quantity", 1))
	var cost := ItemText.price(item)
	var price: Label
	if cost > 0:
		price = UiTheme.caption(ItemText.price_label(item), UiTheme.GOLD, 15)
		price.clip_text = true
		price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_child(price)
	var count := UiTheme.caption("×%d" % quantity, Color.WHITE, 15)
	count.add_theme_constant_override("outline_size", 5)
	count.visible = quantity > 1
	button.add_child(count)
	button.resized.connect(func() -> void:
		var compact := button.size.x < 165
		var width := button.size.x
		art.position = Vector2((width - 28) / 2, 3) if compact else Vector2(8, (button.size.y - 38) / 2)
		art.size = Vector2(28, 28) if compact else Vector2(38, 38)
		# Keep the amount in a separate column instead of painting over
		# the art, especially on a stack of small horizontal projectiles.
		var reserved := count.get_combined_minimum_size().x + 7.0 if quantity > 1 else 0.0
		count.position = Vector2(width - reserved, 3 if compact else (button.size.y - count.size.y) * 0.5)
		if compact and quantity > 1:
			art.position.x = minf(art.position.x, maxf(2.0, count.position.x - art.size.x - 3))
		# At the narrowest size, “Crossbo…” could be the weapon itself.
		text.text = "Bolts" if width < 210 and full_name == "Crossbow bolts" else full_name
		text.add_theme_font_size_override("font_size", 14 if compact else 17)
		text.position = Vector2(3, 29) if compact else Vector2(51, 0)
		text.size = Vector2(width - 6, button.size.y - 30) if compact else Vector2(width - 58 - reserved, button.size.y)
		if price:
			if compact:
				art.position.x = 4
				var room := width - 35.0 - reserved
				price.text = "%d gold" % cost if room >= 70 else str(cost)
				price.position = Vector2(32, 4)
				price.size = Vector2(maxf(room, 1.0), 24)
			else:
				price.text = ItemText.price_label(item)
				text.size.y = button.size.y * 0.54
				price.position = Vector2(51, text.size.y - 2)
				price.size = Vector2(text.size.x, button.size.y - text.size.y))


func _drag(_at: Vector2, item: Dictionary, source: Control) -> Variant:
	if not screen.state.is_waiting_for_command():
		return null
	source.set_drag_preview(UiTheme.pack_drag(item, screen.state))
	return {"floor_id": int(item.get("objectId", 0)), "floor_item": item, "cell": screen.state.map.hero}


func _can_drop(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("inventory_slot") and not ItemText.is_worn_gear(data.inventory_slot) \
		and screen.state.is_waiting_for_command()


func _drop(_at: Vector2, data: Variant) -> void:
	drop_requested.emit(int(data.inventory_slot.get("objectId", 0)), int(data.get("drop_count", 0)))


func _notification(what: int) -> void:
	if what not in [NOTIFICATION_DRAG_BEGIN, NOTIFICATION_DRAG_END] or not is_inside_tree():
		return
	var style := UiTheme.inset_style()
	var held: Variant = get_viewport().gui_get_drag_data() if what == NOTIFICATION_DRAG_BEGIN else null
	manage.text = "Pick up & drop"
	if _can_drop(Vector2.ZERO, held):
		var count := int(held.get("drop_count", held.inventory_slot.get("quantity", 1)))
		manage.text = "Drop %d" % count if count > 1 else "Drop"
		style.border_color = UiTheme.TEAL
		style.bg_color = Color("153434")
	add_theme_stylebox_override("panel", style)
