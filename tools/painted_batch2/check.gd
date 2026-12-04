extends SceneTree
var out:String
var checks:=0
var failures:Array[String]=[]
var captures:Array[String]=[]
func _initialize():call_deferred("run")
func check(ok:bool,label:String):
	checks+=1
	if not ok:failures.append(label);push_error(label)
func run():
	out=OS.get_cmdline_user_args()[0];DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(640,640)
	var world:=Node3D.new();root.add_child(world)
	var camera:=Camera3D.new();camera.projection=Camera3D.PROJECTION_ORTHOGONAL;camera.size=2.8;camera.position=Vector3(0,0,4);world.add_child(camera);camera.current=true
	var environment:=WorldEnvironment.new();var env:=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("171d18");env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color.WHITE;environment.environment=env;world.add_child(environment)
	var light:=DirectionalLight3D.new();light.rotation_degrees=Vector3(-25,-30,0);world.add_child(light)
	var surface:=MeshInstance3D.new();world.add_child(surface)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://manifest.json"))
	for a in data.assets:
		var path:String="res://"+a.source
		var texture=load(path) as Texture2D;var material=load(path.replace(".png",".tres")) as StandardMaterial3D
		check(texture!=null,"texture "+a.id);check(texture.get_size()==Vector2(512,512),"512 import "+a.id)
		check(texture.get_image().has_mipmaps(),"mipmaps "+a.id)
		check(material!=null and material.texture_filter==BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,"linear mipmaps "+a.id)
		check(material.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED and material.texture_repeat,"opaque repeat "+a.id)
		check(not material.emission_enabled and not material.normal_enabled,"no emission/normal "+a.id)
		var quad:=QuadMesh.new();quad.size=Vector2(2,2.4) if a.role in ["wall","variant"] else Vector2(2,2);surface.mesh=quad;surface.material_override=material
		surface.rotation=Vector3.ZERO;camera.position=Vector3(0,0,4);camera.rotation=Vector3.ZERO
		if a.role=="water":
			var water=load(path.replace(".png",".water.tres")) as ShaderMaterial
			check(water!=null,"water material "+a.id)
			check(water.shader.resource_path=="res://art/textures/drowned-water-v1/water.gdshader","existing shader "+a.id)
			check(water.get_shader_parameter("motion_enabled")==true and water.get_shader_parameter("tile_meters")==2.0,"water defaults "+a.id)
			check(water.get_shader_parameter("surface_texture")==texture,"water albedo binding "+a.id)
			var still=water.duplicate() as ShaderMaterial;still.set_shader_parameter("motion_enabled",false)
			surface.material_override=still;surface.rotation_degrees.x=-90;camera.position=Vector3(0,4,0);camera.rotation_degrees.x=-90
		if DisplayServer.get_name()!="headless":
			for mood in ["neutral","warm"]:
				env.ambient_light_energy=0.7 if mood=="neutral" else 0.22
				light.light_color=Color.WHITE if mood=="neutral" else Color("ffc18a");light.light_energy=0.65 if mood=="neutral" else 1.0
				for frame in 5:await process_frame
				await RenderingServer.frame_post_draw
				var name:String=a.id+"-"+mood+".png";check(root.get_texture().get_image().save_png(out.path_join(name))==OK,"capture "+name);captures.append(name)
	FileAccess.open(out.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false,"themes_unbound":true},"  "))
	world.free();await process_frame;print("PAINTED_BATCH2_NATIVE ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
