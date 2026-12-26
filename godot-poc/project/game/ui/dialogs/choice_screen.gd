class_name ChoiceScreen
extends ModalCard
## NetHack's small pick-one menus as large tiles, one per choice, each with
## its art and NetHack's own words:
##   - #name / C "What do you want to name?";
##   - #terrain "View which?";
##   - / "What do you want to look at:";
##   - ? "Select one item:", NetHack's help.
## A click or the row's letter answers, as in NetHack; Enter takes the
## highlighted (preselected) choice; Esc cancels.

## Per menu: [prompt prefix, title, subtitle, [[row text prefix, icon id
## (, title of the item menu NetHack opens next)], ...]].
const MENUS := [
	["What do you want to name", "Name or call", "Give a name to one thing, or call a whole kind of thing something.", [
		["a monster", "newt"], ["a particular object", "pickup-action-icon"], ["the type of an object in inventory", "potion-class-icon"],
		["the type of an object upon the floor", "gem-class-icon"], ["the type of an object on discoveries", "crystal-ball"],
		["record an annotation", "magic-mapping"]]],
	["View which", "Show terrain", "See the level as you remember it, with things out of the way.", [
		["known map without monsters, objects, and traps", "magic-mapping"], ["known map without monsters and objects", "arrow-trap"],
		["known map without monsters", "large-box"], ["full map", "crystal-ball"], ["legend of base-36", "magic-mapping"]]],
	["What do you want to look at", "Look at", "Pick what to look up.", [
		["something on the map", "valid-position-marker"], ["something you're carrying", "pickup-action-icon", "Look up which item?"],
		["something else", "lenses"], ["nearby monsters", "newt"], ["all monsters", "floating-eye"],
		["nearby objects", "large-box"], ["all objects", "gem-class-icon"], ["nearby traps", "arrow-trap"],
		["all seen or remembered traps", "arrow-trap"], ["nearby engravings", "engraving"], ["all seen or remembered engravings", "engraving"]]],
	["Select one item", "NetHack's help", "NetHack's own guides and lists.  (F1 is this game's quick help.)", [
		["About NetHack", "crystal-ball"], ["Long description", "spellbook-class-icon"], ["List of game commands", "scroll-class-icon"],
		["Concise history", "parchment-spellbook"], ["Info on a character", "lenses"], ["Info on what a given key", "magic-marker"],
		["List of game options", "tool-class-icon"], ["Longer explanation of game options", "spellbook-class-icon"],
		["Using the", "tool-class-icon"], ["Full list of keyboard", "scroll-class-icon"], ["List of extended", "scroll-class-icon"],
		["List menu control", "movement-hint-icon"], ["Description of NetHack's command line", "blank-paper"],
		["The NetHack license", "blank-paper"], ["Support information", "crystal-ball"], ["List of wizard-mode", "wand-class-icon"],
		["", "tool-class-icon"]]],
]

var screen: GameScreen
var request: Dictionary
var choices: Array = []  # [{selector, text, icon, preselected, button}]
var _answered := false


## The menu's entry in MENUS, or [] when this isn't one of them.
static func menu_for(request: Dictionary) -> Array:
	var prompt := str(request.get("prompt", "")).strip_edges()
	for menu in MENUS:
		if not prompt.begins_with(menu[0]):
			continue
		# Only NetHack's own rows: "What do you want to name?" is also the
		# title of the pack list for naming one object.
		for item in request.get("items", []):
			var text := str(item.get("text", "")).strip_edges()
			if int(item.get("selector", 0)) != 0 and text != "" and not (menu[3] as Array).any(func(pair: Array) -> bool: return text.begins_with(str(pair[0]))):
				return []
		return menu
	return []


func setup(game_screen: GameScreen, p_request: Dictionary) -> void:
	screen = game_screen
	request = p_request
	var menu := menu_for(request)
	card_width = 860.0
	set_title(menu[1], menu[2])
	for item in request.get("items", []):
		var selector := int(item.get("selector", 0))
		var text := str(item.get("text", "")).strip_edges()
		if selector == 0 or text == "":
			continue
		var icon := ""
		var then := ""
		for pair in menu[3]:
			if text.begins_with(pair[0]):
				icon = pair[1]
				then = pair[2] if pair.size() > 2 else ""
				break
		choices.append({"selector": char(selector), "text": text, "icon": icon, "then": then, "preselected": int(item.get("itemflags", 0)) & 0x1 != 0,
			"group": char(int(item.get("groupAccelerator", 0))) if int(item.get("groupAccelerator", 0)) > 0 else ""})
	_build()
	var cancel := add_footer_button("Cancel  Esc", _cancel)
	if not has_meta("safe_focus"):
		set_meta("safe_focus", cancel)


func _build() -> void:
	# Long menus (NetHack's help) get smaller tiles, four across.
	var compact := choices.size() > 12
	if compact:
		card_width = 1180.0
	var grid := GridContainer.new()
	grid.columns = 4 if compact else (3 if choices.size() != 4 else 2)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	var rows := ceili(float(choices.size()) / grid.columns)
	scroll_body(grid, rows * (136 if compact else 162) - 12)
	var focus: Button = null
	for choice in choices:
		var button := _tile(choice, compact)
		choice["button"] = button
		grid.add_child(button)
		if bool(choice.preselected):
			focus = button
	# Only what NetHack preselected starts focused; otherwise Enter picks
	# nothing, as in tty.
	if focus:
		set_meta("safe_focus", focus)


func _tile(choice: Dictionary, compact := false) -> Button:
	var button := Button.new()
	button.name = "Choice_%s" % choice.selector
	button.custom_minimum_size = Vector2(212, 124 if compact else 150)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.tooltip_text = str(choice.text)
	var lit := bool(choice.preselected)
	button.add_theme_stylebox_override("normal", UiTheme.panel_style(Color(UiTheme.GOLD, 0.12) if lit else Color(1, 1, 1, 0.04), Color(UiTheme.GOLD, 0.7) if lit else Color(1, 1, 1, 0.12), 12, 1, 0))
	button.add_theme_stylebox_override("hover", UiTheme.panel_style(Color(UiTheme.GOLD, 0.16), Color(UiTheme.GOLD, 0.9), 12, 2, 0))
	button.add_theme_stylebox_override("focus", UiTheme.panel_style(Color.TRANSPARENT, UiTheme.TEAL, 12, 3, 0))
	button.add_theme_stylebox_override("pressed", UiTheme.panel_style(Color(UiTheme.GOLD, 0.24), Color(UiTheme.GOLD, 1.0), 12, 2, 0))
	button.pressed.connect(_pick.bind(choice))
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(column)
	var resolver := TileResolver.shared()
	if str(choice.icon) != "" and resolver.has_asset(str(choice.icon)):
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(0, 34 if compact else 60)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.texture = resolver.texture(str(choice.icon))
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(icon)
	var label := Label.new()
	label.text = str(choice.text).substr(0, 1).to_upper() + str(choice.text).substr(1)
	# Keep the two keystrokes in a quoted command together when wrapping.
	label.text = label.text.replace("'m O'", "'m\u00a0O'")
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", UiTheme.INK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(label)
	var key := Label.new()
	key.text = str(choice.selector)
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key.add_theme_font_override("font", UiTheme.bold_font())
	key.add_theme_font_size_override("font_size", 14)
	key.add_theme_color_override("font_color", UiTheme.GOLD)
	key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(key)
	return button


func _pick(choice: Dictionary) -> void:
	if _answered:
		return
	_answered = true
	screen.state.next_menu_title = str(choice.then)
	screen.send_keys(str(choice.selector))
	close()


func _cancel() -> void:
	if not _answered:
		_answered = true
		screen.send_keycode(27)
	close()


func handle_key(event: InputEventKey) -> bool:
	if not event.pressed:
		return true
	if event.keycode == KEY_ESCAPE:
		_cancel()
		return true
	# Enter on a tile picks it; with no tile focused it picks nothing (tty).
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER] and not get_viewport().gui_get_focus_owner() in choices.map(func(c: Dictionary) -> Variant: return c.get("button")):
		_answered = true
		screen.send_keys("\n")
		close()
		return true
	if event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_TAB]:
		return false
	var typed := InputRouter.key_to_nethack(event)
	for choice in choices:
		if typed != "" and str(choice.selector) == typed:
			_pick(choice)
			return true
	# NetHack's hidden keys for these menus ("/ y", "C n"…).
	for choice in choices:
		if typed != "" and str(choice.group) == typed:
			_pick(choice)
			return true
	return true
