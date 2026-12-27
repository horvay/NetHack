class_name CellInspector
extends PanelContainer
## A square's public description and what clicking will do right now.

const ACTION_HINT := "Right-click for actions"

var screen: GameScreen
var title: Label
var lines: VBoxContainer
var _cell := Vector2i(-1, -1)
var _at := Vector2.ZERO
var _route: Array[Vector2i] = []
var _push := false
var _heading: HBoxContainer
var _icon: TextureRect
var _intent: Label
var _hint: Label


func setup(game_screen: GameScreen) -> void:
	screen = game_screen
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", UiTheme.panel_style(Color("0d1922f7"), UiTheme.BRASS, 7, 1, 12))
	visible = false
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	add_child(column)
	var heading := HBoxContainer.new()
	_heading = heading
	heading.add_theme_constant_override("separation", 8)
	column.add_child(heading)
	_icon = _art(32)
	heading.add_child(_icon)
	title = UiTheme.caption("", UiTheme.GOLD, 20)
	title.add_theme_font_override("font", UiTheme.bold_font())
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	lines = VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	column.add_child(lines)
	_intent = UiTheme.caption("", UiTheme.TEAL, 17)
	_intent.add_theme_font_override("font", UiTheme.bold_font())
	column.add_child(_intent)
	_hint = UiTheme.caption("", UiTheme.INK_DIM, 15)
	column.add_child(_hint)
	minimum_size_changed.connect(_refit, CONNECT_DEFERRED)


func _art(pixels: int) -> TextureRect:
	var art := TextureRect.new()
	art.custom_minimum_size = Vector2(pixels, pixels)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return art


func _wrap(label: Label, width: int) -> void:
	var font := label.get_theme_font("font")
	var wide := font.get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x > width
	label.custom_minimum_size.x = width if wide else 0
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wide else TextServer.AUTOWRAP_OFF


func show_cell(cell: Vector2i, screen_position: Vector2) -> void:
	_at = screen_position
	if cell != _cell:
		var info := CellDescriber.describe(screen.state, cell, true)
		if info.is_empty():
			hide_card()
			return
		_cell = cell
		title.text = "Locked door" if screen.hud.action_bar.known_lock(cell) else info.title
		_wrap(title, 312)
		var resolver := TileResolver.shared()
		var known := screen.state.map.is_explored(cell)
		var data := screen.state.map.cell(cell) if known else {}
		var has_icon := str(data.get("actorId", "")) != "" or str(data.get("semanticKind", "")) in ["monster", "object", "item", "pet", "corpse", "statue"]
		var hero: bool = data.get("actorId", "") == "hero" and resolver.hero_form_asset(data) == ""
		_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if hero else CanvasItem.TEXTURE_FILTER_NEAREST
		var trap_name: String = info.get("trap_name", "")
		if not trap_name.is_empty():
			# The hazard takes the heading even when loot covers it.
			# Skip the icon if we lack art for this specific trap.
			_icon.texture = resolver.texture(resolver.asset_for_semantic_name(trap_name, "trap"))
		elif hero:
			# The old role tile can show a weapon that's no longer worn.
			var id := resolver.player_avatar_id(screen.state.character)
			_icon.texture = HeroPortrait.bust(id, resolver.portrait(id))
		else:
			_icon.texture = resolver.object_texture(resolver.asset_for_cell(data, screen.state.character), TerrainLayer.object_style(data)) if has_icon else null
		_icon.visible = _icon.texture != null
		for child in lines.get_children():
			lines.remove_child(child)
			child.queue_free()
		for line in info.lines:
			var detail := UiTheme.caption(line)
			lines.add_child(detail)
			_wrap(detail, 352)
		var pile := screen.state.map.pile(cell) if known else []
		if pile.size() > 1 or (cell == screen.state.map.hero and not pile.is_empty()):
			for item in pile.slice(0, 7):
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				var art := _art(24)
				art.texture = ItemText.icon(item, screen.state)
				row.add_child(art)
				var label := UiTheme.caption(str(item.get("displayName", "")), UiTheme.INK, 16)
				row.add_child(label)
				lines.add_child(row)
				_wrap(label, 320)
			if pile.size() > 7:
				lines.add_child(UiTheme.caption("…and %d more" % (pile.size() - 7)))
		lines.visible = lines.get_child_count() > 0
		_show_intent(cell)
		# Empty floor needs only the action. A full inspection card on
		# every step covers the very path the player is choosing.
		var simple: bool = known and _intent.visible and not _icon.visible and not lines.visible \
				and Terrain.classify(data).cmap in [19, 20, 22, 23]
		_heading.visible = not simple
		if simple and _hint.text == ACTION_HINT:
			_hint.visible = false
		reset_size()
	visible = true
	_place()


func _show_intent(cell: Vector2i) -> void:
	var delta := cell - screen.state.map.hero
	var kind := screen.input_router.input_kind()
	_route.clear()
	_push = false
	var router := screen.input_router
	var state := screen.state
	_intent.visible = kind in ["map_target", "direction"] or router.can_use_map_actions()
	_hint.visible = _intent.visible
	_hint.text = "Right-click to cancel" if kind != "command" else ACTION_HINT
	var label := ""
	var color := UiTheme.TEAL
	if kind == "direction":
		var step := InputRouter.aim_step(delta)
		var dir := "." if step == Vector2i.ZERO else state.direction_key(step)
		if not router.prepared_magic.is_empty() or state.offers_direction(str(state.request.get("query", "")), dir):
			label = "Aim " + router._direction_words(dir) if dir != "." else "Target yourself"
			var error := router.aim_error(cell)
			if error != "":
				label = "Out of line" if not InputRouter.in_line(delta) else "Shot blocked"
				_hint.text = error
				color = UiTheme.BAD
			elif not router.prepared_magic.is_empty():
				var verb := "Zap" if router.prepared_magic.has("wand") else "Cast " + str(router.prepared_magic.name)
				label = verb + " " + ("on yourself" if dir == "." else router._direction_words(dir))
			elif not InputRouter.in_line(delta):
				_hint.text = "Aim follows the marked line"
			match router.spent_magic():
				"cast": _hint.text = "Spell committed"
				"zap": _hint.text = "Charge used  ·  Right-click to stop"
		else:
			label = "Direction unavailable"
			color = UiTheme.WARN
	elif kind == "map_target":
		label = "Choose this square"
	elif delta != Vector2i.ZERO and router.running():
		var step := InputRouter.aim_step(delta)
		# Keep the inspector clear of the direction the player is choosing.
		for distance in range(1, 6):
			_route.append(state.map.hero + step * distance)
		label = ("Long run " if router.move_mode == "run" else "Run ") + router._direction_words(state.direction_key(step))
		_hint.text = "Stops at forks and bends" if router.move_mode == "rush" else "Can pass side paths"
		var rock := CellActions.run_obstacle(state, step)
		if not state.map.blind and rock == Wayfinding.NONE:
			var corridor := state.wayfinding.run_corridor(step)
			if corridor.size() >= 3:
				_route = corridor
				label += "  ·  %d tiles mapped" % corridor.size()
		if rock == state.map.hero + step:
			label = "Boulder options"
			_hint.text = "Choose before pushing"
		elif rock != Wayfinding.NONE:
			_hint.text = "Stop before the boulder"
		_hint.visible = true
		color = UiTheme.GOLD
	elif delta != Vector2i.ZERO and router.move_mode == "fight":
		if maxi(absi(delta.x), absi(delta.y)) == 1:
			label = CellActions.melee_label(state)
			color = UiTheme.BAD
		else:
			label = "Fight needs a neighboring square"
			color = UiTheme.WARN
	else:
		var intent := CellActions.click_intent(state, cell)
		label = str(intent.label)
		_push = intent.id in ["push", "boulder-options"]
		if intent.id in ["travel", "approach"] or (intent.id == "step" and intent.has("destination")):
			_route = state.wayfinding.path_to(intent.get("destination", cell))
			var steps := _route.size()
			if steps > 1:
				label += "  ·  %d steps" % steps
			elif steps == 0 and intent.id == "travel":
				# The engine can still try a longer route through unknown
				# terrain. Do not suggest that this is just a single step.
				label = "Travel" if label == "Walk here" else label
				label += "  ·  Route unknown"
				color = UiTheme.WARN
		if intent.id in ["trap-options", "look", "approach"] and state.wayfinding.traps.has(cell):
			color = UiTheme.WARN
			_hint.visible = false
		elif intent.id == "open" and screen.hud.action_bar.known_lock(cell):
			label = "Choose how to open"
			_hint.visible = false
		elif intent.id in ["step", "travel"] and CellActions.follow_passage(state, cell).get("can_run", false):
			_hint.text = "Right-click · Run options"
		elif intent.get("pickup_after", false):
			_hint.text = "Pick up separately"
		elif intent.id == "target":
			if intent.clear:
				label += " " + str(CellActions.ARROWS[delta.sign()])
			_hint.text = intent.obstacle if not intent.clear else "Fire or approach" if delta.abs().length_squared() > 2 else "Fire or strike"
		elif intent.get("enemy", false):
			color = UiTheme.BAD
		elif intent.id == "attack":
			color = UiTheme.BAD
		elif intent.id == "feel":
			label += " " + router.direction_name(delta)
		elif intent.id in ["approach", "search"]:
			_hint.visible = intent.id == "search"
			_hint.text = "Checks all 8 neighbors"
			var terrain: int = Terrain.classify(state.map.cell(cell)).kind
			if state.wayfinding.searched.has(cell) and terrain in [Terrain.Kind.STONE, Terrain.Kind.WALL]:
				_hint.visible = true
				var turns := int(state.wayfinding.searched[cell])
				var hidden := "a passage" if terrain == Terrain.Kind.STONE else "a door"
				_hint.text = "Searched %d %s · Could hide %s" % [turns, "turn" if turns == 1 else "turns", hidden]
				if intent.id == "search":
					label = "Search again"
			if intent.id == "search":
				label += "  ·  1 turn"
		elif intent.id == "here":
			_hint.visible = false
			if GamepadRouter.active:
				label = screen.hud.action_bar.map_primary().get("label", label)
	if GamepadRouter.active and screen.world.is_overview() and kind == "command":
		if Motion.key_hints():
			label = "A  " + label
		if "Right-click" in _hint.text:
			_hint.visible = false
	_intent.text = label
	_wrap(_intent, 350)
	_wrap(_hint, 350)
	_intent.add_theme_color_override("font_color", color)


## The first wrapped name can be measured before its label gets any
## width. Shrink to the actual lines once the containers finish layout.
func _refit() -> void:
	if visible and is_inside_tree() and size != get_combined_minimum_size():
		reset_size()
		_place()


func _place() -> void:
	var hud := screen.hud
	var half := 16.0 * screen.world.camera.zoom.x
	var hero := screen.world.screen_of_cell(screen.state.map.hero)
	var target := screen.world.screen_of_cell(_cell)
	var gap := half + 12.0
	var hero_rect := Rect2(hero, Vector2.ZERO).grow(half)
	# Keep the immediate surroundings visible when browsing from the hero.
	if _cell == screen.state.map.hero or ((_cell - screen.state.map.hero).abs().length_squared() in [1, 2]
			and Terrain.classify(screen.state.map.cell(_cell)).kind == Terrain.Kind.WALL):
		hero_rect = hero_rect.grow(2 * half)
	if _push:
		# Leave the square beyond the rock visible, even if it is dark.
		hero_rect = hero_rect.merge(Rect2(2 * target - hero, Vector2.ZERO).grow(half))
	var panels: Array[Rect2] = []
	var action := screen.feedback.action_rect()
	if action.has_area():
		panels.append(action.grow(8))
	for panel: Control in [hud.hero_card, hud.minimap, hud.exploration_tip, hud.pile_peek, hud.action_bar._rail, screen.dialogs.banner, screen.danger.panel]:
		if is_instance_valid(panel) and panel.visible:
			panels.append(panel.get_global_rect().grow(8))
	if hud.level_banner.visible and hud.level_banner.modulate.a > 0.0:
		panels.append(hud.level_banner.get_global_rect().grow(8))
	# Prefer empty ground to hiding another creature or a way out.
	var features: Array[Vector2] = []
	for actor in screen.world.actors.actors.values():
		var pos: Vector2i = actor.cell
		if pos != _cell and pos != screen.state.map.hero and actor.node.visible:
			features.append(screen.world.screen_of_cell(pos))
	var ways := screen.state.wayfinding
	for group in [ways.stairs, ways.traps, ways.doors, ways.passages]:
		for pos: Vector2i in group:
			if pos != _cell:
				features.append(screen.world.screen_of_cell(pos))
	# A pile snapshot can be absent for an unidentified object.
	# Leave its visible glyph in view too.
	var loot: Array[Vector2] = []
	for pos: Vector2i in ways.visible_items:
		if pos != _cell:
			loot.append(screen.world.screen_of_cell(pos))
	# Anchor to the square so tiny pointer movements don't make a label
	# change sides. At the edge of the map, leave the path back to the
	# hero clear too. The last two choices clear all eight search cells.
	var right := Vector2(target.x + gap, target.y - minf(45.0, size.y * 0.45))
	var left := Vector2(target.x - gap - size.x, right.y)
	var above := Vector2(target.x - size.x * 0.5, target.y - gap - size.y)
	var below := Vector2(above.x, target.y + gap)
	var candidates := [right if target.x >= hero.x else left,
		above if target.y < hero.y else below, below if target.y < hero.y else above,
		left if target.x >= hero.x else right,
		Vector2(hero_rect.end.x + 12, right.y), Vector2(hero_rect.position.x - 12 - size.x, right.y)]
	if screen.world.is_overview():
		# A small room often fits wholly beside the inspector. Prefer
		# that empty margin to covering stairs or a nearby trap.
		var bounds := screen.world.explored_bounds()
		var lo := screen.world.screen_of_cell(bounds.position).x - gap
		var hi := screen.world.screen_of_cell(bounds.end - Vector2i.ONE).x + gap
		if hi - target.x <= 8 * half:
			candidates.append(Vector2(hi, right.y))
		if target.x - lo <= 8 * half:
			candidates.append(Vector2(lo - size.x, right.y))
	var limit := (get_viewport_rect().size - size - Vector2(10, 126)).max(Vector2(10, 10))
	var best := 2147483647
	for candidate: Vector2 in candidates:
		var card := Rect2(candidate.clamp(Vector2(10, 10), limit), size)
		var penalty := 0
		if card.intersects(Rect2(target, Vector2.ZERO).grow(half)) or card.has_point(_at):
			penalty += 100000
		if card.intersects(hero_rect):
			penalty += 10000
		for panel in panels:
			if card.intersects(panel):
				penalty += 2000
		var margin := card.grow(half)
		for center in features:
			if margin.has_point(center):
				penalty += 50
		for center in loot:
			if margin.has_point(center):
				penalty += 5
		for step in _route:
			if margin.has_point(screen.world.screen_of_cell(step)):
				penalty += 1
		if penalty < best:
			position = card.position
			best = penalty
			if best == 0:
				break


func refresh() -> void:
	if not visible or not MapModel.in_bounds(_cell):
		return
	var cell := _cell
	_cell = Vector2i(-1, -1)
	show_cell(cell, _at)


func hide_card() -> void:
	visible = false
	_cell = Vector2i(-1, -1)
