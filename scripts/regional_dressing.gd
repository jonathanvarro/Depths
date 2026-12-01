extends RefCounted
## #336: independent sparse cosmetic dressing after the established dressers.
const Base := preload("res://scripts/static_dressing_variety.gd")
const DIR := "res://art/dressing/regional-production-v1/"
const LIMIT := 4
static func pool(area: String) -> Array:
	match area:
		"hollows","grove":return ["hollows-cup-fungus","hollows-split-bole","hollows-hanging-lobe"]
		"jail":return ["jail-ration-bowl","jail-wooden-headrest","jail-folded-blanket"]
		"galleries","reservoir":return ["waterworks-drain-elbow","waterworks-fish-trap","waterworks-mooring-post"]
	return []
static func occupied(level: Node3D,size: float) -> Dictionary:
	var used:=Base.occupied(level,size)
	var general:=level.get_node_or_null("StaticVariety")
	if general:
		for node in general.get_children():used[node.get_meta("variety_cell")]=true
	return used
static func dress(level: Node3D,map,area: String,seed_value: int,size: float,height: float,avoid: Dictionary={}) -> int:
	var choices:=pool(area)
	if choices.is_empty() or map.marks.has("rest_approach"):return 0
	var used:=occupied(level,size)
	for cell in avoid:used[cell]=true
	var catalogue: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(DIR+"catalog.json"))
	var rows: Dictionary={}
	for row: Dictionary in catalogue.assets:rows[row.id]=row
	var candidates: Array[Vector2i]=[]
	for y in range(1,map.height-1):
		for x in range(1,map.width-1):
			var cell:=Vector2i(x,y)
			if Base.eligible(map,cell,used) and Base._walls(map,cell).size()==1:candidates.append(cell)
	var dice:=RandomNumberGenerator.new();dice.seed=hash([seed_value,area,"regional-dressing-336"])
	for i in range(candidates.size()-1,0,-1):
		var j:=dice.randi()%(i+1);var swap:=candidates[i];candidates[i]=candidates[j];candidates[j]=swap
	var branch:=Node3D.new();branch.name="RegionalDressing";level.add_child(branch)
	for cell: Vector2i in candidates:
		if branch.get_child_count()>=LIMIT:break
		var id: String=choices[dice.randi()%choices.size()];var row: Dictionary=rows[id]
		var side: Vector2i=Base._walls(map,cell)[0]
		var yaw:=dice.randf_range(-.22,.22)+(PI*.5 if side.x<0 else -PI*.5 if side.x>0 else 0.0 if side.y<0 else PI)
		var low:=Vector3(row.min[0],row.min[1],row.min[2]);var high:=Vector3(row.max[0],row.max[1],row.max[2])
		var box: AABB=Transform3D(Basis(Vector3.UP,yaw),Vector3.ZERO)*AABB(low,high-low)
		var thickness: float=box.size.x if side.x!=0 else box.size.z
		var factor:=minf(dice.randf_range(.88,1.0),.48/maxf(.01,thickness))
		var ceiling: bool=row.mount=="ceiling"
		if ceiling:factor=minf(factor,maxf(0,height-2.0)/maxf(.01,box.size.y))
		if factor<.1:continue
		var offset:=Vector3(side.x,0,side.y)*(size*.5-.08-thickness*factor*.5)-Vector3(box.get_center().x,0,box.get_center().z)*factor
		var node: Node3D=load(DIR+id+".tscn").instantiate()
		node.position=map.world_at(cell,size)+offset+Vector3(0,height if ceiling else 0,0)
		node.rotation.y=yaw;node.scale=Vector3.ONE*factor
		node.set_meta("regional_cell",cell);node.set_meta("regional_ceiling",ceiling);branch.add_child(node);used[cell]=true
	return branch.get_child_count()
