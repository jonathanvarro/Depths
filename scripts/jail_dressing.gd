extends RefCounted
## Cold cells, dirty straw and abandoned possessions; no new actors or rules.
const Base:=preload("res://scripts/dressing.gd")
const DIR:="res://art/props/jail-production-v1/"

static func dress(level: Node3D,map,_depth: int,seed: int,size: float,_height: float,avoid: Dictionary={}) -> int:
	var root:=Node3D.new();root.name="Dressing";level.add_child(root)
	var count:=0
	for y in map.height:
		for x in map.width:
			var c:=Vector2i(x,y)
			if count>=18 or not Base._clear(map,c) or avoid.has(c) or map.in_story_site(c,0) or map.solid.has(c):continue
			var sides:=Base._wall_sides(map,c)
			if sides.is_empty() or posmod(hash([seed,c,"jail"]),4)!=0:continue
			if Base.SIDES.any(func(d):return map.content_at(c+d)!=0 or map.door_at(c+d)!=0 or map.solid.has(c+d)):continue
			var side: Vector2i=sides[0]
			var id: String=["shackles","straw-pallet","belongings","confiscated-store","remains"][posmod(hash([seed,c,"cell"]),5)]
			if map.encounter_zones.has(c):id="shackles"
			var node: Node3D=load(DIR+id+".tscn").instantiate()
			node.position=map.world_at(c,size)+Vector3(side.x,0,side.y)*(.95 if id=="shackles" else .74)
			node.rotation.y=Base._yaw_facing(-side)
			node.set_meta("jail_piece",id);node.set_meta("cell",c);node.set_meta("wall_side",side)
			root.add_child(node)
			if node.has_method("set_motion"):node.set_motion(false)
			count+=1
	return count
