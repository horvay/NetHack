class_name ConfirmDialog
extends ModalCard
## "Are you sure?" for actions that can hurt the hero or end the run.

var _on_yes: Callable
var _previous: Control


func setup(question: String, detail: String, yes_label: String, on_yes: Callable) -> void:
	name = "Confirm"
	_on_yes = on_yes
	# While it is open, nothing reaches the game (DialogHost.owns_input).
	add_to_group("blocking_modal")
	card_width = 480.0
	dim_alpha = 0.5
	set_title(question, detail)
	# The safe answer has the focus: Enter (or pad A) on it cancels.
	var cancel := add_footer_button("Cancel  Esc", close)
	UiTheme.accent_button(cancel, UiTheme.TEAL)
	var proceed := add_footer_button(yes_label, _yes)
	proceed.add_theme_color_override("font_color", UiTheme.BAD)
	# A confirmation can sit over live controls, including a text prompt.
	# Keep Tab and directional navigation within these two buttons.
	for button: Button in [cancel, proceed]:
		button.focus_next = button.get_path_to(proceed if button == cancel else cancel)
		button.focus_previous = button.focus_next
		button.focus_neighbor_left = button.get_path_to(cancel)
		button.focus_neighbor_right = button.get_path_to(proceed)
		button.focus_neighbor_top = ^"."
		button.focus_neighbor_bottom = ^"."
	set_meta("safe_focus", cancel)


func _ready() -> void:
	super._ready()
	_previous = get_viewport().gui_get_focus_owner()
	closed.connect(_release_focus)
	GamepadRouter.focus_dialog.call_deferred(self)


func _release_focus() -> void:
	remove_from_group("blocking_modal")
	# A caller may already have chosen a better place to return, such as
	# the Resume button after cancelling deletion of a saved hero.
	if get_viewport().gui_get_focus_owner() or not is_instance_valid(_previous):
		return
	if _previous.is_visible_in_tree() and not _previous.is_queued_for_deletion() and _previous.get_focus_mode_with_override() != Control.FOCUS_NONE:
		_previous.grab_focus()


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	return false


func _yes() -> void:
	_previous = null
	close()
	_on_yes.call()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
