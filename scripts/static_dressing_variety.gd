extends RefCounted
## #332: sparse wall-edge variety, using presentation-only dice.
## No collision, map mutation, save fields, gameplay dice or interactive props.
const Map := preload("res://scripts/dungeon_map.gd")
const DIR := "res://art/dressing/static-variety-v1/"
const SIDES := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const ROCKS := ["boulder-rounded","rock-upright","slab-low"]
const TIMBER := ["fallen-log-long","fallen-log-knotted"]
const DEBRIS := ["crate-collapsed","barrel-split","ore-bucket-dented"]
const LIMIT := 6
## #334: each region's own three pieces, drawn alongside the general ones.
const REGIONAL_DIR := "res://art/dressing/regional-variety-v1/"
const FUNGI := ["hollows-cup-fungus","hollows-split-bole","hollows-hanging-lobe"]
const CELL_LIFE := ["jail-ration-bowl","jail-wooden-headrest","jail-folded-blanket"]
const WATERWORKS := ["waterworks-drain-elbow","waterworks-fish-trap","waterworks-mooring-post"]

static func pool(area: String) -> Array:
	match area:
		"mines","damp","fortress":return ROCKS+TIMBER+DEBRIS
		"cavern":return ROCKS+["fallen-log-knotted","crate-collapsed","ore-bucket-dented"]
		"hollows","grove":return ROCKS+TIMBER+["sawn-stump"]+FUNGI
		"jail":return ["slab-low","crate-collapsed","ore-bucket-dented"]+CELL_LIFE
		"galleries","reservoir":return ROCKS+["barrel-split","ore-bucket-dented"]+WATERWORKS
	return []

## Both catalogues' rows by id, each with the scene to instantiate.
static func rows() -> Dictionary:
	var result: Dictionary={}
	for dir in [DIR,REGIONAL_DIR]:
		var catalogue: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(dir+"catalog.json"))
		for row: Dictionary in catalogue.assets:
			row["scene_path"]=dir+str(row.id)+".tscn";result[row.id]=row
	return result

static func eligible(map,cell: Vector2i,avoid: Dictionary) -> bool:
	if map.is_wall(cell) or avoid.has(cell) or cell==map.start_cell:return false
	if map.content_at(cell)!=Map.Content.NONE or map.doors.has(cell) or map.events.has(cell) or map.solid.has(cell):return false
	if map.encounter_zones.has(cell) or map.water.has(cell) or map.in_story_site(cell,1):return false
	if map.marks.get("shallow",{}).has(cell) or map.marks.get("wall_lights",{}).has(cell) or map.marks.get("exits",{}).has(cell):return false
	if map.marks.get("floor_cut",{}).has(cell) or map.marks.get("formation_gates",{}).has(cell):return false
	if map.marks.get("bodies",{}).has(cell):return false  # a fallen companion lies here (#180)
	if cell in map.marks.get("hall",[]) or cell==map.marks.get("lost_cache",Vector2i(-1,-1)) or cell==map.marks.get("dripping_pool",Vector2i(-1,-1)):return false
	if not map.elevations.is_empty() and not map.flat_landings.has(cell):return false
	for side: Vector2i in SIDES:
		var neighbour:=cell+side
		if neighbour==map.start_cell or map.doors.has(neighbour):return false
		if map.marks.get("floor_cut",{}).has(neighbour) or map.marks.get("formation_gates",{}).has(neighbour):return false
		if map.content_at(neighbour) in [Map.Content.STAIRS_UP,Map.Content.STAIRS_DOWN]:return false
	return true

static func occupied(level: Node3D,size: float) -> Dictionary:
	var cells: Dictionary={}
	for branch in level.get_children():
		if not branch is Node3D or not ("Dressing" in str(branch.name) or str(branch.name) in ["Landmarks","KayKitPilot","FortressOccupation","HallOccupation","Waterworks","ReservoirFinish"]):continue
		for node in branch.get_children():
			if node is Node3D:
				var p: Vector3=level.to_local(node.global_position)
				if absf(p.x)+absf(p.z)>.01:cells[Vector2i(roundi(p.x/size),roundi(p.z/size))]=true
		# Occupation groups can be at the origin with furniture several levels
		# below them. Reserve actual projected mesh bounds, not just group anchors.
		for node: Node3D in branch.find_children("*","Node3D",true,false):
			if node is MeshInstance3D:
				var box: AABB=(level.global_transform.affine_inverse()*node.global_transform)*node.get_aabb()
				for z in range(floori((box.position.z+size*.5)/size),floori((box.end.z+size*.5)/size)+1):
					for x in range(floori((box.position.x+size*.5)/size),floori((box.end.x+size*.5)/size)+1):cells[Vector2i(x,z)]=true
			elif node is SpriteBase3D:
				var p: Vector3=level.to_local(node.global_position)
				cells[Vector2i(roundi(p.x/size),roundi(p.z/size))]=true
	return cells

## `ceiling` is the area's roof height: ceiling-mounted pieces (origin at their pad) hang from it.
static func dress(level: Node3D,map,area: String,seed_value: int,size: float,avoid: Dictionary={},ceiling: float=2.4) -> int:
	var choices:=pool(area)
	if choices.is_empty() or map.marks.has("rest_approach"):return 0
	var used:=occupied(level,size)
	for cell in avoid:used[cell]=true
	var rows:=rows()
	var branch:=Node3D.new();branch.name="StaticVariety";level.add_child(branch)
	var dice:=RandomNumberGenerator.new();dice.seed=hash([seed_value,area,"static-dressing-332"])
	# Every eligible wall-edge cell on the floor, then a seeded shuffle, so the six
	# props spread over the whole floor instead of filling the first rows scanned.
	var candidates: Array[Vector2i]=[]
	for y in range(1,map.height-1):
		for x in range(1,map.width-1):
			var cell:=Vector2i(x,y)
			if not eligible(map,cell,used):continue
			# Keep corners, corridors and all route centres clear: exactly one wall.
			if _walls(map,cell).size()==1:candidates.append(cell)
	for i in range(candidates.size()-1,0,-1):  # Fisher-Yates with the presentation dice
		var j:=dice.randi()%(i+1)
		var swap:=candidates[i];candidates[i]=candidates[j];candidates[j]=swap
	for cell: Vector2i in candidates:
		if branch.get_child_count()>=LIMIT:break
		if used.has(cell):continue
		var id: String=choices[dice.randi()%choices.size()]
		var side: Vector2i=_walls(map,cell)[0]
		var yaw: float=(PI/2 if side.x!=0 else 0.0)+(PI if dice.randi()%2==0 else 0.0)
		var row: Dictionary=rows[id]
		var low:=Vector3(row.min[0],row.min[1],row.min[2]);var high:=Vector3(row.max[0],row.max[1],row.max[2])
		var box: AABB=Transform3D(Basis(Vector3.UP,yaw),Vector3.ZERO)*AABB(low,high-low)
		var thickness: float=box.size.x if side.x!=0 else box.size.z
		var factor:=minf(dice.randf_range(.82,1.0),.48/maxf(.01,thickness))
		var half: float=thickness*factor*.5
		var offset: Vector3=Vector3(side.x,0,side.y)*(size*.5-.08-half)-Vector3(box.get_center().x,0,box.get_center().z)*factor
		var node: Node3D=load(row.scene_path).instantiate()
		var height: float=ceiling if row.get("mount","floor")=="ceiling" else 0.0
		node.position=Vector3(cell.x*size,height,cell.y*size)+offset;node.rotation.y=yaw;node.scale=Vector3.ONE*factor
		node.set_meta("variety_cell",cell);node.set_meta("variety_seed",seed_value);branch.add_child(node);used[cell]=true
	return branch.get_child_count()

static func _walls(map,cell: Vector2i) -> Array[Vector2i]:
	var walls: Array[Vector2i]=[]
	for side: Vector2i in SIDES:
		if map.is_wall(cell+side):walls.append(side)
	return walls
