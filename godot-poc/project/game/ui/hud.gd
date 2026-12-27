class_name Hud
extends CanvasLayer
## Always-on game interface: the hero card (portrait, HP/Pw, key stats,
## conditions), the message feed, the hover inspector and the action bar.

signal armor_feedback_changed

var screen: GameScreen
var state: GameState
var root: Control
var portrait: TextureRect
## The asset the portrait shows (a monster's while polymorphed).
var portrait_asset := ""
var portrait_invisible := false
var name_label: Label
var title_label: Label
var hand_label: Label
var hand_icon: TextureRect
var other_icon: TextureRect
var hp_bar: StatBar
var pw_bar: StatBar
var stats_row: HFlowContainer
var conditions_row: HFlowContainer
var feed: MessageFeed
var inspector: CellInspector
var action_bar: ActionBar
var level_banner: Label
var exploration_tip: ExplorationTip
var minimap: MiniMap
var pile_peek: PilePeek
var fade: ColorRect
var _stat_labels: Dictionary = {}
var hero_card: PanelContainer
## The full status line (attributes, score, experience), shown while the
## pointer is over the hero card or always (Settings).
var details: VBoxContainer
var _detail_labels: Dictionary = {}
var _compact := false
var _waiting := false
var _wait_flash: Tween
var armor_summary := ""
var armor_color := UiTheme.INK_DIM
var _last_armor := ""
var _current_armor := ""
var _armor_notice := UiTheme.caption("", UiTheme.GOOD, 16)
var _armor_time := 0.0


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	state = screen.state
	layer = 10
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UiTheme.theme()
	add_child(root)
	var quick_aim := QuickAim.new()
	quick_aim.setup(screen)
	root.add_child(quick_aim)
	_build_hero_card()
	_armor_notice.hide()
	_armor_notice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_armor_notice.add_theme_stylebox_override("normal", UiTheme.panel_style(UiTheme.PANEL, UiTheme.LINE, 7, 1, 6))
	root.add_child(_armor_notice)
	var feed_backing := TextureRect.new()
	var gradient := GradientTexture2D.new()
	gradient.gradient = Gradient.new()
	gradient.gradient.set_color(0, Color(0.01, 0.01, 0.02, 0.0))
	gradient.gradient.set_color(1, Color(0.01, 0.01, 0.02, 0.78))
	gradient.fill_from = Vector2(0, 0)
	gradient.fill_to = Vector2(0, 1)
	feed_backing.texture = gradient
	feed_backing.stretch_mode = TextureRect.STRETCH_SCALE
	feed_backing.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	feed_backing.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	feed_backing.offset_top = -360
	feed_backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(feed_backing)
	feed = MessageFeed.new()
	feed.setup(state)
	feed.history_requested.connect(func() -> void: screen.input_router.open_ui("history"))
	feed.covered = func() -> bool: return screen.dialogs != null and screen.dialogs.owns_input()
	root.add_child(feed)
	inspector = CellInspector.new()
	inspector.setup(screen)
	root.add_child(inspector)
	state.map_changed.connect(inspector.refresh.call_deferred)
	action_bar = ActionBar.new()
	action_bar.setup(screen)
	state.request_changed.connect(_on_wait_reply)
	root.add_child(action_bar)
	action_bar._rail.minimum_size_changed.connect(_fit_feed)
	root.resized.connect(_fit_feed)
	_fit_feed.call_deferred()
	pile_peek = PilePeek.new()
	pile_peek.setup(screen)
	root.add_child(pile_peek)
	screen.world.view_changed.connect(func() -> void:
		# Reserve the compact overview for its route controls. On a
		# wide map keep the history readable and scrollable in place.
		feed.visible = not screen.world.away_from_hero() or (screen.world.is_overview() and root.size.x >= 1440)
		if screen.world.away_from_hero():
			pile_peek._hide())
	state.message_added.connect(func(_entry: Dictionary) -> void: feed.visible = true)
	minimap = MiniMap.new()
	minimap.setup(screen)
	root.add_child(minimap)
	minimap.size_changed.connect(pile_peek.fit, CONNECT_DEFERRED)
	minimap.size_changed.connect(_frame_map, CONNECT_DEFERRED)
	hero_card.resized.connect(_frame_map, CONNECT_DEFERRED)
	root.resized.connect(_frame_map, CONNECT_DEFERRED)
	_frame_map.call_deferred()
	for region in [hero_card, action_bar._dock, action_bar.here, action_bar.guide, minimap, feed, pile_peek]:
		region.mouse_entered.connect(screen.input_router.clear_hover)
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)
	root.move_child(fade, 0)
	_build_level_banner()
	exploration_tip = ExplorationTip.new()
	exploration_tip.setup(screen)
	root.add_child(exploration_tip)
	state.status_changed.connect(_refresh_status)
	state.inventory_changed.connect(_refresh_hand)
	state.inventory_changed.connect(_refresh_conditions)
	_refresh_hand()
	state.map_changed.connect(_refresh_portrait)
	state.skill_ready_changed.connect(func(_ready: bool) -> void: _refresh_conditions())
	state.hero_moved.connect(func(_f: Vector2i, _t: Vector2i) -> void: _refresh_status())
	state.command_refused.connect(func(reason: String) -> void: feed.flash_notice(ItemText.sentence(reason)))
	state.level_changed.connect(_on_level_changed)
	state.level_changed.connect(func(_d: int) -> void: _refresh_status())


## Context choices grow leftward, especially when both search actions
## have controller shortcuts. Wrap the feed before the first button.
func _fit_feed() -> void:
	var limit := root.size.x - action_bar._rail.get_combined_minimum_size().x - 36.0
	feed.offset_right = minf(-18.0, limit - root.size.x * feed.anchor_right)


func _build_hero_card() -> void:
	var card := PanelContainer.new()
	hero_card = card
	card.position = Vector2(18, 16)
	UiTheme.frame(card, 12, 20)
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.gui_input.connect(_hero_input)
	root.add_child(card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	card.add_child(content)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 13)
	content.add_child(row)

	var frame := PanelContainer.new()
	var frame_style := UiTheme.inset_style(2)
	frame_style.border_color = Color(UiTheme.GOLD, 0.65)
	frame.add_theme_stylebox_override("panel", frame_style)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(frame)
	var sun := GradientTexture2D.new()
	sun.gradient = Gradient.new()
	sun.gradient.set_color(0, Color("825e33"))
	sun.gradient.set_color(1, Color("0a151c"))
	sun.fill = GradientTexture2D.FILL_RADIAL
	sun.fill_from = Vector2(0.5, 0.45)
	sun.fill_to = Vector2(1.0, 1.0)
	var backing := TextureRect.new()
	backing.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backing.texture = sun
	frame.add_child(backing)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(108, 120)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.add_child(portrait)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	row.add_child(column)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 10)
	column.add_child(heading)
	name_label = Label.new()
	name_label.theme_type_variation = "HeaderLabel"
	name_label.add_theme_font_size_override("font_size", 23)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	heading.add_child(name_label)
	heading.add_child(UiTheme.caption("Gear  ›", UiTheme.TEAL, 16))
	var hand := HBoxContainer.new()
	hand.add_theme_constant_override("separation", 6)
	column.add_child(hand)
	hand_icon = TextureRect.new()
	hand_icon.custom_minimum_size = Vector2(22, 22)
	hand_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hand_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hand.add_child(hand_icon)
	other_icon = hand_icon.duplicate() as TextureRect
	other_icon.hide()
	hand.add_child(other_icon)
	hand_label = UiTheme.caption("", UiTheme.INK, 16)
	hand_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_label.clip_text = true
	hand_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hand.add_child(hand_label)
	hp_bar = StatBar.new(UiTheme.HP, "HP")
	column.add_child(hp_bar)
	pw_bar = StatBar.new(UiTheme.ENERGY, "Pw")
	pw_bar.custom_minimum_size = hp_bar.custom_minimum_size
	column.add_child(pw_bar)
	stats_row = _stat_line()
	column.add_child(stats_row)
	for key in ["Lv", "AC", "$", "T"]:
		var chip := Label.new()
		chip.add_theme_color_override("font_color", UiTheme.INK_DIM)
		chip.tooltip_text = {"Lv": "Experience level", "AC": "Armor class (lower is better)", "$": "Gold", "T": "Turns"}[key]
		chip.mouse_filter = Control.MOUSE_FILTER_PASS
		stats_row.add_child(chip)
		_stat_labels[key] = chip
	conditions_row = HFlowContainer.new()
	conditions_row.add_theme_constant_override("h_separation", 6)
	conditions_row.add_theme_constant_override("v_separation", 4)
	conditions_row.custom_minimum_size = Vector2(320, 0)
	content.add_child(conditions_row)
	_build_details(content)
	root.resized.connect(_fit_card)
	_fit_card()


func _frame_map() -> void:
	# Reading the expanded stats must leave the board where it was.
	if _card_hovered:
		return
	screen.world.left_panel = hero_card.get_global_rect()
	screen.world.right_panel = minimap.get_global_rect()


func _fit_card() -> void:
	_compact = root.size.y < 800 or root.size.x < 1370
	hero_card.position = Vector2(12, 10) if _compact else Vector2(18, 16)
	UiTheme.frame(hero_card, 9 if _compact else 12, 18)
	portrait.custom_minimum_size = Vector2(74, 87) if _compact else Vector2(108, 120)
	name_label.add_theme_font_size_override("font_size", 20 if _compact else 23)
	var column := hp_bar.get_parent() as VBoxContainer
	column.add_theme_constant_override("separation", 2 if _compact else 4)
	stats_row.add_theme_constant_override("h_separation", 7 if _compact else 12)
	for chip: Label in _stat_labels.values():
		chip.add_theme_font_size_override("font_size", 15 if _compact else 16)
	# Space for gold and a three-digit turn without shifting the map edge.
	hp_bar.custom_minimum_size = Vector2(225, 22) if _compact else Vector2(242, 24)
	pw_bar.custom_minimum_size = hp_bar.custom_minimum_size
	conditions_row.custom_minimum_size.x = 280 if _compact else 320
	_refresh_hand()
	_refresh_details_visibility()
	hero_card.reset_size()


func _hero_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if screen.input_router.can_use_map_actions() and not screen.dialogs.owns_input():
			screen.input_router.open_ui("equipment")
		hero_card.accept_event()


const ATTRIBUTES := [["St", StatusModel.Field.STR, "Strength"], ["Dx", StatusModel.Field.DX, "Dexterity"],
	["Co", StatusModel.Field.CO, "Constitution"], ["In", StatusModel.Field.IN, "Intelligence"],
	["Wi", StatusModel.Field.WI, "Wisdom"], ["Ch", StatusModel.Field.CH, "Charisma"]]


## A large gold total, long turn count, score or terrain name must never
## push the portrait out over a prompt. Keep each fact on a single line.
func _stat_line() -> HFlowContainer:
	var line := HFlowContainer.new()
	line.add_theme_constant_override("h_separation", 12)
	line.add_theme_constant_override("v_separation", 2)
	return line


func _build_details(column: VBoxContainer) -> void:
	details = VBoxContainer.new()
	details.add_theme_constant_override("separation", 4)
	details.visible = false
	column.add_child(details)
	title_label = UiTheme.caption("", UiTheme.GOLD, 17)
	title_label.clip_text = true
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	details.add_child(title_label)
	# Covers the card's children too (Godot 4.2+ hover semantics), as long
	# as none of them stops the mouse first.
	for child in hero_card.find_children("*", "Control", true, false):
		if (child as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_PASS
		(child as Control).mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hero_card.mouse_entered.connect(_on_card_hover.bind(true))
	hero_card.mouse_exited.connect(_on_card_hover.bind(false))
	if App.instance:
		App.instance.settings.changed.connect(_refresh_details_visibility)
	_refresh_details_visibility.call_deferred()
	var rule := ColorRect.new()
	rule.color = Color(UiTheme.GOLD, 0.25)
	rule.custom_minimum_size = Vector2(0, 1)
	details.add_child(rule)
	var attributes := _stat_line()
	details.add_child(attributes)
	for spec in ATTRIBUTES:
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 16)
		label.tooltip_text = spec[2]
		label.mouse_filter = Control.MOUSE_FILTER_PASS
		attributes.add_child(label)
		_detail_labels[spec[1]] = label
	var progress := _stat_line()
	details.add_child(progress)
	for spec in [[StatusModel.Field.EXP, "Experience points"], [StatusModel.Field.SCORE, "Score"], [StatusModel.Field.TERRAIN, "What the hero stands on"]]:
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 16)
		label.add_theme_color_override("font_color", UiTheme.INK_DIM)
		label.tooltip_text = spec[1]
		label.mouse_filter = Control.MOUSE_FILTER_PASS
		progress.add_child(label)
		_detail_labels[spec[0]] = label


var _card_hovered := false


# A single swap may remove several layers and put them back. Compare the
# completed outfits once NetHack is ready for the player's next command.
func _update_armor(delta: float) -> void:
	if _current_armor != _last_armor and screen.input_router.can_use_map_actions():
		var better := int(_current_armor) < int(_last_armor)
		armor_color = UiTheme.GOOD if better else UiTheme.WARN
		armor_summary = "Armor %s → %s\n%s" % [_last_armor, _current_armor, "Improved" if better else "Weaker"]
		_last_armor = _current_armor
		_armor_notice.text = armor_summary.replace("\n", "  ·  ")
		_armor_notice.add_theme_color_override("font_color", armor_color)
		_armor_notice.reset_size()
		_armor_time = 2.8
		armor_feedback_changed.emit()
	if armor_summary == "":
		return
	_armor_notice.visible = not screen.dialogs.owns_input()
	if _armor_notice.visible:
		_armor_notice.position = hero_card.position + Vector2(0, hero_card.size.y + 5)
	if _armor_notice.visible or screen.dialogs.active is InventoryScreen:
		_armor_time -= delta
	if _armor_time <= 0.0 or _current_armor != _last_armor:
		_armor_notice.hide()
		armor_summary = ""
		armor_feedback_changed.emit()


func _process(delta: float) -> void:
	_update_armor(delta)
	# The level banner never peeks out from behind a dialog.
	level_banner.visible = not exploration_tip.visible and root.size.x > 1180 and not root.get_viewport().gui_is_dragging() \
		and not screen.dialogs.owns_input() and not screen.dialogs.banner.visible and not screen.danger.panel.visible


func _on_card_hover(hovered: bool) -> void:
	_card_hovered = hovered
	_refresh_details_visibility()


func _refresh_details_visibility() -> void:
	var show := _card_hovered or (App.instance != null and App.instance.settings.detailed_status)
	if details.visible != show:
		details.visible = show
		hero_card.reset_size()


func _build_level_banner() -> void:
	level_banner = Label.new()
	level_banner.theme_type_variation = "HeaderLabel"
	level_banner.add_theme_font_size_override("font_size", 26)
	level_banner.add_theme_constant_override("outline_size", 6)
	level_banner.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	level_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	level_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	level_banner.add_theme_stylebox_override("normal", UiTheme.panel_style(UiTheme.PANEL, Color(UiTheme.GOLD, 0.45), 6, 1, 12))
	level_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	level_banner.offset_top = 24.0
	level_banner.modulate.a = 0.0
	level_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(level_banner)
	minimap.size_changed.connect(_place_level_banner)
	root.resized.connect(_place_level_banner)
	_place_level_banner.call_deferred()


func _place_level_banner() -> void:
	place_banner(level_banner, 540.0)


## All prompts share the gap between the actual corner panels. The largest
## minimap and expanded attributes leave an asymmetric gap on small screens.
func banner_space() -> float:
	return maxf(minimap.get_global_rect().position.x - hero_card.get_global_rect().end.x - 28.0, 210.0)


func place_banner(control: Control, preferred_width: float) -> void:
	var left := hero_card.get_global_rect().end.x + 14.0
	var right := minimap.get_global_rect().position.x - 14.0
	var width := minf(preferred_width, banner_space())
	var center := clampf(root.size.x * 0.5, left + width / 2.0, maxf(left + width / 2.0, right - width / 2.0))
	control.offset_left = roundf(center - (root.size.x + width) / 2.0)
	control.offset_right = control.offset_left + floorf(width)
	control.offset_bottom = control.offset_top + 1.0


## The hero's portrait, or the monster's tile while polymorphed; faded
## while the hero is invisible.
func _refresh_portrait() -> void:
	var resolver := TileResolver.shared()
	var hero_cell := state.map.cell(state.map.hero) if state.map.hero.x >= 0 else {}
	portrait_invisible = hero_cell.get("heroInvisible", false) == true
	portrait.modulate.a = ActorLayer.INVISIBLE_HERO_ALPHA if portrait_invisible else 1.0
	portrait.tooltip_text = "Invisible" if portrait_invisible else ""
	var asset := resolver.hero_form_asset(hero_cell)
	if asset == "":
		asset = resolver.player_avatar_id(state.character)
	if asset == portrait_asset:
		return
	portrait_asset = asset
	var picture := resolver.portrait(asset)
	# The live weapon has its own icon. Keep the one in the role
	# painting outside the crop where possible.
	if picture and asset.ends_with("-avatar") and resolver.assets.get(asset, {}).get("portrait", false):
		portrait.texture = HeroPortrait.bust(asset, picture)
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	else:
		portrait.texture = picture
		portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _refresh_hand() -> void:
	var item := ItemText.equipped(state, 0x100)
	hand_icon.texture = ItemText.icon(item, state) if not item.is_empty() else null
	hand_icon.visible = hand_icon.texture != null
	var alternate := ItemText.equipped(state, 0x400)
	other_icon.visible = ItemText.in_off_hand(alternate)
	if other_icon.visible:
		other_icon.texture = ItemText.icon(alternate, state)
		hand_label.text = "Two weapons"
		hand_label.tooltip_text = ItemText.display_name(item) + "\n" + ItemText.display_name(alternate)
		return
	var caption := ItemText.card_name(item)
	if not item.is_empty():
		var full := "In hand  ·  " + caption
		var font := hand_label.get_theme_font("font")
		var width := font.get_string_size(full, HORIZONTAL_ALIGNMENT_LEFT, -1, hand_label.get_theme_font_size("font_size")).x
		hand_label.text = full if width <= hp_bar.custom_minimum_size.x - 28 else caption
		hand_label.tooltip_text = "In hand  ·  " + ItemText.display_name(item)
	else:
		var shield := ItemText.equipped(state, 0x8)
		hand_icon.texture = ItemText.icon(shield, state) if not shield.is_empty() else null
		hand_icon.visible = hand_icon.texture != null
		hand_label.text = "Unarmed" if shield.is_empty() else "Shield only"
		hand_label.tooltip_text = "" if shield.is_empty() else ItemText.display_name(shield)


func _refresh_status() -> void:
	var status := state.status
	var character := state.character
	_refresh_portrait()
	name_label.text = str(character.get("name", ""))
	name_label.tooltip_text = name_label.text + "   ·   Click for equipment"
	var title := status.title()
	var dash := title.find(" the ")
	title_label.text = ItemText.sentence(title.substr(dash + 1) if dash >= 0 else title) + "  ·  " + _alignment_word(status.text(StatusModel.Field.ALIGN))
	hp_bar.set_values(status.hp(), status.hp_max())
	pw_bar.set_values(status.energy(), status.energy_max())
	# While polymorphed NetHack reports hit dice instead of a level.
	var hit_dice := status.number(StatusModel.Field.HD) if status.polymorphed else 0
	_stat_labels["Lv"].text = ("HD %d" % hit_dice) if hit_dice > 0 else "Lv " + status.text(StatusModel.Field.XP)
	_stat_labels["Lv"].tooltip_text = "Hit dice (polymorphed)" if hit_dice > 0 else "Experience level"
	var armor := status.text(StatusModel.Field.AC).strip_edges()
	_stat_labels["AC"].text = "Armor " + armor
	if armor.is_valid_int():
		_current_armor = armor
		if not state.prompted or _last_armor == "":
			_last_armor = armor
	_stat_labels["$"].text = "Gold " + status.text(StatusModel.Field.GOLD)
	_stat_labels["T"].text = ("Turn " + status.text(StatusModel.Field.TIME)) if status.text(StatusModel.Field.TIME) != "" else ""
	for spec in ATTRIBUTES:
		var value := status.text(spec[1])
		var label: Label = _detail_labels[spec[1]]
		label.text = "%s %s" % [spec[0], value] if value != "" else ""
		label.add_theme_color_override("font_color", UiTheme.nh_color(int(status.colors.get(spec[1], UiTheme.NO_COLOR)), UiTheme.INK))
	var exp := status.text(StatusModel.Field.EXP)
	_detail_labels[StatusModel.Field.EXP].text = ("%s experience points" % exp) if exp != "" else ""
	var score := status.text(StatusModel.Field.SCORE)
	_detail_labels[StatusModel.Field.SCORE].text = ("Score %s" % score) if score != "" else ""
	var terrain := status.text(StatusModel.Field.TERRAIN).strip_edges()
	if terrain == "":
		terrain = CellDescriber.ground_under_hero(state)
	_detail_labels[StatusModel.Field.TERRAIN].text = ("On " + terrain.to_lower()) if terrain != "" else ""
	for pair in [["Lv", StatusModel.Field.XP], ["AC", StatusModel.Field.AC], ["$", StatusModel.Field.GOLD], ["T", StatusModel.Field.TIME]]:
		# NetHack's status highlights (hilite_status), when the player set any.
		var color := UiTheme.nh_color(int(status.colors.get(pair[1], UiTheme.NO_COLOR)), UiTheme.INK_DIM)
		if color != UiTheme.INK_DIM:
			_stat_labels[pair[0]].add_theme_color_override("font_color", color)
	for key in ["Lv", "AC", "$"]:
		var label: Label = _stat_labels[key]
		if label.has_meta("last") and label.get_meta("last") != label.text:
			_pulse(label)
		label.set_meta("last", label.text)
	_refresh_conditions()


## A quiet turn may leave the entire room unchanged. Acknowledge only a
## real Wait, once NetHack has returned control to the player.
func note_wait() -> void:
	_waiting = true


func _on_wait_reply(request: Dictionary) -> void:
	if not _waiting or request.kind == "busy":
		return
	_waiting = false
	if request.kind != "command":
		return
	if _wait_flash and _wait_flash.is_valid():
		_wait_flash.kill()
	var turn: Label = _stat_labels.T
	var wait: Button = action_bar._buttons.wait
	turn.self_modulate = Color(1.6, 1.34, 0.68)
	wait.self_modulate = Color(1.55, 1.35, 0.8)
	_wait_flash = create_tween().set_parallel()
	_wait_flash.tween_property(turn, "self_modulate", Color.WHITE, 0.52).set_delay(0.18)
	_wait_flash.tween_property(wait, "self_modulate", Color.WHITE, 0.28).set_delay(0.12)


## A stat that just changed flashes gold for a moment.
func _pulse(label: Label) -> void:
	label.add_theme_color_override("font_color", UiTheme.GOLD.lightened(0.3))
	label.pivot_offset = label.size / 2.0
	var tween := label.create_tween()
	# Reduced motion keeps the gold highlight, without the bounce.
	if Motion.enabled():
		tween.tween_property(label, "scale", Vector2(1.25, 1.25), 0.1)
		tween.tween_property(label, "scale", Vector2.ONE, 0.25)
	tween.tween_callback(func() -> void: label.add_theme_color_override("font_color", UiTheme.INK_DIM)).set_delay(0.8)


func _alignment_word(value: String) -> String:
	return value.strip_edges()


var _conditions_key := ""


## The hero's statuses as badges under the stats: an icon, the name, the
## tier's colour (yellow mild, orange serious, red deadly), a pulse for
## serious and deadly ones, and the meaning on hover. Neutral states
## (Levitating, Riding…) are small and grey.
func _refresh_conditions() -> void:
	var effects := StatusEffects.current(state.status)
	var key := ",".join(effects.map(func(e: Dictionary) -> String: return str(e.id))) + (",skill" if state.skill_ready else "")
	if state.status.hunger() in ["Hungry", "Weak", "Fainting"] and _has_food():
		key += ",food"
	if key == _conditions_key:
		return
	_conditions_key = key
	for child in conditions_row.get_children():
		conditions_row.remove_child(child)
		child.queue_free()
	if state.skill_ready:
		# Good news, kept until used: click to open the skills screen.
		var skill := Button.new()
		skill.name = "Status_skill"
		skill.text = "Skill ready"
		skill.focus_mode = Control.FOCUS_NONE
		skill.tooltip_text = "You can advance a skill: open the skills screen (#enhance)."
		skill.add_theme_font_override("font", UiTheme.bold_font())
		skill.add_theme_font_size_override("font_size", 16)
		skill.add_theme_color_override("font_color", UiTheme.GOLD)
		skill.add_theme_stylebox_override("normal", UiTheme.button_style(Color(UiTheme.GOLD, 0.18), Color(UiTheme.GOLD, 0.9), 8))
		skill.pressed.connect(func() -> void:
			if screen.input_router.can_use_map_actions():
				screen.input_router.send_command("#enhance\n"))
		conditions_row.add_child(skill)
	for effect in effects:
		conditions_row.add_child(_status_badge(effect))


func _has_food() -> bool:
	return state.inventory.any(func(item: Dictionary) -> bool: return item.get("publicClass") == "food")


func _status_badge(effect: Dictionary) -> Control:
	var color := StatusEffects.color(effect)
	var neutral: bool = effect.tier == "neutral"
	var badge := PanelContainer.new()
	badge.name = "Status_%s" % str(effect.id)
	badge.tooltip_text = "%s: %s" % [effect.label, effect.meaning] if str(effect.meaning) != "" else str(effect.label)
	badge.mouse_filter = Control.MOUSE_FILTER_PASS
	var style := UiTheme.panel_style(Color(color, 0.08 if neutral else 0.22), Color(color, 0.35 if neutral else 0.9), 8, 1 if neutral else 2, 0)
	style.content_margin_left = 6
	style.content_margin_right = 10
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	badge.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(row)
	if not neutral:
		var icon := StatusMark.new()
		icon.setup(effect, 26)
		row.add_child(icon)
	var label := Label.new()
	label.text = str(effect.label)
	label.add_theme_font_override("font", UiTheme.bold_font() if not neutral else UiTheme.body_font())
	label.add_theme_font_size_override("font_size", 13 if neutral else 17)
	label.add_theme_color_override("font_color", color.lightened(0.25) if not neutral else UiTheme.INK_DIM)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	var food: bool = effect.id in ["Hungry", "Weak", "Fainting"] and _has_food()
	var load_badge: bool = effect.id == state.status.encumbrance()
	if food or load_badge:
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		badge.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		row.add_child(UiTheme.caption("·  Food ›" if food else "·  Drop…", UiTheme.INK, 16))
		badge.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				badge.accept_event()
				if screen.input_router.can_use_map_actions() and not screen.dialogs.owns_input():
					if food:
						screen.input_router.open_ui("food")
					else:
						screen.dialogs.open_ground(DialogHost.GroundMode.LIGHTEN_LOAD))
	if effect.tier in ["serious", "deadly"] and Motion.enabled():
		# A slow heartbeat on the badge (faster when deadly).
		var beat := 0.55 if effect.tier == "deadly" else 0.9
		var tween := badge.create_tween().set_loops()
		tween.tween_property(badge, "modulate", Color(1.25, 1.25, 1.25), beat).set_trans(Tween.TRANS_SINE)
		tween.tween_property(badge, "modulate", Color.WHITE, beat).set_trans(Tween.TRANS_SINE)
	return badge


func _on_level_changed(_depth: int) -> void:
	# A beat of darkness between levels.
	fade.color.a = 1.0
	if Motion.enabled():
		fade.create_tween().tween_property(fade, "color:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE)
	else:
		fade.color.a = 0.0
	level_banner.text = state.level_name(true)
	var tween := level_banner.create_tween()
	if not Motion.enabled():
		# Reduced motion: shown, held, gone; no fades.
		level_banner.modulate.a = 1.0
		tween.tween_interval(2.2)
		tween.tween_property(level_banner, "modulate:a", 0.0, 0.0)
		return
	level_banner.modulate.a = 0.0
	tween.tween_property(level_banner, "modulate:a", 1.0, 0.35)
	tween.tween_interval(1.4)
	tween.tween_property(level_banner, "modulate:a", 0.0, 0.8)
