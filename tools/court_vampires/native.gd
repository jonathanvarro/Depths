extends SceneTree
var checks:=0
var failures:Array[String]=[]
func check(ok:bool,label:String):
	checks+=1
	if not ok:failures.append(label)
func _initialize():call_deferred("run")
func run():
	var args=OS.get_cmdline_user_args();var source:String=args[0];var out:String=args[1];DirAccess.make_dir_recursive_absolute(out)
	var background:=ColorRect.new();root.add_child(background)
	var row:=HBoxContainer.new();root.add_child(row);row.add_theme_constant_override("separation",16)
	for id in ["court-thrall","blood-starved-noble","pale-warden"]:
		var im:=Image.load_from_file(source.path_join(id+".png"));check(im!=null and im.has_mipmaps()==false,"source load "+id)
		var col:=VBoxContainer.new();col.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(col)
		var label:=Label.new();label.text=id;label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.add_theme_font_size_override("font_size",16);col.add_child(label)
		var pic:=TextureRect.new();pic.texture=ImageTexture.create_from_image(im);pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;pic.size_flags_vertical=Control.SIZE_EXPAND_FILL;col.add_child(pic)
	for size in [Vector2i(1278,590),Vector2i(1334,750)]:
		root.size=size;DisplayServer.window_set_size(size);background.size=size;row.position=Vector2(24,24);row.size=Vector2(size)-Vector2(48,48)
		for mood in ["dark","light"]:
			background.color=Color("19211c") if mood=="dark" else Color("ddd7c9")
			for frame in 6:await process_frame
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(out.path_join(str(size.x)+"-"+mood+".png"))==OK,"capture")
	FileAccess.open(out.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"physical_iPhone":false,"live_bindings":false},"  "))
	print("COURT_NATIVE ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
