extends SceneTree
## In-game check for any creature built by tools/creatures_v2 (#356): loads what the game would
## load and checks what the fight, the framing and the ambient fades rely on.
##
##   godot --headless --path . --script res://tools/creatures_v2/check.gd -- CATALOG [OUT_DIR] [MAX_TRIS]
##
## CATALOG is the build's catalog.json (an absolute path, or res://...). When its model is a res://
## scene the build wrote, that scene is loaded as the game loads it; a testbed's model (under build/,
## which Godot never imports) is put together at runtime the same way: its glb and painted atlas on
## the creatures-v2 actor. With OUT_DIR and a real display (tools/testing/background_godot.py: a
## hidden desktop) it also saves captures on a cave floor at phone size. Prints CREATURE_CHECK.
const FoeView := preload("res://scripts/foe_view.gd")
const ACTOR := preload("res://art/enemies/creatures-v2/actor.gd")
const NEEDS := {  # clips each family's fights and wanderers ask for
	"biped": ["idle", "walk", "attack", "hurt", "fall"],
	"quadruped": ["idle", "walk", "run", "attack", "hurt", "fall"],
	"octopod": ["idle", "walk", "attack", "hurt", "fall"]}
var checks := 0
var failures: Array[String] = []
var out := ""

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message); push_error(message)
	else: print("  ok  ", message)

func _initialize() -> void:
	call_deferred("run")

func _shoot(name: String) -> void:
	if DisplayServer.get_name() == "headless" or out == "": return
	for f in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))

func _aabb(d: Array) -> AABB:
	return AABB(Vector3(d[0], d[1], d[2]), Vector3(d[3], d[4], d[5]))

## A build outside res:// (a testbed): its glb and atlas, on the creatures-v2 actor, as the
## build's .tscn would put them together.
func _assemble(cat: Dictionary, dir: String) -> Node3D:
	var name: String = cat["model"].get_file().get_basename()
	var doc := GLTFDocument.new(); var state := GLTFState.new()
	var err := doc.append_from_file(dir.path_join(name + ".glb"), state)
	check(err == OK, "the glb loads (%s)" % error_string(err))
	var model := doc.generate_scene(state); model.name = "Model"
	var image := Image.load_from_file(dir.path_join(name + ".png")); image.generate_mipmaps()
	var material := StandardMaterial3D.new(); material.albedo_texture = ImageTexture.create_from_image(image)
	material.roughness = 0.85; material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var node := Node3D.new(); node.set_script(ACTOR)
	node.palette_material = material
	node.held_poses = PackedStringArray(cat.get("held", []))
	var bounds := {}
	for pose in cat.get("pose_bounds", {}): bounds[pose] = _aabb(cat["pose_bounds"][pose])
	node.pose_bounds = bounds
	node.set_meta("visual_height", cat["height_m"])
	node.add_child(model)
	return node

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var catalog_path: String = args[0]
	if args.size() > 1 and args[1] != "": out = args[1]; DirAccess.make_dir_recursive_absolute(out)
	var max_tris := int(args[2]) if args.size() > 2 else 6000
	root.size = Vector2i(1278, 590)
	var cat: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(catalog_path))
	var family: String = cat["family"]
	print("CREATURE ", cat["model"], " (", family, ")")
	var node: Node3D
	var scene_path: String = String(cat["model"]).get_basename() + ".tscn"
	if String(cat["model"]).begins_with("res://") and ResourceLoader.exists(scene_path):
		node = (load(scene_path) as PackedScene).instantiate()
	else:
		node = _assemble(cat, catalog_path.get_base_dir())
	root.add_child(node)
	await process_frame
	check(FoeView.is_model(node), "a 3D model the fight can pose")
	var player: AnimationPlayer = node.player
	for clip in NEEDS.get(family, ["idle"]):
		check(player.has_animation(clip), "has its %s clip" % clip)
	for clip in cat["clips"]:
		check(player.has_animation(clip), "the catalog's %s clip is in the model" % clip)
	for clip in cat.get("held", []):
		check(player.get_animation(clip).loop_mode == Animation.LOOP_LINEAR, clip + ": held while it waits")
	for clip in ["idle", "walk", "run"]:
		if player.has_animation(clip): check(player.get_animation(clip).loop_mode == Animation.LOOP_LINEAR, clip + " loops")
	if player.has_animation("attack"):
		check(player.get_animation("attack").length >= 7.0 / 24.0 + 0.1, "attack is still moving when the blow lands")
	var meshes := node.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.name != "ContactShade")
	check(meshes.size() == 1, "one skinned mesh (%d)" % meshes.size())
	var tris := 0
	for m: MeshInstance3D in meshes:
		check(m.mesh.get_surface_count() == 1, "one draw")
		tris += m.mesh.surface_get_array_index_len(0) / 3
		var mat := m.material_override as StandardMaterial3D
		check(mat != null and mat.albedo_texture != null, "wears its painted atlas")
		check(mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED, "opaque while fully visible")
		check(mat != null and mat.albedo_texture.get_image().has_mipmaps(), "atlas is mipmapped")
		check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "casts no shadow")
		check(m.skin != null, "skinned")
	check(tris == int(cat["triangles"]), "triangles as built (%d)" % tris)
	check(tris <= max_tris, "within its budget (%d of %d triangles)" % [tris, max_tris])
	check(absf(float(node.get_meta("visual_height")) - float(cat["height_m"])) < 0.01, "tags know its height (%s m)" % cat["height_m"])
	if node.has_method("framing_bounds"):
		for pose in cat["clips"]:
			node.play(pose); var b: AABB = node.framing_bounds()
			check(b.size.y > 0.5 * float(cat["height_m"]) and b.position.y > -0.05, pose + ": framing envelope stands on the floor (%s)" % b)
		node.play("idle")
		check(node.has_method("tag_clearance"), "says how far above it the name tag goes")
	if node.has_method("set_opacity"):
		var mesh: MeshInstance3D = meshes[0]; var solid: Material = mesh.material_override
		node.set_opacity(0.4)
		var faded := mesh.material_override as StandardMaterial3D
		check(faded != solid and faded.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and is_equal_approx(faded.albedo_color.a, 0.4), "fades for ambient sightings")
		check(node.contact != null and not node.contact.visible, "its contact shade hides while faint")
		node.set_opacity(1.0)
		check(mesh.material_override == solid, "back to the opaque material at full opacity")
		check(node.contact.visible, "contact shade back")
	node.set_motion(false); node.play("attack")
	check(is_equal_approx(player.current_animation_position, node.STATIC_TIME["attack"]), "still mode shows the bite/blow at its impact")
	node.set_motion(false); node.play("fall")
	check(is_equal_approx(player.current_animation_position, player.get_animation("fall").length), "still mode shows it fallen")
	# Every clip starts clean, whatever played before it (bones a clip never moves go back to rest).
	var skeleton: Skeleton3D = node.find_children("*", "Skeleton3D", true, false)[0]
	var poses := func() -> Array:
		var a := []
		for b in skeleton.get_bone_count(): a.append([skeleton.get_bone_pose_position(b), skeleton.get_bone_pose_rotation(b)])
		return a
	player.stop(); node.sample("idle", 0.0); await process_frame
	var clean: Array = poses.call()
	for before in cat["clips"]:
		player.stop(); node.sample(before, player.get_animation(before).length); await process_frame
		player.stop(); node.sample("idle", 0.0); await process_frame
		var now: Array = poses.call(); var worst := 0.0
		for b in now.size(): worst = maxf(worst, maxf((now[b][0] - clean[b][0]).length(), now[b][1].angle_to(clean[b][1])))
		check(worst < 0.001, "idle after %s is the same idle (off by %.4f)" % [before, worst])
	node.set_motion(true); node.play("idle")

	if out != "" and DisplayServer.get_name() != "headless":
		var stage := Node3D.new(); root.add_child(stage)
		var env := WorldEnvironment.new(); env.environment = Environment.new()
		env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.02, 0.02, 0.025)
		env.environment.ambient_light_color = Color(0.3, 0.27, 0.25); env.environment.ambient_light_energy = 0.5
		stage.add_child(env)
		var theme = load("res://themes/cave.tres")
		var floor := MeshInstance3D.new(); floor.mesh = PlaneMesh.new(); floor.mesh.size = Vector2(2, 2)  # one cell, as the theme tiles it
		floor.material_override = theme.floor_material; stage.add_child(floor)
		var light := OmniLight3D.new(); light.light_color = Color(1, 0.78, 0.55); light.light_energy = 2.2; light.omni_range = 6
		stage.add_child(light)
		node.reparent(stage); node.position = Vector3.ZERO; node.rotation = Vector3.ZERO
		for f in 3: await process_frame          # let the moved skeleton settle before the first still
		var h := float(cat["height_m"]); var b: AABB = node.framing_bounds() if node.has_method("framing_bounds") else AABB(Vector3(-.4, 0, -.4), Vector3(.8, h, .8))
		var idle_box: AABB = node.framing_bounds() if node.has_method("framing_bounds") else AABB(Vector3(-.4, 0, -.4), Vector3(.8, h, .8))
		# In front of its nose, from its height (a tail can be longer); tall ones are not pushed as far back.
		var reach := idle_box.end.z + maxf(minf(h * 3.0, h * 1.2 + 2.0), 0.8)
		var cam := Camera3D.new(); stage.add_child(cam); cam.current = true; cam.fov = 50
		light.reparent(cam); light.position = Vector3(reach * .35, h * .8 + .4, 0)   # a lamp carried by whoever looks
		light.omni_range = maxf(6.0, reach * 2.5)
		cam.position = Vector3(0, h * 1.6 + .3, reach); cam.look_at(Vector3(0, h * .4, 0))
		node.set_motion(false)
		for pose in ["idle", "attack", "hurt", "fall", "walk", "run"]:
			if not player.has_animation(pose): continue
			player.stop()                        # no cross-fade from the last pose in a still capture
			node.sample(pose, player.get_animation(pose).length if pose == "fall" else node.STATIC_TIME.get(pose, 0.0))
			await _shoot("pose-" + pose)
		for clip in cat["clips"]:                  # role clips (drum, draw, snare, brace...) at their middle
			if clip in ["idle", "attack", "hurt", "fall", "walk", "run"]: continue
			player.stop(); node.sample(clip, node.STATIC_TIME.get(clip, player.get_animation(clip).length * .5))
			await _shoot("clip-" + clip)
		player.stop(); node.sample("idle", 0.0)
		cam.position = Vector3(reach * .8, h * 1.4 + .2, reach * .8); cam.look_at(Vector3(0, h * .4, 0))
		await _shoot("angle-idle")
		cam.position = Vector3(-reach * .5, h * 1.4 + .2, -reach * .9); cam.look_at(Vector3(0, h * .4, 0))
		await _shoot("back-idle")                  # its painted back, as a party walking up behind it sees it
		cam.position = Vector3(reach * .8, h * 1.4 + .2, -reach * .3); cam.look_at(Vector3(0, h * .4, 0))
		await _shoot("side-idle")                  # where front and back paintings meet
		if node.has_method("set_opacity"):
			node.set_opacity(0.45); await _shoot("faded"); node.set_opacity(1.0)
	print("CREATURE_CHECK ", checks, " failures=", failures.size())
	for f in failures: print("FAIL ", f)
	quit(0 if failures.is_empty() else 1)
