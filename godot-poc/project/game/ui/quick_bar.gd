class_name QuickBar
extends HBoxContainer
## The same five slots on the map and in the pack. A drop between shortcuts
## swaps them. In the pack, a click inspects or assigns instead of using.

signal choose(index: int)
signal pin_from_floor(id: int, index: int)

var screen: GameScreen
var editing := false
var inspected_id := 0:
	set(id):
		if inspected_id != id:
			inspected_id = id
			_queue_refresh()
var buttons: Array[Button] = []
var _refresh_queued := false
var preview_item := {}:
	set(item):
		preview_item = item
		_queue_refresh()
var target := -1:
	set(index):
		target = index
		if index < 0:
			preview_item = {}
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
	var map_keys := screen.state.is_waiting_for_command() and screen.input_router.manual_count < 0
	var show_keys := Motion.key_hints() and not GamepadRouter.active and (editing or map_keys)
	for i in buttons.size():
		var button := buttons[i]
		var item := screen.quick_items.item_at(i)
		var action := ItemActions.primary(item, screen.state) if not item.is_empty() else {}
		var spell := screen.quick_items.spell_at(i)
		var cost := screen.quick_items.spell_cost(spell)
		var quantity := int(item.get("quantity", 1))
		var show_count: bool = quantity > 1 or action.get("id") == "fire"
		var depleted := cost > 0 and cost > screen.state.status.energy()
		var caption := QuickItems.verb(action) if not item.is_empty() else ("Choose" if target == i else "")
		var icon := ItemText.icon(item, screen.state)
		# Preview only the artwork and verb. Until the player confirms,
		# the real slot stays empty and cannot be used or dragged.
		var pending := editing and target == i and item.is_empty() and spell == "" and not preview_item.is_empty()
		if pending:
			icon = ItemText.icon(preview_item, screen.state)
			caption = QuickItems.verb(ItemActions.primary(preview_item, screen.state))
		button.set_meta("quick_id", screen.quick_items.ids[i])
		button.set_meta("verb", str(action.get("id", "")))
		button.tooltip_text = "Choose a quick item" if item.is_empty() else "%s\n%s" % [ItemText.display_name(item),
			"Click to inspect  ·  Right-click to unpin" if editing else str(action.label) + "  ·  Right-click to inspect"]
		if action.get("id") == "fire":
			var equip := ItemActions.launcher_cost(item, screen.state)
			if equip != "":
				button.tooltip_text += "\n" + equip
		if spell != "":
			icon = SpellsScreen.icon_for(spell)
			caption = SpellsScreen.short_name(spell)
			var verb := "Aim" if spell in SpellsScreen.DIRECTIONAL else "Cast"
			var price := "  ·  %d Power" % cost if cost > 0 else ""
			if depleted:
				verb = "Need %d Power  ·  %d available" % [cost, screen.state.status.energy()]
				price = ""
			button.tooltip_text = ItemText.sentence(spell) + price + "\n" + ("Right-click to unpin" if editing else verb + "  ·  Right-click for spellbook")
		# The action always swaps to the alternate. The pin itself stays
		# attached to the same object for editing and persistence.
		var alternate := screen.quick_items.swap_target(action)
		if not editing and not alternate.is_empty():
			icon = ItemText.icon(alternate, screen.state)
			button.tooltip_text = "Swap to " + ItemText.card_name(alternate).to_lower() + "\nRight-click to inspect pin"
		elif editing and not alternate.is_empty() and alternate.objectId != item.objectId:
			# The editor moves the pinned object. Never label a picture
			# of the currently wielded weapon as the swap destination.
			caption = "In hand"
			button.tooltip_text = ItemText.display_name(item) + "\nSwaps to " + ItemText.card_name(alternate).to_lower() + "\nRight-click to unpin"
		if not editing and action.get("id") in ["zap", "throw", "fire"]:
			button.tooltip_text += "\nDrag to use on the map" if ItemActions.undirected_wand(item) else "\nDrag to aim on the map"
		if show_keys:
			button.tooltip_text += "  (F%d)" % (i + 3)
		for child in button.get_children():
			button.remove_child(child)
			child.queue_free()
		var style := UiTheme.inset_style(2)
		if not item.is_empty() or spell != "":
			style.bg_color = UiTheme.PANEL_RAISED
			style.border_color = Color("49646a")
		if target == i:
			style.border_color = UiTheme.TEAL
			style.bg_color = Color("1c3c3d")
		elif editing and target < 0 and inspected_id > 0 and int(item.get("objectId", 0)) == inspected_id:
			style.border_color = UiTheme.GOLD
			style.set_border_width_all(2)
		button.add_theme_stylebox_override("normal", style)
		if icon:
			var art := TextureRect.new()
			art.texture = icon
			if pending:
				art.modulate = Color(0.76, 1.0, 0.95, 0.68)
			elif depleted:
				art.modulate = Color(0.62, 0.65, 0.72, 0.7)
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			art.set_anchors_preset(Control.PRESET_CENTER)
			var narrow := editing and show_count
			art.offset_left = -21 if narrow else -20
			art.offset_right = 11 if narrow else 20
			art.offset_top = -20 if narrow else -24 if show_count else -30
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
		if show_keys:
			var key := UiTheme.keycap()
			key.name = "Shortcut"
			key.text = "F%d" % (3 + i)
			button.add_child(key)
		elif Motion.key_hints() and i == 2 and not editing and map_keys:
			# LT opens the group. Keep its badge above all five slots.
			var group := UiTheme.keycap()
			group.text = "LT   Quick items"
			group.name = "QuickGroup"
			group.add_theme_font_size_override("font_size", 15)
			group.get_theme_stylebox("normal").bg_color = Color("0a141c")
			group.get_theme_stylebox("normal").border_color = Color("967343")
			group.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE)
			group.position.y = -group.get_combined_minimum_size().y + 2
			button.add_child(group)
		if cost > 0 or show_count:
			var count := UiTheme.caption("%d Pw" % cost if cost > 0 else str(quantity), UiTheme.WARN if quantity == 1 else Color.WHITE, 15)
			if action.get("id") == "fire":
				count.add_theme_font_size_override("font_size", 18)
			elif cost > 0:
				count.add_theme_font_size_override("font_size", 13)
				count.add_theme_color_override("font_color", UiTheme.BAD if depleted else Color("9bd5ff"))
			count.set_anchors_preset(Control.PRESET_TOP_RIGHT)
			count.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			count.offset_left = -48
			count.offset_right = -5
			count.offset_top = 3
			count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			count.add_theme_constant_override("outline_size", 6)
			button.add_child(count)


func _press(index: int) -> void:
	var id: Variant = buttons[index].get_meta("pressed_id", -1)
	if not is_same(id, screen.quick_items.ids[index]):
		return
	if editing:
		choose.emit(index)
	elif id is String:
		screen.input_router.use_quick_spell(index, id)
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
	var data := {"quick_slot": index, "inventory_slot": item}
	var verb: String = buttons[index].get_meta("pressed_verb", "")
	if not editing and verb in ["zap", "throw", "fire"] and screen.input_router.can_use_map_actions():
		data["aim"] = verb
	# A full item card can hide the hero and the square behind the target.
	var compact := editing or data.has("aim")
	buttons[index].set_drag_preview(UiTheme.pack_drag(item, screen.state) if compact else UiTheme.drag_preview(item, screen.state))
	return data


func _can_drop(_at: Vector2, data: Variant, index: int) -> bool:
	if data is Dictionary and data.has("floor_item"):
		if not editing:
			return PilePeek.can_take(screen, data)
		return not data.has("hud_floor") and int(data.floor_id) > 0 and data.cell == screen.state.map.hero and screen.input_router.can_use_map_actions()
	if not data is Dictionary or not data.has("inventory_slot"):
		return false
	var id := int(data.inventory_slot.get("objectId", 0))
	return not is_same(screen.quick_items.ids[index], id) and not screen.quick_items.find_item(id).is_empty()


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
