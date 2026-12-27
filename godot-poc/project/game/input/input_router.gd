class_name InputRouter
extends Node
## Routes player input. Classic NetHack keys reach the game whenever no
## dialog owns the keyboard, exactly as typed. On top of that: arrows,
## numpad and Home/End/PgUp/PgDn move; the mouse hovers to inspect,
## left-clicks to move/travel/pick targets and right-clicks for actions.

var screen: GameScreen
var _mouse_cell := Vector2i(-1, -1)
var _held_button := MOUSE_BUTTON_NONE
var _press_at := Vector2.ZERO
var _camera_start := Vector2.ZERO
var _pressed_cell := Vector2i(-1, -1)
## A moving camera can replace the floor under a player's repeated
## clicks with an adjacent wall. Keep a deliberate search one click.
var _walk_point := Vector2.INF
var _walk_target := Wayfinding.NONE
var _walk_origin := Wayfinding.NONE
var _walk_time := 0
var _panning := false
## Keep NetHack at the spell or wand selection until the player aims.
## Pressing Cancel here still costs no turn, charge or Power.
var prepared_magic: Dictionary = {}
var _prepared_menu: Dictionary = {}
var _magic_command := ""
var direction_verb := ""
var single_shot := false
const DIRECTION_VERBS := {"f": "Fire", "t": "Throw", "o": "Open", "c": "Close", "F": "Attack", "\u0004": "Kick"}
var _quick_spell := ""
var _pending_wand := 0
var _spell_target := Wayfinding.NONE

const ARROWS := {KEY_LEFT: "h", KEY_RIGHT: "l", KEY_UP: "k", KEY_DOWN: "j", KEY_HOME: "y", KEY_PAGEUP: "u", KEY_END: "b", KEY_PAGEDOWN: "n"}
const NUMPAD := {KEY_KP_1: "b", KEY_KP_2: "j", KEY_KP_3: "n", KEY_KP_4: "h", KEY_KP_5: ".", KEY_KP_6: "l", KEY_KP_7: "y", KEY_KP_8: "k", KEY_KP_9: "u"}


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	screen.state.request_changed.connect(_on_request_ready)
	get_window().focus_exited.connect(_cancel_pointer)
	screen.state.hero_moved.connect(func(_from: Vector2i, _to: Vector2i) -> void: clear_hover())


## A gesture can start only in unhandled input on the map, never on an
## item, panel or the HUD. Track it here so a release over the UI ends a
## drag without firing either a map click or an underlying button.
func _input(event: InputEvent) -> void:
	if _walk_point != Vector2.INF and (event is InputEventKey or event is InputEventJoypadButton \
			or (event is InputEventMouse and event.position.distance_to(_walk_point) > 8.0) \
			or (event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT)):
		_walk_point = Vector2.INF
	# A held object owns the gesture. Escape and a secondary click return
	# it to its source, leaving both the dialog and the turn untouched.
	if get_viewport().gui_is_dragging():
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_ESCAPE:
				get_viewport().gui_cancel_drag()
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			get_viewport().gui_cancel_drag()
			get_viewport().set_input_as_handled()
		return
	if _held_button == MOUSE_BUTTON_NONE:
		return
	if screen.dialogs.owns_input() or not can_use_map_actions() or event is InputEventKey or event is InputEventJoypadButton:
		_cancel_pointer()
	elif event is InputEventMouseMotion:
		var offset: Vector2 = event.position - _press_at
		if not _panning and offset.length() > 7.0:
			_panning = true
			clear_hover()
			Input.set_default_cursor_shape(Input.CURSOR_DRAG)
		if _panning:
			screen.world.pan_to(_camera_start - offset / screen.world.camera.zoom)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton:
		var walk: bool = not event.pressed and event.button_index == _held_button and _held_button == MOUSE_BUTTON_LEFT \
			and not _panning and _press_at.distance_to(event.position) <= 7.0
		_cancel_pointer()
		if walk:
			click_cell(_pressed_cell, _press_at)
		get_viewport().set_input_as_handled()


func _cancel_pointer() -> void:
	if _panning:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	_held_button = MOUSE_BUTTON_NONE
	_panning = false


func _exit_tree() -> void:
	_cancel_pointer()


func _unhandled_input(event: InputEvent) -> void:
	if screen.dialogs.owns_input():
		return
	if event is InputEventKey:
		_handle_key(event as InputEventKey)
	elif event is InputEventMouseMotion:
		_handle_motion(event as InputEventMouseMotion)
	elif event is InputEventMouseButton:
		_handle_button(event as InputEventMouseButton)


# --- keyboard --------------------------------------------------------------------

func _handle_key(event: InputEventKey) -> void:
	if not event.pressed:
		return
	# A key never waits for animation: cut any replay short.
	screen.world.skip_animation()
	var keycode := event.keycode
	# UI shortcuts that have no classic meaning.
	if keycode == KEY_TAB and not event.ctrl_pressed:
		screen.world.toggle_overview()
		get_viewport().set_input_as_handled()
		return
	if keycode in [KEY_F9, KEY_F10] and screen.hud.action_bar.landmarks.is_visible_in_tree():
		if not event.echo:
			if keycode == KEY_F9:
				screen.hud.action_bar.landmarks.cycle(-1 if event.shift_pressed else 1)
			else:
				screen.hud.action_bar.landmarks.travel()
		get_viewport().set_input_as_handled()
		return
	if keycode >= KEY_F3 and keycode < KEY_F3 + QuickItems.COUNT and not event.ctrl_pressed and not event.alt_pressed:
		if not event.echo and not _count_pending and screen.state.is_waiting_for_command():
			var index := int(keycode - KEY_F3)
			var item := screen.quick_items.item_at(index)
			var spell := screen.quick_items.spell_at(index)
			if spell != "":
				use_quick_spell(index, spell)
			elif item.is_empty():
				inspect_quick(index)
			else:
				use_quick(index, int(item.objectId), str(ItemActions.primary(item, screen.state).id))
		get_viewport().set_input_as_handled()
		return
	if keycode == KEY_F8:
		if not event.echo and can_use_map_actions():
			open_ui("palette")
		get_viewport().set_input_as_handled()
		return
	if keycode == KEY_F1:
		open_ui("help")
		get_viewport().set_input_as_handled()
		return
	if keycode == KEY_F2:
		# (Ctrl+P stays NetHack's own ^P.)
		open_ui("history")
		get_viewport().set_input_as_handled()
		return
	if (keycode == KEY_EQUAL or keycode == KEY_KP_ADD) and event.ctrl_pressed:
		screen.world.zoom_in()
		get_viewport().set_input_as_handled()
		return
	if (keycode == KEY_MINUS or keycode == KEY_KP_SUBTRACT) and event.ctrl_pressed:
		screen.world.zoom_out()
		get_viewport().set_input_as_handled()
		return
	if keycode == KEY_ESCAPE and screen.state.is_waiting_for_command() and not _count_pending:
		if not back_to_hero():
			open_ui("game_menu")
		get_viewport().set_input_as_handled()
		return
	var text := key_to_nethack(event)
	if text == "":
		return
	if ARROWS.has(keycode) or NUMPAD.has(keycode):
		text = translate_direction(text, screen.state)
	get_viewport().set_input_as_handled()
	# Held keys repeat only while the game is ready for a new command, so
	# holding an arrow walks smoothly without queueing dozens of moves.
	if event.echo and not screen.state.is_waiting_for_command():
		return
	if not prepared_magic.is_empty():
		if text == char(27):
			cancel_target()
		elif text in screen.state.dirchars + ".":
			answer_direction(text)
		return
	# Arming Run on the dock also arms the next ordinary direction.
	# Preserve Shift runs, command counts and native direction prompts.
	if running() and can_use_map_actions() and text.length() == 1 and not event.shift_pressed \
			and not event.ctrl_pressed and not event.alt_pressed:
		var index := screen.state.dirchars.find(text)
		if index >= 0 and index < GameState.DIRECTION_ORDER.size():
			if not event.echo:
				cancel_automation()
				move_with_mode(GameState.DIRECTION_ORDER[index])
			return
	if text == "i" and not _count_pending:
		# The inventory panel, never NetHack's menu: when NetHack is still
		# busy, it opens as soon as the game is ready.
		if screen.state.is_waiting_for_command():
			open_ui("inventory")
			return
		if str(screen.state.request.get("kind", "")) == "busy":
			_open_when_ready = "inventory"
			return
	if not _count_pending and screen.state.is_waiting_for_command() and text in ["*", "[", "=", "\"", "(", ")"]:
		# The worn-item keys open gear. Uppercase I still reaches
		# NetHack's inventory-by-type menu.
		cancel_automation()
		open_ui("equipment")
		return
	if text == "D" and not _count_pending and screen.state.is_waiting_for_command():
		# Drop several: the same floor-and-pack screen (NetHack's own D in
		# a shop, where dropping is selling).
		cancel_automation()
		screen.dialogs.open_ground(DialogHost.GroundMode.MANAGE)
		return
	if text == "," and not _count_pending and screen.state.is_waiting_for_command():
		# Pick up: the floor-and-pack screen for a known pile of two or more
		# (open_ground sends NetHack's own , for one item or shop goods).
		cancel_automation()
		screen.dialogs.open_ground()
		return
	_note_count(text)
	cancel_automation()
	screen.send_keys(text)


## A count typed at the command prompt ("20s"): Esc must cancel it in
## NetHack rather than open the pause menu.
var manual_count := -1
var _count_pending: bool:
	get: return manual_count >= 0
var _open_when_ready := ""


## Opens a panel ("inventory") as soon as NetHack is back at the command
## prompt (at once if it already is).
func open_when_ready(name: String) -> void:
	# (Up to two seconds: a closing question may still hold the input.)
	for i in 120:
		if screen.state.is_waiting_for_command() and not screen.dialogs.owns_input():
			open_ui(name)
			return
		await get_tree().process_frame


func _note_count(text: String) -> void:
	# get_count reads each digit as a new command prompt. Number pad
	# movement keys count only after n. Match its erase keys and cap.
	if screen.state.number_pad and text == "n" and not _count_pending and screen.state.is_waiting_for_command():
		manual_count = 0
	elif text.is_valid_int() and (_count_pending or (not screen.state.number_pad and screen.state.is_waiting_for_command())):
		manual_count = mini(32767, maxi(0, manual_count) * 10 + int(text))
	elif manual_count > 0 and text in [char(8), char(127)]:
		manual_count = manual_count / 10
	else:
		manual_count = -1


## The engine already has the number. Finish it with just one key.
func finish_count(key: String) -> void:
	if _count_pending and screen.state.is_waiting_for_command() and key in ["s", ".", char(27)]:
		manual_count = -1
		screen.send_keys(key)


func _on_request_ready(request: Dictionary) -> void:
	if not is_same(request, _prepared_menu):
		prepared_magic = {}
		_prepared_menu = {}
	_cancel_pointer()
	# Changing actions while a run is armed must not surprise the
	# player on their next map click.
	if running():
		move_mode = "walk"
	else:
		clear_hover()
	if str(request.get("kind", "")) == "command":
		_typed_extcmd = false
		_magic_command = ""
		direction_verb = ""
		_quick_spell = ""
		_pending_wand = 0
		_spell_target = Wayfinding.NONE
	if _open_when_ready != "" and str(request.get("kind", "")) == "command" and not screen.dialogs.owns_input():
		var name := _open_when_ready
		_open_when_ready = ""
		open_ui(name)


## Arrow/numpad/Home-style keys arrive as vi letters; under number_pad
## NetHack wants its own direction keys instead.
static func translate_direction(text: String, state: GameState) -> String:
	if not state.number_pad or text.length() != 1:
		return text
	var vi := "hykulnjb"
	var index := vi.find(text.to_lower())
	if index < 0:
		return text
	var key := state.dirchars[index]
	# Shift+direction rushes; digits have no capitals, so use the G prefix.
	return key if text == text.to_lower() else "G" + key


## Keys that move focus inside a dialog (never answers: in NetHack's menus
## and questions, letters answer and arrows only move the highlight).
const NAVIGATION_KEYS := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_TAB, KEY_PAGEUP, KEY_PAGEDOWN, KEY_HOME, KEY_END]


static func is_navigation(event: InputEventKey) -> bool:
	return event.keycode in NAVIGATION_KEYS


## Translates a key event into the keystrokes classic NetHack expects.
static func key_to_nethack(event: InputEventKey) -> String:
	var keycode := event.keycode
	if ARROWS.has(keycode):
		var dir: String = ARROWS[keycode]
		return dir.to_upper() if event.shift_pressed else dir
	if NUMPAD.has(keycode):
		var dir: String = NUMPAD[keycode]
		return dir.to_upper() if event.shift_pressed and dir != "." else dir
	match keycode:
		KEY_ENTER, KEY_KP_ENTER:
			return "\n"
		KEY_ESCAPE:
			return char(27)
		KEY_BACKSPACE:
			return char(8)
		KEY_DELETE:
			return char(127)
	var unicode := event.unicode
	if event.ctrl_pressed and keycode >= KEY_A and keycode <= KEY_Z:
		return char(keycode - KEY_A + 1)
	if unicode <= 0 or unicode > 126:
		return ""
	if event.alt_pressed:
		return char(unicode | 0x80)
	return char(unicode)


# --- mouse -----------------------------------------------------------------------

func clear_hover() -> void:
	_mouse_cell = Vector2i(-1, -1)
	screen.world.set_hovered(_mouse_cell)
	screen.hud.inspector.hide_card()


func _handle_motion(event: InputEventMouseMotion) -> void:
	if _count_pending:
		return
	var cell := screen.world.cell_at_screen(event.position)
	if cell != _mouse_cell:
		_mouse_cell = cell
		if input_kind() == "direction" and requires_line():
			screen.hud.feed.clear_prompt_hint()
			screen.world.preview_direction(cell, true, aim_error(cell) == "")
		else:
			screen.world.set_hovered(cell, move_mode == "walk" and can_use_map_actions(), running() and can_use_map_actions())
	if screen.state.map.can_point_at(cell):
		screen.hud.inspector.show_cell(cell, event.position)
	else:
		screen.hud.inspector.hide_card()


func _handle_button(event: InputEventMouseButton) -> void:
	if not event.pressed:
		return
	match event.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			screen.world.zoom_in()
		MOUSE_BUTTON_WHEEL_DOWN:
			screen.world.zoom_out()
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE:
			if can_use_map_actions():
				if event.button_index == MOUSE_BUTTON_LEFT and screen.hud.action_bar.over_finished_route(event.position):
					get_viewport().set_input_as_handled()
					return
				_held_button = event.button_index
				_press_at = event.position
				_pressed_cell = screen.world.cell_at_screen(_press_at)
				_camera_start = screen.world.camera.get_screen_center_position()
			elif event.button_index == MOUSE_BUTTON_LEFT and not _count_pending:
				click_cell(screen.world.cell_at_screen(event.position))
		MOUSE_BUTTON_RIGHT:
			var cell := screen.world.cell_at_screen(event.position)
			if input_kind() in ["direction", "map_target"]:
				cancel_target()
			elif running():
				move_mode = "walk"
			elif can_use_map_actions() and screen.state.map.can_point_at(cell):
				screen.dialogs.open_context_menu(cell, event.position)
	get_viewport().set_input_as_handled()


func back_to_hero() -> bool:
	if move_mode != "walk":
		move_mode = "walk"
	elif screen.world.away_from_hero():
		screen.world.center_hero()
	else:
		return false
	return true


func can_use_map_actions() -> bool:
	return screen.state.is_waiting_for_command() and not _count_pending and not _equipment_running and not _sequence_running


## Left-click on the map: move, attack or travel when the game wants a
## command; pick the cell when it wants a map position or direction.
func click_cell(cell: Vector2i, pointer := Vector2.INF) -> void:
	if not MapModel.in_bounds(cell):
		return
	var kind := input_kind()
	if kind == "command" and not can_use_map_actions():
		return  # sent something a moment ago; NetHack hasn't read it yet
	match kind:
		"command":
			if cell == screen.state.map.hero:
				if can_use_map_actions():
					screen.dialogs.open_context_menu(cell, screen.world.screen_of_cell(cell))
				return
			if not screen.state.map.can_point_at(cell):
				return
			var delta := cell - screen.state.map.hero
			if absi(delta.x) <= 1 and absi(delta.y) <= 1:
				screen.state.last_direction = delta
			# Only a click that reaches NetHack stops a running action.
			cancel_automation()
			if move_mode != "walk":
				move_with_mode(delta)
				return
			# A plain click on a known closed door always asks to open it.
			# NetHack's generic mouse shortcut can kick a locked door instead.
			var intent := CellActions.click_intent(screen.state, cell)
			if pointer != Vector2.INF and _repeated_walk(pointer, cell, intent.id):
				return
			# Unknown terrain gets an ordinary direction key. An assisted
			# map click could act on something the hero cannot see.
			if intent.id in ["target", "pet-options", "trap-options", "boulder-options"] or (intent.id == "open" and screen.hud.action_bar.known_lock(cell)):
				screen.dialogs.open_context_menu(cell, screen.world.screen_of_cell(cell))
				return
			# Assisted clicks can search instead of attempting a tight
			# diagonal. Use the same single step as the context menu
			# so NetHack can say why the hero didn't fit.
			if intent.id == "step" and delta.length_squared() == 2 and Terrain.classify(screen.state.map.cell(cell)).kind in Wayfinding.GROUND:
				run_cell_action(cell, intent)
				return
			if intent.id in ["open", "push", "swap", "chat", "pay", "feel", "search", "approach", "look"]:
				run_cell_action(cell, intent)
				return
			screen.send_map_click(cell)
		"map_target":
			screen.send_map_click(cell)
		"direction":
			var delta := cell - screen.state.map.hero
			var error := aim_error(cell)
			if error != "":
				screen.hud.feed.prompt_hint(error + ".")
				return
			var dir := "." if delta == Vector2i.ZERO else screen.state.direction_key(aim_step(delta))
			answer_direction(dir)


## Consume only a changed action at the same screen position after a
## walk. Show the new target. A fresh aim or a pause makes it deliberate.
func _repeated_walk(pointer: Vector2, cell: Vector2i, action: String) -> bool:
	var now := Time.get_ticks_msec()
	var hero := screen.state.map.hero
	if _walk_point != Vector2.INF and now - _walk_time < 850 and hero != _walk_origin \
			and cell != _walk_target and action in ["search", "push"]:
		_walk_time = now
		_mouse_cell = cell
		screen.world.set_hovered(cell, true)
		screen.hud.inspector.show_cell(cell, pointer)
		return true
	_walk_point = Vector2.INF
	if action in ["step", "travel", "feel", "approach"]:
		_walk_point = pointer
		_walk_target = cell
		_walk_origin = hero
		_walk_time = now
	return false


func input_kind() -> String:
	return "direction" if not prepared_magic.is_empty() else str(screen.state.request.get("kind", ""))


func requires_line() -> bool:
	return not prepared_magic.is_empty() or direction_verb in ["Fire", "Throw"]


## Don't silently round a click on the map into a missed ranged attack.
## Aiming into darkness and throwing food to a pet remain possible.
func aim_error(cell: Vector2i) -> String:
	if not requires_line():
		return ""
	if cell == screen.state.map.hero and direction_verb in ["Fire", "Throw"]:
		return "Aim away from yourself"
	if not in_line(cell - screen.state.map.hero):
		return "Aim straight or diagonally"
	if direction_verb in ["Fire", "Throw"] and CellActions._hostile(screen.state, cell):
		return CellActions.shot_obstacle(screen.state, cell).get("obstacle", "")
	return ""


static func in_line(delta: Vector2i) -> bool:
	return delta.x == 0 or delta.y == 0 or absi(delta.x) == absi(delta.y)


## Only a button or pinned wand supplies the object. Manual z and item
## letters stay on the original NetHack path, including direction prompts.
func try_aim_wand(request: Dictionary) -> bool:
	if _pending_wand == 0 or request.get("kind") in ["busy", ""]:
		return false
	var item := screen.quick_items.find_item(_pending_wand)
	_pending_wand = 0
	if item.is_empty() or request.get("kind") != "yn" or not str(request.get("query", "")).contains("want to zap?"):
		return false
	prepared_magic = {"wand": item.objectId, "name": ItemText.card_name(item), "selector": char(int(item.selector))}
	_prepared_menu = request
	clear_hover()
	screen.world.preview_direction(_mouse_cell, true)
	screen.dialogs.show_aim(prepared_magic)
	return true


func prepare_spell(row: Dictionary) -> void:
	prepared_magic = row
	_prepared_menu = screen.state.request
	clear_hover()
	# A creature menu supplies an initial preview, never an answer.
	# A different click, a direction key and cancellation all stay live.
	var target := _spell_target
	var aligned := false
	if target != Wayfinding.NONE and CellActions._hostile(screen.state, target):
		_mouse_cell = target
		aligned = in_line(target - screen.state.map.hero)
		screen.hud.inspector.show_cell(target, screen.world.screen_of_cell(target))
	screen.world.preview_direction(_mouse_cell, true, _mouse_cell == Wayfinding.NONE or aligned)
	screen.dialogs.show_aim(row, aligned)


## A native spell or wand direction prompt comes after the cost. In
## particular, ESC on a spell can release it at the hero (spelleffects).
func spent_magic() -> String:
	return _magic_command if screen.state.request.get("kind") == "direction" else ""


## NetHack reads the shot limit before asking for a direction. Cancel
## only the current, uncommitted aim and re-aim with the chosen limit.
func change_shot_limit() -> void:
	if input_kind() != "direction" or direction_verb != "Fire" or screen.state.answer_pending:
		return
	var ammo := ItemText.equipped(screen.state, 0x200)
	if not ItemActions.may_fire_several(ammo):
		return
	var id: int = ammo.objectId
	var single := not single_shot
	var turn := screen.state.status.turn()
	cancel_target()
	screen.state.answer_pending = true
	_wait_for_steps([], func() -> void:
		if can_use_map_actions() and screen.state.status.turn() == turn \
				and ItemText.equipped(screen.state, 0x200).get("objectId") == id:
			send_command(screen.state.count_prefix(1) + "f" if single else "f"))


func cancel_target() -> void:
	if screen.state.answer_pending:
		return
	if spent_magic() == "cast":
		# Never send an apparently harmless mouse or pad cancellation here.
		return
	cancel_automation()
	if not prepared_magic.is_empty():
		screen.state.answer_pending = true
	screen.send_keycode(27)


func _release_magic(key: String, menu: Dictionary) -> void:
	if not is_same(menu, screen.state.request) or prepared_magic.is_empty() or screen.state.answer_pending:
		return
	# A failed spell or an unidentified wand with no direction prompt
	# must not turn the chosen direction into an extra step.
	if prepared_magic.has("wand"):
		var item := screen.quick_items.find_item(int(prepared_magic.wand))
		if item.is_empty() or char(int(item.selector)) != prepared_magic.selector:
			cancel_target()
			return
	screen.state.answer_pending = true
	_wait_for_steps([{"kind": "direction", "keys": key}])
	screen.send_keys(str(prepared_magic.selector))


## The mouse and controller should offer exactly what NetHack lists.
## Classic keyboard answers still go to NetHack unchanged.
func answer_direction(key: String) -> void:
	if key == "" or input_kind() != "direction" or screen.state.answer_pending:
		return
	if not prepared_magic.is_empty():
		var cast := _release_magic.bind(key, screen.state.request)
		if prepared_magic.has("wand") or str(prepared_magic.name) in ["force bolt", "magic missile", "finger of death", "sleep", "drain life", "slow monster", "cancellation", "polymorph"]:
			if key == ".":
				var verb := "Zap yourself" if prepared_magic.has("wand") else "Cast %s on yourself" % prepared_magic.name
				screen.dialogs.confirm_action({"id": "self", "target": screen.state.map.hero, "label": verb, "danger": "serious"}, cast)
				return
			var index := screen.state.dirchars.find(key)
			if index >= 0 and index < 8:
				var target: Vector2i = screen.state.map.hero + GameState.DIRECTION_ORDER[index]
				if screen.state.map.is_visible(target) and CellActions.is_friendly(screen.state.map.cell(target)):
					screen.dialogs.confirm_action({"id": "attack", "target": target, "danger": "serious"}, cast)
					return
		cast.call()
		return
	var query := str(screen.state.request.get("query", ""))
	if not screen.state.offers_direction(query, key):
		screen.hud.feed.prompt_hint("Choose %s." % _direction_words(screen.state.offered_directions(query)))
		return
	if key == "." and direction_verb in ["Fire", "Throw"]:
		screen.hud.feed.prompt_hint("Aim away from yourself.")
		return
	if direction_verb == "Fire":
		var index := screen.state.dirchars.find(key)
		if index >= 0 and index < 8:
			var target := CellActions.friendly_in_line(screen.state, GameState.DIRECTION_ORDER[index])
			if target != Wayfinding.NONE:
				screen.dialogs.confirm_action({"id": "attack", "target": target, "danger": "serious"},
						_send_direction.bind(key, screen.state.request))
				return
	_send_direction(key, screen.state.request)


func _send_direction(key: String, request: Dictionary) -> void:
	if not is_same(request, screen.state.request) or screen.state.answer_pending:
		return
	screen.state.answer_pending = true
	screen.send_keys(key)


## "[yulnjbh>]" as words: "down", "north, east or down"...
func _direction_words(keys: String) -> String:
	var words := []
	var names := ["west", "north-west", "north", "north-east", "east", "south-east", "south", "south-west"]
	for ch in keys:
		var index := screen.state.dirchars.find(ch)
		if ch == "<":
			words.append("the ceiling")
		elif ch == ">":
			words.append("the floor")
		elif ch == ".":
			words.append("yourself")
		elif index >= 0 and index < 8:
			words.append(names[index])
	if words.size() <= 1:
		return "".join(words)
	return ", ".join(words.slice(0, words.size() - 1)) + " or " + str(words[-1])


## How a map click moves the hero (the action bar's mode button): "walk"
## travels or steps, "rush" goes straight, "run" follows bends,
## "fight" attacks the adjacent cell (F + direction) once.
signal move_mode_changed(mode: String)
var move_mode := "walk":
	set(value):
		if move_mode == "fight" and value != move_mode:
			screen.hud.feed.clear_prompt_hint()
		move_mode = value
		clear_hover()
		move_mode_changed.emit(value)


func running() -> bool:
	return move_mode in ["run", "rush"]


static func aim_step(delta: Vector2i) -> Vector2i:
	if delta == Vector2i.ZERO:
		return Vector2i.ZERO
	var angle := snappedf(Vector2(delta).angle(), PI / 4.0)
	return Vector2i(roundi(cos(angle)), roundi(sin(angle)))


func move_with_mode(delta: Vector2i) -> void:
	var step := aim_step(delta)
	var dir := screen.state.direction_key(step)
	if dir == "":
		return
	if move_mode == "fight":
		if absi(delta.x) > 1 or absi(delta.y) > 1:
			screen.hud.feed.prompt_hint("Choose a neighboring square.")
			return
		move_mode = "walk"
		var target := screen.state.map.cell(screen.state.map.hero + delta)
		if CellActions.is_friendly(target):
			screen.dialogs.confirm_action({"id": "attack", "label": "Attack", "danger": "serious", "target": screen.state.map.hero + delta}, send_command.bind("F" + dir))
		else:
			send_command("F" + dir)
	else:
		# Native g yields at forks. Keep the longer run in the menu.
		var straight := move_mode == "rush"
		move_mode = "walk"
		var rock := CellActions.run_obstacle(screen.state, step)
		if rock != Wayfinding.NONE:
			var goal := rock - step
			if goal == screen.state.map.hero:
				screen.dialogs.open_context_menu(rock, screen.world.screen_of_cell(rock), false, "look")
				return
			var delta_to_goal := (goal - screen.state.map.hero).abs()
			var steps := maxi(delta_to_goal.x, delta_to_goal.y)
			if steps == 1:
				send_command(dir)
			elif screen.state.number_pad:
				# A keypad direction would extend the count. Native travel
				# has a definite destination, one square short of the rock.
				screen.send_map_click(goal)
			else:
				send_command(("g" if straight else "G") + str(steps) + dir)
			return
		send_command(("g" if straight else "G") + dir)


## Sends a command from a button or menu, but only when the game is ready
## for one; otherwise it would be read as an answer to the open prompt.
func send_command(keys: String) -> bool:
	if not screen.state.is_waiting_for_command():
		screen.hud.feed.prompt_hint("Finish the current prompt first.")
		return false
	screen.send_keys(keys)
	return true


## A counted command ("20s"): under number_pad digits are directions, so
## NetHack wants the count after n ("n20s").
func send_counted(count: int, keys: String) -> bool:
	return send_command(screen.state.count_prefix(count) + keys)


## Rest is still NetHack's interruptible search. Only the result on
## the HUD is specific to the button, never to a manually typed count.
func send_rest(turns: int) -> void:
	if can_use_map_actions() and turns > 0:
		screen.send_keys(screen.state.count_prefix(turns) + "s", turns)


## Pick only a stack that is still under the hero. NetHack itself handles
## shops, weight limits, partial pickups, and any intermediate questions.
func pickup_stack(id: int, after := Callable()) -> bool:
	if id <= 0 or not can_use_map_actions():
		return false
	var pile := screen.state.map.pile(screen.state.map.hero)
	if not pile.any(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == id):
		return false
	var steps := [{"kind": "menu", "pick_ids": [id]}] if pile.size() > 1 else []
	return send_sequence(",", steps, Callable(), after)


func take_from_hud(id: int, shortcut := -1) -> void:
	if screen.dialogs.owns_input():
		return
	pickup_stack(id, _after_pickup.bind(id, shortcut, screen.state.map.hero))


func _after_pickup(ok: bool, id: int, shortcut: int, cell: Vector2i) -> void:
	if not ok or shortcut < 0 or cell != screen.state.map.hero:
		return
	var item := screen.quick_items.find_item(id)
	if not item.is_empty():
		screen.quick_items.assign(shortcut, id)
		screen.hud.feed.flash_notice("Pinned %s to quick slot %d." % [ItemText.card_name(item), shortcut + 1])
	elif not screen.state.map.pile(cell).any(func(i: Dictionary) -> bool: return int(i.get("objectId", 0)) == id):
		screen.hud.feed.flash_notice("The stack changed. Open Inventory to pin it.")


## Mouse shortcuts and the pack use the same action list and the same
## guarded command path. Re-read it after a confirmation or a letter swap.
func inspect_quick(index: int, destination := {}) -> void:
	if not can_use_map_actions() or screen.dialogs.owns_input():
		return
	if screen.quick_items.spell_at(index) != "":
		send_command("+")
		return
	open_ui("inventory")
	if screen.dialogs.active is InventoryScreen:
		screen.dialogs.active.choose_quick(index, destination)


func use_quick_spell(index: int, spell: String) -> void:
	if not can_use_map_actions() or screen.dialogs.owns_input() or spell == "" or screen.quick_items.spell_at(index) != spell:
		return
	if send_command("Z"):
		screen.quick_items.last_used = index
		_quick_spell = spell


## Resolve a shortcut against this cast's live menu. A missing spell,
## insufficient Power or no chance of success leaves the choice open.
func try_quick_spell(request: Dictionary, magic: Dictionary) -> bool:
	var spell := _quick_spell
	_quick_spell = ""
	if not str(request.get("prompt", "")).to_lower().contains("cast"):
		return false
	# A cast selected from NetHack's extended command menu has no
	# preceding literal Z key. The spell menu identifies it just as well.
	_magic_command = "cast"
	if spell == "":
		return false
	for row: Dictionary in magic.get("rows", []):
		if row.get("name") != spell:
			continue
		if int(row.pwCost) > screen.state.status.energy() or int(row.failure) >= 100 or str(row.get("selector", "")) == "":
			return false
		if spell in SpellsScreen.DIRECTIONAL:
			prepare_spell(row)
		else:
			screen.send_keys(str(row.selector))
		return true
	var index := screen.quick_items.ids.find(spell)
	if index >= 0:
		screen.quick_items.assign(index, 0)
	return false


func use_quick(index: int, id: int, verb: String) -> void:
	if not can_use_map_actions() or screen.dialogs.owns_input():
		return
	var item := screen.quick_items.item_at(index)
	if item.is_empty() or int(item.get("objectId", 0)) != id:
		return
	var action := ItemActions.primary(item, screen.state)
	if action.get("id") != verb:
		return
	screen.quick_items.last_used = index
	screen.dialogs.confirm_action(action, execute_item.bind(id, verb))


## A shortcut drop is deliberately more precise than a click on a
## direction prompt. It must point along one of the eight rays of known
## squares. Keep self-targeting and friendly fire on the manual path.
func aim_obstacle(cell: Vector2i) -> String:
	var map := screen.state.map
	if not can_use_map_actions() or not MapModel.in_bounds(cell) or not map.is_explored(cell):
		return "Aim at an explored square."
	var delta := cell - map.hero
	var step := aim_step(delta)
	var distance := maxi(absi(delta.x), absi(delta.y))
	if distance == 0:
		return "You’re standing here."
	if step * distance != delta:
		return "Aim straight or diagonally."
	for i in range(1, distance + 1):
		var tile := map.hero + i * step
		if not map.is_explored(tile):
			return "Unexplored square in the way."
		if CellActions.is_friendly(map.cell(tile)):
			return "Friendly creature in this direction."
	return ""


func direction_name(step: Vector2i) -> String:
	return _direction_words(screen.state.direction_key(step))


func aim_quick(data: Dictionary, cell: Vector2i) -> void:
	if screen.dialogs.owns_input() or not can_use_map_actions() or not screen.state.map.is_explored(cell):
		return
	var item := screen.quick_items.item_at(int(data.quick_slot))
	if item.is_empty() or int(item.objectId) != int(data.inventory_slot.objectId):
		return
	var action := ItemActions.primary(item, screen.state)
	if action.get("id") != data.aim or not data.aim in ["zap", "throw", "fire"] or action.get("danger", "") != "":
		return
	var keys := str(action["keys"])
	var answers := []
	if keys.length() > 1:
		answers.append({"kind": "item", "keys": keys.substr(1)})
	if data.aim != "zap" or not ItemActions.undirected_wand(item):
		if aim_obstacle(cell) != "":
			return
		var direction := screen.state.direction_key(aim_step(cell - screen.state.map.hero))
		if direction == "":
			return
		answers.append({"kind": "direction", "keys": direction})
	send_sequence(keys[0], answers)


func execute_item(id: int, verb: String, amount := 0) -> bool:
	if not screen.state.is_waiting_for_command():
		return false
	var item := screen.quick_items.find_item(id)
	if item.is_empty():
		return false
	for action in ItemActions.for_item(item, screen.state):
		if action.id != verb:
			continue
		var keys := str(action["keys"])
		if verb == "lookup" and item.get("semanticKnown") == true and TerrainLayer.object_style(item) in ["corpse", "statue"]:
			# The encyclopedia has entries for species. Looking up the full
			# inventory description ("newt corpse") misses the entry for newt.
			var species := str(item.get("semanticName", ""))
			if species != "" and "\n" not in species and "\r" not in species:
				return send_sequence("/", [{"kind": "menu", "pick_text": "by symbol or name"},
					{"kind": "line", "prompt": "Specify what?", "keys": species + "\n"}])
		if verb == "fire-one":
			return send_counted(1, "f")
		if verb == "eat":
			# The native m prefix skips floor food. It has its own
			# command prompt before e asks for the chosen pack item.
			return send_sequence("m", [], send_item_command.bind(keys))
		if verb == "quaff":
			# Answer only for the bottle the player chose.
			return send_sequence("q", [{"kind": "item", "prompt": "What do you want to drink?",
				"keys": keys.substr(1), "bottle": true}])
		if verb == "zap" and not ItemActions.undirected_wand(item):
			if not send_command("z"):
				return false
			_pending_wand = id
			return true
		if verb == "drop" and amount > 0 and amount < int(item.get("quantity", 1)):
			keys = "d" + str(amount) + keys.substr(1)
		if verb in ["wear", "takeoff"]:
			return change_armor(ArmorSlots.slot_for(item), id, verb == "takeoff")
		if action.has("answers"):
			return send_with_answers(keys, action.answers)
		return send_item_command(keys)
	return false


## Each armor layer costs exactly the turns NetHack normally takes.
## Give it a chance to refuse or interrupt every step.
func change_armor(slot: String, item_id: int, remove_only := false) -> bool:
	var steps := []
	var covering := []
	for layer in GearBoard.COVERED_BY.get(slot, []):
		var outer := _worn_id(layer)
		if outer > 0:
			steps.append({"wear": false, "id": outer})
			covering.push_front({"wear": true, "id": outer})
	var current := _worn_id(slot)
	if remove_only and current != item_id:
		return false
	if current > 0:
		steps.append({"wear": false, "id": current})
	if not remove_only:
		steps.append({"wear": true, "id": item_id})
	steps.append_array(covering)
	return run_equipment_steps(steps)


func _worn_id(slot: String) -> int:
	for item in screen.state.inventory:
		if GearBoard.slot_of(item) == slot:
			return int(item.get("objectId", 0))
	return 0


## Makes an item the alternate weapon while keeping the weapon in hand.
## NetHack (without pushweapon) moves the old weapon to the pack on `w`, so:
## w new -> x (new becomes alternate) -> w old (back in hand). Each step
## waits for the command prompt and checks it really happened.
func set_alternate(object_id: int) -> bool:
	var old_main := 0
	for held in screen.state.inventory:
		if int(held.get("wornMask", 0)) & 0x100:
			old_main = int(held.get("objectId", 0))
	var letter := _letter_of(object_id)
	if letter == "":
		return false
	return send_sequence("w", [{"kind": "item", "keys": letter}], _alternate_swap.bind(object_id, old_main))


func _alternate_swap(object_id: int, old_main: int) -> void:
	if not _holds(object_id, 0x100):
		return
	send_sequence("x", [], _alternate_rewield.bind(object_id, old_main))


func _alternate_rewield(object_id: int, old_main: int) -> void:
	if old_main <= 0 or not _holds(object_id, 0x400) or _holds(old_main, 0x100):
		return
	var letter := _letter_of(old_main)
	if letter != "":
		send_sequence("w", [{"kind": "item", "keys": letter}])


func _holds(object_id: int, mask: int) -> bool:
	for held in screen.state.inventory:
		if int(held.get("objectId", 0)) == object_id:
			return int(held.get("wornMask", 0)) & mask != 0
	return false


func _letter_of(object_id: int) -> String:
	for held in screen.state.inventory:
		if int(held.get("objectId", 0)) == object_id:
			return char(int(held.get("selector", 0)))
	return ""


## Equipment changes run one after another with the classic keys (T to take
## off, W to wear): NetHack comes back to the command prompt only when each
## one is done, which matters for armor that takes several turns. A step runs
## only if the previous one really happened.
## steps: [{"wear": bool, "id": objectId}]
var _equipment_steps: Array = []
var _equipment_last: Dictionary = {}


func run_equipment_steps(steps: Array) -> bool:
	if not screen.state.is_waiting_for_command() or steps.is_empty():
		return false
	_equipment_steps = steps.duplicate()
	_equipment_last = {}
	if not screen.state.request_changed.is_connected(_on_equipment_request):
		screen.state.request_changed.connect(_on_equipment_request)
	_next_equipment_step()
	return true


var _equipment_letter := ""
var _equipment_running := false


func _next_equipment_step() -> void:
	_equipment_running = false
	if not _equipment_last.is_empty() and _holds(int(_equipment_last.id), 0x7F) != bool(_equipment_last.wear):
		# NetHack refused (cursed, blocked...): its message says why.
		_equipment_steps.clear()
		return
	if _equipment_steps.is_empty():
		return
	var step: Dictionary = _equipment_steps.pop_front()
	_equipment_last = step
	_equipment_letter = _letter_of(int(step.id))
	if _equipment_letter == "":
		_equipment_steps.clear()
		return
	# The letter goes only if NetHack asks which item: with a single choice
	# T just takes it off, and a typed-ahead letter would be a new command.
	_equipment_running = send_command("W" if step.wear else "T")


func _on_equipment_request(request: Dictionary) -> void:
	if not _equipment_running:
		return
	match str(request.get("kind", "")):
		"busy", "":
			pass
		"yn", "menu":
			var item_question := str(request.get("kind", "")) == "menu" or str(request.get("choices", "")) == ""
			if _equipment_letter != "" and item_question:
				var letter := _equipment_letter
				_equipment_letter = ""
				screen.send_keys(letter)
			elif not item_question:
				return  # a real yes/no: the player answers it
		"command":
			_next_equipment_step()
		_:
			# Something else came up: the player takes it from here.
			_equipment_running = false
			_equipment_steps.clear()


## The player acted in the world (a key, a click, the pad) while an automated
## sequence was running: the sequence stops, so its next step can never land
## in whatever the player started. Answers in dialogs don't count.
## Stops the rest of a running multi-step action because the player did
## something that reaches NetHack. Says so in the feed (unless quiet), so a
## half-done swap ("your cloak is off") never goes unexplained.
func cancel_automation(quiet := false) -> void:
	_open_when_ready = ""
	var was_equipment := _equipment_running
	var was_sequence := _sequence_running and (not _sequence.is_empty() or _sequence_then.is_valid())
	if not quiet and (was_equipment or was_sequence):
		screen.hud.feed.flash_notice("Stopped changing equipment partway: check the Equipment screen." if was_equipment else "Stopped the rest of that action.")
	_finish_sequence(false)
	_equipment_steps.clear()
	_equipment_running = false
	_equipment_letter = ""


## --- Never type ahead --------------------------------------------------------
## NetHack skips questions it doesn't need ("T" with one worn item asks
## nothing; "#call" with nothing to call just says so), and a key typed ahead
## of a skipped question runs as a command. So a command is sent alone and
## each follow-up answer only when NetHack asks for that kind of thing:
##   "item"      an item question (What do you want to ...? [abc or ?*]) or
##               an item menu
##   "direction" a direction prompt
##   "menu"      a menu
## A real yes/no on the way ("eat the food here?") is left to the player;
## the extended-command prompt of a "#cmd\n" command is answered by the
## command's own text. Anything else ends the sequence.
var _sequence: Array = []
## Runs once NetHack is back at the command prompt after a sequence.
var _sequence_then := Callable()
var _sequence_running := false


## on_end(ok: bool) runs however the sequence ends: back at the command
## prompt (ok, after `then`), cut short by an answer that didn't fit, by
## something unexpected, or by the player (not ok).
func send_sequence(first: String, steps: Array, then := Callable(), on_end := Callable()) -> bool:
	if not send_command(first):
		return false
	_wait_for_steps(steps, then, on_end)
	return true


func _wait_for_steps(steps: Array, then := Callable(), on_end := Callable()) -> void:
	_finish_sequence(false)
	_sequence = steps.duplicate()
	_sequence_then = then
	_sequence_end = on_end
	_sequence_running = true
	if not screen.state.request_changed.is_connected(_on_request_for_sequence_step):
		screen.state.request_changed.connect(_on_request_for_sequence_step)


func _on_request_for_sequence_step(request: Dictionary) -> void:
	if not _sequence_running:
		return
	var kind := str(request.get("kind", ""))
	var choices := str(request.get("choices", ""))
	if kind in ["busy", "", "extcmd"]:
		return
	if kind == "command":
		_finish_sequence(true)
		return
	if _sequence.is_empty():
		return  # the player handles whatever NetHack asks next
	if _decline_water(_sequence[0], request):
		screen.send_keys("n")
		return
	if _step_matches(_sequence[0], request):
		var step: Dictionary = _sequence[0]
		if kind == "map_target" and step.has("target"):
			if not CellActions.can_name_pet(screen.state, step.target, step.actor):
				_finish_sequence(false)
				screen.send_keycode(27)
				return
			_sequence.pop_front()
			screen.send_map_click(step.target)
			return
		if step.has("pick_ids") or step.has("pick_text"):
			var picked := _pick_rows(step, request)
			if picked == "":
				_finish_sequence(false)
				screen.send_keycode(27)
				return
			if not picked.ends_with("*"):
				_sequence.pop_front()
			screen.send_keys(picked.trim_suffix("*"))
			return
		_sequence.pop_front()
		screen.send_keys(str(step.keys))
		return
	if _sequence[0].has("check_box"):
		# A different question ends the shortcut. Never accept a disarm.
		_finish_sequence(false)
		return
	if kind == "yn" and choices != "":
		return  # a real yes/no first: the player answers it
	# Something unexpected: no more answers, and no follow-up command.
	_finish_sequence(false)


var _sequence_end := Callable()


func _finish_sequence(ok: bool) -> void:
	var then := _sequence_then
	var on_end := _sequence_end
	var was_running := _sequence_running
	_sequence.clear()
	_sequence_then = Callable()
	_sequence_end = Callable()
	_sequence_running = false
	if ok and then.is_valid():
		then.call()
	if was_running and on_end.is_valid():
		on_end.call(ok)


## A menu step that picks rows by objectId ("pick_ids"), or by words in the
## row ("pick_text": "take something out"). On a "what type of items?"
## menu on the way it picks "All types" and waits for the item menu (the
## result then ends with "*"). "" when nothing in the menu fits.
static func _pick_rows(step: Dictionary, request: Dictionary) -> String:
	var ids: Array = step.get("pick_ids", [])
	var amounts: Dictionary = step.get("amounts", {})
	var text := str(step.get("pick_text", "")).to_lower()
	var keys := ""
	var all_types := ""
	var classes := ""
	var filters := RegEx.create_from_string("(?i)auto-select|items known to be|items of unknown|unpaid items|used up items|just picked up|all types")
	for row in request.get("items", []):
		var selector := int(row.get("selector", 0))
		if selector <= 0:
			continue
		var row_text := str(row.get("text", "")).to_lower()
		var id := int(row.get("objectId", 0))
		if (not ids.is_empty() and ids.has(id)) or (text != "" and row_text.contains(text)):
			if int(amounts.get(id, 0)) > 0:
				keys += str(int(amounts[id]))
			keys += char(selector)
		elif row_text.contains("all types"):
			all_types = char(selector)
		elif int(row.get("objectId", 0)) == 0 and filters.search(row_text) == null:
			# A class row of a "what type of objects?" menu ("Scrolls").
			classes += char(selector)
	var confirm := "\n" if int(request.get("how", 0)) == 2 else ""
	if keys != "":
		return keys + confirm
	if all_types != "" and not ids.is_empty():
		return all_types + confirm + "*"
	# No "All types" row (one class, mixed blessed/cursed knowledge or an
	# unpaid item: src/pickup.c query_category): every class row, which
	# adds no filter; the item menu then picks by objectId. Only in NetHack's
	# "what type of objects/items?" menus.
	var category_menu := str(request.get("prompt", "")).to_lower().contains("what type of")
	if classes != "" and not ids.is_empty() and category_menu:
		return classes + confirm + "*"
	return ""


## When drinking a particular bottle, NetHack can ask about a nearby
## water source first. Decline just that source and keep waiting for the
## item prompt. A manual q still presents both choices.
static func _decline_water(step: Dictionary, request: Dictionary) -> bool:
	return step.get("bottle", false) and request.get("kind") == "yn" and request.get("choices") == "yn" \
		and request.get("query") in ["Drink from the fountain?", "Drink from the sink?", "Drink the water around you?"]


static func _step_matches(step: Dictionary, request: Dictionary) -> bool:
	var want := str(step.kind)
	var kind := str(request.get("kind", ""))
	if step.has("check_box"):
		var text := str(request.get("query", "")).replace("  ", " ")
		return kind == "yn" and request.get("choices") == "ynq" and text.begins_with("There is ") \
				and text.ends_with(" here. Check it for traps?") \
				and text.get_slice(" containing ", 0).get_slice(" here.", 0).ends_with(" " + str(step.check_box))
	if step.has("prompt") and not str(request.get("query", request.get("prompt", ""))).begins_with(step.prompt):
		return false
	# Items are asked for either as a question or as a pick-one menu.
	return (want == "item" and (kind == "menu" or (kind == "yn" and str(request.get("choices", "")) == ""))) or want == kind


## Set when keys sent at the command prompt already hold an extended
## command's name ("#force\n"): NetHack's extended-command prompt is then
## answered by them, so the palette must not open (or sound) for it.
var _typed_extcmd := false


func note_sent(text: String) -> void:
	single_shot = text == screen.state.count_prefix(1) + "f"
	direction_verb = "Fire" if single_shot else DIRECTION_VERBS.get(text, "")
	if direction_verb == "Fire":
		screen.quick_items.note_fire()
	if text in ["Z", "#cast\n"]:
		_magic_command = "cast"
	elif text in ["z", "#zap\n"]:
		_magic_command = "zap"
	var at := text.find("#")
	if at >= 0 and text.find("\n", at) > at + 1:
		_typed_extcmd = true


## Whether this request is about to be answered automatically (so no dialog
## needs to flash up for it).
func will_answer(request: Dictionary) -> bool:
	if str(request.get("kind", "")) == "extcmd" and _typed_extcmd:
		_typed_extcmd = false
		return true
	if _sequence_running and not _sequence.is_empty() and (_step_matches(_sequence[0], request) or _decline_water(_sequence[0], request)):
		return true
	var kind := str(request.get("kind", ""))
	return _equipment_running and _equipment_letter != "" and _step_matches({"kind": "item"}, request)


## An item command ("Ta", "d2a", "#adjust\na", "#name\nia"): see send_sequence.
func send_item_command(keys: String) -> bool:
	if keys.begins_with("#") and keys.contains("\n"):
		var cut := keys.find("\n") + 1
		var command := keys.substr(0, cut)
		var rest := keys.substr(cut)
		if rest == "":
			return send_command(command)
		if command == "#name\n" and rest.length() >= 2:
			# #name asks what kind of thing first (a menu), then the item.
			return send_sequence(command, [{"kind": "menu", "keys": rest.substr(0, 1)}, {"kind": "item", "keys": rest.substr(1)}])
		return send_sequence(command, [{"kind": "item", "keys": rest}])
	if keys.length() < 2 or not keys[0].to_lower() in "abcdefghijklmnopqrstuvwxyz":
		return send_command(keys)
	return send_sequence(keys.substr(0, 1), [{"kind": "item", "keys": keys.substr(1)}])


## A command chain whose answers are menus and items ("/", then "i", then a
## letter).
func send_with_answers(command: String, answers: Array) -> bool:
	var steps := []
	for i in answers.size():
		steps.append({"kind": "menu" if i < answers.size() - 1 else "item", "keys": str(answers[i])})
	return send_sequence(command, steps)


## A command that asks for a direction ("o", "#chat\n", "a" + key letter):
## the item (if any) and the direction go only when NetHack asks for them.
func send_with_direction(command: String, dir: String) -> bool:
	if command.length() == 2 and command[0] == "a":
		return send_sequence("a", [{"kind": "item", "keys": command.substr(1)}, {"kind": "direction", "keys": dir}])
	return send_sequence(command, [{"kind": "direction", "keys": dir}])


func run_cell_action(cell: Vector2i, action: Dictionary) -> void:
	# Choosing Check for traps already specifies the only box here. If
	# there are several, leave the native container selection untouched.
	if action.get("id") == "untrap-here" and action.has("box"):
		if not can_use_map_actions() or cell != screen.state.map.hero:
			return
		for current in CellActions.for_cell(screen.state, cell):
			if current.get("box") == action.box and current.get("noun") == action.noun:
				send_sequence("#untrap\n", [{"kind": "direction", "keys": "."},
					{"kind": "yn", "check_box": action.noun, "keys": "y"}])
				return
		return
	if action.has("dir") and action.has("command"):
		send_with_direction(str(action.command), str(action.dir))
		return
	match str(action.id):
		"struggle":
			if can_use_map_actions() and cell == screen.state.map.hero:
				var escape := CellActions.struggle(screen.state)
				if not escape.is_empty() and escape.at == action.at and escape.step == action.step:
					send_command(screen.state.direction_key(escape.step))
		"descend-shaft":
			var state := screen.state
			if can_use_map_actions() and cell == state.map.hero and not state.map.blind \
					and action.trap in Terrain.SHAFTS and Terrain.classify(state.map.cell(cell)).cmap == action.trap:
				send_command(">")
		"quaff-fountain", "quaff-sink":
			# Declining this square's water falls through to the normal
			# potion picker. Close only that picker for this single action.
			send_sequence("q", [{"kind": "item", "prompt": "What do you want to drink?", "keys": char(27)}])
		"cast":
			if can_use_map_actions() and CellActions._hostile(screen.state, cell) and send_command("Z"):
				_spell_target = cell
		"swap":
			if can_use_map_actions() and CellActions.can_swap_pet(screen.state, cell, action.actor) \
					and screen.state.direction_key(cell - screen.state.map.hero) == action.keys:
				send_command(action.keys)
		"name-pet":
			if can_use_map_actions() and CellActions.can_name_pet(screen.state, cell, action.actor):
				send_sequence("#name\n", [{"kind": "menu", "pick_text": "a monster"},
					{"kind": "map_target", "target": cell, "actor": action.actor}])
		"melee":
			var state := screen.state
			if can_use_map_actions() and CellActions.can_melee(state, action.destination, action.actor) \
					and state.direction_key(action.destination - state.map.hero) == action.keys:
				send_command(action.keys)
		"dig-boulder", "ready-pick":
			if can_use_map_actions():
				var dig := CellActions.boulder_tool(screen.state, cell)
				if not dig.is_empty() and dig.id == action.id and dig.tool == action.tool and dig.direction == action.direction:
					if dig.id == "ready-pick":
						execute_item(dig.tool, "wield")
					else:
						send_with_direction("a" + dig.selector, dig.direction)
		"check-health":
			if can_use_map_actions():
				var check := CellActions.health_check(screen.state, cell)
				if not check.is_empty() and check.actor == action.actor and check.tool == action.tool and check.direction == action.direction:
					send_with_direction(check.apply, check.direction)
		"swap-weapon":
			var state := screen.state
			if can_use_map_actions() and CellActions.can_melee(state, cell, action.actor) \
					and CellActions.alternate_weapon(state).get("objectId") == action.weapon:
				execute_item(int(action.weapon), "swap")
		"line-up":
			if can_use_map_actions():
				var move := CellActions.line_up(screen.state, cell)
				if not move.is_empty() and move.actor == action.actor and move.destination == action.destination:
					send_command(move.keys)
		"fire-target", "fire-one-target":
			if can_use_map_actions():
				var shot := CellActions.fire_at(screen.state, cell)
				if not shot.is_empty() and shot.actor == action.actor and shot.ammo == action.ammo and shot.direction == action.direction:
					var count := screen.state.count_prefix(1) if action.id == "fire-one-target" else ""
					send_with_direction(count + "f", shot.direction)
		"pass-pet":
			var state := screen.state
			if can_use_map_actions() and CellActions.can_pass_pet(state, action.destination, action.actor) \
					and state.direction_key(action.destination - state.map.hero) == action.keys:
				send_command(action.keys)
		"search-many":
			if can_use_map_actions() and screen.state.wayfinding.can_search_many():
				send_counted(10, "s")
		"rest":
			send_rest(20)
		"bend":
			if can_use_map_actions():
				var state := screen.state
				var bend := state.wayfinding.bend_path(state.map.hero)
				if not bend.is_empty() and bend.back() == action.destination and bend[0] - state.map.hero == action.step:
					if bend.size() == 1:
						send_command(state.direction_key(action.step))
					else:
						screen.send_map_click(action.destination)
		"follow", "run-on":
			if can_use_map_actions() and screen.state.wayfinding.passage_ahead(action.step) == action.destination:
				var current := CellActions.follow_passage(screen.state, action.destination)
				if current.is_empty():
					return
				if action.id == "run-on":
					if current.can_run:
						send_command("G" + screen.state.direction_key(current.step))
				elif current.keys == "":
					screen.send_map_click(current.destination)
				else:
					send_command(current.keys)
		"next-wall":
			if can_use_map_actions() and screen.state.wayfinding.next_wall() == action.destination:
				screen.send_map_click(action.destination)
		"approach":
			# Recheck when acting from a menu. Walking never queues a
			# search, an attempt to open the door or a kick.
			if can_use_map_actions() and screen.state.map.is_explored(cell):
				var current := CellActions.travel_intent(screen.state, cell)
				if current.id == "approach" and current.destination == action.destination:
					screen.send_map_click(current.destination)
		"travel":
			if screen.state.is_waiting_for_command():
				screen.send_map_click(cell)
		"look":
			if send_command(";"):
				screen.dialogs.pending_target = cell
		"inventory":
			open_ui("inventory")
		"loot":
			screen.dialogs.open_container()
		"pickup":
			if cell == screen.state.map.hero:
				screen.dialogs.open_ground()
			else:
				send_command(str(action.keys))
		_:
			send_command(str(action.keys))


func open_ui(name: String) -> void:
	match name:
		"overview":
			screen.world.toggle_overview()
		"look":
			send_command(";")
		_:
			screen.dialogs.open_panel(name)
