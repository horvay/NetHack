class_name ExplorationTip
extends PanelContainer
## A one-time, non-modal picture hint for two rules that are hard to infer
## from the tiles. Never answers a prompt, grabs focus or spends a turn.

const PAUSE_SECONDS := 2.75
const ARRIVAL_SECONDS := 2.0 * PAUSE_SECONDS
const CONTENT := {
	"secrets": ["Hidden doors", "Search beside a wall. It can take a few tries."],
	"doorways": ["Through a doorway", "Step straight in and out."],
}

var screen: GameScreen
var photos := FieldPhotos.new()
var dismiss := Button.new()
var _title := UiTheme.caption("", UiTheme.GOLD, 19)
var _hint := UiTheme.caption("", UiTheme.INK, 17)
var _active := ""
var _blocked_at := Wayfinding.NONE
var _remaining := 0
var _pause := 0.0
var _attempt := Wayfinding.NONE
var _attempt_turn := -1


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_entered.connect(screen.input_router.clear_hover)
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	offset_top = 14
	add_theme_stylebox_override("panel", UiTheme.panel_style(Color("0a161efc"), UiTheme.BRASS, 8, 1, 10))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	row.add_child(photos)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	copy.add_theme_constant_override("separation", 2)
	row.add_child(copy)
	_title.add_theme_font_override("font", UiTheme.bold_font())
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.add_child(_title)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	copy.add_child(_hint)
	dismiss.focus_mode = Control.FOCUS_NONE
	dismiss.text = "✕"
	dismiss.tooltip_text = "Dismiss. Pictures stay in the Field guide."
	dismiss.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	dismiss.add_theme_font_size_override("font_size", 24)
	dismiss.add_theme_stylebox_override("normal", UiTheme.inset_style(2))
	var hover := UiTheme.button_style(UiTheme.PANEL_RAISED, UiTheme.GOLD)
	hover.set_content_margin_all(2)
	dismiss.add_theme_stylebox_override("hover", hover)
	dismiss.custom_minimum_size = Vector2(30, 32)
	dismiss.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dismiss.pressed.connect(_clear)
	row.add_child(dismiss)
	screen.hud.root.resized.connect(_place)
	screen.hud.minimap.size_changed.connect(_place)
	screen.state.request_changed.connect(_after_step)
	screen.state.hero_moved.connect(_on_move)
	screen.state.level_changed.connect(func(_depth: int) -> void: _clear())


func _place() -> void:
	if _active.is_empty():
		return
	var width := minf(534, screen.hud.banner_space())
	photos.show_pair(_active, 104 if width >= 480 else (80 if width >= 404 else 64))
	screen.hud.place_banner(self, width)


func _on_move(_from: Vector2i, _to: Vector2i) -> void:
	_pause = 0.0
	_blocked_at = Wayfinding.NONE
	if _active == "secrets" and screen.state.wayfinding.searched.is_empty():
		# Trips to pick up or inspect loot can come before the first
		# attempt. The close button and an actual way out still retire it.
		return
	if _active != "":
		_remaining -= 1
		if _remaining <= 0:
			_clear()


## NetHack normally declines a diagonal doorway move silently. Watch the
## result of an actual move into or out of a known doorway, never the
## contents of unexplored squares or a private engine flag.
func note_step(step: Vector2i) -> void:
	var map := screen.state.map
	if absi(step.x) != 1 or absi(step.y) != 1 or map.blind:
		return
	var dest := map.hero + step
	if not map.is_explored(dest) or map.cell(dest).get("actorId", "") != "":
		return
	var to: int = Terrain.classify(map.cell(dest)).kind
	if not to in Wayfinding.GROUND:
		return
	if to == Terrain.Kind.DOOR_OPEN or Terrain.classify(map.cell(map.hero)).kind == Terrain.Kind.DOOR_OPEN:
		_attempt = map.hero
		_attempt_turn = screen.state.status.turn()


func _after_step(request: Dictionary) -> void:
	_pause = 0.0
	if _attempt == Wayfinding.NONE or request.get("kind") == "busy":
		return
	if request.get("kind") == "command" and _attempt == screen.state.map.hero and _attempt_turn == screen.state.status.turn():
		_blocked_at = _attempt
	_attempt = Wayfinding.NONE


func _clear() -> void:
	_pause = 0.0
	_attempt = Wayfinding.NONE
	_blocked_at = Wayfinding.NONE
	_active = ""
	visible = false


func _show_once(id: String, settings: Settings) -> void:
	_active = id
	_remaining = 1 if id == "doorways" else 8
	_title.text = CONTENT[id][0]
	_hint.text = CONTENT[id][1]
	if id == "secrets" and screen.state.wayfinding.at_passage_end():
		_hint.text = "Search dead ends and room walls. Try more than once."
	_place()
	visible = true
	settings.remember_tip(id)


func _process(delta: float) -> void:
	var settings := App.instance.settings
	var state := screen.state
	if state.ending or state.ended:
		_clear()
		return
	if not settings.exploration_tips and (_active != "" or _blocked_at != Wayfinding.NONE):
		_clear()
	if _active == "secrets" and not state.wayfinding.stalled:
		_clear()
	# Seeing or disabling the pictures must never disable the actions.
	var doorway := settings.exploration_tips and _blocked_at != Wayfinding.NONE \
			and _blocked_at == state.map.hero and not settings.seen_tips.has("doorways")
	var secret := settings.exploration_tips and not settings.seen_tips.has("secrets")
	var paused := state.wayfinding.can_hint_after_pause()
	if _active == "" and not doorway and not paused and not (secret and state.wayfinding.stalled):
		_pause = 0.0
		return
	# Combat, the engine's questions and important notices take priority.
	if not get_window().has_focus() or not screen.input_router.can_use_map_actions() or screen.dialogs.owns_input() \
			or screen.dialogs.banner.visible or screen.danger.panel.visible \
			or screen.status_announcer.has_notice() or screen.world.away_from_hero() \
			or get_viewport().gui_is_dragging() or state.map.blind or state.wayfinding.search_blocked \
			or state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["hallu", "conf", "stun"] or c.deadly):
		_pause = 0.0
		visible = false
		return
	if _active != "":
		if _active == "secrets":
			var attempts := state.wayfinding.least_searched_at(state.map.hero)
			if state.wayfinding.at_passage_end() and attempts >= 10:
				_hint.text = "Try a room wall next. You can always come back."
			elif attempts >= Wayfinding.SUGGEST_ALTERNATIVE_AFTER and not state.wayfinding.at_passage_end():
				_hint.text = "Marks count tries. Revisit after a full pass."
		visible = true
		return
	if doorway:
		_show_once("doorways", settings)
		return
	if paused:
		_pause += delta
		# Leave extra time to get oriented when the floor itself starts sealed.
		var seconds := PAUSE_SECONDS if state.wayfinding.walked_on_floor else ARRIVAL_SECONDS
		if _pause < seconds:
			return
		state.wayfinding.offer_search()
		screen.hud.action_bar._refresh_context()
		screen.world.hover_marker.queue_redraw()
	if secret and state.wayfinding.stalled:
		_show_once("secrets", settings)
