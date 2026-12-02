extends SceneTree
## Texture sharpness audit (owner, 2026-12-02): how many texture pixels cover one metre of the
## world, area by area, for everything the real level builds (walls, floors, ceilings, doors,
## stairs, props and dressing). Measured from each surface's own UV area against its world area,
## times the imported texture size and the material's UV scale, so it covers BoxMesh atlases,
## full-face wall UVs, planes and models alike. Vertex-colour props have no texture: their painted
## detail is measured as colour points per metre, and procedural grain is noted.
##   godot --headless --path . --script res://tools/texture_audit/audit.gd -- OUT_DIR [areas...]
## Native captures (one wall, one long view per area): run through tools/testing/background_godot.py.
const AREAS := ["mines","damp","hollows","grove","cavern","rest","fortress","jail","execution","galleries","reservoir","city"]
var out: String
var area_cache := {}

func _initialize() -> void:
	call_deferred("run")

func _material(mi: MeshInstance3D, s: int) -> Material:
	if mi.material_override: return mi.material_override
	var m := mi.get_surface_override_material(s)
	return m if m else mi.mesh.surface_get_material(s)

## Texture pixels per metre of a world-space multiplied grain (detail layer), or 0.
func _grain_px(m: Material) -> float:
	if m is BaseMaterial3D and m.detail_enabled and m.detail_albedo and m.uv2_triplanar and m.uv2_world_triplanar:
		return m.detail_albedo.get_width()*m.uv2_scale.x
	return 0.0

## [texture, uv_scale, filter, kind] for a material.
func _texture_of(m: Material) -> Array:
	if m is StandardMaterial3D or m is ORMMaterial3D:
		var b: BaseMaterial3D=m
		var f: String = ["nearest","linear","nearest+mips","linear+mips","nearest+mips aniso","linear+mips aniso"][b.texture_filter] if b.texture_filter<6 else "parent"
		if b.uv1_triplanar: return [b.albedo_texture,Vector2(b.uv1_scale.x,b.uv1_scale.y),f,"triplanar"]
		return [b.albedo_texture,Vector2(b.uv1_scale.x,b.uv1_scale.y),f,"uv"]
	if m is ShaderMaterial and m.shader:
		var code: String=m.shader.code
		var f := "nearest" if code.contains("filter_nearest") else "linear"
		for u in m.shader.get_shader_uniform_list():
			var v=m.get_shader_parameter(u.name)
			if v is Texture2D and not String(u.name).contains("noise") and not String(u.name).contains("normal"):
				return [v,Vector2.ONE,f,"shader uv"]
		return [null,Vector2.ONE,f,"procedural" if code.contains("noise") or code.contains("hash") else "flat"]
	return [null,Vector2.ONE,"-","none"]

## World area, UV area and vertex count of one surface at this instance's scale (cached).
func _areas(mi: MeshInstance3D, s: int) -> Array:
	var key := "%d/%d/%s" % [mi.mesh.get_instance_id(),s,str(mi.global_transform.basis)]
	if area_cache.has(key): return area_cache[key]
	var a := mi.mesh.surface_get_arrays(s)
	var v: PackedVector3Array=a[Mesh.ARRAY_VERTEX]; var uv=a[Mesh.ARRAY_TEX_UV]; var idx=a[Mesh.ARRAY_INDEX]
	var b: Basis=mi.global_transform.basis
	var world:=0.0; var uva:=0.0
	var n: int=idx.size() if idx!=null and idx.size()>0 else v.size()
	for t in range(0,n-2,3):
		var i0:int=idx[t] if idx!=null and idx.size()>0 else t
		var i1:int=idx[t+1] if idx!=null and idx.size()>0 else t+1
		var i2:int=idx[t+2] if idx!=null and idx.size()>0 else t+2
		world+=(b*(v[i1]-v[i0])).cross(b*(v[i2]-v[i0])).length()*.5
		if uv!=null and uv.size()==v.size():
			var e1: Vector2=uv[i1]-uv[i0]; var e2: Vector2=uv[i2]-uv[i0]; uva+=absf(e1.x*e2.y-e1.y*e2.x)*.5
	var r := [world,uva,v.size(),a[Mesh.ARRAY_COLOR]!=null]
	area_cache[key]=r
	return r

func _role(mi: MeshInstance3D, level: Node) -> String:
	if mi.get_parent()==level:
		if mi.mesh is PlaneMesh: return "ceiling" if (mi.mesh as PlaneMesh).flip_faces else "floor"
		return "wall"
	var n: Node=mi
	while n and n!=level:
		if n.scene_file_path!="": return n.scene_file_path.trim_prefix("res://")
		n=n.get_parent()
	return "level geometry"

func measure(main) -> Dictionary:
	var groups := {}
	for mi: MeshInstance3D in main._level.find_children("*","MeshInstance3D",true,false):
		if mi.mesh==null or not mi.is_visible_in_tree(): continue
		var role:=_role(mi,main._level)
		for s in mi.mesh.get_surface_count():
			var m:=_material(mi,s); if m==null: continue
			var t:=_texture_of(m); var ar:=_areas(mi,s)
			if ar[0]<1e-5: continue
			var tex: Texture2D=t[0]
			var key:=role+" | "+(m.resource_path if m.resource_path!="" else m.resource_name)
			var g: Dictionary=groups.get(key,{"role":role,"material":m.resource_path if m.resource_path!="" else m.resource_name,"kind":t[3],"filter":t[2],
				"texture":tex.resource_path if tex else "","texture_px":[tex.get_width(),tex.get_height()] if tex else [],"grain_px_per_m":_grain_px(m),"instances":0,"world_m2":0.0,"px_area":0.0,"verts":0,"vertex_colour":false})
			g.instances+=1; g.world_m2+=ar[0]; g.verts+=ar[2]; g.vertex_colour=g.vertex_colour or ar[3]
			if tex:
				var px: float=float(tex.get_width()*tex.get_height())*t[1].x*t[1].y
				if t[3]=="triplanar": g.px_area+=ar[0]*px  # px per m2 directly
				else: g.px_area+=ar[1]*px
			groups[key]=g
	var rows := []
	for g: Dictionary in groups.values():
		g.px_per_m=snappedf(sqrt(g.px_area/g.world_m2),.1) if g.texture!="" else null
		if g.px_per_m!=null and g.px_per_m<2.0:
			g.kind="palette swatches"; g.px_per_m=null  # UVs sit on colour swatches: no texture detail
		g.colour_points_per_m=snappedf(sqrt(g.verts/g.world_m2),.1) if g.vertex_colour else null
		g.world_m2=snappedf(g.world_m2,.01); g.erase("px_area"); g.erase("verts")
		rows.append(g)
	rows.sort_custom(func(a,b): return a.world_m2>b.world_m2)
	return {"rows":rows}

func shot(name: String) -> void:
	if DisplayServer.get_name()=="headless": return
	for f in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name))

func run() -> void:
	var args := OS.get_cmdline_user_args(); out=args[0]; DirAccess.make_dir_recursive_absolute(out)
	var areas: Array = args.slice(1) if args.size()>1 else AREAS
	root.size=Vector2i(1278,590)
	var main=load("res://scenes/main.tscn").instantiate()
	main.play_opening=false; main.wandering=false; main.floor_seed=2026
	root.add_child(main)
	await create_timer(0.5).timeout
	var report := {}
	for area: String in areas:
		main._go_to_area(area,main.Arrival.FROM_ABOVE)
		await create_timer(0.3).timeout
		main._party_state.supplies.oil=main._party_state.supplies.LANTERN_CAPACITY
		report[area]={"theme":main.environment_theme.resource_path if main.environment_theme.resource_path!="" else main.environment_theme.display_name,
			"wall_face_uv":main.environment_theme.wall_face_uv}
		report[area].merge(measure(main))
		# Captures: a wall one cell ahead, then the longest straight view from the arrival.
		var best_wall=null; var best_long=null; var best_len:=0
		var start: Vector2i=main._party.cell
		for dy in range(-6,7):
			for dx in range(-6,7):
				var c: Vector2i=start+Vector2i(dx,dy)
				if not main._map.is_passable(c) or main._map.content_at(c)!=0: continue
				for f in 4:
					var d: Vector2i=main._party.DIRECTIONS[f]
					if best_wall==null and main._map.is_wall(c+d) and main._map.is_passable(c-d): best_wall=[c,f]
					var k:=1
					while main._map.is_passable(c+d*k) and k<8: k+=1
					if k>best_len: best_len=k; best_long=[c,f]
		for pick in [["wall",best_wall],["long",best_long]]:
			if pick[1]==null: continue
			main._party.place(main._map,pick[1][0]); main._party.facing=pick[1][1]; main._party.rotation.y=main._party._facing_to_yaw(pick[1][1])
			await shot("%s-%s.png"%[area,pick[0]])
		print("AUDITED ",area," rows=",report[area].rows.size())
	FileAccess.open(out.path_join("texture-audit.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("TEXTURE_AUDIT done ",report.size()," areas")
	quit(0)
