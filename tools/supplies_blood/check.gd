extends "res://tools/art/check_regional_equipment_icons.gd"
## Render only on #253's private desktop, with a private APPDATA/save path.
const ART := "res://art/items/supplies-v2/"
const SURFACES := "res://art/textures/execution-blood-v1/"
const IDS := ["climbing_spike","bottled_echo","gravewax"]

func run() -> void:
	create_timer(90).timeout.connect(func(): push_error("Supplies/blood fixture timeout"); quit(2))
	out=OS.get_cmdline_user_args()[0];DirAccess.make_dir_recursive_absolute(out)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	Engine.set_meta(SETTINGS.STATE,SETTINGS.DEFAULTS.duplicate())
	Engine.set_meta(SETTINGS.STATE+"_loaded",true)
	SETTINGS.ensure_buses();AudioServer.set_bus_mute(0,true)
	SAVE.set_save_path(out.path_join("private-review-save.dat"))
	preload("res://scripts/ui_theme.gd").install()
	var items: Array[SupplyItem]=[]
	var party=preload("res://scripts/party_state.gd").new()
	party.add_member(load("res://data/companions/mara.tres"))
	party.supplies.gold=90
	for id: String in IDS:
		var item=load("res://data/items/"+id+".tres") as SupplyItem
		items.append(item);party.supplies.add(item,1)
		check(item.icon.resource_path==ART+id+".png","Dedicated icon "+id)
		check(item.icon.get_size()==Vector2(128,128),"Runtime 128 icon "+id)
		check(load(ART+"compact64/"+id+".png").get_size()==Vector2(64,64),"Direct64 "+id)
	check(items[0].effect==14 and items[0].price==18,"Spike rules retained")
	check(items[1].effect==15 and items[1].price==16,"Echo rules retained")
	check(items[2].effect==16 and items[2].amount==80,"Wax rules retained")
	var pack=preload("res://scripts/pack_screen.gd").new();root.add_child(pack);pack.setup(party)
	var chest=preload("res://scripts/chest_screen.gd").new();root.add_child(chest)
	var merchant=preload("res://scripts/merchant_screen.gd").new();root.add_child(merchant)
	var camp=preload("res://scripts/camp_state.gd").new();camp.merchant_unloading=false
	for size in [Vector2i(1278,590),Vector2i(844,390)]:
		root.size=size
		for item in items:
			var suffix=item.icon.resource_path.get_file().get_basename()+"-"+str(size.x)
			pack.show();fit(pack);pack.refresh();pack.inspect_item(item,true)
			await capture("pack-"+suffix)
			check(pack._selection==item,"Pack selection "+suffix)
			var shown:=false
			for picture: TextureRect in pack.find_children("*","TextureRect",true,false):
				if picture.texture==item.icon and picture.is_visible_in_tree():shown=true
			check(shown,"Pack slot picture "+suffix);pack.hide()
			chest.open("Recovered supplies",{item:1},party);fit(chest)
			await process_frame;chest.select_item(item,"left");await capture("loot-"+suffix)
			check(chest._detail_icon.texture==item.icon,"Loot inspection "+suffix);chest.hide()
			merchant.open(camp,party);fit(merchant)
			await process_frame;merchant.select_item(item,"right");await capture("merchant-"+suffix)
			check(merchant._detail_icon.texture==item.icon,"Merchant inspection "+suffix);merchant.hide()
	check(party.time_elapsed==0 and party.supplies.gold==90,"Inspection preserves time and purse")
	for item in items:check(party.supplies.count(item)==1,"Inspection preserves inventory "+item.display_name)
	pack.free();chest.free();merchant.free()
	if DisplayServer.get_name()!="headless":
		root.size=Vector2i(768,768)
		var layer:=CanvasLayer.new();root.add_child(layer)
		var panel:=ColorRect.new();panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layer.add_child(panel)
		for id: String in ["blood-wall","blood-floor"]:
			var texture=load(SURFACES+id+".png") as Texture2D
			check(texture.get_size()==Vector2(512,512),"512 surface "+id)
			var material:=ShaderMaterial.new();material.shader=load(SURFACES+"preview.gdshader")
			material.set_shader_parameter("albedo_texture",texture)
			material.set_shader_parameter("tile_scale",Vector2(3,3))
			panel.material=material;await capture(id+"-repeat")
			var image:=root.get_texture().get_image()
			# Compare join variation with ordinary neighbouring texture variation.
			var seam:=Vector2.ZERO;var regular:=Vector2.ZERO
			for y in range(16,752):
				for x in [255,511]:
					var a:=image.get_pixel(x,y);var b:=image.get_pixel(x+1,y)
					seam.x+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
				for x in [71,173,379,619]:
					var a:=image.get_pixel(x,y);var b:=image.get_pixel(x+1,y)
					regular.x+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
			for x in range(16,752):
				for y in [255,511]:
					var a:=image.get_pixel(x,y);var b:=image.get_pixel(x,y+1)
					seam.y+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
				for y in [71,173,379,619]:
					var a:=image.get_pixel(x,y);var b:=image.get_pixel(x,y+1)
					regular.y+=absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)
			seam/=1472.0;regular/=2944.0
			# Strong horizontal mortar can legitimately exceed an arbitrary interior
			# scanline. Record that diagnostic, then test the one-sided boundary
			# limits on the GPU (epsilon and 1-epsilon, not fract(0)==fract(1)).
			var probes:=[]
			for axis in [1,2]:
				material.set_shader_parameter("probe_axis",axis)
				for frame in 4:await process_frame
				await RenderingServer.frame_post_draw
				var probe:=root.get_texture().get_image();var max_difference:=0.0
				for pixel in range(24,744,3):
					var a:=probe.get_pixel(128,pixel) if axis==1 else probe.get_pixel(pixel,128)
					var b:=probe.get_pixel(640,pixel) if axis==1 else probe.get_pixel(pixel,640)
					max_difference=maxf(max_difference,maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b))))
				check(max_difference<=1.0/255.0+0.0000001,"Matching GPU boundary "+id+" axis "+str(axis))
				material.set_shader_parameter("probe_raw",true)
				for frame in 4:await process_frame
				await RenderingServer.frame_post_draw
				var raw_probe:=root.get_texture().get_image();var raw_difference:=0.0
				for pixel in range(24,744,3):
					var a:=raw_probe.get_pixel(128,pixel) if axis==1 else raw_probe.get_pixel(pixel,128)
					var b:=raw_probe.get_pixel(640,pixel) if axis==1 else raw_probe.get_pixel(pixel,640)
					raw_difference=maxf(raw_difference,maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b))))
				check(raw_difference>max_difference+0.01,"Probe detects untreated discontinuity "+id+" axis "+str(axis))
				material.set_shader_parameter("probe_raw",false)
				probes.append({"axis":axis,"max_rgb_difference":max_difference,"raw_max_rgb_difference":raw_difference,"epsilon":1.0/65536.0})
			material.set_shader_parameter("probe_axis",0)
			FileAccess.open(out.path_join(id+"-seams.json"),FileAccess.WRITE).store_string(JSON.stringify({"join_rgb_sum":[seam.x,seam.y],"ordinary_rgb_sum":[regular.x,regular.y],"boundary_probes":probes},"  "))
		layer.free()
		# Actual spatial material compilation and a lit wall/floor corner.
		var world:=Node3D.new();root.add_child(world)
		var environment:=WorldEnvironment.new();var env:=Environment.new()
		env.background_mode=Environment.BG_COLOR;env.background_color=Color("14191b")
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("c3cfdb");env.ambient_light_energy=0.55
		environment.environment=env;world.add_child(environment)
		var light:=DirectionalLight3D.new();light.rotation_degrees=Vector3(-55,-35,0);light.light_energy=1.3;world.add_child(light)
		var camera:=Camera3D.new();camera.position=Vector3(2.3,2.8,4.3);world.add_child(camera);camera.look_at(Vector3(0,1.0,-1.4));camera.current=true
		var wall:=MeshInstance3D.new();var quad:=QuadMesh.new();quad.size=Vector2(8,3.6);wall.mesh=quad;wall.position=Vector3(0,1.8,-3)
		var wall_mat=load(SURFACES+"blood-wall.tres").duplicate() as ShaderMaterial
		wall_mat.set_shader_parameter("tile_scale",Vector2(4,2));wall.material_override=wall_mat;world.add_child(wall)
		var floor_mesh:=MeshInstance3D.new();var plane:=PlaneMesh.new();plane.size=Vector2(8,8);floor_mesh.mesh=plane
		var floor_mat=load(SURFACES+"blood-floor.tres").duplicate() as ShaderMaterial
		floor_mat.set_shader_parameter("tile_scale",Vector2(4,4));floor_mesh.material_override=floor_mat;world.add_child(floor_mesh)
		root.size=Vector2i(1278,590);await capture("lit-material-corner")
		world.free()
	else:
		for id: String in ["blood-wall","blood-floor"]:
			check(load(SURFACES+id+".tres") is ShaderMaterial,"Material loads "+id)
	FileAccess.open(out.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"renderer":RenderingServer.get_current_rendering_method(),"physical_iPhone":false},"  "))
	await process_frame
	print("SUPPLIES_BLOOD_NATIVE ",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
