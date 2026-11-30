extends SceneTree
## Native solid-model and actual Main/state/save/branch review, private profile.
const DIR := "res://art/props/fortress-production-v1/"
const Save := preload("res://scripts/save_game.gd")
const Q := preload("res://scripts/quests.gd")
const Occupation := preload("res://scripts/fortress_occupation.gd")
var checks:=0
var failures: Array[String]=[]
var captures: Array[String]=[]
var output: String
var main
var stage: Node3D
var camera: Camera3D
var live_complete:=false

func _initialize() -> void:
	output=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	call_deferred("run")

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)

func settle(frames:=4) -> void:
	for i in frames:await process_frame

func shot(id: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await settle();await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(id+".png"));captures.append(id+".png")

func colliders(node: Node3D) -> StaticBody3D:
	var body:=StaticBody3D.new();root.add_child(body)
	for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		if not mesh.is_visible_in_tree():continue
		var shape:=CollisionShape3D.new();shape.shape=mesh.mesh.create_trimesh_shape();body.add_child(shape)
		shape.global_transform=mesh.global_transform
	return body

func solid_assets() -> void:
	stage=Node3D.new();root.add_child(stage)
	var world:=WorldEnvironment.new();var environment:=Environment.new()
	environment.background_mode=Environment.BG_COLOR;environment.background_color=Color("171e1c")
	environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color=Color("a7aba2");environment.ambient_light_energy=.65
	world.environment=environment;stage.add_child(world)
	var light:=DirectionalLight3D.new();light.rotation_degrees=Vector3(-45,-25,0);light.light_energy=1.1;stage.add_child(light)
	camera=Camera3D.new();camera.fov=42;camera.position=Vector3(2.5,2.0,3.5);stage.add_child(camera);camera.look_at(Vector3(0,.9,0));camera.current=true
	var floor:=MeshInstance3D.new();var plane:=PlaneMesh.new();plane.size=Vector2(4,4);floor.mesh=plane
	var matte:=StandardMaterial3D.new();matte.albedo_color=Color("383b33");matte.roughness=1;floor.material_override=matte;floor.position.y=-.012;stage.add_child(floor)
	var catalogue: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(DIR+"catalog.json"))
	for row: Dictionary in catalogue.assets:
		check(FileAccess.get_sha256(DIR+row.id+".glb")==row.sha256,"model bytes "+row.id)
		var model: Node3D=load(DIR+row.id+".glb").instantiate();stage.add_child(model)
		var actual:=0
		for mesh: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
			for s in mesh.mesh.get_surface_count():
				var arrays:=mesh.mesh.surface_get_arrays(s)
				actual+=arrays[Mesh.ARRAY_INDEX].size()/3 if arrays[Mesh.ARRAY_INDEX]!=null else arrays[Mesh.ARRAY_VERTEX].size()/3
				check(arrays[Mesh.ARRAY_TEX_UV]!=null and arrays[Mesh.ARRAY_COLOR]!=null,"physical UVs and vertex colours "+row.id)
		check(actual==row.triangles and actual<6000,"imported budget "+row.id)
		model.free()
	for id in ["hall-closed","hall-open","gate-barred","gate-broken","jail-onward","jail-return","galleries-onward","galleries-return","banner","bunk","weapon-rack","drum-stand","brazier","mess-table","latrine"]:
		floor.visible=not id.ends_with("onward") # Caller floor is omitted at a real descent.
		var node: Node3D=load(DIR+id+".tscn").instantiate()
		node.set_state(node.states[-1]);stage.add_child(node);await settle()
		check(node.state==node.states[-1],"before-ready state "+id)
		check(not node.set_state("invented") and node.state==node.states[-1],"invalid state rejected "+id)
		check(node.find_children("*","Sprite3D",true,false).is_empty(),"solid scene "+id)
		for state: String in node.states:
			node.set_state(state);node.set_motion(false);await settle()
			var visible:=0
			for child in node.get_children():
				if child.has_meta("appearance_state") and child.visible:visible+=1
			check(visible==1 and not node.is_processing(),"exclusive still state "+id+state)
			for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
				check(mesh.material_override!=null,"material assigned "+id)
				if mesh.material_override is StandardMaterial3D:check(mesh.material_override.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED,"opaque material "+id)
			if id in ["hall-closed","gate-barred"]:
				for yaw in [0.0,PI/2,PI,PI*1.5]:
					node.rotation.y=yaw
					var body:=colliders(node);await physics_frame
					var x:=.05 if id=="hall-closed" else 0.0
					var ray:=PhysicsRayQueryParameters3D.create(node.to_global(Vector3(x,1.2,1.1)),node.to_global(Vector3(x,1.2,-1.1)))
					var hit:=stage.get_world_3d().direct_space_state.intersect_ray(ray)
					check(hit.is_empty() if state!=node.states[0] else not hit.is_empty(),"real closed/open aperture four walls "+id+state)
					body.free()
			node.rotation.y=0
			if id in ["hall-closed","gate-barred","banner","brazier"]:await shot(id+"-"+state)
		if id not in ["hall-closed","gate-barred","banner","brazier"]:await shot(id)
		node.free()
	stage.queue_free();await settle()

func game(continued:=false) -> void:
	Save.set_continue_requested(continued)
	main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;main.floor_seed=31
	root.add_child(main);await settle(8)

func view(cell: Vector2i,toward: Vector2i) -> void:
	main._party.place(main._map,cell)
	var facing: int=main.Party.DIRECTIONS.find(toward)
	main._party.facing=facing;main._party.rotation.y=-facing*PI/2

func lower_gate() -> Vector2i:
	for c: Vector2i in main._map.events:
		if main._map.events[c].resource_path.ends_with("quest_lower_gate.tres"):return c
	return main._exit_to("galleries")

func live() -> void:
	Save.set_save_path("user://fortress_production_check.dat");await game()
	Q.set_stage(main._camp_state,"left_behind",Q.Stage.RESOLVED)
	Q.set_stage(main._camp_state,"lower_gate",Q.Stage.ACTIVE)
	main._go_to_area("fortress",main.Arrival.FROM_ABOVE);await settle(8)
	check(main.environment_theme.closed_scene.resource_path.begins_with(DIR),"live theme solid doors")
	check(main.environment_theme.dressing_script==Occupation,"live occupied stronghold dresser")
	var dressed: Array=main._level.find_children("*","Node3D",true,false).filter(func(n):return n.has_meta("fortress_occupation"))
	print("LIVE_OCCUPATION ",dressed.map(func(n):return n.get_meta("fortress_occupation")))
	check(dressed.size()>=6,"visible live occupation and hall dressing")
	var gate: Vector2i=main._map.marks["gates"][0]
	check(main._level._door_nodes[gate].get_meta("asset_id")=="gate-barred","actual King's gate model")
	var from:=Vector2i(-1,-1)
	for d in main.Party.DIRECTIONS:
		if main._map.is_passable(gate-d) and gate-d not in main._map.marks["hall"]:from=gate-d;break
	check(from.x>=0,"gate approach exists")
	view(from,gate-from);await shot("live-gate-barred")
	var jail: Vector2i=main._exit_to("jail")
	var lower:=lower_gate();check(lower.x>=0,"Galleries gate/exit exists")
	Q.set_flag(main._camp_state,"lower_gate","seen");main._open_gate_stair(lower);await settle()
	check(not main._camp_state.queen_defeated and not main._camp_state.gate_broken,"Galleries opening independent of King")
	check(main._map.marks["descent_art"][jail].ends_with("jail-onward.tscn") and main._map.marks["descent_art"][lower].ends_with("galleries-onward.tscn"),"distinct actual route bindings")
	for pair in [[jail,"live-jail-route"],[lower,"live-galleries-route"]]:
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if main._map.is_passable(pair[0]-d):
				view(pair[0]-d,d);await shot(pair[1]);break
	for id in ["drum-stand","bunk"]:
		for node: Node3D in main._level.find_children("*","Node3D",true,false):
			if not node.has_meta("fortress_occupation"):continue
			if node.get_meta("fortress_occupation")!=id:continue
			var c: Vector2i=node.get_meta("cell");var side: Vector2i=node.get_meta("wall_side")
			if main._map.is_passable(c-side):view(c-side,side);await shot("live-"+id)
			break
	# Permit ordinary puzzle obstructions for this topology audit, keeping every King's gate barred.
	var doors: Dictionary=main._map.doors.duplicate()
	for c: Vector2i in main._map.doors:
		if c not in main._map.marks["gates"]:main._map.doors[c]=main.DungeonMap.Door.OPEN
	var reachable: Dictionary=main._map.walking_distances(main._map.find_content(main.DungeonMap.Content.STAIRS_UP))
	check(reachable.has(jail) and reachable.has(lower),"both routes reachable with King's gate barred")
	main._map.doors=doors
	for node: Node3D in main._level.find_children("*","Node3D",true,false):
		if not node.has_meta("fortress_occupation"):continue
		var c: Vector2i=node.get_meta("cell",Vector2i(-1,-1))
		if c.x<0:continue
		check(main._map.door_at(c)==0 and main._map.content_at(c)==0,"occupation clear of interactions")
		# Closest point on every actual mesh stays outside the walking cylinder.
		var centre: Vector3=main._map.world_at(c,main.CELL_SIZE)
		for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
			if not mesh.is_visible_in_tree():continue
			var bounds: AABB=mesh.global_transform*mesh.get_aabb()
			var dx:=maxf(bounds.position.x-centre.x,maxf(0,centre.x-bounds.end.x))
			var dz:=maxf(bounds.position.z-centre.z,maxf(0,centre.z-bounds.end.z))
			check(Vector2(dx,dz).length()>=.32,"rendered furniture clears walking cylinder "+node.get_meta("fortress_occupation"))
	main.SaveGame.set_save_path(output.path_join("export-barred.dat"));main._save_now();main.SaveGame.set_save_path("user://fortress_production_check.dat")
	main._go_to_area("jail",main.Arrival.FROM_ABOVE);await settle()
	check(main._map.marks["ascent_art"].ends_with("jail-return.tscn"),"Jail paired return model")
	main._go_to_area("fortress",main.Arrival.FROM_BELOW,"jail");await settle()
	check(main._party.cell==jail,"Jail paired arrival")
	main._go_to_area("galleries",main.Arrival.FROM_ABOVE);await settle()
	check(main._map.marks["ascent_art"].ends_with("galleries-return.tscn"),"Galleries paired return model")
	main._go_to_area("fortress",main.Arrival.FROM_BELOW,"galleries");await settle()
	check(main._party.cell==lower,"Galleries paired arrival")
	# A previously saved converted gate lacked its replacement package note.
	main._map.packages.erase("gate_stair");main._map.marks["sites"].erase("gate_stair")
	var retained=main._map
	main._go_to_area("fortress",main.Arrival.FROM_BELOW,"galleries");await settle()
	check(main._map==retained and main._party.cell==lower and "gate_stair" in main._map.packages,"legacy converted gate repaired in place")
	main._break_gates();await settle(8)
	check(main._level._door_nodes[gate].state=="broken" and main._map.is_passable(gate),"gate victory restores broken solid model")
	view(from,gate-from);await shot("live-gate-broken")
	main._save_now();main.queue_free();await settle();await game(true)
	check(main._camp_state.gate_broken and main._level._door_nodes[gate].state=="broken","actual saved gate reload")
	# Existing King's formation: King before throne, guards between, unchanged.
	var types: Array[EnemyType]=[];types.assign(main.QUEEN_FIGHT)
	var state=main.CombatState.new(main._party_state,types)
	var fallback: Array[Vector2i]=[]
	var spots: Array=main._throne_spots(state,fallback)
	check(spots.size()==state.foes.size() and spots.has(main.FortressDressing.king_cell(main._map)),"King and guard formation retained")
	state=null
	var hall: Array=main._map.marks["hall"]
	var seat: Vector2i=main.FortressDressing.throne_seat(main._map)
	var king: Vector2i=main.FortressDressing.king_cell(main._map)
	var toward: Vector2i=main.FortressDressing._toward_nearest(seat,main._map.marks["gates"])
	var position: Vector2i=king+toward*2
	if position not in hall:position=king+toward
	if position not in hall:position=from
	view(position,-toward);await shot("live-kings-hall")
	main._queen_defeated();await settle()
	check(main._results.visible and main._camp_state.queen_defeated,"actual King's victory authority")
	main._results.continue_pressed.emit();await settle()
	check(main._map.marks.get("chest_tiers",{}).values().has("gold"),"actual golden hoard retained")
	main._save_now();main.queue_free();await settle();await game(true)
	for node in main._level.get_node("HallOccupation").get_children():
		check(node.state in ["torn","cold"],"actual saved victory appearance")
	for dimensions in [Vector2i(1278,590),Vector2i(844,390),Vector2i(667,375)]:
		root.size=dimensions;main.simulate_phone_safe_area=true;view(position,-toward);await settle(8)
		await shot("hall-used-%dx%d"%[dimensions.x,dimensions.y])
	main.SaveGame.set_save_path(output.path_join("export-victory.dat"));main._save_now()
	main.queue_free();await settle()
	live_complete=true

func run() -> void:
	AudioServer.set_bus_mute(0,true)
	await solid_assets();await live()
	check(live_complete,"all live save/travel/victory phases completed")
	var report:={"checks":checks,"failures":failures,"captures":captures}
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("FORTRESS_VALIDATION "+JSON.stringify(report));quit(0 if failures.is_empty() else 1)
