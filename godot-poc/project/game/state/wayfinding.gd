class_name Wayfinding
extends RefCounted
## A sketch of the *player's* map. The same walls look the same here whether
## they hide anything or not. This never asks NetHack to probe an unseen tile.

signal pet_out_of_sight(text: String, actor: String)

const CARDINAL := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const STEPS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT,
	Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]
const GROUND := [Terrain.Kind.FLOOR, Terrain.Kind.FEATURE, Terrain.Kind.CORRIDOR,
	Terrain.Kind.DOORWAY, Terrain.Kind.DOOR_OPEN, Terrain.Kind.ICE]
const NONE := Vector2i(-1, -1)
const STALLED_STEPS := 5
## A cue to vary the search, never a claim that a wall is solid.
const SUGGEST_ALTERNATIVE_AFTER := 3
## Stationary creatures with only contact responses (monsters.h). A
## distant mold cannot pursue the hero. Never route through one.
const PASSIVE := ["brown mold", "yellow mold", "green mold", "red mold", "blue jelly", "spotted jelly"]

var stairs := {}          # cell -> cmap, including stairs under a creature
var traps := {}           # revealed floor hazards, including those under loot
var openings := {}        # possible extensions of known paths
var passages := {}        # known thresholds and corridor ends -> direction
var passage_edges := {}   # omit stone trim on both tiles of a wide opening
var doors: Array[Vector2i] = []
var pets: Array[Vector2i] = []
var visible_items: Array[Vector2i] = []
var last_seen := {}       # cell -> last confirmed pet sighting, for display only
var _pet_sightings := {}
var _drawn_actors := {}
var _recent_pets := {}
var _recent_level := NONE
var _recent_depth := 0
var searched := {}        # wall or blank square -> turns spent searching beside it
var threatened := false
var search_blocked := false
var _moving_threat := false
var stalled := false
var _walls := {}
var _end_rock := {}
var _searched_from := NONE
var passage_pet := NONE
var _ground := {}
var _blocked := {}
var _from := {}
var _here := NONE
var _observed := {}
var _stale_steps := 0
var _out_of_routes := false
var walked_on_floor := false
var _trip_left := 0
var _level := Vector2i(-1, -1)


## The bridge may split one journey across several rendered frames.
## Bound wandering by decisions from the player, independent of timing.
func begin_action() -> void:
	_trip_left = 3


func update(map: MapModel, caught := false) -> void:
	var level := Vector2i(map.dnum, map.dlevel)
	if level != _level:
		_level = level
		_pet_sightings.clear()
		walked_on_floor = false
		_observed.clear()
		searched.clear()
		_here = NONE
	var last_size := _ground.size()
	_ground.clear()
	_walls.clear()
	_end_rock.clear()
	passage_pet = NONE
	_blocked.clear()
	_drawn_actors.clear()
	_from.clear()
	stairs.clear()
	traps.clear()
	doors.clear()
	openings.clear()
	passages.clear()
	passage_edges.clear()
	last_seen.clear()
	pets.clear()
	visible_items.clear()
	threatened = false
	search_blocked = false
	_moving_threat = false
	stalled = false
	_out_of_routes = false
	for i in map.cells.size():
		if map.cells[i] == null:
			continue
		var pos := Vector2i(i % MapModel.WIDTH, i / MapModel.WIDTH)
		if not map.is_explored(pos):
			continue
		var cell: Dictionary = map.cells[i]
		var info := Terrain.classify(cell)
		if info.cmap in Terrain.STAIRS:
			stairs[pos] = info.cmap
		if Terrain.is_hazard(info.cmap):
			traps[pos] = info.cmap
		if info.kind == Terrain.Kind.DOOR_CLOSED:
			doors.append(pos)
		if cell.get("semanticKind") in MapModel.FLOOR_ITEMS and map.is_visible(pos) and not map.blind:
			visible_items.append(pos)
		if info.kind == Terrain.Kind.WALL:
			_walls[pos] = true
		elif info.kind != Terrain.Kind.STONE:
			searched.erase(pos)
		if info.kind in GROUND:
			_ground[pos] = info.kind
		var actor := str(cell.get("actorId", ""))
		if actor != "" and actor != "hero":
			_drawn_actors[actor] = true
			_blocked[pos] = true
			if map.is_visible(pos) and not map.blind:
				if CellActions.is_pet(cell):
					pets.append(pos)
				elif not CellActions.is_friendly(cell):
					threatened = true
					var creature := str(cell.get("semanticName", "")) if cell.get("semanticKnown") == true else ""
					if creature not in PASSIVE:
						_moving_threat = true
					# A lichen can approach and stick to the hero. Allow
					# the picture across a room, never a ten-turn shortcut.
					var delta := (pos - map.hero).abs()
					var distance := maxi(delta.x, delta.y)
					if distance <= 1 or (creature not in PASSIVE and (creature != "lichen" or distance <= 2)):
						search_blocked = true
		if (info.cmap >= 49 and info.cmap <= 73) or "trap.known" in cell.get("actionAffordances", []) \
				or CellActions.is_boulder(cell) or cell.get("semanticKind") == "invisible":
			_blocked[pos] = true

	var previous := _here
	_here = map.hero
	if previous != _here or map.blind or threatened:
		_searched_from = NONE
	if not _ground.has(_here) or map.blind:
		_stale_steps = 0
		return
	# Bare rock beside a dark corridor can be seen but left blank in
	# memory. Don't keep pointing back there after the hero has visited.
	for step in CARDINAL:
		_observed[_here + step] = true
	var has_wall := false
	var reachable := _flood(false)
	for at: Vector2i in reachable:
		for step: Vector2i in CARDINAL:
			var next := at + step
			if next.x <= 0 or not MapModel.in_bounds(next) or _ground.has(next):
				continue
			if map.is_explored(next):
				if _walls.has(next):
					has_wall = true
			elif map.is_visible(next):
				_observed[next] = true
			elif not _observed.has(next):
				# Only mark the last *known* square, never a hidden destination.
				openings[at] = true
		# Point along a corridor *to* its last known tile. Its continuation
		# may turn a corner. Never choose a direction beyond the endpoint.
		if not openings.has(at) or _blocked.has(at) or not _ground[at] in [Terrain.Kind.DOOR_OPEN, Terrain.Kind.DOORWAY, Terrain.Kind.CORRIDOR]:
			continue
		var direction := Vector2i.ZERO
		for step in CARDINAL:
			if _ground.has(at - step):
				if direction != Vector2i.ZERO:
					direction = Vector2i.ZERO
					break
				direction = step
		if direction != Vector2i.ZERO:
			passages[at] = direction
			passage_edges[at] = direction
	_mark_wide_passages(map)
	# A fully enclosed two-by-two room can be a vault, where searching
	# the walls is no help. Use only its visible footprint, even after
	# the coins have been picked up.
	var tiny := reachable.size() == 4 and current_room().size == Vector2i(2, 2)
	_out_of_routes = not caught and not search_blocked and has_wall and not tiny \
			and doors.is_empty() and openings.is_empty() and not has_descent() \
			and map.dnum == 0 and map.level.is_empty()
	if not caught and not threatened and _ground.get(_here) == Terrain.Kind.CORRIDOR:
		_check_passage_end(map)
	if previous != NONE and previous != _here:
		walked_on_floor = true
	if previous == NONE or _ground.size() > last_size or not _out_of_routes:
		_stale_steps = 0
	elif previous != _here:
		var delta := (_here - previous).abs()
		# A long travel click is still just one decision. Waiting, reading
		# menus, fighting or leaving the game idle doesn't build up a hint.
		var moved := mini(_trip_left, maxi(delta.x, delta.y))
		_stale_steps += moved
		_trip_left -= moved
	stalled = _stale_steps >= STALLED_STEPS


## Two parallel corridors can meet the edge of sight together. Each
## then has two neighbors, like a corner. Look for a shared straight
## approach and mark just one lane, preferably the hero's.
func _mark_wide_passages(map: MapModel) -> void:
	for at: Vector2i in openings:
		if passage_edges.has(at) or _ground[at] != Terrain.Kind.CORRIDOR:
			continue
		for step: Vector2i in CARDINAL:
			var side := Vector2i(-step.y, step.x)
			var other := at + side
			if not openings.has(other) or passage_edges.has(other) or _ground.has(at - side) or _ground.has(other + side):
				continue
			if not _lane_ends(map, at, step) or not _lane_ends(map, other, step):
				continue
			passage_edges[at] = step
			passage_edges[other] = step
			if not _blocked.has(at) and (_blocked.has(other) or at.distance_squared_to(_here) < other.distance_squared_to(_here)):
				passages[at] = step
			elif not _blocked.has(other):
				passages[other] = step
			break


func _lane_ends(map: MapModel, at: Vector2i, step: Vector2i) -> bool:
	var next := at + step
	return _ground.get(at) == Terrain.Kind.CORRIDOR \
			and _ground.get(at - step) == Terrain.Kind.CORRIDOR \
			and _ground.get(at - 2 * step) == Terrain.Kind.CORRIDOR \
			and next.x > 0 and MapModel.in_bounds(next) \
			and not map.is_explored(next) and not _observed.has(next)


## At a blind end, a pet can seal the only path back. Keep the
## search controls available, without routing through the pet.
func _check_passage_end(map: MapModel) -> void:
	var exit := NONE
	for step: Vector2i in CARDINAL:
		var pos := _here + step
		if _ground.has(pos):
			if exit != NONE:
				return
			exit = pos
	if exit == NONE or not bend_path(_here).is_empty():
		return
	for step: Vector2i in STEPS:
		var pos := _here + step
		if pos.x > 0 and MapModel.in_bounds(pos) and (not map.is_explored(pos) or Terrain.classify(map.cell(pos)).kind == Terrain.Kind.STONE):
			_end_rock[pos] = true
	if pets.has(exit) and not _end_rock.is_empty():
		passage_pet = exit


func at_passage_end() -> bool:
	return not _end_rock.is_empty()


## A visible route elsewhere suppresses automatic advice. A player
## searching a dead end can still choose a counted search there.
func can_suggest_search() -> bool:
	return stalled or (_searched_from == _here and at_passage_end() and not threatened)


func can_search_many() -> bool:
	return can_suggest_search() and not _moving_threat


## Repeated attempts at a dead end are a natural time to look back
## at doors and passage markers the player has already seen.
func has_other_routes() -> bool:
	return at_passage_end() and can_search_many() and not stalled \
		and (not doors.is_empty() or not passages.is_empty()) and least_searched_at(_here) >= SUGGEST_ALTERNATIVE_AFTER


## A first room, the last room or an exhausted dead end. Pausing at
## an unexplored bend or in an ordinary corridor is not a reason to hint.
func can_hint_after_pause() -> bool:
	return _out_of_routes and not stalled \
			and (at_passage_end() or _ground.get(_here) in [Terrain.Kind.FLOOR, Terrain.Kind.FEATURE, Terrain.Kind.ICE])


func offer_search() -> void:
	if _out_of_routes:
		_stale_steps = STALLED_STEPS
		stalled = true


## Also tally the dark squares inside the search footprint. These are
## attempts only. Never promote blank squares to walls or route targets.
func record_search(map: MapModel, turns: int, explicit_miss: bool) -> void:
	if map.blind:
		return
	# Someone who walks straight into the last room and presses Search
	# can need the picture without wandering. Rest uses the same keys.
	if explicit_miss:
		_searched_from = map.hero
		offer_search()
	for step: Vector2i in STEPS:
		var pos := map.hero + step
		if pos.x <= 0 or not MapModel.in_bounds(pos):
			continue
		var kind: int = Terrain.classify(map.cell(pos)).kind
		if not map.is_explored(pos) or kind == Terrain.Kind.STONE or (kind == Terrain.Kind.WALL and map.is_visible(pos)):
			searched[pos] = int(searched.get(pos, 0)) + turns


## A mark is a record of effort. Once the nearby masonry has all
## been tried, offer another pass on the same controls.
func revisiting(at: Vector2i) -> bool:
	return least_searched_at(at) > 0


## How much time has the player spent on the least tried wall face
## beside this square? A nonzero tally never rules a secret out.
func least_searched_at(at: Vector2i) -> int:
	var least := -1
	for step: Vector2i in STEPS:
		var pos := at + step
		if _walls.has(pos) or (at == _here and _end_rock.has(pos)):
			var turns := int(searched.get(pos, 0))
			if least < 0 or turns < least:
				least = turns
	return maxi(0, least)


## The visible shape of a room, excluding doorways and corridors. A
## staircase, loot or a creature over the floor must not split it in two.
func current_room() -> Rect2i:
	var interior := [Terrain.Kind.FLOOR, Terrain.Kind.FEATURE, Terrain.Kind.ICE]
	if not _ground.get(_here) in interior:
		return Rect2i()
	var seen := {_here: true}
	var queue: Array[Vector2i] = [_here]
	var lo := _here
	var hi := _here
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_back()
		lo = lo.min(cell)
		hi = hi.max(cell)
		for step: Vector2i in CARDINAL:
			var at := cell + step
			if not seen.has(at) and _ground.get(at) in interior:
				seen[at] = true
				queue.append(at)
	return Rect2i(lo, hi - lo + Vector2i.ONE)


## A destination for the explicit "Walk to wall" action. Prefer squares
## covering more of the least searched walls. Breadth-first traversal
## breaks ties by walking distance. Never favor the real hidden door.
func next_wall() -> Vector2i:
	if not stalled:
		return NONE
	if _from.is_empty():
		_from = _flood(true)
	var best := NONE
	var least := 2147483647
	var most := 0
	for at: Vector2i in _from:
		if at == _here or _blocked.has(at) or _ground[at] == Terrain.Kind.FEATURE:
			continue
		var low := least
		var count := 0
		for step: Vector2i in STEPS:
			var wall := at + step
			if not _walls.has(wall):
				continue
			var tried := int(searched.get(wall, 0))
			if tried < low:
				low = tried
				count = 1
			elif tried == low:
				count += 1
		# Three fresh faces is a full stretch of straight wall. Let a
		# nearby stretch beat a distant corner covering four or five.
		count = mini(count, 3)
		if low < least or count > most:
			best = at
			least = low
			most = count
	return best


## Only sample a settled view. A walk replay can briefly erase an actor
## before its new square arrives. Never consult a pet outside vision.
func remember_pets(map: MapModel, turn: int, names: Dictionary) -> void:
	if not _ground.has(_here):
		return
	for pos in pets:
		var cell := map.cell(pos)
		var actor := str(cell.actorId)
		var who := str(names.get(actor, ItemText.sentence(CellDescriber.public_name(cell))))
		_pet_sightings[actor] = {"cell": pos, "turn": turn, "who": who}
	for actor: String in _pet_sightings.keys():
		# Infravision can show a warm creature on an unlit square. A
		# rendered actor and a paw in its old spot look like two pets.
		if _drawn_actors.has(actor):
			continue
		var memory: Dictionary = _pet_sightings[actor]
		var pos: Vector2i = memory.cell
		if pos == map.hero or map.is_visible(pos) or not map.is_explored(pos):
			_pet_sightings.erase(actor)
		elif not stairs.has(pos) and not traps.has(pos) and not passages.has(pos):
			last_seen[pos] = "%s last seen · Turn %d" % [memory.who, memory.turn]

	# Also compare views across falls and holes. Only the last confirmed
	# sighting is public. A travelling pet may simply be out of sight.
	if _recent_level != _level:
		for actor: String in _recent_pets:
			if not _drawn_actors.has(actor):
				pet_out_of_sight.emit("%s last seen · Depth %d" % [_recent_pets[actor], _recent_depth], actor)
				break
	_recent_pets.clear()
	_recent_level = _level
	_recent_depth = map.depth
	for actor: String in _pet_sightings:
		var memory: Dictionary = _pet_sightings[actor]
		if turn - memory.turn <= 1:
			_recent_pets[actor] = memory.who


## The part of a straight corridor the player can already trace.
## This is not a move count. A native run can stop earlier or continue
## as more of the corridor comes into view.
func run_corridor(step: Vector2i) -> Array[Vector2i]:
	var known: Array[Vector2i] = []
	if threatened or step not in CARDINAL or not _ground.has(_here):
		return known
	var side := Vector2i(-step.y, step.x)
	var at := _here + step
	while _ground.get(at) == Terrain.Kind.CORRIDOR and not _blocked.has(at):
		if _ground.has(at + side) or _ground.has(at - side) or doors.has(at + side) or doors.has(at - side):
			break
		known.append(at)
		at += step
	return known


## A straight, known approach to a marked corridor end. Running is an
## explicit option. Only the engine decides what lies past the marker.
func passage_ahead(step: Vector2i) -> Vector2i:
	if threatened or step not in CARDINAL or passages.is_empty():
		return NONE
	var at := _here + step
	while _ground.get(at) in [Terrain.Kind.DOORWAY, Terrain.Kind.DOOR_OPEN, Terrain.Kind.CORRIDOR] and not _blocked.has(at):
		if passages.get(at) == step:
			return at
		at += step
	return NONE


## A run can end on the threshold before reaching a corridor.
## Offer it once the next step is actually along the passage.
func starts_in_passage(step: Vector2i) -> bool:
	return _ground.get(_here + step) == Terrain.Kind.CORRIDOR


## A marker points to a known tile. When the hero can cut a corner
## in one step, the direction on both maps must match that step.
func passage_direction(marker: Vector2i) -> Vector2:
	var delta := marker - _here
	if delta.x and delta.y:
		var route := bend_path(_here)
		if not route.is_empty() and route.back() == marker:
			return Vector2(route[0] - _here).normalized()
		if delta.abs() == Vector2i.ONE and path_to(marker).size() == 1:
			return Vector2(delta).normalized()
	return Vector2(passages[marker])


## A short, fully seen bend can put the marker a diagonal away. Only
## offer a walk inside a corridor without intervening choices. Never
## extend a step beyond the marker into the dark.
func bend_path(origin: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if origin != _here or threatened or _ground.get(_here) != Terrain.Kind.CORRIDOR:
		return result
	for marker: Vector2i in passages:
		var delta := (marker - _here).abs()
		if not delta.x or not delta.y or maxi(delta.x, delta.y) > 3:
			continue
		var path := path_to(marker)
		if path.is_empty() or path.size() > 3 or not _unbranched(path):
			continue
		if not result.is_empty():
			return []
		result = path
	return result


func _unbranched(path: Array[Vector2i]) -> bool:
	for at: Vector2i in [_here] + path:
		if _ground.get(at) != Terrain.Kind.CORRIDOR:
			return false
		var paths := 0
		for step: Vector2i in CARDINAL:
			if _ground.has(at + step) or doors.has(at + step):
				paths += 1
		if paths > 2:
			return false
	return true


func has_descent() -> bool:
	for cmap in stairs.values():
		if cmap in Terrain.DESCENTS:
			return true
	return false


## Travel remains one native map click. This draws only a possible route
## over known ground, without promising that a turn will be safe or that
## the engine (which knows about abilities, pets, etc.) will follow it.
func _flood(avoid_obstacles: bool) -> Dictionary:
	var found := {_here: _here}
	var work: Array[Vector2i] = [_here]
	var i := 0
	while i < work.size():
		var at := work[i]
		i += 1
		for step: Vector2i in STEPS:
			var next := at + step
			if found.has(next) or not _ground.has(next) or (avoid_obstacles and _blocked.has(next)):
				continue
			if step.x and step.y:
				if _ground[at] == Terrain.Kind.DOOR_OPEN or _ground[next] == Terrain.Kind.DOOR_OPEN:
					continue
				if not _ground.has(at + Vector2i(step.x, 0)) and not _ground.has(at + Vector2i(0, step.y)):
					continue
			found[next] = at
			work.append(next)
	return found


func path_to(target: Vector2i) -> Array[Vector2i]:
	var route: Array[Vector2i] = []
	if target == _here or not _ground.has(_here) or not _ground.has(target):
		return route
	if _from.is_empty():
		_from = _flood(true)
	if not _from.has(target):
		return route
	while target != _here:
		route.append(target)
		target = _from[target]
	route.reverse()
	return route


## Choose where to stand beside a wall, trap, boulder or door. Prefer the
## square directly in front. Never route through an unexplored opening.
func beside(target: Vector2i, prefer_straight := true) -> Vector2i:
	var best := NONE
	var length := 9999
	for step: Vector2i in STEPS:
		if prefer_straight and best != NONE and step.x and step.y:
			break
		var pos := target + step
		var path := path_to(pos)
		if not path.is_empty() and path.size() < length:
			length = path.size()
			best = pos
	return best
