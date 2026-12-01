extends SceneTree
const Regional := preload("res://scripts/regional_dressing.gd")
const Base := preload("res://scripts/static_dressing_variety.gd")
const Map := preload("res://scripts/dungeon_map.gd")
const Generator := preload("res://scripts/floor_generator.gd")
const Save := preload("res://scripts/save_game.gd")
const Settings := preload("res://scripts/settings.gd")
var output: String
var checks:=0
var failures: Array[String]=[]
var captures: Array[String]=[]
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
func signature(branch: Node,key: String="regional_cell") -> Array:
	var result: Array=[]
	if branch:
		for node in branch.get_children():result.append([node.get_meta("asset_id"),str(node.transform),str(node.get_meta(key))])
	return result
func dispose_main(main: Node) -> void:
	# Let the audio server release streaming loops between rapid private reloads.
	for player: AudioStreamPlayer in main.find_children("*","AudioStreamPlayer",true,false):
		player.stop();player.stream=null
	await create_timer(.08).timeout
	main.free();await settle(8)
func verify(level: Node3D,map,area: String,height: float) -> void:
	var branch:=level.get_node_or_null("RegionalDressing")
	if not branch:return
	check(branch.get_child_count()<=Regional.LIMIT,"Sparse regional population")
	var other:=Base.occupied(level,2)
	# Exclude the branch being verified, then check other furniture and generic props.
	level.remove_child(branch);other=Regional.occupied(level,2);level.add_child(branch)
	var used: Dictionary={}
	for node: Node3D in branch.get_children():
		var cell: Vector2i=node.get_meta("regional_cell");var ceiling: bool=node.get_meta("regional_ceiling")
		check(not used.has(cell) and not other.has(cell) and Base.eligible(map,cell,{}),"Existing/interactive/story/water/fight clearance "+area)
		used[cell]=true
		check(Regional.pool(area).has(node.get_meta("asset_id")),"Correct regional pool")
		var box: AABB=node.transform*bounds(node);var centre: Vector3=map.world_at(cell,2)
		check(box.position.x>=centre.x-.96 and box.end.x<=centre.x+.96 and box.position.z>=centre.z-.96 and box.end.z<=centre.z+.96,"Whole prop inside cell")
		var low:=box.position-centre;var high:=box.end-centre
		check(low.x>=.4 or high.x<=-.4 or low.z>=.4 or high.z<=-.4,"Centre walking envelope clear")
		check(absf(box.end.y-centre.y-height)<.002 and box.position.y-centre.y>=1.999 if ceiling else absf(box.position.y-centre.y)<.002,"Floor or ceiling contact and headroom")
		check(node.find_children("*","CollisionObject3D",true,false).is_empty() and node.find_children("*","Light3D",true,false).is_empty(),"Cosmetic geometry only")
func placements() -> void:
	var seen: Dictionary={}
	for area in ["hollows","grove","jail","galleries","reservoir"]:
		for seed_value in range(16):
			var map=Map.new(Generator.generate(1700+seed_value,true,1,area));var original: Dictionary=Save.pack_object(map)
			var level:=Node3D.new();root.add_child(level)
			Base.dress(level,map,area,1700+seed_value,2)
			var generic:=signature(level.get_node("StaticVariety"),"variety_cell")
			seed(719);var expected_random:=randi();seed(719)
			Regional.dress(level,map,area,1700+seed_value,2,2.4)
			check(randi()==expected_random,"Global gameplay random stream preserved")
			var branch:=level.get_node_or_null("RegionalDressing");var before:=signature(branch)
			for node in branch.get_children():seen[node.get_meta("asset_id")]=true
			verify(level,map,area,2.4);branch.free()
			Regional.dress(level,map,area,1700+seed_value,2,2.4)
			check(before==signature(level.get_node("RegionalDressing")),"Deterministic regional rebuild")
			check(original==Save.pack_object(map),"Map and saved state unchanged")
			check(generic==signature(level.get_node("StaticVariety"),"variety_cell"),"Generic dressing preserved")
			level.free()
	check(seen.size()==9,"All nine models placed across seeds")
	var map=Map.new(PackedStringArray(["#########","#S......#","#.......#","#.......#","#########"]))
	var level:=Node3D.new();root.add_child(level)
	check(Regional.dress(level,map,"rest",1,2,2.4)==0 and Regional.dress(level,map,"mines",1,2,2.4)==0,"Other floors preserved")
	map.marks["rest_approach"]=true
	check(Regional.dress(level,map,"hollows",1,2,2.4)==0,"Rest approach protected")
	level.free()
func live() -> void:
	Save.set_save_path(output.path_join("private-regional-save.dat"));Save.set_continue_requested(false)
	var main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;main.floor_seed=31;root.add_child(main);await settle(12)
	for area in ["hollows","grove","jail","galleries","reservoir"]:
		main._go_to_area(area,main.Arrival.FROM_ABOVE);await settle(8);main._message_label.hide()
		verify(main._level,main._map,area,main._wall_height())
		var branch=main._level.get_node_or_null("RegionalDressing");check(branch!=null,"Main invokes regional dressing "+area)
		if branch:
			var captured:=0
			for subject: Node3D in branch.get_children():
				if captured>=3:break
				var cell: Vector2i=subject.get_meta("regional_cell")
				for side: Vector2i in Base.SIDES:
					var from:=cell-side
					if not main._map.is_passable(from) or not main._map.linked(from,cell) or main._map.encounter_zones.has(from):continue
					main._party.place(main._map,from);main._party.facing=main.Party.DIRECTIONS.find(side);main._party.rotation.y=-main._party.facing*PI/2
					for dimensions in [Vector2i(1278,590),Vector2i(844,390)]:
						root.size=dimensions;main.simulate_phone_safe_area=true;await settle(8)
						main._party.camera.look_at(subject.global_transform*bounds(subject).get_center())
						await shot("live-"+area+"-"+str(captured)+"-"+str(dimensions.x));main._party.camera.rotation=Vector3.ZERO
					captured+=1;break
		var before:=signature(branch);var map_before: Dictionary=Save.pack_object(main._map)
		main._save_now();await dispose_main(main)
		Save.set_continue_requested(true);main=load("res://scenes/main.tscn").instantiate();main.play_opening=false;main.wandering=false;root.add_child(main);await settle(12)
		check(main._area==area and signature(main._level.get_node_or_null("RegionalDressing"))==before,"Actual save/continue restores regional presentation "+area)
		check(Save.pack_object(main._map)==map_before,"Save/continue keeps map and quest state "+area)
	await dispose_main(main)
func run() -> void:
	create_timer(180).timeout.connect(func():push_error("Regional live fixture timed out");quit(2))
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	Engine.set_meta(Settings.STATE,Settings.DEFAULTS.duplicate());Engine.set_meta(Settings.STATE+"_loaded",true);Settings.ensure_buses();AudioServer.set_bus_mute(0,true)
	preload("res://scripts/ui_theme.gd").install()
	placements();await live()
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false},"  "))
	print("REGIONAL_LIVE ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
