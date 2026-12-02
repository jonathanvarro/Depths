extends SceneTree
## #343/#345 Buried City ruins and waterworks pieces (art/props/buried-city-v1): unmodified sources,
## models, budgets, envelopes, floor/wall origins, the doorway's shared aperture and hinge, the
## theme/dressing bindings and seeded placement on real City and Galleries floors, plus native captures.
## Headless: checks only. Native captures: tools/testing/background_godot.py (hidden desktop),
## e.g. -- --script res://tools/city_props_3d/check.gd -- OUT_DIR
const DIR := "res://art/props/buried-city-v1/"
const SOURCES := ["res://art/source/city-ruined-v2/generation.json","res://art/source/regional-architecture-v1/generation.json"]
const CityGenerator := preload("res://scripts/city_generator.gd")
const CityDressing := preload("res://scripts/city_dressing.gd")
const FloorGenerator := preload("res://scripts/floor_generator.gd")
const Galleries := preload("res://scripts/galleries.gd")
const Dressing := preload("res://scripts/dressing.gd")
const DungeonMap := preload("res://scripts/dungeon_map.gd")
const SCENES := {"city-doorway-frame":"city-doorway.tscn","city-door-leaf":"city-doorway.tscn",
	"city-fallen-masonry":"city-fallen-masonry.tscn","city-doorstep":"city-doorstep.tscn","city-dry-fountain":"city-dry-fountain.tscn",
	"city-boundary-stone":"city-boundary-stone.tscn","city-collapsed-roof":"city-collapsed-roof.tscn",
	"waterworks-valve":"waterworks-valve.tscn","waterworks-silt-culvert":"waterworks-silt-culvert.tscn"}
var output: String
var checks:=0
var failures: Array[String]=[]
var captures: Array[String]=[]
var stage: Node3D
var camera: Camera3D
var torch: OmniLight3D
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
		if not mesh.is_visible_in_tree():continue
		var local: AABB=(node.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
		box=local if first else box.merge(local);first=false
	return box

func run() -> void:
	create_timer(300).timeout.connect(func():push_error("City props fixture timed out");quit(2))
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var proposals: Dictionary={}
	for path: String in SOURCES:
		for spec: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(path)).assets:
			proposals[String(spec.source).get_file().get_basename()]=spec
	# Live bindings.
	var theme: EnvironmentTheme=load("res://themes/buried-city.tres")
	check(theme.closed_scene and theme.closed_scene.resource_path==DIR+"city-doorway.tscn","City shut doors use the 3D doorway")
	check(theme.opened_scene and theme.opened_scene.resource_path==DIR+"city-doorway-open.tscn","Opened City doors keep the frame, leaf swung back")
	check(theme.blocked_scene and theme.blocked_scene.resource_path==DIR+"city-fallen-masonry.tscn","Fallen-stone streets use the 3D masonry")
	var pieces: Array=Galleries.ROOM_WALL_PIECES.map(func(s): return s.resource_path)
	check(pieces==[DIR+"waterworks-valve.tscn",DIR+"waterworks-silt-culvert.tscn"],"Galleries dress rooms with the valve and culvert")
	stage=Node3D.new();root.add_child(stage)
	var world:=WorldEnvironment.new();var env:=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("14181a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("aab0a8");env.ambient_light_energy=.55;world.environment=env;stage.add_child(world)
	var lamp:=DirectionalLight3D.new();lamp.rotation_degrees=Vector3(-45,-28,0);lamp.light_energy=1.0;stage.add_child(lamp)
	torch=OmniLight3D.new();torch.light_color=Color("f0b060");torch.light_energy=1.4;torch.omni_range=5;stage.add_child(torch)
	camera=Camera3D.new();camera.fov=48;camera.near=.01;camera.current=true;stage.add_child(camera)
	var floor:=MeshInstance3D.new();var plane:=PlaneMesh.new();plane.size=Vector2(10,10);floor.mesh=plane;floor.position.y=-.003
	var matte:=StandardMaterial3D.new();matte.albedo_color=Color("383c31");matte.roughness=1;floor.material_override=matte;stage.add_child(floor)
	var layer:=CanvasLayer.new();stage.add_child(layer);caption=Label.new();caption.position=Vector2(18,14);caption.add_theme_font_size_override("font_size",22);layer.add_child(caption)
	var rows: Array=JSON.parse_string(FileAccess.get_file_as_string(DIR+"catalog.json")).assets
	check(rows.size()==9,"Six ruined City structures and three architecture pieces")
	var by_id: Dictionary={}
	for row: Dictionary in rows:by_id[row.id]=row
	for row: Dictionary in rows:
		check(FileAccess.get_sha256(row.model)==row.sha256,"Immutable model "+row.id)
		var painting: String=row.source.get_file().get_basename()
		check(proposals.has(painting) and FileAccess.get_sha256("res://"+row.source)==proposals[painting].sha256 and row.source_sha256==proposals[painting].sha256,"Unmodified delivered painting "+row.id)
		var node: Node3D=load(DIR+SCENES[row.id]).instantiate();stage.add_child(node)
		if row.id=="city-doorway-frame":node.get_node("Hinge").free()
		elif row.id=="city-door-leaf":node.get_node("Frame").free()
		await settle()
		check(node.find_children("*","Light3D",true,false).is_empty() and node.find_children("*","CollisionObject3D",true,false).is_empty(),"Cosmetic: no lights/collision "+row.id)
		var count:=0;var draws:=0
		for mesh: MeshInstance3D in node.find_children("*","MeshInstance3D",true,false):
			check(mesh.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"No shadow cost "+row.id)
			for surface in mesh.mesh.get_surface_count():
				draws+=1;var a:=mesh.mesh.surface_get_arrays(surface)
				count+=a[Mesh.ARRAY_INDEX].size()/3
				check(a[Mesh.ARRAY_COLOR]!=null and a[Mesh.ARRAY_TEX_UV]!=null and a[Mesh.ARRAY_TEX_UV2]!=null,"Physical UVs/phase/vertex paint "+row.id)
				var opaque:=true;var varied:=false;var first: Color=a[Mesh.ARRAY_COLOR][0]
				for col: Color in a[Mesh.ARRAY_COLOR]:opaque=opaque and col.a>.999;varied=varied or absf(col.r-first.r)+absf(col.g-first.g)>.05
				check(opaque and varied,"Opaque painting-sampled colour "+row.id)
				var material:=mesh.get_surface_override_material(surface)
				check(material is ShaderMaterial and not "ALPHA" in material.shader.code,"Shared opaque micro-texture surface "+row.id)
		check(count==row.triangles and count<=row.budget and draws==1,"Triangle/draw budget "+row.id+" ("+str(count)+"/"+str(row.budget)+")")
		var box:=bounds(node);var size: Array=row.envelope
		check(box.size.x<=size[0]+.01 and box.size.y<=size[1]+.01 and box.size.z<=size[2]+.01,"Within envelope "+row.id)
		check(absf(box.position.y)<.002,"Floor contact at y=0 "+row.id)
		check(box.end.y<2.4,"Below the 2.4 m ceiling "+row.id)
		if row.mount=="wall foot":
			check(absf(box.position.z)<.002,"Back face on the wall (z=0) "+row.id)
		if row.id=="city-doorway-frame":
			check(absf(box.size.x-2.0)<.01 and absf(box.position.x+1.0)<.01,"Doorway spans the 2 m passage cell")
		var before:=node.transform;node.set_motion(true);await settle();check(node.transform==before and not node.is_processing(),"Always still "+row.id)
		caption.text=row.id+" · "+str(count)+" tris"
		for i in 3:
			root.size=Vector2i(844,390) if i==2 else Vector2i(900,700)
			var angle:=-.5+i*.9;var target:=box.get_center()+node.position;var radius:=box.size.length()*.5
			camera.position=target+Vector3(sin(angle),.4,cos(angle)).normalized()*(radius*3.2+.3);camera.look_at(target)
			torch.position=camera.position+Vector3(.4,.5,0)
			await shot(row.id+("-phone" if i==2 else "-view-"+str(i)))
		node.free()
	# The doorway: one measured aperture and hinge line shared by frame and leaf.
	var ap: Dictionary=by_id["city-doorway-frame"].aperture
	var door: Node3D=load(DIR+"city-doorway.tscn").instantiate();stage.add_child(door);await settle()
	var leaf_box: AABB=(door.get_node("Hinge").transform*door.get_node("Hinge/Leaf").transform)*bounds(door.get_node("Hinge/Leaf"))
	check(leaf_box.position.x<=ap.x0+.001 and leaf_box.end.x>=ap.x1-.001 and leaf_box.end.y>=ap.top-.001,"Shut leaf covers the measured aperture")
	check(leaf_box.position.x>-1.0 and leaf_box.end.x<1.0 and leaf_box.end.y<2.4,"Shut leaf stays inside the frame")
	door.state="open";await settle()
	leaf_box=(door.get_node("Hinge").transform*door.get_node("Hinge/Leaf").transform)*bounds(door.get_node("Hinge/Leaf"))
	check(leaf_box.end.x<ap.x0+.16 and leaf_box.position.z<-.9,"Open leaf swings back against the hinge jamb")
	check(leaf_box.position.x>-1.0,"Open leaf stays inside the passage walls")
	var opened: Node3D=load(DIR+"city-doorway-open.tscn").instantiate();stage.add_child(opened);await settle()
	check(opened.state=="open" and is_equal_approx(opened.get_node("Hinge").rotation_degrees.y,door.OPEN_DEGREES),"Open scene shows the open state")
	opened.free()
	root.size=Vector2i(900,700);caption.text="City doorway · shut and opened (one hinge line)"
	door.position=Vector3(-1.2,0,0);door.state="closed"
	var door2: Node3D=load(DIR+"city-doorway-open.tscn").instantiate();door2.position=Vector3(1.2,0,0);stage.add_child(door2)
	camera.position=Vector3(.3,1.6,4.6);camera.look_at(Vector3(0,1.0,0));torch.position=Vector3(0,2,2.5);await shot("doorway-states")
	door.free();door2.free()
	# Seeded placement on real City floors.
	var counts:={};var fountains:=0
	for s in 12:
		var map=DungeonMap.new(CityGenerator.generate(1000+s*31),7)
		var level:=Node3D.new();stage.add_child(level)
		CityDressing.dress(level,map,7,4242+s,2.0,2.4,{})
		var floor_fountains:=0
		for piece: Node3D in level.get_node("Dressing").get_children():
			var id:=String(piece.get_meta("dressing_id"));var cell: Vector2i=piece.get_meta("cell")
			if not id.begins_with("city-"):continue
			counts[id]=counts.get(id,0)+1
			check(Dressing._clear(map,cell) and not map.encounter_zones.has(cell),"Ruins stay off contents, doors and fights ("+id+")")
			if id=="city-dry-fountain":
				floor_fountains+=1;var open:=true
				for dy in [-1,0,1]:
					for dx in [-1,0,1]:open=open and map._is_room_cell(cell+Vector2i(dx,dy))
				check(open,"Fountain stands in an open plaza")
			elif id=="city-boundary-stone":check(not map._is_room_cell(cell),"Boundary stones line streets")
			else:check(map._is_room_cell(cell),"House-wall pieces stay in houses ("+id+")")
		check(floor_fountains<=1,"At most one fountain a floor");fountains+=floor_fountains
		level.free()
	for id in ["city-boundary-stone","city-doorstep","city-collapsed-roof"]:check(counts.get(id,0)>=12,"Seeded "+id+" appears ("+str(counts.get(id,0))+")")
	check(fountains>=3,"Fountains appear on some floors ("+str(fountains)+"/12)")
	# Galleries rooms.
	var gallery_pieces:=0
	for s in 8:
		var map=DungeonMap.new(FloorGenerator.generate(900+s,true,5),5)
		var level:=Node3D.new();stage.add_child(level)
		Galleries.dress_galleries(level,map,2.0,77+s)
		for piece: Node3D in level.get_node("Waterworks").get_children():
			if piece.scene_file_path in pieces:
				gallery_pieces+=1;var cell:=Vector2i(roundi(piece.position.x/2.0),roundi(piece.position.z/2.0))
				check(map._is_room_cell(cell) and Dressing._clear(map,cell),"Valve/culvert only in clear room cells")
		level.free()
	check(gallery_pieces>=8,"Valves and culverts appear in the Galleries ("+str(gallery_pieces)+")")
	stage.free();await settle()
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false},"  "))
	print("CITY_PROPS ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
