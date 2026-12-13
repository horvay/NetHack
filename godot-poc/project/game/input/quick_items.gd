class_name QuickItems
extends RefCounted
## Shortcuts refer to NetHack object ids, never inventory letters. Reassigning
## a letter, losing an object or starting another run cannot retarget a click.

signal changed

const COUNT := 5
const PATH := "user://quick-items.cfg"
var state: GameState
var ids: Array[int] = []
var last_used := 0
var _hero := ""


func setup(game_state: GameState) -> void:
	state = game_state
	ids.resize(COUNT)
	ids.fill(0)
	state.request_changed.connect(_at_prompt)
	state.inventory_changed.connect(_on_inventory)


func item_at(index: int) -> Dictionary:
	return find_item(ids[index])


func find_item(id: int) -> Dictionary:
	if id > 0:
		for item in state.inventory:
			if int(item.get("objectId", 0)) == id:
				return item
	return {}


func _at_prompt(request: Dictionary) -> void:
	if request.get("kind") != "command":
		return
	if _hero == "":
		_hero = str(state.character.get("name", ""))
		if _hero == "":
			return
		var config := ConfigFile.new()
		if state.restored and config.load(PATH) == OK and config.has_section_key(_hero, "slots"):
			var saved: Variant = config.get_value(_hero, "slots", [])
			if saved is Array:
				for i in mini(COUNT, saved.size()):
					if saved[i] is int and saved[i] > 0 and not ids.has(saved[i]):
						ids[i] = saved[i]
		else:
			# A few useful, familiar items to start. Leave room for the player.
			for role in ["food", "alternate", "quiver", "tool", "wand"]:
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
	var removed := false
	for i in COUNT:
		if ids[i] != 0 and item_at(i).is_empty():
			ids[i] = 0
			removed = true
	if removed:
		_save()
		changed.emit()


func _on_inventory() -> void:
	changed.emit()


func assign(index: int, id: int) -> void:
	if index < 0 or index >= COUNT or ids[index] == id or (id != 0 and find_item(id).is_empty()):
		return
	var previous := ids.find(id)
	if id != 0 and previous >= 0:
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
	if config.save(PATH) != OK:
		push_warning("Could not save quick items.")


## A shortcut always says which action a click will use. Keep the long
## wording and the item's full name in its tooltip.
static func verb(action: Dictionary) -> String:
	var names := {"swap": "Swap", "quiver": "Ready", "unquiver": "Empty", "takeoff": "Remove",
		"puton": "Put on", "remove": "Remove", "throw": "Throw", "zap": "Zap", "flip": "Flip",
		"wield": "Wield", "lookup": "Inspect", "unwield": "Stow", "pay": "Pay", "eat": "Eat"}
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
