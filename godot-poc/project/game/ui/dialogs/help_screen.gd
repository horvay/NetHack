class_name HelpScreen
extends ModalCard
## The field guide: how to play, every control, what the screen is showing,
## and the survival lore new heroes learn the hard way.

const PAGES := [
	["Basics", """[b]Your quest[/b]
Find the Amulet of Yendor in the Dungeons of Doom and bring it back up. Death is permanent. Take your time. The dungeon waits for you to act.

[b]Take a step[/b]
Click a nearby square to move. Click farther away on a square you have seen to travel. Use the arrows or [color=#f1c579]h j k l y u b n[/color] for a single step. Walking into a hostile monster attacks it. You can swap places with a pet.

[b]Find an action[/b]
Hover to inspect. Right-click a square for its actions. Drag the map to look around. Click your hero or Here for actions where you stand. Open Commands to browse by topic or search by name.

[b]Manage your pack[/b]
Click Inventory or press [color=#f1c579]i[/color]. Drag gear to a highlighted slot, or click an item to see its actions. See Pack for stacking and shortcuts.

[b]Aim and cancel[/b]
When a direction is needed, hover to preview it and click to choose. Right-click or press Esc to cancel."""],
	["Pack", """[b]What can I do with this?[/b]
Select an item to see its name and the actions your hero can try. Double-click to use the first action. Esc or a right-click cancels a drag. Right-click for a menu. Press [color=#f1c579]Ctrl+F[/color] to search the pack.

[b]Wear, wield and remove[/b]
Drag something onto the portrait or a highlighted slot. To put it away, drag it from its slot into your pack. Select a slot to see what fits. Changing several layers takes several turns.

[b]Quick items[/b]
Drag any item onto a quick slot, or select a plus and then choose an item. On the map, click the shortcut or use [color=#f1c579]F3–F7[/color]. Its label tells you what will happen. Right-click to inspect it. Right-click inside the pack to unpin. Drag shortcuts to rearrange them. Drag Throw, Zap or Fire onto the map to aim along a straight line or diagonal. Release off the line to cancel. Pinning and rearranging shortcuts cost no turns.

[b]Move items[/b]
On the map, drag a row from At your feet to Inventory or a quick slot. For one item, drag the Pick up button. In Inventory, drag from At your feet into the pack or a quick slot. Drop on gear to pick up and equip in separate actions. Drag back to the floor to drop. Open Pick up & drop to select multiple stacks. Set an amount with − and +, or type it in. Drag the selection across or use the buttons. Bags and chests work the same way. The Loot menu reopens the container with the classic choices.

[b]Inventory letters[/b]
Drag between pack items to swap letters. Hold near the top or bottom to scroll. A quick item stays with the object when its letter changes."""],
	["Controls", """[b]Movement[/b]   arrows · numpad · h j k l y u b n · Shift to run · click to travel · [color=#e2b65f]_[/color] travel · [color=#e2b65f]<[/color] [color=#e2b65f]>[/color] stairs
[b]Looking[/b]   hover to inspect · right-click for actions · [color=#e2b65f];[/color] look at · [color=#e2b65f]:[/color] look here · Tab map overview · Ctrl +/- or wheel to zoom
[b]Items[/b]   [color=#e2b65f]i[/color] pack · [color=#e2b65f],[/color] pick up · [color=#e2b65f]d[/color] drop · [color=#e2b65f]e[/color] eat · [color=#e2b65f]q[/color] drink · [color=#e2b65f]r[/color] read · [color=#e2b65f]a[/color] apply · [color=#e2b65f]z[/color] zap · [color=#e2b65f]t[/color] throw · [color=#e2b65f]f[/color] fire
[b]Equipment[/b]   [color=#e2b65f]w[/color] wield · [color=#e2b65f]x[/color] swap weapons · [color=#e2b65f]W[/color] wear · [color=#e2b65f]T[/color] take off · [color=#e2b65f]P[/color] put on · [color=#e2b65f]R[/color] remove · [color=#e2b65f]Q[/color] quiver
[b]Magic & gods[/b]   [color=#e2b65f]Z[/color] cast · [color=#e2b65f]+[/color] spells · [color=#e2b65f]#pray[/color] · [color=#e2b65f]#offer[/color]
[b]Doors & the world[/b]   [color=#e2b65f]o[/color] open · [color=#e2b65f]c[/color] close · Ctrl+D kick · [color=#e2b65f]s[/color] search · [color=#e2b65f]#loot[/color] · [color=#e2b65f]#force[/color] · [color=#e2b65f]#untrap[/color]
[b]Game[/b]   Esc menu · F2 message history · Ctrl+X character · [color=#e2b65f]S[/color] save and exit · [color=#e2b65f]?[/color] NetHack's own help

[b]Controller[/b]
Use the left stick to move in eight directions or the D-pad to move in four. Hold RT to run. A acts on your square. B cancels. LT opens quick items. X opens Inventory, Y opens Commands and Start pauses. Click the right stick to look. Back toggles the map. The bumpers zoom, or aim up and down during a direction prompt.

Use the letters NetHack offers in a prompt. In a long item list, press [color=#f1c579]/[/color] to search. Down highlights a match. Enter chooses the highlighted item. Esc leaves the search or cancels the prompt. Commands or [color=#f1c579]F8[/color] opens the action list. Type [color=#f1c579]#[/color] to enter an extended command."""],
	["Map", """[b]Look around[/b]
Drag the dungeon to pan. The wheel and the minimap’s − and + buttons zoom the view. Click the level name or press Tab for an overview. Click Center hero or press Esc to return. Moving the camera costs no turns.

[b]Choose how to move[/b]
Click Walk on the action bar. Run keeps going in a direction until something stops you. Fight once attacks a nearby square and switches back to Walk. Press Esc to return to Walk at any time. Travel lets you pick a known landmark. Look and Map are here too.

[b]Light and memory[/b]
Squares you can see right now are lit. Places you remember but cannot see fade to cold blue-gray — monsters there may have moved. Black is unexplored. You can try one step into an adjacent dark square, even when blind. Hover to check the direction.

[b]Rings under creatures[/b]
[color=#5af08c]Green[/color] — your pet.  [color=#73b3ff]Blue[/color] — peaceful (attacking angers them, and sometimes your god).  No ring — assume hostile.

[b]Glows[/b]
Stairs shimmer gold so you can find the way down. Fountains glow blue, altars glow warm, lava burns.

[b]Items[/b]
A gold dot on an item means a pile. In your pack, a blue frame means blessed, red means cursed, and white means uncursed — when you know. Unidentified items show only what your hero can see."""],
	["Survival", """• [b]Eat when Hungry[/b] — but be careful with corpses: old ones are poisonous and some are deadly.
• [b]Pray when in real trouble[/b] (very low HP, Weak from hunger) — but not too often. Your god needs time between favors.
• [b]Engrave Elbereth[/b] in the dust ([color=#e2b65f]E[/color], then [color=#e2b65f]-[/color] for fingers) to scare most monsters away.
• [b]Don't anger peacefuls[/b], shopkeepers or your god.
• [b]Unknown potions, scrolls and wands[/b] are a gamble. Price-identify in shops, or test them when it is safe.
• [b]Floating eyes[/b] (blue spheres): never hit them in melee.
• [b]Cockatrices[/b]: never touch or eat them without gloves and a cure.
• [b]Rest with[/b] [color=#e2b65f]20s[/color] to recover HP, but not where monsters gather.
• [b]Save often[/b] — [color=#e2b65f]S[/color] saves and exits; continue from the title screen."""],
]

var screen: GameScreen
var _text: RichTextLabel
var _tabs: HBoxContainer
var _scroll: ScrollContainer
var _manual: TextEdit
var _manual_bar: HBoxContainer
var _sections: OptionButton
var _matches: Label
var _search: LineEdit
var _page := 0


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	card_width = 940.0
	set_title("Field guide")
	_tabs = HBoxContainer.new()
	_tabs.add_theme_constant_override("separation", 6)
	body.add_child(_tabs)
	for i in PAGES.size() + 1:
		var button := Button.new()
		button.text = PAGES[i][0] if i < PAGES.size() else "Manual"
		button.custom_minimum_size = Vector2(0, 42)
		button.focus_mode = Control.FOCUS_ALL
		button.pressed.connect(_show.bind(i))
		_tabs.add_child(button)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.add_child(spacer)
	_search = LineEdit.new()
	_search.placeholder_text = "Search the guide…"
	_search.custom_minimum_size = Vector2(280, 40)
	_search.text_submitted.connect(_find)
	_tabs.add_child(_search)
	var scroll := ScrollContainer.new()
	_scroll = scroll
	fit_height(scroll, 560, 230)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	_manual = TextEdit.new()
	_manual.editable = false
	fit_height(_manual, 560, 274)
	_manual.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_manual.add_theme_font_override("font", UiTheme.body_font())
	_manual.add_theme_font_size_override("font_size", 18)
	_manual.add_theme_color_override("font_readonly_color", UiTheme.INK)
	_manual.add_theme_stylebox_override("read_only", UiTheme.panel_style(Color("0b0c11"), Color(1, 1, 1, 0.06), 6, 1, 0))
	_manual.add_theme_color_override("search_result_color", Color(UiTheme.GOLD, 0.35))
	_manual.add_theme_color_override("search_result_border_color", UiTheme.GOLD)
	_manual.add_theme_color_override("selection_color", Color(UiTheme.GOLD, 0.45))
	_manual.visible = false
	# Manual tools: jump to a section, and where the search is.
	_manual_bar = HBoxContainer.new()
	_manual_bar.add_theme_constant_override("separation", 10)
	_manual_bar.visible = false
	body.add_child(_manual_bar)
	_sections = OptionButton.new()
	_sections.custom_minimum_size = Vector2(520, 38)
	_sections.fit_to_longest_item = false
	_sections.item_selected.connect(func(index: int) -> void:
		var line := _sections.get_item_id(index)
		_manual.set_caret_line(line)
		_manual.set_line_as_first_visible(line))
	_manual_bar.add_child(_sections)
	_matches = Label.new()
	_matches.theme_type_variation = "CaptionLabel"
	_manual_bar.add_child(_matches)
	body.add_child(_manual)
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	_text.fit_content = true
	_text.custom_minimum_size = Vector2(880, 0)
	_text.add_theme_font_override("normal_font", UiTheme.body_font())
	_text.add_theme_font_override("bold_font", UiTheme.bold_font())
	_text.add_theme_font_size_override("normal_font_size", 20)
	_text.add_theme_font_size_override("bold_font_size", 20)
	_text.add_theme_color_override("default_color", UiTheme.INK)
	_text.add_theme_constant_override("line_separation", 3)
	scroll.add_child(_text)
	add_footer_button("Close  Esc", close, true)
	_show(0)


func _show(index: int) -> void:
	_page = index
	var manual := index >= PAGES.size()
	_scroll.visible = not manual
	_manual.visible = manual
	_manual_bar.visible = manual
	if manual:
		if _manual.text == "":
			# NetHack's Guidebook, reflowed by tools/clean_guidebook.py.
			_manual.text = FileAccess.get_file_as_string("res://assets/text/manual.txt")
			var heading := RegEx.create_from_string("^(\\d+)(\\.\\d+)?\\.\\s\\s(\\S.*)$")
			for line in _manual.get_line_count():
				var found := heading.search(_manual.get_line(line))
				if found:
					var sub := found.get_string(2) != ""
					_sections.add_item(("      " if sub else "") + _manual.get_line(line), line)
	else:
		_text.text = PAGES[index][1]
	for i in PAGES.size() + 1:
		var button: Button = _tabs.get_child(i)
		if i == index:
			button.add_theme_stylebox_override("normal", UiTheme.button_style(Color("2c2414"), Color(UiTheme.GOLD, 0.85), 6))
		else:
			button.remove_theme_stylebox_override("normal")


## Enter in the search box: in the manual, jump to the next match; on the
## guide pages, open the first page that mentions the words.
func _find(query: String) -> void:
	var needle := query.strip_edges()
	if needle == "":
		return
	if _page < PAGES.size():
		for i in PAGES.size():
			if str(PAGES[i][1]).to_lower().contains(needle.to_lower()):
				_show(i)
				return
		_show(PAGES.size())
	var from_line := _manual.get_caret_line()
	var from_col := _manual.get_caret_column() + 1
	if from_col > _manual.get_line(from_line).length():
		from_line = (from_line + 1) % maxi(1, _manual.get_line_count())
		from_col = 0
	var found := _manual.search(needle, 0, from_line, from_col)
	if found.x < 0:
		found = _manual.search(needle, 0, 0, 0)
	_manual.set_search_text(needle)
	_count_matches(needle, found)
	if found.x >= 0:
		_manual.select(found.y, found.x, found.y, found.x + needle.length())
		_manual.set_caret_line(found.y)
		_manual.set_caret_column(found.x)
		_manual.center_viewport_to_caret()


## "3 of 17 matches" for the search in the manual.
func _count_matches(needle: String, current: Vector2i) -> void:
	var total := 0
	var index := 0
	var lower := needle.to_lower()
	for line in _manual.get_line_count():
		var text := _manual.get_line(line).to_lower()
		var at := text.find(lower)
		while at >= 0:
			total += 1
			if line == current.y and at == current.x:
				index = total
			at = text.find(lower, at + 1)
	_matches.text = ("%d of %d %s" % [index, total, "match" if total == 1 else "matches"]) if total > 0 else "No matches"
	# Keep the section list on the section the match is in.
	for i in range(_sections.item_count - 1, -1, -1):
		if _sections.get_item_id(i) <= current.y:
			_sections.select(i)
			break


func handle_key(event: InputEventKey) -> bool:
	if _search.has_focus():
		if event.keycode == KEY_ESCAPE:
			_search.release_focus()
			return true
		return false
	match event.keycode:
		KEY_ESCAPE:
			close()
			return true
		KEY_LEFT, KEY_RIGHT:
			if not (get_viewport().gui_get_focus_owner() is OptionButton):
				_show(clampi(_page + (1 if event.keycode == KEY_RIGHT else -1), 0, PAGES.size()))
				return true
	return false
