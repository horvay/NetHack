class_name HeroHand
extends Sprite2D
## The map and the hero card use the same public inventory. A stance
## changes the body art only. The actor keeps its normal identity for
## shape changes, invisibility and animation.

const POSES := {
	"human-valkyrie-female-avatar": {
		"empty": preload("res://assets/stances/human-unarmed.png"),
		"guard": preload("res://assets/stances/human-guard.png"),
		"hand": Vector2(7, 2), "other": Vector2(-7, 2),
	},
	"dwarf-valkyrie-female-avatar": {
		"empty": preload("res://assets/stances/dwarf-unarmed.png"),
		"guard": preload("res://assets/stances/dwarf-guard.png"),
		"hand": Vector2(9, 2), "other": Vector2(-8, 2),
	},
}

## Pixel centers in a 32px stance facing right. Weapon x/y, off hand x/y.
const GRIPS := {
	"dwarf-archeologist-female-avatar": Vector4i(25, 13, 5, 16),
	"dwarf-archeologist-male-avatar": Vector4i(27, 13, 4, 15),
	"dwarf-caveman-female-avatar": Vector4i(28, 13, 4, 17),
	"dwarf-caveman-male-avatar": Vector4i(27, 13, 4, 17),
	"elf-priest-female-avatar": Vector4i(23, 10, 7, 14),
	"elf-priest-male-avatar": Vector4i(25, 10, 6, 14),
	"elf-ranger-female-avatar": Vector4i(27, 12, 7, 16),
	"elf-ranger-male-avatar": Vector4i(26, 11, 6, 16),
	"elf-wizard-female-avatar": Vector4i(24, 10, 8, 14),
	"elf-wizard-male-avatar": Vector4i(24, 10, 7, 15),
	"gnome-archeologist-female-avatar": Vector4i(24, 14, 6, 17),
	"gnome-archeologist-male-avatar": Vector4i(26, 14, 5, 16),
	"gnome-caveman-female-avatar": Vector4i(23, 11, 6, 15),
	"gnome-caveman-male-avatar": Vector4i(27, 15, 4, 16),
	"gnome-healer-female-avatar": Vector4i(25, 11, 7, 14),
	"gnome-healer-male-avatar": Vector4i(25, 13, 5, 16),
	"gnome-ranger-female-avatar": Vector4i(27, 12, 7, 16),
	"gnome-ranger-male-avatar": Vector4i(27, 12, 5, 15),
	"gnome-wizard-female-avatar": Vector4i(24, 18, 7, 17),
	"gnome-wizard-male-avatar": Vector4i(25, 12, 5, 16),
	"human-archeologist-female-avatar": Vector4i(23, 9, 7, 13),
	"human-archeologist-male-avatar": Vector4i(26, 12, 5, 15),
	"human-barbarian-female-avatar": Vector4i(26, 10, 5, 14),
	"human-barbarian-male-avatar": Vector4i(27, 13, 5, 16),
	"human-caveman-female-avatar": Vector4i(24, 10, 6, 14),
	"human-caveman-male-avatar": Vector4i(26, 13, 4, 16),
	"human-healer-female-avatar": Vector4i(24, 9, 7, 14),
	"human-healer-male-avatar": Vector4i(24, 9, 6, 13),
	"human-knight-female-avatar": Vector4i(25, 11, 6, 13),
	"human-knight-male-avatar": Vector4i(27, 14, 3, 15),
	"human-monk-female-avatar": Vector4i(25, 8, 6, 12),
	"human-monk-male-avatar": Vector4i(26, 12, 5, 16),
	"human-priest-female-avatar": Vector4i(26, 9, 8, 14),
	"human-priest-male-avatar": Vector4i(26, 10, 6, 14),
	"human-ranger-female-avatar": Vector4i(27, 11, 6, 14),
	"human-ranger-male-avatar": Vector4i(26, 11, 13, 15),
	"human-rogue-female-avatar": Vector4i(26, 8, 8, 12),
	"human-rogue-male-avatar": Vector4i(26, 11, 7, 15),
	"human-samurai-female-avatar": Vector4i(24, 10, 7, 15),
	"human-samurai-male-avatar": Vector4i(27, 12, 5, 16),
	"human-tourist-female-avatar": Vector4i(25, 10, 6, 15),
	"human-tourist-male-avatar": Vector4i(25, 13, 10, 16),
	"human-wizard-female-avatar": Vector4i(24, 10, 7, 14),
	"human-wizard-male-avatar": Vector4i(24, 13, 6, 14),
	"orc-barbarian-female-avatar": Vector4i(26, 12, 6, 17),
	"orc-barbarian-male-avatar": Vector4i(27, 13, 5, 17),
	"orc-ranger-female-avatar": Vector4i(27, 14, 9, 18),
	"orc-ranger-male-avatar": Vector4i(26, 14, 10, 16),
	"orc-rogue-female-avatar": Vector4i(26, 12, 7, 15),
	"orc-rogue-male-avatar": Vector4i(26, 13, 5, 17),
	"orc-wizard-female-avatar": Vector4i(25, 14, 7, 16),
	"orc-wizard-male-avatar": Vector4i(26, 16, 4, 15),
}

## Both hands meet around the hilt of the Barbarian's starting weapon.
const BRACED := {
	"human-barbarian-male-avatar": Vector2(15, 16),
	"human-barbarian-female-avatar": Vector2(17, 14),
	"orc-barbarian-male-avatar": Vector2(15, 16),
	"orc-barbarian-female-avatar": Vector2(17, 14),
}
const HEAVY := {
	"two-handed-sword": Vector4(0.49, 0.91, 57, 20),
	"battle-axe": Vector4(0.17, 0.8, 13, 18),
}

## The existing pack icons have different handles. Each row gives the
## handle as a fraction of the texture, tilt in degrees and span in pixels.
const HELD_ART := {
	"quarterstaff": Vector4(0.40, 0.54, -52, 22),
	"two-handed-sword": Vector4(0.49, 0.84, 10, 20),
	"long-sword": Vector4(0.20, 0.78, -30, 16),
	"katana": Vector4(0.29, 0.79, -28, 16),
	"mace": Vector4(0.71, 0.70, 56, 16),
	"club": Vector4(0.70, 0.72, 56, 16),
	"scalpel": Vector4(0.67, 0.28, 155, 12),
	"crossbow": Vector4(0.63, 0.44, 175, 15),
	"bullwhip": Vector4(0.17, 0.51, 83, 12),
	"bow": Vector4(0.40, 0.34, 136, 18),
	"orcish-bow": Vector4(0.39, 0.44, 136, 18),
	"elven-bow": Vector4(0.28, 0.56, -136, 18),
	"yumi": Vector4(0.56, 0.48, -136, 18),
}

## A raised fist leaves less room for the tip. Measure the visible
## silhouette once per icon, ignoring the transparent corners.
static var _reach: Dictionary[String, Vector2] = {}

var _state: GameState
var _body: Sprite2D
var _asset := ""
var _other := Sprite2D.new()
var _left := false


func setup(state: GameState, body: Sprite2D) -> void:
	_state = state
	_body = body
	use_parent_material = true
	_other.use_parent_material = true
	_body.add_child(self)
	_body.add_child(_other)
	_state.inventory_changed.connect(_dress)


func change_form(asset: String) -> void:
	_asset = asset
	if GRIPS.has(asset):
		_body.texture = load("res://assets/stances/" + asset.trim_suffix("-avatar") + ".png")
	_dress()


func _dress() -> void:
	texture = null
	_other.texture = null
	if not GRIPS.has(_asset) and not POSES.has(_asset):
		return
	var weapon := ItemText.equipped(_state, 0x100)
	var shield := ItemText.equipped(_state, 0x8)
	var hand: Vector2
	var other: Vector2
	var braced := false
	if POSES.has(_asset):
		var pose: Dictionary = POSES[_asset]
		# The Valkyries have bespoke art for their starting spear and shield.
		if not shield.is_empty() and ItemText.card_name(weapon).to_lower().get_slice(" named ", 0).ends_with("spear"):
			_body.texture = TileResolver.shared().texture(_asset)
			return
		_body.texture = pose.empty if shield.is_empty() else pose.guard
		hand = pose.hand
		other = pose.other
	else:
		var grip: Vector4i = GRIPS[_asset]
		hand = Vector2(grip.x, grip.y) - Vector2(15.5, 15.5)
		other = Vector2(grip.z, grip.w) - Vector2(15.5, 15.5)
		if BRACED.has(_asset):
			var held := ItemText.icon(weapon, _state) if not weapon.is_empty() else null
			braced = shield.is_empty() and held != null and HEAVY.has(held.resource_path.get_file().get_basename())
			var file := _asset.trim_suffix("-avatar") + ("-braced" if braced else "")
			_body.texture = load("res://assets/stances/" + file + ".png")
			if braced:
				hand = BRACED[_asset] - Vector2(15.5, 15.5)
		if not shield.is_empty():
			_other.texture = ItemText.icon(shield, _state)
			if _other.texture:
				_other.position = Vector2(maxf(other.x, -8.5), other.y + 1)
				_other.scale = Vector2.ONE * 15 / _other.texture.get_width()
				_other.rotation = 0
				_other.flip_h = false
	_equip(self, weapon, hand, braced)
	if shield.is_empty():
		var alternate := ItemText.equipped(_state, 0x400)
		if ItemText.in_off_hand(alternate):
			_equip(_other, alternate, Vector2(-other.x, other.y))
			_mirror(_other)
	_left = false
	face(_body.flip_h)


func _equip(sprite: Sprite2D, item: Dictionary, hand: Vector2, braced := false) -> void:
	if item.is_empty():
		return
	sprite.texture = ItemText.icon(item, _state)
	if not sprite.texture:
		return
	var kind := sprite.texture.resource_path.get_file().get_basename()
	var art := Vector4(0.5, 0.5, 0, 11)
	var center := Vector2(0.5, 0.5)
	sprite.region_enabled = braced
	if braced:
		# The pose already has a wrapped handle under the crossed hands.
		# End the icon at the top fist, leaving the fingers in front.
		var crop := Vector2(32, 25 if kind == "two-handed-sword" else 22)
		sprite.region_rect = Rect2(Vector2.ZERO, crop)
		center = crop * (0.5 / 32)
		art = HEAVY[kind]
		kind += "-braced"
	elif HELD_ART.has(kind):
		art = HELD_ART[kind]
	elif item.get("publicClass") == "weapon" or kind == "pick-axe":
		art = Vector4(0.29, 0.72, -30, 16)
		if kind.ends_with("spear") or kind == "lance":
			art.w = 20
		elif kind.ends_with("short-sword"):
			art.w = 13
		elif kind.ends_with("dagger") or kind == "knife":
			art.w = 12
	sprite.flip_h = false
	sprite.rotation = deg_to_rad(art.z)
	var anchor := Vector2(art.x, art.y)
	if not _reach.has(kind):
		_reach[kind] = _visible_reach(sprite.texture, anchor, sprite.rotation)
	var reach := _reach[kind]
	# Allow the grip to sit just inside an outstretched fist so a long
	# weapon stays legible. ActorLayer raises the body by two pixels.
	var span := minf(art.w, minf((16.5 - hand.x) / reach.x, (14.5 + hand.y) / reach.y))
	hand.x = minf(hand.x, 15.0 - span * reach.x)
	hand.y = maxf(hand.y, span * reach.y - 13.0)
	sprite.scale = Vector2.ONE * span / sprite.texture.get_width()
	sprite.position = hand + ((center - anchor) * span).rotated(sprite.rotation)


static func _visible_reach(icon: Texture2D, anchor: Vector2, angle: float) -> Vector2:
	var reach := Vector2(0.01, 0.01)
	var image := icon.get_image()
	var size := icon.get_size()
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.4:
				var pixel := ((Vector2(x + 0.5, y + 0.5) / size) - anchor).rotated(angle)
				reach = reach.max(Vector2(pixel.x, -pixel.y))
	return reach


func face(left: bool) -> void:
	if _left != left:
		_left = left
		_mirror(self)
		_mirror(_other)


static func _mirror(sprite: Sprite2D) -> void:
	sprite.flip_h = not sprite.flip_h
	sprite.rotation = -sprite.rotation
	sprite.position.x = -sprite.position.x
