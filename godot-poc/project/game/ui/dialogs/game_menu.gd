class_name GameMenu
extends ModalCard
## Resume is always the safe choice. The two ways out still go through
## NetHack, including its own save and quit confirmations.

var screen: GameScreen
var buttons := {}


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	card_width = 574
	var state := screen.state
	set_title("Paused", "%s   ·   %s   ·   Turn %d" % [state.character.get("name", "Hero"), state.level_name(true), state.status.turn()])
	var resume := _button("resume", "Resume  " + ("B" if GamepadRouter.active else "Esc"), "stairs-down-action-icon")
	resume.alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiTheme.accent_button(resume, UiTheme.TEAL)
	body.add_child(resume)
	set_meta("safe_focus", resume)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 6)
	body.add_child(grid)
	for item in [
		["palette", "Commands", "book-of-the-dead"], ["help", "Field guide", "spellbook-class-icon"],
		["attributes", "Attributes", "armor-class-icon"], ["discoveries", "Discoveries", "crystal-ball"],
		["history", "Message history", "scroll-class-icon"], ["settings", "Settings", "tool-class-icon"],
	]:
		grid.add_child(_button(item[0], item[1], item[2]))
	if state.seed != "":
		var seed := HBoxContainer.new()
		var value := UiTheme.caption("Dungeon seed   " + state.seed)
		value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		value.tooltip_text = state.seed
		seed.add_child(value)
		var copy := Button.new()
		copy.text = "Copy seed"
		copy.custom_minimum_size = Vector2(122, 40)
		copy.tooltip_text = "Use this seed with the same hero and options to revisit the starting room."
		copy.pressed.connect(func() -> void:
			DisplayServer.clipboard_set(state.seed)
			copy.text = "Copied")
		seed.add_child(copy)
		body.add_child(seed)
	var save := _button("save", "Save and exit", "chest")
	UiTheme.accent_button(save)
	save.tooltip_text = "Save this hero and return to the title screen."
	footer.add_child(save)
	var quit := _button("quit", "Quit run", "grave")
	quit.add_theme_color_override("font_color", UiTheme.BAD)
	quit.tooltip_text = "End this run permanently. NetHack will ask first."
	footer.add_child(quit)


func _button(id: String, text: String, art: String) -> Button:
	var button := Button.new()
	button.name = id
	button.text = text
	UiTheme.icon_button(button, art, 32)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 52
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(_choose.bind(id))
	if id in ["save", "quit", "attributes", "discoveries"]:
		button.disabled = not screen.input_router.can_use_map_actions()
	buttons[id] = button
	return button


func handle_key(event: InputEventKey) -> bool:
	if event.keycode == KEY_ESCAPE:
		close()
		return true
	return false


func _choose(id: String) -> void:
	close()
	match id:
		"resume":
			pass
		"save":
			screen.input_router.send_command("S")
		"quit":
			screen.input_router.send_command("#quit\n")
		"attributes":
			screen.input_router.send_command(char(24))
		"discoveries":
			screen.input_router.send_command("\\")
		_:
			screen.input_router.open_ui(id)
