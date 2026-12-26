class_name QuickItemMenu
extends ModalCard
## A controller can reach the same five shortcuts without navigating the
## inventory. Moving focus only previews the action. A chooses, X inspects.

var screen: GameScreen
var buttons: Array[Button] = []
var _items: Array[Dictionary] = []
var _verbs: Array[Dictionary] = []
var _spells: Array[String] = []
var _detail := UiTheme.caption("", UiTheme.INK, 20)
var _inspect: Button
var _index := 0


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	card_width = 768
	set_title("Quick items")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	body.add_child(row)
	for i in QuickItems.COUNT:
		var item := screen.quick_items.item_at(i)
		var spell := screen.quick_items.spell_at(i)
		_spells.append(spell)
		var action := ItemActions.primary(item, screen.state) if not item.is_empty() else {}
		_items.append(item)
		_verbs.append(action)
		var button := Button.new()
		button.text = QuickItems.verb(action) if not item.is_empty() else "+  Assign"
		button.custom_minimum_size = Vector2(108, 108)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_constant_override("v_separation", 6)
		var alternate := screen.quick_items.swap_target(action)
		button.icon = ItemText.icon(item if alternate.is_empty() else alternate, screen.state)
		if spell != "":
			button.icon = SpellsScreen.icon_for(spell)
			button.text = SpellsScreen.short_name(spell)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 54)
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		button.focus_entered.connect(_preview.bind(i))
		button.pressed.connect(_use.bind(i))
		buttons.append(button)
		row.add_child(button)
	_detail.custom_minimum_size.y = 62
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(_detail)
	_inspect = add_footer_button("Inspect  X", inspect)
	add_footer_button("Close  Esc", close)
	_index = screen.quick_items.last_used
	_preview(_index)
	set_meta("safe_focus", buttons[_index])


func _preview(index: int) -> void:
	_index = index
	var item := _items[index]
	_inspect.disabled = item.is_empty()
	var action_name := QuickItems.verb(_verbs[index]) if not item.is_empty() else "Assign"
	subtitle_label.text = "Stick or D-pad  ·  A  " + action_name
	subtitle_label.show()
	_detail.text = "%s   ·   %s" % [str(_verbs[index].label).trim_suffix("…"), ItemText.display_name(item)] if not item.is_empty() else "Choose an item for slot %d" % (index + 1)
	if _verbs[index].get("id") == "zap" and not ItemActions.undirected_wand(item):
		subtitle_label.text = "Stick or D-pad  ·  A  Aim"
		_detail.text = "%s  ·  Costs 1 charge" % ItemText.display_name(item)
	var alternate := screen.quick_items.swap_target(_verbs[index])
	if not alternate.is_empty():
		_detail.text = "Swap to " + ItemText.card_name(alternate).to_lower()
	if _spells[index] != "":
		_inspect.disabled = false
		var spell := _spells[index]
		var cost := screen.quick_items.spell_cost(spell)
		var action := "Aim" if spell in SpellsScreen.DIRECTIONAL else "Cast"
		subtitle_label.text = "Stick or D-pad  ·  A  " + action
		_detail.text = action + " " + spell
		if cost > screen.state.status.energy():
			_detail.text = "%s  ·  Need %d Power" % [ItemText.sentence(spell), cost]
		elif cost > 0:
			_detail.text += "  ·  %d Power" % cost
	for i in buttons.size():
		if i == index:
			UiTheme.accent_button(buttons[i], UiTheme.TEAL)
		else:
			buttons[i].add_theme_color_override("font_color", UiTheme.INK_DIM if _items[i].is_empty() and _spells[i] == "" else UiTheme.INK)
			buttons[i].remove_theme_stylebox_override("normal")
			buttons[i].remove_theme_stylebox_override("hover")
			buttons[i].remove_theme_font_override("font")


func inspect() -> void:
	if _inspect.disabled:
		return
	close()
	screen.input_router.inspect_quick(_index, screen.quick_items.swap_target(_verbs[_index]))


func _use(index: int) -> void:
	close()
	var item := _items[index]
	if _spells[index] != "":
		screen.input_router.use_quick_spell(index, _spells[index])
	elif item.is_empty():
		screen.input_router.inspect_quick(index)
	else:
		screen.input_router.use_quick(index, int(item.objectId), str(_verbs[index].id))


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	return false
