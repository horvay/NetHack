class_name QuickBar
extends HBoxContainer
## The same five slots on the map and in the pack. A drop between shortcuts
## swaps them. In the pack, a click inspects or assigns instead of using.

signal choose(index: int)
signal pin_from_floor(id: int, index: int)

var screen: GameScreen
var editing := false
var buttons: Array[Button] = []
var _refresh_queued := false
var target := -1:
	set(index):
		target = index
		_queue_refresh()


func setup(game_screen: GameScreen, edit := false) -> void:
	screen = game_screen
	editing = edit
	add_theme_constant_override("separation", 6)
	for i in QuickItems.COUNT:
		var button := Button.new()
		button.name = "Quick%d" % (i + 1)
		button.custom_minimum_size = Vector2(56, 76)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_ALL if editing else Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# A turn can finish between press and release. Only use the
		# item and verb the player actually saw when they pressed.
		button.button_down.connect(func() -> void:
			button.set_meta("pressed_id", button.get_meta("quick_id"))
			button.set_meta("pressed_verb", button.get_meta("verb")))
		button.pressed.connect(_press.bind(i))
		button.gui_input.connect(_click.bind(i))
		button.set_drag_forwarding(_drag.bind(i), _can_drop.bind(i), _drop.bind(i))
		add_child(button)
		buttons.append(button)
	screen.quick_items.changed.connect(_queue_refresh)
	if App.instance:
		App.instance.settings.changed.connect(_queue_refresh)
	_refresh()


func _queue_refresh() -> void:
	if not _refresh_queued:
		_refresh_queued = true
		_refresh.call_deferred()


func _refresh() -> void:
	_refresh_queued = false
	for i in buttons.size():
		var button := buttons[i]
		var item := screen.quick_items.item_at(i)
		var action := ItemActions.primary(item, screen.state) if not item.is_empty() else {}
		var caption := QuickItems.verb(action) if not item.is_empty() else ("Choose" if target == i else "")
		var icon := ItemText.icon(item, screen.state)
		button.set_meta("quick_id", int(item.get("objectId", 0)))
		button.set_meta("verb", str(action.get("id", "")))
		button.tooltip_text = "Choose a quick item" if item.is_empty() else "%s\n%s" % [ItemText.display_name(item),
			"Click to inspect  ·  Right-click to unpin" if editing else str(action.label) + "  ·  Right-click to inspect"]
		if not editing and action.get("id") in ["zap", "throw", "fire"]:
			button.tooltip_text += "\nDrag to aim on the map"
		if Motion.key_hints() and not GamepadRouter.active:
			button.tooltip_text += "  (F%d)" % (i + 3)
		for child in button.get_children():
			button.remove_child(child)
			child.queue_free()
		var style := UiTheme.inset_style(2)
		if not item.is_empty():
			style.bg_color = UiTheme.PANEL_RAISED
			style.border_color = Color("49646a")
		if target == i:
			style.border_color = UiTheme.TEAL
			style.bg_color = Color("1c3c3d")
		button.add_theme_stylebox_override("normal", style)
		if icon:
			var art := TextureRect.new()
			art.texture = icon
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art.set_anchors_preset(Control.PRESET_CENTER)
			art.offset_left = -20
			art.offset_right = 20
			art.offset_top = -24 if int(item.get("quantity", 1)) > 1 else -30
			art.offset_bottom = 12
			art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(art)
		else:
			var mark := UiTheme.caption("+" if item.is_empty() else "?", UiTheme.INK_FAINT, 28)
			mark.set_anchors_preset(Control.PRESET_FULL_RECT)
			mark.offset_bottom = -19 if caption != "" else 0
			mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			button.add_child(mark)
		var title := UiTheme.caption(caption, UiTheme.TEAL if item.is_empty() else UiTheme.INK, 15)
		title.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		title.offset_top = -24
		title.offset_bottom = -4
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.clip_text = true
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.add_child(title)
		if Motion.key_hints() and (not GamepadRouter.active or (i == 0 and not editing)):
			var key := UiTheme.caption("LT" if GamepadRouter.active else "F%d" % (3 + i), UiTheme.GOLD_DIM.lightened(0.4), 12)
			key.position = Vector2(5, 3)
			key.add_theme_constant_override("outline_size", 4)
			button.add_child(key)
		if int(item.get("quantity", 1)) > 1:
			var count := UiTheme.caption(str(int(item.quantity)), Color.WHITE, 15)
			count.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			count.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			count.offset_left = -48
			count.offset_right = -5
			count.offset_top = 3
			count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			count.add_theme_constant_override("outline_size", 6)
			button.add_child(count)


func _press(index: int) -> void:
	var id := int(buttons[index].get_meta("pressed_id", -1))
	if id != screen.quick_items.ids[index]:
		return
	if editing:
		choose.emit(index)
	elif screen.quick_items.item_at(index).is_empty():
		screen.input_router.inspect_quick(index)
	else:
		screen.input_router.use_quick(index, id, str(buttons[index].get_meta("pressed_verb")))


func _click(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if editing:
			screen.quick_items.assign(index, 0)
		else:
			screen.input_router.inspect_quick(index)
		accept_event()


func _drag(_at: Vector2, index: int) -> Variant:
	var item := screen.quick_items.item_at(index)
	if item.is_empty() or int(buttons[index].get_meta("pressed_id", -1)) != int(item.objectId):
		return null
	buttons[index].set_drag_preview(UiTheme.drag_preview(item, screen.state))
	var data := {"quick_slot": index, "inventory_slot": item}
	var verb: String = buttons[index].get_meta("pressed_verb", "")
	if not editing and verb in ["zap", "throw", "fire"] and screen.input_router.can_use_map_actions():
		data["aim"] = verb
	return data


func _can_drop(_at: Vector2, data: Variant, index: int) -> bool:
	if data is Dictionary and data.has("floor_item"):
		if not editing:
			return PilePeek.can_take(screen, data)
		return not data.has("hud_floor") and int(data.floor_id) > 0 and data.cell == screen.state.map.hero and screen.input_router.can_use_map_actions()
	if not data is Dictionary or not data.has("inventory_slot"):
		return false
	var id := int(data.inventory_slot.get("objectId", 0))
	return screen.quick_items.ids[index] != id and not screen.quick_items.find_item(id).is_empty()


func _drop(_at: Vector2, data: Variant, index: int) -> void:
	if not editing and data.has("hud_floor"):
		screen.input_router.take_from_hud(int(data.floor_id), index)
	elif editing and data.has("floor_item"):
		pin_from_floor.emit(int(data.floor_id), index)
	else:
		screen.quick_items.assign(index, int(data.inventory_slot.get("objectId", 0)))


func _notification(what: int) -> void:
	if what not in [NOTIFICATION_DRAG_BEGIN, NOTIFICATION_DRAG_END] or not is_inside_tree():
		return
	var data: Variant = get_viewport().gui_get_drag_data() if what == NOTIFICATION_DRAG_BEGIN else null
	for i in buttons.size():
		var style := buttons[i].get_theme_stylebox("normal") as StyleBoxFlat
		if _can_drop(Vector2.ZERO, data, i):
			style.border_color = UiTheme.TEAL
			style.bg_color = Color("1c3c3d")
		elif data == null:
			_queue_refresh()
			return
