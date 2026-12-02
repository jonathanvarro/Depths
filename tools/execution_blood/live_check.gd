extends SceneTree
## #339 Execution Halls theme in real Main: the area uses the blood-stained theme, and native
## first-person captures from a few spots (hidden desktop via tools/testing/background_godot.py).
##   -- --script res://tools/execution_blood/live_check.gd -- OUT_DIR
var checks:=0
var failures: Array[String]=[]

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:failures.append(message);push_error(message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var out: String=OS.get_cmdline_user_args()[0];DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(1278,590)
	var main=load("res://scenes/main.tscn").instantiate()
	main.play_opening=false;main.wandering=false;main.floor_seed=339
	root.add_child(main)
	await create_timer(0.5).timeout
	main._go_to_area("execution",main.Arrival.FROM_ABOVE)
	await create_timer(0.5).timeout
	check(main.environment_theme==main.EXECUTION_THEME,"Execution Halls use their own theme")
	var walls: int=0
	for mesh: MeshInstance3D in main._level.find_children("*","MeshInstance3D",true,false):
		if mesh.mesh and mesh.mesh.get_surface_count()>0 and mesh.mesh.surface_get_material(0)==main.EXECUTION_THEME.wall_material:walls+=1
	check(walls>0,"Walls are built from the stained masonry ("+str(walls)+")")
	# The blood layer (execution_dressing.gd): pools, trails and smears, looks only.
	var blood: Node3D=main._level.get_node_or_null("Blood")
	check(blood!=null,"The Execution Halls have a blood layer")
	var kinds:={"pool":0,"drag":0,"smear":0}
	if blood:
		for q: MeshInstance3D in blood.get_children():
			var kind: String=q.get_meta("blood","")
			kinds[kind]=kinds.get(kind,0)+1
			check(q.material_override is StandardMaterial3D and q.material_override.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA,"Blood is an alpha layer: "+kind)
			check(q.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Blood casts no shadow")
			if kind=="smear":
				var top: float=q.position.y+q.mesh.size.y/2.0
				check(q.position.y-q.mesh.size.y/2.0>0.0 and top<main._wall_height(),"Smear stays on the wall face (%.2f-%.2f)"%[q.position.y-q.mesh.size.y/2.0,top])
			else:
				check(q.position.y>0.004 and q.position.y<0.03,"Floor blood lies just above the floor (%.4f)"%q.position.y)
				check(q.material_override.render_priority<0,"Floor blood draws before the low mist, so the mist veils it (owner, 2026-12-02)")
		var stairs: Array=[]
		for y in main._map.height:
			for x in main._map.width:
				var c:=Vector2i(x,y)
				if main._map.content_at(c) in [6,7] or main._map.door_at(c)!=0:stairs.append(main._map.world_at(c,main.CELL_SIZE))
		for q: MeshInstance3D in blood.get_children():
			if q.get_meta("blood")!="smear":
				for at in stairs:check(Vector2(q.position.x-at.x,q.position.z-at.z).length()>0.45,"No floor blood on a stair or door cell")
	check(kinds["pool"]>=8 and kinds["drag"]>=2 and kinds["smear"]>=6,"Plenty of blood: "+str(kinds))
	print("EXECUTION_BLOOD ",kinds)
	main._party_state.supplies.oil=main._party_state.supplies.LANTERN_CAPACITY
	var spots: Array[Vector2i]=[main._party.cell]
	var rooms: Array=[]
	for y in main._map.height:
		for x in main._map.width:
			var c:=Vector2i(x,y)
			if main._map._is_room_cell(c) and main._map.content_at(c)==0:rooms.append(c)
	if rooms.size()>2:spots.append(rooms[rooms.size()/3]);spots.append(rooms[rooms.size()*2/3])
	var hall: Array=[]
	for y in main._map.height:
		for x in main._map.width:
			var c:=Vector2i(x,y)
			if main._map.is_passable(c) and not main._map._is_room_cell(c) and main._map.content_at(c)==0 and main._map.door_at(c)==0:hall.append(c)
	if hall.size()>2:spots.append(hall[hall.size()/2])
	var i:=0
	for cell in spots:
		main._party.place(main._map,cell)
		for turn in 4:
			main._party.facing=turn;main._party.rotation.y=main._party._facing_to_yaw(turn)
			if DisplayServer.get_name()!="headless":
				for f in 8:await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(out.path_join("halls-%d-%d.png"%[i,turn]))
		i+=1
	print("EXECUTION_LIVE ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
