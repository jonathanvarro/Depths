extends SceneTree
var checks:=0
var failures:Array[String]=[]
func check(ok:bool,label:String):
	checks+=1
	if not ok:failures.append(label);push_error(label)
func _initialize():call_deferred("run")
func run():
	var args=OS.get_cmdline_user_args();var source:String=args[0];var out:String=args[1];DirAccess.make_dir_recursive_absolute(out)
	root.size=Vector2i(1278,590);DisplayServer.window_set_size(root.size)
	var bg:=ColorRect.new();bg.size=root.size;root.add_child(bg)
	var pic:=TextureRect.new();pic.position=Vector2(20,50);pic.size=Vector2(1238,520);pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;root.add_child(pic)
	var label:=Label.new();label.position=Vector2(24,10);label.add_theme_font_size_override("font_size",20);root.add_child(label)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://all-sources.json"));var captures:Array[String]=[]
	for a in data.assets:
		var im:=Image.load_from_file(source.path_join(a.source));check(im!=null and not im.is_empty(),"source "+a.id);pic.texture=ImageTexture.create_from_image(im);label.text=a.id
		for mood in ["dark","light"]:
			bg.color=Color("19211c") if mood=="dark" else Color("ddd7c9")
			for frame in 4:await process_frame
			await RenderingServer.frame_post_draw
			var name:String=a.id+"-"+mood+".png";check(root.get_texture().get_image().save_png(out.path_join(name))==OK,"capture "+name);captures.append(name)
	FileAccess.open(out.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"physical_iPhone":false,"live_bindings":false},"  "))
	print("COURT_CITY_NATIVE_SOURCES ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
