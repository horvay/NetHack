class_name StatusAnnouncer
extends CanvasLayer
## Says out loud when a negative status starts: a card appears near the
## upper middle of the screen (big icon, the name in the tier's colour, what
## it means), holds a few seconds and fades; a short sound plays (the deadly
## alert has its own alarm). Several at once queue up, worst first. When one
## ends, a brief green "No longer Blind". Never takes input.
##
## A state NetHack drops and restores within a few seconds (its status
## updates arrive field by field) is not announced again.

const HOLD := {"deadly": 4.5, "serious": 3.6, "mild": 3.0}
const REANNOUNCE_AFTER_MS := 8000

var screen: GameScreen
var _active := {}  # id -> effect, the negative statuses now
var _last_seen := {}  # id -> msec it was last active
var _queue: Array = []
var _announced := {}
var _notice_width := 0.0
var _notice: Control
var _notice_tween: Tween


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	name = "StatusAnnouncer"
	# Let the player read and use open panels. DangerAlert still sits
	# above them and each condition stays on the hero card.
	layer = 19
	screen.state.status_changed.connect(_on_status)
	screen.state.skill_ready_changed.connect(_on_skill_ready)
	screen.hud.root.resized.connect(_place_skill, CONNECT_DEFERRED)
	screen.hud.hero_card.resized.connect(_place_notice)
	screen.hud.minimap.size_changed.connect(_place_notice)
	screen.danger.panel.resized.connect(_place_notice)
	screen.danger.panel.visibility_changed.connect(_place_notice)


## "You feel more confident in your weapon skills.": a gold card that stays
## until the player opens the skills screen or says Later.
var _skill_card: Control


func _on_skill_ready(ready: bool) -> void:
	if not ready:
		if is_instance_valid(_skill_card):
			_skill_card.queue_free()
		return
	if is_instance_valid(_skill_card):
		return
	var card := PanelContainer.new()
	card.name = "SkillReady"
	card.set_anchors_preset(Control.PRESET_CENTER_TOP)
	card.theme = UiTheme.theme()
	card.add_theme_stylebox_override("panel", UiTheme.panel_style(Color("1d1708", 0.96), Color(UiTheme.GOLD, 0.95), 14, 3, 30))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	card.add_child(row)
	var icon := TextureRect.new()
	icon.custom_minimum_size = Vector2(56, 56)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var kind := screen.state.skill_ready_kind
	var art := "spellbook-class-icon" if kind.contains("spell") else "weapon-class-icon"
	if TileResolver.shared().has_asset(art):
		icon.texture = TileResolver.shared().texture(art)
	row.add_child(icon)
	var words := VBoxContainer.new()
	row.add_child(words)
	var title := Label.new()
	title.text = "SKILL READY"
	title.add_theme_font_override("font", UiTheme.heading_font())
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", UiTheme.GOLD)
	words.add_child(title)
	var meaning := Label.new()
	meaning.text = "You feel more confident in your %s skills: you can advance one." % (kind if kind != "" else "weapon")
	meaning.add_theme_font_size_override("font_size", 18)
	meaning.add_theme_color_override("font_color", UiTheme.INK)
	words.add_child(meaning)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	words.add_child(buttons)
	var open := Button.new()
	open.text = GamepadRouter.hint("Open skills  #enhance", "Open skills")
	open.focus_mode = Control.FOCUS_NONE
	open.add_theme_stylebox_override("normal", UiTheme.button_style(Color("4a3a12"), Color(UiTheme.GOLD, 0.95), 8))
	open.pressed.connect(func() -> void:
		if screen.input_router.can_use_map_actions() and not screen.dialogs.owns_input():
			card.queue_free()
			screen.input_router.send_command("#enhance\n"))
	buttons.add_child(open)
	var later := Button.new()
	later.text = "Later"
	later.focus_mode = Control.FOCUS_NONE
	later.pressed.connect(card.queue_free)
	buttons.add_child(later)
	add_child(card)
	_skill_card = card
	card.reset_size()
	_place_skill()
	var audio := screen.get_node_or_null("AudioDirector")
	if audio:
		audio.play("pickup", -4.0)
	if Motion.enabled():
		card.modulate.a = 0.0
		card.create_tween().tween_property(card, "modulate:a", 1.0, 0.25)


func _place_skill() -> void:
	if not is_instance_valid(_skill_card):
		return
	var view := get_viewport().get_visible_rect().size
	_skill_card.position = Vector2((view.x - _skill_card.size.x) / 2.0, minf(view.y * 0.62, view.y - 175 - _skill_card.size.y))


func _on_status() -> void:
	var now := Time.get_ticks_msec()
	var current := {}
	for effect in StatusEffects.current(screen.state.status):
		if StatusEffects.is_negative(effect):
			current[effect.id] = effect
	var began: Array = []
	for id in current:
		if not _active.has(id) and now - int(_last_seen.get(id, -100000)) > REANNOUNCE_AFTER_MS:
			began.append(current[id])
	var ended: Array = []
	for id in _active:
		if not current.has(id):
			ended.append(_active[id])
	for id in current:
		_last_seen[id] = now
	_active = current
	if is_instance_valid(_notice) and not _current(_notice.get_meta("status_id"), _notice.get_meta("ended")):
		_notice_tween.kill()
		_notice.queue_free()
		_notice = null
	_queue = _queue.filter(func(item: Dictionary) -> bool: return _current(item.effect.id, item.ended))
	began.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return StatusEffects.TIER_ORDER[a.tier] < StatusEffects.TIER_ORDER[b.tier])
	for effect in began:
		if screen.danger.announces(effect.id):
			_announced[effect.id] = true
		else:
			_queue.append({"effect": effect, "ended": false})
	for effect in ended:
		# Some conditions begin and end in one batch, before the player
		# can see them. Only report recovery from a notice we presented.
		if _announced.erase(effect.id) and _current(effect.id, true):
			_queue.append({"effect": effect, "ended": true})


## A turn can advance several times in the life of one notice.
func _current(id: String, ended: bool) -> bool:
	if not ended:
		return _active.has(id)
	if _active.has(id):
		return false
	var hunger := ["Satiated", "Hungry", "Weak", "Fainting", "Fainted"]
	var load := ["Burdened", "Stressed", "Strained", "Overtaxed", "Overloaded"]
	for family in [hunger, load]:
		if family.has(id):
			return not _active.keys().any(func(key: Variant) -> bool: return family.has(key))
	return true


func has_notice() -> bool:
	return not _queue.is_empty() or is_instance_valid(_notice) or is_instance_valid(_skill_card)


func _process(_delta: float) -> void:
	if not visible or (_queue.is_empty() and not is_instance_valid(_notice) and not is_instance_valid(_skill_card)):
		return
	var covered := screen.dialogs.owns_input() or screen.dialogs.banner.visible or get_viewport().gui_is_dragging()
	if is_instance_valid(_skill_card):
		_skill_card.visible = not covered
	if is_instance_valid(_notice):
		_notice.visible = not covered
	elif not _queue.is_empty() and not covered:
		var banner := screen.hud.level_banner
		if not banner.visible or banner.modulate.a <= 0.05:
			_show_next()


func _show_next() -> void:
	var item: Dictionary = _queue.pop_front()
	var effect: Dictionary = item.effect
	var ended: bool = item.ended
	var card := _card(effect, ended)
	_notice = card
	add_child(card)
	if not ended:
		_announced[effect.id] = true
	_place_notice()
	if not ended and effect.tier != "deadly":
		var audio := screen.get_node_or_null("AudioDirector")
		if audio:
			audio.play("warn", -6.0 if effect.tier == "mild" else -2.0)
	var hold: float = 1.6 if ended else float(HOLD.get(effect.tier, 3.0))
	var tween := card.create_tween()
	_notice_tween = tween
	if Motion.enabled():
		card.modulate.a = 0.0
		tween.tween_property(card, "modulate:a", 1.0, 0.20)
		tween.tween_interval(hold)
		tween.tween_property(card, "modulate:a", 0.0, 0.35)
	else:
		tween.tween_interval(hold)
	tween.tween_callback(func() -> void:
		card.queue_free()
		_notice = null)


func _place_notice() -> void:
	if not is_instance_valid(_notice):
		return
	var warning := screen.danger.panel
	_notice.offset_top = warning.get_global_rect().end.y + 16.0 if warning.visible else 32.0
	screen.hud.place_banner(_notice, _notice_width)


func _card(effect: Dictionary, ended: bool) -> Control:
	var color: Color = Color("6fdc8c") if ended else StatusEffects.color(effect)
	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER_TOP)
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.name = "Announce_%s" % str(effect.id)
	card.set_meta("status_id", effect.id)
	card.set_meta("ended", ended)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.theme = UiTheme.theme()
	card.add_theme_stylebox_override("panel", UiTheme.panel_style(Color("15121a", 0.94), Color(color, 0.95), 14, 3, 30))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row)
	if not ended:
		var icon := StatusMark.new()
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon.setup(effect, 56)
		row.add_child(icon)
	var words := VBoxContainer.new()
	words.add_theme_constant_override("separation", 2)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(words)
	var title := Label.new()
	title.text = ("No longer %s" % str(effect.label).to_lower()) if ended else str(effect.label).to_upper()
	title.add_theme_font_override("font", UiTheme.heading_font())
	title.add_theme_font_size_override("font_size", 22 if ended else 32)
	title.add_theme_color_override("font_color", color.lightened(0.15))
	words.add_child(title)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if ended else HORIZONTAL_ALIGNMENT_LEFT
	if not ended and str(effect.meaning) != "":
		var meaning := Label.new()
		meaning.text = str(effect.meaning)
		meaning.add_theme_font_size_override("font_size", 19)
		meaning.add_theme_color_override("font_color", UiTheme.INK)
		words.add_child(meaning)
	# A detached container has no useful combined minimum yet. Measure
	# the unwrapped lines before fitting them between the HUD corners.
	var text_width := 0.0
	for label: Label in words.get_children():
		var font := label.get_theme_font("font")
		text_width = maxf(text_width, font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_width = text_width + 34.0 + (0.0 if ended else 72.0)
	card.minimum_size_changed.connect(_place_notice, CONNECT_DEFERRED)
	return card
