class_name TerrainPainter
extends RefCounted
## Paints the dungeon's floors, corridors and walls as 32 px pixel art at
## startup, with variants per kind so no two rooms look tiled. Palette follows
## ASSET_GENERATION.md: slate floors, cool gray stone walls, warm highlights.

const SIZE := 32

const FLOOR := Color("54545c")
const FLOOR_MORTAR := Color("2e2e3a")
const MOSS := Color("455744")
const CORRIDOR := Color("544b43")
const PEBBLE := Color("6b5f51")
const WALL_TOP := Color("303343")
const WALL_RIM := Color("a1abb3")
const BRICK := Color("535b70")
const BRICK_MORTAR := Color("151921")
const BRICK_WARM := Color("8c7b62")

static var _shared: TerrainPainter

var floors: Array[Texture2D] = []
var corridors: Array[Texture2D] = []
var verges := {}
var wall_tops: Array[Texture2D] = []
var wall_faces: Array[Texture2D] = []
## Staircases, painted so up and down read apart at a glance: up rises
## toward warm light, down drops into darkness.
var post: Texture2D
var foundation: Texture2D
var stairs_up: Texture2D
var stairs_down: Texture2D
## Edge overlays keyed "n"/"s"/"e"/"w".
var rims: Dictionary = {}
var shadows: Dictionary = {}
var _rng := RandomNumberGenerator.new()


static func shared() -> TerrainPainter:
	if _shared == null:
		_shared = TerrainPainter.new()
		_shared.paint_all()
	return _shared


func paint_all() -> void:
	_rng.seed = 0x5eed
	for i in 26:
		floors.append(_texture(_paint_floor(i)))
	for i in 6:
		corridors.append(_texture(_paint_corridor()))
	for i in 4:
		wall_tops.append(_texture(_paint_wall_top()))
	for i in 6:
		wall_faces.append(_texture(_paint_wall_face()))
	post = _texture(_paint_post())
	foundation = _texture(_paint_foundation())
	stairs_up = _texture(_paint_stairs(true))
	stairs_down = _texture(_paint_stairs(false))
	for side in ["n", "s", "e", "w"]:
		rims[side] = _texture(_paint_rim(side))
		shadows[side] = _texture(_paint_shadow(side))
	# Worn stone coping at the edge of each known path.
	for dir in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		verges[dir] = []
		for i in 6:
			verges[dir].append(_texture(_paint_verge(dir)))


## Stable per-cell variant choice.
static func pick(list: Array, pos: Vector2i) -> Texture2D:
	var h := hash(pos.x * 73856093 ^ pos.y * 19349663)
	return list[absi(h) % list.size()]


func _texture(image: Image) -> Texture2D:
	return ImageTexture.create_from_image(image)


func _image() -> Image:
	return Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8)


func _jitter(color: Color, amount: float) -> Color:
	var j := _rng.randf_range(-amount, amount)
	return Color(clampf(color.r + j, 0, 1), clampf(color.g + j, 0, 1), clampf(color.b + j * 1.1, 0, 1), color.a)


# --- floors ----------------------------------------------------------------------

func _paint_floor(variant: int) -> Image:
	var img := _image()
	img.fill(FLOOR_MORTAR)
	var slabs: Array[Rect2i] = []
	var split := _rng.randi_range(12, 20)
	match variant % 8:
		0, 1, 2, 3:
			slabs = [Rect2i(0, 0, 32, 32)]
		4:
			slabs = [Rect2i(0, 0, 32, split), Rect2i(0, split, 14, 32 - split), Rect2i(14, split, 18, 32 - split)]
		5, 6:
			slabs = [Rect2i(0, 0, 32, split), Rect2i(0, split, 32, 32 - split)]
		7:
			slabs = [Rect2i(0, 0, split, 32), Rect2i(split, 0, 32 - split, 32)]
	for slab in slabs:
		_paint_slab(img, slab)
	if _rng.randf() < 0.60:
		_paint_crack(img)
	for i in _rng.randi_range(0, 3):
		var p := Vector2i(_rng.randi_range(2, 29), _rng.randi_range(2, 29))
		img.set_pixelv(p, FLOOR.lightened(0.18))
	if _rng.randf() < 0.44:
		_paint_moss(img)
	if _rng.randf() < 0.25:
		_paint_stain(img)
	return img


func _paint_slab(img: Image, rect: Rect2i) -> void:
	var tone := _jitter(FLOOR, 0.035)
	var inner := Rect2i(rect.position, rect.size - Vector2i(1, 1))
	for y in range(inner.position.y, inner.end.y):
		for x in range(inner.position.x, inner.end.x):
			var d := Vector2i(mini(x - inner.position.x, inner.end.x - 1 - x), mini(y - inner.position.y, inner.end.y - 1 - y))
			if d.x + d.y < 1 or (d.x + d.y <= 2 and _rng.randf() < 0.22):
				continue
			# Broken, low-contrast bands of mineral colour follow each slab.
			var c := _jitter(tone, 0.013)
			var grain := sin(x * 0.43 + y * 0.89 + rect.position.x) + cos(y * 0.81 + 0.2 * x)
			if grain > 1.3:
				c = c.lightened(0.017)
			elif grain < -0.76:
				c = c.darkened(0.048)
			if y == inner.position.y or x == inner.position.x:
				c = c.lightened(_rng.randf_range(0.05, 0.105))
			elif y == inner.end.y - 1 or x == inner.end.x - 1:
				c = c.darkened(_rng.randf_range(0.08, 0.19))
			if mini(d.x, d.y) <= 1 and _rng.randf() < 0.08:
				c = c.darkened(_rng.randf_range(0.1, 0.35))
			img.set_pixel(x, y, c)
	for i in _rng.randi_range(2, 7):
		var p := Vector2i(_rng.randi_range(inner.position.x + 3, inner.end.x - 4), _rng.randi_range(inner.position.y + 3, inner.end.y - 4))
		img.set_pixelv(p, tone.darkened(0.18))
		img.set_pixelv(p + Vector2i.DOWN, tone.lightened(0.08))


func _paint_crack(img: Image) -> void:
	var p := Vector2i(_rng.randi_range(2, 29), [0, 1, 15, 16][_rng.randi_range(0, 3)])
	var drift := _rng.randi_range(-1,1)
	for i in _rng.randi_range(5, 15):
		if p.x < 0 or p.y < 0 or p.x >= SIZE or p.y >= SIZE:
			break
		img.set_pixelv(p, FLOOR_MORTAR.lightened(0.04))
		if p.x > 0 and _rng.randf() < 0.45:
			img.set_pixelv(p + Vector2i.LEFT, FLOOR.lightened(0.08))
		p += Vector2i(drift if _rng.randf() < 0.55 else _rng.randi_range(-1, 1), 1 if _rng.randf() < 0.7 else 0)


func _paint_moss(img: Image) -> void:
	var center := Vector2i([0, 15, 16, 31][_rng.randi_range(0, 3)], _rng.randi_range(3, 28))
	for i in _rng.randi_range(9, 24):
		var p := center + Vector2i(_rng.randi_range(-2, 2), _rng.randi_range(-2, 2))
		if p.x >= 0 and p.y >= 0 and p.x < SIZE and p.y < SIZE:
			img.set_pixelv(p, _jitter(MOSS, 0.075))


func _paint_stain(img: Image) -> void:
	var center := Vector2(_rng.randf_range(6, 26), _rng.randf_range(6, 26))
	var radius := _rng.randf_range(3.0, 6.0)
	for y in SIZE:
		for x in SIZE:
			var d := Vector2(x, y).distance_to(center)
			if d < radius:
				img.set_pixel(x, y, img.get_pixel(x, y).darkened(0.12 * (1.0 - d / radius)))


# --- corridors -------------------------------------------------------------------

func _paint_corridor() -> Image:
	var img := _image()
	for y in SIZE:
		for x in SIZE:
			var grain := sin(x * 0.6 + y * 0.41) + cos(y * 0.39 - 0.8 * x)
			var base := CORRIDOR.lightened(0.025) if grain > 1.15 else (CORRIDOR.darkened(0.054) if grain < -0.95 else CORRIDOR)
			img.set_pixel(x, y, _jitter(base, 0.022))
	for i in _rng.randi_range(5, 9):
		var size := Vector2i(_rng.randi_range(2, 4), _rng.randi_range(2, 3))
		var at := Vector2i(_rng.randi_range(1, SIZE - size.x - 1), _rng.randi_range(1, SIZE - size.y - 2))
		var tone := _jitter(PEBBLE, 0.05)
		for y in size.y:
			for x in size.x:
				img.set_pixel(at.x + x, at.y + y, tone.lightened(0.12) if y == 0 else tone)
		for x in size.x:
			img.set_pixel(at.x + x, at.y + size.y, CORRIDOR.darkened(0.35))
	return img


## A broken, beveled strip just inside the trail, facing the void.
func _paint_verge(dir: Vector2i) -> Image:
	var img := _image()
	var up := dir in [Vector2i.RIGHT, Vector2i.DOWN]
	var joint := _rng.randi_range(10, 21)
	for i in SIZE:
		var seam := i == joint or i == 0
		var lip := 2 if seam else _rng.randi_range(3, 4)
		var chip := _rng.randf() < 0.15
		for d in 9:
			var color := BRICK_MORTAR
			if d > lip:
				color.a = (9.0 - d) * 0.085
			elif d > 0 and not seam:
				var lit := (d == lip if up else d == 1)
				if lit and not chip:
					color = _jitter(Color("988772"), 0.055)
				elif d == 1 or d == lip or chip:
					color = _jitter(Color("39353b"), 0.035)
				else:
					color = _jitter(Color("65594e"), 0.045)
			var depth := SIZE - d - 1 if up else d
			var pos := Vector2i(i, depth) if dir.y else Vector2i(depth, i)
			img.set_pixelv(pos, color)
	return img


# --- stairs ----------------------------------------------------------------------

const STEP_TOP := Color("9b948a")
const STEP_RISER := Color("5a554d")
const STAIR_LIGHT := Color("f2c46a")


func _paint_stairs(up: bool) -> Image:
	var img := _paint_floor(0)
	var steps := 5
	if up:
		# Steps climbing away from the viewer: each one narrower and higher,
		# lit from the opening above.
		for i in steps:
			var depth := float(i) / steps
			var inset := 3 + i * 2
			var y0 := 27 - i * 5
			var light := lerpf(0.0, 0.55, depth)
			for x in range(inset, SIZE - inset):
				for y in range(y0 - 2, y0 + 1):
					img.set_pixel(x, y, _jitter(STEP_TOP.lerp(STAIR_LIGHT, light), 0.015))
				for y in range(y0 + 1, mini(y0 + 4, SIZE)):
					img.set_pixel(x, y, _jitter(STEP_RISER.lerp(STAIR_LIGHT, light * 0.5), 0.015))
			img.set_pixel(inset, y0 - 2, STEP_TOP.lightened(0.3))
		# Warm light spilling from the top.
		for x in range(11, 21):
			for y in range(2, 6):
				var a := 1.0 - absf(x - 15.5) / 6.0
				img.set_pixel(x, y, img.get_pixel(x, y).lerp(STAIR_LIGHT.lightened(0.2), clampf(a * 0.9, 0.0, 1.0)))
	else:
		# A dark opening in the floor with steps going down into shadow.
		var hole := Rect2i(4, 4, 24, 24)
		for x in range(hole.position.x - 1, hole.end.x + 1):
			for y in range(hole.position.y - 1, hole.end.y + 1):
				img.set_pixel(x, y, BRICK_MORTAR.darkened(0.2))
		for i in steps:
			var depth := float(i) / steps
			var y0 := hole.position.y + 2 + i * 5
			var inset := hole.position.x + 1 + i
			var shade := lerpf(0.0, 0.85, depth)
			for x in range(inset, hole.end.x - 1 - i):
				for y in range(y0, mini(y0 + 2, hole.end.y)):
					img.set_pixel(x, y, _jitter(STEP_TOP.darkened(shade), 0.012))
				for y in range(y0 + 2, mini(y0 + 5, hole.end.y)):
					img.set_pixel(x, y, _jitter(STEP_RISER.darkened(shade + 0.1), 0.012))
		# A cold rim around the opening.
		for x in range(hole.position.x - 1, hole.end.x + 1):
			img.set_pixel(x, hole.position.y - 2, Color("8adbd9"))
		for y in range(hole.position.y - 1, hole.end.y + 1):
			img.set_pixel(hole.position.x - 2, y, Color("498e9d"))
			img.set_pixel(hole.end.x + 1, y, Color("498e9d"))
	return img


# --- walls -----------------------------------------------------------------------

func _paint_wall_top() -> Image:
	var img := _image()
	for y in SIZE:
		for x in SIZE:
			img.set_pixel(x, y, _jitter(WALL_TOP, 0.02))
	# Worn coping stones around the exposed outer edge of the room.
	for y in [0, 16]:
		for x in SIZE:
			img.set_pixel(x, y, _jitter(BRICK_MORTAR, 0.02))
			img.set_pixel(x, y + 1, _jitter(BRICK.darkened(0.2), 0.05))
		var joint := _rng.randi_range(5, 27)
		for h in range(y + 1, y + 16):
			img.set_pixel(joint, h, BRICK_MORTAR)
			img.set_pixel(joint + 1, h, WALL_TOP.lightened(0.08))
		for j in 7:
			var p := Vector2i(_rng.randi_range(1, 30), _rng.randi_range(y + 2, y + 14))
			img.set_pixelv(p, _jitter(WALL_TOP, 0.08))
	return img


func _paint_wall_face() -> Image:
	var img := _image()
	img.fill(BRICK_MORTAR)
	# Cap: the top edge of the wall seen from above.
	for y in 7:
		for x in SIZE:
			var c := _jitter(WALL_TOP, 0.02)
			if y == 5:
				c = WALL_RIM.darkened(0.15)
			elif y == 6:
				c = WALL_RIM
			img.set_pixel(x, y, c)
	# Bronze string course. Single-pixel chips break up the long edges.
	for x in SIZE:
		img.set_pixel(x, 2, Color("111925"))
		img.set_pixel(x, 3, _jitter(Color("9b7950"), 0.06))
		img.set_pixel(x, 4, Color("332c30"))
		if x in [0, 16]:
			img.fill_rect(Rect2i(x, 0, 1, 7), BRICK_MORTAR)
	# Brick courses, darker toward the floor.
	var row_top := 7
	var course := 0
	while row_top < SIZE - 3:
		var height := mini(8, SIZE - 2 - row_top)
		var x := -_rng.randi_range(0, 6) if course % 2 == 0 else -_rng.randi_range(6, 11)
		var depth := float(row_top - 7) / 25.0
		while x < SIZE:
			var width := _rng.randi_range(12, 18)
			var tone := _jitter(BRICK, 0.035).darkened(depth * 0.35)
			if _rng.randf() < 0.12:
				tone = tone.lerp(BRICK_WARM, 0.35)
			for by in range(height - 1):
				for bx in range(width - 1):
					var px := x + bx
					if px < 0 or px >= SIZE:
						continue
					var c := _jitter(tone, 0.015)
					var lip := by == 0 or by == height - 2
					if lip and (bx == 0 or bx == width - 2):
						continue
					if by == 0 or bx == 0:
						c = c.lightened(0.13)
					elif by == height - 2 or bx == width - 2:
						c = c.darkened(0.26)
					if _rng.randf() < 0.08:
						c = c.darkened(0.25)
					img.set_pixel(px, row_top + by, c)
			x += width
		row_top += height
		course += 1
	for y in range(SIZE - 2, SIZE):
		for x in SIZE:
			img.set_pixel(x, y, BRICK_MORTAR.darkened(0.3))
	return img


func _paint_rim(side: String) -> Image:
	var img := _image()
	img.fill(Color(0, 0, 0, 0))
	for i in SIZE:
		var bevel := [WALL_RIM, Color("586479"), Color("1b2231"), Color("9a7952"), Color("131925")]
		for t in bevel.size():
			var c: Color = bevel[t] if i % 16 != 0 else BRICK_MORTAR
			match side:
				"n": img.set_pixel(i, t, c)
				"s": img.set_pixel(i, SIZE - 1 - t, c)
				"w": img.set_pixel(t, i, c)
				"e": img.set_pixel(SIZE - 1 - t, i, c)
	return img


## Soft contact shadow cast onto floor by a neighboring wall.
func _paint_shadow(side: String) -> Image:
	var img := _image()
	var reach := 12 if side == "n" else 6
	var strength := 0.55 if side == "n" else 0.32
	for i in SIZE:
		for t in SIZE:
			var a := 0.0
			if t < reach:
				a = strength * pow(1.0 - float(t) / reach, 1.6)
			var c := Color(0.02, 0.02, 0.04, a)
			match side:
				"n": img.set_pixel(i, t, c)
				"s": img.set_pixel(i, SIZE - 1 - t, c)
				"w": img.set_pixel(t, i, c)
				"e": img.set_pixel(SIZE - 1 - t, i, c)
	return img


# Stone posts are part of the wall. The same cap repeats at corners, on
# straight runs and beside doorframes. Nothing depends on hidden masonry.
func _paint_post() -> Image:
	var img := _image()
	img.fill(Color.TRANSPARENT)
	# Carved upright with two recessed channels.
	for layer in [
		[4, 5, 24, 27, "101622"], [6, 6, 20, 24, "343b4b"], [8, 6, 16, 22, "5b6574"],
		[9, 7, 2, 20, "798697"], [21, 8, 2, 20, "485161"],
		[12, 9, 2, 18, "363d51"], [18, 9, 2, 18, "363d51"],
		[14, 10, 1, 16, "758193"], [20, 10, 1, 16, "758193"],
		[5, 24, 22, 6, "1c2230"], [6, 24, 20, 1, "8a7356"],
		[4, 26, 24, 4, "4a5060"], [4, 26, 24, 1, "879299"],
		[3, 29, 26, 2, "29303f"], [3, 29, 26, 1, "5e6572"],
		[5, 1, 22, 11, "131a27"], [3, 3, 26, 6, "121927"],
		[5, 3, 22, 4, "6c7785"], [7, 2, 18, 1, "9cabb0"],
		[6, 6, 20, 4, "3c4255"], [4, 6, 24, 1, "99a2a5"],
		[6, 9, 20, 1, "8a6b44"], [9, 9, 14, 1, "e1b878"],
	]:
		img.fill_rect(Rect2i(layer[0], layer[1], layer[2], layer[3]), Color(layer[4]))
	return img


func _paint_foundation() -> Image:
	# A narrow second course hangs below the cutaway's lower edge.
	var img := _image()
	for x in SIZE:
		for y in 13:
			var c := BRICK_MORTAR
			if y == 1:
				c = BRICK.darkened(0.25)
			elif y > 1 and x % 16 != 0:
				c = _jitter(BRICK, 0.035).darkened(0.35 + y * 0.046)
			c.a = smoothstep(0.0, 9.0, 13 - y)
			img.set_pixel(x, y, c)
	return img
