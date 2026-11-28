extends Node3D
## The Buried City's dressing (2026-11-27): the city-family pieces made for
## its depth (#139, `art/dressing/cave-v2`): worn carved reliefs, empty lamp
## niches and bands of unreadable incisions on the walls, with fallen masonry
## and old bones at the edges (the 3D cave pieces). Sparse and seeded; fights'
## rooms and anything usable stay clear. The flat wall pieces are the
## library's own 2D carvings until 3D ones are made
## (docs/area-production-briefs.md, section 13). No piece means anything
## yet: no language, faith or relic is decided.

const BaseDressing := preload("res://scripts/dressing.gd")
const CARVINGS := "res://art/dressing/cave-v2/"

## Wall carvings and their centre heights (the library's catalogue).
const WALL := {"relief-fragment": 1.3, "empty-lamp-niche": 1.2, "inscription-band": 1.45}
## Edge pieces (3D, from the cave library).
const EDGE := ["rubble-cluster", "rubble-cluster", "scattered-bones", "small-remains"]
## One in this many clear cells gets a carving; streets get more of them than
## houses, so the repeated symbols line the ways through.
const STREET_WALL_ODDS := 4
const HOUSE_WALL_ODDS := 7
const EDGE_ODDS := 9


static func dress(level: Node3D, map, depth: int, seed: int, cell_size: float, _wall_height: float, avoid: Dictionary = {}) -> int:
	var root = load("res://scripts/city_dressing.gd").new()
	root.name = "Dressing"
	level.add_child(root)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed, depth, "buried-city"])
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
				var at := centre + Vector3(side.x, 0, side.y) * (cell_size / 2.0 - 0.01)
				at.y = WALL[id]
				at += BaseDressing._along_wall(side) * rng.randf_range(-0.35, 0.35)
				root._place(load(CARVINGS + id + ".tscn"), id, at, BaseDressing._yaw_facing(-side), cell, "wall")
			elif rng.randi() % EDGE_ODDS == 0:
				var side: Vector2i = sides[rng.randi() % sides.size()]
				var id: String = EDGE[rng.randi() % EDGE.size()]
				root._place(load(BaseDressing.MODELS[id]), id, centre + Vector3(side.x, 0, side.y) * cell_size * 0.34, rng.randf() * TAU, cell, "edge")
	return root.get_child_count()


func _place(scene: PackedScene, id: String, at: Vector3, yaw: float, cell: Vector2i, mount: String) -> Node3D:
	var node: Node3D = scene.instantiate()
	node.position = at
	node.rotation.y = yaw
	node.set_meta("dressing_id", id)
	node.set_meta("cell", cell)
	node.set_meta("mount", mount)
	add_child(node)
	return node
