extends SceneTree
## Every live 3D creature and party figure: whatever clip played before, the next clip starts as it
## should (2026-12-03). Godot drops a bone's track from a clip that never moves it; unless the
## player mixes deterministically, that bone then stays where the previous clip left it (a rat's
## idle after its fall stayed on its side). For every scene with play/sample in art/enemies, each
## clip is sampled at its end, then idle at 0 is compared bone by bone with a fresh idle.
##   Godot --headless --path . --script res://tools/clip_reset_check.gd [-- --report]
## --report lists every affected clip without failing (to see what a fix changes).
const ROOT := "res://art/enemies"
const TOLERANCE := 0.001   # metres / radians
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("run")

func _scenes(dir: String, out: Array) -> void:
	for sub in DirAccess.get_directories_at(dir): _scenes(dir.path_join(sub), out)
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".tscn"): out.append(dir.path_join(file))

func _pose(skeleton: Skeleton3D) -> Array:
	var a := []
	for b in skeleton.get_bone_count(): a.append([skeleton.get_bone_pose_position(b), skeleton.get_bone_pose_rotation(b)])
	return a

func _sample(node: Node, player: AnimationPlayer, clip: String, time: float) -> void:
	player.stop()                       # judge the clips themselves, not a cross-fade in progress
	node.sample(clip, time)
	await process_frame

func run() -> void:
	var report := "--report" in OS.get_cmdline_user_args()
	var paths := []; _scenes(ROOT, paths); paths.sort()
	var models := 0
	for path in paths:
		var packed := load(path) as PackedScene
		if packed == null: continue
		var node := packed.instantiate()
		if not (node.has_method("sample") and node.has_method("play")): node.free(); continue
		root.add_child(node)
		await process_frame
		var player: AnimationPlayer = node.get("player")
		var skeletons := node.find_children("*", "Skeleton3D", true, false)
		if player == null or skeletons.is_empty() or not player.has_animation("idle"): node.queue_free(); continue
		models += 1
		var skeleton: Skeleton3D = skeletons[0]
		await _sample(node, player, "idle", 0.0)
		var clean := _pose(skeleton)
		var bad := []
		for clip in player.get_animation_list():
			if clip == "RESET": continue
			await _sample(node, player, clip, player.get_animation(clip).length)
			await _sample(node, player, "idle", 0.0)
			var now := _pose(skeleton); var worst := 0.0; var bone := ""
			for b in now.size():
				var off := maxf((now[b][0] - clean[b][0]).length(), now[b][1].angle_to(clean[b][1]))
				if off > worst: worst = off; bone = skeleton.get_bone_name(b)
			checks += 1
			if worst > TOLERANCE: bad.append("%s (%s %.3f)" % [clip, bone, worst])
		if not bad.is_empty():
			var line := "%s: idle after %s" % [path.trim_prefix(ROOT + "/"), ", ".join(bad)]
			if report: print("AFFECTED ", line)
			else: failures.append(line)
		node.queue_free()
		await process_frame
	for f in failures: print("FAIL ", f)
	print("CLIP_RESET ", models, " models, ", checks, " clip changes, failures=", failures.size())
	quit(0 if failures.is_empty() else 1)
