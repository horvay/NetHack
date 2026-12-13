class_name SavePicker
extends ModalCard
## Resume and deletion have separate targets. Only the confirmation can
## delete a save. A failed deletion leaves the hero in the list.

var _on_pick: Callable
var on_deleted: Callable


func setup(saves: Array[Dictionary], on_pick: Callable) -> void:
	_on_pick = on_pick
	card_width = 700
	set_title("Saved heroes", "Choose a hero to continue their adventure.")
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	scroll_body(list, mini(540, 94 * saves.size()))
	for save in saves:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		list.add_child(row)
		var button := Button.new()
		button.custom_minimum_size.y = 86
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var role: String = CharacterOptions.ROLES.get(save.character.get("role", ""), {}).get("label", "Adventurer")
		button.text = "%s the %s\nSaved %s" % [save.name, role, SaveCatalog.when(int(save.modified))]
		button.tooltip_text = "Continue as %s" % save.name
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UiTheme.icon_button(button, TileResolver.shared().player_avatar_id(save.character), 60)
		button.pressed.connect(func() -> void:
			close()
			_on_pick.call(save))
		row.add_child(button)
		var delete := Button.new()
		delete.text = "Delete"
		delete.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		delete.custom_minimum_size = Vector2(100, 48)
		delete.add_theme_color_override("font_color", UiTheme.BAD)
		delete.tooltip_text = "Permanently delete %s’s saved game" % save.name
		delete.pressed.connect(_confirm_delete.bind(save, button))
		row.add_child(delete)
	add_footer_button("Cancel  Esc", close)


func _confirm_delete(save: Dictionary, resume: Button) -> void:
	var confirm := ConfirmDialog.new()
	confirm.setup("Delete %s?" % save.name, "This permanently removes the saved game.", "Delete", func() -> void:
		if DirAccess.remove_absolute(str(save.path)) != OK:
			subtitle_label.text = "Couldn’t delete this save. The file may be in use."
			return
		close()
		if on_deleted.is_valid():
			on_deleted.call())
	# Like checkpoint confirmations, this is the top card on the title.
	# Esc and pad B dismiss it without also closing the picker underneath.
	confirm.closed.connect(resume.grab_focus)
	get_parent().add_child(confirm)


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	return false
