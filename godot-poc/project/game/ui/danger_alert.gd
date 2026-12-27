class_name DangerAlert
extends CanvasLayer
## Life-or-death states the eye must not miss, wherever the player is
## looking and whatever panel is open (this layer sits above the dialogs):
## a pulsing alert at the top centre that says what is wrong in plain words
## with direct access to relevant supplies and a red glow around the screen
## edge while something is deadly. A short alarm sounds when a deadly state
## starts. Reduced motion: no pulse, still big and bright.
##
## Use only known supplies. Looking at the pack never consumes anything.

const DEADLY_HUNGER := ["Fainting", "Fainted", "Starved"]

var screen: GameScreen
var panel: PanelContainer
var title_label: Label
var detail_label: Label
var action_button: Button
var _mark: Label
var _slim := false
var _action := ""
var _glow: ColorRect
var _glow_material: ShaderMaterial
var _alerts: Array = []
var _time := 0.0
## When each deadly state was last seen (msec): the alarm sounds when one
## begins, not when NetHack's field-by-field status updates blink it.
var _seen_at := {}

const GLOW_SHADER := """
shader_type canvas_item;
uniform vec4 tint : source_color = vec4(1.0, 0.12, 0.06, 1.0);
uniform float strength = 0.0;
void fragment() {
	vec2 d = abs(UV - 0.5) * 2.0;
	float edge = max(d.x * 0.92, d.y);
	COLOR = vec4(tint.rgb, smoothstep(0.76, 1.0, edge) * strength);
}
"""


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	name = "DangerAlert"
	layer = 30
	_glow = ColorRect.new()
	_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow_material = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = GLOW_SHADER
	_glow_material.shader = shader
	_glow.material = _glow_material
	_glow.visible = false
	add_child(_glow)

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.theme = UiTheme.theme()
	panel.visible = false
	add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)
	_mark = Label.new()
	_mark.text = "!"
	_mark.name = "Mark"
	_mark.add_theme_font_override("font", UiTheme.bold_font())
	_mark.add_theme_font_size_override("font_size", 30)
	_mark.add_theme_color_override("font_color", Color.WHITE)
	_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mark.custom_minimum_size = Vector2(44, 44)
	var mark_style := StyleBoxFlat.new()
	mark_style.bg_color = Color(0, 0, 0, 0.35)
	mark_style.set_corner_radius_all(22)
	_mark.add_theme_stylebox_override("normal", mark_style)
	row.add_child(_mark)
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 0)
	row.add_child(words)
	title_label = Label.new()
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_color_override("font_color", Color.WHITE)
	words.add_child(title_label)
	detail_label = Label.new()
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.add_theme_font_size_override("font_size", 17)
	detail_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.92))
	words.add_child(detail_label)
	action_button = Button.new()
	action_button.focus_mode = Control.FOCUS_NONE
	action_button.custom_minimum_size = Vector2(0, 44)
	action_button.add_theme_font_size_override("font_size", 18)
	action_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action_button.pressed.connect(_use_action)
	row.add_child(action_button)

	screen.hud.hero_card.resized.connect(_fit)
	screen.hud.minimap.size_changed.connect(_fit)
	screen.hud.root.resized.connect(_fit)
	panel.visibility_changed.connect(screen.dialogs._fit_banner)
	panel.minimum_size_changed.connect(func() -> void:
		if panel.visible:
			panel.offset_bottom = panel.offset_top + 1.0, CONNECT_DEFERRED)
	screen.state.status_changed.connect(_refresh)
	screen.state.inventory_changed.connect(_fit)
	_refresh()


## A status with its own persistent warning needs no second onset card.
func announces(id: String) -> bool:
	return _alerts.any(func(alert: Dictionary) -> bool: return alert.id == id)


## The states worth an alert, worst first.
func alerts() -> Array:
	var status := screen.state.status
	var list := []
	var hunger := status.hunger()
	if hunger in DEADLY_HUNGER:
		list.append({"id": hunger, "title": "FAINTING FROM HUNGER" if hunger == "Fainting" else hunger.to_upper(),
			"detail": "You will pass out. Eat something now." if hunger != "Fainted" else "You have passed out from hunger.", "deadly": true, "eat": hunger != "Fainted"})
	for condition in status.active_conditions():
		if condition.deadly:
			list.append({"id": condition.id, "title": str(condition.label).to_upper(), "detail": str(StatusEffects.TABLE.get(str(condition.id), ["", "", "", ""])[3]),
				"deadly": true, "eat": false})
	var hp := status.number(StatusModel.Field.HP)
	var hp_max := status.number(StatusModel.Field.HPMAX)
	if status.low_health():
		list.append({"id": "hp", "title": "HIT POINTS LOW", "detail": "%d of %d left." % [hp, hp_max], "deadly": true, "eat": false})
	if hunger == "Weak":
		list.append({"id": hunger, "title": "WEAK FROM HUNGER", "detail": "Eat soon.", "deadly": false, "eat": true})
	var burden := status.encumbrance()
	if burden in ["Strained", "Overtaxed", "Overloaded"]:
		list.append({"id": burden, "title": burden.to_upper(), "detail": str(StatusEffects.TABLE.get(burden, ["", "", "", ""])[3]), "deadly": false, "eat": false})
	return list


func _refresh() -> void:
	_alerts = alerts()
	if _alerts.is_empty():
		panel.visible = false
		_glow.visible = false
		return
	var top: Dictionary = _alerts[0]
	title_label.text = str(top.title)
	var detail := str(top.detail)
	if _alerts.size() > 1:
		detail += "   ·   " + ", ".join(_alerts.slice(1).map(func(a: Dictionary) -> String: return str(a.title).capitalize()))
	detail_label.text = detail
	panel.visible = true
	_fit()
	var deadly: bool = _alerts.any(func(a: Dictionary) -> bool: return a.deadly)
	_glow.visible = deadly
	# The alarm once, when a deadly state begins (not on every update).
	var now := Time.get_ticks_msec()
	var fresh := false
	for alert in _alerts:
		if alert.deadly:
			var title := str(alert.title)
			if now - int(_seen_at.get(title, -100000)) > 5000:
				fresh = true
			_seen_at[title] = now
	if fresh:
		var audio := screen.get_node_or_null("AudioDirector")
		if audio:
			audio.play("alarm", -4.0)


## Keep danger visible during another interaction without offering a
## second command or covering the active controls.
func _needs_strip() -> bool:
	return screen.dialogs.owns_input() or screen.dialogs.banner.visible or get_viewport().gui_is_dragging()


func _fit() -> void:
	if _alerts.is_empty():
		return
	_slim = _needs_strip()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE if _slim else Control.MOUSE_FILTER_STOP
	var narrow := screen.hud.banner_space() < 510.0
	_action = ""
	if _alerts.any(func(a: Dictionary) -> bool: return a.eat):
		_action = "eat"
	elif announces("hp") and not ItemActions.supply(screen.state, "healing").is_empty():
		_action = "healing"
	elif _alerts[0].id == screen.state.status.encumbrance():
		_action = "drop"
	_mark.visible = not (_slim or narrow)
	title_label.add_theme_font_override("font", UiTheme.bold_font() if _slim else UiTheme.heading_font())
	title_label.add_theme_font_size_override("font_size", 16 if _slim else (20 if narrow else 26))
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if _slim else HORIZONTAL_ALIGNMENT_LEFT
	detail_label.visible = not _slim
	action_button.visible = _action != "" and not _slim
	action_button.text = _action_label()
	var color := Color("a1241d") if _alerts[0].deadly else Color("8a5615")
	var style := UiTheme.panel_style(Color(color, 0.97), Color(1, 0.85, 0.7, 0.9), 5 if _slim else 12, 1, 4 if _slim else 20)
	if _slim:
		style.content_margin_top = 0
		style.content_margin_bottom = 0
		panel.scale = Vector2.ONE
	panel.add_theme_stylebox_override("panel", style)
	panel.offset_top = 0.0 if _slim else 14.0
	screen.hud.place_banner(panel, 300.0 if _slim else (540.0 if _action != "" or _alerts.size() > 1 else 420.0))


func _use_action() -> void:
	if not screen.input_router.can_use_map_actions() or _needs_strip():
		return
	match _action:
		"eat":
			screen.input_router.send_command("e")
		"healing":
			screen.input_router.open_ui("healing")
		"drop":
			screen.dialogs.open_ground(DialogHost.GroundMode.LIGHTEN_LOAD)


func _action_label() -> String:
	match _action:
		"healing":
			return "Healing ›"
		"drop":
			return "Drop…" if GamepadRouter.active or not Motion.key_hints() else "Drop…  D"
		"eat":
			return "Eat…" if GamepadRouter.active or not Motion.key_hints() else "Eat…  e"
	return ""


func _process(delta: float) -> void:
	if not panel.visible:
		return
	if _slim != _needs_strip() or action_button.text != _action_label():
		_fit()
	action_button.disabled = not screen.input_router.can_use_map_actions()
	_time += delta
	var deadly := _glow.visible
	if Motion.enabled():
		# A heartbeat: faster and stronger when deadly.
		var speed := 4.2 if deadly else 2.4
		var beat := 0.5 + 0.5 * sin(_time * speed)
		panel.modulate = Color(1, 1, 1, 0.82 + 0.18 * beat)
		panel.pivot_offset = panel.size / 2.0
		panel.scale = Vector2.ONE if _slim else Vector2.ONE * (1.0 + (0.035 if deadly else 0.02) * beat)
		_glow_material.set_shader_parameter("strength", (0.12 + 0.13 * beat) if _slim else (0.21 + 0.25 * beat))
	else:
		panel.modulate = Color.WHITE
		panel.scale = Vector2.ONE
		_glow_material.set_shader_parameter("strength", 0.18 if _slim else 0.34)
