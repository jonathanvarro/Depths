extends SceneTree
const DIR := "res://art/dressing/static-variety-v1/"
const Variety := preload("res://scripts/static_dressing_variety.gd")
const Map := preload("res://scripts/dungeon_map.gd")
const Generator := preload("res://scripts/floor_generator.gd")
const Save := preload("res://scripts/save_game.gd")
const Settings := preload("res://scripts/settings.gd")
var output: String
var checks:=0
var failures: Array[String]=[]
var captures: Array[String]=[]
var stage: Node3D
var camera: Camera3D
var caption: Label

func _initialize() -> void:
	output=OS.get_cmdline_user_args()[0];DirAccess.make_dir_recursive_absolute(output);call_deferred("run")

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:failures.append(message);push_error(message)

func settle(n:=4) -> void:
	for i in n:await process_frame

func shot(name: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await settle();await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(output.path_join(name+".png"))==OK,"Capture "+name);captures.append(name+".png")

func bounds(node: Node3D) -> AABB:
	var box:=AABB();var first:=true
	for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
		var local: AABB=(node.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
		box=local if first else box.merge(local);first=false
	return box

func signature(branch: Node) -> Array:
	var result: Array=[]
	if branch:
		for node in branch.get_children():result.append([str(node.get_meta("asset_id")),str(node.transform),str(node.get_meta("variety_cell"))])
	return result

func verify_placement(level: Node3D,map,area: String,seed_value: int) -> void:
	var branch:=level.get_node_or_null("StaticVariety")
	if not branch:return
	check(branch.get_child_count()<=Variety.LIMIT,"Sparse placement "+area)
	var cells: Dictionary={}
	for node: Node3D in branch.get_children():
		var cell: Vector2i=node.get_meta("variety_cell")
		check(not cells.has(cell) and Variety.eligible(map,cell,{}),"Reserved/story/water/fight cells excluded "+area)
		check(not Variety.occupied(level,2).has(cell),"Existing mesh/furniture footprints excluded "+area)
		cells[cell]=true
		check(Variety.pool(area).has(node.get_meta("asset_id")),"Regional pool "+area)
		var box: AABB=node.transform*bounds(node)
		var centre:=Vector3(cell.x*2,0,cell.y*2)
		check(box.position.x>=centre.x-.96 and box.end.x<=centre.x+.96 and box.position.z>=centre.z-.96 and box.end.z<=centre.z+.96,"Whole prop inside cell "+area)
		var local:=box.position-centre;var high:=box.end-centre
		check(local.x>=.4 or high.x<=-.4 or local.z>=.4 or high.z<=-.4,"Centre walking envelope clear "+area)
		check(node.find_children("*","CollisionObject3D",true,false).is_empty(),"Cosmetic only "+area)

func placement_checks() -> void:
	var seen: Dictionary={}
	var lower_half:=0;var placed:=0
	for area in ["mines","damp","cavern","hollows","grove","fortress","jail","galleries","reservoir"]:
		for seed_value in range(12):
			var map=Map.new(Generator.generate(700+seed_value,true,1,area))
			var before: Dictionary=Save.pack_object(map)
			var level:=Node3D.new();root.add_child(level)
			Variety.dress(level,map,area,700+seed_value,2)
			var branch:=level.get_node_or_null("StaticVariety")
			var first:=signature(branch)
			if branch:
				for node in branch.get_children():
					seen[node.get_meta("asset_id")]=true
					# Ceiling pieces hang from the roof (2.4 by default); floor pieces stand at 0.
					check(is_equal_approx(node.position.y,2.4 if node.has_meta("ceiling_origin") else 0.0),"Mount height "+str(node.get_meta("asset_id")))
					placed+=1
					if node.get_meta("variety_cell").y>=map.height/2:lower_half+=1
				branch.free()
			Variety.dress(level,map,area,700+seed_value,2)
			check(first==signature(level.get_node_or_null("StaticVariety")),"Seeded rebuild stable "+area)
			check(before==Save.pack_object(map),"Dressing never mutates map/save "+area)
			verify_placement(level,map,area,700+seed_value);level.free()
	var every: Dictionary={}
	for area in ["mines","damp","cavern","hollows","grove","fortress","jail","galleries","reservoir"]:
		for id in Variety.pool(area):every[id]=true
	check(seen.size()==every.size() and every.size()==18,"All %d variants (#332 + #334) represented across seeded maps (%d seen)"%[every.size(),seen.size()])
	# A top-down scan used to fill the six slots in the first rooms reached.
	check(placed>0 and lower_half>=placed*.3,"Props spread over the whole floor ("+str(lower_half)+"/"+str(placed)+" in the lower half)")
	var map=Map.new(PackedStringArray(["#########","#S......#","#.......#","#.......#","#########"]))
	var level:=Node3D.new();root.add_child(level)
	map.marks["rest_approach"]=Rect2i(1,1,3,3)
	check(Variety.dress(level,map,"cavern",1,2)==0,"Rest approach reserved as a whole")
	map.marks.erase("rest_approach");check(Variety.dress(level,map,"rest",1,2)==0 and Variety.dress(level,map,"opening",1,2)==0,"Tutorial/rest untouched")
	map.elevations[Vector2i(4,1)]=-.4
	check(not Variety.eligible(map,Vector2i(4,1),{}),"Slopes excluded")
	map.elevations.clear()
	map.marks["floor_cut"]={Vector2i(4,1):true}
	check(not Variety.eligible(map,Vector2i(4,1),{}) and not Variety.eligible(map,Vector2i(5,1),{}),"Floor cuts and approaches excluded")
	map.marks.erase("floor_cut");map.marks["formation_gates"]={Vector2i(4,1):"test"}
	check(not Variety.eligible(map,Vector2i(4,1),{}) and not Variety.eligible(map,Vector2i(5,1),{}),"Formation gates and approaches excluded")
	map.marks.erase("formation_gates")
	map.marks["bodies"]={Vector2i(4,1):{}}
	check(not Variety.eligible(map,Vector2i(4,1),{}),"Lost companions' bodies excluded")
	map.marks.erase("bodies")
	var occupied:=Node3D.new();occupied.name="Dressing";level.add_child(occupied)
	var prop:=Node3D.new();prop.position=Vector3(4.7,0,2);occupied.add_child(prop)
	check(Variety.occupied(level,2).has(Vector2i(2,1)),"Existing dressing reserved")
	var group:=Node3D.new();occupied.add_child(group)
	var nested:=MeshInstance3D.new();nested.mesh=BoxMesh.new();nested.position=Vector3(12,0,4);group.add_child(nested)
	check(Variety.occupied(level,2).has(Vector2i(6,2)),"Nested furniture mesh footprint reserved")
	level.free()

func asset_checks() -> void:
	stage=Node3D.new();root.add_child(stage)
	var world:=WorldEnvironment.new();var env:=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("171e1a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("b7bbb0");env.ambient_light_energy=.8;world.environment=env;stage.add_child(world)
	var lamp:=DirectionalLight3D.new();lamp.rotation_degrees=Vector3(-45,-28,0);lamp.light_energy=1.2;stage.add_child(lamp)
	camera=Camera3D.new();camera.fov=48;camera.near=.01;camera.current=true;stage.add_child(camera)
	var floor:=MeshInstance3D.new();var plane:=PlaneMesh.new();plane.size=Vector2(8,8);floor.mesh=plane;floor.position.y=-.003
	var matte:=StandardMaterial3D.new();matte.albedo_color=Color("383c31");matte.roughness=1;floor.material_override=matte;stage.add_child(floor)
	var layer:=CanvasLayer.new();stage.add_child(layer);caption=Label.new();caption.position=Vector2(18,14);caption.add_theme_font_size_override("font_size",22);layer.add_child(caption)
	var rows: Array=JSON.parse_string(FileAccess.get_file_as_string(DIR+"catalog.json")).assets
	for row: Dictionary in rows:
		check(FileAccess.get_sha256(row.model)==row.sha256,"Immutable model "+row.id)
		var node: Node3D=load(row.scene).instantiate();stage.add_child(node);await settle()
		var count:=0;var draws:=0
		check(node.find_children("*","Sprite3D",true,false).is_empty() and node.find_children("*","Light3D",true,false).is_empty(),"Solid static shape "+row.id)
		for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
			for surface in mesh.mesh.get_surface_count():
				draws+=1;var a:=mesh.mesh.surface_get_arrays(surface)
				count+=a[Mesh.ARRAY_INDEX].size()/3 if a[Mesh.ARRAY_INDEX]!=null else a[Mesh.ARRAY_VERTEX].size()/3
				check(a[Mesh.ARRAY_COLOR]!=null and a[Mesh.ARRAY_TEX_UV]!=null and a[Mesh.ARRAY_TEX_UV2]!=null,"Physical UVs/endgrain/vertex paint "+row.id)
				if a[Mesh.ARRAY_COLOR]!=null:
					var opaque:=true;var coloured:=false
					for col: Color in a[Mesh.ARRAY_COLOR]:opaque=opaque and col.a>.999;coloured=coloured or col.r<.8
					check(opaque and coloured,"Opaque nonwhite paint "+row.id)
				var material:=mesh.get_surface_override_material(surface)
				check(material is ShaderMaterial and not "ALPHA" in material.shader.code,"Shared opaque physical-grain surface "+row.id)
		check(count==row.triangles and count<=row.budget and draws<=2,"Imported triangle/draw budget "+row.id)
		var box:=bounds(node);check(absf(box.position.y)<.002 and box.size.y>0,"Floor contact "+row.id)
		var expected:=Vector3(row.max[0]-row.min[0],row.max[1]-row.min[1],row.max[2]-row.min[2])
		check(box.size.distance_to(expected)<.005,"Metric export bounds "+row.id)
		var before:=node.transform;node.set_motion(false);node.set_motion(true);await settle();check(node.transform==before and not node.is_processing(),"Always still "+row.id)
		caption.text=row.id+" · "+str(count)+" tris · "+str(draws)+" surfaces"
		for i in 4:
			root.size=Vector2i(844,390) if i==3 else Vector2i(960,720)
			var angle:=float(i%3)*TAU/3+.35;var target:=box.get_center();var radius:=box.size.length()*.5
			camera.position=target+Vector3(sin(angle),.5,cos(angle)).normalized()*(radius*3.3+.2);camera.look_at(target)
			await shot(row.id+("-phone" if i==3 else "-view-"+str(i)))
		node.free()
	root.size=Vector2i(1280,840);caption.text="Static dressing · timber / stone / debris · native Mobile renderer"
	for i in rows.size():
		var node: Node3D=load(rows[i].scene).instantiate();node.position=Vector3((i%3-1)*1.6,0,(i/3-1)*1.5);stage.add_child(node)
	camera.position=Vector3(4.2,4.4,6);camera.look_at(Vector3(0,.15,0));await shot("overview")
	stage.free();await settle()

func live_checks() -> void:
	Save.set_save_path(output.path_join("private-variety-save.dat"));Save.set_continue_requested(false)
	var main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;main.floor_seed=31;root.add_child(main);await settle(10)
	for area in ["mines","damp","hollows","grove","fortress","jail","galleries","reservoir","cavern"]:
		main._go_to_area(area,main.Arrival.FROM_ABOVE);await settle(8)
		# Inspect dressing without the transient area-arrival caption over it.
		main._message_label.hide()
		verify_placement(main._level,main._map,area,31)
		var branch=main._level.get_node_or_null("StaticVariety")
		check(branch!=null,"Main invokes variety "+area)
		if branch and branch.get_child_count()>0:
			var subject: Node3D=branch.get_child(0)
			var cell: Vector2i=subject.get_meta("variety_cell")
			for side: Vector2i in Variety.SIDES:
				var from:=cell-side
				if main._map.is_passable(from) and main._map.linked(from,cell) and not main._map.encounter_zones.has(from):
					main._party.place(main._map,from);main._party.facing=main.Party.DIRECTIONS.find(side);main._party.rotation.y=-main._party.facing*PI/2
					for dimensions in [Vector2i(1278,590),Vector2i(844,390)]:
						root.size=dimensions;main.simulate_phone_safe_area=true;await settle(8);await shot("live-"+area+"-"+str(dimensions.x))
					break
		if area=="cavern" and branch:
			for node: Node3D in branch.get_children():check(absf(node.position.y-main._map.surface_y(node.position,2))<.001,"Cavern grounding uses live terrain")
	var first:=signature(main._level.get_node_or_null("StaticVariety"));var heights: Dictionary=main._map.elevations.duplicate()
	main._save_now();main.free();await settle(8)
	Save.set_continue_requested(true);main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;root.add_child(main);await settle(12)
	check(main._area=="cavern" and main._map.elevations==heights,"Saved Cavern topology/heights retained")
	check(signature(main._level.get_node_or_null("StaticVariety"))==first,"Actual save/continue restores presentation")
	main.free();await settle(8)

func run() -> void:
	create_timer(180).timeout.connect(func():push_error("Static variety fixture timed out");quit(2))
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	Engine.set_meta(Settings.STATE,Settings.DEFAULTS.duplicate());Engine.set_meta(Settings.STATE+"_loaded",true);Settings.ensure_buses();AudioServer.set_bus_mute(0,true)
	preload("res://scripts/ui_theme.gd").install()
	await asset_checks();placement_checks();await live_checks()
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false},"  "))
	print("STATIC_VARIETY ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
