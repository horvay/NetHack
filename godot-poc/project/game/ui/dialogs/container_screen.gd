class_name ContainerScreen
extends ModalCard
## A container (or the floor under the hero) and your pack side by side.
## Select items on either side and move them across (double-click moves one
## at once, or drag rows to the other pane: a selected row carries the whole
## selection). A container moves one stack or several by one direct
## transfer (one turn); the floor moves one by a direct ground transfer and
## several through NetHack's own , or D in one turn, the rows picked by
## objectId. A count on a floor row uses a counted NetHack selection.

const ROW_HEIGHT := 50

var screen: GameScreen
var container: Dictionary = {}
var session_id := ""
var contents: Array = []
var _left: VBoxContainer
var _right: VBoxContainer
var _heading_counts := {}
var _load_label: Label
var _amounts := {}
var _can_split := false
var _instructions := ""
var _start_in_pack := false
var _row_focus: VBoxContainer
var _row_index := 0
var _row_capacity := 5
var _classic_button: Button
var _status: Label
var _move_out: Button
var _move_in: Button
var _selected_out: Dictionary = {}
var _selected_in: Dictionary = {}
var _queue: Array[Dictionary] = []
var _busy := false
## Pane frames by the move that drops into them, lit up during a drag.
var _frames := {}
## "container", or "ground" for the floor under the hero.
var source := "container"
## The two moves: out of the container/floor into the pack, and back.
var OUT := "container-to-inventory"
var IN := "inventory-to-container"
var _cell := Vector2i(-1, -1)
var _current := {}
var _take_all_button: Button
var _receiving: VBoxContainer
var _before_move := {}


## The floor under the hero and the pack (Electron's ground-items panel).
func setup_ground(game_screen: GameScreen, lighten_load := false) -> void:
	_start_in_pack = lighten_load
	source = "ground"
	OUT = "ground-to-inventory"
	IN = "inventory-to-ground"
	_cell = game_screen.state.map.hero
	setup(game_screen, {"displayName": "floor"}, {"items": game_screen.state.map.pile(_cell)}, "")
	game_screen.state.pile_changed.connect(func(cell: Vector2i) -> void:
		if cell == _cell:
			_apply_snapshot({"items": screen.state.map.pile(_cell)}))


## container: {objectId, displayName}; snapshot: shim_container_contents_snapshot
func setup(game_screen: GameScreen, p_container: Dictionary, snapshot: Dictionary, p_session: String) -> void:
	screen = game_screen
	# NetHack's questions during a move hide this screen instead of closing it.
	set_meta("keep_under_requests", true)
	container = p_container
	session_id = p_session
	card_width = minf(1240, screen.get_viewport().get_visible_rect().size.x - 48)
	# Room for all items on one side. Keep the targets still during a move.
	_row_capacity = clampi(snapshot.get("items", []).size() + screen.state.inventory.size(), 5, 9)
	var name := str(container.get("displayName", "container"))
	var heading := "Pick up and drop" if source == "ground" else name.substr(0, 1).to_upper() + name.substr(1)
	set_title("Drop from your pack" if _start_in_pack else heading)
	# Older cores only understand whole stacks and silently ignore extra
	# fields. Offer counts only when the snapshot advertises support.
	_can_split = source == "ground" or snapshot.get("supportsItemCounts", false)
	var panes := HBoxContainer.new()
	panes.add_theme_constant_override("separation", 18)
	panes.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(panes)
	_left = _pane(panes, "At your feet" if source == "ground" else "Contents", IN)
	_right = _pane(panes, "Your pack", OUT)
	_status = UiTheme.caption("", UiTheme.INK_DIM, 17)
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(_status)
	_move_out = add_footer_button(_verb_out(), _take_selected, true)
	UiTheme.accent_button(_move_out, UiTheme.TEAL)
	_take_all_button = add_footer_button("Pick up all" if source == "ground" else "Take all", _take_all)
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(space)
	_move_in = add_footer_button(_verb_in(), _put_selected, true)
	_classic_button = add_footer_button("Pickup menu…" if source == "ground" else "Loot menu…", _classic)
	if source == "container":
		_classic_button.tooltip_text = "Reopen this container with NetHack’s full loot menu."
	var close_button := add_footer_button("Close  Esc", close)
	set_meta("safe_focus", close_button)
	resized.connect(_fit)
	screen.state.container_contents.connect(_on_contents)
	screen.state.inventory_changed.connect(_on_world_changed)
	# Dropping a heavy load can change capacity after the last item row.
	screen.state.status_changed.connect(_refresh_load)
	screen.state.pile_changed.connect(func(_cell: Vector2i) -> void: _on_world_changed())
	screen.state.direct_result.connect(_on_result)
	screen.state.request_changed.connect(func(_r: Dictionary) -> void: _next())
	# Questions NetHack asked during a batch, and the player's No.
	screen.state.question_answered.connect(func(query: String, key: String) -> void:
		if not _batch_check.is_empty() and key in ["n", "q", char(27)]:
			(_batch_check.declined as Array).append(query)
			if key != "n":
				_batch_check["stopped"] = true)  # q / Esc stops the whole pickup
	_apply_snapshot(snapshot)


func _ready() -> void:
	super()
	_fit()
	get_viewport().gui_focus_changed.connect(_focus_hints)
	var pad := screen.get_node_or_null("GamepadRouter") as GamepadRouter
	if pad:
		pad.pad_mode_changed.connect(func(_pad: bool) -> void: _focus_hints(get_viewport().gui_get_focus_owner()))
	if GamepadRouter.active:
		_row_focus = _right if _start_in_pack else _left
	_focus_hints(null)


func _focus_hints(focused: Control) -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	var text := "Drag or double-click to move. Click to select."
	if not _can_split:
		text += " Use the Loot menu for smaller amounts."
	if GamepadRouter.active:
		text = "D-pad  Browse    ·    A  Choose"
		if focused is ItemRow and focused.get_parent() in [_left, _right]:
			_row_focus = focused.get_parent()
			_row_index = focused.get_index()
			var taking := _row_focus == _left
			var verb := _verb_out() if taking else _verb_in()
			var marked := _selected_out if taking else _selected_in
			var selection := marked if marked.has(int(focused.item.objectId)) else {}
			text = "D-pad  Browse    ·    A  Select    ·    X  " + _move_label(verb, selection)
			if focused.quantity_spin.visible:
				text += "    ·    LB −   RB +   Amount"
	if _status.text == _instructions or _status.text.is_empty():
		_status.text = text
	_instructions = text


func _fit() -> void:
	var view := get_viewport_rect().size
	card_width = minf(1240, view.x - 48)
	card.custom_minimum_size = Vector2(card_width, minf(240 + _row_capacity * (ROW_HEIGHT + 4), view.y - 48))
	title_label.custom_minimum_size.x = card_width - 40
	card.reset_size()


## The frame, rows and empty space are all real drop targets.
func _pane(parent: HBoxContainer, title: String, drops: String) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(column)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 10)
	column.add_child(heading)
	var art := TextureRect.new()
	art.custom_minimum_size = Vector2(34, 34)
	if drops == IN and source != "ground":
		art.texture = ItemText.icon(container, screen.state)
	else:
		art.texture = TileResolver.shared().texture("pickup-action-icon" if drops == IN else "inventory-action-icon")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	heading.add_child(art)
	heading.add_child(UiTheme.section(title))
	if drops == OUT:
		_load_label = UiTheme.caption("", UiTheme.WARN)
		heading.add_child(_load_label)
	var number := UiTheme.caption("")
	number.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	heading.add_child(number)
	_heading_counts[drops] = number
	var frame := PanelContainer.new()
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel", UiTheme.inset_style(8))
	frame.set_drag_forwarding(Callable(), _can_drop.bind(drops), _drop)
	_frames[drops] = frame
	column.add_child(frame)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.set_drag_forwarding(Callable(), _can_drop.bind(drops), _drop)
	frame.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	list.set_drag_forwarding(Callable(), _can_drop.bind(drops), _drop)
	scroll.add_child(list)
	return list


func _apply_snapshot(snapshot: Dictionary) -> void:
	contents = snapshot.get("items", [])
	_render()


func _on_contents(snapshot: Dictionary) -> void:
	var box: Dictionary = snapshot.get("container", {})
	if int(box.get("objectId", -1)) == int(container.get("objectId", -2)):
		_apply_snapshot(snapshot)


## The pack or the floor changed: a stolen or destroyed container closes the
## screen (the next move would only be refused).
func _on_world_changed() -> void:
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	if not _busy and not _container_exists():
		_container_gone()
		return
	_render()


func _verb_out() -> String:
	return "Pick up" if source == "ground" else "Take out"


func _verb_in() -> String:
	return "Drop" if source == "ground" else "Put in"


var _render_queued := false
## Rows rebuilt so far (tests check a move costs one or two).
var renders := 0


## Redraws once at the end of the frame: one move brings a burst of
## updates (the pack, the pile, the confirmation, the prompt), and
## rebuilding every row for each was a visible hitch.
func _render() -> void:
	if not _render_queued:
		_render_queued = true
		_render_now.call_deferred()


func _refresh_load() -> void:
	_load_label.text = screen.state.status.encumbrance()


func _render_now() -> void:
	_render_queued = false
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	renders += 1
	_refresh_load()
	_fill(_left, contents, _selected_out, OUT)
	# (A carried container isn't offered for putting into itself.)
	var box_id := int(container.get("objectId", -1)) if source == "container" else -1
	# A container takes wielded, alternate and quivered things (NetHack
	# unwields them); worn armor and accessories stay on.
	var offered := screen.state.inventory.filter(func(i: Dictionary) -> bool:
		return int(i.get("objectId", 0)) != box_id and not (ItemText.is_worn_gear(i) if source == "container" else ItemText.is_worn(i)))
	_fill(_right, offered, _selected_in, IN)
	if contents.is_empty():
		_empty(_left, GamepadRouter.hint("Drag here to drop an item." if source == "ground" else "Drag an item here to put it inside.", "Nothing here."))
	if offered.is_empty():
		var carrying := screen.state.inventory.any(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) != box_id)
		_empty(_right, "Remove equipped gear to move it." if carrying else GamepadRouter.hint("Drag an item here to take it.", "Empty pack."))
	_refresh_actions()
	if _receiving and not _busy and _queue.is_empty() and screen.state.is_waiting_for_command():
		_reveal_delivery(_receiving, offered if _receiving == _right else contents)
		_receiving = null
		_before_move.clear()
	# The native turn rebuilds all rows. Stay in the same pane so the
	# next press can never send the item straight back.
	if _start_in_pack:
		# Focus the pack once. No check mark or transfer until the player
		# picks a stack. An empty pack keeps Close as the safe choice.
		_start_in_pack = false
		if not offered.is_empty() and is_visible_in_tree():
			_right.get_child(0).grab_focus()
	elif GamepadRouter.active and _row_focus and not _busy and is_visible_in_tree():
		var row := _row_focus.get_child(mini(_row_index, _row_focus.get_child_count() - 1))
		if row is ItemRow:
			row.grab_focus()
		else:
			get_meta("safe_focus").grab_focus()


## Splits and merges can change the object ID. Scroll to an actual
## increase in the receiving list, without changing focus or selection.
func _reveal_delivery(list: VBoxContainer, items: Array) -> void:
	for i in items.size():
		var item: Dictionary = items[i]
		var id := int(item.get("objectId", 0))
		if id <= 0 or int(item.get("quantity", 1)) <= int(_before_move.get(id, 0)):
			continue
		# The new rows need a layout pass before their bounds are usable.
		await get_tree().process_frame
		if is_inside_tree() and not is_queued_for_deletion() and i < list.get_child_count():
			var scroll := list.get_parent() as ScrollContainer
			scroll.ensure_control_visible(list.get_child(i))
		return


func _empty(list: VBoxContainer, hint: String) -> void:
	var text := UiTheme.caption(hint, UiTheme.INK_DIM, 18)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.custom_minimum_size.y = 104
	list.add_child(text)


func _refresh_actions() -> void:
	_move_out.disabled = _selected_out.is_empty() or _busy
	_take_all_button.disabled = contents.is_empty() or _busy
	_move_in.disabled = _selected_in.is_empty() or _busy
	_classic_button.disabled = _busy or (source == "ground" and contents.is_empty())
	_move_out.text = _move_label(_verb_out(), _selected_out)
	_move_in.text = _move_label(_verb_in(), _selected_in)
	# X can move the focused row directly. These two footer buttons
	# operate on the checked rows in their respective panes.
	if GamepadRouter.active:
		if _selected_out.is_empty():
			_move_out.text = "Pick up marked" if source == "ground" else "Take marked"
		if _selected_in.is_empty():
			_move_in.text = "Drop marked" if source == "ground" else "Store marked"
	_count_heading(OUT, _right, _selected_in)
	_count_heading(IN, _left, _selected_out)
	if _status.text.is_empty():
		_status.text = _instructions
	_status.add_theme_color_override("font_color", UiTheme.INK_DIM if _status.text == _instructions else UiTheme.WARN)


func _move_label(verb: String, selection: Dictionary) -> String:
	if selection.size() > 1:
		return "%s %d stacks" % [verb, selection.size()]
	if selection.size() == 1 and _amounts.has(selection.keys()[0]):
		return "%s %d" % [verb, _amounts[selection.keys()[0]]]
	return verb


func _count_heading(side: String, list: VBoxContainer, selection: Dictionary) -> void:
	var count := list.get_child_count() if list.get_child_count() > 0 and list.get_child(0) is ItemRow else 0
	var number: Label = _heading_counts[side]
	number.text = "%d selected" % selection.size() if not selection.is_empty() else "%d %s" % [count, "stack" if count == 1 else "stacks"]
	number.add_theme_color_override("font_color", UiTheme.TEAL if not selection.is_empty() else UiTheme.INK_DIM)


func _fill(list: VBoxContainer, items: Array, selected: Dictionary, direction: String) -> void:
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()
	# Items that moved away are no longer selectable.
	var present := items.map(func(i: Dictionary) -> int: return int(i.get("objectId", 0)))
	for id in selected.keys():
		if not present.has(id):
			selected.erase(id)
			_amounts.erase(id)
	for item in items:
		var id := int(item.get("objectId", 0))
		var row := ItemRow.new()
		if item.has("selector"):
			row.setup_item(item, screen.state)
		else:
			var entry: Dictionary = item.duplicate()
			entry["text"] = ItemText.display_name(item)
			row.setup_menu_entry(entry)
		row.tooltip_text = ItemText.display_name(item)
		row.custom_minimum_size = Vector2(0, ROW_HEIGHT)
		row.wrap_name()
		row.mouse_default_cursor_shape = Control.CURSOR_DRAG
		row.set_checkable(true)
		row.selected = selected.has(id)
		row.disabled = _busy
		var quantity := int(item.get("quantity", 1))
		if int(_amounts.get(id, 0)) >= quantity:
			_amounts.erase(id)
		if _can_split and quantity > 1:
			row.always_show_quantity = true
			row.set_stack(quantity)
			row.quantity_spin.value = int(_amounts.get(id, quantity))
			row.quantity_spin.value_changed.connect(func(amount: int) -> void:
				if amount < quantity:
					_amounts[id] = amount
				else:
					_amounts.erase(id)
				selected[id] = true
				row.selected = true
				_refresh_actions()
				if row.has_focus():
					_focus_hints(row))
		row.pressed.connect(func() -> void:
			if not _busy:
				_toggle(row, selected, id))
		row.set_drag_forwarding(_drag_rows.bind(item, direction, id, selected), _can_drop.bind(_other(direction)), _drop)
		row.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventJoypadButton and event.pressed and not _busy:
				if event.button_index == JOY_BUTTON_X:
					_transfer(direction, selected.keys() if selected.has(id) else [id])
					row.accept_event()
				elif row.quantity_spin.visible and event.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
					row.quantity_spin.value += -1 if event.button_index == JOY_BUTTON_LEFT_SHOULDER else 1
					row.accept_event()
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.double_click and event.pressed and not _busy:
				_transfer(direction, [id])
				row.accept_event())
		list.add_child(row)


func _toggle(row: ItemRow, selected: Dictionary, id: int) -> void:
	if selected.has(id):
		selected.erase(id)
	else:
		selected[id] = true
	row.selected = selected.has(id)
	_refresh_actions()
	if row.has_focus():
		_focus_hints(row)


func _other(direction: String) -> String:
	return IN if direction == OUT else OUT


## Dragging a row carries it, or the whole selection when it is selected.
func _drag_rows(_at: Vector2, item: Dictionary, direction: String, id: int, selected: Dictionary) -> Variant:
	if _busy:
		return null
	var ids: Array = selected.keys() if selected.has(id) else [id]
	var label := ""
	if ids.size() == 1 and _amounts.has(id):
		label = "%d of %s" % [_amounts[id], ItemText.short_name(item)]
	set_drag_preview(UiTheme.drag_preview(item, screen.state, ids.size(), label))
	return {"nh_container_move": direction, "ids": ids}


func _can_drop(_at: Vector2, data: Variant, drops: String) -> bool:
	return data is Dictionary and str(data.get("nh_container_move", "")) == drops and not _busy


func _drop(_at: Vector2, data: Variant) -> void:
	_transfer(str(data.nh_container_move), data.ids)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN or what == NOTIFICATION_DRAG_END:
		var data: Variant = get_viewport().gui_get_drag_data() if what == NOTIFICATION_DRAG_BEGIN else null
		for drops in _frames:
			var lit: bool = data is Dictionary and str(data.get("nh_container_move", "")) == drops
			var style := (_frames[drops] as PanelContainer).get_theme_stylebox("panel") as StyleBoxFlat
			style.border_color = UiTheme.TEAL if lit else Color("32444d")
			style.bg_color = Color("133334") if lit else UiTheme.WELL


func _take_selected() -> void:
	_transfer(OUT, _selected_out.keys())


func _put_selected() -> void:
	_transfer(IN, _selected_in.keys())


func _take_all() -> void:
	_transfer(OUT, contents.map(func(item: Dictionary) -> int: return int(item.get("objectId", 0))), true)


func _transfer(direction: String, ids: Array, take_all := false) -> void:
	if _busy or ids.is_empty() or not screen.state.is_waiting_for_command():
		return
	_receiving = _right if direction == OUT else _left
	_before_move.clear()
	for item in screen.state.inventory if direction == OUT else contents:
		_before_move[int(item.get("objectId", 0))] = int(item.get("quantity", 1))
	var selected := _selected_out if direction == OUT else _selected_in
	var amounts := {}
	for id in ids:
		selected.erase(id)
		if not take_all and _amounts.has(id):
			amounts[id] = _amounts[id]
		_amounts.erase(id)
	if source == "ground" and (ids.size() > 1 or not amounts.is_empty()):
		_batch(direction, ids, amounts)
		return
	# A carried or open container moves a whole group in the same
	# interaction. Reopening it could cause another cursed bag roll.
	if source == "ground":
		_queue.append({"direction": direction, "item_id": ids[0]})
	else:
		# An explicit amount on any row requires a positive count on
		# every selected row, in selection order, including whole stacks.
		var counts := {}
		if not amounts.is_empty():
			for item in contents if direction == OUT else screen.state.inventory:
				var id := int(item.get("objectId", 0))
				counts[id] = int(amounts.get(id, item.get("quantity", 1)))
		# The native transfer holds up to 257 object IDs per request.
		for start in range(0, ids.size(), 257):
			var part: Array = ids.slice(start, start + 257)
			var quantities: Array = []
			if not amounts.is_empty():
				quantities = part.map(func(id: int) -> int: return counts.get(id, 0))
			_queue.append({"direction": direction, "item_id": part[0], "more_ids": part.slice(1), "counts": quantities})
	_next()


## A single floor stack is auto-selected by NetHack. In that case
## put the count before the command, never after the skipped menu.
func _batch(direction: String, ids: Array, amounts: Dictionary) -> void:
	var first := "," if direction == OUT else "D"
	var steps: Array = [{"kind": "menu", "pick_ids": ids, "amounts": amounts}]
	if direction == OUT and contents.size() == 1 and amounts.has(ids[0]):
		first = screen.state.count_prefix(int(amounts[ids[0]])) + ","
		steps.clear()
	var remaining := {}
	for item in contents if direction == OUT else screen.state.inventory:
		var id := int(item.get("objectId", 0))
		if amounts.has(id):
			remaining[id] = int(item.get("quantity", 1)) - int(amounts[id])
	_busy = true
	_batch_check = {"direction": direction, "ids": ids, "remaining": remaining, "serial": screen.state.messages.serial, "declined": []}
	_status.text = "Moving…"
	_render()
	if not screen.input_router.send_sequence(first, steps, _batch_done, _batch_ended):
		_batch_ended(false)


## However the batch ended; not ok = NetHack's menus didn't offer what we
## asked for, or a question took it elsewhere: nothing assumed moved.
func _batch_ended(ok: bool) -> void:
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	_busy = false
	if not ok:
		_batch_check = {}
		_status.text = "Move cancelled. Check the remaining items."
	_render()
	# Moves queued meanwhile (a double-click, letters + Enter) start now.
	_next()


func _batch_done() -> void:
	if not is_instance_valid(self) or is_queued_for_deletion():
		return
	_busy = false
	_status.text = ""
	# The floor pane follows the bridge's pile snapshots (sent whenever the
	# hero's square changes, emptied included): nothing is assumed moved.
	_check_batch()
	_render()


## What a batch asked for against what NetHack did. When something stayed
## behind, NetHack's own words for that turn say why ("You cannot reach the
## floor.", "Your knapsack cannot accommodate any more items."). Runs when
## the pile (floor) or the container's snapshot is current.
var _batch_check := {}


func _check_batch() -> void:
	if _batch_check.is_empty():
		return
	var asked: Array = _batch_check.ids
	var moving_out: bool = _batch_check.direction == OUT
	var remaining: Dictionary = _batch_check.remaining
	var left := []
	for item in contents if moving_out else screen.state.inventory:
		var id := int(item.get("objectId", 0))
		if asked.has(id) and int(item.get("quantity", 1)) > int(remaining.get(id, 0)):
			left.append(id)
	if not left.is_empty():
		var moved := "%d of %d moved. " % [asked.size() - left.size(), asked.size()]
		var parts: Array[String] = []
		# Each No to NetHack's question ("much trouble lifting a +0 splint
		# mail. Continue?"), by item.
		var declined: Array = _batch_check.declined
		var names: Array[String] = []
		var item_in := RegEx.create_from_string("(?i)(?:lifting|removing) (.+?)\\.?\\s+continue\\?")
		for query in declined:
			var m := item_in.search(str(query))
			names.append(m.get_string(1) if m else "one")
		# The same item declined twice is grouped: "2 × +0 splint mail".
		var counted := {}
		for name in names:
			counted[name] = int(counted.get(name, 0)) + 1
		names.clear()
		for name in counted:
			# "2 × +0 splint mail", not "a +0 splint mail ×2".
			var bare := RegEx.create_from_string("^(?i)(a|an|the) ").sub(str(name), "")
			names.append(name if counted[name] == 1 else "%d × %s" % [counted[name], bare])
		if not names.is_empty():
			var listed := names[0] if names.size() == 1 else ", ".join(names.slice(0, names.size() - 1)) + " and " + names[-1]
			parts.append("You chose to leave %s." % listed)
		# Anything else NetHack kept without asking: its own reason.
		if left.size() > declined.size() and _batch_check.get("stopped", false):
			# The player stopped the pickup there: NetHack didn't refuse the rest.
			var rest := left.size() - declined.size()
			parts.append("You stopped there; %d more left." % rest)
		elif left.size() > declined.size():
			var said: Array = screen.state.messages.entries.filter(func(e: Dictionary) -> bool: return int(e.get("serial", 0)) > int(_batch_check.serial) and not e.get("note", false))
			var refusal := RegEx.create_from_string("(?i)cannot|can't|could not|not enough|no room|knapsack|reach|too heavy|you have no free")
			var reasons := said.filter(func(e: Dictionary) -> bool: return refusal.search(str(e.text)) != null)
			var words := " ".join((reasons if not reasons.is_empty() or not names.is_empty() else said.slice(maxi(0, said.size() - 1))).map(func(e: Dictionary) -> String: return str(e.text)))
			parts.append(words if words != "" else "NetHack kept the rest.")
		_status.text = moved + " ".join(parts)
	_batch_check = {}


func _next() -> void:
	if _busy or _queue.is_empty():
		_render()
		return
	if not screen.state.is_waiting_for_command():
		# A NetHack question interrupted us: wait for the command prompt.
		_render()
		return
	var move: Dictionary = _queue.pop_front()
	_current = move
	_sent_serial = screen.state.messages.serial
	_busy = true
	_status.text = "Moving…"
	if source == "ground":
		screen.session.send_ground_transfer(move.direction, int(move.item_id), _cell)
	else:
		screen.session.send_container_transfer(move.direction, int(container.get("objectId", 0)),
			int(move.item_id), session_id, move.more_ids, move.counts)
	_render()


## The message serial when the current move was sent: NetHack's own words
## for that turn come after it.
var _sent_serial := 0


## What NetHack said since the current move was sent.
func _said_since_sent() -> String:
	var said: Array = screen.state.messages.entries.filter(func(e: Dictionary) -> bool: return int(e.get("serial", 0)) > _sent_serial and not e.get("note", false))
	return " ".join(said.map(func(e: Dictionary) -> String: return str(e.text)))


## The container was destroyed (a bag of holding blown up by what went in)
## or taken away: nothing left to show.
var _gone := false


func _container_gone() -> void:
	# (The pack, the pile and the result can each report it: once.)
	if _gone:
		return
	_gone = true
	var said := _said_since_sent()
	close()
	# NetHack's own words are already in the feed; say something only when
	# it said nothing (a bag stolen during the monsters' turn).
	if said == "":
		screen.hud.feed.flash_notice("The %s is gone." % str(container.get("displayName", "container")).to_lower())


func _container_exists() -> bool:
	if source != "container":
		return true
	var id := int(container.get("objectId", -1))
	return screen.state.inventory.any(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == id) \
		or screen.state.map.pile(screen.state.map.hero).any(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == id)


func _on_result(family: String, stage: String, event: Dictionary) -> void:
	if family != ("ground_transfer" if source == "ground" else "container_transfer") or not (stage in ["confirmed", "rejected"]) or not _busy:
		return
	if event.has("containerId") and int(event.containerId) != int(container.get("objectId", 0)):
		return
	_busy = false
	var why := str(event.get("reason", "")).to_lower()
	if source == "container" and (why.contains("container is gone") or why.contains("no longer at the hero's square or in the pack")):
		_queue.clear()
		_container_gone()
		return
	if stage == "rejected":
		var reason := why
		_queue.clear()
		# The direct path refuses shops and heavy loads; NetHack's own
		# commands handle both (and dropping is the way out of Overtaxed).
		if source == "ground" and not _current.is_empty() and RegEx.create_from_string("shop|unpaid|sale|carry|capacity|too much|burden|encumbrance|overtax|overload").search(reason) != null:
			var move := _current
			close()
			screen.hud.feed.flash_notice("NetHack's own menu takes it from here.")
			if move.direction == OUT:
				screen.input_router.send_command.call_deferred(",")
			else:
				for item in screen.state.inventory:
					if int(item.get("objectId", 0)) == int(move.item_id):
						screen.input_router.send_item_command.call_deferred("d" + char(int(item.get("selector", 0))))
			return
		_status.text = _explain(str(event.get("reason", "")))
	else:
		_status.text = ""
		# Several stacks, some kept back: "2 of 3 moved; <why>".
		var partial := RegEx.create_from_string("^(\\d+) of (\\d+) moved; (.*)$").search(str(event.get("reason", "")))
		if partial:
			_status.text = "%s of %s moved. %s" % [partial.get_string(1), partial.get_string(2), _explain(partial.get_string(3))]
		# The bridge sends no pile snapshot once the floor is empty: drop
		# the picked-up stack here (a later snapshot overrides this).
		if source == "ground" and not _current.is_empty() and _current.direction == OUT:
			var gone := int(_current.item_id)
			contents = contents.filter(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) != gone)
			screen.state.map.set_pile(_cell, contents)
			screen.state.pile_changed.emit(_cell)
	_next.call_deferred()


## A refusal for the status line: NetHack's own words when NetHack itself
## said no ("You cannot fit the large box into the sack."), else the
## bridge's reason in plain words.
func _explain(reason: String) -> String:
	var r := reason.to_lower()
	if r.contains("nethack did not move") or r.contains("nethack stopped"):
		var said := _said_since_sent()
		if said != "":
			return said
	return refusal_sentence(reason)


## The bridge's refusal reasons as plain sentences.
static func refusal_sentence(reason: String) -> String:
	var r := reason.to_lower()
	if r.contains("encumbrance"):
		return "Carrying that would slow you down. Use the Loot menu to take it anyway."
	if r.contains("knapsack"):
		return "Your pack is full."
	if r.contains("became confused"):
		return "You're confused now: open it again (NetHack's own menu)."
	if r.contains("carry") or r.contains("capacity") or r.contains("too much"):
		return "You can't carry that much more."
	if r.contains("artifact") or r.contains("cockatrice") or r.contains("normal nethack loot flow"):
		return "Use the Loot menu for that item."
	if r.contains("no longer has that many"):
		return "The amount changed. Choose a smaller quantity."
	if r.contains("no longer") or r.contains("stale"):
		return "That item isn't there any more."
	if r.contains("locked"):
		return "It's locked."
	if r.contains("shop") or r.contains("unpaid") or r.contains("for sale"):
		return "Use the Loot menu for shop goods."
	if r.contains("cannot") or r.contains("can't"):
		return "You can't do that right now."
	return "NetHack refused." if reason == "" else ItemText.sentence(reason) + "."


func _classic() -> void:
	close()
	if source == "ground":
		screen.input_router.send_command(",")
	else:
		screen.dialogs.want_native_loot()
		screen.dialogs.open_natively(container)



func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit and is_ancestor_of(focused):
		return false
	# A pack letter toggles that row, as in NetHack's menus.
	var typed := InputRouter.key_to_nethack(event)
	if typed.length() == 1 and typed.unicode_at(0) > 32 and typed.unicode_at(0) < 127 and not event.ctrl_pressed:
		for row in _right.get_children():
			if row is ItemRow and char(int(row.item.get("selector", 0))) == typed:
				if not _busy:
					_toggle(row, _selected_in, int(row.item.objectId))
				return true
	# Enter moves the selection unless a button has focus (then it presses it).
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER] and (not (focused is Button) or (focused == get_meta("safe_focus") and (not _selected_in.is_empty() or not _selected_out.is_empty()))):
		if _busy:
			return true
		if not _selected_out.is_empty():
			_take_selected()
		elif not _selected_in.is_empty():
			_put_selected()
		return true
	return false
