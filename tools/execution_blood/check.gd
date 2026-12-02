extends SceneTree
## #339 seamless blood tiles (art/textures/execution-blood-v1): unmodified source paintings,
## recorded tile hashes, import (mipmaps, repeat, opaque), wrap-seam measurement on the imported
## image, and native captures of a 3 x 3 tiled wall and floor under torchlight.
## Headless: checks only. Native captures: tools/testing/background_godot.py (hidden desktop),
## e.g. -- --script res://tools/execution_blood/check.gd -- OUT_DIR
const DIR := "res://art/textures/execution-blood-v1/"
const TILES := ["stained-masonry","stained-flagstones"]
var output: String
var checks:=0
var failures: Array[String]=[]
var captures: Array[String]=[]

func _initialize() -> void:
	output=OS.get_cmdline_user_args()[0];DirAccess.make_dir_recursive_absolute(output);call_deferred("run")

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:failures.append(message);push_error(message)

func seam_ratio(img: Image, horizontal: bool) -> float:
	# Mean colour step across the wrap edge / mean step between neighbouring lines inside.
	var w:=img.get_width();var h:=img.get_height();var edge:=0.0;var inner:=0.0;var n:=0
	for i in range(0,(h if horizontal else w),2):
		var a: Color;var b: Color;var c: Color
		if horizontal:a=img.get_pixel(w-1,i);b=img.get_pixel(0,i);c=img.get_pixel(w/2,i);var d:=img.get_pixel(w/2+1,i);inner+=_diff(c,d)
		else:a=img.get_pixel(i,h-1);b=img.get_pixel(i,0);c=img.get_pixel(i,h/2);var d:=img.get_pixel(i,h/2+1);inner+=_diff(c,d)
		edge+=_diff(a,b);n+=1
	return edge/maxf(inner,1e-6)

func _diff(a: Color,b: Color) -> float:
	return (absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b))/3.0

func run() -> void:
	create_timer(120).timeout.connect(func():push_error("Blood tiles fixture timed out");quit(2))
	var report: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(DIR+"seams.json")).tiles
	var manifest: Dictionary={}
	for spec: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://art/source/jail-execution-sharp-v2/generation.json")).assets:
		for key in ["source","path","file"]:
			if spec.has(key):manifest[String(spec[key]).get_file()]=spec
	for id: String in TILES:
		var row: Dictionary=report[id]
		check(FileAccess.get_sha256("res://"+row.source)==row.source_sha256,"Source painting unchanged "+id)
		var listed: Dictionary=manifest.get(String(row.source).get_file(),{})
		check(listed.is_empty() or listed.get("sha256",row.source_sha256)==row.source_sha256,"Matches the delivered manifest "+id)
		check(FileAccess.get_sha256(DIR+id+".png")==row.sha256,"Tile matches its record "+id)
		var mat: StandardMaterial3D=load(DIR+id+".tres")
		check(mat.texture_repeat and mat.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED and mat.texture_filter==BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,"Opaque repeating mipmapped material "+id)
		var tex: Texture2D=mat.albedo_texture
		check(tex.get_width()==512 and tex.get_height()==512,"Imported at 512 px for phones "+id)
		var img: Image=Image.load_from_file(ProjectSettings.globalize_path(DIR+id+".png"))
		var sx:=seam_ratio(img,true);var sy:=seam_ratio(img,false)
		check(sx<1.3 and sy<1.3,"Wrap edges look like any other line %s (%.2f, %.2f)"%[id,sx,sy])
		var timg: Image=tex.get_image();if timg.is_compressed():timg.decompress()
		check(timg.has_mipmaps(),"Mipmaps generated "+id)
	if DisplayServer.get_name()!="headless":
		root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
		var stage:=Node3D.new();root.add_child(stage)
		var world:=WorldEnvironment.new();var env:=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("0b0b0c")
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("7d7670");env.ambient_light_energy=.35;world.environment=env;stage.add_child(world)
		var torch:=OmniLight3D.new();torch.light_color=Color("f2a85a");torch.light_energy=2.2;torch.omni_range=7;torch.position=Vector3(0,1.6,1.4);stage.add_child(torch)
		var cam:=Camera3D.new();cam.fov=62;cam.current=true;cam.position=Vector3(0,1.5,3.2);stage.add_child(cam);cam.look_at(Vector3(0,1.0,-1.0))
		# A 6 m wide, 2.4 m tall wall with one tile per 2 m cell face, and a 6 x 6 m floor, one tile per cell.
		var wall:=MeshInstance3D.new();var wq:=QuadMesh.new();wq.size=Vector2(6,2.4);wall.mesh=wq;wall.position=Vector3(0,1.2,-1.0)
		var wm: StandardMaterial3D=load(DIR+"stained-masonry.tres").duplicate();wm.uv1_scale=Vector3(3,1,1);wall.material_override=wm;stage.add_child(wall)
		var floor:=MeshInstance3D.new();var fp:=PlaneMesh.new();fp.size=Vector2(6,6);floor.mesh=fp;floor.position=Vector3(0,0,2.0)
		var fm: StandardMaterial3D=load(DIR+"stained-flagstones.tres").duplicate();fm.uv1_scale=Vector3(3,3,1);floor.material_override=fm;stage.add_child(floor)
		for size in [Vector2i(1280,720),Vector2i(844,390)]:
			root.size=size
			for i in 6:await process_frame
			await RenderingServer.frame_post_draw
			var name:="tiled-room-%dx%d.png"%[size.x,size.y]
			check(root.get_texture().get_image().save_png(output.path_join(name))==OK,"Capture "+name);captures.append(name)
		stage.free()
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures},"  "))
	print("BLOOD_TILES ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
