class_name ItemActions
extends RefCounted
## What the hero can do with an inventory item, as classic NetHack keys
## (command letter + the item's letter). The first action is the primary
## one (double-click / Enter). NetHack still decides whether it works.
##
## Each action: {id, label, keys, danger ("", "caution", "serious"),
## needs_count (bool), equipment (Dictionary for a typed equipment-change)}.

const RING_SLOTS := ["ring.left", "ring.right"]


## Always offer an aim preview for unknown wands. Pass the chosen
## direction to NetHack only if it actually asks for one.
static func undirected_wand(item: Dictionary) -> bool:
	return item.get("publicClass") == "wand" and item.get("semanticKnown") == true \
			and item.get("semanticName") in ["light", "secret door detection", "enlightenment", "create monster", "wishing", "stasis"]


## Give all unidentified amulets the same warning. Equipping a
## particular appearance must never hint at its hidden effect.
static func amulet_risk(item: Dictionary) -> bool:
	return item.get("publicClass") == "amulet" and (item.get("semanticKnown") != true \
			or item.get("semanticName", "") in ["strangulation", "amulet of strangulation"])


## With fireassist the engine can spend a turn swapping weapons before
## asking for a direction. State the equip cost, not a guaranteed total.
static func launcher_cost(ammo: Dictionary, state: GameState) -> String:
	if (int(ammo.get("wornMask", 0)) & 0x200) == 0 or state == null:
		return ""
	var held := launcher(ItemText.equipped(state, 0x100))
	if held != "" and _fits_launcher(held, ammo):
		return ""
	var in_pack := ""
	for item in state.inventory:
		if item.get("publicClass") != "weapon":
			continue
		var kind := launcher(item)
		if kind == "" or not _fits_launcher(kind, ammo):
			continue
		if int(item.get("wornMask", 0)) & 0x400:
			return "%s stowed · 1 turn to equip" % ItemText.sentence(kind)
		in_pack = "%s in pack · Equipping takes time" % ItemText.sentence(kind)
	return in_pack


static func may_fire_several(ammo: Dictionary) -> bool:
	return int(ammo.get("quantity", 1)) > 1 and ammo.get("publicClass") in ["weapon", "gem"]


static func for_item(item: Dictionary, state: GameState) -> Array[Dictionary]:
	var actions: Array[Dictionary] = []
	var sel := char(int(item.get("selector", 0)))
	var tokens: Array = item.get("actionAffordances", [])
	var cls := str(item.get("publicClass", "other"))
	var text := ItemText.display_name(item).to_lower()
	var worn := ItemText.is_worn(item)
	var note := ItemText.state_note(item).to_lower()
	var has := func(token: String) -> bool: return tokens.has(token)
	var mask := int(item.get("wornMask", 0))
	var add := func(id: String, label: String, keys: String, danger := "", extra := {}) -> void:
		# Once equipped, an item keeps its uses (a wielded lamp is still
		# applied and rubbed, a worn T-shirt read), minus putting it where
		# it already is; and no action twice.
		if worn and id in ["wield", "wear", "puton"]:
			return
		if mask & 0x200 and id == "quiver":
			return
		if actions.any(func(a: Dictionary) -> bool: return a.id == id):
			return
		var action := {"id": id, "label": label, "keys": keys, "danger": danger}
		action.merge(extra)
		actions.append(action)

	var offer_fire := func(ammo: Dictionary) -> void:
		var several := may_fire_several(ammo)
		add.call("fire", "Fire  ·  May use several" if several else "Fire", "f")
		if several:
			add.call("fire-one", "Fire one", "")

	var pair_action := func() -> void:
		if has.call("tryTwoWeapons"):
			add.call("pair", "Use both weapons", "X")
		elif has.call("usingTwoWeapons"):
			add.call("unpair", "Use main weapon only", "X")

	var kind := launcher(item) if cls == "weapon" else ""
	var throw_label := "Throw " + kind + "…" if kind != "" else "Throw…"
	if worn:
		if mask & 0x200:
			offer_fire.call(item)
			add.call("unquiver", "Empty quiver", "Q-")
		elif mask & 0x400:
			add.call("swap", "Swap hands" if ItemText.in_off_hand(item) else "Swap to this weapon", "x")
			pair_action.call()
			add.call("throw", throw_label, "t" + sel)
		elif mask & 0x100:
			# Keep the existing swap shortcut when there is an alternate.
			var has_alternate := state != null and state.inventory.any(func(i: Dictionary) -> bool: return int(i.get("wornMask", 0)) & 0x400)
			if has_alternate:
				add.call("swap", "Swap weapons", "x")
				pair_action.call()
			# Throwing the launcher itself is a separate, explicit action.
			# A pinned swap still swaps weapons in both directions.
			if kind != "" and state != null:
				var ammo := ItemText.equipped(state, 0x200)
				if _fits_launcher(kind, ammo):
					offer_fire.call(ammo)
				else:
					var label := "Choose quiver item…" if ammunition(item, state).empty else "Choose ammo…"
					add.call("ready-ammo", label, "Q")
			add.call("throw", throw_label, "t" + sel)
			add.call("unwield", "Put away (bare hands)", "w-")
		elif cls in ["ring", "amulet"] or text.contains("blindfold") or text.contains("lenses") or text.contains("towel"):
			add.call("remove", "Remove", "R" + sel)
		else:
			add.call("takeoff", "Take off", "T" + sel)
	# What the item does, equipped or not.
	match cls:
		"weapon":
			if not worn and prefers_quiver(item):
				add.call("quiver", "Ready in quiver", "Q" + sel)
			add.call("wield", "Wield", "w" + sel)
			if _is_missile(text):
				add.call("quiver", "Ready in quiver", "Q" + sel)
			add.call("throw", throw_label, "t" + sel)
		"armor":
			add.call("wear", "Wear", "W" + sel, "", {"equipment": {"action": "wearArmor"}})
		"food":
			var warning := food_warning(state, text)
			var tin := str(item.get("semanticName", "")) == "tin" or ItemText.card_name(item).to_lower().begins_with("tin ")
			add.call("eat", "Open and eat" if tin else "Eat", "e" + sel, "caution" if warning != "" else "",
					{"food": ItemText.card_name(item), "food_warning": warning})
		"potion":
			add.call("quaff", "Drink", "q" + sel)
			add.call("throw", "Throw…", "t" + sel)
			add.call("dip", "Dip it into…", "#dip\n" + sel)
		"scroll":
			add.call("read", "Read", "r" + sel)
		"spellbook":
			add.call("study", "Study", "r" + sel)
		"wand":
			add.call("zap", "Zap  ·  Costs 1 charge" if undirected_wand(item) else "Zap…", "z" + sel)
			add.call("engrave", "Engrave with it", "E" + sel)
		"ring":
			add.call("puton", "Put on", "P" + sel)
		"amulet":
			add.call("puton", "Put on", "P" + sel, "serious" if amulet_risk(item) else "")
		"tool":
			add.call("apply", _apply_label(text), "a" + sel)
			if text.contains("blindfold") or text.contains("lenses") or text.contains("towel"):
				add.call("puton", "Put on", "P" + sel)
			if _is_rubbable(text):
				add.call("rub", "Rub", "#rub\n" + sel, "caution" if text.contains("stone") else "")
		"gem":
			add.call("quiver", "Ready as sling ammo", "Q" + sel)
			add.call("throw", "Throw…", "t" + sel)
			if _is_rubbable(text):
				add.call("rub", "Rub", "#rub\n" + sel, "caution")
		"coin":
			add.call("flip", "Flip a coin", "a" + sel)
	if cls not in ["wand", "coin"] and has.call("apply") and not actions.any(func(a: Dictionary) -> bool: return a.id == "apply"):
		add.call("apply", _apply_label(text), "a" + sel)
	if (has.call("read") or text.contains("t-shirt") or text.contains("hawaiian shirt") or text.contains("apron")) and not actions.any(func(a: Dictionary) -> bool: return a.id in ["read", "study"]):
		add.call("read", "Read", "r" + sel)
	if has.call("wield") and cls != "weapon":
		add.call("wield", "Hold in hands", "w" + sel)
	if text.contains("unpaid") or text.contains("for sale"):
		actions.push_front({"id": "pay", "label": "Pay for it", "keys": "p", "danger": ""})
	if _is_invokable(text):
		add.call("invoke", "Invoke its power", "V" + sel, "caution")
	if state and _on_altar(state) and (cls == "food" and text.contains("corpse") or text.contains("amulet of yendor")):
		add.call("offer", "Offer on the altar", "#offer\n" + sel, "caution")
	# Weapons in hand or quiver can be dropped too; worn armor can't.
	if not worn or int(item.get("wornMask", 0)) & (0x100 | 0x200 | 0x400):
		var quantity := int(item.get("quantity", 1))
		add.call("drop", "Drop", "d" + sel, "", {"needs_count": quantity > 1, "quantity": quantity})
	if cls == "wand":
		add.call("break", "Break it (dangerous)", "a" + sel, "serious")
	# Engraving works with blades, rings, gems and tools too (scratching).
	if cls in ["weapon", "ring", "gem", "tool"] and not worn:
		add.call("engrave", "Engrave with it…", "E" + sel)
	add.call("lookup", "Read lore", "/", "", {"answers": ["i", sel]})
	add.call("name", "Name this item…", "#name\ni" + sel)
	add.call("call", "Call this kind of item…", "#name\no" + sel)
	add.call("adjust", "Move to another letter…", "#adjust\n" + sel)
	# A wielded tool (a lamp, a pick-axe) is in hand to be used: its use is
	# the primary action, not throwing it.
	if mask & 0x100 and cls != "weapon":
		for i in actions.size():
			if actions[i].id == "apply":
				actions.push_front(actions.pop_at(i))
				break
	return actions


static func primary(item: Dictionary, state: GameState) -> Dictionary:
	var actions := for_item(item, state)
	return actions[0] if not actions.is_empty() else {}


static func launcher(item: Dictionary) -> String:
	var name := ItemText.card_name(item).to_lower().get_slice(" named ", 0).get_slice(" called ", 0)
	var kind := str(name.split(" ")[-1])
	return kind if kind in ["bow", "crossbow", "sling", "yumi"] else ""


## Only ammunition in the open pack can be selected by letter.
## Use the same public appearances as the launcher actions.
static func ammunition(weapon: Dictionary, state: GameState) -> Dictionary:
	if weapon.get("publicClass") != "weapon":
		return {}
	var kind := launcher(weapon)
	if kind.is_empty():
		return {}
	var noun := "bolts" if kind == "crossbow" else "stones or gems" if kind == "sling" else "arrows"
	var icon := "crossbow-bolt" if kind == "crossbow" else "rock" if kind == "sling" else "arrow"
	var ready := 0
	var spare := 0
	for item: Dictionary in state.inventory:
		if _fits_launcher(kind, item):
			if int(item.get("wornMask", 0)) & 0x200:
				ready += int(item.quantity)
			else:
				spare += int(item.quantity)
	var text := ItemText.sentence(noun) + "  ·  "
	if ready:
		text += "%d ready" % ready
		if spare:
			text += "  ·  %d spare" % spare
	elif spare:
		text += "%d in pack" % spare
	else:
		text = "No " + noun + " in pack"
	return {"kind": kind, "icon": icon, "text": text, "empty": ready + spare == 0}


## The ready prompt fills the quiver, without taking a shot.
## Fireassist can switch weapons for ammunition that fits another launcher.
static func projectile_method(kind: String, ammo: Dictionary, firing: bool) -> String:
	if _fits_launcher(kind, ammo):
		return "Shoot" if firing else "Fits"
	if not firing:
		return "Other"
	for alternative in ["bow", "crossbow", "sling"]:
		if _fits_launcher(alternative, ammo):
			return "Other ammo"
	return "Throw"


## Match public appearances only. Never offer to fire the player's
## dagger just because it happens to be in the quiver.
static func _fits_launcher(kind: String, ammo: Dictionary) -> bool:
	if ammo.is_empty():
		return false
	if kind == "sling":
		return ammo.get("publicClass") == "gem"
	if ammo.get("publicClass") != "weapon":
		return false
	var name := ItemText.card_name(ammo).to_lower().get_slice(" named ", 0).get_slice(" called ", 0)
	var head := str(name.split(" ")[-1])
	return head in ["bolt", "bolts"] if kind == "crossbow" else head in ["arrow", "arrows", "ya"]


static func prefers_quiver(item: Dictionary) -> bool:
	if "quiver" in item.get("equipmentSlots", []):
		return true
	return RegEx.create_from_string("(?i)\\b(arrows?|bolts?|darts?|shuriken|throwing stars?|boomerangs?|ya|rocks?|flint stones?)\\b").search(ItemText.display_name(item)) != null


static func _is_missile(text: String) -> bool:
	for word in ["arrow", "dart", "dagger", "knife", "shuriken", "spear", "javelin", "bolt", "rock", "boomerang", "pebble"]:
		if text.contains(word):
			return true
	return false


## Jump to familiar provisions or an identified healing potion. Never
## rank a bottle by its hidden identity or a name given by the player.
static func supply(state: GameState, kind: String) -> Dictionary:
	for item in state.inventory:
		if item.get("semanticKnown") != true or ItemText.unpaid(item) or ItemText.beatitude(item) == "cursed":
			continue
		var name := str(item.get("semanticName", ""))
		if kind == "healing" and item.get("publicClass") == "potion" and name in ["healing", "extra healing", "full healing"]:
			return item
		if kind == "food" and item.get("publicClass") == "food" and name in ["food ration", "cram ration", "K-ration", "C-ration", "lembas wafer", "apple", "orange", "carrot", "pear", "banana", "melon", "pancake", "cream pie", "fortune cookie"]:
			return item
	return {}


## Shared by the native floor question and the pack. Only use what the
## player sees, without predicting the actual effects of this meal.
static func food_warning(state: GameState, text: String) -> String:
	if state != null and state.status.hunger() == "Satiated":
		return "You’re already full. Eating more can make you choke."
	text = text.to_lower().get_slice(" named ", 0).get_slice(" called ", 0)
	if "corpse" in text:
		return "The meat may be poisonous or spoiled."
	if "egg" in text:
		return "Old eggs can make you sick."
	if "glob" in text:
		return "Eating a glob can be dangerous."
	if "cursed " in text and not "uncursed " in text:
		return "This food is cursed."
	return ""


static func _is_rubbable(text: String) -> bool:
	for word in ["lamp", "lantern", "gray stone", "grey stone", "luckstone", "loadstone", "touchstone", "flint"]:
		if text.contains(word):
			return true
	return false


static func _is_invokable(text: String) -> bool:
	for word in ["amulet of yendor", "crystal ball", "bell of opening", "candelabrum", "book of the dead", "orb of", "eye of the aethiopica", "sceptre of might", "mitre of holiness", "magic mirror", "platinum yendorian", "master key", "eyes of the overworld", "heart of ahriman", "longbow of diana", "tsurugi of muramasa", "staff of aesculapius"]:
		if text.contains(word):
			return true
	return false


static func _apply_label(text: String) -> String:
	var table := [
		["coin", "Flip it"], ["cream pie", "Smear on your face"], ["bullwhip", "Lash"], ["grappling hook", "Grapple"],
		["bag", "Open"], ["sack", "Open"], ["box", "Open"], ["chest", "Open"], ["key", "Unlock / lock"],
		["lock pick", "Pick a lock"], ["credit card", "Pick a lock"], ["tinning kit", "Tin a corpse"],
		["whistle", "Blow"], ["stethoscope", "Listen"], ["mirror", "Look into"], ["candle", "Light / snuff"],
		["lamp", "Snuff out" if text.contains("(lit)") else "Light"], ["lantern", "Snuff out" if text.contains("(lit)") else "Light"], ["camera", "Take a photo"], ["towel", "Wipe yourself"],
		["crystal ball", "Peer into"], ["magic marker", "Write with"], ["figurine", "Set down"], ["unicorn horn", "Use the horn"],
		["horn", "Play"], ["flute", "Play"], ["harp", "Play"], ["drum", "Play"], ["bugle", "Play"], ["bear trap", "Set the trap"],
		["land mine", "Set the trap"], ["pick-axe", "Dig"], ["mattock", "Dig"], ["saddle", "Saddle a steed"], ["leash", "Leash a pet"],
		["blindfold", "Put on / remove"], ["oil", "Light / snuff"], ["bell", "Ring"],
	]
	for pair in table:
		if text.contains(pair[0]):
			return pair[1]
	return "Use"


static func _on_altar(state: GameState) -> bool:
	var info := Terrain.classify(state.map.cell(state.map.hero))
	return info.cmap == 33
