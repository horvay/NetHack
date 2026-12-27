class_name QuickItems
extends RefCounted
## A slot holds an object ID (integer), known spell name (String) or 0.
## Never store a menu letter. Both items and learned spells can be reordered.

signal changed
signal quiver_empty

const COUNT := 5
const PATH := "user://quick-items.cfg"
var state: GameState
var ids: Array = []
var last_used := 0
var _hero := ""
var _spell_costs := {}
var _power := -1
var _shot_id := 0
var _refill := -1
# One absent object per empty slot. Only its original ID can reclaim it.
var _away := {}


func setup(game_state: GameState) -> void:
	state = game_state
	ids.resize(COUNT)
	ids.fill(0)
	state.request_changed.connect(_at_prompt)
	state.inventory_changed.connect(_on_inventory)
	state.status_changed.connect(_power_changed)


func item_at(index: int) -> Dictionary:
	return find_item(ids[index]) if ids[index] is int else {}


func spell_at(index: int) -> String:
	return ids[index] if ids[index] is String else ""


## Display the last cost NetHack showed. A shortcut always checks a
## fresh cast menu before using the spell, including after a restore.
func spell_cost(spell: String) -> int:
	return int(_spell_costs.get(spell, 0))


func _power_changed() -> void:
	var before := _power
	_power = state.status.energy()
	if before == _power:
		return
	for i in COUNT:
		var cost := spell_cost(spell_at(i))
		if cost > 0 and (before < cost or _power < cost):
			changed.emit()
			break


func find_item(id: int) -> Dictionary:
	if id > 0:
		for item in state.inventory:
			if int(item.get("objectId", 0)) == id:
				return item
	return {}


func note_fire() -> void:
	_shot_id = int(ItemText.equipped(state, 0x200).get("objectId", 0))


func _at_prompt(request: Dictionary) -> void:
	if request.get("kind") == "menu":
		var menu: Dictionary = state.magic_rows.get(str(request.get("menu_id", "")), {})
		if menu.get("kind") == "spell":
			var refresh := false
			for row in menu.rows:
				var spell := str(row.get("name", ""))
				var cost := int(row.get("pwCost", 0))
				if cost > 0 and spell_cost(spell) != cost:
					_spell_costs[spell] = cost
					refresh = refresh or ids.has(spell)
			if refresh:
				_save()
				changed.emit()
		return
	if request.get("kind") != "command":
		return
	if _hero == "":
		_hero = str(state.character.get("name", ""))
		if _hero == "":
			return
		var config := ConfigFile.new()
		if state.restored and config.load(PATH) == OK and config.has_section_key(_hero, "slots"):
			var costs: Variant = config.get_value(_hero, "spell_costs", {})
			if costs is Dictionary:
				for spell in costs:
					if spell is String and costs[spell] is int and costs[spell] > 0:
						_spell_costs[spell] = costs[spell]
			_refill = int(config.get_value(_hero, "refill", -1))
			var saved: Variant = config.get_value(_hero, "slots", [])
			if saved is Array:
				for i in mini(COUNT, saved.size()):
					if ids.has(saved[i]):
						continue
					if (saved[i] is int and saved[i] > 0) or (saved[i] is String and not saved[i].is_empty()):
						ids[i] = saved[i]
			var away: Variant = config.get_value(_hero, "away", {})
			if away is Dictionary:
				for i in COUNT:
					var id: Variant = away.get(i)
					if is_same(ids[i], 0) and i != _refill and id is int and id > 0 and not ids.has(id):
						_away[i] = id
		else:
			# A few useful, familiar items to start. Leave room for the player.
			var meal := ItemActions.supply(state, "food")
			if not meal.is_empty() and not ItemText.is_worn(meal):
				ids[0] = int(meal.objectId)
			for role in ["alternate", "quiver", "tool", "wand"]:
				for item in state.inventory:
					var id := int(item.get("objectId", 0))
					if id <= 0 or ids.has(id):
						continue
					var mask := int(item.get("wornMask", 0))
					var cls := str(item.get("publicClass", ""))
					if (role == "alternate" and mask & 0x400) or (role == "quiver" and mask & 0x200) \
							or (role == cls and not ItemText.is_worn(item)):
						ids[ids.find(0)] = id
						break
				if ids.count(0) <= 1:
					break
			_save()
		changed.emit()
	# Some equipment changes send several snapshots in one operation.
	# Prune only at a stable prompt, never mid-transfer.
	var edited := false
	if _shot_id != 0 and find_item(_shot_id).is_empty() and ItemText.equipped(state, 0x200).is_empty():
		_refill = ids.find(_shot_id)
		quiver_empty.emit()
	_shot_id = 0
	for i in COUNT:
		if ids[i] is int and ids[i] != 0 and item_at(i).is_empty():
			if i != _refill:
				_away[i] = ids[i]
			ids[i] = 0
			edited = true
		elif _away.has(i) and not find_item(_away[i]).is_empty():
			if is_same(ids[i], 0) and not ids.has(_away[i]):
				ids[i] = _away[i]
			_away.erase(i)
			edited = true
	# After spending a pinned stack, NetHack may ready a recovered arrow
	# under a different object ID. Restore Fire in the same empty slot.
	# Never auto-equip, duplicate a pin or replace the player's edits.
	if _refill >= 0 and _refill < COUNT:
		var ammo := int(ItemText.equipped(state, 0x200).get("objectId", 0))
		if ammo > 0:
			if is_same(ids[_refill], 0) and not ids.has(ammo):
				ids[_refill] = ammo
			_refill = -1
			edited = true
	if edited:
		_save()
		changed.emit()


func _on_inventory() -> void:
	changed.emit()


func assign(index: int, id: int) -> void:
	if id == 0 or not find_item(id).is_empty():
		_assign(index, id)


func pin_spell(index: int, spell: String) -> void:
	if spell != "":
		_assign(index, spell)


func _assign(index: int, id: Variant) -> void:
	if index < 0 or index >= COUNT or is_same(ids[index], id):
		return
	_away.erase(index)
	if index == _refill:
		_refill = -1
	var previous := ids.find(id)
	if not is_same(id, 0) and previous >= 0:
		ids[previous] = ids[index]
	ids[index] = id
	_save()
	changed.emit()


func _save() -> void:
	if _hero == "":
		return
	var config := ConfigFile.new()
	var err := config.load(PATH)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		return
	config.set_value(_hero, "slots", Array(ids))
	config.set_value(_hero, "refill", _refill)
	config.set_value(_hero, "away", _away)
	var pinned_costs := {}
	for id in ids:
		if id is String and spell_cost(id) > 0:
			pinned_costs[id] = spell_cost(id)
	config.set_value(_hero, "spell_costs", pinned_costs)
	if config.save(PATH) != OK:
		push_warning("Could not save quick items.")


## Swap is pinned to a particular weapon, but the result is always
## the current alternate weapon, including after the first swap.
func swap_target(action: Dictionary) -> Dictionary:
	return ItemText.equipped(state, 0x400) if action.get("id") == "swap" else {}


## A shortcut says which action a click will use. Keep the longer
## wording and the item's full name in its tooltip.
static func verb(action: Dictionary) -> String:
	var names := {"swap": "Swap", "quiver": "Ready", "ready-ammo": "Ready", "unquiver": "Empty", "takeoff": "Remove",
		"puton": "Put on", "remove": "Remove", "throw": "Throw", "zap": "Zap", "flip": "Flip",
		"fire": "Fire", "wield": "Wield", "lookup": "Inspect", "unwield": "Stow", "pay": "Pay", "eat": "Eat"}
	if action.get("id") == "apply":
		var text := str(action.label)
		if text == "Light / snuff":
			return "Lamp"
		if text == "Snuff out":
			return "Snuff"
		if text == "Write with":
			return "Write"
		if text.length() > 7:
			return "Use"
	return str(names.get(action.get("id", ""), action.get("label", "")))
