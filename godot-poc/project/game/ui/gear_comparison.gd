class_name GearComparison
extends PanelContainer
## A type's base damage is public once the type is known. Skills, special
## attacks and opponent effects make predicting an actual hit misleading.
## Armor totals can be calculated only with a public enchantment value.


static func ratings(item: Dictionary) -> Array:
	if item.get("semanticKnown") != true:
		return []
	var type := str(item.get("semanticName", ""))
	var group := str(item.get("publicClass", ""))
	if group in ["weapon", "tool"] and GearValues.DAMAGE.has(type):
		var dice: Vector4i = GearValues.DAMAGE[type]
		return [Vector2i(dice.x, dice.y), Vector2i(dice.z, dice.w)]
	if group == "armor" and GearValues.PROTECTION.has(type):
		var base := int(GearValues.PROTECTION[type])
		var fields: Dictionary = item.get("knownFields", {})
		if not fields.has("enchantment"):
			return [base, null]
		# ARM_BONUS in hack.h. Damage cannot remove more than base protection.
		var wear := maxi(int(fields.get("erosion", 0)), int(fields.get("corrosion", 0)))
		return [base, base + int(fields.enchantment) - mini(base, wear)]
	return []


func setup(item: Dictionary, rival: Dictionary, state: GameState) -> void:
	name = "Comparison"
	var armor: bool = item.publicClass == "armor"
	var title := "Protection" if armor else "Base damage"
	var tip := "Higher protection lowers armor class. Total includes known enchantment and wear." if armor else "Base damage per hit against small or medium creatures and large creatures. Skills, enchantment and special effects can change a hit."
	tooltip_text = tip
	mouse_filter = Control.MOUSE_FILTER_PASS
	var style := UiTheme.panel_style(Color("14232b"), UiTheme.LINE, 6, 1, 7)
	style.content_margin_top = 4
	style.content_margin_bottom = 5
	add_theme_stylebox_override("panel", style)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 4)
	add_child(grid)
	for heading: String in [title, "Base" if armor else "Small", "Total" if armor else "Large"]:
		var header := UiTheme.caption(heading, UiTheme.INK_DIM, 15)
		if heading != title:
			header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(header)
	_row(grid, item, state, UiTheme.TEAL, "")
	if not rival.is_empty():
		_row(grid, rival, state, UiTheme.GOLD, "Worn" if armor else "In hand")


func _row(grid: GridContainer, item: Dictionary, state: GameState, color: Color, position_name: String) -> void:
	var subject := HBoxContainer.new()
	subject.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	subject.mouse_filter = Control.MOUSE_FILTER_PASS
	subject.tooltip_text = ItemText.display_name(item)
	grid.add_child(subject)
	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.custom_minimum_size = Vector2(24, 24)
	art.texture = ItemText.icon(item, state)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	subject.add_child(art)
	var title := ItemText.sentence(ItemText.short_name(item))
	var label := UiTheme.caption(title if position_name == "" else position_name + " · " + title, color, 16)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	subject.add_child(label)
	for score in ratings(item):
		var value := "?" if score == null else str(score)
		if score is Vector2i:
			value = "%d–%d" % [score.x, score.y] if score.y != score.x else str(score.x)
		var stat := UiTheme.caption(value, UiTheme.WARN if score == null else UiTheme.INK, 17)
		stat.add_theme_font_override("font", UiTheme.bold_font())
		stat.custom_minimum_size.x = 48
		stat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grid.add_child(stat)
