class_name CellActions
extends RefCounted
## What the hero can do with a map cell, as NetHack key sequences. Every
## action is a real classic command (the same keys a veteran would type), so
## NetHack stays the authority on whether it works.

const DIRECTION_KEYS := {
	Vector2i(-1, 0): "h", Vector2i(1, 0): "l", Vector2i(0, -1): "k", Vector2i(0, 1): "j",
	Vector2i(-1, -1): "y", Vector2i(1, -1): "u", Vector2i(-1, 1): "b", Vector2i(1, 1): "n",
}
const ARROWS := {Vector2i(-1, 0): "←", Vector2i(1, 0): "→", Vector2i(0, -1): "↑", Vector2i(0, 1): "↓",
	Vector2i(-1, -1): "↖", Vector2i(1, -1): "↗", Vector2i(-1, 1): "↙", Vector2i(1, 1): "↘"}
const UNLOCK_TOOLS := ["skeleton key", "key", "lock pick", "credit card"]


## Only attitudes reported by the visible glyph or its public actions.
static func is_pet(cell: Dictionary) -> bool:
	if int(cell.get("glyphFlags", 0)) & 0x10:
		return true
	for tag in cell.get("actionAffordances", []):
		if tag in ["monster.attitude.tame", "monster.pet", "pet"]:
			return true
	return false


static func is_friendly(cell: Dictionary) -> bool:
	var actions: Array = cell.get("actionAffordances", [])
	return is_pet(cell) or "monster.attitude.peaceful" in actions or "monster.shopkeeper" in actions


static func is_boulder(cell: Dictionary) -> bool:
	return cell.get("semanticKind") == "boulder" or (cell.get("semanticKind") == "object" and cell.get("semanticName") == "boulder")


static func can_name_pet(state: GameState, cell: Vector2i, actor: String) -> bool:
	var data := state.map.cell(cell)
	return not state.map.blind and state.map.is_visible(cell) and actor != "" \
			and actor == data.get("actorId", "") and is_pet(data)


static func can_pass_pet(state: GameState, cell: Vector2i, actor: String) -> bool:
	return state.wayfinding.passage_pet == cell and can_swap_pet(state, cell, actor)


static func can_swap_pet(state: GameState, cell: Vector2i, actor: String) -> bool:
	if not can_name_pet(state, cell, actor) or state.direction_key(cell - state.map.hero) == "":
		return false
	if state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["hallu", "conf", "stun"]):
		return false
	var conditions: Array = state.creature_status.get(actor, [])
	return not "asleep" in conditions and not "can't move" in conditions


static func _hostile(state: GameState, cell: Vector2i) -> bool:
	if state.map.blind or not state.map.is_explored(cell) or not state.map.is_visible(cell):
		return false
	var data := state.map.cell(cell)
	if str(data.get("actorId", "")) in ["", "hero"] or is_friendly(data):
		return false
	var creature: Variant = data.get("creaturePublic")
	return (creature is Dictionary and creature.get("attitude") == "hostile") or "monster.attitude.hostile" in data.get("actionAffordances", [])


## A pick is also a melee weapon. Identify only public tool names,
## never text a player has added by naming an unrelated item.
static func _is_pick(item: Dictionary) -> bool:
	if item.get("publicClass") not in ["tool", "weapon"]:
		return false
	var name := ItemText.card_name(item).to_lower().get_slice(" named ", 0).get_slice(" called ", 0)
	return name.ends_with("pick-axe") or name.ends_with("mattock") or name.ends_with("broad pick")


## Only offer a direction into a visible, adjacent, unoccupied rock.
## A pick in the pack takes a separate turn to equip before digging.
static func boulder_tool(state: GameState, cell: Vector2i) -> Dictionary:
	var delta := cell - state.map.hero
	var map := state.map
	if maxi(absi(delta.x), absi(delta.y)) != 1 or map.blind or not map.is_visible(cell):
		return {}
	# These boulders are puzzle pieces. Keep pushing as the natural action.
	if map.dungeon.trim_prefix("The ") == "Sokoban":
		return {}
	var data := map.cell(cell)
	if not is_boulder(data) or data.get("actorId", "") != "" or state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["conf", "stun", "hallu"]):
		return {}
	var pick := ItemText.equipped(state, 0x100)
	var ready := _is_pick(pick)
	if not ready:
		var index := state.inventory.find_custom(_is_pick)
		if index == -1:
			return {}
		pick = state.inventory[index]
	var direction := state.direction_key(delta)
	if direction.is_empty():
		return {}
	var name := ItemText.card_name(pick).to_lower()
	var label := "Dig with " + name if ready else "Wield %s to dig  ·  1 turn" % name
	var choice := _act("dig-boulder" if ready else "ready-pick", label, "", state.blocked_boulder == cell)
	choice.tool = pick.objectId
	choice.direction = direction
	choice.selector = char(int(pick.selector))
	return choice


## Wielding a sword or dagger is already a choice of how to fight
## up close. Keep the shot available in the creature menu.
static func prefers_melee(state: GameState, cell: Vector2i) -> bool:
	if state.status.polymorphed or not can_melee(state, cell, str(state.map.cell(cell).get("actorId", ""))):
		return false
	var hand := ItemText.equipped(state, 0x100)
	return _is_pick(hand) or (hand.get("publicClass") == "weapon" and ItemActions.launcher(hand) == "")


## Changing the weapon and striking are separate decisions. Only offer
## a real alternate, never an off-hand weapon already in use.
static func alternate_weapon(state: GameState) -> Dictionary:
	if state.status.polymorphed:
		return {}
	var item := ItemText.equipped(state, 0x400)
	if item.get("publicClass") == "weapon" and not ItemText.in_off_hand(item):
		return item
	return {}


## Health is only known through NetHack's examination. Never derive
## it from the glyph, visibility or the number of blows.
static func health_check(state: GameState, cell: Vector2i) -> Dictionary:
	var step := cell - state.map.hero
	if step == Vector2i.ZERO or maxi(absi(step.x), absi(step.y)) != 1 or state.map.blind or not state.map.is_visible(cell):
		return {}
	var actor := str(state.map.cell(cell).get("actorId", ""))
	if actor in ["", "hero"] or state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["conf", "stun", "hallu", "deaf"]):
		return {}
	for tool in state.inventory:
		if tool.get("publicClass") != "tool" or ItemText.card_name(tool).to_lower().get_slice(" named ", 0) != "stethoscope":
			continue
		var apply := "a" + char(int(tool.selector))
		var direction := state.direction_key(step)
		var check := _act("check-health", "Check health · Stethoscope", apply + direction, false)
		check.actor = actor
		check.tool = tool.objectId
		check.apply = apply
		check.direction = direction
		return check
	return {}


static func melee_label(state: GameState) -> String:
	if state.status.polymorphed:
		return "Attack up close"
	var weapon := ItemText.equipped(state, 0x100)
	if weapon.is_empty():
		return "Attack unarmed"
	return ("Bash with " if ItemActions.launcher(weapon) != "" else "Attack with ") + ItemText.card_name(weapon).to_lower()


## A step onto a seen enemy is a single attack. Don't offer a direction
## while the hero cannot reliably see the target or control the step.
static func can_melee(state: GameState, cell: Vector2i, actor: String) -> bool:
	return state.direction_key(cell - state.map.hero) != "" and _hostile(state, cell) \
			and state.map.cell(cell).get("actorId") == actor \
			and not state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["hallu", "conf", "stun"])


## The preview and the shortcut must agree. Check only intervening,
## currently visible squares. Range and actual hits belong to NetHack.
static func shot_obstacle(state: GameState, cell: Vector2i, origin := Wayfinding.NONE) -> Dictionary:
	if origin == Wayfinding.NONE:
		origin = state.map.hero
	var delta := cell - origin
	if not InputRouter.in_line(delta):
		return {"obstacle": "Aim straight or diagonally"}
	return _trace(state, origin, delta.sign(), maxi(absi(delta.x), absi(delta.y)))


## A free-aim direction can point at an empty tile in front of a pet.
## Stop at the first visible obstacle or the edge of the hero's sight.
static func friendly_in_line(state: GameState, step: Vector2i) -> Vector2i:
	if state.map.blind or step == Vector2i.ZERO:
		return Wayfinding.NONE
	var hit := _trace(state, state.map.hero, step, MapModel.WIDTH)
	return hit.get("friendly", Wayfinding.NONE)


static func _trace(state: GameState, origin: Vector2i, step: Vector2i, limit: int) -> Dictionary:
	for i in range(1, limit):
		var at := origin + step * i
		if not state.map.is_explored(at) or not state.map.is_visible(at):
			return {"obstacle": "No clear path"}
		var tile := state.map.cell(at)
		if is_friendly(tile):
			return {"obstacle": "Friendly creature in the way", "blocker": at, "friendly": at}
		if str(tile.get("actorId", "")) not in ["", "hero"]:
			return {"obstacle": "Creature in the way", "blocker": at}
		if Terrain.classify(tile).kind in [Terrain.Kind.NONE, Terrain.Kind.WALL, Terrain.Kind.STONE,
				Terrain.Kind.DOOR_CLOSED, Terrain.Kind.BARS, Terrain.Kind.TREE, Terrain.Kind.DRAWBRIDGE]:
			return {"obstacle": "No clear path", "blocker": at}
	return {}


## One voluntary step onto a visibly empty square, then the turn goes
## back to NetHack. A creature might move before the hero can fire.
static func line_up(state: GameState, cell: Vector2i) -> Dictionary:
	if not _hostile(state, cell) or ItemText.equipped(state, 0x200).is_empty() or InputRouter.in_line(cell - state.map.hero):
		return {}
	if state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["hallu", "conf", "stun"]):
		return {}
	for step: Vector2i in Wayfinding.STEPS:
		var at := state.map.hero + step
		if not InputRouter.in_line(cell - at) or not state.map.is_visible(at) or not state.map.is_explored(at):
			continue
		var tile := state.map.cell(at)
		if tile.get("actorId", "") != "" or tile.get("semanticKind", "") in MapModel.FLOOR_ITEMS:
			continue
		if Terrain.classify(tile).kind not in [Terrain.Kind.FLOOR, Terrain.Kind.CORRIDOR] or state.wayfinding.traps.has(at):
			continue
		if state.wayfinding.path_to(at).size() == 1 and shot_obstacle(state, cell, at).is_empty():
			var move := _act("line-up", "Step %s to line up" % ARROWS[step], state.direction_key(step), true)
			move.destination = at
			move.actor = state.map.cell(cell).actorId
			return move
	return {}


static func fire_at(state: GameState, cell: Vector2i) -> Dictionary:
	if not _hostile(state, cell) or not shot_obstacle(state, cell).is_empty():
		return {}
	var ammo := ItemText.equipped(state, 0x200)
	if ammo.is_empty():
		return {}
	var action := _act("fire-target", "Fire " + ItemText.card_name(ammo).to_lower(), "f", true)
	action["actor"] = state.map.cell(cell).actorId
	action["ammo"] = ammo.objectId
	action["direction"] = state.direction_key((cell - state.map.hero).sign())
	return action


static func _try_step(state: GameState, cell: Vector2i) -> Dictionary:
	return _act("feel", "Try a step", state.direction_key(cell - state.map.hero), true)


static func direction_key(delta: Vector2i) -> String:
	return DIRECTION_KEYS.get(delta, "")


## Describes the mouse shortcut using only the same information exposed
## in the square menu. The inspector and the actual click share this choice.
static func click_intent(state: GameState, cell: Vector2i) -> Dictionary:
	var delta := cell - state.map.hero
	if delta == Vector2i.ZERO:
		return _act("here", "Actions here", "", true)
	if _hostile(state, cell) and not ItemText.equipped(state, 0x200).is_empty() and not prefers_melee(state, cell):
		var aim := _act("target", "Choose attack", "", true)
		var obstacle := shot_obstacle(state, cell)
		aim["clear"] = obstacle.is_empty()
		if not aim.clear:
			aim.merge(obstacle)
			aim.label = "Target options"
			var move := line_up(state, cell)
			if not move.is_empty():
				aim["position"] = move.destination
				aim.label = move.label
		return aim
	if maxi(absi(delta.x), absi(delta.y)) > 1:
		return travel_intent(state, cell)
	if can_melee(state, cell, str(state.map.cell(cell).get("actorId", ""))) and not prefers_melee(state, cell) and not alternate_weapon(state).is_empty():
		var choose := _act("target", "Choose attack", "", true)
		choose["clear"] = false
		choose["obstacle"] = "Swap or strike"
		return choose
	if not state.map.is_explored(cell):
		return _try_step(state, cell)
	var data := state.map.cell(cell)
	if is_pet(data) and (state.wayfinding.traps.has(cell) or not can_swap_pet(state, cell, str(data.get("actorId", "")))):
		return _act("pet-options", "Pet options", "", true)
	if state.wayfinding.traps.has(cell) and data.get("actorId", "") == "":
		return _act("trap-options", "Trap options", "", true)
	if state.blocked_boulder == cell and not boulder_tool(state, cell).is_empty():
		return _act("boulder-options", "Dig or push…", "", true)
	for action in for_cell(state, cell):
		if action.primary and action.id in ["open", "push", "swap", "attack", "chat", "pay", "search"]:
			return action
	return _step(state, cell, true)


## Escape attempts are movement commands. Prefer a visible empty
## diagonal for bear traps, as in trapmove(). Never queue a second step.
static func struggle(state: GameState) -> Dictionary:
	if not state.can_struggle or state.map.blind or state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["stun", "conf", "hallu"]):
		return {}
	var hero := state.map.hero
	for step: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		var at := hero + step
		if not state.map.is_visible(at) or state.wayfinding.traps.has(at) or (state.status.polymorphed and step.length_squared() > 1):
			continue
		var cell := state.map.cell(at)
		if cell.get("actorId", "") != "" or cell.get("semanticKind") == "invisible" or is_boulder(cell):
			continue
		if Terrain.classify(cell).kind not in [Terrain.Kind.FLOOR, Terrain.Kind.CORRIDOR, Terrain.Kind.ICE, Terrain.Kind.DOORWAY, Terrain.Kind.DOOR_OPEN, Terrain.Kind.FEATURE]:
			continue
		var action := _act("struggle", "Struggle  ·  1 turn", "", true)
		action.at = hero
		action.step = step
		action.art = {53: "bear-trap", 59: "pit", 60: "pit", 66: "web"}.get(state.wayfinding.traps.get(hero, -1), "low-boots")
		return action
	return {}


static func _is_container(data: Dictionary) -> bool:
	var actions: Array = data.get("actionAffordances", [])
	return "container" in actions or "box" in actions


static func _walk_to_item(data: Dictionary, adjacent: bool) -> String:
	if _is_container(data):
		var noun := ItemText.box_name(data)
		return "Walk to container" if noun.is_empty() else "Walk to " + noun
	if data.get("char") == "$":
		return "Step onto gold" if adjacent else "Walk to gold"
	return "Walk to item"


static func _step(state: GameState, cell: Vector2i, primary: bool) -> Dictionary:
	var data := state.map.cell(cell)
	if state.wayfinding.traps.has(cell):
		var hazard: int = state.wayfinding.traps[cell]
		var label := "Step into hole" if hazard == 61 else "Step onto trap door" if hazard == 62 else "Step onto trap"
		var warning := _act("step", label, state.direction_key(cell - state.map.hero), false)
		warning.trap = hazard
		warning.target = cell
		warning["danger"] = "serious"
		return warning
	if is_boulder(data) and state.map.is_visible(cell) and not state.map.blind and data.get("actorId", "") == "":
		return _act("push", "Push boulder", state.direction_key(cell - state.map.hero), true)
	var doorway := _doorway_step(state, cell, primary)
	if not doorway.is_empty():
		return doorway
	var label := "Step here"
	if state.can_struggle and data.get("actorId", "") == "" and data.get("semanticKind") != "invisible":
		label = "Struggle  ·  1 turn"
	elif data.get("semanticKind") == "invisible":
		label = "Step or attack"
	elif str(data.get("semanticKind", "")) in ["item", "object"]:
		label = _walk_to_item(data, true)
	elif Terrain.classify(data).cmap in Terrain.STAIRS:
		label = "Step onto stairs"
	elif state.wayfinding.passages.has(cell):
		label = "Step into passage"
	return _act("step", label, state.direction_key(cell - state.map.hero), primary)


## A diagonal map click through an open door previews a single, visible
## cardinal step. Never queue the second step or move onto a different item.
static func _doorway_step(state: GameState, cell: Vector2i, primary: bool) -> Dictionary:
	var map := state.map
	if (cell - map.hero).length_squared() != 2 or map.blind or state.can_struggle or state.status.polymorphed:
		return {}
	if not map.is_visible(cell) or map.cell(cell).get("actorId", "") != "":
		return {}
	var from_door: bool = Terrain.classify(map.cell(map.hero)).kind == Terrain.Kind.DOOR_OPEN
	if not from_door and Terrain.classify(map.cell(cell)).kind != Terrain.Kind.DOOR_OPEN:
		return {}
	# Wayfinding excludes actors, known traps and boulders.
	var path := state.wayfinding.path_to(cell)
	if path.size() != 2 or not map.is_visible(path[0]) or map.cell(path[0]).get("semanticKind") in MapModel.FLOOR_ITEMS:
		return {}
	var first := path[0] - map.hero
	if first.length_squared() != 1 or (cell - path[0]).length_squared() != 1:
		return {}
	var text := "Step out of door" if from_door else "Line up with door"
	var move := _act("step", text + " " + str(ARROWS[first]), state.direction_key(first), primary)
	move.destination = path[0]
	return move


## Running can push a boulder, even with g or G, if the hero carries
## very little. Look only along an open, known line, never past a bend.
static func run_obstacle(state: GameState, step: Vector2i) -> Vector2i:
	var map := state.map
	if map.blind or step == Vector2i.ZERO:
		return Wayfinding.NONE
	var at := map.hero + step
	while MapModel.in_bounds(at) and map.is_explored(at):
		var data := map.cell(at)
		if is_boulder(data):
			return at
		if Terrain.classify(data).kind not in Wayfinding.GROUND or data.get("actorId", "") != "" or state.wayfinding.traps.has(at):
			break
		at += step
	return Wayfinding.NONE


## Stop at the last known square. In the dark, even the very next
## step past the marker could push a boulder before the player sees it.
static func follow_passage(state: GameState, cell: Vector2i) -> Dictionary:
	var delta := cell - state.map.hero
	if delta == Vector2i.ZERO or (delta.x != 0 and delta.y != 0):
		return {}
	var step := delta.sign()
	var passage := state.wayfinding.passage_ahead(step)
	if passage == Wayfinding.NONE or (step != delta and cell != passage):
		return {}
	if state.status.active_conditions().any(func(cond: Dictionary) -> bool: return cond.id in ["conf", "stun", "hallu"] or cond.deadly):
		return {}
	var distance := absi(passage.x - state.map.hero.x) + absi(passage.y - state.map.hero.y)
	var action := _act("follow", "Step into passage", state.direction_key(step), false)
	action.tip = "One step to the marker."
	action.can_run = state.wayfinding.starts_in_passage(step)
	if distance > 1:
		# rhack parses the direction afresh after g. Put the count
		# there or it is discarded. Under number_pad a digit would
		# extend the count, so use native travel to the marker.
		# Crossing a door from inside a room can stop a run after
		# just one step. Travel handles the threshold as well.
		if state.number_pad or not action.can_run:
			action.label = "Walk to passage"
			action.keys = ""
			action.tip = "Walk to the marker."
		else:
			action.label = "Run straight"
			action.keys = "g" + str(distance) + action.keys
			action.tip = "Up to %d steps. Stops at forks, bends or danger." % distance
	action.destination = passage
	action.step = step
	return action


static func travel_intent(state: GameState, cell: Vector2i) -> Dictionary:
	if state.map.is_explored(cell) and not state.map.blind:
		var data := state.map.cell(cell)
		var info := Terrain.classify(data)
		var trap := state.wayfinding.traps.has(cell)
		var rock := is_boulder(data)
		# Occupied squares are excluded from path previews. Approach an
		# open square beside the creature. Attacking takes another input.
		var enemy := _hostile(state, cell)
		if enemy or (is_friendly(data) and state.map.is_visible(cell)):
			var near := state.wayfinding.beside(cell, false)
			if near != Wayfinding.NONE:
				var meet := _act("approach", "Move closer to attack" if enemy else "Walk alongside", "", true)
				meet.destination = near
				meet.enemy = enemy
				return meet
			if enemy:
				return _act("travel", "Walk toward enemy", "", true)
		if trap or rock or info.kind in [Terrain.Kind.WALL, Terrain.Kind.DOOR_CLOSED]:
			var beside := state.wayfinding.beside(cell)
			if beside != Wayfinding.NONE:
				var label := "Walk to wall" if info.kind == Terrain.Kind.WALL else "Walk to door"
				if rock:
					label = "Walk to boulder"
				var action := _act("approach", "Walk beside trap" if trap else label, "", true)
				action["destination"] = beside
				return action
			if trap or rock:
				return _act("look", "Look at trap" if trap else "Look at boulder", "", true)
		if data.get("semanticKind") in MapModel.FLOOR_ITEMS:
			var walk := _act("travel", _walk_to_item(data, false), "", true)
			walk["pickup_after"] = not _is_container(data)
			return walk
		if info.cmap in Terrain.STAIRS:
			return _act("travel", "Walk to stairs", "", true)
		if state.wayfinding.passages.has(cell):
			return _act("travel", "Walk to passage", "", true)
	return _act("travel", "Walk here", "", true)


## Each action: {id, label, keys, primary(bool)}.
static func for_cell(state: GameState, cell: Vector2i) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	if not state.map.is_explored(cell):
		if state.map.can_point_at(cell):
			actions.append(_try_step(state, cell))
			actions.append(_act("search", "Search around", "s", false))
		return actions
	var c := state.map.cell(cell)
	if c.is_empty():
		return actions
	var hero := state.map.hero
	var delta := cell - hero
	var adjacent := absi(delta.x) <= 1 and absi(delta.y) <= 1 and delta != Vector2i.ZERO
	var dir := state.direction_key(delta)
	var tags: Array = []
	# On the hero's square the object layer is only as fresh as NetHack's
	# last redraw of it (none after a drop, eating floor food, a corpse
	# rotting away); the pile snapshot there is always current.
	var on_hero := delta == Vector2i.ZERO
	for list_key in ["actionAffordances", "backgroundActionAffordances"] + ([] if on_hero else ["objectLayerActionAffordances"]):
		for tag in c.get(list_key, []):
			tags.append(str(tag))
	if on_hero:
		for item in state.map.pile(cell):
			for tag in item.get("actionAffordances", []):
				tags.append(str(tag))
	var has := func(tag: String) -> bool: return tags.has(tag)
	var actor := str(c.get("actorId", ""))
	var info := Terrain.classify(c)

	if delta == Vector2i.ZERO:
		var escape := struggle(state)
		if not escape.is_empty():
			actions.append(escape)
		var pile := state.map.pile(cell)
		if state.debris_here:
			actions.append(_act("debris", "Check debris", ":", true))
		if Terrain.STAIRS.has(info.cmap):
			var down: bool = info.cmap in Terrain.DESCENTS
			var ladder: bool = info.cmap in [27, 28, 31, 32]
			if not down and state.map.depth <= 1 and state.map.dnum == 0:
				# Climbing out of level 1 ends the run: never the easy default.
				var leave := _act("stairs", "Leave the dungeon (ends the run)", "<", false)
				leave["danger"] = "serious"
				actions.append(leave)
			else:
				var noun := "ladder" if ladder else "stairs"
				var stairs := _act("stairs", ("Go down the " if down else "Go up the ") + noun, ">" if down else "<", true)
				actions.append(stairs)
				# keepdogs() checks adjacency and other conditions. Waiting is
				# always a single turn and never queues the level change.
				if not state.wayfinding.threatened:
					for pos in state.wayfinding.pets:
						var pet := state.map.cell(pos)
						if (pos - hero).length_squared() > 2 and can_name_pet(state, pos, str(pet.get("actorId", ""))):
							var who := str(state.pet_names.get(pet.actorId, CellDescriber.public_name(pet)))
							if who.length() > 16:
								who = who.left(15) + "…"
							stairs["tip"] = ItemText.sentence(who) + " may stay behind."
							stairs["usual_label"] = stairs.label
							stairs.label = ("Go down" if down else "Go up") + (" alone" if state.wayfinding.pets.size() == 1 else " · Pet far")
							var wait := _act("wait-pet", "Wait for " + who, ".", false)
							wait.art = TileResolver.shared().asset_for_cell(pet, state.character)
							actions.append(wait)
							break
		elif info.cmap in Terrain.SHAFTS and not state.map.blind:
			var action := _act("descend-shaft", "Jump down the hole" if info.cmap == 61 else "Go through the trap door", ">", false)
			action.target = hero
			action.danger = "serious"
			action.trap = info.cmap
			actions.append(action)
		if not pile.is_empty():
			# Several known stacks open the floor-and-pack screen; one goes up
			# at once with NetHack's own , (which asks nothing for one item).
			if pile.size() >= 2 and cell == state.map.hero:
				actions.append(_act("pickup", "Pick up…  ·  %d stacks" % pile.size(), "", true))
			else:
				var box := ItemText.box_name(pile[0])
				var name := "Pick up" if box.is_empty() else "Pick up " + box
				if str(pile[0].get("publicClass", "")) == "coin" or str(pile[0].get("objectClass", "")) == "$":
					name = "Pick up %d gold" % int(pile[0].get("quantity", 1))
				elif ItemText.price(pile[0]) > 0:
					name = "Pick up · owe %d gold" % ItemText.price(pile[0])
				# Ordinary heroes cannot carry boulders. The classic
				# pickup attempt is still available from My tile.
				var rock := is_boulder(pile[0])
				actions.append(_act("pickup", "Try to lift boulder" if rock else name, ",", not rock or state.status.polymorphed))
		_container_actions(state, pile, actions)
		for item in pile:
			if str(item.get("publicClass", "")) == "food" or str(item.get("objectClass", "")) == "%":
				var eat := _act("eat-floor", "Eat from the floor", "e", false)
				eat["danger"] = "caution"
				eat.target = hero
				actions.append(eat)
				break
		if info.cmap == 35:
			actions.append(_act("sit", "Sit on the throne", "#sit\n", false))
		if has.call("fixture.fountain"):
			actions.append(_act("quaff-fountain", "Drink from fountain", "q", false))
			actions.append(_act("dip-fountain", "Dip into fountain", "#dip\n", false))
		if has.call("fixture.sink"):
			actions.append(_act("quaff-sink", "Drink from sink", "q", false))
		if has.call("fixture.altar") or info.cmap == 33:
			actions.append(_act("drop-altar", "Drop items to learn if they are blessed", "D", false))
			actions.append(_act("offer", "Offer a sacrifice", "#offer\n", false))
			var pray := _act("pray", "Pray", "#pray\n", false)
			pray["danger"] = "caution"
			actions.append(pray)
		if info.kind in [Terrain.Kind.FLOOR, Terrain.Kind.CORRIDOR]:
			actions.append(_act("engrave", "Engrave here", "E", false))
		var words := str(c.get("engravingText", ""))
		if words != "" or info.cmap in [21, 24]:
			var read := _act("read-here", "Reread inscription" if words != "" else "Read inscription", ":", false)
			if words != "":
				read.tip = ("Partly legible · " if MessageLog.partly_legible(words) else "") + "“%s”" % words
			actions.append(read)
		elif not state.debris_here:
			actions.append(_act("look-here", "Look here", ":", false))
		actions.append(_act("search", "Search around", "s", false))
		actions.append(_act("rest", "Rest 20 turns", state.count_prefix(20) + "s", false))
		return actions

	var shot := fire_at(state, cell)
	var move := line_up(state, cell) if shot.is_empty() else {}
	if not shot.is_empty():
		shot.primary = not prefers_melee(state, cell)
		actions.append(shot)
		if ItemActions.may_fire_several(ItemText.equipped(state, 0x200)):
			var one := shot.duplicate()
			one.id = "fire-one-target"
			one.label = "Fire one"
			one["keys"] = state.count_prefix(1) + "f"
			actions.append(one)
	elif not move.is_empty():
		actions.append(move)
	if state.known_spells > 0 and _hostile(state, cell):
		# Opens the normal choice. A creature's location needn't be a
		# legal direction, and not every spell is an attack.
		actions.append(_act("cast", "Cast a spell…", "Z", false))
	if adjacent and dir != "":
		if actor != "" and actor != "hero":
			var check := health_check(state, cell)
			if not check.is_empty():
				actions.append(check)
			if is_pet(c):
				if can_swap_pet(state, cell, actor):
					var swap := _act("swap", "Swap places", dir, not state.wayfinding.traps.has(cell))
					swap.actor = actor
					if state.wayfinding.traps.has(cell):
						swap.target = cell
						swap["danger"] = "serious"
					actions.append(swap)
				actions.append(_dir_act("chat", "Chat", "#chat\n", dir, false))
			elif has.call("monster.attitude.peaceful") or has.call("monster.shopkeeper"):
				if has.call("monster.shopkeeper") and _has_unpaid(state):
					var owed := _bill_total(state)
					actions.append(_act("pay", "Pay the shopkeeper" + (" (%d gold)" % owed if owed > 0 else ""), "p", true))
				actions.append(_dir_act("chat", "Chat", "#chat\n", dir, not has.call("monster.shopkeeper") or not _has_unpaid(state)))
				var attack := _act("attack", melee_label(state), "F" + dir, false)
				attack["danger"] = "serious"
				attack["target"] = cell
				actions.append(attack)
			else:
				# A normal step into a visible hostile is NetHack's melee
				# attack. The force-fight prefix can retain the last run
				# and stop short after travel. Keep it for unseen targets.
				var keys := dir if _hostile(state, cell) else "F" + dir
				var alternate := alternate_weapon(state)
				if not alternate.is_empty() and can_melee(state, cell, actor):
					var swap := _act("swap-weapon", "Swap to " + ItemText.card_name(alternate).to_lower() + "  ·  1 turn", "x", not prefers_melee(state, cell))
					swap.actor = actor
					swap.weapon = alternate.objectId
					actions.append(swap)
				actions.append(_act("attack", melee_label(state), keys, true))
				actions.append(_dir_act("chat", "Chat", "#chat\n", dir, false))
		if actor == "" and info.kind in [Terrain.Kind.WALL, Terrain.Kind.STONE]:
			actions.append(_act("search", "Search nearby", "s", true))
		if has.call("door.closed") or info.kind == Terrain.Kind.DOOR_CLOSED:
			var label := "Try door again" if state.resisted_door == cell else "Open door"
			actions.append(_dir_act("open", label, "o", dir, true))
			var tool := _unlock_tool(state)
			if not tool.is_empty():
				actions.append(_dir_act("unlock", "Unlock with " + str(tool.name), "a" + str(tool.letter), dir, false))
			if state.form_can_kick:
				actions.append(_dir_act("kick", "Kick door", char(4), dir, false))
		elif has.call("door.open") or info.kind == Terrain.Kind.DOOR_OPEN:
			actions.append(_dir_act("close", "Close door", "c", dir, false))
		if info.cmap in Terrain.DISARMABLE:
			actions.append(_dir_act("untrap", "Try to disarm", "#untrap\n", dir, false))
		elif info.cmap in [59, 60] and actor != "":
			actions.append(_dir_act("untrap", "Help out of pit", "#untrap\n", dir, false))
		# Things worth a kick: a sink, a boulder, a box or chest.
		var kickable := ""
		if has.call("fixture.sink"):
			kickable = "Kick the sink"
		elif is_boulder(c):
			var dig := boulder_tool(state, cell)
			if not dig.is_empty():
				actions.append(dig)
			kickable = "Kick the boulder"
		else:
			for item in state.map.pile(cell):
				var name := str(item.get("displayName", "")).to_lower()
				if name.contains("box") or name.contains("chest"):
					kickable = "Kick the %s" % ("chest" if name.contains("chest") else "box")
		if kickable == "" and not state.wayfinding.traps.has(cell) and not actions.any(func(a: Dictionary) -> bool: return a.id == "kick"):
			# Kick toward any neighbouring square (Electron's "Kick toward
			# cell"): NetHack's ^D decides what happens there.
			kickable = "Kick" if actor == "" else "Kick it"
		if kickable != "" and state.form_can_kick:
			var kick := _dir_act("kick", kickable, char(4), dir, false)
			if actor != "" and actor != "hero" and is_friendly(c):
				kick["danger"] = "serious"
			elif kickable == "Kick":
				# Walls and rock hurt; kicking empty air can strain a muscle
				# (src/dokick.c).
				kick["danger"] = "caution"
			actions.append(kick)
		if actor == "" and Terrain.is_walkable(info.kind):
			actions.append(_step(state, cell, actions.is_empty()))
	if can_name_pet(state, cell, actor):
		var naming := _act("name-pet", "Rename pet…" if state.pet_names.has(actor) else "Name pet…", "", false)
		naming.actor = actor
		actions.append(naming)
	if not adjacent:
		var walk := travel_intent(state, cell)
		if _hostile(state, cell):
			walk.primary = shot.is_empty() and move.is_empty()
		if walk.id != "look":
			actions.append(walk)
	var follow := follow_passage(state, cell)
	if not follow.is_empty():
		# A single step or a map click is already in the menu.
		if (adjacent and cell == follow.destination) or (not adjacent and follow.keys == ""):
			actions = actions.filter(func(a: Dictionary) -> bool: return a.id not in ["step", "travel"])
		actions.append(follow)
		if follow.can_run:
			var run := _act("run-on", "Run through bends", "G" + state.direction_key(follow.step), false)
			run.destination = follow.destination
			run.step = follow.step
			run.tip = "Can pass side paths or push a boulder beyond the marker."
			actions.append(run)
	# Leave the default focus on a free inspection, away from the
	# disarm attempt or a step that could trigger the hazard.
	actions.append(_act("look", "Look closely", "", adjacent and actor == "" and state.wayfinding.traps.has(cell)))
	return actions


## The current pile uses NetHack's known adjectives. If there is a
## choice of containers, leave it to NetHack to ask which one.
static func _container_actions(state: GameState, pile: Array, actions: Array[Dictionary]) -> void:
	var boxes := []
	var count := 0
	var box := ""
	for item in pile:
		if "container" not in item.get("actionAffordances", []):
			continue
		count += 1
		box = ItemText.box_name(item)
		if item.get("semanticName", "") in ["large box", "chest"]:
			boxes.append(item)
	if count == 0:
		return
	var known := ""
	if boxes.size() == 1 and count == 1:
		known = ItemText.box_description(boxes[0])
	var trapped := " trapped " in known
	var locked := " locked " in known
	var label := "Open " + box if count == 1 and not box.is_empty() else "Open container"
	var loot := _act("loot", "Open trapped box" if trapped else label, "#loot\n", not trapped and not locked)
	if trapped:
		loot["danger"] = "serious"
	if locked:
		var noun := "chest" if boxes[0].get("semanticName") == "chest" else "box"
		loot.label = "Open trapped " + noun if trapped else "Try opening"
		loot.locked_name = ("Trapped, locked " if trapped else "Locked ") + noun
	actions.append(loot)
	if not boxes.is_empty():
		var tool := _unlock_tool(state)
		var check := _dir_act("untrap-here", "Disarm box" if trapped else "Check for traps", "#untrap\n", ".", trapped)
		if not trapped and count == 1 and int(boxes[0].get("objectId", 0)) > 0 and not state.wayfinding.traps.has(state.map.hero):
			check.box = boxes[0].objectId
			check.noun = boxes[0].semanticName
		if trapped:
			actions.push_front(check)
		else:
			actions.append(check)
		if locked and not tool.is_empty():
			var unlock := _dir_act("unlock-box", "Unlock with " + str(tool.name), "a" + str(tool.letter), ".", not trapped)
			if trapped:
				actions.append(unlock)
			else:
				actions.push_front(unlock)
		if state.can_force_lock:
			var force := _act("force", "Force its lock", "#force\n", false)
			if trapped:
				force["danger"] = "caution"
			actions.append(force)
		elif locked:
			var need := _act("force", "Force lock · wield a melee weapon", "", false)
			need.disabled = true
			actions.append(need)
	if not locked:
		actions.append(_act("tip", "Tip it out", "#tip\n", false))


static func _act(id: String, label: String, keys: String, primary: bool) -> Dictionary:
	return {"id": id, "label": label, "keys": keys, "primary": primary}


## A command that asks "In what direction?": the direction is sent only
## once NetHack asks (it can refuse first, and a typed-ahead direction would
## then move the hero). keys stays the full classic sequence for display.
static func _dir_act(id: String, label: String, command: String, dir: String, primary: bool) -> Dictionary:
	return {"id": id, "label": label, "keys": command + dir, "command": command, "dir": dir, "primary": primary}


## What the hero's unpaid items cost, from the prices NetHack shows.
static func _bill_total(state: GameState) -> int:
	var total := 0
	for item in state.inventory:
		if ItemText.display_name(item).contains("unpaid"):
			total += ItemText.price(item)
	return total


static func _has_unpaid(state: GameState) -> bool:
	for item in state.inventory:
		var ownership: Variant = item.get("ownership", {})
		if ownership is Dictionary and str(ownership.get("state", "")) == "unpaid":
			return true
		if ItemText.display_name(item).contains("unpaid"):
			return true
	return false


## The single most useful thing to do toward each neighbouring cell
## (open a door, unlock, disarm, pay, chat): shown in the action bar.
static func neighbour_actions(state: GameState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var at_wall := state.wayfinding.at_passage_end()
	for delta in ARROWS:
		var cell: Vector2i = state.map.hero + delta
		if state.map.is_explored(cell) and Terrain.classify(state.map.cell(cell)).kind == Terrain.Kind.WALL:
			at_wall = true
		for action in for_cell(state, cell):
			if action.id == "attack" and action.primary:
				var actor := str(state.map.cell(cell).get("actorId", ""))
				if can_melee(state, cell, actor):
					var attack := _act("melee", "%s %s" % [action.label, ARROWS[delta]], action.keys, false)
					attack.actor = actor
					attack["choose_attack"] = not prefers_melee(state, cell) and (not fire_at(state, cell).is_empty() or not alternate_weapon(state).is_empty())
					attack.destination = cell
					attack.short = "Bash" if action.label.begins_with("Bash") else "Attack"
					result.push_front(attack)
				break
			if str(action.id) in ["open", "push", "unlock", "untrap", "pay", "chat", "close", "follow"] and (action.primary or action.id in ["unlock", "pay", "follow"]):
				var copy: Dictionary = action.duplicate()
				if action.id in ["open", "push"]:
					copy["destination"] = cell
				copy["label"] = "%s %s" % [action.label, ARROWS[delta]]
				result.append(copy)
				break
	if state.status.active_conditions().any(func(c: Dictionary) -> bool: return c.id in ["hallu", "conf", "stun"] or c.deadly):
		return result
	if not result.any(func(a: Dictionary) -> bool: return a.id == "follow"):
		var bend := state.wayfinding.bend_path(state.map.hero)
		if not bend.is_empty():
			var step := bend[0] - state.map.hero
			var label := "Step into passage" if bend.size() == 1 else "Walk to bend"
			var walk := _act("bend", "%s %s" % [label, ARROWS[step]], "", false)
			walk.destination = bend.back()
			walk.step = step
			result.append(walk)
	if state.wayfinding.can_suggest_search():
		var ways := state.wayfinding
		var next := ways.next_wall()
		var here := ways.least_searched_at(state.map.hero)
		var there := ways.least_searched_at(next) if next != Wayfinding.NONE else here
		# After a few attempts, draw attention to less searched masonry.
		# Repeating a search is always an option.
		var blocked := ways.passage_pet
		var move_on := not at_wall or (here >= Wayfinding.SUGGEST_ALTERNATIVE_AFTER and here > there) or ways.has_other_routes()
		if next == Wayfinding.NONE and blocked != Wayfinding.NONE:
			var pet := state.map.cell(blocked)
			if can_pass_pet(state, blocked, str(pet.get("actorId", ""))):
				move_on = here >= 10
				var step := blocked - state.map.hero
				var label := "Step back" if move_on else "Swap places"
				var swap := _act("pass-pet", label + " " + str(ARROWS[step]), state.direction_key(step), move_on)
				swap.actor = pet.actorId
				swap.destination = blocked
				result.append(swap)
		if at_wall and ways.can_search_many():
			var label := "Search again · 10 turns" if here > 0 else "Search 10 turns"
			result.append(_act("search-many", label, state.count_prefix(10) + "s", not move_on))
		if next != Wayfinding.NONE:
			var label := "Next wall" if at_wall else "Walk to wall"
			if there > 0:
				label = "Revisit wall"
			var walk := _act("next-wall", label, "", move_on)
			walk["destination"] = next
			result.append(walk)
	return result



static func _unlock_tool(state: GameState) -> Dictionary:
	for item in state.inventory:
		var name := str(item.get("semanticName", item.get("text", ""))).to_lower()
		for tool in UNLOCK_TOOLS:
			if name == tool or name.ends_with(" " + tool):
				return {"name": tool, "letter": char(int(item.get("selector", 0))), "item": item}
	return {}
