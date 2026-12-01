extends SceneTree
const DIR := "res://art/dressing/regional-production-v1/"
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
		var box:=bounds(node);check(absf(box.end.y if row.mount=="ceiling" else box.position.y)<.002 and box.size.y>0,"Mount contact "+row.id)
		floor.visible=row.mount!="ceiling"
		check(box.size.x<=row.envelope[0]+.005 and box.size.y<=row.envelope[1]+.005 and box.size.z<=row.envelope[2]+.005,"Fits proposed envelope "+row.id)
		var expected:=Vector3(row.max[0]-row.min[0],row.max[1]-row.min[1],row.max[2]-row.min[2])
		check(box.size.distance_to(expected)<.005,"Metric export bounds "+row.id)
		var before:=node.transform;node.set_motion(false);node.set_motion(true);await settle();check(node.transform==before and not node.is_processing(),"Always still "+row.id)
		caption.text=row.id+" · "+str(count)+" tris · "+str(draws)+" surfaces"
		for i in 5:
			root.size=Vector2i(844,390) if i==3 else Vector2i(960,720)
			var angle:=float(i%3)*TAU/3+.35;var target:=box.get_center();var radius:=box.size.length()*.5
			camera.position=target+Vector3(sin(angle),1.9 if i==4 else .5,cos(angle)).normalized()*(radius*3.3+.2);camera.look_at(target)
			await shot(row.id+("-phone" if i==3 else "-top" if i==4 else "-view-"+str(i)))
		node.free()
	root.size=Vector2i(1280,840);caption.text="Static dressing · timber / stone / debris · native Mobile renderer"
	for i in rows.size():
		var node: Node3D=load(rows[i].scene).instantiate();node.position=Vector3((i%3-1)*1.1,.8 if rows[i].mount=="ceiling" else 0,(i/3-1)*1.0);stage.add_child(node)
	floor.visible=true;camera.position=Vector3(3,3.2,4.5);camera.look_at(Vector3(0,.15,0));await shot("overview")
	stage.free();await settle()

func run() -> void:
	create_timer(120).timeout.connect(func():push_error("Regional model fixture timed out");quit(2))
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	Engine.set_meta(Settings.STATE,Settings.DEFAULTS.duplicate());Engine.set_meta(Settings.STATE+"_loaded",true);Settings.ensure_buses();AudioServer.set_bus_mute(0,true)
	preload("res://scripts/ui_theme.gd").install()
	await asset_checks()
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false},"  "))
	print("REGIONAL_MODELS ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
