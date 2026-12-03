extends SceneTree
## Goblin trophies, litter and marked stone in 3D (owner playtest, 2026-12-02).
## Scenes: solid models, right origins, shared materials, KayKit bones; real Main: the goblin
## areas place them and no flat goblin sprite is left. Native captures need a hidden desktop
## (tools/testing/background_godot.py):  -- --script res://tools/goblin_props_3d/check.gd -- OUT_DIR
const DIR := "res://art/dressing/goblin-camp-v1/"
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
		var b: AABB = node.global_transform.affine_inverse() * m.global_transform * m.get_aabb()
		box = b if first else box.merge(b); first = false
	return box

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if not args.is_empty(): out = args[0]; DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1278, 590)
	var stage := Node3D.new(); root.add_child(stage)
	for id in ["hanging-trophies", "goblin-litter", "goblin-mark"]:
		var node: Node3D = load(DIR + id + ".tscn").instantiate()
		stage.add_child(node)
		await process_frame
		check(node.find_children("*", "SpriteBase3D", true, false).is_empty(), id + ": no flat sprite")
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		check(not meshes.is_empty(), id + ": has a model")
		var tris := 0
		for m: MeshInstance3D in meshes:
			check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, id + ": casts no shadow")
			for s in m.mesh.get_surface_count():
				tris += m.mesh.surface_get_array_index_len(s) / 3
				var mat: Material = m.get_active_material(s)
				check(mat != null and not (mat is StandardMaterial3D and mat.albedo_texture == null and mat.resource_name != ""), id + ": surface %d has its shared material" % s)
		check(tris < 3000, id + ": inside the 3,000-triangle prop budget (%d)" % tris)
		var box := _bounds(node)
		if id == "hanging-trophies":
			check(box.end.y <= 0.02 and box.position.y > -0.75, id + ": hangs from its roof origin, within 0.75 m (%s)" % box)
			check(node.get_node("Bones").get_child_count() == 4, id + ": four bones and a skull hang from it")
		else:
			check(absf(box.position.y) < 0.01, id + ": sits on its floor origin (%.3f)" % box.position.y)
		if id == "goblin-mark":
			check(box.size.y > 0.5 and box.size.y < 0.8, id + ": about knee-to-hip high (%.2f)" % box.size.y)
			var daub := false
			for m: MeshInstance3D in meshes:
				for s in m.mesh.get_surface_count():
					var mat := m.get_active_material(s)
					if mat is StandardMaterial3D and mat.resource_name == "Daub":
						daub = mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR and mat.albedo_texture != null
			check(daub, id + ": the red hand is painted on its face (alpha-scissor daub)")
		node.queue_free()
	# A lit gallery of the three, as in a goblin tunnel.
	await process_frame
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.02, 0.02, 0.025)
	env.environment.ambient_light_color = Color(0.25, 0.22, 0.2); env.environment.ambient_light_energy = 0.6
	stage.add_child(env)
	var floor := MeshInstance3D.new(); floor.mesh = PlaneMesh.new(); floor.mesh.size = Vector2(8, 8)
	floor.material_override = load("res://themes/fortress.tres").floor_material if load("res://themes/fortress.tres").get("floor_material") else null
	stage.add_child(floor)
	var roof := MeshInstance3D.new(); roof.mesh = PlaneMesh.new(); roof.mesh.size = Vector2(8, 8); roof.mesh.flip_faces = true
	roof.position.y = 2.4; stage.add_child(roof)
	var light := OmniLight3D.new(); light.position = Vector3(0.3, 1.8, 1.6); light.light_color = Color(1, 0.75, 0.5)
	light.light_energy = 2.2; light.omni_range = 7; stage.add_child(light)
	var place := {"goblin-mark": Vector3(-0.95, 0, 0), "goblin-litter": Vector3(0.05, 0, 0.5), "hanging-trophies": Vector3(0.95, 2.39, 0.1)}
	for id in place:
		var n: Node3D = load(DIR + id + ".tscn").instantiate(); n.position = place[id]; stage.add_child(n)
	var cam := Camera3D.new(); stage.add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.45, 3.0); cam.look_at(Vector3(0, 0.75, 0))
	await _shoot("gallery")
	for id in place:
		cam.position = place[id] + Vector3(0.0, 0.9 if id != "hanging-trophies" else -1.4, 1.3)
		cam.look_at(place[id] + Vector3(0, -0.3 if id == "hanging-trophies" else 0.25, 0))
		await _shoot("close-" + id)
	stage.queue_free()
	await process_frame
	# Real Main: the goblin areas use the 3D pieces and keep no flat goblin sprite.
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false; main.wandering = false; main.floor_seed = 77
	root.add_child(main)
	await create_timer(0.5).timeout
	var seen := {}
	for area in ["fortress", "jail", "execution"]:
		main._go_to_area(area, main.Arrival.FROM_ABOVE)
		await create_timer(0.3).timeout
		var flat := 0
		for s: SpriteBase3D in main._level.find_children("*", "SpriteBase3D", true, false):
			var tex = s.texture if s is Sprite3D else null
			var path: String = tex.resource_path if tex else ""
			if path.ends_with("hanging-trophies.png") or path.ends_with("goblin-litter.png") or path.ends_with("goblin-mark.png"):
				flat += 1
		check(flat == 0, area + ": no flat trophies, litter or goblin mark left (%d)" % flat)
		for n: Node in main._level.find_children("*", "Node3D", true, false):
			var key := String(n.get_meta("dressing_id", ""))
			if key in ["hanging-trophies", "goblin-litter", "goblin-mark"] and n.scene_file_path.begins_with(DIR):
				seen[key] = seen.get(key, 0) + 1
				if key == "hanging-trophies" and not seen.has("shot-" + area):
					# Stand a cell away from it and look at it.
					var cell: Vector2i = Vector2i(roundi(n.global_position.x / main.CELL_SIZE), roundi(n.global_position.z / main.CELL_SIZE))
					for d in 4:
						var from: Vector2i = cell - main._party.DIRECTIONS[d]
						if main._map.is_passable(from):
							main._party.place(main._map, from); main._party.facing = d
							main._party.rotation.y = main._party._facing_to_yaw(d)
							main._party_state.supplies.oil = main._party_state.supplies.LANTERN_CAPACITY
							seen["shot-" + area] = true
							await _shoot("live-" + area)
							break
	print("GOBLIN_PROPS seen ", seen)
	check(seen.get("hanging-trophies", 0) > 0 and seen.get("goblin-litter", 0) > 0, "The goblin areas hang 3D trophies and drop 3D litter")
	print("GOBLIN_PROPS ", checks, " failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
