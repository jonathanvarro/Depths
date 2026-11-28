extends RefCounted
## Sparse occupied stronghold, at real walls and outside each cell's travel
## cylinder. Uses its own deterministic selection, no gameplay/map mutation.
const Base := preload("res://scripts/dressing.gd")
const Settings := preload("res://scripts/settings.gd")
const DIR := "res://art/props/fortress-production-v1/"
const ROOMS := [["drum-hall","drum-stand","banner","brazier"],
	["barracks","bunk","bunk","banner"],
	["mess","mess-table","brazier","latrine"],
	["armoury","weapon-rack","weapon-rack","banner"],
	["gate-yard","weapon-rack","banner","brazier"]]

static func dress(level: Node3D,map,_depth: int,seed: int,size: float,_height: float,avoid: Dictionary={}) -> int:
	var root := Node3D.new(); root.name="Dressing"; level.add_child(root)
	var seen := {}; var rooms: Array=[]
	for y in map.height:
		for x in map.width:
			var c:=Vector2i(x,y)
			if seen.has(c) or not map._is_room_cell(c): continue
			var room: Array=map.room_around(c)
			for p in room: seen[p]=true
			if room.any(func(p): return p in map.marks.get("hall",[])): continue
			rooms.append(room)
	rooms.sort_custom(func(a,b): return posmod(hash([seed,a[0],"occupied"]),1000003)<posmod(hash([seed,b[0],"occupied"]),1000003))
	var count:=0;var furnished:=0
	for i in mini(rooms.size(),6):
		var has_space: bool=rooms[i].any(func(c):return not map.encounter_zones.has(c) and Base._clear(map,c) and not map.in_story_site(c,0) and not avoid.has(c) and not Base._wall_sides(map,c).is_empty())
		var theme: Array=ROOMS[furnished%ROOMS.size()] if has_space else ["watch-wall","banner","banner"]
		var zone := Node3D.new(); zone.name=theme[0]; zone.set_meta("landmark",theme[0]); root.add_child(zone)
		var used:={}; var placed:=0;var furniture:=false
		for c: Vector2i in rooms[i]:
			if placed>=theme.size()-1: break
			if not Base._clear(map,c) or map.in_story_site(c,0) or avoid.has(c) or map.solid.has(c): continue
			if map.marks.get("wall_lights",{}).has(c): continue
			if map.doors.has(c) or map.contents.has(c) or map.events.has(c): continue
			var sides:=Base._wall_sides(map,c)
			if sides.is_empty() or used.has(c): continue
			var side: Vector2i=sides[0]
			if Base.SIDES.any(func(d): return map.content_at(c+d)!=0 or map.door_at(c+d)!=0): continue
			var id: String=theme[placed+1]
			# Fight rooms get shallow wall banners only, keeping the full
			# actor envelope clear. Furniture belongs in unoccupied rooms.
			if map.encounter_zones.has(c): id="banner"
			var distance:=.96 if id=="banner" else .74
			var at: Vector3=map.world_at(c,size)+Vector3(side.x,0,side.y)*distance
			var node:=put(zone,id,at,Base._yaw_facing(-side))
			node.set_meta("cell",c);node.set_meta("wall_side",side)
			used[c]=true;placed+=1;count+=1
			furniture=furniture or id!="banner"
		if has_space and placed>0:furnished+=1
		if placed==0:zone.queue_free()
		elif furniture:
			var names:={"drum-hall":"The drum hall","barracks":"The goblin bunks","mess":"The goblins' mess","armoury":"The armoury","gate-yard":"The gate yard"}
			var ident:="fortress_"+str(theme[0])+"_"+str(rooms[i][0])
			# Existing discovery/map authority; rebuild retains seen records.
			var cells: Array=rooms[i].filter(func(c):return not map.in_story_site(c,0) and not avoid.has(c))
			map.landmarks.append({"id":ident,"name":names[theme[0]],"cells":cells,"centre":used.keys()[0],"seen":map.marks.get("fortress_seen_landmarks",{}).has(ident)})
	return count

static func put(parent: Node3D,id: String,at: Vector3,yaw: float) -> Node3D:
	var node: Node3D=load(DIR+id+".tscn").instantiate()
	node.position=at;node.rotation.y=yaw
	node.set_meta("fortress_occupation",id)
	parent.add_child(node)
	node.set_motion(Settings.get_value("flashes"))
	return node

static func hall(level: Node3D,map,size: float,defeated: bool) -> void:
	var root:=Node3D.new();root.name="HallOccupation";level.add_child(root)
	var count:=0
	var seat: Vector2i=preload("res://scripts/fortress_dressing.gd").throne_seat(map)
	var king: Vector2i=preload("res://scripts/fortress_dressing.gd").king_cell(map)
	for c: Vector2i in map.marks.get("hall",[]):
		if count>=5: break
		if c==king or map.content_at(c)!=0 or map.solid.has(c):continue
		var structure:=level.get_node_or_null("Fortress3D")
		var occupied: bool=structure and structure.get_children().any(func(n):return n is Node3D and n.position.y<.5 and Vector2i(roundi(n.position.x/size),roundi(n.position.z/size))==c)
		if map.marks.get("gates",[]).any(func(g):return absi(g.x-c.x)+absi(g.y-c.y)<=1):continue
		var sides:=Base._wall_sides(map,c)
		if sides.is_empty():continue
		var side: Vector2i=sides[0]
		var id:="banner" if occupied or count%2==0 or c==seat else "brazier"
		var distance:=.96 if id=="banner" else .74
		var node:=put(root,id,map.world_at(c,size)+Vector3(side.x,0,side.y)*distance,Base._yaw_facing(-side))
		node.set_meta("cell",c);node.set_meta("wall_side",side)
		count+=1
	set_victory(level,defeated)

static func set_victory(level: Node3D,defeated: bool) -> void:
	var root:=level.get_node_or_null("HallOccupation")
	if not root:return
	for node in root.get_children():
		var id: String=node.get_meta("fortress_occupation","")
		if id=="banner":node.set_state("torn" if defeated else "fresh")
		if id=="brazier":node.set_state("cold" if defeated else "lit")
