class_name MusicDirector
extends Node
## The game's music (MiniMax Music 3 pieces, godot-poc/tools/music):
##   - a theme for each part of the dungeon (the Mines, Minetown, Sokoban,
##     the Oracle, Medusa, the Castle, Gehennom, the quest home of each role,
##     the Planes...), a calm take while exploring and a tense one while
##     hostiles are close, crossfaded;
##   - shops, temples and throne rooms (rooms NetHack announces on entry)
##     have their own themes while it's calm;
##   - short stingers: level up, a prayer answered, an artifact in the pack,
##     a new branch, death, ascension;
##   - the title screen, the tombstone and the ascension have their pieces;
##   - the music ducks under NetHack's windows and questions and fades in.
## Every theme is a whole piece with an opening and an ending; when one ends
## another take of it follows, crossfaded, and a new level that keeps the
## theme switches to another take at random. A track with no music yet falls
## back to the area's, then the dungeon's.

const MANIFEST := "res://assets/music/music.json"
## Where "Reject this take" lists takes for tools/music/generate.py --replace
## (in the repo checkout only).
const REJECTED := "res://../../asset-generation/outputs/music/rejected.txt"
const FADE := 3.0
const DUCK_DB := -8.0
const STINGER_DUCK_DB := -12.0
## How long it stays tense after the last hostile left sight (s).
const CALM_AFTER := 7.0
const TENSE_RANGE := 6
const ARTIFACTS := ["Excalibur", "Stormbringer", "Mjollnir", "Cleaver", "Grimtooth", "Orcrist", "Sting", "Magicbane",
	"Frost Brand", "Fire Brand", "Dragonbane", "Demonbane", "Werebane", "Grayswandir", "Giantslayer", "Ogresmasher",
	"Trollsbane", "Vorpal Blade", "Snickersnee", "Sunsword", "Orb of Detection", "Heart of Ahriman", "Sceptre of Might",
	"Palantir of Westernesse", "Staff of Aesculapius", "Magic Mirror of Merlin", "Eyes of the Overworld",
	"Mitre of Holiness", "Longbow of Diana", "Master Key of Thievery", "Tsurugi of Muramasa",
	"Platinum Yendorian Express Card", "Orb of Fate", "Eye of the Aethiopica"]
const QUEST_ROLES := {"Arc": "arc", "Bar": "bar", "Cav": "cav", "Hea": "hea", "Kni": "kni", "Mon": "mon", "Pri": "pri",
	"Ran": "ran", "Rog": "rog", "Sam": "sam", "Tou": "tou", "Val": "val", "Wiz": "wiz"}

var settings: Settings
## Track id -> its takes (res:// paths).
var library: Dictionary = {}
## The track asked for, and the one playing (after fallbacks); "" for none.
var wanted := ""
var current := ""
## Stingers played this run, in order (tests and diagnostics).
var stingers: Array[String] = []
var tense := false
## The take of `current` playing (res:// path), "" for none.
var take_path := ""
## rejected.txt (tests point it elsewhere).
var rejected_path := REJECTED

## A take started (a track id and its res:// path).
signal take_started(track: String, path: String)

var _players: Array[AudioStreamPlayer] = []
var _active := 0
var _stinger: AudioStreamPlayer
var _take := {}
var _duck_db := 0.0
var _stinger_until := 0.0
var _screen: GameScreen
var _last_hostile := -1000.0
var _branches_seen := {}
var _artifacts_seen := {}
var _praying := 0
## The level the music last played on (branch and depth), "" before any.
var _level_key := ""
## The pack seen once (a continued game may start with an artifact).
var _inventory_known := false
var _rules: Array = []
## MP3 (relative to assets/music) -> its raw WAV stem.
var _sources: Dictionary = {}
var _prayer_answered := RegEx.create_from_string("(?i)is well-pleased|is pleased|is satisfied|hopeful feeling|reconciliation|you feel much better|shimmering light|golden glow")


func _ready() -> void:
	name = "MusicDirector"
	_ensure_bus()
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.tree_exiting.connect(player.stop)
		player.bus = "Music"
		player.volume_db = -80.0
		player.finished.connect(_on_finished.bind(player))
		add_child(player)
		_players.append(player)
	_stinger = AudioStreamPlayer.new()
	_stinger.tree_exiting.connect(_stinger.stop)
	_stinger.bus = "Music"
	add_child(_stinger)
	var file := FileAccess.open(MANIFEST, FileAccess.READ)
	if file:
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			library = (parsed as Dictionary).get("tracks", {})
			_sources = (parsed as Dictionary).get("sources", {})
	_rules = [
		[RegEx.create_from_string("(?i)welcome to experience level"), "sting-levelup"],
		[RegEx.create_from_string("(?i)^you die\\.\\.\\."), "sting-death"],
	]
	apply_settings()


func _ensure_bus() -> void:
	if AudioServer.get_bus_index("Music") >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, "Music")
	AudioServer.set_bus_send(index, "Master")


func apply_settings() -> void:
	var index := AudioServer.get_bus_index("Music")
	var volume := settings.music_volume if settings else 0.6
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(index, volume <= 0.0)


## Plays a track (crossfading from whatever plays); "" fades the music out.
func play(id: String) -> void:
	wanted = id
	var resolved := _resolve(id)
	if resolved == current:
		return
	current = resolved
	_crossfade()


func _crossfade() -> void:
	_fade(_players[_active], -80.0, FADE, true)
	take_path = ""
	if current == "":
		take_started.emit("", "")
		return
	_active = 1 - _active
	_start(_players[_active], current, FADE)


## The playing take's WAV stem (as in rejected.txt), "" for none.
func take_stem() -> String:
	return str(_sources.get(take_path.trim_prefix("res://assets/music/"), ""))


## Whether this checkout can list rejected takes for regeneration.
func can_reject() -> bool:
	return DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(rejected_path).get_base_dir())


## Lists the playing take in rejected.txt (generate.py --replace makes a new
## one) and plays another take of the track instead. Returns its stem.
func reject_take() -> String:
	var stem := take_stem()
	if stem == "" or not can_reject():
		return ""
	var path := ProjectSettings.globalize_path(rejected_path)
	var file := FileAccess.open(path, FileAccess.READ_WRITE) if FileAccess.file_exists(path) else FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return ""
	file.seek_end()
	file.store_line(stem)
	file.close()
	print("Music: rejected %s" % stem)
	var takes: Array = library.get(current, [])
	takes.erase(take_path.trim_prefix("res://assets/music/"))
	if takes.is_empty():
		library.erase(current)
	_take.erase(current)
	current = _resolve(wanted)
	_crossfade()
	return stem


## A short cue over the music, which ducks under it.
func sting(id: String) -> void:
	stingers.append(id)
	var path := _pick(id)
	if path == "":
		return
	_stinger.stream = load(path)
	_stinger.volume_db = 0.0
	_stinger.play()
	_stinger_until = Time.get_ticks_msec() / 1000.0 + _stinger.stream.get_length()


## The track for a game screen, kept up to date as the hero goes.
func follow(screen: GameScreen) -> void:
	_screen = screen
	_branches_seen.clear()
	_artifacts_seen.clear()
	_inventory_known = false
	_last_hostile = -1000.0
	tense = false
	_level_key = ""
	screen.state.message_added.connect(_on_message)
	screen.state.level_changed.connect(_on_level)
	screen.state.inventory_changed.connect(_on_inventory)
	_update()


func unfollow() -> void:
	_screen = null


func _process(_delta: float) -> void:
	if is_instance_valid(_screen):
		_update()
	elif _screen != null:
		_screen = null
	# Duck under NetHack's windows and questions, and under a stinger.
	var duck := 0.0
	# Not under Settings: the music's volume is set there.
	if is_instance_valid(_screen) and _screen.dialogs.active != null and not _screen.dialogs.active is SettingsScreen:
		duck = DUCK_DB
	if Time.get_ticks_msec() / 1000.0 < _stinger_until:
		duck = STINGER_DUCK_DB
	_duck_db = move_toward(_duck_db, duck, _delta * 20.0)
	var bus := AudioServer.get_bus_index("Music")
	var volume := settings.music_volume if settings else 0.6
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)) + _duck_db)
	AudioServer.set_bus_mute(bus, volume <= 0.0)


func _update() -> void:
	var state := _screen.state
	if state.ending or state.ended:
		return
	if _branches_seen.is_empty() and state.map.dungeon != "":
		_branches_seen[state.map.dungeon] = true
	var now := Time.get_ticks_msec() / 1000.0
	if _hostile_near(state):
		_last_hostile = now
	tense = now - _last_hostile < CALM_AFTER
	var level_key := "%s:%d" % [state.map.dungeon, state.map.depth]
	var new_level := _level_key != "" and level_key != _level_key
	_level_key = level_key
	var track := track_for(state.map, state.character, tense)
	# A new level with the same theme: another take of it.
	if new_level and _resolve(track) == current and library.get(current, []).size() > 1:
		# (_pick plays the take after the one stored.)
		_take[current] = posmod(_other_take(current) - 1, library[current].size())
		_crossfade()
		return
	play(track)


## The music for where the hero is: tense when hostiles are close, else the
## announced room's theme, else the level's or the branch's.
static func track_for(map: MapModel, character: Dictionary, p_tense: bool) -> String:
	var level := map.level
	var depths := map.depth >= 13
	var area := "dungeon"
	var tense_area := "depths-tense" if depths else "dungeon-tense"
	match map.dungeon.trim_prefix("The "):
		"Gnomish Mines":
			area = "minetown" if level.begins_with("minetn") else "mines-calm"
			tense_area = "mines-tense"
		"Sokoban":
			area = "sokoban"
		"Quest":
			area = "quest-" + str(QUEST_ROLES.get(str(character.get("role", "")), "val"))
		"Fort Ludios":
			area = "ludios"
			tense_area = "depths-tense"
		"Gehennom":
			area = "wizard-tower" if map.wizard_tower else "gehennom-calm"
			tense_area = "gehennom-tense"
		"Vlad's Tower":
			area = "vlad"
			tense_area = "gehennom-tense"
		"Elemental Planes":
			area = "astral" if level == "astral" else "planes"
			tense_area = "gehennom-tense"
		_:
			if level.begins_with("oracle"):
				area = "oracle"
			elif level.begins_with("bigrm"):
				area = "bigroom"
			elif level.begins_with("medusa"):
				area = "medusa"
			elif level.begins_with("castle"):
				area = "castle"
			else:
				area = "depths-calm" if depths else "dungeon-calm"
	if p_tense:
		return tense_area
	if map.room != "":
		return map.room
	return area


func _hostile_near(state: GameState) -> bool:
	var map := state.map
	for pos: Vector2i in map.actors().values():
		if not map.is_visible(pos) or maxi(absi(pos.x - map.hero.x), absi(pos.y - map.hero.y)) > TENSE_RANGE:
			continue
		var cell := map.cell(pos)
		if int(cell.get("glyphFlags", 0)) & 0x10:
			continue  # a pet
		var public: Variant = cell.get("creaturePublic")
		if public is Dictionary and str((public as Dictionary).get("attitude", "")) == "peaceful":
			continue
		return true
	return false


func _on_message(entry: Dictionary) -> void:
	var text := str(entry.get("text", ""))
	for rule in _rules:
		if (rule[0] as RegEx).search(text):
			sting(rule[1])
	if text.begins_with("You begin praying"):
		_praying = 12
	elif _praying > 0:
		_praying -= 1
		if _prayer_answered.search(text):
			_praying = 0
			sting("sting-prayer")


func _on_level(_depth: int) -> void:
	var branch := _screen.state.map.dungeon if is_instance_valid(_screen) else ""
	if branch == "" or _branches_seen.has(branch):
		return
	# The first level of the run is no new branch.
	var first := _branches_seen.is_empty()
	_branches_seen[branch] = true
	if not first:
		sting("sting-branch")


func _on_inventory() -> void:
	if not is_instance_valid(_screen):
		return
	var known := _inventory_known
	_inventory_known = true
	for item in _screen.state.inventory:
		var id := str(item.get("objectId", ""))
		if _artifacts_seen.has(id):
			continue
		var text := str(item.get("text", ""))
		for artifact in ARTIFACTS:
			if text.contains(artifact):
				_artifacts_seen[id] = true
				if known:
					sting("sting-artifact")
				return


func _resolve(id: String) -> String:
	if id == "" or library.has(id):
		return id
	# Not generated yet: the area's music, then the dungeon's.
	for fallback in [id.trim_suffix("-tense") + "-calm" if id.ends_with("-tense") else "", "dungeon-calm"]:
		if fallback != "" and library.has(fallback):
			return fallback
	return ""


## A take of a track, a different one each time when it has several.
func _pick(id: String) -> String:
	var takes: Array = library.get(id, [])
	if takes.is_empty():
		return ""
	var next := (int(_take.get(id, randi() % takes.size())) + 1) % takes.size()
	_take[id] = next
	return "res://assets/music/" + str(takes[next])


## A random take of a track other than the one playing (an index).
func _other_take(id: String) -> int:
	var takes: Array = library.get(id, [])
	var playing := takes.find(take_path.trim_prefix("res://assets/music/"))
	if playing < 0:
		return randi() % takes.size()
	var pick := randi() % (takes.size() - 1)
	return pick + 1 if pick >= playing else pick


func _start(player: AudioStreamPlayer, id: String, fade: float) -> void:
	var path := _pick(id)
	if path == "":
		return
	player.stream = load(path)
	player.set_meta("track", id)
	player.volume_db = -40.0
	player.play()
	take_path = path
	print("Music: %s (%s)" % [id, take_stem() if take_stem() != "" else path.get_file()])
	take_started.emit(id, path)
	_fade(player, 0.0, fade, false)


func _fade(player: AudioStreamPlayer, to_db: float, seconds: float, stop_after: bool) -> void:
	var previous: Variant = player.get_meta("fade") if player.has_meta("fade") else null
	if previous is Tween and (previous as Tween).is_valid():
		(previous as Tween).kill()
	var tween := create_tween()
	player.set_meta("fade", tween)
	tween.tween_property(player, "volume_db", to_db, seconds)
	if stop_after:
		tween.tween_callback(player.stop)


## A take ended: another take of the same track follows.
func _on_finished(player: AudioStreamPlayer) -> void:
	if player == _players[_active] and str(player.get_meta("track", "")) == current and current != "":
		_start(player, current, 1.5)
