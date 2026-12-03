extends SceneTree
## The Executioner in 3D (2026-12-02): his own model from the approved painting is the live boss
## art; it has every clip the fight asks for, holds its wind-ups, stays inside the phone budget, and
## the fight picks the right wind-up, blow and pinned pose. Native captures need a hidden desktop
## (tools/testing/background_godot.py):  -- --script res://tools/executioner_3d/check.gd -- OUT_DIR
const FoeView := preload("res://scripts/foe_view.gd")
const CombatState := preload("res://scripts/combat_state.gd")
const PartyState := preload("res://scripts/party_state.gd")
const Recruits := preload("res://scripts/recruits.gd")
const SCENE := "res://art/enemies/executioner-v1/executioner.tscn"
const CLIPS := ["idle", "walk", "attack", "heavy", "heavy-left", "heavy-right", "heavy-back", "heavy-brace", "wind-up",
	"wind-up-left", "wind-up-right", "wind-up-back", "wind-up-brace", "hurt", "recover", "pinned", "fall"]
const HELD := ["wind-up", "wind-up-left", "wind-up-right", "wind-up-back", "wind-up-brace", "recover", "pinned"]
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
	var headsman: EnemyType = load("res://data/enemies/headsman.tres")
	check(headsman.model.resource_path == SCENE, "the Executioner's live model is his own (%s)" % headsman.model.resource_path)
	var node: Node3D = headsman.model.instantiate()
	root.add_child(node)
	await process_frame
	check(FoeView.is_model(node), "a 3D model the fight can pose")
	var player: AnimationPlayer = node.player
	for clip in CLIPS:
		check(player.has_animation(clip), "has its %s clip" % clip)
	for clip in HELD:
		if player.has_animation(clip):
			check(player.get_animation(clip).loop_mode == Animation.LOOP_LINEAR, clip + ": held while it waits")
	for clip in ["attack", "heavy-left", "heavy-right", "heavy-back", "heavy-brace"]:
		if player.has_animation(clip):
			check(player.get_animation(clip).length >= 7.0 / 24.0 + 0.2, clip + ": still swinging when the blow lands (%.2f s)" % player.get_animation(clip).length)
	var meshes := node.find_children("*", "MeshInstance3D", true, false)
	check(meshes.size() == 1, "one skinned mesh (%d)" % meshes.size())
	var tris := 0
	for m: MeshInstance3D in meshes:
		check(m.mesh.get_surface_count() == 1, "one draw")
		for s in m.mesh.get_surface_count(): tris += m.mesh.surface_get_array_index_len(s) / 3
		var mat := m.material_override as StandardMaterial3D
		check(mat != null and mat.albedo_texture != null and mat.albedo_texture.resource_path.ends_with("executioner.png"), "wears his painted atlas")
		check(mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED, "opaque")
		check(mat != null and mat.albedo_texture.get_image().has_mipmaps(), "atlas is mipmapped")
		check(m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "casts no shadow")
		check(m.skin != null or m.get_node_or_null(m.skeleton) is Skeleton3D, "skinned to his skeleton")
	check(tris > 6000 and tris < 10000, "within the boss budget (%d triangles)" % tris)
	check(absf(float(node.get_meta("visual_height")) - 2.15) < 0.01, "tags and framing know he is 2.15 m")
	node.set_motion(false); node.play("heavy-left")
	check(is_equal_approx(player.current_animation_position, 7.0 / 24.0), "still mode shows a blow at its impact")
	node.set_motion(false); node.play("fall")
	check(is_equal_approx(player.current_animation_position, player.get_animation("fall").length), "still mode shows him fallen")
	node.set_motion(true); node.play("idle")

	# The fight's choices.
	var party = PartyState.new()
	var rng := RandomNumberGenerator.new()
	for i in 2: party.add_member(Recruits.make(rng, [], [], 1, "Melee"))
	var state = CombatState.new(party, [headsman] as Array[EnemyType])
	var foe = state.foes[0]
	foe.node = node
	var screen = load("res://scripts/combat_screen.gd").new()
	screen._state = state
	foe.intent = CombatState.Intent.HEAVY
	for kind in ["left", "right", "back", "brace"]:
		foe.windup = kind; foe.last_windup = kind
		check(screen._rest_pose(foe, node) == "wind-up-" + kind, kind + ": he holds that wind-up (%s)" % screen._rest_pose(foe, node))
		check(screen._action_pose(foe, CombatState.Intent.HEAVY, {}) == "heavy-" + kind, kind + ": and swings out of it")
	foe.intent = CombatState.Intent.PINNED
	check(screen._rest_pose(foe, node) == "pinned", "on the spikes he hangs pinned")
	foe.intent = CombatState.Intent.RECOVER
	check(screen._rest_pose(foe, node) == "recover", "after a blow he catches his breath")
	screen.free()
	foe.node = null

	# A stone hall, torch from the party's side: the poses as the party sees them.
	var stage := Node3D.new(); root.add_child(stage)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.02, 0.02, 0.025)
	env.environment.ambient_light_color = Color(0.3, 0.27, 0.25); env.environment.ambient_light_energy = 0.5
	stage.add_child(env)
	var theme = load("res://themes/execution-halls.tres")
	var floor := MeshInstance3D.new(); floor.mesh = PlaneMesh.new(); floor.mesh.size = Vector2(6, 6)
	floor.material_override = theme.floor_material; stage.add_child(floor)
	var wall := MeshInstance3D.new(); wall.mesh = QuadMesh.new(); wall.mesh.size = Vector2(6, 2.4); wall.position = Vector3(0, 1.2, -1.2)
	wall.material_override = theme.wall_material; stage.add_child(wall)
	var light := OmniLight3D.new(); light.position = Vector3(0.6, 1.7, 2.2); light.light_color = Color(1, 0.78, 0.55)
	light.light_energy = 2.4; light.omni_range = 7; stage.add_child(light)
	node.reparent(stage); node.position = Vector3.ZERO; node.rotation = Vector3.ZERO
	var cam := Camera3D.new(); stage.add_child(cam); cam.current = true
	cam.position = Vector3(0, 1.55, 2.0); cam.look_at(Vector3(0, 1.15, 0))
	node.set_motion(false)
	for pose in [["idle", 0.0], ["wind-up-left", 0.0], ["wind-up-right", 0.0], ["wind-up-back", 0.0], ["wind-up-brace", 0.0],
			["heavy-right", 7.0 / 24.0], ["attack", 7.0 / 24.0], ["recover", 0.0], ["pinned", 0.25], ["hurt", 3.0 / 24.0]]:
		node.sample(pose[0], pose[1])
		await _shoot("pose-" + pose[0])
	node.sample("fall", 99.0)
	cam.position = Vector3(1.6, 1.4, 1.8); cam.look_at(Vector3(0, 0.3, 0))
	await _shoot("pose-fall")
	cam.position = Vector3(1.4, 1.5, 2.2); cam.look_at(Vector3(0, 1.1, 0))
	node.sample("idle", 0.0)
	await _shoot("angle-idle")
	print("EXECUTIONER_3D ", checks, " failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
