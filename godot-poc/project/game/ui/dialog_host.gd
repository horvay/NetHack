class_name DialogHost
extends CanvasLayer
## Shows the right UI for whatever NetHack is waiting for and hosts the
## player-opened panels (inventory, equipment, palette, history...).
##
## Modal dialogs own the keyboard while open. Direction, map-target and
## "press a key" waits are non-modal hint banners: the map stays clickable
## and classic keys keep flowing to NetHack.

enum GroundMode { PICK_UP, MANAGE, LIGHTEN_LOAD }

var screen: GameScreen
var root: Control
var active: Control
var active_request: Dictionary = {}
var banner: PanelContainer
var banner_label: Label
var banner_chips: HFlowContainer
var _keyboard_hint := ""
var _pad_hint := ""
var _target_detail := ""


static func _strip_symbol(text: String) -> String:
	var found := RegEx.create_from_string("^\\S\\s{2,}(.+)$").search(text.strip_edges())
	return found.get_string(1) if found else text.strip_edges()


## Farlook may list every meaning of a map symbol, followed by the
## actual public observation in parentheses. Keep the full line in
## history and show the specific observation on the map.
static func look_caption(text: String) -> String:
	var line := _strip_symbol(text)
	var detail := line.find(" (")
	if line != text.strip_edges() and detail > 0 and line.left(detail).contains(" or ") and line.ends_with(")"):
		return line.substr(detail + 2).trim_suffix(")")
	return line


## A cell to pick automatically when the next map-target prompt opens
## (set by "Look closely" on a cell).
var pending_target := Vector2i(-1, -1)
var _queued_windows: Array[Dictionary] = []


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	layer = 20
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiTheme.theme()
	add_child(root)
	_build_banner()
	screen.state.request_changed.connect(_on_request)
	screen.state.question_answered.connect(_note_answer)
	screen.state.text_window_shown.connect(_on_text_window)
	screen.state.autodescribe.connect(func(text: String) -> void:
		if banner.visible and str(active_request.get("kind", "")) == "map_target":
			_target_detail = "\n" + look_caption(text)
			relabel_banner())


## A dialog answering NetHack's current request is open (not just an
## "Are you sure?" card).
func _request_dialog_open() -> bool:
	return is_instance_valid(active) and not active.is_queued_for_deletion() and active.has_meta("request_dialog")


func owns_input() -> bool:
	return (is_instance_valid(active) and not active.is_queued_for_deletion()) or blocking_modal() != null


## An "Are you sure?" card on top of everything: it handles its own keys.
func blocking_modal() -> Node:
	for node in get_tree().get_nodes_in_group("blocking_modal"):
		if not node.is_queued_for_deletion():
			return node
	return null


## Asks before a dangerous action (Settings > Ask before dangerous actions).
func confirm_action(action: Dictionary, run: Callable) -> void:
	if str(action.get("danger", "")) == "" or not Motion.confirm_dangerous():
		run.call()
		return
	# A second Yes button (in a different place) adds no protection.
	# If NetHack itself will ask, leave the decision to that prompt.
	# A blind hero can touch a fatal corpse before getting the question.
	if action.get("id") == "eat-floor" and not screen.state.map.blind:
		run.call()
		return
	if action.get("id") == "step" and action.has("trap") and screen.state.request.get("confirms_trap", false) \
			and not screen.state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["conf", "stun"]):
		# The native check in avoid_trap_andor_region covers known
		# traps unless the move is impossible or clearly harmless.
		run.call()
		return
	if action.get("id") == "pray" and screen.state.request.get("confirms_prayer", false):
		run.call()
		return
	screen.input_router.clear_hover()
	var confirm := ConfirmDialog.new()
	var label := str(action.get("label", "Continue")).trim_suffix("…")
	var target: Vector2i = action.get("target", Wayfinding.NONE)
	var subject := ""
	var detail := "This action can hurt your hero."
	match str(action.get("id", "")):
		"stairs":
			label = "Leave the dungeon"
			detail = "Going up these stairs ends this run. To continue later, use Save and exit in the menu."
		"step", "descend-shaft":
			if action.get("trap") in Terrain.SHAFTS:
				detail = QuestionDialog.FALL_RISK
		"eat":
			subject = " " + str(action.get("food", ""))
			detail = str(action.get("food_warning", "Some foods can harm your hero."))
		"eat-floor":
			detail = "You can’t see. Touching some corpses can turn you to stone."
		"puton":
			label = "Put on"
			subject = " this amulet"
			detail = "Some amulets can choke you. A curse can prevent removal."
		"break":
			label = "Break this wand"
			detail = "The wand will be destroyed. Its magic can harm you and anything nearby."
		"pray":
			detail = QuestionDialog.PRAYER_RISK
		"attack":
			label = "Attack"
			detail = "This creature may be friendly."
			if screen.state.map.is_explored(target):
				var cell := screen.state.map.cell(target)
				var pet: bool = (int(cell.get("glyphFlags", 0)) & 0x10) != 0 or "monster.attitude.tame" in cell.get("actionAffordances", [])
				var direction := screen.input_router.direction_name((target - screen.state.map.hero).sign())
				var name := CellDescriber.public_name(cell)
				var article := " your " if pet else " the "
				subject = (" " if name != name.to_lower() else article) + name
				detail = ItemText.sentence(direction) + ("  ·  Your pet" if pet else "  ·  Peaceful")
	confirm.setup(label + subject + "?", detail, label, run)
	if action.get("id") == "attack":
		confirm.card_width = 392
	root.add_child(confirm)
	if action.get("id") in ["attack", "self", "step", "descend-shaft", "eat-floor"] and MapModel.in_bounds(target):
		confirm.avoid_target(screen, target)
	GamepadRouter.focus_dialog.call_deferred(confirm)


func _input(event: InputEvent) -> void:
	if blocking_modal() != null or not owns_input():
		return
	if event is InputEventKey and event.pressed and route_key(active, event):
		get_viewport().set_input_as_handled()


## Pad B, the title overlay and in-game Escape use the same rule. Give
## the field or modal first refusal, then close a plain navigation panel.
static func route_key(dialog: Control, event: InputEventKey) -> bool:
	if dialog.has_method("handle_key") and dialog.handle_key(event):
		return true
	if event.keycode == KEY_ESCAPE:
		if dialog.has_method("close"):
			dialog.close()
		return true
	return false


## A transfer screen hidden while NetHack asks something in the middle of
## its moves ("trouble lifting… Continue?"); it comes back when the
## question closes.
var _suspended: Control
var _reveal_pending := false


func _reveal_transfer_screen() -> void:
	_reveal_pending = false
	if is_instance_valid(active) and not active.is_queued_for_deletion() and not active.visible:
		active.visible = true
		_dim_feed(true)
		GamepadRouter.focus_dialog.call_deferred(active)


func _show(dialog: Control) -> void:
	if is_instance_valid(active) and not active.is_queued_for_deletion() and active != dialog:
		if active.has_meta("keep_under_requests") and (dialog.has_meta("request_dialog") or dialog.has_meta("item_lore")):
			_suspended = active
			_suspended.visible = false
			_reveal_pending = false
		else:
			active.queue_free()
			if is_instance_valid(_suspended) and dialog != _suspended:
				_suspended.queue_free()
				_suspended = null
	active = dialog
	# Small map menus take over the controls. A and Escape now
	# belong to the menu, even if the square underneath has an action.
	screen.hud.action_bar.visible = not (dialog is ContextMenu or dialog is QuickItemMenu or dialog is MovementMenu)
	root.add_child(dialog)
	# A starting focus for keyboard and pad (dialogs that focus a field
	# themselves keep it).
	GamepadRouter.focus_dialog.call_deferred(dialog)
	if dialog.has_signal("closed"):
		dialog.closed.connect(_on_dialog_closed.bind(dialog))
	screen.input_router.clear_hover()
	# NetHack's own questions keep the feed readable: it may hold the context.
	var large := dialog is InventoryScreen or dialog is MovementMenu or dialog is ContextMenu \
		or (dialog is ModalCard and (dialog as ModalCard).card_width >= 700.0)
	_dim_feed(large and not dialog.has_meta("request_dialog"))


## Large panels cover the message feed's corner: fade it back so the two
## never fight for attention.
func _dim_feed(on: bool) -> void:
	screen.hud.feed.dimmed = on
	screen.hud.action_bar.set_tip_covered(on)


func _on_dialog_closed(dialog: Control) -> void:
	if active == dialog:
		active = null
		screen.hud.action_bar.show()
		_dim_feed(false)
		if dialog == _suspended:
			_suspended = null
		elif is_instance_valid(_suspended) and not _suspended.is_queued_for_deletion():
			# The question is answered: the transfer screen takes the input
			# back, but shows only once NetHack has nothing more to ask
			# (another question right after would make it flash).
			active = _suspended
			_suspended = null
			_reveal_pending = true
			if dialog.has_meta("item_lore"):
				# Reading is local. NetHack can already be waiting for
				# the next command when the player closes the entry.
				_reveal_transfer_screen()
				if active is InventoryScreen:
					active.focus_lore.call_deferred()
			return
	if not _queued_windows.is_empty() and not owns_input():
		_on_text_window.call_deferred(_queued_windows.pop_front())


# --- game requests -----------------------------------------------------------------

func _on_request(request: Dictionary) -> void:
	var kind := str(request.get("kind", ""))
	if kind == "command":
		skipped_boxes = 0
	_hide_banner()
	# Answered by the game screen itself a moment from now: don't flash it.
	var answered := screen.input_router.will_answer(request)
	if _reveal_pending and (answered or kind == "command"):
		_reveal_transfer_screen()
	if answered:
		return
	if screen.state.ending:
		# The end chronicle answers NetHack's closing questions itself.
		if _request_dialog_open():
			active.close()
		return
	# Any open request dialog is stale once NetHack moves on.
	if _request_dialog_open() and active_request != request:
		active.close()
	active_request = request
	if screen.input_router.try_aim_wand(request):
		return
	if kind == "yn" and screen.state.auto_confirm_save and str(request.get("query", "")).to_lower().contains("really save"):
		screen.send_keys("y")
		return
	if _native_loot:
		# NetHack's own loot menu was asked for (Loot menu…, or the
		# screen couldn't open): it lasts until NetHack is back at the
		# command prompt after showing something.
		if kind == "command" and _native_loot_seen:
			_native_loot = false
		elif kind != "command":
			_native_loot_seen = true
	if kind == "menu" and _loot_menu_to_screen(request):
		return
	if kind == "menu" and str(screen.state.magic_rows.get(str(request.get("menu_id", "")), {}).get("kind", "")) == "spell":
		# NetHack's spell menus (Z, +, reordering): the spellbook screen.
		var magic: Dictionary = screen.state.magic_rows[str(request.menu_id)]
		if screen.input_router.try_quick_spell(request, magic):
			return
		var spells := SpellsScreen.new()
		spells.set_meta("request_dialog", true)
		spells.setup(screen, request, magic)
		_show(spells)
		return
	if kind == "menu" and str(screen.state.magic_rows.get(str(request.get("menu_id", "")), {}).get("kind", "")) == "skill":
		# NetHack's #enhance: the skills screen.
		var skills := SkillsScreen.new()
		skills.set_meta("request_dialog", true)
		skills.setup(screen, request, screen.state.magic_rows[str(request.get("menu_id", ""))])
		_show(skills)
		return
	if kind == "command":
		if active is InventoryScreen:
			active.reading_lore = ""
		screen.state.next_menu_title = ""
		var count := screen.input_router.manual_count
		if count >= 0:
			var cancel := ["Cancel  Esc", char(27), "Cancel  B"]
			if count == 0:
				_show_banner("Enter a number, then a command.", [cancel])
			else:
				_show_banner("Repeat %d   ·   Choose a command" % count, [
					["Search  s", screen.input_router.finish_count.bind("s"), "Search"],
					["Wait  .", screen.input_router.finish_count.bind("."), "Wait"], cancel])
	if kind == "menu" and ItemPickScreen.routes(request, screen.state):
		# A menu of items from the pack: the inventory's item grid.
		var pick := ItemPickScreen.new()
		pick.set_meta("request_dialog", true)
		pick.setup(screen, request)
		_show(pick)
		return
	if kind == "menu" and OptionsScreen.recognises(request):
		# O: NetHack's options as a settings page.
		var options := OptionsScreen.new()
		options.set_meta("request_dialog", true)
		options.setup(screen, request)
		_show(options)
		return
	if kind == "menu" and not ChoiceScreen.menu_for(request).is_empty():
		# #name, #terrain, / look: their choices as tiles.
		var choice := ChoiceScreen.new()
		choice.set_meta("request_dialog", true)
		choice.setup(screen, request)
		_show(choice)
		return
	match kind:
		"yn":
			var dialog := QuestionDialog.new()
			dialog.set_meta("request_dialog", true)
			dialog.setup(screen, request)
			_show(dialog)
		"line":
			var dialog := LineDialog.new()
			dialog.set_meta("request_dialog", true)
			dialog.setup(screen, request)
			_show(dialog)
			var target := screen.state.cursor
			if dialog._query.to_lower().begins_with("what do you want to call the ") and target in screen.state.wayfinding.pets:
				var resolver := TileResolver.shared()
				dialog.field.right_icon = resolver.texture(resolver.asset_for_cell(screen.state.map.cell(target), screen.state.character))
				dialog.avoid_target(screen, target, UiTheme.TEAL)
		"extcmd":
			var dialog := CommandPalette.new()
			dialog.set_meta("request_dialog", true)
			dialog.setup(screen, "extcmd")
			_show(dialog)
		"menu":
			if _is_document(request):
				var lines := []
				for item in request.get("items", []):
					lines.append({"text": str(item.get("text", "")), "attr": int(item.get("attr", 0))})
				var reader: ModalCard = _document_screen(lines)
				if reader == null:
					reader = TextWindowDialog.new()
					(reader as TextWindowDialog).setup({"lines": lines})
				reader.set_meta("request_dialog", true)
				# NetHack waits for a key to dismiss a read-only menu.
				reader.closed.connect(func() -> void:
					if screen.state.request.get("kind") == "menu":
						screen.send_keys(" "))
				_show(reader)
				return
			var dialog := MenuDialog.new()
			dialog.set_meta("request_dialog", true)
			dialog.setup(screen, request)
			_show(dialog)
		"direction":
			var raw := str(request.get("query", ""))
			var query := raw.strip_edges()
			var offered := screen.state.offered_directions(raw)
			if offered != "":
				query = query.left(query.rfind("[")).strip_edges()
			if query == "" or query.begins_with("Choose a direction"):
				query = "Which direction?"
			var verb := screen.input_router.direction_verb
			var chips := [
				["Ceiling  <", "<", "Ceiling  LB"], ["Here  .", ".", "Here  A"], ["Floor  >", ">", "Floor  RB"],
			].filter(func(chip: Array) -> bool:
				if chip[1] == "." and verb in ["Fire", "Throw"]:
					return false
				# At an ordinary door, opening at the hero, above, and
				# below all mean loot. Only offer the same action once.
				if offered == "" and verb in ["Open", "Close"] and chip[1] != ".":
					if Terrain.classify(screen.state.map.cell(screen.state.map.hero)).kind != Terrain.Kind.DOOR_CLOSED:
						return false
				return screen.state.offers_direction(raw, chip[1]))
			match screen.input_router.spent_magic():
				"cast":
					var title := "Spell committed"
					if screen.state.cast_spell != "":
						title += "  ·  " + screen.state.cast_spell
					_show_banner(title + "  ·  Esc may hit you", chips, title + "  ·  Stick or D-pad to direct")
					return
				"zap":
					chips.append(["Stop  Esc", char(27), "Stop  B"])
					_show_banner("Charge used  ·  Aim the wand", chips, "Charge used  ·  Stick or D-pad to zap")
					return
			chips.append(["Cancel  Esc", char(27), "Cancel  B"])
			if offered != "":
				var valid := screen.input_router._direction_words(offered)
				_show_banner("%s   ·   Choose %s." % [query.trim_suffix(":"), valid], chips)
			else:
				var question := query.trim_suffix(":")
				var pad := (verb if verb != "" else question) + "  ·  Stick or D-pad"
				var hint := question
				if verb in ["Open", "Close"]:
					hint = "Which door to %s?" % verb.to_lower()
				elif verb != "":
					hint = verb + "  ·  Click a target"
				if verb == "Fire":
					var ammo := ItemText.equipped(screen.state, 0x200)
					if not ammo.is_empty():
						var remaining := "%d left" % int(ammo.get("quantity", 1))
						var single := screen.input_router.single_shot
						var shot := "Fire one" if single else "Fire"
						if ItemActions.may_fire_several(ammo):
							if not single:
								shot = "May fire several"
							var change := "Volley" if single else "Fire one"
							chips.push_front([change, screen.input_router.change_shot_limit, change + "  X", 86])
						hint = "%s  ·  %s  ·  Click a target" % [shot, remaining]
						pad = "%s  ·  %s  ·  Stick or D-pad" % [shot, remaining]
				_show_banner(hint, chips, pad)
		"map_target":
			if MapModel.in_bounds(pending_target):
				var cell := pending_target
				pending_target = Vector2i(-1, -1)
				screen.send_map_click(cell)
			elif _getpos_purpose(request) == "travel":
				# _ travel: the places the hero knows on this level, one click
				# each (NetHack's < > _ keys still jump the cursor).
				var chips: Array = []
				var places := travel_destinations().slice(0, 6)
				var seen := {}
				for place in places:
					seen[place[0]] = int(seen.get(place[0], 0)) + 1
				for place in places:
					var cell: Vector2i = place[1]
					var label := str(place[0])
					if int(seen[label]) > 1:
						# Two fountains: say which ("Fountain, 8 east").
						label += ", " + _bearing(cell - screen.state.map.hero)
					chips.append([label, func() -> void: screen.send_map_click(cell)])
				chips.append(["Travel  .", ".", "Travel  A"])
				chips.append(["Cancel  Esc", char(27), "Cancel  B"])
				_show_banner("Travel where?   Click a tile or use the arrows.", chips, "Travel where?   D-pad  Browse")
			elif _getpos_purpose(request) == "terrain":
				# #terrain: NetHack shows the level as remembered until a key;
				# its own words say which view ("Showing known terrain and
				# traps only...").
				var said: Array = screen.state.messages.recent(3).filter(func(m: Dictionary) -> bool: return str(m.get("text", "")).begins_with("Showing ") and str(m.get("text", "")).ends_with(" only..."))
				var view := str(said[-1].get("text", "")).trim_suffix("...") if not said.is_empty() else "Showing the terrain you remember"
				_show_banner(view + ".", [["Return  Esc", char(27), "Return  B"]])
			else:
				var title := "Look" if _getpos_purpose(request) == "look" else "Choose a tile"
				_show_banner(title + "   ·   Click a tile or use the arrows.",
					[["Select  .", ".", "Select  A"], ["Cancel  Esc", char(27), "Cancel  B"]],
					title + "   ·   Stick or D-pad")
		"key":
			_show_banner("Press any key to continue.", [["Continue", " "]], "Press A to continue.")


func _is_document(request: Dictionary) -> bool:
	if int(request.get("how", 0)) != 0:
		return false
	if not screen.state.magic_rows.get(str(request.get("menu_id", "")), {}).is_empty():
		return false
	for item in request.get("items", []):
		if int(item.get("selector", 0)) != 0 or int(item.get("glyph", -1)) > 0 and ItemText.icon(item, screen.state) != null:
			return false
	return true


func _on_text_window(window: Dictionary) -> void:
	if screen.state.ending:
		return
	if active is InventoryScreen and active.reading_lore != "":
		var lore := TextWindowDialog.new()
		lore.set_meta("item_lore", true)
		lore.setup(window, active.reading_lore)
		active.reading_lore = ""
		_show(lore)
		return
	if owns_input():
		_queued_windows.append(window)
		return
	var dialog: ModalCard = _document_screen(window.get("lines", []))
	if dialog == null:
		dialog = TextWindowDialog.new()
		(dialog as TextWindowDialog).setup(window)
	_show(dialog)


## NetHack's documents with a screen of their own, recognised by their text
## (^X attributes…); null: the plain reader.
func _document_screen(lines: Array) -> ModalCard:
	if CharacterSheet.recognises(lines):
		var sheet := CharacterSheet.new()
		sheet.setup(screen, lines)
		return sheet
	if CodexScreen.recognises(lines):
		var codex := CodexScreen.new()
		codex.setup(screen, lines)
		return codex
	if OverviewScreen.recognises(lines):
		var overview := OverviewScreen.new()
		overview.setup(screen, lines)
		return overview
	var shop := ShopLedgerScreen.kind_of(lines)
	if shop != "":
		var ledger := ShopLedgerScreen.new()
		ledger.setup(screen, lines, shop)
		return ledger
	var beasts := BestiaryScreen.kind_of(lines)
	if beasts != "":
		var bestiary := BestiaryScreen.new()
		bestiary.setup(lines, beasts)
		return bestiary
	var record := RecordScreen.kind_of(lines)
	if record != "":
		var doc := RecordScreen.new()
		doc.setup(lines, record, screen.state.character)
		return doc
	return null


# --- banner ----------------------------------------------------------------------

func _build_banner() -> void:
	banner = PanelContainer.new()
	UiTheme.frame(banner, 12, 16)
	banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner.offset_top = 16
	banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	banner.mouse_filter = Control.MOUSE_FILTER_STOP
	banner.mouse_entered.connect(screen.input_router.clear_hover)
	banner.visible = false
	root.add_child(banner)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	banner.add_child(column)
	banner_label = UiTheme.caption("", UiTheme.GOLD.lightened(0.25), 19)
	banner_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(banner_label)
	banner_chips = HFlowContainer.new()
	banner_chips.alignment = FlowContainer.ALIGNMENT_CENTER
	banner_chips.add_theme_constant_override("h_separation", 6)
	banner_chips.add_theme_constant_override("v_separation", 5)
	column.add_child(banner_chips)
	root.resized.connect(_fit_banner)
	screen.hud.hero_card.resized.connect(_fit_banner)
	screen.hud.minimap.size_changed.connect(_fit_banner)


func _fit_banner() -> void:
	if banner.visible:
		banner.offset_top = 30.0 if screen.danger and screen.danger.panel.visible else 16.0
		var compact := screen.hud.banner_space() < 420
		if compact != banner.get_meta("compact", false):
			banner.set_meta("compact", compact)
			UiTheme.frame(banner, 8 if compact else 12, 16)
			banner_chips.add_theme_constant_override("h_separation", 4 if compact else 6)
		var tight := compact and banner_chips.get_child_count() == 4
		banner_label.add_theme_font_size_override("font_size", 17 if tight else 19)
		for button: Button in banner_chips.get_children():
			var size := 15 if compact and banner_chips.get_child_count() >= 4 else 17
			if button.get_theme_font_size("font_size") != size:
				button.add_theme_font_size_override("font_size", size)
			# Keep all four aim controls on one line when switching
			# between volley and single shot, including after resize.
			if banner_chips.get_child_count() == 4:
				var padding := 4.0 if tight else 8.0
				for mode in ["normal", "hover", "pressed", "disabled", "focus"]:
					var style := button.get_theme_stylebox(mode)
					if style.content_margin_left != padding:
						style.content_margin_left = padding
						style.content_margin_right = padding
		screen.hud.place_banner(banner, 724.0)


## Update existing controls in place when changing devices. Replacing a
## hovered button on mouse-down would lose the click that switched back.
func relabel_banner() -> void:
	if not banner.visible:
		return
	banner_label.text = GamepadRouter.hint(_keyboard_hint, _pad_hint) + _target_detail
	for button: Button in banner_chips.get_children():
		var text := GamepadRouter.hint(button.get_meta("keyboard"), button.get_meta("pad"))
		button.text = text if Motion.key_hints() else text.get_slice("  ", 0)
	_fit_banner()
	_fit_banner.call_deferred()


func show_aim(row: Dictionary, on_target := false) -> void:
	var wand := row.has("wand")
	var title := "Zap  ·  Costs 1 charge" if wand else "%s  ·  %d Power" % [ItemText.sentence(str(row.name)), int(row.pwCost)]
	_show_banner(title + ("  ·  Click a target to cast" if on_target else "  ·  Aim straight or diagonally"), [
		["Ceiling  <", "<", "Ceiling  LB"], ["Self  .", ".", "Self  A"], ["Floor  >", ">", "Floor  RB"],
		["Cancel  Esc", char(27), "Cancel  B"]], title + ("  ·  Stick or D-pad to zap" if wand else "  ·  Stick or D-pad to cast"))


func _show_banner(text: String, chips: Array = [], pad_text := "") -> void:
	_keyboard_hint = text
	_pad_hint = pad_text if pad_text != "" else text
	_target_detail = ""
	for child in banner_chips.get_children():
		banner_chips.remove_child(child)
		child.queue_free()
	for chip in chips:
		var button := Button.new()
		button.set_meta("keyboard", chip[0])
		button.set_meta("pad", chip[2] if chip.size() >= 3 else chip[0])
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		# Keep the neighboring Ceiling button out from under a second
		# click when Fire one changes to the shorter Volley label.
		button.custom_minimum_size = Vector2(chip[3] if chip.size() > 3 else 0, 36)
		button.add_theme_font_size_override("font_size", 17)
		if chip[1] is Callable or chip[1] != char(27):
			UiTheme.accent_button(button, UiTheme.TEAL)
		button.pressed.connect(_answer_banner.bind(chip[1], active_request))
		banner_chips.add_child(button)
		if chips.size() == 4:
			# Room for controller hints beside all four actions at large scale.
			for state in ["normal", "hover", "pressed", "disabled", "focus"]:
				button.add_theme_stylebox_override(state, button.get_theme_stylebox(state).duplicate())
	banner.visible = true
	relabel_banner()
	banner.modulate.a = 0.0
	banner.create_tween().tween_property(banner, "modulate:a", 1.0, 0.12)


func _answer_banner(answer: Variant, request: Dictionary) -> void:
	if not banner.visible or not is_same(request, screen.state.request):
		return
	if answer is Callable:
		answer.call()
	elif not screen.input_router.prepared_magic.is_empty():
		if answer == char(27):
			screen.input_router.cancel_target()
		else:
			screen.input_router.answer_direction(str(answer))
	elif answer == char(27):
		if screen.input_router.manual_count >= 0:
			screen.input_router.finish_count(char(27))
		else:
			screen.send_keycode(27)
	elif request.get("kind") == "direction":
		screen.input_router.answer_direction(str(answer))
	else:
		screen.send_keys(str(answer))


## Where the hero can travel on this level, nearest first: [label, cell]
## for each stair, ladder, altar, throne, fountain, sink and grave seen.
const TRAVEL_PLACES := {25: "Up stairs", 26: "Down stairs", 27: "Up ladder", 28: "Down ladder", 29: "Up stairs",
	30: "Down stairs to another branch", 31: "Up ladder", 32: "Down ladder to another branch", 33: "Altar", 34: "Grave", 35: "Throne",
	36: "Sink", 37: "Fountain", 65: "Magic portal"}


func is_travel_target() -> bool:
	var request := screen.state.request
	return request.get("kind") == "map_target" and _getpos_purpose(request) == "travel"


## What NetHack's map target is for: the core's tag ("travel", "terrain"),
## or for an older core NetHack's own line just before it.
func _getpos_purpose(request: Dictionary) -> String:
	var tagged := str((request.get("event", {}) as Dictionary).get("getposPurpose", ""))
	if tagged != "":
		return tagged
	for m in screen.state.messages.recent(3):
		var text := str(m.get("text", ""))
		if text == "Pick a monster, object or location.":
			return "look"
		if text == "Where do you want to travel to?":
			return "travel"
		if text.begins_with("Showing ") and text.ends_with(" only..."):
			return "terrain"
	return ""


## "8 east", "3 north-west": how far and which way, in squares.
static func _bearing(delta: Vector2i) -> String:
	var ns := "north" if delta.y < 0 else ("south" if delta.y > 0 else "")
	var ew := "west" if delta.x < 0 else ("east" if delta.x > 0 else "")
	var way := ns + ("-" if ns != "" and ew != "" else "") + ew
	return "%d %s" % [maxi(absi(delta.x), absi(delta.y)), way]


func travel_destinations() -> Array:
	var found: Array = []
	var map := screen.state.map
	for y in MapModel.HEIGHT:
		for x in MapModel.WIDTH:
			var pos := Vector2i(x, y)
			if pos == map.hero or not map.is_explored(pos):
				continue
			var cmap := int(Terrain.classify(map.cell(pos)).get("cmap", -1))
			if TRAVEL_PLACES.has(cmap):
				found.append([TRAVEL_PLACES[cmap], pos, (pos - map.hero).length_squared()])
	found.sort_custom(func(a: Array, b: Array) -> bool: return a[2] < b[2])
	return found


func _hide_banner() -> void:
	banner.visible = false


# --- player-opened panels -----------------------------------------------------------

func open_panel(name: String) -> void:
	if is_instance_valid(active) and not active.is_queued_for_deletion() and not active.has_meta("request_dialog"):
		active.close()
	var panel: Control = null
	match name:
		"quick_items":
			var shortcuts := QuickItemMenu.new()
			shortcuts.setup(screen)
			panel = shortcuts
		"movement":
			var movement := MovementMenu.new()
			movement.setup(screen)
			panel = movement
		"palette":
			var palette := CommandPalette.new()
			palette.setup(screen, "ui")
			panel = palette
		"history":
			var history := HistoryPanel.new()
			history.setup(screen)
			panel = history
		"game_menu":
			var menu := GameMenu.new()
			menu.setup(screen)
			panel = menu
		"inventory", "food", "healing":
			var inventory := InventoryScreen.new()
			if name == "food":
				inventory.category = "food"
			if name == "healing" or (name == "inventory" and screen.state.status.low_health()):
				inventory.selected = ItemActions.supply(screen.state, "healing")
			if name == "food" or (inventory.selected.is_empty() and screen.state.status.hunger() in ["Hungry", "Weak", "Fainting"]):
				inventory.selected = ItemActions.supply(screen.state, "food")
			inventory.setup(screen)
			panel = inventory
		"equipment":
			var equipment := EquipmentScreen.new()
			equipment.setup(screen)
			panel = equipment
		"help":
			var help := HelpScreen.new()
			help.setup(screen)
			panel = help
		"settings":
			var settings := SettingsScreen.new()
			settings.setup(screen)
			panel = settings
	if panel:
		_show(panel)


const CONTAINER_WORDS := ["box", "chest", "bag", "sack", "icebox"]
var _container_serial := 0


## NetHack's "Do what with the large box?" menu (#loot typed, Alt-L, the
## palette, applying a carried bag, or the action bar's Open when the
## direct path wanted NetHack to open it first) becomes the two-pane
## screen: NetHack has opened the container (its locks, traps, cat and a
## cursed bag's losses done), Godot answers "do nothing" ("done" when
## opening already took the turn), and once NetHack is back at the command
## prompt the screen opens that container. With several containers picked
## in "Loot which containers?", each one's screen opens after the last
## closes. Two containers with the same name keep NetHack's menu (only it
## knows which one it means).
var _loot_redirect_queue: Array = []
var _native_loot := false
var _native_loot_seen := false
var _loot_prompt := RegEx.create_from_string("(?i)^(?:(?:the |your |\\S+'s )?(.+?) is (?:now )?empty\\.\\s+do what with it\\?|do what with (the |your |\\S+'s )?(.+?)\\?)")


## The pack letter last given at "What do you want to use or apply?".
var _last_applied := ""
# Count answers, since two boxes in the same pile can have identical names.
var skipped_boxes := 0


func _note_answer(query: String, key: String) -> void:
	if key == "n" and QuestionDialog.is_box_lock(query.to_lower()):
		skipped_boxes += 1
	if query.to_lower().contains("use or apply"):
		_last_applied = key


## Shows NetHack's own loot menu for the next open (Loot menu…).
func want_native_loot() -> void:
	_native_loot = true
	_native_loot_seen = false


func _loot_menu_to_screen(request: Dictionary) -> bool:
	var prompt := str(request.get("prompt", "")).strip_edges()
	var m := _loot_prompt.search(prompt)
	if m == null:
		return false
	if _native_loot:
		_native_loot = false
		return false
	var carried := prompt.to_lower().begins_with("your ") or m.get_string(2).to_lower() == "your "
	var name := (m.get_string(1) if m.get_string(1) != "" else m.get_string(3)).to_lower()
	# "large box named stash", "bag called holding": the pile and the pack
	# name the type.
	name = name.get_slice(" named ", 0).get_slice(" called ", 0)
	var pool := carried_containers() if carried else containers_here()
	var named := pool.filter(func(i: Dictionary) -> bool: return ItemText.display_name(i).to_lower().contains(name))
	if named.size() > 1 and carried and _last_applied != "":
		# Two bags alike in the pack: the one just applied.
		named = named.filter(func(i: Dictionary) -> bool: return char(int(i.get("selector", 0))) == _last_applied)
	if named.size() != 1:
		return false
	var answer := ""
	var next := ""
	for row in request.get("items", []):
		var text := str(row.get("text", "")).to_lower().strip_edges()
		var selector := int(row.get("selector", 0))
		if selector <= 0:
			continue
		if text.contains("do nothing") or text == "done":
			answer = char(selector)
		elif text.contains("next container"):
			next = char(selector)
	if answer == "":
		return false
	# More containers picked: go on to the next one (each gets its screen).
	_loot_redirect_queue.append(named[0])
	screen.send_keys((next if next != "" else answer) + ("\n" if int(request.get("how", 0)) == 2 else ""))
	if _loot_redirect_queue.size() == 1:
		_open_redirected_containers()
	return true


func _open_redirected_containers() -> void:
	var deadline := Time.get_ticks_msec() + 10000
	while not screen.state.is_waiting_for_command() and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	await get_tree().process_frame
	while not _loot_redirect_queue.is_empty() and screen.state.is_waiting_for_command():
		var box: Dictionary = _loot_redirect_queue.pop_front()
		var view: Variant = await open_container(box, true)
		if view is ContainerScreen and not _loot_redirect_queue.is_empty():
			await (view as ContainerScreen).closed
	_loot_redirect_queue.clear()


## NetHack's own way of opening a container: #loot on the floor, apply
## for one in the pack.
func open_natively(box: Dictionary) -> void:
	var held := carried_containers().filter(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == int(box.get("objectId", -1)))
	if held.is_empty():
		screen.input_router.send_command("#loot\n")
	else:
		screen.input_router.send_item_command("a" + char(int(held[0].get("selector", 0))))


## Containers in the pack.
func carried_containers() -> Array:
	return screen.state.inventory.filter(func(i: Dictionary) -> bool:
		var name := ItemText.display_name(i).to_lower()
		return int(i.get("objectId", 0)) > 0 and CONTAINER_WORDS.any(func(w: String) -> bool: return name.contains(w)))


## Containers on the hero's square, from the ground pile NetHack showed.
func containers_here() -> Array:
	var found := []
	for item in screen.state.map.pile(screen.state.map.hero):
		var name := str(item.get("displayName", "")).to_lower()
		for word in CONTAINER_WORDS:
			if name.contains(word) and int(item.get("objectId", 0)) > 0:
				found.append(item)
				break
	return found


## Opens the two-pane container screen when the bridge can show the contents
## directly; otherwise (locked, trapped, several containers, NetHack-only
## cases) it quietly runs NetHack's own #loot so nothing is revealed early.
## from_menu: NetHack's own #loot or apply has just opened it (its "Do what
## with…?" menu was redirected here). Returns the screen, or null.
func open_container(chosen: Dictionary = {}, from_menu := false) -> ContainerScreen:
	var boxes := containers_here()
	if chosen.is_empty() and (boxes.size() != 1 or not screen.state.is_waiting_for_command()):
		# NetHack asks which container; its "Do what with…?" menu then comes
		# back here (_loot_menu_to_screen).
		screen.input_router.send_command("#loot\n")
		return null
	var box: Dictionary = chosen if not chosen.is_empty() else boxes[0]
	_container_serial += 1
	var session_id := "gd-loot-%d" % _container_serial
	# Lambdas capture locals by value: collect into a shared dictionary.
	var received := {}
	var on_contents := func(event: Dictionary) -> void:
		if str(event.get("sessionId", "")) == session_id:
			received["snapshot"] = event
	# Some refusals carry no sessionId: any snapshot result ends the wait.
	var on_result := func(family: String, stage: String, event: Dictionary) -> void:
		var sid := str(event.get("sessionId", session_id))
		if family == "container_snapshot" and sid == session_id and stage in ["confirmed", "rejected"]:
			received["outcome"] = stage
			received["reason"] = str(event.get("reason", ""))
	screen.state.container_contents.connect(on_contents)
	screen.state.direct_result.connect(on_result)
	screen.session.send_container_snapshot(int(box.get("objectId", 0)), session_id)
	var deadline := Time.get_ticks_msec() + 12000
	while not received.has("outcome") and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	screen.state.container_contents.disconnect(on_contents)
	screen.state.direct_result.disconnect(on_result)
	var snapshot: Dictionary = received.get("snapshot", {})
	if received.get("outcome", "") != "confirmed" or snapshot.is_empty():
		# NetHack's own #loot, once it is back at the command prompt.
		deadline = Time.get_ticks_msec() + 10000
		while not screen.state.is_waiting_for_command() and Time.get_ticks_msec() < deadline:
			await get_tree().process_frame
		if not screen.state.is_waiting_for_command():
			return null
		if from_menu:
			# NetHack has opened it and the direct path still can't take it
			# (overloaded, no hands free…): never run NetHack's command a
			# second time (it would roll its random parts again). Say why;
			# the next open shows NetHack's own menu.
			want_native_loot()
			screen.hud.feed.flash_notice("NetHack's own menu is needed for that one (%s): open it again." % ContainerScreen.refusal_sentence(str(received.get("reason", ""))).trim_suffix("."))
			return null
		# The direct path wants NetHack to open it first (locked, trapped, a
		# cursed bag, a confused hero…): NetHack's own #loot or apply, whose
		# "Do what with…?" menu comes back here.
		open_natively(box)
		return null
	var view := ContainerScreen.new()
	# The container snapshot has its latest display name. Keep the glyph
	# and appearance already known from the floor or inventory.
	view.setup(screen, box.merged(snapshot.get("container", {}), true), snapshot, session_id)
	screen.hud.pile_peek._hide()
	_show(view)
	return view


## The floor-and-pack screen for the pile under the hero. NetHack's own
## pickup menu instead when the pile isn't known, or holds shop goods
## (the direct transfer refuses those).
func open_ground(mode := GroundMode.PICK_UP) -> void:
	var for_drop := mode != GroundMode.PICK_UP
	var items: Array = screen.state.map.pile(screen.state.map.hero)
	var shop := items.any(func(i: Dictionary) -> bool:
		var text := str(i.get("displayName", "")).to_lower()
		return text.contains("for sale") or text.contains("zorkmid") or str(i.get("ownership", {}).get("state", "owned")) != "owned")
	# In a shop dropping is selling: NetHack's own D asks about each price.
	shop = shop or str(screen.state.status.text(StatusModel.Field.TERRAIN)).to_lower().contains("shop")
	if (items.size() < 2 and not for_drop) or shop or not screen.state.is_waiting_for_command():
		screen.input_router.send_command("D" if for_drop else ",")
		return
	var view := ContainerScreen.new()
	view.setup_ground(screen, mode == GroundMode.LIGHTEN_LOAD)
	# The screen lists the pile: the corner peek would only repeat it.
	screen.hud.pile_peek._hide()
	_show(view)


func open_context_menu(cell: Vector2i, at: Vector2, box_only := false, focus_action := "") -> void:
	var actions := CellActions.for_cell(screen.state, cell)
	if actions.is_empty():
		return
	# Repeated passage clicks stop at a boulder. Keep the accent,
	# first choice and Enter on inspection until a push is chosen.
	if focus_action == "look":
		for action in actions:
			action.primary = action.id == "look"
	var menu := ContextMenu.new()
	menu.setup(screen, cell, actions, screen.world.screen_of_cell(cell) if GamepadRouter.active else at, box_only)
	# A named L3 shortcut opens the same full menu, with its choice ready.
	# Keep the safe default when a risky action would skip confirmation.
	if focus_action != "":
		for action in actions:
			if action.id != focus_action or (action.has("danger") and not Motion.confirm_dangerous()):
				continue
			for button in menu._buttons:
				if button.get_meta("action") == focus_action and not button.disabled:
					menu.set_meta("safe_focus", button)
					break
	_show(menu)
