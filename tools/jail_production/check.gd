extends SceneTree
const DIR:="res://art/props/jail-production-v1/"
const Save:=preload("res://scripts/save_game.gd")
var checks:=0
var failures: Array[String]=[]
var captures: Array[String]=[]
var output: String
var main
var complete:=false

func _initialize() -> void:
	output=OS.get_cmdline_user_args()[0];DirAccess.make_dir_recursive_absolute(output);call_deferred("run")
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func settle(n:=4) -> void:
	for i in n:await process_frame
func shot(id: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await settle();await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(id+".png"));captures.append(id+".png")

func assets() -> void:
	var stage:=Node3D.new();root.add_child(stage)
	var world:=WorldEnvironment.new();var env:=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("171d1c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("a3aeae");env.ambient_light_energy=.65;world.environment=env;stage.add_child(world)
	var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-40,-25,0);sun.light_energy=1.0;stage.add_child(sun)
	var camera:=Camera3D.new();camera.fov=42;stage.add_child(camera);camera.position=Vector3(2.6,2.1,3.8);camera.look_at(Vector3(0,.9,0));camera.current=true
	var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(DIR+"catalog.json"))
	for entry: Dictionary in catalog.assets:
		check(FileAccess.get_sha256(DIR+entry.id+".glb")==entry.sha256,"hash "+entry.id)
		var model: Node3D=load(DIR+entry.id+".glb").instantiate();stage.add_child(model)
		var triangles:=0
		for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			for s in mesh.mesh.get_surface_count():
				var arrays:=mesh.mesh.surface_get_arrays(s)
				check(arrays[Mesh.ARRAY_TEX_UV]!=null and arrays[Mesh.ARRAY_COLOR]!=null,"physical UV/colour "+entry.id)
				triangles+=arrays[Mesh.ARRAY_INDEX].size()/3 if arrays[Mesh.ARRAY_INDEX]!=null else arrays[Mesh.ARRAY_VERTEX].size()/3
		check(triangles==entry.triangles and triangles<6000,"imported budget "+entry.id);model.free()
	for id in ["cell-closed","cell-open","cell-broken","shackles","warden-desk","straw-pallet","belongings","confiscated-store","cell-jammed"]:
		var node: Node3D=load(DIR+id+".tscn").instantiate();node.state=node.states[-1];stage.add_child(node);await settle()
		check(node.state==node.states[-1],"pre-ready restore "+id)
		check(not node.set_state("invented"),"invalid state "+id)
		check(node.find_children("*","Sprite3D",true,false).is_empty(),"solid scene "+id)
		for state: String in node.states:
			node.set_state(state);node.set_motion(false);await settle()
			var visible:=0
			for child in node.get_children():
				if child.has_meta("appearance_state") and child.visible:visible+=1
			check(visible==1 and not node.is_processing(),"exclusive still "+id+state)
			if id=="cell-closed":
				for yaw in [0.0,PI/2,PI,PI*1.5]:
					node.rotation.y=yaw;var body:=StaticBody3D.new();root.add_child(body)
					for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
						if not mesh.is_visible_in_tree():continue
						var shape:=CollisionShape3D.new();shape.shape=mesh.mesh.create_trimesh_shape();body.add_child(shape);shape.global_transform=mesh.global_transform
					await physics_frame
					var ray:=PhysicsRayQueryParameters3D.create(node.to_global(Vector3(.06,1.3,1.1)),node.to_global(Vector3(.06,1.3,-1.1)))
					var hit:=stage.get_world_3d().direct_space_state.intersect_ray(ray)
					check(not hit.is_empty() if state=="closed" else hit.is_empty(),"four-wall real aperture "+state);body.free()
			node.rotation.y=0
			var bounds:=AABB();var first:=true
			for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
				check(mesh.material_override!=null,"opaque worked material assigned "+id)
				if not mesh.is_visible_in_tree():continue
				var actual: AABB=mesh.global_transform*mesh.get_aabb()
				bounds=actual if first else bounds.merge(actual);first=false
			var centre:=bounds.get_center();var distance:=maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))*1.9
			camera.position=centre+Vector3(2.6,1.5,3.8).normalized()*distance;camera.look_at(centre)
			await shot(id+"-"+state)
		node.free()
	stage.queue_free();await settle()

func game(continued:=false) -> void:
	Save.set_continue_requested(continued);main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;main.floor_seed=31;root.add_child(main);await settle(8)

func piece(cell: Vector2i) -> Node3D:return main._level.get_node("Puzzle_%d_%d"%[cell.x,cell.y])

func live() -> void:
	Save.set_save_path("user://jail_production_check.dat");await game()
	var puzzle: Dictionary={}
	for seed in range(31,63):
		main._site_seed=seed;main._floors.erase("jail")
		main._go_to_area("jail",main.Arrival.FROM_ABOVE);await settle(2)
		for p: Dictionary in main._map.marks.get("puzzles",[]):
			if p.kind=="key":puzzle=p;break
		if not puzzle.is_empty():break
	check(main.environment_theme==main.JAIL_THEME,"live Jail theme")
	check(not puzzle.is_empty(),"live locked cell and keys")
	if puzzle.is_empty():return
	var door: Vector2i=puzzle.door;var keys: Vector2i=puzzle.key
	check(piece(door).get_meta("asset_id")=="cell-closed" and piece(door).state=="closed","live locked grille")
	check(piece(keys).get_meta("asset_id")=="warden-desk" and piece(keys).state=="keys","live jailer desk keys")
	for direction in main.Party.DIRECTIONS:
		if main._map.is_passable(keys-direction):main._party.place(main._map,keys-direction);main._face_toward(keys);break
	await shot("live-keys-before")
	main._work_puzzle(door);check(not puzzle.open,"locked until key")
	main._work_puzzle(keys);check(puzzle.held and piece(keys).state=="empty","keys taken, desk retained")
	main._save_now();main.queue_free();await settle();await game(true)
	check(piece(keys).state=="empty" and piece(door).state=="closed","held key reload keeps empty desk and shut door")
	main._work_puzzle(door);check(piece(door).state=="open" and not main._map.solid.has(door),"existing key opens solid grille")
	main._save_now();main.queue_free();await settle();await game(true)
	check(piece(door).state=="open" and piece(keys).state=="empty","open cell and empty desk survive reload")
	var held_map=main._map
	var exit: Vector2i=main._exit_to("execution")
	main._party.place(main._map,exit);main._on_party_entered_cell(exit);await settle()
	check(main._prompt.visible and main._prompt_label.text.contains("Execution Halls"),"exceptional boss warning retained")
	main._answer_prompt(false);await settle()
	main._go_to_area("fortress",main.Arrival.FROM_BELOW,"jail");await settle()
	main._go_to_area("jail",main.Arrival.FROM_ABOVE);await settle()
	check(main._map==held_map and piece(door).state=="open","paired return keeps Jail progress")
	for dimensions in [Vector2i(1278,590),Vector2i(844,390),Vector2i(667,375)]:
		root.size=dimensions;main.simulate_phone_safe_area=true
		for target in [door,keys]:
			for direction in main.Party.DIRECTIONS:
				if main._map.is_passable(target-direction):
					main._party.place(main._map,target-direction);main._face_toward(target);break
			await settle(8);await shot(("cell" if target==door else "desk")+"-%dx%d"%[dimensions.x,dimensions.y])
	main.SaveGame.set_save_path(output.path_join("export-save.dat"));main._save_now()
	main.queue_free();await settle();complete=true

func run() -> void:
	AudioServer.set_bus_mute(0,true);await assets();await live();check(complete,"all live phases completed")
	var report:={"checks":checks,"failures":failures,"captures":captures}
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("JAIL_VALIDATION "+JSON.stringify(report));quit(0 if failures.is_empty() else 1)
