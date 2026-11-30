extends SceneTree
## Real seeded production placements; no owner profile, no active display.
const Q := preload("res://scripts/quests.gd")
const Save := preload("res://scripts/save_game.gd")
var failures: Array[String]=[]
var checks:=0
var seen:={}

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)

func _initialize() -> void:call_deferred("entry")

func entry() -> void:
	await run();await process_frame;await process_frame
	quit(0 if failures.is_empty() else 1)

func run() -> void:
	Save.set_save_path("user://fortress_layout_check.dat");Save.set_continue_requested(false)
	var main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;main.floor_seed=31
	root.add_child(main);await process_frame;await process_frame
	Q.set_stage(main._camp_state,"left_behind",Q.Stage.RESOLVED);Q.set_stage(main._camp_state,"lower_gate",Q.Stage.ACTIVE)
	for seed in range(20):
		main._site_seed=seed*7919+31;main._floors.erase(4)
		main._go_to_area("fortress",main.Arrival.FROM_ABOVE);await process_frame
		var map=main._map
		var normal: Dictionary=map.doors.duplicate()
		for c in map.doors:
			if c not in map.marks["gates"]:map.doors[c]=main.DungeonMap.Door.OPEN
		var reach: Dictionary=map.walking_distances(map.find_content(main.DungeonMap.Content.STAIRS_UP))
		check(reach.has(main._exit_to("jail")),"Jail independent of King's gate seed "+str(seed))
		for c in map.events:
			if map.events[c].resource_path.ends_with("quest_lower_gate.tres"):
				# The solid quest object itself is approached from an accessible neighbour.
				check(main.Party.DIRECTIONS.any(func(d):return reach.has(c+d)),"water gate approach outside throne hall seed "+str(seed))
		map.doors=normal
		var dress: Array=main._level.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("fortress_occupation"))
		check(dress.size()>0,"visible occupation seed "+str(seed))
		var signature: Array=[]
		for node: Node3D in dress:
			var id: String=node.get_meta("fortress_occupation");seen[id]=true
			var c: Vector2i=node.get_meta("cell")
			check(map.door_at(c)==0 and map.content_at(c)==0 and not map.in_story_site(c,0),"clear usable cell "+id)
			if node.get_parent().name!="HallOccupation" and id!="banner":check(not map.encounter_zones.has(c),"furniture outside fights")
			var centre: Vector3=map.world_at(c,main.CELL_SIZE)
			for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
				if not mesh.is_visible_in_tree():continue
				var bounds: AABB=mesh.global_transform*mesh.get_aabb()
				check(bounds.position.y>=-.04 and bounds.end.y<=main.WALL_HEIGHT,"floor/roof "+id)
				var dx:=maxf(bounds.position.x-centre.x,maxf(0,centre.x-bounds.end.x));var dz:=maxf(bounds.position.z-centre.z,maxf(0,centre.z-bounds.end.z))
				check(Vector2(dx,dz).length()>=.32,"actual travel clearance "+id)
			signature.append([id,node.position,node.rotation.y])
		var names: Array=[]
		for landmark: Dictionary in map.landmarks:
			if landmark.id.begins_with("fortress_"):
				check(landmark.cells.all(func(c):return not map.in_story_site(c,0)),"room discovery excludes quest sites")
				check(landmark.centre in landmark.cells,"room marker matches furnished space")
				landmark.seen=true;names.append(landmark.id)
		main._build_level();await process_frame
		var second: Array=main._level.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("fortress_occupation")).map(func(n):return [n.get_meta("fortress_occupation"),n.position,n.rotation.y])
		check(signature==second,"restored dressing stable seed "+str(seed))
		check(names.all(func(id):return map.landmarks.any(func(l):return l.id==id and l.seen)),"discovered room names survive rebuild")
	for id in ["drum-stand","bunk","mess-table","weapon-rack","latrine","banner","brazier"]:check(seen.has(id),"seeded live coverage "+id)
	var result:={"checks":checks,"maps":20,"failures":failures,"live_assets":seen.keys()}
	FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("FORTRESS_LAYOUT "+JSON.stringify(result));main.queue_free();await process_frame;await process_frame
