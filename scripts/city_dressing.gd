extends Node3D
## The Buried City's dressing (2026-11-27): the city-family pieces made for
## its depth (#139, `art/dressing/cave-v2`): worn carved reliefs, empty lamp
## niches and bands of unreadable incisions on the walls, with fallen masonry
## and old bones at the edges (the 3D cave pieces). Sparse and seeded; fights'
## rooms and anything usable stay clear. The wall carvings are shallow 3D stone
## made from the library's paintings (art/dressing/city-carvings-v1,
## docs/city-carvings-3d.md, 2026-12-02). No piece means anything
## yet: no language, faith or relic is decided.
## 3D ruins (#343/#345, art/props/buried-city-v1): boundary stones along the
## streets, doorsteps and fallen roof sections against house walls, and at
## most one dry fountain in an open plaza. Doors and fallen-stone blockages
## are the theme's own scenes (themes/buried-city.tres).

const BaseDressing := preload("res://scripts/dressing.gd")
const CARVINGS := "res://art/dressing/city-carvings-v1/"

## Wall carvings and their centre heights (the library's catalogue).
const WALL := {"relief-fragment": 1.3, "empty-lamp-niche": 1.2, "inscription-band": 1.45}
## Edge pieces (3D, from the cave library).
const EDGE := ["rubble-cluster", "rubble-cluster", "scattered-bones", "small-remains"]
## One in this many clear cells gets a carving; streets get more of them than
## houses, so the repeated symbols line the ways through.
const STREET_WALL_ODDS := 4
const HOUSE_WALL_ODDS := 7
const EDGE_ODDS := 9
const RUINS := "res://art/props/buried-city-v1/"
## Street edge stone (its carved face toward the street) and house-wall pieces
## (their backs on the wall). One clear cell in this many gets one.
const STREET_STONE_ODDS := 14
const HOUSE_WALL_PIECES := ["city-doorstep", "city-collapsed-roof"]
const HOUSE_PIECE_ODDS := 11


static func dress(level: Node3D, map, depth: int, seed: int, cell_size: float, _wall_height: float, avoid: Dictionary = {}) -> int:
	var root = load("res://scripts/city_dressing.gd").new()
	root.name = "Dressing"
	level.add_child(root)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed, depth, "buried-city"])
	root._place_fountain(map, cell_size, avoid, rng)
	for y in map.height:
		for x in map.width:
			var cell := Vector2i(x, y)
			if not BaseDressing._clear(map, cell) or avoid.has(cell) or map.encounter_zones.has(cell):
				continue
			var sides := BaseDressing._wall_sides(map, cell)
			if sides.is_empty():
				continue
			var centre := Vector3(x * cell_size, 0.0, y * cell_size)
			var street: bool = not map._is_room_cell(cell)
			if rng.randi() % (STREET_WALL_ODDS if street else HOUSE_WALL_ODDS) == 0:
				var side: Vector2i = sides[rng.randi() % sides.size()]
				var id: String = WALL.keys()[rng.randi() % WALL.size()]
				var at := centre + Vector3(side.x, 0, side.y) * (cell_size / 2.0 - 0.003)  # back on the wall face
				at.y = WALL[id]
				at += BaseDressing._along_wall(side) * rng.randf_range(-0.35, 0.35)
				root._place(load(CARVINGS + id + ".tscn"), id, at, BaseDressing._yaw_facing(-side), cell, "wall")
			elif street and rng.randi() % STREET_STONE_ODDS == 0:
				var side: Vector2i = sides[rng.randi() % sides.size()]
				root._place(load(RUINS + "city-boundary-stone.tscn"), "city-boundary-stone", centre + Vector3(side.x, 0, side.y) * cell_size * 0.32,
						BaseDressing._yaw_facing(-side) + rng.randf_range(-0.3, 0.3), cell, "edge")
			elif not street and rng.randi() % HOUSE_PIECE_ODDS == 0:
				var side: Vector2i = sides[rng.randi() % sides.size()]
				var id: String = HOUSE_WALL_PIECES[rng.randi() % HOUSE_WALL_PIECES.size()]
				var at := centre + Vector3(side.x, 0, side.y) * (cell_size / 2.0 - 0.02) + BaseDressing._along_wall(side) * rng.randf_range(-0.15, 0.15)
				root._place(load(RUINS + id + ".tscn"), id, at, BaseDressing._yaw_facing(-side), cell, "wall foot")
			elif rng.randi() % EDGE_ODDS == 0:
				var side: Vector2i = sides[rng.randi() % sides.size()]
				var id: String = EDGE[rng.randi() % EDGE.size()]
				root._place(load(BaseDressing.MODELS[id]), id, centre + Vector3(side.x, 0, side.y) * cell_size * 0.34, rng.randf() * TAU, cell, "edge")
	return root.get_child_count()


## One dry fountain in the middle of an open plaza: a clear house/plaza cell
## whose eight neighbours are clear floor too, so it never crowds a way through
## (and, having no wall beside it, the wall dressing never shares its cell).
func _place_fountain(map, cell_size: float, avoid: Dictionary, rng: RandomNumberGenerator) -> void:
	var spots: Array[Vector2i] = []
	for y in range(1, map.height - 1):
		for x in range(1, map.width - 1):
			var cell := Vector2i(x, y)
			var open := true
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var next := cell + Vector2i(dx, dy)
					if not map._is_room_cell(next) or not BaseDressing._clear(map, next) or avoid.has(next) or map.encounter_zones.has(next):
						open = false
			if open:
				spots.append(cell)
	if spots.is_empty():
		return
	var cell: Vector2i = spots[rng.randi() % spots.size()]
	_place(load(RUINS + "city-dry-fountain.tscn"), "city-dry-fountain", Vector3(cell.x * cell_size, 0.0, cell.y * cell_size), rng.randi() % 4 * PI / 2.0, cell, "floor")


func _place(scene: PackedScene, id: String, at: Vector3, yaw: float, cell: Vector2i, mount: String) -> Node3D:
	var node: Node3D = scene.instantiate()
	node.position = at
	node.rotation.y = yaw
	node.set_meta("dressing_id", id)
	node.set_meta("cell", cell)
	node.set_meta("mount", mount)
	add_child(node)
	return node
