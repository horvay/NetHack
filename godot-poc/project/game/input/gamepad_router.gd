class_name GamepadRouter
extends Node
## Controller play. In the world: left stick moves in 8 directions (hold
## to keep walking), the D-pad in 4, A does the main thing where you stand
## (stairs, pick up, open...), B cancels, X opens the pack, Y the command
## palette, Start the game menu, Back the map overview, bumpers zoom (or go
## up/down in a direction prompt), hold the right trigger to run, click the
## right stick to look around. The left trigger opens Quick items. In
## dialogs the D-pad/stick move focus, A presses, B backs out.

const DEADZONE := 0.5
const REPEAT := 0.16

var screen: GameScreen
var _stick := Vector2.ZERO
var _repeat := 0.0
var _run_held := false
var _quick_held := false
var _need_neutral := false
var _map_cell := Wayfinding.NONE
static var active := false
## The player switched between the pad and the keyboard or mouse (hints
## follow whichever was used last).
signal pad_mode_changed(pad: bool)


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	name = "GamepadRouter"


func _input(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		if active and event.is_pressed():
			active = false
			_need_neutral = _stick.length() >= DEADZONE
			_close_cursor()
			pad_mode_changed.emit(false)
		return
	if not (event is InputEventJoypadButton or event is InputEventJoypadMotion):
		return
	var dragging := get_viewport().gui_is_dragging()
	if dragging and event is InputEventJoypadButton:
		if event.pressed and event.button_index == JOY_BUTTON_B:
			get_viewport().gui_cancel_drag()
		get_viewport().set_input_as_handled()
		return
	# Stick noise alone doesn't count as picking the pad up.
	if not dragging and not active and is_pad_input(event):
		active = true
		pad_mode_changed.emit(true)
	# Track the sticks and triggers always, so nothing is stale after a dialog.
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		match motion.axis:
			JOY_AXIS_LEFT_X:
				_stick.x = motion.axis_value
			JOY_AXIS_LEFT_Y:
				_stick.y = motion.axis_value
			JOY_AXIS_TRIGGER_RIGHT:
				var held := motion.axis_value > 0.5
				if _run_held != held:
					_run_held = held
					screen.hud.action_bar.hold_route_preview(held)
			JOY_AXIS_TRIGGER_LEFT:
				if not _quick_held and motion.axis_value >= 0.65:
					_quick_held = true
					if not dragging and not screen.dialogs.owns_input() and screen.input_router.can_use_map_actions():
						screen.input_router.open_ui("quick_items")
				elif motion.axis_value < 0.35:
					_quick_held = false
				get_viewport().set_input_as_handled()
				return
		if _stick.length() < DEADZONE:
			_need_neutral = false
		elif dragging or screen.dialogs.owns_input():
			_need_neutral = true
	if dragging:
		get_viewport().set_input_as_handled()
		return
	if screen.dialogs.owns_input():
		_dialog_input(event)
		return
	if event is InputEventJoypadMotion:
		return
	var button := event as InputEventJoypadButton
	if not button.pressed:
		return
	get_viewport().set_input_as_handled()
	if screen.input_router.manual_count >= 0:
		if button.button_index == JOY_BUTTON_B:
			screen.input_router.finish_count(char(27))
		return
	if button.button_index == JOY_BUTTON_X and screen.input_router.input_kind() == "direction" and screen.input_router.direction_verb == "Fire":
		_need_neutral = _stick.length() >= DEADZONE
		screen.input_router.change_shot_limit()
		return
	if button.button_index in [JOY_BUTTON_X, JOY_BUTTON_Y, JOY_BUTTON_START, JOY_BUTTON_RIGHT_STICK] \
			and not screen.input_router.can_use_map_actions():
		return
	# Only buttons that act in the world stop a running action (looking at
	# the pack, the palette or the map doesn't).
	# (Steps, A and R3 cancel inside, once they know they send something.)
	if _browsing() and screen.hud.action_bar.landmarks.visible:
		var places := screen.hud.action_bar.landmarks
		if button.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]:
			_need_neutral = _stick.length() >= DEADZONE
			places.cycle(-1 if button.button_index == JOY_BUTTON_LEFT_SHOULDER else 1)
			return
		if places.selected != Wayfinding.NONE:
			if button.button_index == JOY_BUTTON_A:
				_need_neutral = _stick.length() >= DEADZONE
				places.travel()
				return
			if button.button_index == JOY_BUTTON_LEFT_STICK:
				_map_cell = places.selected
	if _browsing() and button.button_index in [JOY_BUTTON_A, JOY_BUTTON_LEFT_STICK, JOY_BUTTON_B, JOY_BUTTON_BACK]:
		_need_neutral = _stick.length() >= DEADZONE
		if button.button_index in [JOY_BUTTON_B, JOY_BUTTON_BACK]:
			_close_cursor()
			screen.world.center_hero()
		else:
			_choose_cell(button.button_index == JOY_BUTTON_LEFT_STICK)
		return
	if _run_held and button.button_index in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER] \
			and not _browsing() and screen.state.known_spells != 0 and screen.input_router.can_use_map_actions():
		_need_neutral = _stick.length() >= DEADZONE
		screen.input_router.send_command("Z" if button.button_index == JOY_BUTTON_RIGHT_SHOULDER else "+")
		return
	if _run_held and button.button_index in [JOY_BUTTON_A, JOY_BUTTON_Y] and screen.input_router.can_use_map_actions():
		var action := "search-many" if button.button_index == JOY_BUTTON_A else "route"
		if screen.hud.action_bar.use_trigger_shortcut(action):
			_need_neutral = _stick.length() >= DEADZONE
			return
		if action == "route":
			# A run can stop as the next turn reveals a door or creature.
			# Repeating the shortcut must not open an unrelated command.
			screen.hud.feed.flash_notice("No route here")
			return
	if button.button_index == JOY_BUTTON_B:
		screen.input_router.cancel_automation()
		_need_neutral = _stick.length() >= DEADZONE
		if screen.state.is_waiting_for_command() and screen.input_router.back_to_hero():
			return
	match button.button_index:
		JOY_BUTTON_DPAD_UP: _step(Vector2i(0, -1))
		JOY_BUTTON_DPAD_DOWN: _step(Vector2i(0, 1))
		JOY_BUTTON_DPAD_LEFT: _step(Vector2i(-1, 0))
		JOY_BUTTON_DPAD_RIGHT: _step(Vector2i(1, 0))
		JOY_BUTTON_A: _primary()
		JOY_BUTTON_B: screen.input_router.cancel_target()
		JOY_BUTTON_X: screen.input_router.open_ui("help" if _run_held else "inventory")
		JOY_BUTTON_Y: screen.input_router.open_ui("palette")
		JOY_BUTTON_START: screen.input_router.open_ui("game_menu")
		JOY_BUTTON_LEFT_STICK: screen.hud.action_bar.open_here()
		JOY_BUTTON_RIGHT_STICK:
			if screen.state.is_waiting_for_command():
				screen.input_router.cancel_automation()
				screen.input_router.send_command(";")
		JOY_BUTTON_BACK: screen.world.toggle_overview()
		JOY_BUTTON_LEFT_SHOULDER:
			if screen.input_router.input_kind() == "direction":
				screen.input_router.answer_direction("<")
			else:
				screen.world.zoom_out()
		JOY_BUTTON_RIGHT_SHOULDER:
			if screen.input_router.input_kind() == "direction":
				screen.input_router.answer_direction(">")
			else:
				screen.world.zoom_in()


## The overview is a local map cursor. NetHack receives no direction
## or travel command until the player confirms a known square.
func _browsing() -> bool:
	return active and screen.world.is_overview() and screen.input_router.can_use_map_actions() and not screen.dialogs.owns_input()


func _move_cursor(step: Vector2i) -> void:
	if _map_cell == Wayfinding.NONE:
		_map_cell = screen.state.map.hero
		screen.hud.action_bar.set_browsing(true)
	var places := screen.hud.action_bar.landmarks
	if places.selected != Wayfinding.NONE:
		if step == Vector2i.ZERO:
			return
		_map_cell = places.selected
		places.clear_selection()
	if step != Vector2i.ZERO:
		var bounds := screen.world.explored_bounds()
		_map_cell = (_map_cell + step).clamp(bounds.position, bounds.end - Vector2i.ONE)
	screen.hud.action_bar.set_map_cursor(_map_cell)
	var known := screen.state.map.is_explored(_map_cell)
	screen.world.set_hovered(_map_cell, known and screen.input_router.move_mode == "walk", known and screen.input_router.running())
	if known:
		screen.hud.inspector.show_cell(_map_cell, screen.world.screen_of_cell(_map_cell))
	else:
		screen.hud.inspector.hide_card()


func _close_cursor() -> void:
	if _map_cell != Wayfinding.NONE:
		_map_cell = Wayfinding.NONE
		screen.hud.action_bar.set_map_cursor(_map_cell)
		screen.input_router.clear_hover()
		screen.hud.action_bar.set_browsing(false)


func _choose_cell(options: bool) -> void:
	if not screen.state.map.is_explored(_map_cell):
		return
	var cell := _map_cell
	if not options and cell == screen.state.map.hero and not screen.hud.action_bar.map_primary().is_empty():
		screen.hud.action_bar.press_primary()
		return
	_close_cursor()
	screen.world.center_hero()
	if options:
		screen.dialogs.open_context_menu(cell, screen.world.screen_of_cell(cell))
	else:
		screen.input_router.click_cell(cell)


func _process(delta: float) -> void:
	if _browsing():
		# Keep the caption next to the cursor as the camera settles.
		_move_cursor(Vector2i.ZERO)
	else:
		_close_cursor()
	# Deflecting a stick to navigate a dialog or aim is one gesture.
	# Only a fresh tilt may start walking when the command prompt returns.
	if (screen.dialogs.owns_input() or get_viewport().gui_is_dragging()) and _stick.length() >= DEADZONE:
		_need_neutral = true
	if _need_neutral or _stick.length() < DEADZONE or screen.dialogs.owns_input():
		_repeat = 0.0
		return
	_repeat -= delta
	if _repeat > 0.0:
		return
	_repeat = REPEAT
	# Snap the stick to the nearest of NetHack's 8 directions.
	var angle := snappedf(_stick.angle(), PI / 4.0)
	var dir := Vector2i(roundi(cos(angle)), roundi(sin(angle)))
	if screen.state.is_waiting_for_command() or screen.input_router.input_kind() in ["direction", "map_target"]:
		_step(dir)


func _step(dir: Vector2i) -> void:
	if _browsing():
		_move_cursor(dir)
		return
	if screen.input_router.manual_count >= 0:
		return
	var key := screen.state.direction_key(dir)
	if key == "":
		return
	var kind := screen.input_router.input_kind()
	if kind == "command" and not screen.state.is_waiting_for_command():
		return  # the prompt is already taken
	if kind == "command":
		# A step at the command prompt reaches NetHack: it stops automation.
		screen.input_router.cancel_automation()
	if kind == "command" and screen.input_router.running() and screen.input_router.can_use_map_actions():
		screen.input_router.move_with_mode(dir)
		_need_neutral = _stick.length() >= DEADZONE
	elif kind == "command" and _run_held:
		# Run: shifted direction, or the G prefix when digits are directions.
		screen.send_keys(("G" + key) if screen.state.number_pad else key.to_upper())
		_need_neutral = _stick.length() >= DEADZONE
	elif kind == "direction":
		screen.input_router.answer_direction(key)
		_need_neutral = _stick.length() >= DEADZONE
	elif kind == "command" or kind == "map_target":
		screen.send_keys(key)


static func is_pad_input(event: InputEvent) -> bool:
	if event is InputEventJoypadButton:
		return event.pressed
	if event is InputEventJoypadMotion:
		if event.axis in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
			return event.axis_value > DEADZONE
		return absf(event.axis_value) > DEADZONE
	return false


## A hint for the player's current device: keyboard text, or the pad's.
static func hint(keyboard: String, pad: String) -> String:
	return pad if active else keyboard


## A: the first context action where the hero stands; in a direction or
## position prompt it confirms "here".
func _primary() -> void:
	var kind := screen.input_router.input_kind()
	if kind == "key":
		screen.send_keys(" ")
		return
	if kind == "map_target":
		_need_neutral = _stick.length() >= DEADZONE
		screen.send_keys(".")
		return
	if kind == "direction":
		screen.input_router.answer_direction(".")
		return
	if not screen.state.is_waiting_for_command():
		return
	screen.input_router.cancel_automation()
	screen.hud.action_bar.press_primary()


func _dialog_input(event: InputEvent) -> void:
	# An "Are you sure?" card sits on top of everything: it comes first.
	var modal := screen.dialogs.blocking_modal()
	var dialog: Control = modal if modal else (screen.dialogs.active if is_instance_valid(screen.dialogs.active) else null)
	if dialog == null:
		return
	var focused := get_viewport().gui_get_focus_owner()
	if focused == null or not dialog.is_ancestor_of(focused):
		focus_dialog(dialog)
	if dialog is LineDialog and event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START:
		dialog.submit()
		get_viewport().set_input_as_handled()
		return
	if dialog is QuickItemMenu and event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_X:
		dialog.inspect()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B:
		var escape := InputEventKey.new()
		escape.keycode = KEY_ESCAPE
		escape.pressed = true
		DialogHost.route_key(dialog, escape)
		get_viewport().set_input_as_handled()


## Focuses a dialog's safe answer when it declares one (No, Cancel...),
## otherwise its first button: A must never confirm by accident.
## (Untyped: it is often called deferred, after the dialog may be freed.)
static func focus_dialog(target) -> void:
	if not is_instance_valid(target) or not (target is Control) or not (target as Control).is_inside_tree():
		return
	var dialog := target as Control
	if dialog.is_queued_for_deletion() or not dialog.is_visible_in_tree() or dialog.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED:
		return
	var owner := dialog.get_viewport().gui_get_focus_owner()
	if owner and dialog.is_ancestor_of(owner):
		return
	var safe: Variant = dialog.get_meta("safe_focus") if dialog.has_meta("safe_focus") else null
	if safe is Control and is_instance_valid(safe):
		(safe as Control).focus_mode = Control.FOCUS_ALL
		(safe as Control).grab_focus()
		return
	var first := _first_focusable(dialog)
	if first:
		first.grab_focus()


static func _first_focusable(node: Node) -> Control:
	for child in node.get_children():
		if child is BaseButton and (child as Control).is_visible_in_tree() and not (child as BaseButton).disabled:
			(child as Control).focus_mode = Control.FOCUS_ALL
			return child
		var found := _first_focusable(child)
		if found:
			return found
	return null
