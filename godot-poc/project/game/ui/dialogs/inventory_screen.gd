class_name InventoryScreen
extends Control
## One workspace for the pack, worn gear, the floor, and quick items.
## Only a real command changes game state. Dragging to a shortcut is local.

signal closed

const CATEGORIES := [
	["all", "All"], ["equipped", "Equipped"], ["weapons", "Weapons"], ["armor", "Armor"],
	["consumables", "Supplies"], ["food", "Food"], ["magic", "Magic"], ["tools", "Tools"], ["gems", "Gems & stones"], ["other", "Other"],
]

var screen: GameScreen
var category := "all"
var selected: Dictionary = {}
var selected_slot := ""
var reading_lore := ""
var gear: GearBoard
var quick_bar: QuickBar
var floor_strip: PackFloor
var _grid: GridContainer
var _pack: ScrollContainer
var _detail: VBoxContainer
var _item_header := HBoxContainer.new()
var _detail_scroll: ScrollContainer
var _slots: Array[InventorySlot] = []
var _count_spin: StackAmount
var _card: PanelContainer
var _outer: VBoxContainer
var _search: LineEdit
var _popup: PanelContainer
var _filter: OptionButton
var _status: Label
var _facts: Label
var _bill: Button
var _close_button := Button.new()
var _stats: Button
var _left: VBoxContainer
var _right: PanelContainer
var _pick_quick := -1:
	set(index):
		_pick_quick = index
		quick_bar.target = index
var _last_pin_ms := -1000
var _closing := false
var _queued := false
var _drag_hint := ""
var _last_message := ""
var _last_hp := 0
var _drag_pointer := Vector2.ZERO
var _swap_target: InventorySlot
var _swap_preview: Control
var _edge_time := 0.0
var _scroll_direction := 0
var _scroll_remainder := 0.0


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	set_meta("keep_under_requests", true)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = UiTheme.theme()
	var dim := ColorRect.new()
	dim.color = Color("02080bce")
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	_card = PanelContainer.new()
	center.add_child(_card)
	_outer = VBoxContainer.new()
	_card.add_child(_outer)
	_outer.add_child(_build_header())
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	_outer.add_child(row)
	_left = VBoxContainer.new()
	row.add_child(_left)
	var heading := HBoxContainer.new()
	_left.add_child(heading)
	var on_you := UiTheme.section("Equipment")
	on_you.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(on_you)
	_stats = Button.new()
	_stats.text = "Attributes"
	_stats.pressed.connect(_show_stats)
	heading.add_child(_stats)
	gear = GearBoard.new()
	gear.setup(screen)
	gear.slot_chosen.connect(_choose_slot)
	gear.equip_requested.connect(_equip)
	gear.equip_from_floor.connect(_take)
	gear.hint_changed.connect(_hint)
	_left.add_child(gear)
	_left.add_child(UiTheme.section("Quick items"))
	quick_bar = QuickBar.new()
	quick_bar.setup(screen, true)
	quick_bar.choose.connect(choose_quick)
	quick_bar.pin_from_floor.connect(func(id: int, index: int) -> void: _take(id, "", index))
	_left.add_child(quick_bar)
	row.add_child(_build_pack())
	_right = PanelContainer.new()
	_right.add_theme_stylebox_override("panel", UiTheme.inset_style(14))
	row.add_child(_right)
	# Always keep the selected item's identity above its scrolling actions.
	var inspector := VBoxContainer.new()
	_right.add_child(inspector)
	inspector.add_child(_item_header)
	_detail_scroll = ScrollContainer.new()
	_detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_detail_scroll.follow_focus = true
	inspector.add_child(_detail_scroll)
	_detail = VBoxContainer.new()
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail.add_theme_constant_override("separation", 9)
	_detail_scroll.add_child(_detail)
	_status = UiTheme.caption("")
	_status.clip_text = true
	_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_status.mouse_filter = Control.MOUSE_FILTER_PASS
	_outer.add_child(_status)
	_hint("")
	_last_hp = screen.state.status.hp()
	screen.state.inventory_changed.connect(_queue_rebuild)
	screen.state.message_added.connect(_on_message)
	screen.state.command_refused.connect(_notice)
	screen.state.status_changed.connect(_check_health)
	screen.state.hero_moved.connect(func(_from: Vector2i, _to: Vector2i) -> void: close())
	screen.state.level_changed.connect(func(_depth: int) -> void: close())
	screen.quick_items.changed.connect(_quick_changed)
	resized.connect(_fit)
	_fit()
	_rebuild()


func _build_header() -> Control:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	var title := UiTheme.section("Inventory")
	title.add_theme_font_size_override("font_size", 32)
	header.add_child(title)
	_facts = UiTheme.caption("")
	_facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_facts.clip_text = true
	_facts.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	header.add_child(_facts)
	_bill = Button.new()
	_bill.name = "BillButton"
	_bill.visible = false
	_bill.pressed.connect(func() -> void:
		if screen.state.is_waiting_for_command():
			close()
			screen.input_router.send_sequence("I", [{"kind": "menu", "keys": "u"}]))
	UiTheme.accent_button(_bill)
	header.add_child(_bill)
	_close_button.text = GamepadRouter.hint("Close  Esc", "Close  B")
	_close_button.custom_minimum_size = Vector2(112, 42)
	_close_button.pressed.connect(close)
	header.add_child(_close_button)
	set_meta("safe_focus", _close_button)
	return header


func _build_pack() -> Control:
	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 9)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	middle.add_child(tools)
	_search = LineEdit.new()
	_search.placeholder_text = "Search pack…"
	_search.tooltip_text = "Find items by name or description   ·   Ctrl+F"
	_search.clear_button_enabled = true
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.custom_minimum_size = Vector2(90, 40)
	_search.text_changed.connect(_filter_changed.unbind(1))
	tools.add_child(_search)
	_filter = OptionButton.new()
	_filter.fit_to_longest_item = false
	_filter.custom_minimum_size = Vector2(164, 40)
	_filter.item_selected.connect(func(index: int) -> void:
		category = _filter.get_item_metadata(index)
		_filter_changed())
	tools.add_child(_filter)
	var backing := PanelContainer.new()
	backing.name = "PackDrop"
	backing.size_flags_vertical = Control.SIZE_EXPAND_FILL
	backing.add_theme_stylebox_override("panel", UiTheme.inset_style(8))
	middle.add_child(backing)
	_pack = ScrollContainer.new()
	_pack.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_pack.follow_focus = true
	backing.add_child(_pack)
	_grid = GridContainer.new()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 7)
	_grid.add_theme_constant_override("v_separation", 7)
	_pack.add_child(_grid)
	_pack.resized.connect(_fit_pack_rows)
	for surface in [backing, _pack, _grid]:
		surface.set_drag_forwarding(Callable(), _can_drop_in_pack, _drop_in_pack)
	floor_strip = PackFloor.new()
	floor_strip.setup(screen)
	floor_strip.pick_requested.connect(_take)
	floor_strip.drop_requested.connect(_drop_stack)
	floor_strip.manage_requested.connect(func() -> void:
		if screen.state.is_waiting_for_command():
			close()
			screen.dialogs.open_ground(DialogHost.GroundMode.MANAGE))
	middle.add_child(floor_strip)
	return middle


func _filter_changed() -> void:
	selected_slot = ""
	_notice("")
	_rebuild()


func _clear_filters() -> void:
	category = "all"
	_search.text = ""
	_filter_changed()
	if GamepadRouter.active:
		_focus_current.call_deferred()


func _fit() -> void:
	var view := screen.get_viewport().get_visible_rect().size
	var compact := view.y < 658
	UiTheme.frame(_card, 9 if compact else 20, 34)
	_outer.add_theme_constant_override("separation", 6 if compact else 12)
	_left.add_theme_constant_override("separation", 4 if compact else 9)
	var w := minf(view.x - 36, 1700)
	_card.custom_minimum_size = Vector2(w, minf(view.y - 48, 880))
	_left.custom_minimum_size.x = clampf(w * 0.29, 316, 485)
	_right.custom_minimum_size.x = clampf(w * 0.26, 304, 438)
	_right.add_theme_stylebox_override("panel", UiTheme.inset_style(10 if compact else 14))
	_detail.add_theme_constant_override("separation", 4 if compact else 9)
	var available := w - _left.custom_minimum_size.x - _right.custom_minimum_size.x - 108
	floor_strip.compact = compact
	_grid.columns = clampi(floori(available / 130), 2, 5)
	_link_pack_rows()
	_filter.custom_minimum_size.x = 148 if w < 1300 else 180
	_filter.clip_text = true
	_card.reset_size()


func _ready() -> void:
	set_process(false)
	get_viewport().gui_focus_changed.connect(func(focused: Control) -> void:
		# A confirmation can take the focus while the pack is dimmed.
		_status.self_modulate.a = 1.0 if is_ancestor_of(focused) else 0.0
		if GamepadRouter.active and is_ancestor_of(focused):
			_hint(""))
	var pad := screen.get_node_or_null("GamepadRouter") as GamepadRouter
	if pad:
		pad.pad_mode_changed.connect(func(_on: bool) -> void: _hint(""))
	_focus_current.call_deferred()
	if Motion.enabled():
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.14)


func _notice(text: String) -> void:
	_last_message = text
	_hint("")


func _on_message(entry: Dictionary) -> void:
	if not entry.get("history", false):
		_notice(str(entry.text))


func _check_health() -> void:
	var hp := screen.state.status.hp()
	# Don't conceal an attack while the player is handling their gear.
	if hp < _last_hp:
		close()
	_last_hp = hp
	_update_facts()
	gear.refresh()


# An inventory opened from a HUD badge can appear directly under a
# still pointer. Leave the selected item's actions in focus until it moves.
var _pointer_moved := false


func _hint(hover: String, keyboard := false) -> void:
	if not _status:
		return
	var focus := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var in_actions := GamepadRouter.active and focus != null and _detail.is_ancestor_of(focus)
	_close_button.text = "Close" if in_actions or _pick_quick >= 0 else GamepadRouter.hint("Close  Esc", "Close  B")
	var line := "Drag to equip, pin or drop   ·   Double-click to use"
	if GamepadRouter.active:
		if in_actions:
			var verb: String = focus.text if focus is Button and focus.text != "" else "Select"
			if focus is ItemRow:
				verb = "Equip" if focus.has_meta("equip") else "Inspect"
			line = "A  %s   ·   B  Back" % verb
		elif focus is InventorySlot:
			line = "D-pad  Browse   ·   A  Actions"
		elif focus == floor_strip.manage:
			line = "A  Pick up & drop   ·   ↑  Pack"
		else:
			line = "D-pad  Browse   ·   A  Select"
	if _last_message != "" and not in_actions:
		line = _last_message
	if _pick_quick >= 0:
		if in_actions:
			line = "A  Select   ·   B  Cancel"
		else:
			line = GamepadRouter.hint("Select an item for %s   ·   Esc to cancel", "A  Pin to %s   ·   B  Cancel") % _quick_name(_pick_quick)
	if _drag_hint != "":
		line = _drag_hint
	if hover != "" and (keyboard or _pointer_moved or _drag_hint != "") and _pick_quick < 0 and not GamepadRouter.active:
		line = hover
	_status.text = line
	_status.tooltip_text = line
	_status.add_theme_color_override("font_color", UiTheme.TEAL if _drag_hint != "" or _pick_quick >= 0 else UiTheme.INK_DIM)


func _items_in(cat: String) -> Array:
	var result := []
	# Coins arrive under '$' before 'a'. Keep the existing slots in
	# place when the first gold comes in, with the purse at the end.
	var coins := []
	var needle := _search.text.strip_edges().to_lower() if _search else ""
	for item in screen.state.inventory:
		if _matches(item, cat) and (needle == "" or ItemText.display_name(item).to_lower().contains(needle)):
			if item.get("publicClass") == "coin":
				coins.append(item)
			else:
				result.append(item)
	result.append_array(coins)
	if cat == "equipped":
		# Head to toe, as on the hero.
		result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(ItemText.equip_place(a).order) < int(ItemText.equip_place(b).order))
	return result


## Using the last arrow must not slide a ration under the dagger's old
## double-click position. Reuse gaps for new letters. Dragging one item
## onto another still swaps their real NetHack letters.
func _pack_cells(items: Array) -> Array:
	if category != "all" or not _search.text.strip_edges().is_empty():
		return items
	var letters := screen.pack_positions
	var occupied := {}
	for item in items:
		var letter := int(item.get("selector", 0))
		if letter == 0 or occupied.has(letter):
			return items
		occupied[letter] = item
	for i in letters.size():
		if not occupied.has(letters[i]):
			letters[i] = 0
	for letter in occupied:
		if letters.has(letter):
			continue
		var gap := letters.find(0)
		if gap < 0:
			letters.append(letter)
		else:
			letters[gap] = letter
	while not letters.is_empty() and letters.back() == 0:
		letters.pop_back()
	# Empty rows after a large transfer would put the remaining items
	# below the scroll area. Only fold rows with nothing left in them.
	for first in range(letters.size() - letters.size() % _grid.columns - _grid.columns, -1, -_grid.columns):
		if letters.slice(first, first + _grid.columns).count(0) == _grid.columns:
			for i in _grid.columns:
				letters.remove_at(first)
	return letters.map(func(letter: int) -> Dictionary: return occupied.get(letter, {}))


func _matches(item: Dictionary, cat: String) -> bool:
	var cls := str(item.get("publicClass", "other"))
	match cat:
		"all":
			return true
		"equipped":
			return not ItemText.equip_place(item).is_empty()
		"weapons":
			return cls == "weapon"
		"armor":
			return cls == "armor"
		"food":
			return cls == "food"
		"consumables":
			return cls in ["food", "potion", "scroll"]
		"magic":
			return cls in ["wand", "ring", "amulet", "spellbook"]
		"tools":
			return cls == "tool"
		"gems":
			return cls == "gem"
		"other":
			return cls in ["coin", "other", ""] or cls not in ["weapon", "armor", "food", "potion", "scroll", "wand", "ring", "amulet", "spellbook", "tool", "gem"]
	return true


func _queue_rebuild() -> void:
	if not _queued:
		_queued = true
		_rebuild.call_deferred()


func _update_facts() -> void:
	var data: Variant = get_viewport().gui_get_drag_data() if is_inside_tree() and get_viewport().gui_is_dragging() else null
	var held: Dictionary = data.get("inventory_slot", data.get("floor_item", {})) if data is Dictionary else {}
	if not held.is_empty():
		_facts.text = ItemText.sentence(ItemText.short_name(held))
		if data.has("drop_count"):
			_facts.text = "Drop %d of %d   ·   %s" % [int(data.drop_count), int(held.quantity), ItemText.card_name(held)]
		_facts.add_theme_color_override("font_color", UiTheme.TEAL)
		return
	_facts.add_theme_color_override("font_color", UiTheme.INK_DIM)
	var count := screen.state.inventory.size()
	var burden := screen.state.status.encumbrance()
	_facts.text = "%d %s   ·   %s gold%s" % [count, "stack" if count == 1 else "stacks", screen.state.status.text(StatusModel.Field.GOLD), ("   ·   " + burden) if burden != "" else ""]


func _rebuild() -> void:
	_queued = false
	if _closing:
		return
	_close_popup()
	_update_facts()
	var unpaid := 0
	var owed := 0
	for item in screen.state.inventory:
		if ItemText.unpaid(item):
			unpaid += 1
			owed += ItemText.price(item)
	_bill.visible = unpaid > 0
	_bill.text = ("Your bill  ·  %d gold" % owed) if owed > 0 else "Your bill"
	gear.refresh()
	_filter.clear()
	for cat in CATEGORIES:
		var n := _items_in(cat[0]).size()
		if n == 0 and cat[0] not in ["all", category]:
			continue
		_filter.add_item("%s  ·  %d" % [cat[1], n])
		var index := _filter.item_count - 1
		_filter.set_item_metadata(index, cat[0])
		if cat[0] == category:
			_filter.select(index)
	_clear(_grid)
	_slots.clear()
	var items := _items_in(category)
	var keep := {}
	for item in _pack_cells(items):
		if item.is_empty():
			var gap := Panel.new()
			gap.add_theme_stylebox_override("panel", UiTheme.inset_style(4))
			gap.modulate.a = 0.55
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gap.custom_minimum_size = Vector2(90, 126)
			gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_grid.add_child(gap)
			continue
		var slot := InventorySlot.new()
		slot.setup(item, screen.state)
		slot.show_name()
		slot.pinned = screen.quick_items.ids.has(int(item.get("objectId", -1)))
		slot.set_meta("item_id", int(item.get("objectId", 0)))
		slot.set_drag_forwarding(_drag_pack.bind(slot, item), _can_drop_in_pack, _drop_in_pack)
		slot.pressed.connect(_pick_item.bind(item))
		slot.focus_entered.connect(func() -> void:
			if GamepadRouter.active and not _closing and item != selected:
				_select(item))
		slot.activated.connect(_activate)
		slot.gui_input.connect(_slot_click.bind(item))
		slot.mouse_entered.connect(_hover_item.bind(item))
		slot.mouse_exited.connect(_hint.bind(""))
		_grid.add_child(slot)
		_slots.append(slot)
		if int(item.get("objectId", -1)) == int(selected.get("objectId", -2)):
			keep = item
	if items.is_empty():
		var empty := UiTheme.caption("Empty pack" if screen.state.inventory.is_empty() else "No matches")
		_grid.add_child(empty)
	_fit_pack_rows()
	_link_pack_rows()
	if selected_slot != "":
		_show_slot(selected_slot)
	else:
		_select(_slots[0].item if keep.is_empty() and not _slots.is_empty() else keep)


## If a third row almost fits, shrink the icon area rather than hiding
## the last few items. Letter positions and two-line names stay intact.
func _fit_pack_rows() -> void:
	var third := floorf((_pack.size.y - 2 * _grid.get_theme_constant("v_separation")) / 3.0)
	var height := third if third >= 106 and third < 126 else 126.0
	for slot in _grid.get_children():
		if slot is InventorySlot or slot is Panel:
			slot.custom_minimum_size.y = height


## Geometry alone can send Down across an empty pack to an unrelated
## quick slot. Stay in the column, then enter the floor controls below it.
func _link_pack_rows() -> void:
	var manage := floor_strip.manage
	manage.focus_neighbor_top = ^""
	for slot in _slots:
		var above := _vertical_item(slot, -1)
		var below := _vertical_item(slot, 1)
		if not below and slot.is_selected:
			manage.focus_neighbor_top = manage.get_path_to(slot)
		slot.focus_neighbor_bottom = slot.get_path_to(below if below else manage)
		slot.focus_neighbor_top = slot.get_path_to(above) if above else ^""


## Match the physical column, skipping vacancies and incomplete rows.
func _vertical_item(slot: InventorySlot, direction: int) -> InventorySlot:
	var columns := _grid.columns
	var col := slot.get_index() % columns
	var row := slot.get_index() - col + direction * columns
	while row >= 0 and row < _grid.get_child_count():
		var nearest: InventorySlot
		for i in range(row, mini(row + columns, _grid.get_child_count())):
			var candidate := _grid.get_child(i) as InventorySlot
			if candidate and (not nearest or absi(i - row - col) < absi(nearest.get_index() - row - col)):
				nearest = candidate
		if nearest:
			return nearest
		row += direction * columns
	return null


static func _clear(parent: Control) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _hover_item(item: Dictionary) -> void:
	if not get_viewport().gui_is_dragging():
		_hint(ItemText.display_name(item))


func _pick_item(item: Dictionary) -> void:
	var pinning := _pick_quick >= 0
	if pinning:
		var index := _pick_quick
		_pick_quick = -1
		screen.quick_items.assign(index, int(item.get("objectId", 0)))
		_last_pin_ms = Time.get_ticks_msec()
		_notice("Pinned %s to %s." % [ItemText.short_name(item), _quick_name(index)])
	_select(item)
	if GamepadRouter.active and not pinning:
		var action := _detail.find_child("Action_*", true, false) as Button
		if action:
			action.grab_focus.call_deferred()


func _activate(slot: InventorySlot) -> void:
	# A double click to assign must never also consume the item.
	if _pick_quick >= 0 or Time.get_ticks_msec() - _last_pin_ms < 600:
		return
	_select(slot.item)
	_use_primary()


func _slot_click(event: InputEvent, item: Dictionary) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		_pick_quick = -1
		_notice("")
		_select(item)
		_open_popup(item, event.global_position)


func _select(item: Dictionary) -> void:
	_close_popup()
	selected_slot = ""
	selected = item
	gear.highlight(GearBoard.slot_of(item))
	for slot in _slots:
		slot.is_selected = int(slot.item.get("objectId", -1)) == int(item.get("objectId", -2))
		if slot.is_selected:
			floor_strip.manage.focus_neighbor_top = floor_strip.manage.get_path_to(slot)
			if is_inside_tree():
				_reveal_slot.call_deferred(slot)
	_show_detail(item)


func _reveal_slot(slot: InventorySlot) -> void:
	# Another filter change or a second inventory update can replace the
	# grid before Godot finishes laying it out.
	if is_instance_valid(slot) and slot.is_selected and _pack.is_ancestor_of(slot):
		_pack.ensure_control_visible(slot)


func choose_quick(index: int, destination := {}) -> void:
	var item := screen.quick_items.item_at(index) if destination.is_empty() else destination
	if item.is_empty():
		_pick_quick = index
		_close_popup()
		selected_slot = ""
		if selected.is_empty() and not _slots.is_empty():
			_select(_slots[0].item)
		else:
			_show_detail(selected)
		_hint("")
		if GamepadRouter.active:
			_focus_current.call_deferred()
	else:
		_pick_quick = -1
		_hint("")
		_reveal(item)


func focus_lore() -> void:
	if _closing or not is_visible_in_tree():
		return
	if not GamepadRouter.active:
		_focus_current()
		return
	var lore := _detail.find_child("Lore", true, false) as Button
	if lore:
		lore.grab_focus()
	else:
		_focus_current()


func _focus_current() -> void:
	if _closing or not is_visible_in_tree():
		return
	if selected_slot != "" and gear.buttons.has(selected_slot):
		gear.buttons[selected_slot].grab_focus()
		return
	for slot in _slots:
		if slot.is_selected:
			slot.grab_focus()
			# A focus change before the first layout can scroll the top
			# row partway out of a compact pack.
			if slot.get_index() < _grid.columns:
				_pack.scroll_vertical = 0
			return


func _quick_name(index: int) -> String:
	return "F%d" % (3 + index) if Motion.key_hints() and not GamepadRouter.active else "quick slot %d" % (index + 1)


func _cancel_pin() -> void:
	_pick_quick = -1
	_hint("")
	_show_detail(selected)


func _reveal(item: Dictionary) -> void:
	if not _items_in(category).has(item):
		category = "all"
		_search.text = ""
		_rebuild()
	_select(item)
	if GamepadRouter.active:
		_focus_current.call_deferred()


func _quick_changed() -> void:
	for slot in _slots:
		slot.pinned = screen.quick_items.ids.has(int(slot.item.get("objectId", -1)))
	if _pick_quick >= 0 and not is_same(screen.quick_items.ids[_pick_quick], 0):
		_cancel_pin()
	if not _closing and not selected.is_empty() and not _queued:
		_update_pin()


func _update_pin() -> void:
	var button := _detail.find_child("Pin", true, false) as Button
	if not button:
		return
	var index := screen.quick_items.ids.find(int(selected.get("objectId", 0)))
	button.text = "Unpin" if index >= 0 else "Pin shortcut"
	button.disabled = index < 0 and not screen.quick_items.ids.has(0)
	button.tooltip_text = "Drag onto a quick item to replace it" if button.disabled else ("Remove this quick item" if index >= 0 else "Pin to quick items")
	if GamepadRouter.active and button.has_focus():
		_hint("")


func _pin() -> void:
	var id := int(selected.get("objectId", 0))
	var index := screen.quick_items.ids.find(id)
	if index >= 0:
		screen.quick_items.assign(index, 0)
	else:
		screen.quick_items.assign(screen.quick_items.ids.find(0), id)


func _show_detail(item: Dictionary) -> void:
	quick_bar.inspected_id = int(item.get("objectId", 0))
	_clear(_item_header)
	_item_header.visible = not item.is_empty()
	_clear(_detail)
	_detail_scroll.scroll_vertical = 0
	_count_spin = null
	if _pick_quick >= 0 or item.is_empty():
		_sync_letters([])
	if _pick_quick >= 0:
		quick_bar.preview_item = item
	if item.is_empty():
		if _pick_quick >= 0:
			_detail.add_child(_action_button("Cancel selection", _cancel_pin))
		if not screen.state.inventory.is_empty() and _slots.is_empty():
			_detail.add_child(_paragraph("Nothing matches this search and category."))
			var clear := _action_button("Show all items", _clear_filters)
			clear.name = "ClearFilters"
			_detail.add_child(clear)
			return
		var empty := Label.new()
		empty.text = "Your pack is empty." if screen.state.inventory.is_empty() else "Select an item."
		empty.theme_type_variation = "CaptionLabel"
		_detail.add_child(empty)
		return
	var compact := screen.get_viewport().get_visible_rect().size.y < 658
	var top := _item_header
	top.add_theme_constant_override("separation", 10 if compact else 14)
	var frame := PanelContainer.new()
	var frame_style := UiTheme.panel_style(Color("08090d"), Color(UiTheme.GOLD, 0.35), 10, 1, 0)
	frame_style.set_content_margin_all(6)
	frame.add_theme_stylebox_override("panel", frame_style)
	top.add_child(frame)
	var icon := TextureRect.new()
	icon.texture = ItemText.icon(item, screen.state)
	icon.custom_minimum_size = Vector2(54, 54) if compact else Vector2(76, 76)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.add_child(icon)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(names)
	var name := Label.new()
	name.text = ItemText.card_name(item)
	name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name.max_lines_visible = 2
	name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name.tooltip_text = ItemText.display_name(item)
	name.add_theme_font_override("font", UiTheme.heading_font())
	name.add_theme_font_size_override("font_size", 19 if compact else 22)
	name.add_theme_color_override("font_color", ItemText.name_color(item) if ItemText.beatitude(item) != "" else UiTheme.GOLD)
	names.add_child(name)
	var kind := Label.new()
	kind.text = "%s   ·   letter %s" % [ItemText.sentence(str(item.get("publicClass", "item"))), char(int(item.get("selector", 0)))]
	kind.clip_text = true
	kind.theme_type_variation = "CaptionLabel"
	names.add_child(kind)
	# Where it is, in plain words ("Worn as body armor"), else NetHack's own
	# note for it.
	var place := ItemText.equip_place(item)
	var note: String = str(place.where) if not place.is_empty() else ItemText.state_note(item)
	if note.begins_with("unpaid, ") or note.begins_with("for sale, ") or (note.get_slice(":", 0).is_valid_int() and note.get_slice(":", 1).is_valid_int()):
		note = ""
	if note != "":
		var state_label := Label.new()
		state_label.text = ItemText.sentence(note)
		state_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		state_label.max_lines_visible = 2
		state_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		state_label.add_theme_color_override("font_color", UiTheme.GOLD)
		names.add_child(state_label)
	_detail.add_child(_facts_box(item))
	var ammunition := ItemActions.ammunition(item, screen.state)
	if not ammunition.is_empty():
		_detail.add_child(ItemRow.ammunition_line(ammunition))
	if _pick_quick >= 0:
		var verb := QuickItems.verb(ItemActions.primary(item, screen.state))
		var bind_button := _action_button("Pin %s to %s" % [verb, _quick_name(_pick_quick)], _pick_item.bind(item))
		bind_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiTheme.accent_button(bind_button, UiTheme.TEAL)
		_detail.add_child(bind_button)
		_detail.add_child(_action_button("Cancel selection", _cancel_pin))
		return
	var unknown := _unknown_effect(item)
	if unknown:
		# A known scroll is a destination in the pack. Selecting it
		# leaves both reading and choosing what to identify to the player.
		for scroll in screen.state.inventory:
			if scroll.get("publicClass") == "scroll" and scroll.get("semanticKnown") == true and scroll.get("semanticName") == "identify":
				var find := _action_button("Show identify scroll", _reveal.bind(scroll))
				find.name = "ShowIdentify"
				find.icon = ItemText.icon(scroll, screen.state)
				find.add_theme_constant_override("icon_max_width", 28)
				UiTheme.accent_button(find, UiTheme.TEAL)
				_detail.add_child(find)
				break
	var rival := _equipped_rival(item)
	if not GearComparison.ratings(item).is_empty() and (rival.is_empty() or not GearComparison.ratings(rival).is_empty()):
		var comparison := GearComparison.new()
		comparison.setup(item, rival, screen.state)
		_detail.add_child(comparison)
	elif not rival.is_empty():
		_detail.add_child(_paragraph("Equipped now · " + ItemText.display_name(rival)))
		_detail.add_child(_facts_box(rival))
	var occupied := GearBoard.slot_of(item)
	var slot := ArmorSlots.slot_for(item) if str(item.get("publicClass", "")) == "armor" else ""
	if slot != "":
		_layer_note(slot)
	var actions := ItemActions.for_item(item, screen.state)
	_sync_letters(actions)
	# Browsing and shortcuts are free. Group them separately from actions
	# which spend time. The first Action_* stays the pad's default.
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 8)
	_detail.add_child(tools)
	var pin := _action_button("", _pin)
	pin.name = "Pin"
	pin.add_theme_color_override("font_color", UiTheme.TEAL)
	pin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools.add_child(pin)
	_update_pin()
	var organize: HBoxContainer
	for i in actions.size():
		var action: Dictionary = actions[i]
		if action.id == "lookup":
			var lore := _action_button(str(action.label), _run.bind(action))
			lore.name = "Lore"
			if Motion.key_hints() and not GamepadRouter.active:
				lore.text += "   /"
			lore.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lore.tooltip_text = "Read NetHack's entry for this item"
			tools.add_child(lore)
			pin.focus_neighbor_right = pin.get_path_to(lore)
			lore.focus_neighbor_right = ^"."
			if not pin.disabled:
				lore.focus_neighbor_left = lore.get_path_to(pin)
			continue
		if compact and action.id in ["name", "call", "adjust"]:
			# These three shortcuts never need a count or a key badge.
			if action.id != "call":
				organize = HBoxContainer.new()
				organize.add_theme_constant_override("separation", 6)
				_detail.add_child(organize)
			var titles := {"name": "Name item…", "call": "Name type…", "adjust": "Change letter…"}
			var tool := _action_button(titles[action.id], _run.bind(action))
			tool.name = "Action_" + str(action.id)
			tool.tooltip_text = str(action.label)
			tool.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			organize.add_child(tool)
			continue
		if action.id == "name":
			_detail.add_child(HSeparator.new())
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)
		_detail.add_child(line)
		var button := _action_button(str(action.label), _run.bind(action))
		button.name = "Action_" + str(action.id)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.tooltip_text = str(action.label)
		var danger := str(action.get("danger", ""))
		if i == 0:
			# Keep the native first action, without recommending that a
			# new player drink, read or wear something unidentified.
			if not unknown:
				UiTheme.accent_button(button)
			button.custom_minimum_size.y = 40 if compact else 48
		if danger != "":
			button.add_theme_color_override("font_color", UiTheme.WARN if danger == "caution" else UiTheme.BAD)
		line.add_child(button)
		if i == 0 and not pin.disabled:
			button.focus_neighbor_top = button.get_path_to(pin)
		if action.get("needs_count", false):
			_count_spin = StackAmount.new()
			_count_spin.max_value = int(action.get("quantity", 1))
			_count_spin.value = int(action.get("quantity", 1))
			_count_spin.custom_minimum_size = Vector2(104, 40)
			_count_spin.tooltip_text = "How many to drop by button or drag"
			line.add_child(_count_spin)
			_count_spin.value_changed.connect(func(amount: int) -> void:
				button.text = "Drop %d" % amount if amount < _count_spin.max_value else "Drop")
		var key := _key_hint(str(action.keys))
		if key != "" and Motion.key_hints() and not GamepadRouter.active:
			var keys := UiTheme.caption("↵  " + key if i == 0 else key)
			keys.custom_minimum_size.x = 26
			keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			line.add_child(keys)
	if occupied != "":
		var where := "View " + str(GearBoard.SLOTS[occupied][0]).to_lower() + " slot"
		var slot_button := _action_button("View slot" if organize else where, _choose_slot.bind(occupied))
		slot_button.tooltip_text = where
		slot_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		(organize if organize else _detail).add_child(slot_button)


func _action_button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 34 if screen.get_viewport().get_visible_rect().size.y < 658 else 38
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	return button


static func _paragraph(text: String, color := UiTheme.INK_DIM) -> Label:
	var label := UiTheme.caption(text, color, 17)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


static func _unknown_effect(item: Dictionary) -> bool:
	return item.get("semanticKnown") == false and item.get("publicClass") in ["potion", "scroll", "wand", "amulet", "ring", "spellbook"]


func _facts_box(item: Dictionary, equipped := false) -> Control:
	var box := HFlowContainer.new()
	box.add_theme_constant_override("h_separation", 6)
	box.add_theme_constant_override("v_separation", 6)
	var known: Dictionary = item.get("knownFields", {}) if item.get("knownFields") is Dictionary else {}
	var chips: Array = []
	var cost := ItemActions.launcher_cost(item, screen.state)
	if cost != "":
		chips.append([cost, UiTheme.WARN])
	var beatitude := ItemText.beatitude(item)
	var reduced_healing: bool = beatitude == "cursed" and item.get("publicClass") == "potion" and item.get("semanticKnown") == true and item.get("semanticName") in ["healing", "extra healing"]
	if reduced_healing:
		chips.append(["Cursed  ·  Heals less", ItemText.CURSED])
	elif beatitude != "":
		chips.append([ItemText.sentence(beatitude), ItemText.BLESSED if beatitude == "blessed" else (ItemText.CURSED if beatitude == "cursed" else UiTheme.INK_DIM)])
	else:
		chips.append(["Blessed/cursed unknown", UiTheme.INK_FAINT])
	if _unknown_effect(item):
		chips.append(["Effect unknown  ?", UiTheme.WARN, "Unidentified"])
	if known.has("enchantment"):
		var e := int(known.enchantment)
		chips.append(["%s%d enchantment" % ["+" if e >= 0 else "", e], UiTheme.GOOD if e > 0 else (UiTheme.BAD if e < 0 else UiTheme.INK_DIM)])
	if equipped and item.get("publicClass") == "armor":
		var ratings := GearComparison.ratings(item)
		if not ratings.is_empty() and ratings[1] != null:
			var protection := int(ratings[1])
			chips.append(["%d protection" % protection, UiTheme.GOOD if protection > 0 else UiTheme.WARN, "Protection"])
	if known.has("charges"):
		chips.append(["%d charges" % int(known.charges), UiTheme.ENERGY.lightened(0.3)])
	for key in ["erosion", "corrosion"]:
		if known.has(key) and str(known[key]) != "" and str(known[key]) != "0":
			chips.append([ItemText.sentence(str(known[key])), UiTheme.WARN])
	if known.has("poisoned") and known.poisoned:
		chips.append(["Poisoned", UiTheme.GOOD])
	if ItemText.unpaid(item):
		var price := ItemText.price_label(item)
		chips.append(["Unpaid  ·  " + price if price != "" else "Unpaid", UiTheme.WARN])
	if int(item.get("quantity", 1)) > 1:
		chips.append(["Stack of %d" % int(item.quantity), UiTheme.INK])
	for chip in chips:
		var label := Label.new()
		if chip == chips[0]:
			label.name = "Beatitude"
			if not reduced_healing:
				label.tooltip_text = ItemText.beatitude_hint(item)
				label.mouse_filter = Control.MOUSE_FILTER_PASS
				label.mouse_default_cursor_shape = Control.CURSOR_HELP
		elif chip.size() > 2:
			label.name = chip[2]
			label.tooltip_text = "Each point lowers armor class by one." if chip[2] == "Protection" else "A scroll of identify can reveal its effect."
			label.mouse_filter = Control.MOUSE_FILTER_PASS
			label.mouse_default_cursor_shape = Control.CURSOR_HELP
		label.text = chip[0]
		label.add_theme_font_size_override("font_size", 15)
		label.add_theme_color_override("font_color", chip[1])
		var style := UiTheme.button_style(Color(chip[1], 0.10), Color(chip[1], 0.35), 10)
		style.content_margin_top = 2
		style.content_margin_bottom = 2
		label.add_theme_stylebox_override("normal", style)
		box.add_child(label)
	return box


## The worn or wielded item this one would replace (same armor slot, or the
## wielded weapon for a weapon); {} if none or if the item is itself in use.
func _equipped_rival(item: Dictionary) -> Dictionary:
	if ItemText.is_worn(item) and not (int(item.get("wornMask", 0)) & 0x400):
		return {}
	var cls := str(item.get("publicClass", ""))
	var slot := ArmorSlots.slot_for(item) if cls == "armor" else ""
	for other in screen.state.inventory:
		if other == item or not ItemText.is_worn(other):
			continue
		if cls == "weapon" and int(other.get("wornMask", 0)) & 0x100:
			return other
		if slot != "" and ArmorSlots.slot_for(other) == slot and str(other.get("publicClass", "")) == "armor":
			return other
	return {}


## Action shortcuts take priority. A ration labeled "d" must never
## invite the player to drop the weapon they are inspecting.
func _sync_letters(actions: Array[Dictionary]) -> void:
	var reserved := {}
	for action in actions:
		reserved[_key_hint(str(action.keys))] = true
	for tile in _slots:
		tile.selector_available = not reserved.has(char(int(tile.item.get("selector", 0))))


func _key_hint(keys: String) -> String:
	if keys == "" or keys.begins_with("#") or keys.unicode_at(0) < 32:
		return ""
	return keys.substr(0, 1)



func _use_primary() -> void:
	if not selected.is_empty():
		_run(ItemActions.primary(selected, screen.state))


func _run(action: Dictionary) -> void:
	if not screen.state.is_waiting_for_command() or action.is_empty() or _closing:
		return
	var id := int(selected.get("objectId", 0))
	var amount := int(_count_spin.value) if action.get("needs_count", false) and _count_spin else 0
	screen.dialogs.confirm_action(action, _execute.bind(id, str(action.id), amount))


func _execute(id: int, verb: String, amount: int) -> void:
	if screen.input_router.execute_item(id, verb, amount):
		if verb == "lookup":
			reading_lore = ItemText.card_name(selected)
		else:
			close()


func _layer_note(slot: String) -> void:
	var layers := []
	for layer in GearBoard.COVERED_BY.get(slot, []):
		var item := gear.item_in(layer)
		if not item.is_empty():
			layers.append(ItemText.short_name(item))
	if not layers.is_empty():
		_detail.add_child(_paragraph("Allow several turns to remove and replace your %s." % " and ".join(layers), UiTheme.WARN))


## Crossing the grid with the D-pad would select a different item.
## Only an explicit choice enters the actions, never a refresh.
func _choose_slot(slot: String) -> void:
	_show_slot(slot)
	if GamepadRouter.active:
		GamepadRouter.focus_dialog.call_deferred(_detail)


func _show_slot(slot: String) -> void:
	_item_header.hide()
	if _pick_quick >= 0:
		_pick_quick = -1
		_hint("")
	_close_popup()
	selected = {}
	selected_slot = slot
	_sync_letters([])
	gear.highlight(slot)
	_hint("")
	for tile in _slots:
		tile.is_selected = false
	_clear(_detail)
	_detail_scroll.scroll_vertical = 0
	var current := gear.item_in(slot)
	quick_bar.inspected_id = int(current.get("objectId", 0))
	var title := "Off hand" if ItemText.in_off_hand(current) else str(GearBoard.SLOTS[slot][0])
	_detail.add_child(UiTheme.section(title))
	if current.is_empty():
		_detail.add_child(_paragraph("Nothing equipped here."))
	else:
		var row := ItemRow.new()
		row.setup_item(current, screen.state)
		row.wrap_name(slot in ["mainHand", "alternate"])
		row.pressed.connect(_reveal.bind(current))
		row.set_drag_forwarding(_drag_pack.bind(row, current, slot), Callable(), Callable())
		_detail.add_child(row)
		_detail.add_child(_facts_box(current, true))
		var ammunition := ItemActions.ammunition(current, screen.state)
		if not ammunition.is_empty():
			_detail.add_child(ItemRow.ammunition_line(ammunition))
		if slot in ["mainHand", "alternate", "quiver"]:
			for action in ItemActions.for_item(current, screen.state):
				if action.id in ["swap", "pair", "unpair", "fire", "fire-one", "ready-ammo"]:
					var use := _action_button(action.label, _execute.bind(int(current.objectId), str(action.id), 0))
					use.name = "Action_" + str(action.id)
					_detail.add_child(use)
		if slot != "alternate":
			var label := "Remove" if slot in ["ring.left", "ring.right", "eyes", "amulet"] else "Take off"
			if slot == "quiver":
				label = "Empty the quiver"
			elif slot == "mainHand":
				label = "Put away (fight bare-handed)"
			var remove := _action_button(label, _unequip.bind(slot, current, false))
			remove.name = "RemoveGear"
			_detail.add_child(remove)
		_detail.add_child(_action_button("Inspect item", _reveal.bind(current)))
	_layer_note(slot)
	_detail.add_child(HSeparator.new())
	var replace := slot == "mainHand" and not current.is_empty()
	var launcher := ItemActions.launcher(current) if replace else ""
	_detail.add_child(UiTheme.section("Wield instead" if replace else "Equip from pack"))
	var count := 0
	for item in screen.state.inventory:
		if not GearBoard.fits(slot, item):
			continue
		# Clicking ammunition here would wield it in place of the launcher.
		# Keep it in the quiver chooser. Manual wield and dragging still work.
		if launcher != "" and ItemActions._fits_launcher(launcher, item):
			continue
		count += 1
		var row := ItemRow.new()
		row.setup_item(item, screen.state)
		row.wrap_name()
		var why := gear.blocker(slot, item)
		var equip_verb := "Wield " if replace else "Equip "
		row.tooltip_text = why if why != "" else equip_verb + ItemText.display_name(item)
		row.set_meta("equip", true)
		row.disabled = why != ""
		row.pressed.connect(_equip.bind(slot, item))
		row.set_drag_forwarding(_drag_pack.bind(row, item), Callable(), Callable())
		_detail.add_child(row)
		if why != "":
			_detail.add_child(_paragraph(why, UiTheme.WARN))
	if count == 0:
		_detail.add_child(_paragraph("Nothing else in your pack fits here."))


func _show_stats() -> void:
	quick_bar.inspected_id = 0
	_item_header.hide()
	selected = {}
	selected_slot = ""
	_sync_letters([])
	gear.highlight("")
	for tile in _slots:
		tile.is_selected = false
	_clear(_detail)
	_detail.add_child(UiTheme.section("Attributes"))
	var status := screen.state.status
	for spec in Hud.ATTRIBUTES:
		var row := HBoxContainer.new()
		var name := UiTheme.caption(spec[2], UiTheme.INK, 19)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name)
		row.add_child(UiTheme.caption(status.text(spec[1]), UiTheme.GOLD, 21))
		_detail.add_child(row)
	_detail.add_child(HSeparator.new())
	_detail.add_child(_paragraph("Armor class %s · Lower is better" % status.text(StatusModel.Field.AC)))
	_detail.add_child(_paragraph("Level %s · %s" % [status.text(StatusModel.Field.XP), status.text(StatusModel.Field.ALIGN)]))
	_detail.add_child(_action_button("Character sheet", func() -> void:
		if screen.input_router.send_command(char(24)):
			close()))
	if GamepadRouter.active:
		GamepadRouter.focus_dialog.call_deferred(_detail)


## Choosing gear for a slot and dropping onto it have the same result.
## Leave the slot selected as each change comes back from NetHack.
func _equip(slot: String, item: Dictionary, confirmed := false) -> void:
	var id := int(item.get("objectId", 0))
	var current := screen.quick_items.find_item(id)
	if _closing or not screen.state.is_waiting_for_command() or not gear.can_equip(slot, current):
		return
	if slot == "amulet" and not confirmed and ItemActions.amulet_risk(current):
		screen.dialogs.confirm_action({"id": "puton", "danger": "serious"}, _equip.bind(slot, current, true))
		return
	var sent := false
	if GearBoard.slot_of(current) in ["mainHand", "alternate"]:
		sent = screen.input_router.send_command("x")
	else:
		match slot:
			"mainHand":
				sent = _direct("wieldMain", id, "mainHand")
			"alternate":
				sent = screen.input_router.set_alternate(id)
			"quiver":
				sent = _direct("quiver", id, "quiver")
			"ring.left", "ring.right":
				sent = _direct("putOnRing", id, slot, "left" if slot == "ring.left" else "right")
			"amulet", "eyes":
				sent = screen.input_router.execute_item(id, "puton")
			_:
				sent = screen.input_router.change_armor(slot, id)
	if sent:
		_show_slot(slot)
		if GamepadRouter.active:
			_focus_current.call_deferred()


func _direct(action: String, id: int, slot: String, hand := "") -> bool:
	if not screen.state.is_waiting_for_command():
		return false
	screen.state.answer_pending = true
	screen.session.send_equipment_change(action, id, slot, hand)
	return true


func _unequip(slot: String, item: Dictionary, into_pack := true) -> void:
	var id := int(item.get("objectId", 0))
	if _closing or not screen.state.is_waiting_for_command() or int(gear.item_in(slot).get("objectId", -1)) != id:
		return
	var sent := false
	match slot:
		"mainHand": sent = screen.input_router.send_item_command("w-")
		"quiver": sent = _direct("clearQuiver", 0, "quiver")
		"ring.left", "ring.right", "amulet", "eyes": sent = _direct("removeAccessory", id, "")
		"alternate":
			_notice("Swap the alternate into your main hand to put it away.")
			return
		_:
			if into_pack or GearBoard.COVERED_BY.has(slot):
				sent = screen.input_router.change_armor(slot, id, true)
			else:
				sent = _direct("takeOff", id, "")
	if sent:
		if into_pack:
			_reveal(item)
		else:
			_show_slot(slot)
			if GamepadRouter.active:
				_focus_current.call_deferred()


func _take(id: int, slot := "", shortcut := -1) -> void:
	if _closing or not screen.input_router.can_use_map_actions():
		return
	var pile := screen.state.map.pile(screen.state.map.hero)
	var index := pile.find_custom(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == id)
	if index < 0:
		return
	var item: Dictionary = pile[index]
	if slot != "" and not gear.can_equip(slot, item):
		return
	if id == 0:
		screen.input_router.send_command(",")
		return
	screen.input_router.pickup_stack(id, _picked.bind(id, slot, shortcut))


## Pick up first. Only the actual item arriving at the next command
## prompt can trigger a second action. Never guess at a merged stack.
func _picked(ok: bool, id: int, slot: String, shortcut: int) -> void:
	if _closing or is_queued_for_deletion():
		return
	if not ok:
		_notice("Choose the stack in Pick up & drop.")
		return
	if screen.dialogs.active != self or not screen.input_router.can_use_map_actions():
		return
	var current := screen.quick_items.find_item(id)
	if slot == "" and shortcut < 0:
		# Bring the new item into view, even below a long or filtered pack.
		# If NetHack merged it, leave the selection alone.
		if not current.is_empty():
			_reveal(current)
		return
	if current.is_empty():
		if not screen.state.map.pile(screen.state.map.hero).any(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == id):
			_notice("The stack changed. Select it in your pack to continue.")
		return
	if shortcut >= 0:
		_pick_quick = -1
		screen.quick_items.assign(shortcut, id)
		_reveal(current)
		_notice("Pinned %s to %s." % [ItemText.short_name(current), _quick_name(shortcut)])
		return
	# Movement and HP loss already close this screen. A threat coming
	# alongside the hero also gives the player the next turn.
	var map := screen.state.map
	for dir in GameState.DIRECTION_ORDER:
		var cell := map.cell(map.hero + dir)
		if str(cell.get("actorId", "")) != "" and not CellActions.is_friendly(cell):
			close()
			screen.hud.feed.flash_notice("Picked up. A creature is close, so equipping stopped.")
			return
	if gear.can_equip(slot, current):
		_equip(slot, current)
	else:
		_reveal(current)
		_notice("Picked up. Check your equipment before putting it on.")


func _drop_stack(id: int, amount: int) -> void:
	if not _closing:
		screen.input_router.execute_item(id, "drop", amount)


func _drag_pack(_at: Vector2, control: Control, item: Dictionary, slot := "") -> Variant:
	if _closing or not screen.state.is_waiting_for_command():
		return null
	# A drag keeps the pressed slot focused without emitting pressed.
	# Preserve an existing amount when dragging the selected stack.
	if control is InventorySlot and (selected_slot != "" or item != selected):
		_select(item)
	var data := {"inventory_slot": item}
	if selected.get("objectId", -1) == item.get("objectId", 0) and is_instance_valid(_count_spin) and _count_spin.value < _count_spin.max_value:
		data["drop_count"] = _count_spin.value
	_swap_preview = UiTheme.pack_drag(item, screen.state)
	control.set_drag_preview(_swap_preview)
	if slot != "":
		data["gear_slot"] = slot
	return data


## ScrollContainer can move the grid under a stationary pointer while the
## original button still owns the drag. Hit-test the *visible* row both
## when previewing the swap and on release.
func _swap_at_pointer(data: Dictionary) -> InventorySlot:
	if not data.has("inventory_slot") or str(data.inventory_slot.get("publicClass", "")) == "coin" \
			or not _pack.get_global_rect().has_point(_drag_pointer):
		return null
	for slot in _slots:
		if slot.get_global_rect().has_point(_drag_pointer) and str(slot.item.get("publicClass", "")) != "coin" \
				and data.inventory_slot.get("objectId") != slot.item.get("objectId"):
			return slot
	return null


func _update_swap_target(data: Variant) -> void:
	var target := _swap_at_pointer(data) if data is Dictionary else null
	if target == _swap_target:
		return
	if is_instance_valid(_swap_target):
		_swap_target.swap_target = false
	_swap_target = target
	if target:
		target.swap_target = true
		_hint("Swap pack letters   ·   %s ↔ %s   ·   %s" % [
			char(int(data.inventory_slot.selector)), char(int(target.item.selector)), ItemText.card_name(target.item)])
	elif _pack.get_global_rect().has_point(_drag_pointer):
		_hint("")


func _can_drop_in_pack(_at: Vector2, data: Variant) -> bool:
	if not data is Dictionary or not screen.state.is_waiting_for_command() or _closing:
		return false
	if data.has("floor_id"):
		return data.cell == screen.state.map.hero
	if data.has("gear_slot"):
		return data.gear_slot != "alternate"
	if data.has("quick_slot"):
		return true
	return _swap_at_pointer(data) != null


func _drop_in_pack(_at: Vector2, data: Variant) -> void:
	if data.has("floor_id"):
		_take(int(data.floor_id))
	elif data.has("gear_slot"):
		_unequip(str(data.gear_slot), data.inventory_slot)
	elif data.has("quick_slot"):
		screen.quick_items.assign(int(data.quick_slot), 0)
	else:
		var target := _swap_at_pointer(data)
		if not target:
			return
		var from := char(int(data.inventory_slot.selector))
		var to := char(int(target.item.selector))
		screen.input_router.send_sequence("#adjust\n", [{"kind": "item", "keys": from}, {"kind": "yn", "keys": to}])


func _notification(what: int) -> void:
	if what not in [NOTIFICATION_DRAG_BEGIN, NOTIFICATION_DRAG_END] or not is_inside_tree() or _pack == null:
		return
	var data: Variant = get_viewport().gui_get_drag_data() if what == NOTIFICATION_DRAG_BEGIN else null
	set_process(data is Dictionary and data.has("inventory_slot") and not data.has("quick_slot") and not data.has("gear_slot"))
	_update_swap_target(null)
	_update_facts.call_deferred()
	_scroll_direction = 0
	_edge_time = 0.0
	_scroll_remainder = 0.0
	var style := UiTheme.inset_style(8)
	_drag_hint = ""
	if data is Dictionary:
		if data.has("drop_count"):
			_drag_hint = "Drop %d   ·   Equip or pin the full stack" % int(data.drop_count)
		elif data.has("floor_id"):
			_drag_hint = "Pack to pick up   ·   Gear to pick up, then equip   ·   Quick slot to pin"
		elif data.has("quick_slot"):
			_drag_hint = "Quick slot to swap   ·   Pack to unpin"
		elif data.has("gear_slot"):
			_drag_hint = "Pack to take off   ·   Quick slot to pin" if data.gear_slot != "alternate" else "Main hand to swap   ·   Quick slot to pin"
		else:
			_drag_hint = "Gear to equip   ·   Quick slot to pin   ·   Floor to drop   ·   Item to swap letters"
		if not is_processing() and _can_drop_in_pack(Vector2.ZERO, data):
			style.border_color = UiTheme.TEAL
			style.bg_color = Color("113133")
	_pack.get_parent().add_theme_stylebox_override("panel", style)
	_hint("")


func handle_key(event: InputEventKey) -> bool:
	if _closing:
		return true
	if event.ctrl_pressed and event.keycode == KEY_F:
		_search.grab_focus()
		_search.select_all()
		return true
	var focused := get_viewport().gui_get_focus_owner()
	if focused is LineEdit and is_ancestor_of(focused):
		if event.keycode == KEY_ESCAPE:
			focused.release_focus()
			return true
		if focused == _search and event.keycode in [KEY_DOWN, KEY_ENTER, KEY_KP_ENTER]:
			if not _slots.is_empty():
				_select(_slots[0].item)
				_slots[0].grab_focus()
			return true
		return false
	match event.keycode:
		KEY_ESCAPE:
			if is_instance_valid(_popup):
				_close_popup()
			elif _pick_quick >= 0:
				_cancel_pin()
			elif GamepadRouter.active and focused and _detail.is_ancestor_of(focused):
				if selected_slot != "" or not selected.is_empty():
					_focus_current()
				else:
					_stats.grab_focus()
			else:
				close()
			return true
		KEY_ENTER, KEY_KP_ENTER:
			if focused is Button and not focused is InventorySlot:
				return false
			if _pick_quick >= 0 and not selected.is_empty():
				_pick_item(selected)
			else:
				_use_primary()
			return true
		KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN:
			if is_instance_valid(_popup) or selected_slot != "":
				return false
			_move_selection(event.keycode)
			return true
	var text := InputRouter.key_to_nethack(event)
	if text.length() == 1:
		if _pick_quick < 0 and not selected.is_empty():
			for action in ItemActions.for_item(selected, screen.state):
				if _key_hint(str(action.keys)) == text:
					_run(action)
					return true
		if text == "/":
			_search.grab_focus()
			return true
		for item in screen.state.inventory:
			if char(int(item.get("selector", 0))) == text:
				_reveal(item)
				_focus_current()
				return true
	return false


## Right-click an item: its actions right where the pointer is.
func _open_popup(item: Dictionary, at: Vector2) -> void:
	_close_popup()
	_popup = PanelContainer.new()
	UiTheme.frame(_popup, 14, 18)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	_popup.add_child(column)
	var title := Label.new()
	title.text = ItemText.card_name(item)
	title.custom_minimum_size.x = 250
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_override("font", UiTheme.bold_font())
	title.add_theme_color_override("font_color", UiTheme.GOLD)
	column.add_child(title)
	for action in ItemActions.for_item(item, screen.state):
		var button := Button.new()
		button.text = action.label
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(230, 36)
		button.focus_mode = Control.FOCUS_ALL
		match str(action.get("danger", "")):
			"caution": button.add_theme_color_override("font_color", UiTheme.WARN)
			"serious": button.add_theme_color_override("font_color", UiTheme.BAD)
		button.pressed.connect(func() -> void:
			_close_popup()
			_run(action))
		column.add_child(button)
	add_child(_popup)
	_popup.reset_size()
	var view := get_viewport_rect().size
	_popup.position = Vector2(clampf(at.x + 6, 8, maxf(8, view.x - _popup.size.x - 10)), clampf(at.y + 6, 8, maxf(8, view.y - _popup.size.y - 10)))


func _close_popup() -> void:
	if is_instance_valid(_popup):
		_popup.queue_free()
	_popup = null


func _input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_drag_pointer = event.position
		if event is InputEventMouseMotion and not event.relative.is_zero_approx():
			_pointer_moved = true
	if event is InputEventMouseButton and event.pressed and is_instance_valid(_popup):
		if not _popup.get_global_rect().has_point(event.position):
			_close_popup()


## Let a held item reach other rows without a wheel. Only pause near an
## edge to scroll, so crossing the grid to gear or the floor is uneventful.
func _process(delta: float) -> void:
	if _closing or not is_visible_in_tree() or not get_viewport().gui_is_dragging():
		set_process(false)
		return
	_update_swap_target(get_viewport().gui_get_drag_data())
	var bounds := _pack.get_global_rect()
	var direction := 0
	var speed := 0.0
	if bounds.has_point(_drag_pointer):
		var top := _drag_pointer.y - bounds.position.y
		var bottom := bounds.end.y - _drag_pointer.y
		var distance := minf(top, bottom)
		if distance < 40.0:
			direction = -1 if top < bottom else 1
			speed = lerpf(400.0, 95.0, distance / 40.0)
	if direction != _scroll_direction:
		_scroll_direction = direction
		_edge_time = 0.0
		_scroll_remainder = 0.0
	_edge_time += delta
	if direction == 0 or _edge_time < 0.22:
		return
	_scroll_remainder += direction * speed * minf(delta, 0.05)
	_pack.scroll_vertical += int(_scroll_remainder)
	_scroll_remainder -= int(_scroll_remainder)


func _move_selection(keycode: Key) -> void:
	if _slots.is_empty():
		return
	var index := 0
	for i in _slots.size():
		if _slots[i].is_selected:
			index = i
	match keycode:
		KEY_LEFT: index -= 1
		KEY_RIGHT: index += 1
		KEY_UP, KEY_DOWN:
			var neighbor := _vertical_item(_slots[index], -1 if keycode == KEY_UP else 1)
			if neighbor:
				index = _slots.find(neighbor)
	index = clampi(index, 0, _slots.size() - 1)
	_select(_slots[index].item)
	_slots[index].grab_focus()
	_hint(ItemText.display_name(_slots[index].item), true)


func close() -> void:
	if _closing or is_queued_for_deletion():
		return
	_closing = true
	closed.emit()
	hide()
	queue_free()
