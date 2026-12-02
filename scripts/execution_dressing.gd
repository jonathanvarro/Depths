extends RefCounted
## The Execution Halls' blood (#339, #350; owner: substantial visible blood, Diablo-like
## butcher's hall). The ordinary dressing first, then a presentation layer of alpha quads
## laid just above the floor and just off the walls: big pools across the arena, dragged
## trails down the approach (pointing into the arena) and smears on the walls.
## Looks only: no collision, rules or saved state. Seeded, so a layout keeps its blood.
## The arena's props (block, gallows, racks) wait for the owner's layout.
const Base := preload("res://scripts/dressing.gd")
const DungeonMap := preload("res://scripts/dungeon_map.gd")
const DIR := "res://art/textures/execution-blood-v1/"
## Width / height of each painting (art/textures/execution-blood-v1/decals.json).
const ASPECT := {"pool": 1.4971, "drag": 1.8858, "smear": 1.4282}
## The drag stain's long axis in its painting, degrees below the horizontal; its
## heavy end (where the body lay) is on the left, the tail on the right.
const DRAG_TILT := 20.6
const MAX_FLOOR := 30
const MAX_DRAG := 12
const MAX_WALL := 24
const FLOOR_LIFT := 0.006  # above the floor; each decal a hair higher, so overlaps never flicker
const WALL_LIFT := 0.012


static func dress(level: Node3D, map, depth: int, seed: int, size: float, height: float, avoid := {}) -> int:
	var count := Base.dress(level, map, depth, seed, size, height, avoid)
	return count + add_blood(level, map, seed, size, height)


static func _open(map, c: Vector2i) -> bool:
	return map.is_passable(c) and map.door_at(c) == 0 and not map.solid.has(c) \
			and not map.in_story_site(c, 0) and not map.events.has(c)


## A room cell has open floor on at least four of its eight neighbours.
static func _roomy(map, c: Vector2i) -> bool:
	var open := 0
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			if (dx != 0 or dy != 0) and map.is_passable(c + Vector2i(dx, dy)):
				open += 1
	return open >= 4


static func add_blood(level: Node3D, map, seed: int, size: float, height: float) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed, "execution blood"])
	var root := Node3D.new()
	root.name = "Blood"
	level.add_child(root)
	var mats := {}
	for id in ASPECT:
		mats[id] = load(DIR + "decal-" + id + ".tres")
	var room: Array[Vector2i] = []
	var hall: Array[Vector2i] = []
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			if not map.is_passable(c):
				continue
			if _roomy(map, c): room.append(c)
			else: hall.append(c)
	var centre := Vector2.ZERO
	for c in room: centre += Vector2(c)
	centre = centre / max(room.size(), 1)
	var lights: Dictionary = map.marks.get("wall_lights", {})
	var lift := 0
	var floors := 0
	var drags := 0
	var walls := 0
	# Pools: most of the arena, a few in the halls. Stairs and doors stay clean.
	for c in room + hall:
		var in_room := room.has(c)
		if floors >= MAX_FLOOR or not _open(map, c) or map.content_at(c) in [DungeonMap.Content.STAIRS_DOWN, DungeonMap.Content.STAIRS_UP]:
			continue
		if rng.randf() > (0.55 if in_room else 0.12):
			continue
		var long := rng.randf_range(1.3, 2.0) if in_room else rng.randf_range(0.9, 1.3)
		var jitter := Vector3(rng.randf_range(-.3, .3), 0, rng.randf_range(-.3, .3)) * size / 2.0
		_floor_quad(root, mats["pool"], map.world_at(c, size) + jitter, long, ASPECT["pool"], rng.randf() * TAU, lift)
		lift += 1
		floors += 1
	# Trails: straight hall cells, dragged towards the arena.
	for c in hall:
		if drags >= MAX_DRAG or not _open(map, c) or map.content_at(c) != 0 or rng.randf() > 0.5:
			continue
		var axis := Vector2i.ZERO
		if map.is_passable(c + Vector2i(1, 0)) and map.is_passable(c + Vector2i(-1, 0)): axis = Vector2i(1, 0)
		elif map.is_passable(c + Vector2i(0, 1)) and map.is_passable(c + Vector2i(0, -1)): axis = Vector2i(0, 1)
		if axis == Vector2i.ZERO:
			continue
		# Bodies were dragged in: heavy end away from the arena, tail towards it.
		var along := (centre - Vector2(c)).dot(Vector2(axis))
		var toward := Vector2(axis) * (1.0 if along >= 0.0 else -1.0)  # map y is world +Z
		var yaw := atan2(-toward.y, toward.x) + deg_to_rad(DRAG_TILT)  # the tail points into the arena
		_floor_quad(root, mats["drag"], map.world_at(c, size), size * rng.randf_range(0.95, 1.15), ASPECT["drag"], yaw, lift)
		lift += 1
		drags += 1
	# Smears: about half the arena's walls, a few in the halls, never behind a wall light.
	for c in room + hall:
		if walls >= MAX_WALL or not _open(map, c):
			continue
		for side in Base._wall_sides(map, c):
			if walls >= MAX_WALL:
				break
			if lights.has(c) and lights[c].get("side", Vector2i.ZERO) == side:
				continue
			if rng.randf() > (0.42 if room.has(c) else 0.14):
				continue
			var w := rng.randf_range(1.25, 1.7)
			var h := w / ASPECT["smear"]
			var across := Vector3(-side.y, 0, side.x) * rng.randf_range(-.15, .15)
			var q := MeshInstance3D.new()
			var mesh := QuadMesh.new()
			mesh.size = Vector2(w, h)
			q.mesh = mesh
			q.material_override = mats["smear"]
			q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			q.position = map.world_at(c, size) + Vector3(side.x, 0, side.y) * (size / 2.0 - WALL_LIFT - 0.0004 * walls) + across
			q.position.y += clampf(rng.randf_range(0.95, 1.35), h / 2.0 + 0.05, height - h / 2.0 - 0.05)
			q.rotation.y = Base._yaw_facing(-side)
			q.set_meta("blood", "smear")
			q.set_meta("cell", c)
			root.add_child(q)
			walls += 1
	return floors + drags + walls


static func _floor_quad(root: Node3D, mat: Material, at: Vector3, long: float, aspect: float, yaw: float, lift: int) -> void:
	var q := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(long, long / aspect)
	q.mesh = mesh
	q.material_override = mat
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.position = at + Vector3(0, FLOOR_LIFT + 0.0004 * lift, 0)
	q.rotation.y = yaw
	q.set_meta("blood", "pool" if mat.resource_path.ends_with("pool.tres") else "drag")
	root.add_child(q)
