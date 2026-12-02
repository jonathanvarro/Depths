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
	main._party_state.supplies.oil=main._party_state.supplies.LANTERN_CAPACITY
	var spots: Array[Vector2i]=[main._party.cell]
	var rooms: Array=[]
	for y in main._map.height:
		for x in main._map.width:
			var c:=Vector2i(x,y)
			if main._map._is_room_cell(c) and main._map.content_at(c)==0:rooms.append(c)
	if rooms.size()>2:spots.append(rooms[rooms.size()/3]);spots.append(rooms[rooms.size()*2/3])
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
