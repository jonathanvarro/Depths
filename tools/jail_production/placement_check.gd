extends SceneTree
const Save:=preload("res://scripts/save_game.gd")
var checks:=0
var failures: Array[String]=[]
var counts:={}
var key_maps:=0
func _initialize() -> void:call_deferred("entry")
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func entry() -> void:
	await run();await process_frame;await process_frame;quit(0 if failures.is_empty() else 1)
func run() -> void:
	Save.set_save_path("user://jail_placement_check.dat");Save.set_continue_requested(false)
	var main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;main.floor_seed=31;root.add_child(main);await process_frame;await process_frame
	for seed in range(16):
		main._site_seed=seed*103+31;main._floors.erase("jail");main._go_to_area("jail",main.Arrival.FROM_ABOVE);await process_frame
		var map=main._map
		check(main.environment_theme==main.JAIL_THEME,"distinct Jail theme")
		check(main.Puzzles.solve(map._rows,map.marks.get("puzzles",[])).ok,"existing puzzle reachability retained")
		if map.marks.get("puzzles",[]).any(func(p):return p.kind=="key"):key_maps+=1
		var signature: Array=[]
		for node: Node3D in main._level.get_node("Dressing").get_children():
			var c: Vector2i=node.get_meta("cell");var id: String=node.get_meta("jail_piece");counts[id]=counts.get(id,0)+1
			check(not map.in_story_site(c,0) and map.content_at(c)==0 and map.door_at(c)==0 and not map.solid.has(c),"clear interaction cell "+id)
			if id!="shackles":check(not map.encounter_zones.has(c),"floor furniture outside fight rooms")
			var centre: Vector3=map.world_at(c,main.CELL_SIZE)
			for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
				if not mesh.is_visible_in_tree():continue
				var b: AABB=mesh.global_transform*mesh.get_aabb()
				check(b.position.y>=-.04 and b.end.y<=main.WALL_HEIGHT,"floor/ceiling mount "+id)
				var dx:=maxf(b.position.x-centre.x,maxf(0,centre.x-b.end.x));var dz:=maxf(b.position.z-centre.z,maxf(0,centre.z-b.end.z))
				check(Vector2(dx,dz).length()>=.32,"real walking clearance "+id)
			signature.append([id,node.position,node.rotation.y])
		main._build_level();await process_frame
		var second: Array=main._level.get_node("Dressing").get_children().map(func(n):return [n.get_meta("jail_piece"),n.position,n.rotation.y])
		check(signature==second,"stable saved-map dressing")
	for id in ["shackles","straw-pallet","belongings","confiscated-store","remains"]:check(counts.has(id),"live coverage "+id)
	var result:={"checks":checks,"failures":failures,"maps":16,"key_maps":key_maps,"pieces":counts}
	FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE).store_string(JSON.stringify(result,"  "));print("JAIL_PLACEMENT "+JSON.stringify(result))
	main.queue_free();await process_frame;await process_frame
