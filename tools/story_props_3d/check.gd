extends SceneTree
## #341/#343 story props: the lower water gate, the seated wounded keeper and the two-state goblin
## stash. Scene/budget/envelope/floor checks, live event bindings, plus native captures.
## Headless: checks only. Native captures: run with tools/testing/background_godot.py
## (hidden desktop), e.g. -- --script res://tools/story_props_3d/check.gd -- OUT_DIR
const DIR := "res://art/props/story-props-3d-v1/"
const SOURCES := ["res://art/source/story-props-3d-v1/generation.json","res://art/source/stash-city-v1/generation.json"]
const SCENES := {"lower-water-gate":"lower-water-gate.tscn","wounded-keeper-seated":"wounded-keeper-seated.tscn",
	"goblin-stash-closed":"goblin-stash.tscn","goblin-stash-empty":"goblin-stash.tscn"}
const EVENTS := {"res://data/events/quest_lower_gate.tres":"lower-water-gate.tscn",
	"res://data/events/quest_keeper.tres":"wounded-keeper-seated.tscn","res://data/events/chest_goblin_stash.tres":"goblin-stash.tscn"}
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

func run() -> void:
	create_timer(120).timeout.connect(func():push_error("Story props fixture timed out");quit(2))
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var proposals: Dictionary={}
	for path: String in SOURCES:
		for spec: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(path)).assets:
			proposals[String(spec.source).get_file().get_basename()]=spec  # the paintings as delivered
	for event_path: String in EVENTS:  # live bindings
		var event: RoomEvent=load(event_path)
		check(event.prop!=null and event.prop.resource_path==DIR+EVENTS[event_path],"Event uses the 3D prop "+event_path.get_file())
	var main_script: GDScript=load("res://scripts/main.gd")
	check(main_script.get_script_constant_map().DAMP_PROPS.get(DIR+"goblin-stash.tscn","").ends_with("damp-dressing-v1/goblin-stash.tscn"),"Damp Caves still swap in the wet stash")
	check(FileAccess.get_file_as_string("res://tools/story/build_packages.gd").contains(DIR+"lower-water-gate.tscn"),"Package builder keeps the gate binding")
	stage=Node3D.new();root.add_child(stage)
	var world:=WorldEnvironment.new();var env:=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("14181a")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("aab0a8");env.ambient_light_energy=.55;world.environment=env;stage.add_child(world)
	var lamp:=DirectionalLight3D.new();lamp.rotation_degrees=Vector3(-45,-28,0);lamp.light_energy=1.0;stage.add_child(lamp)
	var torch:=OmniLight3D.new();torch.light_color=Color("f0b060");torch.light_energy=1.4;torch.omni_range=4;stage.add_child(torch)
	camera=Camera3D.new();camera.fov=48;camera.near=.01;camera.current=true;stage.add_child(camera)
	var floor:=MeshInstance3D.new();var plane:=PlaneMesh.new();plane.size=Vector2(8,8);floor.mesh=plane;floor.position.y=-.003
	var matte:=StandardMaterial3D.new();matte.albedo_color=Color("383c31");matte.roughness=1;floor.material_override=matte;stage.add_child(floor)
	var layer:=CanvasLayer.new();stage.add_child(layer);caption=Label.new();caption.position=Vector2(18,14);caption.add_theme_font_size_override("font_size",22);layer.add_child(caption)
	var rows: Array=JSON.parse_string(FileAccess.get_file_as_string(DIR+"catalog.json")).assets
	check(rows.size()==4,"Gate, keeper, stash closed/empty")
	for row: Dictionary in rows:
		var spec: Dictionary={"budget":row.budget,"size_m":row.envelope,"mount":row.mount}
		check(FileAccess.get_sha256(row.model)==row.sha256,"Immutable model "+row.id)
		var painting: String=row.source.get_file().get_basename()
		check(proposals.has(painting) and FileAccess.get_sha256("res://"+row.source)==proposals[painting].sha256 and row.source_sha256==proposals[painting].sha256,"Unmodified delivered painting "+row.id)
		var node: Node3D=load(DIR+SCENES[row.id]).instantiate();stage.add_child(node)
		if row.id.begins_with("goblin-stash"):
			node.state="empty" if row.id.ends_with("empty") else "closed"
			for other: Node3D in [node.get_node("Closed"),node.get_node("Empty")]:
				if not other.visible:other.free()  # measure only the shown state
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
		check(count==row.triangles and count<=spec.budget and draws==1,"Triangle/draw budget "+row.id+" ("+str(count)+"/"+str(spec.budget)+")")
		var box:=bounds(node);var size: Array=spec.size_m
		check(box.size.x<=size[0]+.005 and box.size.y<=size[1]+.005 and box.size.z<=size[2]+.005,"Within proposed envelope "+row.id)
		check(absf(box.position.y)<.002 and node.has_meta("floor_origin"),"Floor contact at y=0 "+row.id)
		check(box.end.y<2.3,"Clears the 2.4 m ceiling "+row.id)
		var before:=node.transform;node.set_motion(true);await settle();check(node.transform==before and not node.is_processing(),"Always still "+row.id)
		caption.text=row.id+" · "+str(count)+" tris"
		for i in 4:
			root.size=Vector2i(844,390) if i==3 else Vector2i(900,700)
			var angle:=float(i%3)*TAU/3+.35;var target:=box.get_center()+node.position;var radius:=box.size.length()*.5
			camera.position=target+Vector3(sin(angle),.45,cos(angle)).normalized()*(radius*3.4+.25);camera.look_at(target)
			torch.position=camera.position+Vector3(.4,.5,0)
			await shot(row.id+("-phone" if i==3 else "-view-"+str(i)))
		node.free()
	root.size=Vector2i(1280,840);caption.text="Story props #341/#343 · lower water gate, wounded keeper, goblin stash closed/searched · native Mobile renderer"
	var spots:={"lower-water-gate":Vector3(-1.6,0,-.6),"wounded-keeper-seated":Vector3(.6,0,-.8)}
	for id: String in spots:
		var placed: Node3D=load(DIR+SCENES[id]).instantiate();placed.position=spots[id];stage.add_child(placed)
	for k in 2:
		var stash: Node3D=load(DIR+"goblin-stash.tscn").instantiate();stash.position=Vector3(1.0+k*1.2,0,1.0);stage.add_child(stash)
		stash.state="empty" if k==1 else "closed"
	camera.position=Vector3(.6,2.4,4.6);camera.look_at(Vector3(0,.5,0));torch.position=Vector3(.6,1.8,2.2);await shot("overview")
	stage.free();await settle()
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false},"  "))
	print("STORY_PROPS ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
