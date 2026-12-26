class_name UiTheme
extends RefCounted
## The game's visual language: fonts, palette, panel styles and the Godot
## Theme every screen uses. One place to tune the look.

const INK := Color("f2ebdc")
const INK_DIM := Color("b7c1c2")
const INK_FAINT := Color("889699")
const GOLD := Color("f1c579")
const GOLD_DIM := Color("a68855")
const PANEL := Color("101b23f5")
const PANEL_SOLID := Color("101b23")
const PANEL_RAISED := Color("1b2a33")
const LINE := Color("475761")
const TEAL := Color("80e2c7")
const WELL := Color("0a131a")
const BRASS := Color("a3804c")
const HP := Color("de584d")
const HP_LOW := Color("ff2e1f")
const ENERGY := Color("428ed2")
const XP := Color("b07cf0")
const GOOD := Color("6fd38a")
const WARN := Color("f0b44c")
const BAD := Color("ff887b")
const SHADOW := Color(0, 0, 0, 0.55)
## NetHack's 16 colours (CLR_BLACK..CLR_WHITE), tuned for dark panels.
const NH_COLORS := [
	Color("5a5f6e"), Color("e0533f"), Color("6fcf6a"), Color("b9893f"), Color("5d87f0"), Color("c26fe0"), Color("4fc2c9"), Color("c9c3b4"),
	Color("8a8478"), Color("ff9a3d"), Color("9dff8a"), Color("ffe066"), Color("8fb1ff"), Color("f08ff0"), Color("8ff0f0"), Color("ffffff"),
]
const NO_COLOR := 8


## A NetHack colour index as a UI colour, or fallback for NO_COLOR.
static func nh_color(index: int, fallback: Color) -> Color:
	index &= 0xFF
	return fallback if index == NO_COLOR or index < 0 or index >= NH_COLORS.size() else NH_COLORS[index]

static var _heading: Font
static var _body: Font
static var _body_bold: Font
static var _body_italic: Font
static var _theme: Theme
static var _mono: Font


static func heading_font() -> Font:
	if _heading == null:
		var font := FontVariation.new()
		font.base_font = load("res://assets/fonts/Cinzel.ttf")
		font.variation_opentype = {"wght": 700}
		_heading = font
	return _heading


static func _spaced(family: String) -> Font:
	var font := FontVariation.new()
	font.base_font = load("res://assets/fonts/" + family + ".ttf")
	font.spacing_glyph = 1
	return font


static func body_font() -> Font:
	if _body == null:
		_body = _spaced("AlegreyaSans-Medium")
	return _body


static func bold_font() -> Font:
	if _body_bold == null:
		_body_bold = _spaced("AlegreyaSans-Bold")
	return _body_bold


## For NetHack's texts laid out in columns (its help files): Noto Sans Mono.
static func mono_font() -> Font:
	if _mono == null:
		_mono = load("res://assets/fonts/NotoSansMono-Regular.ttf")
	return _mono


static func italic_font() -> Font:
	if _body_italic == null:
		_body_italic = load("res://assets/fonts/AlegreyaSans-Italic.ttf")
	return _body_italic


static func panel_style(fill := PANEL, border := LINE, radius := 8, border_width := 1, shadow := 18) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.shadow_color = SHADOW
	style.shadow_size = shadow
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	style.anti_aliasing = true
	return style


static func button_style(fill: Color, border: Color, radius := 6) -> StyleBoxFlat:
	var style := panel_style(fill, border, radius, 1, 0)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


static func theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = body_font()
	t.default_font_size = 18

	t.set_color("font_color", "Label", INK)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.6))

	t.set_stylebox("panel", "PanelContainer", panel_style())
	t.set_stylebox("panel", "Panel", panel_style())

	var normal := button_style(PANEL_RAISED, Color("364750"))
	var hover := button_style(Color("293e46"), Color(GOLD, 0.8))
	var pressed := button_style(Color("384440"), GOLD)
	var disabled := button_style(Color("111d24"), Color("24333c"))
	# Gold marks a selection or recommended action. The live controller
	# and keyboard cursor must stay visible on gold buttons as well.
	var focus := button_style(Color.TRANSPARENT, TEAL)
	focus.set_border_width_all(3)
	focus.draw_center = false
	for type in ["Button", "MenuButton", "OptionButton"]:
		t.set_stylebox("normal", type, normal)
		t.set_stylebox("hover", type, hover)
		t.set_stylebox("pressed", type, pressed)
		t.set_stylebox("disabled", type, disabled)
		t.set_stylebox("focus", type, focus)
		t.set_color("font_color", type, INK)
		t.set_color("font_hover_color", type, Color.WHITE)
		t.set_color("font_pressed_color", type, GOLD)
		t.set_color("font_disabled_color", type, INK_FAINT)
		t.set_color("font_focus_color", type, Color.WHITE)
	t.set_constant("h_separation", "Button", 8)
	t.set_stylebox("panel", "PopupMenu", panel_style(PANEL_SOLID, BRASS, 6, 1, 0))
	t.set_stylebox("hover", "PopupMenu", hover)
	t.set_color("font_color", "PopupMenu", INK)
	t.set_color("font_hover_color", "PopupMenu", GOLD)
	t.set_constant("v_separation", "PopupMenu", 13)
	t.set_constant("h_separation", "PopupMenu", 10)
	t.set_constant("icon_max_width", "PopupMenu", 24)
	t.set_constant("outline_size", "PopupMenu", 0)

	var field := button_style(WELL, Color(1, 1, 1, 0.12), 6)
	var field_focus := button_style(WELL, TEAL, 6)
	field_focus.set_border_width_all(2)
	t.set_stylebox("normal", "LineEdit", field)
	t.set_stylebox("focus", "LineEdit", field_focus)
	t.set_color("font_color", "LineEdit", INK)
	t.set_color("font_placeholder_color", "LineEdit", INK_FAINT)
	t.set_color("caret_color", "LineEdit", GOLD)
	t.set_color("selection_color", "LineEdit", Color(GOLD, 0.35))

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0, 0, 0, 0.55)
	bar_bg.set_corner_radius_all(4)
	t.set_stylebox("background", "ProgressBar", bar_bg)

	var scroll := StyleBoxFlat.new()
	scroll.bg_color = Color(1, 1, 1, 0.06)
	# A StyleBoxFlat has no intrinsic width. Leave a real thumb to grab,
	# even when the only scroll input available is a mouse button.
	scroll.content_margin_left = 6
	scroll.content_margin_right = 6
	scroll.set_corner_radius_all(4)
	var grabber := StyleBoxFlat.new()
	grabber.bg_color = Color(GOLD, 0.56)
	grabber.set_content_margin_all(6)
	grabber.set_corner_radius_all(4)
	var grabber_hover := grabber.duplicate()
	grabber_hover.bg_color = Color(GOLD, 0.88)
	t.set_stylebox("scroll", "VScrollBar", scroll)
	t.set_stylebox("grabber", "VScrollBar", grabber)
	t.set_stylebox("grabber_highlight", "VScrollBar", grabber_hover)
	t.set_stylebox("grabber_pressed", "VScrollBar", grabber_hover)

	var tooltip := panel_style(WELL, LINE, 6, 1, 10)
	t.set_stylebox("panel", "TooltipPanel", tooltip)
	t.set_color("font_color", "TooltipLabel", INK)
	t.set_font("font", "TooltipLabel", body_font())
	t.set_font_size("font_size", "TooltipLabel", 17)

	t.set_type_variation("HeaderLabel", "Label")
	t.set_font("font", "HeaderLabel", heading_font())
	t.set_font_size("font_size", "HeaderLabel", 26)
	t.set_color("font_color", "HeaderLabel", GOLD)

	t.set_type_variation("CaptionLabel", "Label")
	t.set_font_size("font_size", "CaptionLabel", 16)
	t.set_color("font_color", "CaptionLabel", INK_DIM)

	t.set_type_variation("ChoiceButton", "Button")
	t.set_stylebox("normal", "ChoiceButton", button_style(PANEL_RAISED, LINE, 8))
	t.set_stylebox("hover", "ChoiceButton", button_style(Color("294043"), GOLD, 8))
	t.set_font_size("font_size", "ChoiceButton", 19)
	_theme = t
	return t


## A shortcut lives in the corner so the action itself always has a
## plain-language label. It never takes the mouse away from the button.
static func keycap() -> Label:
	var label := caption("", Color("edcf9b"), 13)
	label.add_theme_font_override("font", bold_font())
	var key := panel_style(Color("071016e6"), Color("516067b0"), 3, 1, 0)
	key.set_content_margin_all(1)
	key.content_margin_left = 4
	key.content_margin_right = 4
	label.add_theme_stylebox_override("normal", key)
	label.position = Vector2(3, 3)
	label.custom_minimum_size.x = 18
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label


## Small keycap badge text like "[i]".
static func key_hint(key: String) -> String:
	return key


## The brass corners sit inside the frame, outside its content margins.
static func frame(panel: PanelContainer, inset := 18, shadow := 24) -> void:
	var style := panel_style(PANEL_SOLID, Color("856d48"), 8, 1, shadow)
	style.set_content_margin_all(inset)
	panel.add_theme_stylebox_override("panel", style)
	if not panel.draw.is_connected(_trim.bind(panel)):
		panel.draw.connect(_trim.bind(panel))


static func _trim(panel: PanelContainer) -> void:
	var extent := panel.size
	for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var d: Vector2 = Vector2.ONE - corner * 2
		var p: Vector2 = extent * corner + d * 5
		var h := Vector2(d.x, 0)
		var v := Vector2(0, d.y)
		panel.draw_polyline(PackedVector2Array([p + h * 24, p + h * 6, p + v * 6, p + v * 24]), Color(BRASS, 0.9), 1.0, true)
		panel.draw_colored_polygon(PackedVector2Array([p + d, p + h * 5 + v, p + h + v * 5]), GOLD)


static func inset_style(margin := 10) -> StyleBoxFlat:
	var box := panel_style(WELL, Color("32444d"), 6, 1, 0)
	box.set_content_margin_all(margin)
	return box


static func accent_button(button: Button, color := GOLD) -> void:
	button.add_theme_font_override("font", bold_font())
	button.add_theme_stylebox_override("normal", button_style(PANEL_SOLID.lerp(color, 0.16), Color(color, 0.78)))
	button.add_theme_stylebox_override("hover", button_style(PANEL_SOLID.lerp(color, 0.28), color))
	button.add_theme_color_override("font_color", color.lightened(0.24))


static func caption(text: String, color := INK_DIM, font_size := 16) -> Label:
	var label := Label.new()
	label.text = text
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func section(text: String) -> Label:
	var label := caption(text, GOLD, 18)
	label.add_theme_font_override("font", heading_font())
	return label


## An illustration with a shaded reading area on the left.
static func illustration(cover: PanelContainer, art: Texture2D, inset: int, light: Material = null) -> VBoxContainer:
	var scene := TextureRect.new()
	scene.texture = art
	scene.material = light
	scene.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	scene.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cover.add_child(scene)
	var shade := GradientTexture2D.new()
	shade.width = 512
	shade.height = 2
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color("040c14ee"), Color("061220ba"), Color("06122000")])
	shade.gradient.offsets = PackedFloat32Array([0, 0.36, 0.64])
	var veil := TextureRect.new()
	veil.texture = shade
	veil.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.add_child(veil)
	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_left", inset)
	cover.add_child(padding)
	var copy := VBoxContainer.new()
	copy.alignment = BoxContainer.ALIGNMENT_CENTER
	copy.add_theme_constant_override("separation", 11)
	padding.add_child(copy)
	return copy


static func icon_button(button: Button, asset: String, width := 28) -> void:
	button.icon = TileResolver.shared().texture(asset)
	button.add_theme_constant_override("icon_max_width", width)
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## Keep the preview on the opposite side of the pointer from the footer
## and within the screen, even for a long player-given name.
class DragAnchor extends Control:
	var footer_top := INF

	func _process(_delta: float) -> void:
		var panel := get_child(0) as Control
		var view := get_viewport_rect().size
		var p := global_position
		panel.position.x = 20 if p.x + panel.size.x + 24.0 < view.x else -panel.size.x - 20
		panel.position.y = 16 if p.y < view.y * 0.67 else -panel.size.y - 22
		if p.y > view.y - 115:
			panel.position.y = minf(footer_top, view.y - 126) - panel.size.y - p.y


## In the inventory, the title and stack count move to the header. A small
## copy follows the cursor without a card covering nearby drop targets.
static func pack_drag(item: Dictionary, state: GameState) -> Control:
	var anchor := Control.new()
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art := TextureRect.new()
	art.texture = ItemText.icon(item, state)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.size = Vector2(32, 32)
	art.position = Vector2(10, -32)
	art.modulate.a = 0.82
	anchor.add_child(art)
	return anchor


## The board and containers have room for a floating caption.
static func drag_preview(item: Dictionary, state: GameState, count := 1, title := "") -> DragAnchor:
	var preview := PanelContainer.new()
	preview.theme = theme()
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.add_theme_stylebox_override("panel", panel_style(Color("162a33f5"), TEAL, 6, 1, 12))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	preview.add_child(row)
	var art := TextureRect.new()
	art.texture = ItemText.icon(item, state)
	art.custom_minimum_size = Vector2(40, 40)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(art)
	if title.is_empty():
		title = ItemText.sentence(ItemText.short_name(item)) if count == 1 else "%d stacks" % count
	var label := caption(title, INK, 18)
	label.add_theme_font_override("font", bold_font())
	if label.text.length() > 32:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 300
	row.add_child(label)
	var anchor := DragAnchor.new()
	anchor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.position = Vector2(14, 12)
	anchor.add_child(preview)
	return anchor


## Escape player-supplied names and NetHack's literal bracketed choices
## before adding any rich text markup. The query is already lower case.
static func highlight_matches(line: String, needle: String, color := "#f2c14e") -> String:
	if needle == "":
		return line.replace("[", "[lb]")
	var result := ""
	var at := 0
	var lower := line.to_lower()
	while true:
		var found := lower.find(needle, at)
		if found < 0:
			break
		result += line.substr(at, found - at).replace("[", "[lb]")
		result += "[bgcolor=%s][color=#14110c]%s[/color][/bgcolor]" % [color, line.substr(found, needle.length()).replace("[", "[lb]")]
		at = found + needle.length()
	return result + line.substr(at).replace("[", "[lb]")
