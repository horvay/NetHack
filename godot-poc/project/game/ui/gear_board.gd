class_name GearBoard
extends Control
## The paper doll and its drop targets. The buttons are in head-to-toe
## reading order, even though they sit on both sides of the portrait.

signal slot_chosen(slot: String)
signal equip_requested(slot: String, item: Dictionary)
signal equip_from_floor(id: int, slot: String)
signal hint_changed(text: String)

# Name, NetHack worn mask, empty-slot silhouette, column, row.
const SLOTS := {
	"armor.helm": ["Helm", 0x4, "helmet", 0, 0],
	"eyes": ["Eyewear", 0x80000, "lenses", 1, 0],
	"amulet": ["Amulet", 0x10000, "amulet-class-icon", 1, 1],
	"armor.cloak": ["Cloak", 0x2, "cloak", 0, 1],
	"armor.body": ["Body armor", 0x1, "leather-armor", 0, 2],
	"armor.shirt": ["Shirt", 0x40, "t-shirt", 0, 3],
	"armor.gloves": ["Gloves", 0x10, "gloves", 0, 4],
	"ring.left": ["Left ring", 0x20000, "ring-class-icon", 1, 2],
	"ring.right": ["Right ring", 0x40000, "ring-class-icon", 1, 3],
	"mainHand": ["Main hand", 0x100, "weapon-class-icon", 2, 0],
	"armor.shield": ["Shield", 0x8, "small-shield", 1, 4],
	"alternate": ["Alternate", 0x400, "dagger", 2, 1],
	"quiver": ["Quiver", 0x200, "arrow", 2, 2],
	"armor.boots": ["Boots", 0x20, "boots", 0, 5],
}
const COVERED_BY := {"armor.body": ["armor.cloak"], "armor.shirt": ["armor.cloak", "armor.body"]}
const TWO_HANDED_WORDS := ["two-handed", "battle-axe", "double-headed axe", "quarterstaff", "staff", "mattock", "broad pick",
	"halberd", "bardiche", "voulge", "fauchard", "guisarme", "glaive", "lucern hammer", "bec de corbin", "partisan",
	"ranseur", "spetum", "polearm", "poleaxe", "pole cleaver", "pole sickle", "pruning hook", "unicorn horn", "tsurugi", "long samurai sword"]

var screen: GameScreen
var portrait: TextureRect
var buttons := {}
var selected := ""
var _dragging: Dictionary = {}
var _from_floor := false
var _info: Label
var _nameplate: Label
var _portrait_asset := ""
var _silhouettes := {}


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(280, 314)
	portrait = TextureRect.new()
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.mouse_filter = Control.MOUSE_FILTER_STOP
	portrait.tooltip_text = "Drag an item here to equip it"
	portrait.set_drag_forwarding(Callable(), _can_drop.bind("hero"), _drop.bind("hero"))
	portrait.mouse_entered.connect(_hover.bind("hero"))
	portrait.mouse_exited.connect(_hover.bind(""))
	add_child(portrait)
	_nameplate = UiTheme.caption("", UiTheme.GOLD, 20)
	_nameplate.add_theme_font_override("font", UiTheme.heading_font())
	_nameplate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nameplate.clip_text = true
	_nameplate.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_nameplate)
	for slot in SLOTS:
		var button := Button.new()
		button.name = str(slot).replace(".", "_")
		button.set_meta("slot", slot)
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_theme_constant_override("icon_max_width", 42)
		button.add_theme_constant_override("h_separation", 2)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(slot_chosen.emit.bind(slot))
		button.set_drag_forwarding(_drag.bind(slot), _can_drop.bind(slot), _drop.bind(slot))
		button.mouse_entered.connect(_hover.bind(slot))
		button.mouse_exited.connect(_hover.bind(""))
		buttons[slot] = button
		add_child(button)
	_info = UiTheme.caption("", UiTheme.INK_DIM, 15)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.clip_text = true
	_info.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_info.tooltip_text = "Lower armor class is better"
	add_child(_info)
	screen.hud.armor_feedback_changed.connect(_refresh_armor)
	resized.connect(_layout)
	refresh()


func _layout() -> void:
	var gap := 6.0
	var h := floorf((size.y - gap * 6.0) / 7.0)
	var w := minf(110.0, floorf(size.x * 0.25))
	var center_width := size.x - w * 2.0 - 2.0 * gap
	var bottom_w := floorf((size.x - 2.0 * gap) / 3.0)
	for slot in SLOTS:
		var info: Array = SLOTS[slot]
		var button: Button = buttons[slot]
		var bottom: bool = info[3] == 2
		var x := (bottom_w + gap) * int(info[4]) if bottom else (size.x - w if info[3] == 1 else 0.0)
		var y := (h + gap) * (6 if bottom else int(info[4]))
		button.position = Vector2(x, y)
		button.size = Vector2(bottom_w if bottom else w, h)
		button.add_theme_font_size_override("font_size", 15 if w >= 88 else 13)
		if slot != "alternate":
			button.text = "Body" if slot == "armor.body" and w < 88 else str(info[0])
	portrait.position = Vector2(w + gap, 0)
	portrait.size = Vector2(center_width, 6 * (h + gap) - 49.0)
	_nameplate.visible = portrait.size.y >= center_width + 82
	_nameplate.position = Vector2(w + gap, (portrait.size.y - center_width) * 0.5 - 40)
	_nameplate.size = Vector2(center_width, 30)
	_info.position = Vector2(w + gap, minf(portrait.size.y, (portrait.size.y + center_width) * 0.5 + 19))
	_info.size = Vector2(center_width, 43)
	queue_redraw()


func _draw() -> void:
	if portrait == null:
		return
	var center := portrait.get_rect().get_center()
	var r := minf(portrait.size.x, portrait.size.y) * 0.485
	var glow := UiTheme.TEAL if not _dragging.is_empty() and best_slot(_dragging) != "" else UiTheme.GOLD
	for i in range(20, 0, -1):
		draw_circle(center, r * i * 0.09, Color(glow, 0.010))
	for radius in [r, r * 0.93, r * 0.72]:
		draw_arc(center, radius, 0, TAU, 80, Color(glow, 0.18), 1.0, true)
	for i in 24:
		var d := Vector2.from_angle(TAU * float(i) / 24.0)
		draw_line(center + d * r * 0.93, center + d * r * (1.08 if i % 3 == 0 else 1.0), Color(glow, 0.34), 1.5, true)


## Etch a hollow outline of the slot's item. Only actual equipment gets
## the full-color item art. Cache the shapes for the life of this panel.
func _empty_slot(asset: String) -> Texture2D:
	if not _silhouettes.has(asset):
		var art := TileResolver.shared().texture(asset)
		if art == null:
			return null
		var source := art.get_image()
		source.resize(32, 32, Image.INTERPOLATE_BILINEAR)
		var inside := BitMap.new()
		inside.create_from_image_alpha(source, 0.45)
		inside.grow_mask(-1, Rect2i(Vector2i.ZERO, source.get_size()))
		var mask := Image.create_empty(32, 32, false, Image.FORMAT_LA8)
		for y in 32:
			for x in 32:
				var pixel := source.get_pixel(x, y)
				if pixel.a < 0.45:
					continue
				var alpha := 0.09 if inside.get_bit(x, y) else 1.0
				mask.set_pixel(x, y, Color(1, 1, 1, alpha))
		_silhouettes[asset] = ImageTexture.create_from_image(mask)
	return _silhouettes[asset]


func _refresh_armor() -> void:
	# The last completed change is not a preview of the item in hand.
	var feedback := screen.hud.armor_summary if _dragging.is_empty() else ""
	_info.text = feedback if feedback != "" else "Armor class %s\nLower is better" % screen.state.status.text(StatusModel.Field.AC)
	_info.add_theme_color_override("font_color", screen.hud.armor_color if feedback != "" else UiTheme.INK_DIM)


func refresh() -> void:
	var resolver := TileResolver.shared()
	var hero := screen.state.map.hero
	var asset := resolver.hero_form_asset(screen.state.map.cell(hero))
	if asset == "":
		asset = resolver.player_avatar_id(screen.state.character)
	if asset != _portrait_asset:
		_portrait_asset = asset
		portrait.texture = resolver.portrait(asset)
		var painted: bool = resolver.assets.get(asset, {}).get("portrait", false)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if painted else CanvasItem.TEXTURE_FILTER_NEAREST
		portrait.material = HeroPortrait.medallion(asset) if painted else null
	_nameplate.text = str(screen.state.character.get("name", ""))
	portrait.modulate.a = ActorLayer.INVISIBLE_HERO_ALPHA if screen.hud.portrait_invisible else 1.0
	_refresh_armor()
	for slot in buttons:
		var button: Button = buttons[slot]
		var item := item_in(slot)
		var label := str(SLOTS[slot][0])
		if slot == "alternate":
			button.text = "Off hand" if ItemText.in_off_hand(item) else label
		button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if item.is_empty() else CanvasItem.TEXTURE_FILTER_NEAREST
		if item.is_empty():
			button.icon = _empty_slot(SLOTS[slot][2])
			button.tooltip_text = label + " · Empty"
			if button.has_meta("place"):
				button.remove_meta("place")
		else:
			button.icon = ItemText.icon(item, screen.state)
			button.tooltip_text = "%s\n%s" % [ItemText.display_name(item), ItemText.equip_place(item).where]
			button.set_meta("place", ItemText.equip_place(item).tag)
	_restyle()


func highlight(slot: String) -> void:
	selected = slot
	_restyle()


func _restyle() -> void:
	for slot in buttons:
		var button: Button = buttons[slot]
		var worn := button.has_meta("place")
		var valid := not _dragging.is_empty() and can_equip(slot, _dragging)
		var lit: bool = selected == slot and _dragging.is_empty()
		var highlight := valid or (lit and not worn)
		var fill := Color("163532") if highlight else (Color("413624") if lit else (UiTheme.PANEL_RAISED if worn else UiTheme.WELL))
		var border := UiTheme.TEAL if highlight else (UiTheme.GOLD if lit else (UiTheme.BRASS if worn else Color("31424b")))
		for key in ["normal", "hover", "pressed"]:
			var active: bool = key != "normal"
			var style := UiTheme.button_style(fill.lightened(0.08) if active else fill, (UiTheme.GOLD if worn else UiTheme.TEAL) if active else border)
			style.set_content_margin_all(3)
			button.add_theme_stylebox_override(key, style)
		button.add_theme_color_override("font_color", UiTheme.TEAL if highlight else (UiTheme.GOLD if worn else UiTheme.INK_DIM))
		var tint := Color.WHITE if worn else (UiTheme.TEAL if highlight else Color("7a93a1"))
		for key in ["icon_normal_color", "icon_hover_color", "icon_focus_color", "icon_pressed_color"]:
			button.add_theme_color_override(key, tint)
		button.modulate.a = 1.0 if _dragging.is_empty() or valid else 0.48
	queue_redraw()


func _hover(slot: String) -> void:
	if slot == "hero":
		slot = best_slot(_dragging) if not _dragging.is_empty() else ""
	if slot == "":
		hint_changed.emit("")
		return
	if _dragging.is_empty():
		var item := item_in(slot)
		var empty := "Empty slot" if selected == slot else "Empty · Click to see what fits"
		hint_changed.emit(ItemText.display_name(item) if not item.is_empty() else empty)
	elif fits(slot, _dragging):
		var why := blocker(slot, _dragging)
		if why != "":
			hint_changed.emit(why)
		elif _from_floor:
			hint_changed.emit("Pick up, then equip in %s   ·   Separate actions" % SLOTS[slot][0])
		else:
			hint_changed.emit("Equip %s · %s" % [ItemText.short_name(_dragging), SLOTS[slot][0]])
	else:
		hint_changed.emit("That item doesn't fit here.")


func item_in(slot: String) -> Dictionary:
	for item in screen.state.inventory:
		if int(item.get("wornMask", 0)) & int(SLOTS[slot][1]):
			return item
	return {}


static func slot_of(item: Dictionary) -> String:
	for slot in SLOTS:
		if int(item.get("wornMask", 0)) & int(SLOTS[slot][1]):
			return slot
	return ""


static func fits(slot: String, item: Dictionary) -> bool:
	if item.is_empty():
		return false
	var held := slot_of(item)
	if held != "":
		return (held == "alternate" and slot == "mainHand") or (held == "mainHand" and slot == "alternate")
	var cls := str(item.get("publicClass", ""))
	match slot:
		"mainHand", "alternate":
			return cls == "weapon" or "mainHand" in item.get("equipmentSlots", [])
		"quiver":
			return cls in ["weapon", "gem"]
		"ring.left", "ring.right":
			return cls == "ring"
		"amulet":
			return cls == "amulet"
		"eyes":
			return "eyes" in item.get("equipmentSlots", []) or (cls == "tool" and RegEx.create_from_string("(?i)blindfold|lenses|towel").search(ItemText.display_name(item)) != null)
	return cls == "armor" and ArmorSlots.slot_for(item) == slot


func blocker(slot: String, item: Dictionary) -> String:
	if slot == "mainHand" and is_two_handed(item) and not item_in("armor.shield").is_empty():
		return "Take off your shield first. This weapon needs both hands."
	if slot == "armor.shield" and is_two_handed(item_in("mainHand")):
		return "Put away your two-handed weapon before equipping a shield."
	if slot in ["ring.left", "ring.right", "amulet", "eyes"] and not item_in(slot).is_empty():
		return "Remove the %s first." % ItemText.short_name(item_in(slot))
	return ""


func can_equip(slot: String, item: Dictionary) -> bool:
	return fits(slot, item) and blocker(slot, item) == ""


func best_slot(item: Dictionary) -> String:
	if can_equip("quiver", item) and ItemActions.prefers_quiver(item):
		return "quiver"
	if fits("mainHand", item):
		return "mainHand" if can_equip("mainHand", item) else ""
	for slot in SLOTS:
		if can_equip(slot, item):
			return slot
	return ""


static func is_two_handed(item: Dictionary) -> bool:
	var text := ItemText.display_name(item).to_lower()
	if text.contains("weapon in hands"):
		return true
	for word in TWO_HANDED_WORDS:
		if text.contains(word):
			return true
	return false


func _drag(_at: Vector2, slot: String) -> Variant:
	var item := item_in(slot)
	if item.is_empty() or not screen.state.is_waiting_for_command():
		return null
	(buttons[slot] as Button).set_drag_preview(UiTheme.pack_drag(item, screen.state))
	return {"inventory_slot": item, "gear_slot": slot}


func _can_drop(_at: Vector2, data: Variant, slot: String) -> bool:
	if not data is Dictionary or not screen.state.is_waiting_for_command():
		return false
	if data.has("floor_item") and (int(data.floor_id) <= 0 or data.cell != screen.state.map.hero):
		return false
	var item: Dictionary = data.get("inventory_slot", data.get("floor_item", {}))
	if slot == "hero":
		return best_slot(item) != ""
	return can_equip(slot, item)


func _drop(_at: Vector2, data: Variant, slot: String) -> void:
	var item: Dictionary = data.get("inventory_slot", data.get("floor_item", {}))
	if slot == "hero":
		slot = best_slot(item)
	if data.has("floor_item"):
		equip_from_floor.emit(int(data.floor_id), slot)
	else:
		equip_requested.emit(slot, item)


func _notification(what: int) -> void:
	if what not in [NOTIFICATION_DRAG_BEGIN, NOTIFICATION_DRAG_END] or not is_inside_tree():
		return
	var data: Variant = get_viewport().gui_get_drag_data() if what == NOTIFICATION_DRAG_BEGIN else null
	_from_floor = data is Dictionary and data.has("floor_item")
	_dragging = data.get("inventory_slot", data.get("floor_item", {})) if data is Dictionary else {}
	_refresh_armor()
	_restyle()
