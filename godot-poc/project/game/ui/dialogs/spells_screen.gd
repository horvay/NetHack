class_name SpellsScreen
extends ModalCard
## NetHack's spell menus (Z to cast, + to view and reorder) as a grid of
## spell cards: the spell's art, its school, level, Pw cost (greyed when the
## hero hasn't the Pw), a failure bar and how well it is remembered.
##
## NetHack still does everything: a card (or its classic letter) answers
## NetHack's menu, so casting, reordering ("swap a with…": NetHack's second
## menu comes back here) and sorting (+, NetHack's own sort menu) all go
## through NetHack. Esc closes.

## Spells that always ask for a direction on success (spelleffects).
## Fireball and cone of cold switch to area targeting with skill.
const DIRECTIONAL := [
	"force bolt", "sleep", "magic missile", "knock", "slow monster", "wizard lock",
	"dig", "turn undead", "polymorph", "teleport away", "cancellation", "finger of death",
	"healing", "extra healing", "drain life", "stone to flesh",
]

## One short effect alongside cost and failure chance. Show only the
## spells NetHack lists in this menu.
const EFFECTS := {
	"dig": "Tunnel through rock", "magic missile": "Bouncing magic ray",
	"fireball": "Blast with fire", "cone of cold": "Freeze targets",
	"sleep": "Put a target to sleep", "finger of death": "Lethal ray",
	"light": "Light the area", "detect monsters": "Reveal creatures",
	"healing": "Restore Health", "knock": "Unlock doors and boxes",
	"force bolt": "Strike a foe or break doors and boulders", "confuse monster": "Confuse with a touch",
	"cure blindness": "Restore sight", "drain life": "Drain a living target",
	"slow monster": "Slow a creature", "wizard lock": "Seal a doorway or box",
	"create monster": "Summon a creature", "detect food": "Locate food",
	"cause fear": "Frighten nearby creatures", "clairvoyance": "Map the area around you",
	"cure sickness": "Remove illness", "charm monster": "Befriend nearby creatures",
	"haste self": "Temporary speed boost", "detect unseen": "Reveal hidden dangers",
	"levitation": "Float above the floor", "extra healing": "Restore more Health",
	"restore ability": "Recover lost attributes", "invisibility": "Become invisible",
	"detect treasure": "Locate valuables", "remove curse": "Lift curses on equipment",
	"magic mapping": "Reveal the level layout", "identify": "Learn what an item does",
	"turn undead": "Drive off undead", "polymorph": "Change a target’s form",
	"teleport away": "Relocate a target", "create familiar": "Call a companion",
	"cancellation": "Strip away magic", "protection": "Temporary armor boost",
	"jumping": "Leap to another square", "stone to flesh": "Transform stone into flesh",
	"chain lightning": "Shock several targets",
}

var screen: GameScreen
var request: Dictionary = {}
var rows: Array = []
var mode := "view"  # "cast", "view", "swap"
var _answered := false
var _sort_selector := ""
var _pins: Dictionary = {}
var _replacing := ""
var _replacements: QuickBar
var _slot_label: Label


func setup(game_screen: GameScreen, p_request: Dictionary, magic: Dictionary) -> void:
	screen = game_screen
	request = p_request
	rows = magic.get("rows", [])
	var prompt := str(request.get("prompt", ""))
	var lower := prompt.to_lower()
	mode = "cast" if lower.contains("cast") else ("swap" if lower.contains("swap") else "view")
	# NetHack's "[sort spells]" row (view mode, two spells or more).
	for item in request.get("items", []):
		if str(item.get("text", "")).to_lower().contains("sort spells") and int(item.get("selector", 0)) > 0:
			_sort_selector = char(int(item.get("selector", 0)))
	card_width = 1100.0
	match mode:
		"cast":
			var power := "Power   %d / %d" % [screen.state.status.energy(), screen.state.status.energy_max()]
			if not GamepadRouter.active and Motion.key_hints():
				power += "     ·     Letter keys cast immediately"
			set_title("Cast a spell", power)
		"swap":
			set_title("Reorder spells", "Choose a spell to swap with.")
		_:
			set_title("Spellbook", "Choose a spell to reorder it." if rows.size() > 1 else "")
	_build()
	if mode != "swap":
		screen.quick_items.changed.connect(_refresh_pins)
		_refresh_pins()
	if _sort_selector != "":
		add_footer_button("Sort…" if GamepadRouter.active or not Motion.key_hints() else "Sort…  %s" % _sort_selector, func() -> void: _answer(_sort_selector))
	var close_button := add_footer_button("Close  Esc", _cancel)
	set_meta("safe_focus", close_button)
	if GamepadRouter.active and mode == "cast":
		for row in rows:
			if int(row.pwCost) <= screen.state.status.energy() and int(row.failure) < 100:
				set_meta("safe_focus", find_child("Spell_" + str(row.name).replace(" ", "_"), true, false))
				break


func _build() -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	# A full bar opens five replacement choices below the spell cards.
	fit_height(scroll, mini(560, 118 * ceili(rows.size() / 2.0) + 10), 210 if mode == "swap" else 332)
	scroll.add_child(grid)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	if rows.is_empty():
		var none := Label.new()
		none.text = "You don't know any spells."
		none.theme_type_variation = "CaptionLabel"
		body.add_child(none)
	for row in rows:
		grid.add_child(_spell_card(row))


func _spell_card(row: Dictionary) -> Control:
	var name := str(row.get("name", ""))
	var selector := str(row.get("selector", ""))
	var pw := int(row.get("pwCost", 0))
	var failure := int(row.get("failure", 0))
	var short_of_pw := mode == "cast" and pw > screen.state.status.energy()
	var button := Button.new()
	button.name = "Spell_%s" % name.replace(" ", "_")
	button.disabled = short_of_pw
	button.set_meta("spell", row)
	button.custom_minimum_size = Vector2(450, 108)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_stylebox_override("normal", UiTheme.button_style(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.1), 10))
	var aim := mode == "cast" and name in DIRECTIONAL and not short_of_pw
	button.pressed.connect(func() -> void:
		if aim and not _answered and is_same(request, screen.state.request):
			_answered = true
			close()
			screen.input_router.prepare_spell(row)
		else:
			_answer(selector))
	var line := HBoxContainer.new()
	line.set_anchors_preset(Control.PRESET_FULL_RECT)
	line.offset_left = 10
	line.offset_right = -12
	line.add_theme_constant_override("separation", 12)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(line)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(56, 56)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = icon_for(name)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if short_of_pw:
		icon.modulate = Color(1, 1, 1, 0.4)
	line.add_child(icon)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override("separation", 2)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_child(words)
	var title := Label.new()
	title.text = ItemText.sentence(name)
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.tooltip_text = title.text
	if not GamepadRouter.active and Motion.key_hints():
		var key := UiTheme.keycap()
		key.text = selector
		button.add_child(key)
	title.add_theme_font_override("font", UiTheme.bold_font())
	title.add_theme_font_size_override("font_size", 19)
	title.add_theme_color_override("font_color", UiTheme.INK_DIM if short_of_pw else UiTheme.INK)
	var heading := HBoxContainer.new()
	heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	if mode == "cast":
		var verb := "Aim" if aim else "Cast"
		var text := "Need %d Power" % pw if short_of_pw else "%s  ·  %d Power" % [verb, pw]
		var cost := UiTheme.caption(text, UiTheme.BAD if short_of_pw else UiTheme.TEAL, 17)
		heading.add_child(cost)
	words.add_child(heading)
	if EFFECTS.has(name):
		var effect := UiTheme.caption(EFFECTS[name], UiTheme.INK, 16)
		effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.add_child(effect)
	var facts := Label.new()
	var school := str(row.get("school", ""))
	facts.text = "%s  ·  Level %d  ·  %sMemory %s" % [school.capitalize(), int(row.get("level", 0)),
		"%d Power  ·  " % pw if mode != "cast" else "", str(row.get("status", ""))]
	facts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	facts.add_theme_font_size_override("font_size", 14)
	facts.add_theme_color_override("font_color", UiTheme.INK_DIM)
	words.add_child(facts)
	var bar := SpellFailureBar.new()
	bar.failure = failure
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(bar)
	if mode != "swap":
		var pin := Button.new()
		pin.name = "Pin_" + name.replace(" ", "_")
		pin.custom_minimum_size = Vector2(98, 29)
		pin.add_theme_font_size_override("font_size", 15)
		pin.focus_mode = Control.FOCUS_ALL
		pin.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pin.pressed.connect(_pin.bind(name))
		bottom.add_child(pin)
		_pins[name] = pin
	words.add_child(bottom)
	return button


func _refresh_pins() -> void:
	for spell: String in _pins:
		var button: Button = _pins[spell]
		var slot := screen.quick_items.ids.find(spell)
		var full := not screen.quick_items.ids.has(0)
		var key := "  F%d" % (slot + 3) if Motion.key_hints() and not GamepadRouter.active else ""
		button.text = "Unpin" + key if slot >= 0 else ("Replace…" if full else "Pin to bar")
		button.add_theme_color_override("font_color", UiTheme.GOLD if slot >= 0 else UiTheme.TEAL)


func _pin(spell: String) -> void:
	var slot := screen.quick_items.ids.find(spell)
	if slot >= 0:
		screen.quick_items.assign(slot, 0)
	elif screen.quick_items.ids.has(0):
		screen.quick_items.pin_spell(screen.quick_items.ids.find(0), spell)
	else:
		# Full bar. The player chooses which shortcut to replace.
		_replacing = spell
		if not is_instance_valid(_replacements):
			_slot_label = UiTheme.caption("", UiTheme.GOLD, 18)
			body.add_child(_slot_label)
			_replacements = QuickBar.new()
			_replacements.setup(screen, true)
			_replacements.choose.connect(_replace_pin)
			body.add_child(_replacements)
		_slot_label.text = "Choose a slot for " + ItemText.sentence(spell)
		_slot_label.show()
		_replacements.show()
		_replacements.buttons[0].grab_focus()
		return
	if is_instance_valid(_replacements):
		_slot_label.hide()
		_replacements.hide()


func _replace_pin(slot: int) -> void:
	screen.quick_items.pin_spell(slot, _replacing)
	_slot_label.hide()
	_replacements.hide()
	_pins[_replacing].grab_focus()


static func short_name(spell: String) -> String:
	var short := {"force bolt": "Bolt", "magic missile": "Missile", "wizard lock": "Lock",
		"finger of death": "Death", "extra healing": "Heal+", "drain life": "Drain", "cone of cold": "Cold",
		"detect food": "Food", "detect monsters": "Foes", "detect treasure": "Treasure", "detect unseen": "Unseen",
		"slow monster": "Slow", "teleport away": "Teleport", "turn undead": "Turn", "stone to flesh": "Flesh",
		"cure blindness": "Sight", "cure sickness": "Cure", "magic mapping": "Map"}
	return str(short.get(spell, ItemText.sentence(spell)))


static func icon_for(name: String) -> Texture2D:
	var resolver := TileResolver.shared()
	# The spellbook's art (class-checked: "protection" is also a ring).
	var id := resolver.asset_for_cell({"char": "+", "semanticKind": "object", "semanticName": name, "semanticKnown": true})
	if id == "" or not resolver.has_asset(id):
		id = "spellbook-class-icon"
	return resolver.texture(id) if resolver.has_asset(id) else null


func _answer(selector: String) -> void:
	if selector == "" or _answered:
		return
	_answered = true
	screen.send_keys(selector)
	close()


func _cancel() -> void:
	if not _answered:
		_answered = true
		screen.send_keycode(27)
	close()


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		_cancel()
		return true
	var typed := InputRouter.key_to_nethack(event)
	if typed == "":
		return false
	if typed == _sort_selector:
		_answer(typed)
		return true
	for row in rows:
		if str(row.get("selector", "")) == typed:
			_answer(typed)
			return true
	return false
