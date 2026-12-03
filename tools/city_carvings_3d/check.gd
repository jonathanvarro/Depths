extends SceneTree
## City wall carvings in 3D (2026-12-02): scenes are solid stone on a wall origin within budget,
## textured from their paintings; real Main's City, Infirmary and past city place them and no
## flat carving is left. Native captures need a hidden desktop (tools/testing/background_godot.py):
##   -- --script res://tools/city_carvings_3d/check.gd -- OUT_DIR
const DIR := "res://art/dressing/city-carvings-v1/"
const IDS := ["relief-fragment", "empty-lamp-niche", "inscription-band"]
var checks := 0
var failures: Array[String] = []
var out := ""

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message); push_error(message)

func _initialize() -> void:
	call_deferred("run")

func _shoot(name: String) -> void:
	if DisplayServer.get_name() == "headless" or out == "": return
	for f in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty(): out = args[0]; DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1278, 590)
	for id in IDS:
		var node: Node3D = load(DIR + id + ".tscn").instantiate()
		root.add_child(node)
		await process_frame
		check(node.find_children("*", "SpriteBase3D", true, false).is_empty(), id + ": no flat sprite")
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		check(meshes.size() == 1, id + ": one model")
		var tris := 0
		var box := AABB()
		for m: MeshInstance3D in meshes:
			tris += m.mesh.surface_get_array_index_len(0) / 3
			box = m.global_transform * m.get_aabb()
			var mat: StandardMaterial3D = m.material_override
			check(mat != null and mat.albedo_texture != null and mat.albedo_texture.resource_path.ends_with(id + ".png"), id + ": wears its painting")
			check(mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED, id + ": opaque stone")
			check(mat != null and mat.albedo_texture.get_image().has_mipmaps(), id + ": mipmapped (smooth at a distance)")
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, id + ": casts no shadow")
		check(tris > 500 and tris <= 2600, id + ": within the phone budget (%d triangles)" % tris)
		check(box.position.z > -0.005 and box.end.z > 0.02 and box.end.z < 0.12, id + ": sits on the wall and stands 2-12 cm proud (%.3f..%.3f)" % [box.position.z, box.end.z])
		check(absf(box.get_center().x) < 0.05 and absf(box.get_center().y) < 0.05, id + ": centred on its origin (%s)" % box.get_center())
		node.queue_free()
	# A lit wall with the three, torch from the side so the relief reads.
	var stage := Node3D.new(); root.add_child(stage)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.02, 0.02, 0.025)
	env.environment.ambient_light_color = Color(0.25, 0.22, 0.2); env.environment.ambient_light_energy = 0.5
	stage.add_child(env)
	var theme = load("res://themes/buried-city.tres")
	var wall := MeshInstance3D.new(); wall.mesh = QuadMesh.new(); wall.mesh.size = Vector2(4, 2.4)
	wall.position = Vector3(0, 1.2, 0); wall.material_override = theme.wall_material; stage.add_child(wall)
	var floor := MeshInstance3D.new(); floor.mesh = PlaneMesh.new(); floor.mesh.size = Vector2(4, 3)
	floor.position = Vector3(0, 0, 1.5); floor.material_override = theme.floor_material; stage.add_child(floor)
	var light := OmniLight3D.new(); light.position = Vector3(-0.9, 1.6, 1.1); light.light_color = Color(1, 0.75, 0.5)
	light.light_energy = 2.0; light.omni_range = 6; stage.add_child(light)
	var place := {"relief-fragment": Vector3(-1.1, 1.3, 0.003), "empty-lamp-niche": Vector3(0.2, 1.2, 0.003), "inscription-band": Vector3(1.25, 1.45, 0.003)}
	for id in place:
		var n: Node3D = load(DIR + id + ".tscn").instantiate(); n.position = place[id]; stage.add_child(n)
	var cam := Camera3D.new(); stage.add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.45, 2.6); cam.look_at(Vector3(0, 1.3, 0))
	await _shoot("wall")
	for id in place:
		cam.position = place[id] + Vector3(0.7, 0.1, 0.9); cam.look_at(place[id])
		await _shoot("angle-" + id)
	stage.queue_free()
	await process_frame
	# Real Main: the City's districts use the 3D carvings, and no flat one is left.
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false; main.wandering = false; main.floor_seed = 77
	root.add_child(main)
	await create_timer(0.5).timeout
	for area in ["city", "infirmary", "past"]:
		main._go_to_area(area, main.Arrival.FROM_ABOVE)
		await create_timer(0.3).timeout
		var flat := 0
		for s: SpriteBase3D in main._level.find_children("*", "SpriteBase3D", true, false):
			var tex = s.texture if s is Sprite3D else null
			if tex and tex.resource_path.get_file().get_basename() in IDS: flat += 1
		check(flat == 0, area + ": no flat carving left (%d)" % flat)
		var carved: Array = []
		for n: Node in main._level.find_children("*", "Node3D", true, false):
			if String(n.get_meta("dressing_id", "")) in IDS and n.scene_file_path.begins_with(DIR): carved.append(n)
		check(carved.size() >= 8, area + ": walls carved in 3D (%d)" % carved.size())
		var touching := carved.filter(func(n):
			var cell: Vector2i = n.get_meta("cell")
			var off: Vector3 = n.position - Vector3(cell.x * main.CELL_SIZE, 0, cell.y * main.CELL_SIZE)
			return absf(maxf(absf(off.x), absf(off.z)) - main.CELL_SIZE / 2.0) < 0.01)
		check(touching.size() == carved.size(), area + ": every carving's back is on its wall face")
		print("CITY_CARVINGS ", area, " ", carved.size())
		if not carved.is_empty():
			# Look at one from the cell beside it, lantern full.
			var n: Node3D = carved[carved.size() / 2]
			var cell: Vector2i = n.get_meta("cell")
			main._party.place(main._map, cell)
			var out_dir := n.global_transform.basis.z
			main._party.facing = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)].find(Vector2i(roundi(-out_dir.x), roundi(-out_dir.z)))
			main._party.rotation.y = main._party._facing_to_yaw(main._party.facing)
			main._party_state.supplies.oil = main._party_state.supplies.LANTERN_CAPACITY
			await _shoot("live-" + area)
	print("CITY_CARVINGS ", checks, " failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
