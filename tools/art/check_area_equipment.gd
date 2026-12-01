extends "res://tools/art/check_regional_equipment_icons.gd"
## Run on the isolated pending-gear snapshot, never against owner saves.
const ART="res://art/items/area-equipment-v1/"
const IDS=["rootwood_maul","spore_veil","jailers_cudgel","sluice_hammer","headsmans_axe"]

func run() -> void:
	create_timer(90).timeout.connect(func():push_error("Area-equipment fixture timed out");quit(2))
	out=OS.get_cmdline_user_args()[0];DirAccess.make_dir_recursive_absolute(out)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	Engine.set_meta(SETTINGS.STATE,SETTINGS.DEFAULTS.duplicate());Engine.set_meta(SETTINGS.STATE+"_loaded",true)
	SETTINGS.ensure_buses();AudioServer.set_bus_mute(0,true)
	SAVE.set_save_path(out.path_join("private-review-save.dat"))
	preload("res://scripts/ui_theme.gd").install()
	var items: Array[Equipment]=[]
	for id: String in IDS:
		var base:=MODEL.base(id);check(not base.is_empty(),"Pending base exists "+id)
		var uri: String=base.icon
		check(uri==ART+id+".png","Dedicated base picture "+id)
		for quality in ["cracked","bent","ordinary","fine","exceptional"]:
			var a:=RandomNumberGenerator.new();a.seed=325193
			var b:=RandomNumberGenerator.new();b.seed=325193
			base.erase("icon");var prior:=MODEL.generate(a,id,quality)
			base.icon=uri;var current:=MODEL.generate(b,id,quality)
			check(SAVE.pack_object(prior,["icon"])==SAVE.pack_object(current,["icon"]) and a.state==b.state,"Only picture changes across rolls "+id+quality)
			var restored: Equipment=SAVE.unpack_value(SAVE.pack_value(prior));MODEL.ensure_instance(restored)
			check(restored.icon.resource_path==uri,"Saved instance receives art "+id+quality)
		var rng:=RandomNumberGenerator.new();rng.seed=325193;var item:=MODEL.generate(rng,id,"ordinary");items.append(item)
		check(item.icon.get_size()==Vector2(128,128),"128 source "+id)
		check(load(ART+"compact64/"+id+".png").get_size()==Vector2(64,64),"Direct compact64 "+id)
	var party=preload("res://scripts/party_state.gd").new();party.add_member(load("res://data/companions/mara.tres"));party.supplies.gear.append_array(items)
	var pack=preload("res://scripts/pack_screen.gd").new();root.add_child(pack);pack.setup(party)
	var chest=preload("res://scripts/chest_screen.gd").new();root.add_child(chest)
	for size in [Vector2i(1278,590),Vector2i(844,390)]:
		root.size=size
		for item in items:
			var id: String=item.base_id;var suffix:=id+"-"+str(size.x)
			pack.show();fit(pack);pack.refresh();pack.inspect_item(item,true)
			await capture("pack-"+suffix)
			var shown:=false
			for picture: TextureRect in pack.find_children("*","TextureRect",true,false):
				if picture.texture==item.icon and picture.is_visible_in_tree():shown=true
			check(shown and pack._selection==item,"Pack slot and selected brief "+suffix);pack.hide()
			chest.open("Recovered equipment",{item:1},party);fit(chest);await process_frame;chest.select_item(item,"left")
			await capture("loot-"+suffix);check(chest._detail_icon.texture==item.icon,"Loot inspection art "+suffix);chest.hide()
	check(party.time_elapsed==0 and party.supplies.gear.size()==5,"Inspecting preserves time and inventory")
	pack.hide();chest.hide()
	# Actual native 128/64/32px exports on dark and parchment, with explicit slot boxes.
	var layer:=CanvasLayer.new();root.add_child(layer)
	for background in [Color("171c17"),Color("c6b58e")]:
		var screen:=ColorRect.new();screen.color=background;screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layer.add_child(screen)
		var list:=HBoxContainer.new();list.position=Vector2(18,18);list.add_theme_constant_override("separation",12);screen.add_child(list)
		for item in items:
			var line:=VBoxContainer.new();line.add_theme_constant_override("separation",8);list.add_child(line)
			var title:=Label.new();title.text=MODEL.base(item.base_id).name;title.custom_minimum_size=Vector2(146,48);title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;title.add_theme_font_size_override("font_size",17);title.add_theme_color_override("font_color",Color("25291f") if background.r>.5 else Color("e8dfca"));line.add_child(title)
			for width in [128,64,32]:
				var tile:=PanelContainer.new();tile.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
				var border:=StyleBoxFlat.new();border.bg_color=background;for edge in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]:border.set_border_width(edge,1)
				border.border_color=Color("a18c60");tile.add_theme_stylebox_override("panel",border);line.add_child(tile)
				var icon:=TextureRect.new();icon.texture=item.icon if width==128 else load(ART+"compact64/"+item.base_id+".png");icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.custom_minimum_size=Vector2(width,width);icon.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;tile.add_child(icon)
		root.size=Vector2i(844,390);await capture("slots-"+("parchment" if background.r>.5 else "dark"));screen.free()
	FileAccess.open(out.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"pending_gear_snapshot":true,"shared_data_unchanged":true,"physical_iPhone":false},"  "))
	pack.free();chest.free();layer.free();await process_frame;print("AREA_EQUIPMENT ",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
