class_name CellDescriber
extends RefCounted
## Turns a map cell into what the hero knows about it: a title, detail lines
## and the actions that make sense there. Only public fields from the bridge
## are used (displayName, semanticName when known, appearance, creature
## attitude/status/size, feature and engraving text).


static func describe(state: GameState, cell: Vector2i, compact := false) -> Dictionary:
	var c := state.map.cell(cell)
	if not state.map.is_explored(cell):
		return {"title": "Unexplored", "lines": []} if state.map.can_point_at(cell) else {}
	var title := ""
	var trap_name := ""
	var box_detail := ""
	var lines: Array[String] = []
	var actor := str(c.get("actorId", ""))
	var kind := str(c.get("semanticKind", "")).to_lower()
	if actor == "hero":
		title = "%s  (you)" % state.character.get("name", "You")
		var t := state.status.title()
		if t != "":
			lines.append(t.strip_edges())
	elif actor != "" or kind in ["monster", "pet"]:
		title = ItemText.sentence(public_name(c))
		if state.pet_names.has(actor) and state.map.is_visible(cell) and CellActions.is_pet(c):
			title = "%s (%s)" % [state.pet_names[actor], public_name(c)]
		var creature: Dictionary = c.get("creaturePublic", {}) if c.get("creaturePublic") is Dictionary else {}
		var facts: Array[String] = []
		if creature.get("attitude", "") != "":
			facts.append(str(creature.attitude))
		if creature.get("size", "") != "":
			facts.append(str(creature.size))
		# A sleeping creature can wake without moving or changing its glyph.
		var conditions: Array = creature.get("status", [])
		if state.map.is_visible(cell) and not state.map.blind:
			conditions = state.creature_status.get(actor, conditions)
		for s in conditions:
			facts.append(str(s))
		if int(c.get("glyphFlags", 0)) & 0x10 and not facts.has("tame"):
			facts.push_front("your pet")
		if not facts.is_empty():
			lines.append(ItemText.sentence(", ".join(facts)))
		if c.has("objectLayerGlyph") or c.has("objectLayerDisplayName"):
			var under := str(c.get("objectLayerDisplayName", c.get("objectLayerSemanticName", "")))
			if under != "":
				lines.append("Standing on " + under)
	elif kind in ["object", "item", "corpse", "statue", "boulder"]:
		title = ItemText.sentence(public_name(c))
		# Prices are public only when NetHack includes them in the name.
		var quote := ItemText.price_label(c)
		if quote != "":
			var suffix := RegEx.create_from_string(r" \((?:for sale|unpaid|contents), [0-9]+ zorkmids?\)$")
			title = suffix.sub(title, "")
			lines.append(quote)
		if int(c.get("glyphFlags", 0)) & 0x80:
			var stacks := state.map.pile(cell).size()
			if stacks > 1 and quote.is_empty():
				title = "Pile · %d stacks" % stacks
			else:
				lines.append("A pile of several things")
		elif compact and not ItemText.box_name(c).is_empty():
			# Compress only plain public names. Keep prices, nicknames,
			# danger labels and other qualifiers exactly as NetHack gave them.
			var box := RegEx.create_from_string(r"^an? (empty )?((?:un)?locked )?(chest|large box|ice box)(?: containing (\d+ items?))?$").search(public_name(c))
			if box:
				title = ItemText.sentence(box.get_string(2) + box.get_string(3))
				box_detail = "Empty" if box.get_string(1) != "" else "Contents unknown"
				if box.get_string(4) != "":
					box_detail = box.get_string(4) + " inside"
				lines.append(box_detail)
	elif kind == "invisible":
		# This is a map mark, not proof that the creature is still here.
		title = "Unseen creature"
		lines.append("Last known position")
	elif kind == "trap":
		title = ItemText.sentence(public_name(c))
		if c.get("semanticKnown") == true:
			trap_name = str(c.get("semanticName", ""))
		if "trap" not in title.to_lower():
			lines.append("A known trap")
	else:
		title = ItemText.sentence(terrain_name(c))
	var feature := str(c.get("featureDescription", ""))
	var is_stair: bool = Terrain.classify(c).cmap in Terrain.STAIRS
	if actor == "" and state.wayfinding.traps.has(cell) and kind in MapModel.FLOOR_ITEMS and feature != "":
		# A pickup on a revealed trap is a hazard first. Keep the item
		# visible directly below the trap name, before the other details.
		lines.push_front(title)
		title = ItemText.sentence(feature)
		trap_name = feature
	elif feature != "" and feature.to_lower() != title.to_lower() and (not is_stair or actor != "" or kind in ["object", "item"]):
		lines.append(ItemText.sentence(feature))
	elif TerrainLayer.object_style(c) == "distant":
		lines.append("Move closer to inspect")
	elif kind in ["object", "item", "corpse", "statue", "boulder", "trap"]:
		var ground := str(c.get("backgroundSemanticName", ""))
		if box_detail.is_empty() and ground != "" and ground != "stone" and actor == "" and ground.to_lower() != title.to_lower() and not is_stair:
			lines.append("On " + ground)
	var engraving := str(c.get("engravingText", ""))
	if engraving != "":
		var label := "Partly legible" if MessageLog.partly_legible(engraving) else "Engraved"
		lines.append("%s · “%s”" % [label, engraving])
	if state.wayfinding.last_seen.has(cell):
		lines.push_front(state.wayfinding.last_seen[cell])
	elif not state.map.is_visible(cell) and actor != "hero" and kind != "invisible":
		lines.append("(remembered — out of sight)")
	return {"title": title, "lines": lines, "actions": action_labels(state, cell), "trap_name": trap_name}


static func public_name(c: Dictionary) -> String:
	var display := str(c.get("displayName", ""))
	if display != "":
		return display
	if c.get("semanticKnown", true) == false:
		var appearance := str(c.get("semanticAppearance", ""))
		if appearance != "":
			# A distant object may have only a class for its appearance.
			# Keep it generic until NetHack supplies a real description.
			var parts := appearance.split(" ", false)
			if parts.size() == 2 and parts[0] == parts[1]:
				return parts[0]
			return appearance
		return "unidentified " + str(TileResolver.CLASS_NAMES.get(str(c.get("char", "")), "object"))
	var name := str(c.get("semanticName", ""))
	if c.get("semanticKind") == "corpse" and not name.to_lower().contains("corpse"):
		return name + " corpse" if name != "" else "corpse"
	if c.get("semanticKind") == "statue" and not name.to_lower().contains("statue"):
		return "statue of " + name if name != "" else "statue"
	return name if name != "" else "something"


static func terrain_name(c: Dictionary) -> String:
	var name := str(c.get("semanticName", ""))
	if name == "" or name == "stone":
		name = str(c.get("backgroundSemanticName", ""))
	match name:
		"no door":
			return "doorway"
		"horizontal closed door", "vertical closed door":
			return "closed door"
		"horizontal open door", "vertical open door":
			return "open door"
		"vertical wall", "horizontal wall":
			return "wall"
		"dark part of a room":
			return "floor"
		"floor of a room":
			return "floor"
	return name if name != "" else "unknown"


## What the hero stands on ("floor", "a fountain", "doorway"), from the
## map: NetHack's own terrain status field isn't sent in this setup.
static func ground_under_hero(state: GameState) -> String:
	var c := state.map.cell(state.map.hero)
	var feature := str(c.get("featureDescription", ""))
	if feature != "":
		return feature
	var ground := str(c.get("backgroundSemanticName", ""))
	match ground:
		"", "stone":
			return ""
		"dark part of a room", "floor of a room":
			return "floor"
	return ground


## Player-facing verbs for a right-click on this cell.
static func action_labels(state: GameState, cell: Vector2i) -> Array[String]:
	var labels: Array[String] = []
	for action in CellActions.for_cell(state, cell):
		if not action.get("disabled", false):
			labels.append(action.label)
	return labels
