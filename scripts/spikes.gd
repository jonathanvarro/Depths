extends RefCounted
## Spiked walls (owner, 2026-12-01): "areas where touching certain terrain
## types or walls (spiked) would be harmful". The goblins' Fortress, its Jail
## and the Execution Halls have iron spikes driven into some wall faces,
## mostly in rooms where fights happen. Walking into one, or being shoved
## into one by a brute, wounds and starts a bleed.
##
## map.marks["spikes"] = {cell: [direction, ...]}: the wall face on that side
## of the floor cell is spiked. Placed once with the floor (saved with it).

const DungeonMap := preload("res://scripts/dungeon_map.gd")

const AREAS := ["fortress", "jail", "execution", "undercroft"]
const MOST := 6
## Areas with more of them: the Court's Undercroft is built to bleed whoever
## comes in (owner, 2026-12-02). The Execution Halls' arena gets more, for
## shoving the Executioner onto (owner playtest, 2026-12-02).
const MOST_IN := {"undercroft": 14, "execution": 10}
## Walking into spikes; a shove into them is worse (Main SHOVE_SPIKES).
const BUMP_DAMAGE := 2
const BLEED_TIME := 80
const DIRS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]


static func place(map, area: String, seed_value: int) -> void:
	if area not in AREAS:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, area, "spikes"])
	var fight_rooms := {}
	for zone_cell in map.encounter_zones:
		fight_rooms[zone_cell] = true
	var preferred: Array = []
	var others: Array = []
	for y in map.height:
		for x in map.width:
			var cell := Vector2i(x, y)
			if not _usable(map, cell):
				continue
			for dir in DIRS:
				if map.is_wall(cell + dir):
					(preferred if fight_rooms.has(cell) else others).append([cell, dir])
	_shuffle(preferred, rng)
	_shuffle(others, rng)
	var spikes := {}
	var count := 0
	for face in preferred + others:
		if count >= MOST_IN.get(area, MOST):
			break
		var cell: Vector2i = face[0]
		if spikes.has(cell):
			continue  # one face a cell: never a corridor of them
		spikes[cell] = [face[1]]
		count += 1
	map.marks["spikes"] = spikes


static func _shuffle(list: Array, rng: RandomNumberGenerator) -> void:
	for i in range(list.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = list[i]
		list[i] = list[j]
		list[j] = t


static func _usable(map, cell: Vector2i) -> bool:
	if map.is_wall(cell) or not map._is_room_cell(cell):
		return false
	if cell == map.start_cell or map.content_at(cell) != DungeonMap.Content.NONE:
		return false
	if map.door_at(cell) != DungeonMap.Door.NONE or map.events.has(cell) or map.solid.has(cell):
		return false
	return not map.in_story_site(cell, 1)


## True if the wall on side `dir` of `cell` is spiked.
static func at(map, cell: Vector2i, dir: Vector2i) -> bool:
	if map == null:
		return false
	return dir in map.marks.get("spikes", {}).get(cell, [])


## Stand-in look: a row of rusted iron spikes jutting from the wall face.
static func build_prop(map, cell: Vector2i, dir: Vector2i, cell_size: float) -> Node3D:
	var root := Node3D.new()
	root.name = "Spikes_%d_%d_%d_%d" % [cell.x, cell.y, dir.x, dir.y]
	root.position = Vector3(cell.x * cell_size, map.floor_y(cell), cell.y * cell_size)
	root.rotation.y = atan2(-float(dir.x), -float(dir.y))  # local -Z toward the wall
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color("4a3328")
	iron.roughness = 0.75
	iron.metallic = 0.4
	var plate := MeshInstance3D.new()
	var board := BoxMesh.new()
	board.size = Vector3(cell_size * 0.7, 1.1, 0.06)
	board.material = iron
	plate.mesh = board
	plate.position = Vector3(0.0, 0.95, -cell_size * 0.49)
	root.add_child(plate)
	for row in 3:
		for col in 4:
			var spike := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.045
			cone.height = 0.3
			cone.radial_segments = 6
			cone.rings = 1
			cone.material = iron
			spike.mesh = cone
			spike.rotation.x = PI / 2.0  # point out of the wall
			spike.position = Vector3((col - 1.5) * cell_size * 0.16, 0.6 + row * 0.35, -cell_size * 0.49 + 0.15)
			root.add_child(spike)
	return root
