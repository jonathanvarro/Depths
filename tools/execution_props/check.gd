extends SceneTree
## #339 Execution Halls props: scene/budget/envelope/floor/modular checks, plus native captures.
## Headless: checks only. Native captures: run with tools/testing/background_godot.py
## (hidden desktop), e.g. -- --script res://tools/execution_props/check.gd -- OUT_DIR
const DIR := "res://art/props/execution-halls-v1/"
const SOURCES := "res://art/source/jail-execution-sharp-v2/generation.json"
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
	create_timer(120).timeout.connect(func():push_error("Execution props fixture timed out");quit(2))
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var proposals: Dictionary={}
	for spec: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(SOURCES)).assets:proposals[spec.id]=spec  # approved paintings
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
	check(rows.size()==5,"Five Execution Halls props")
	for row: Dictionary in rows:
		var spec: Dictionary={"budget":row.budget,"size_m":row.envelope,"mount":row.mount}
		check(FileAccess.get_sha256(row.model)==row.sha256,"Immutable model "+row.id)
		var painting: String=row.source.get_file().get_basename()
		check(proposals.has(painting) and FileAccess.get_sha256("res://"+row.source)==proposals[painting].sha256 and row.source_sha256==proposals[painting].sha256,"Unmodified approved painting "+row.id)
		var node: Node3D=load(row.scene).instantiate();stage.add_child(node);await settle()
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
		if row.get("modular_length_m")!=null:
			# Runs mate end to end: exact length, ends flat and centred.
			check(absf(box.size.x-row.modular_length_m)<.004 and absf(box.get_center().x)<.004 and node.get_meta("modular_length_m")==row.modular_length_m,"Modular 1 m run "+row.id)
		var before:=node.transform;node.set_motion(true);await settle();check(node.transform==before and not node.is_processing(),"Always still "+row.id)
		caption.text=row.id+" · "+str(count)+" tris"
		for i in 4:
			root.size=Vector2i(844,390) if i==3 else Vector2i(900,700)
			var angle:=float(i%3)*TAU/3+.35;var target:=box.get_center()+node.position;var radius:=box.size.length()*.5
			camera.position=target+Vector3(sin(angle),.45,cos(angle)).normalized()*(radius*3.4+.25);camera.look_at(target)
			torch.position=camera.position+Vector3(.4,.5,0)
			await shot(row.id+("-phone" if i==3 else "-view-"+str(i)))
		node.free()
	root.size=Vector2i(1280,840);caption.text="Execution Halls #339 · block, gallows, pikes, rack, gutter run · native Mobile renderer"
	var spots:={"gallows-frame":Vector3(-1.4,0,-1.0),"pike-fixture":Vector3(1.1,0,-1.1),"tool-rack":Vector3(2.4,0,-.9),"execution-block":Vector3(.2,0,.3)}
	for row: Dictionary in rows:
		if row.id=="blood-gutter":
			for k in 3:  # a three-segment run shows the flat ends mating
				var run: Node3D=load(row.scene).instantiate();run.position=Vector3(-1.5+k*1.0,0,1.3);stage.add_child(run)
			continue
		var node: Node3D=load(row.scene).instantiate();node.position=spots[row.id];stage.add_child(node)
	camera.position=Vector3(1.6,2.3,5.2);camera.look_at(Vector3(0,.7,0));torch.position=Vector3(.6,1.8,2.2);await shot("overview")
	stage.free();await settle()
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false},"  "))
	print("EXECUTION_PROPS ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
