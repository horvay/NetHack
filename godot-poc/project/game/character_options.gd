class_name CharacterOptions
extends RefCounted
## NetHack's legal role/race/gender/alignment combinations and the words
## the creation screen uses to describe them.

const ROLES := {
	"Arc": {"label": "Archeologist", "races": ["Hum", "Dwa", "Gno"], "genders": ["Mal", "Fem"], "aligns": ["Law", "Neu"],
		"gear": ["bullwhip", "pick-axe"],
		"blurb": "Dig through rock and test gemstones.", "difficulty": "Moderate"},
	"Bar": {"label": "Barbarian", "races": ["Hum", "Orc"], "genders": ["Mal", "Fem"], "aligns": ["Neu", "Cha"],
		"gear": ["two-handed-sword", "battle-axe"],
		"blurb": "Hit hard and resist poison.", "difficulty": "Easy"},
	"Cav": {"label": "Caveman", "races": ["Hum", "Dwa", "Gno"], "genders": ["Mal", "Fem"], "aligns": ["Law", "Neu"],
		"gear": ["club", "sling"],
		"blurb": "Sling stones from afar and club foes up close.", "difficulty": "Moderate"},
	"Hea": {"label": "Healer", "races": ["Hum", "Gno"], "genders": ["Mal", "Fem"], "aligns": ["Neu"],
		"gear": ["scalpel", "stethoscope"],
		"blurb": "Heal wounds with spells and potions.", "difficulty": "Hard"},
	"Kni": {"label": "Knight", "races": ["Hum"], "genders": ["Mal", "Fem"], "aligns": ["Law"],
		"gear": ["long-sword", "lance"],
		"blurb": "Ride a pony and joust with a lance.", "difficulty": "Moderate"},
	"Mon": {"label": "Monk", "races": ["Hum"], "genders": ["Mal", "Fem"], "aligns": ["Law", "Neu", "Cha"],
		"gear": ["leather-gloves", "robe"],
		"blurb": "Fight barehanded and cast spells.", "difficulty": "Easy"},
	"Pri": {"label": "Priest", "races": ["Hum", "Elf"], "genders": ["Mal", "Fem"], "aligns": ["Law", "Neu", "Cha"],
		"gear": ["mace", "small-shield"],
		"blurb": "Spot blessed and cursed items at a glance.", "difficulty": "Moderate"},
	"Ran": {"label": "Ranger", "races": ["Hum", "Elf", "Gno", "Orc"], "genders": ["Mal", "Fem"], "aligns": ["Neu", "Cha"],
		"gear": ["bow", "dagger"],
		"blurb": "Shoot from afar. Use a dagger up close.", "difficulty": "Moderate"},
	"Rog": {"label": "Rogue", "races": ["Hum", "Orc"], "genders": ["Mal", "Fem"], "aligns": ["Cha"],
		"gear": ["dagger", "lock-pick"],
		"blurb": "Throw daggers and pick locks.", "difficulty": "Moderate"},
	"Sam": {"label": "Samurai", "races": ["Hum"], "genders": ["Mal", "Fem"], "aligns": ["Law"],
		"gear": ["katana", "yumi"],
		"blurb": "Switch between swordplay and archery.", "difficulty": "Easy"},
	"Tou": {"label": "Tourist", "races": ["Hum"], "genders": ["Mal", "Fem"], "aligns": ["Neu"],
		"gear": ["dart", "expensive-camera"],
		"blurb": "Blind foes with a flash and throw darts.", "difficulty": "Very hard"},
	"Val": {"label": "Valkyrie", "races": ["Hum", "Dwa"], "genders": ["Fem"], "aligns": ["Law", "Neu"],
		"gear": ["spear", "small-shield"],
		"blurb": "Move quietly and resist the cold.", "difficulty": "Easiest"},
	"Wiz": {"label": "Wizard", "races": ["Hum", "Elf", "Gno", "Orc"], "genders": ["Mal", "Fem"], "aligns": ["Neu", "Cha"],
		"gear": ["quarterstaff", "magic-marker"],
		"blurb": "Cast force bolt from a distance.", "difficulty": "Moderate"},
}
const RACES := {
	"Hum": {"label": "Human", "trait": "Humans can choose any alignment their role allows.", "aligns": ["Law", "Neu", "Cha"]},
	"Dwa": {"label": "Dwarf", "trait": "Dwarves see warm creatures in the dark and start Lawful.", "aligns": ["Law"]},
	"Elf": {"label": "Elf", "trait": "Elves see warm creatures in the dark and resist sleep at level 4.", "aligns": ["Cha"]},
	"Gno": {"label": "Gnome", "trait": "Gnomes see warm creatures in the dark and start Neutral.", "aligns": ["Neu"]},
	"Orc": {"label": "Orc", "trait": "Orcs resist poison and see warm creatures in the dark.", "aligns": ["Cha"]},
}
const GENDERS := {"Mal": "Male", "Fem": "Female"}
const ALIGNS := {"Law": "Lawful", "Neu": "Neutral", "Cha": "Chaotic"}
const ROLE_ORDER := ["Val", "Sam", "Bar", "Mon", "Kni", "Pri", "Wiz", "Ran", "Rog", "Arc", "Cav", "Hea", "Tou"]

const NAMES_FEM := ["Brunhild", "Sigrun", "Astrid", "Isolde", "Morwen", "Elspeth", "Rowan", "Ysolde", "Kestrel", "Thora", "Anwen", "Liriel"]
const NAMES_MAL := ["Aldric", "Bram", "Corwin", "Doran", "Eamon", "Fenris", "Gareth", "Hallam", "Ivor", "Joren", "Kael", "Torvald"]


## Two signature items from u_init.c, including inv_subs. The Barbarian
## rolls one of two heavy weapons when the engine starts the game.
static func starting_gear(hero: Dictionary) -> Array:
	var gear: Array = ROLES[hero.role].gear.duplicate()
	for i in gear.size():
		match hero.race:
			"Dwa":
				if gear[i] == "spear":
					gear[i] = "dwarvish-spear"
			"Gno":
				if gear[i] == "bow":
					gear[i] = "crossbow"
			"Elf", "Orc":
				if gear[i] in ["bow", "dagger"]:
					gear[i] = ("elven-" if hero.race == "Elf" else "orcish-") + gear[i]
	return gear


static func races_for(role: String) -> Array:
	var result := []
	for race in ROLES[role].races:
		if not aligns_for(role, race).is_empty():
			result.append(race)
	return result


static func aligns_for(role: String, race: String) -> Array:
	var result := []
	for align in ROLES[role].aligns:
		if RACES[race].aligns.has(align):
			result.append(align)
	return result


static func genders_for(role: String) -> Array:
	return ROLES[role].genders


## Fixes up a selection so every field is legal, keeping what it can.
static func normalize(selection: Dictionary) -> Dictionary:
	var role: String = selection.get("role", "Val")
	if not ROLES.has(role):
		role = "Val"
	var races := races_for(role)
	var race: String = selection.get("race", races[0])
	if not races.has(race):
		race = races[0]
	var genders := genders_for(role)
	var gender: String = selection.get("gender", genders[0])
	if not genders.has(gender):
		gender = genders[0]
	var aligns := aligns_for(role, race)
	var align: String = selection.get("align", aligns[0])
	if not aligns.has(align):
		align = aligns[0]
	return {"role": role, "race": race, "gender": gender, "align": align, "name": selection.get("name", "")}


static func spec(selection: Dictionary) -> String:
	return "%s-%s-%s-%s-%s" % [selection.name, selection.role, selection.race, selection.gender, selection.align]


static func random_name(gender: String) -> String:
	var pool: Array = NAMES_FEM if gender == "Fem" else NAMES_MAL
	return pool[randi() % pool.size()]


static func describe(selection: Dictionary) -> String:
	return "%s %s %s %s" % [ALIGNS[selection.align], GENDERS[selection.gender].to_lower(), RACES[selection.race].label.to_lower(), ROLES[selection.role].label]
