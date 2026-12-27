class_name FieldReference
extends VBoxContainer
## Quick reference in the optional Field guide. Use the same item art,
## keycaps and command names as the rest of the interface.

const PACK := [
	["inventory-action-icon", "Item actions", "Click an item. Double-click to use it.", "X opens the pack. Select an item, then press A for actions."],
	["leather-armor", "Equip", "Drag gear to a lit slot. Drag it back to take it off.", "Choose Wear or Wield. B returns to the pack."],
	["pickup-action-icon", "Pick up and drop", "Drag between floor and pack. Pick up & drop lets you choose amounts.", "Pick up & drop lets you choose items and amounts."],
	["dagger", "Pin a shortcut", "Drag to a + slot. Click the shortcut to use it.", "Choose Pin shortcut. LT opens your quick items."],
	["wand-class-icon", "Aim", "Drag a ranged shortcut onto the map. Release on a target.", "Choose a ranged shortcut. Aim with the stick or D-pad."],
	["scroll-class-icon", "Pack letters", "Drag one item onto another to swap letters. Pins stay with the item.", "Change letter moves a stack. Its shortcut stays with it."],
]
const SURVIVAL := [
	["food-ration", "Hungry", "Eat a ration. Old corpses can poison you."],
	["wait-action-icon", "Hurt", "Rest in a safe room to recover health."],
	["floating-eye", "Floating eye", "Keep your distance. A melee hit can leave you frozen."],
	["cockatrice", "Cockatrice", "Bare skin against the bird or its corpse can turn you to stone."],
	["magic-marker", "Elbereth", "Engrave this word in the dust to scare off many foes."],
	["altar", "Prayer", "Prayer takes three turns. Repeated prayers can anger your god."],
	["shopkeeper", "Peaceful creatures", "A blue ring means peaceful. Avoid hitting them."],
	["crystal-ball", "Unknown items", "Cursed gear can stick. An unidentified amulet can kill."],
]
const PAD := [
	["Explore", ["Left stick", "Move or attack"], ["D-pad", "Step"], ["RT + move", "Run"], ["A", "Marked action"], ["L3", "My tile"], ["B", "Back or cancel"]],
	["Map", ["Back", "Full map"], ["D-pad + A", "Choose a square"], ["LB / RB", "Zoom · Find on map"], ["R3", "Look closely"], ["RT + LB", "Spellbook"], ["LB / RB", "Aim · Ceiling / floor"]],
	["Menus", ["X", "Inventory"], ["LT", "Quick items"], ["Y", "Commands"], ["RT + X", "Field guide"], ["RT + RB", "Cast a spell"], ["Start", "Pause or save"]],
]
const ROUTES := [["RT + A", "Search 10 turns"], ["RT + Y", "Follow route"]]
const KEYS := [
	["Explore", ["Click", "Walk or attack"], ["Right-click", "Square actions"], ["Arrows", "Move or attack"], ["Shift + move", "Run"], ["_", "Travel"], ["Tab", "Full map"]],
	["Interact", ["i", "Inventory"], [",", "Pick up"], ["o / c", "Open or close"], ["s", "Search"], ["< / >", "Use stairs"], [";", "Look closely"]],
	["Menus", ["Esc", "Pause or cancel"], ["F1", "Field guide"], ["F2", "History"], ["F3–F7", "Quick items"], ["F8", "Commands"], ["S", "Save and exit"]],
]
const EXTRA := [
	["Items", "drop", "eat", "quaff", "read", "apply", "zap", "throw", "fire"],
	["Equipment", "wield", "swap", "wear", "takeoff", "puton", "remove", "quiver", "adjust"],
	["Magic & dungeon", "cast", "spells", "pray", "offer", "kick", "loot", "force", "untrap"],
]
const MORE := [
	["Look", ["Hover", "Inspect"], [":", "Look here"], ["Wheel", "Zoom"], ["Ctrl +/−", "Zoom"], ["F9", "Find on map"], ["F10", "Walk to mark"], ["Ctrl + X", "Character"]],
	["In a list", ["/", "Search"], ["↓", "Highlight match"], ["Enter", "Choose"], ["Esc", "Leave search"], ["Letter", "Pick item"]],
	["Classic", ["Numpad", "Move"], ["h j k l", "Move straight"], ["y u b n", "Move diagonally"], ["#", "Extended command"], ["?", "Classic help"]],
]


const KEY_GROUPS := [KEYS, EXTRA, MORE]
var filters: HBoxContainer


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 14)


func show_page(index: int, section := 0) -> void:
	filters = null
	alignment = BoxContainer.ALIGNMENT_CENTER
	for child in get_children():
		remove_child(child)
		child.queue_free()
	match index:
		1:
			_illustrations(PACK)
		2:
			if GamepadRouter.active:
				_bindings(PAD)
				_when_offered()
			else:
				_keyboard(section)
		4:
			_illustrations(SURVIVAL)


func _illustrations(entries: Array) -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 24)
	grid.add_theme_constant_override("v_separation", 12)
	add_child(grid)
	for entry in entries:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 14)
		row.custom_minimum_size.y = 76
		grid.add_child(row)
		var art := TextureRect.new()
		art.custom_minimum_size = Vector2(54, 54)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		art.texture = TileResolver.shared().texture(entry[0])
		row.add_child(art)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		copy.add_theme_constant_override("separation", 3)
		row.add_child(copy)
		var title := UiTheme.caption(entry[1], UiTheme.GOLD, 20)
		title.add_theme_font_override("font", UiTheme.bold_font())
		copy.add_child(title)
		var detail := UiTheme.caption(entry[3] if GamepadRouter.active and entry.size() > 3 else entry[2], UiTheme.INK, 18)
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		copy.add_child(detail)


func _when_offered() -> void:
	add_child(HSeparator.new())
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	row.add_child(UiTheme.caption("When shown", UiTheme.TEAL, 19))
	for action in ROUTES:
		var cap := UiTheme.keycap()
		cap.text = action[0]
		cap.add_theme_font_size_override("font_size", 17)
		row.add_child(cap)
		row.add_child(UiTheme.caption(action[1], UiTheme.INK, 18))
	add_child(row)


func _keyboard(section: int) -> void:
	alignment = BoxContainer.ALIGNMENT_BEGIN
	filters = HBoxContainer.new()
	filters.add_theme_constant_override("separation", 8)
	add_child(filters)
	for title in ["Everyday", "Items & magic", "Lists & other keys"]:
		var button := Button.new()
		button.text = title
		button.flat = true
		button.pressed.connect(_select_keys.bind(filters.get_child_count()))
		filters.add_child(button)
	_select_keys(section)


func _select_keys(section: int) -> void:
	if get_child_count() > 1:
		var old := get_child(1)
		remove_child(old)
		old.queue_free()
	for i in filters.get_child_count():
		var button := filters.get_child(i) as Button
		button.add_theme_color_override("font_color", UiTheme.GOLD if i == section else UiTheme.INK_DIM)
		button.flat = i != section
	_bindings(KEY_GROUPS[section])


func _bindings(groups: Array) -> void:
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 20)
	add_child(columns)
	for group in groups:
		var column := VBoxContainer.new()
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		column.add_theme_constant_override("separation", 8)
		columns.add_child(column)
		var heading := UiTheme.caption(group[0], UiTheme.TEAL, 20)
		heading.add_theme_font_override("font", UiTheme.bold_font())
		column.add_child(heading)
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 11)
		grid.add_theme_constant_override("v_separation", 7 if groups == EXTRA else 12)
		column.add_child(grid)
		for item in group.slice(1):
			var binding: Array = item if item is Array else _classic(item)
			if binding.is_empty():
				continue
			var cap := UiTheme.keycap()
			cap.text = binding[0]
			cap.custom_minimum_size = Vector2(42, 30)
			cap.add_theme_font_size_override("font_size", 17)
			cap.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			grid.add_child(cap)
			var action := UiTheme.caption(binding[1], UiTheme.INK, 18)
			action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			action.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			grid.add_child(action)


static func _classic(id: String) -> Array:
	for command in CommandCatalog.COMMANDS:
		if command.id == id:
			return [command.key, command.label.trim_suffix("…")]
	return []


static func find_page(needle: String) -> Vector2i:
	for group in [PACK, SURVIVAL]:
		for entry in group:
			if needle in " ".join(entry.slice(1)).to_lower():
				return Vector2i(1 if group == PACK else 4, 0)
	if GamepadRouter.active and ROUTES.any(func(a: Array) -> bool: return needle in a[1].to_lower()):
		return Vector2i(2, 0)
	for groups in ([PAD] if GamepadRouter.active else KEY_GROUPS):
		for group in groups:
			for row in group.slice(1):
				var binding: Array = row if row is Array else _classic(row)
				if needle in " ".join(binding).to_lower():
					return Vector2i(2, maxi(0, KEY_GROUPS.find(groups)))
	return Vector2i(-1, 0)
