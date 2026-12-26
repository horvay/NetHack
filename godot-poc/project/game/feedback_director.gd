class_name FeedbackDirector
extends Node
## Game feel. Watches the game state and answers with motion, light and
## sound-like punctuation: damage/heal numbers over the hero, a red pulse at
## the screen edge when hurt, camera shake scaled to the blow, attack lunges
## and hit flashes read from combat messages, and level-up flourishes.

var screen: GameScreen
var _last_hp := -1
var _hp_change := 0
var _hp_label: Node2D
var _last_xp := -1
var _last_gold := -1
var _vignette: ColorRect
var _last_command_dir := Vector2i.ZERO
var _rock := Wayfinding.NONE
var _beyond := Wayfinding.NONE
var _push_label: Node2D
var _travel_goal := Wayfinding.NONE
var _travel_serial := -1


const HIT_WORDS := ["hit", "hits", "bite", "bites", "kick", "kicks", "claw", "claws", "sting", "stings", "butt", "butts", "touch", "touches", "smite", "smites", "slash", "slashes", "stab", "stabs", "bash", "bashes", "strike", "strikes"]


func attach(game_screen: GameScreen) -> void:
	screen = game_screen
	name = "FeedbackDirector"
	screen.add_child(self)
	screen.state.status_changed.connect(_on_status)
	screen.state.request_changed.connect(func(request: Dictionary) -> void:
		if request.get("kind") == "command":
			# Regeneration can arrive just before the hero's new position.
			if _hp_change > 0 and is_instance_valid(_hp_label) and not _hp_label.is_queued_for_deletion():
				var cell: Vector2i = _hp_label.get_meta("number_at")
				if cell != screen.state.map.hero and screen.state.map.hero.x >= 0:
					_hp_label.queue_free()
					_hp_label = screen.world.floaters.float_text(screen.state.map.hero, "+%d HP" % _hp_change, UiTheme.GOOD, 15)
			_hp_change = 0
			_finish_push()
			_finish_travel()
			_finish_gold()
		elif request.get("kind") != "busy":
			_travel_goal = Wayfinding.NONE)
	screen.state.message_added.connect(_on_message)
	screen.state.hero_moved.connect(func(from: Vector2i, to: Vector2i) -> void:
		clear_callout()
		if from.x >= 0:
			_last_command_dir = (to - from).clampi(-1, 1))
	_build_vignette()
	screen.state.getpos_result.connect(func(lines: Array, cell: Vector2i) -> void: _show_callout(cell, str(lines[-1])))


## Classic Travel can stop at the edge of known terrain. Leave a
## specific interruption (combat, a pet, etc.) to NetHack's own line.
func note_travel(destination: Vector2i) -> void:
	_travel_goal = destination
	_travel_serial = screen.state.messages.serial


## The purse can update before the hero actually moves. Compare balances
## at command prompts, when the game has placed the hero on the new tile.
func _finish_gold() -> void:
	var gold := screen.state.status.number(StatusModel.Field.GOLD, -1)
	var hero := screen.state.map.hero
	if _last_gold >= 0 and gold > _last_gold and hero.x >= 0:
		screen.world.floaters.float_text(hero, "+%d" % (gold - _last_gold), UiTheme.GOLD, 13, TileResolver.shared().texture("gold-piece"))
	_last_gold = gold


func _finish_travel() -> void:
	var destination := _travel_goal
	_travel_goal = Wayfinding.NONE
	var state := screen.state
	if destination == Wayfinding.NONE or state.map.hero == destination or state.messages.serial != _travel_serial:
		return
	var line := "Travel stopped short"
	if not state.map.is_explored(destination):
		line += " · Destination still unexplored"
	screen.hud.feed.flash_notice(line)


## Repeated pushes can be silent. Track just the boulder the player
## stepped toward, and only acknowledge a visible change on the board.
func note_step(delta: Vector2i) -> void:
	var map := screen.state.map
	var target := map.hero + delta
	if not map.blind and map.is_visible(target) and CellActions.is_boulder(map.cell(target)):
		_rock = target
		_beyond = target + delta


func _finish_push() -> void:
	if _rock == Wayfinding.NONE:
		return
	var map := screen.state.map
	var moved := map.hero == _rock and not map.blind and map.is_visible(_beyond) \
			and CellActions.is_boulder(map.cell(_beyond)) \
			and not map.pile(_rock).any(CellActions.is_boulder)
	_rock = Wayfinding.NONE
	if is_instance_valid(_push_label):
		_push_label.hide()
		_push_label.queue_free()
	if moved:
		_push_label = screen.world.floaters.float_text(_beyond, "Pushed", UiTheme.GOLD, 12)


func _build_vignette() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_vignette = ColorRect.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = load("res://game/world/vignette.gdshader")
	_vignette.material = material
	layer.add_child(_vignette)


func _on_status() -> void:
	var status := screen.state.status
	var hp := status.hp()
	var xp := status.number(StatusModel.Field.XP)
	var hero := screen.state.map.hero
	var shapeshift := Time.get_ticks_msec() - _shapeshift_at < 1500
	# Startup and restore can publish several provisional status lines
	# before play begins. Those are not damage or healing.
	if screen.state.prompted and _last_hp >= 0 and hp != _last_hp and hero.x >= 0 and not shapeshift:
		var delta := hp - _last_hp
		# Several blows or healing ticks can arrive together. Count each
		# once and keep only one number for that burst at the hero.
		if is_instance_valid(_hp_label) and not _hp_label.is_queued_for_deletion():
			_hp_label.hide()
			_hp_label.queue_free()
		else:
			_hp_change = 0
		_hp_change += delta
		if _hp_change != 0:
			var color := UiTheme.HP.lightened(0.2) if _hp_change < 0 else UiTheme.GOOD
			_hp_label = screen.world.floaters.float_text(hero, "%+d HP" % _hp_change, color, 15)
		if delta < 0:
			screen.world.actors.flash(hero)
			var severity := clampf(float(-delta) / maxf(1.0, status.hp_max()), 0.0, 1.0)
			screen.world.shake(0.35 + severity * 2.0)
			_pulse_vignette(0.35 + severity * 0.65)
	if screen.state.prompted and _last_xp >= 0 and xp > _last_xp and hero.x >= 0:
		screen.world.floaters.float_text(hero, "Level up!", UiTheme.GOLD, 20)
	_last_hp = hp
	_last_xp = xp
	var fraction := float(hp) / maxf(1.0, status.hp_max())
	(_vignette.material as ShaderMaterial).set_shader_parameter("danger", clampf((0.35 - fraction) / 0.35, 0.0, 1.0))


func _pulse_vignette(strength: float) -> void:
	if not Motion.enabled():
		return
	var material := _vignette.material as ShaderMaterial
	material.set_shader_parameter("hit", strength)
	var tween := create_tween()
	tween.tween_method(func(v: float) -> void: material.set_shader_parameter("hit", v), strength, 0.0, 0.5)


var _shapeshift_at := -100000


func _on_message(entry: Dictionary) -> void:
	var text := str(entry.text).to_lower()
	var hero := screen.state.map.hero
	if hero.x < 0 or entry.get("history", false):
		return
	if text.begins_with("you stop.") and text.ends_with(" is in the way!"):
		_show_callout(hero, str(entry.text).trim_prefix("You stop.").strip_edges())
	if text.begins_with("you turn into") or text.contains("return to human form") or text.contains("you return to") and text.contains("form"):
		_shapeshift_at = Time.get_ticks_msec()
	if text.begins_with("you hit") or text.begins_with("you smite") or text.begins_with("you kill") or text.begins_with("you destroy"):
		var target := _target_named(hero, text)
		if target.x >= 0:
			screen.world.actors.lunge("hero", target)
			screen.world.actors.flash(target, Color(1.0, 0.9, 0.6))
			screen.world.floaters.strike(target, true, text.begins_with("you kill") or text.begins_with("you destroy"))
			screen.world.shake(0.25)
	elif text.begins_with("you miss"):
		var target := _target_named(hero, text)
		if target.x >= 0:
			screen.world.actors.lunge("hero", target)
			screen.world.floaters.strike(target, false)
	elif text.begins_with("the ") and (" misses" in text or " miss" in text):
		var attacker := _monster_named(hero, text, false)
		if attacker.x >= 0:
			screen.world.actors.lunge(_actor_id_at(attacker), hero)
	elif text.begins_with("the ") or text.begins_with("it "):
		for word in HIT_WORDS:
			if (" %s!" % word) in text or (" %s you" % word) in text:
				var attacker := _monster_named(hero, text, false)
				if attacker.x >= 0:
					screen.world.actors.lunge(_actor_id_at(attacker), hero)
				break


## The creature the hero attacked: the one named in the message, preferring
## the direction of the last move/F command; never the pet unless named.
func _target_named(hero: Vector2i, text: String) -> Vector2i:
	var preferred := hero + screen.state.last_direction
	if screen.state.last_direction != Vector2i.ZERO and _actor_id_at(preferred) != "" and _name_matches(preferred, text):
		return preferred
	return _monster_named(hero, text, true)


## An adjacent creature whose public name appears in the message.
func _monster_named(hero: Vector2i, text: String, allow_pet: bool) -> Vector2i:
	for delta in GameState.DIRECTION_ORDER:
		var cell: Vector2i = hero + delta
		if _actor_id_at(cell) == "":
			continue
		var tame := int(screen.state.map.cell(cell).get("glyphFlags", 0)) & 0x10
		if (not tame or allow_pet) and _name_matches(cell, text):
			return cell
	# A projectile may have hit something far away. Never put a combat
	# result on an unrelated neighbor just because it's next to us.
	return Vector2i(-1, -1)


func _name_matches(cell: Vector2i, text: String) -> bool:
	var name := CellDescriber.public_name(screen.state.map.cell(cell)).to_lower()
	return name != "" and text.contains(name)


func _actor_id_at(cell: Vector2i) -> String:
	var c := screen.state.map.cell(cell)
	var id := str(c.get("actorId", ""))
	return id if id != "hero" else ""


## A card over a map cell with what NetHack said about it (farlook). It
## follows the cell as the camera moves and leaves when the hero acts.
func clear_callout() -> void:
	if is_instance_valid(_callout):
		_callout.queue_free()
		_callout = null


func _show_callout(cell: Vector2i, raw: String) -> void:
	clear_callout()
	var text := DialogHost.look_caption(raw)
	var tries := int(screen.state.wayfinding.searched.get(cell, 0))
	if tries > 0 and not screen.state.map.blind and Terrain.classify(screen.state.map.cell(cell)).kind == Terrain.Kind.WALL:
		text += "  ·  Searched " + ("1 turn" if tries == 1 else "%d turns" % tries)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiTheme.panel_style(Color(0.05, 0.05, 0.07, 0.95), Color(UiTheme.GOLD, 0.6), 8, 1, 14))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = text.substr(0, 1).to_upper() + text.substr(1)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", UiTheme.INK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(label)
	screen.hud.root.add_child(card)
	# Only wrap long descriptions. The natural, single-line width
	# keeps a short caption snug without covering adjacent squares.
	if label.get_combined_minimum_size().x > 420.0:
		label.custom_minimum_size.x = 420
		label.size.x = 420
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.reset_size()
	card.set_meta("cell", cell)
	_callout = card
	_callout_age = 0.0
	_place_callout()


var _callout: PanelContainer
var _callout_age := 0.0


func _place_callout() -> void:
	var cell: Vector2i = _callout.get_meta("cell")
	var at := screen.world.screen_of_cell(cell)
	var view := get_viewport().get_visible_rect().size
	var offset := 16.0 * screen.world.camera.zoom.y + 12.0
	var hero := screen.world.screen_of_cell(screen.state.map.hero)
	var x := clampf(at.x - _callout.size.x / 2.0, 10, view.x - _callout.size.x - 10)
	var y := at.y - _callout.size.y - offset
	var hero_box := Rect2(hero, Vector2.ZERO).grow(offset)
	if y < 10 or Rect2(Vector2(x, y), _callout.size).intersects(hero_box):
		y = at.y + offset
	if y + _callout.size.y > view.y - 120 or Rect2(Vector2(x, y), _callout.size).intersects(hero_box):
		x = at.x + offset if at.x + offset + _callout.size.x <= view.x - 10 else at.x - offset - _callout.size.x
		y = at.y - _callout.size.y / 2
	# On a searched wall, place the answer beyond the masonry so
	# it leaves the neighboring tally marks visible.
	if screen.state.wayfinding.searched.has(cell):
		var side := (at - hero).sign()
		var outside := at - _callout.size * 0.5 + side * (_callout.size * 0.5 + Vector2.ONE * offset)
		var area := Rect2(outside, _callout.size)
		if Rect2(10, 10, view.x - 20, view.y - 130).encloses(area) \
				and not area.intersects(screen.hud.hero_card.get_global_rect()) \
				and not area.intersects(screen.hud.minimap.get_global_rect()):
			x = outside.x
			y = outside.y
	_callout.position = Vector2(clampf(x, 10, view.x - _callout.size.x - 10), clampf(y, 10, view.y - _callout.size.y - 10))
	_callout.visible = not screen.dialogs.owns_input() and not screen.hud.inspector.visible


func _process(delta: float) -> void:
	if not is_instance_valid(_callout):
		return
	_callout_age += delta
	_place_callout()
	if _callout_age > 6.0:
		clear_callout()
