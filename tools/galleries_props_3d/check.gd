extends SceneTree
## Galleries waterworks in 3D (2026-12-02): the dripping channel and the silted lamp are solid,
## on the right origins and within budget; the drip stops in still mode; real Main's Galleries
## place them and no flat one is left. Native captures need a hidden desktop
## (tools/testing/background_godot.py):  -- --script res://tools/galleries_props_3d/check.gd -- OUT_DIR
const DIR := "res://art/dressing/waterworks-3d-v1/"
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

func _bounds(node: Node3D) -> AABB:
	var box := AABB(); var first := true
	for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if not m.is_visible_in_tree(): continue
		var b: AABB = node.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
		box = b if first else box.merge(b); first = false
	return box

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty(): out = args[0]; DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1278, 590)
	for id in ["dripping-channel", "silted-lamp"]:
		var node: Node3D = load(DIR + id + ".tscn").instantiate()
		root.add_child(node)
		await process_frame
		check(node.find_children("*", "Sprite3D", true, false).is_empty(), id + ": no flat picture")
		var tris := 0
		for m: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, id + ": casts no shadow")
			for s in m.mesh.get_surface_count():
				tris += m.mesh.surface_get_array_index_len(s) / 3
				check(m.get_active_material(s) != null, id + ": surface has a material")
		check(tris < 3000, id + ": inside the prop budget (%d triangles)" % tris)
		var box := _bounds(node)
		if id == "dripping-channel":
			check(box.position.z > -0.005 and box.end.z < 0.3, id + ": its back on the wall face (%.3f..%.3f)" % [box.position.z, box.end.z])
			check(box.size.y > 1.4 and box.size.y < 1.8, id + ": about 1.6 m tall (%.2f)" % box.size.y)
			var drip := node.get_node("Drip") as AnimatedSprite3D
			node.set_motion(true); check(drip.is_playing(), id + ": drips with motion on")
			node.set_motion(false); check(not drip.is_playing(), id + ": still in still mode")
		else:
			check(box.position.y > -0.07 and box.end.y < 0.32, id + ": lying low, sunk a little in its silt (%.3f..%.3f)" % [box.position.y, box.end.y])
			check(node.get_node("Lantern").lit == false, id + ": the lantern is dead")
		node.queue_free()
	# Native gallery: a wall with the channel, the lamp at its foot, torch from the side.
	var stage := Node3D.new(); root.add_child(stage)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.02, 0.02, 0.025)
	env.environment.ambient_light_color = Color(0.25, 0.24, 0.24); env.environment.ambient_light_energy = 0.5
	stage.add_child(env)
	var wall := MeshInstance3D.new(); wall.mesh = QuadMesh.new(); wall.mesh.size = Vector2(4, 2.4); wall.position = Vector3(0, 1.2, 0)
	wall.material_override = load("res://art/textures/descent-surfaces-v1/drowned-masonry-ceiling.tres"); stage.add_child(wall)
	var floor := MeshInstance3D.new(); floor.mesh = PlaneMesh.new(); floor.mesh.size = Vector2(4, 3); floor.position = Vector3(0, 0, 1.5)
	stage.add_child(floor)
	var light := OmniLight3D.new(); light.position = Vector3(-0.8, 1.6, 1.2); light.light_color = Color(1, 0.78, 0.55)
	light.light_energy = 2.2; light.omni_range = 6; stage.add_child(light)
	var ch: Node3D = load(DIR + "dripping-channel.tscn").instantiate(); ch.position = Vector3(-0.3, 1.23, 0.0); stage.add_child(ch)
	var lamp: Node3D = load(DIR + "silted-lamp.tscn").instantiate(); lamp.position = Vector3(0.55, 0, 0.35); stage.add_child(lamp)
	var cam := Camera3D.new(); stage.add_child(cam); cam.current = true
	cam.position = Vector3(0.1, 1.4, 2.6); cam.look_at(Vector3(0.1, 0.9, 0))
	await _shoot("wall")
	cam.position = Vector3(1.3, 0.8, 1.2); cam.look_at(Vector3(0.4, 0.4, 0.2))
	await _shoot("angle")
	stage.queue_free()
	await process_frame
	# Real Main: the Galleries use the 3D pieces.
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false; main.wandering = false; main.floor_seed = 77
	root.add_child(main)
	await create_timer(0.5).timeout
	main._go_to_area("galleries", main.Arrival.FROM_ABOVE)
	await create_timer(0.3).timeout
	var flat := 0
	for s: Sprite3D in main._level.find_children("*", "Sprite3D", true, false):
		if s.texture and s.texture.resource_path.get_base_dir().ends_with("waterworks-v1"): flat += 1
	check(flat == 0, "Galleries: no flat channel or lamp left (%d)" % flat)
	var works: Node = main._level.get_node("Waterworks")
	var channels := works.get_children().filter(func(n): return n.scene_file_path == DIR + "dripping-channel.tscn")
	var lamps := works.get_children().filter(func(n): return n.scene_file_path == DIR + "silted-lamp.tscn")
	check(channels.size() > 0 and lamps.size() > 0, "Galleries: 3D channels (%d) and silted lamps (%d)" % [channels.size(), lamps.size()])
	print("GALLERIES_PROPS channels=", channels.size(), " lamps=", lamps.size())
	main._party_state.supplies.oil = main._party_state.supplies.LANTERN_CAPACITY
	for pair in [["channel", channels], ["lamp", lamps]]:
		if pair[1].is_empty(): continue
		var n: Node3D = pair[1][0]
		var cell := Vector2i(roundi(n.position.x / main.CELL_SIZE), roundi(n.position.z / main.CELL_SIZE))
		var front := n.global_transform.basis.z
		var facing := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)].find(Vector2i(roundi(-front.x), roundi(-front.z)))
		var back: Vector2i = cell - [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)][facing]
		main._party.place(main._map, back if main._map.is_passable(back) else cell)
		main._party.facing = facing; main._party.rotation.y = main._party._facing_to_yaw(facing)
		await _shoot("live-" + pair[0])
	print("GALLERIES_PROPS ", checks, " failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
