extends SceneTree
## Renders the Hollows/Grove 3D models (#320) into large still poses for
## their sprite fallbacks (the old dark fight stage, or with 3D enemies
## turned off). tools/art/build_hollows_fallbacks.py turns them into the
## 128-px-scale sprite families in art/enemies/hollows-grove-v1/sprites.
## Run on the hidden desktop (tools/testing/background_godot.py):
##   -- --script res://tools/art/render_hollows_fallbacks.gd -- <out dir>

const PX_PER_M := 70.0  # the sprite families' scale: pixel_size 1/70
const SUPER := 4  # rendered this many times larger, then reduced
const FOOT_MARGIN := 8  # transparent rows below the feet
const TURN := 0.4  # a three-quarter view, like the painted families

## Each creature's poses: sprite name -> [model clip, share of the clip].
const POSES := {
	"shelfbound": {"idle": ["idle", 0.0], "attack": ["attack", 0.5], "hurt": ["hurt", 0.35], "fall": ["fall", 1.0], "defeated": ["fall", 1.0]},
	"fallen-explorer": {"idle": ["idle", 0.0], "attack": ["attack", 0.5], "hurt": ["spore_puff", 0.45], "defeated": ["fall", 1.0]},
	"root-brute": {"idle": ["idle", 0.0], "attack": ["slam", 0.45], "hurt": ["hurt", 0.35], "wind-up": ["wind_up", 0.0], "recover": ["recover", 0.4], "defeated": ["fall", 1.0]},
	"hollow-sentinel": {"idle": ["idle", 0.0], "attack": ["sweep", 0.55], "hurt": ["hurt", 0.35], "brace": ["brace", 0.0], "defeated": ["fall", 1.0]},
	"flower-knight": {"idle": ["idle", 0.0], "attack": ["thrust", 0.5], "hurt": ["stagger", 0.3], "guard": ["guard", 0.0], "defeated": ["fall", 1.0]},
}


func _initialize() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var layout := {}
	for id: String in POSES:
		var model: Node3D = load("res://art/enemies/hollows-grove-v1/%s.tscn" % id).instantiate()
		var bounds: AABB = AABB()
		# The canvas fits every pose this creature shows.
		var holder := Node3D.new()
		root.add_child(holder)
		holder.add_child(model)
		await process_frame
		model.set_motion(false)
		bounds = model.framing_bounds()
		var reach: float = maxf(absf(bounds.position.x), absf(bounds.end.x))
		reach = maxf(reach, maxf(absf(bounds.position.z), absf(bounds.end.z)))
		var width: int = maxi(128, int(ceil(reach * 2.0 * PX_PER_M / 2.0)) * 2 + 8)
		var height: int = maxi(128, int(ceil((bounds.end.y * PX_PER_M + FOOT_MARGIN + 6) / 2.0)) * 2)
		var feet_row: int = height - FOOT_MARGIN
		layout[id] = {"width": width, "height": height, "feet_row": feet_row}
		var viewport := SubViewport.new()
		viewport.size = Vector2i(width * SUPER, height * SUPER)
		viewport.transparent_bg = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		viewport.msaa_3d = Viewport.MSAA_4X
		root.add_child(viewport)
		holder.reparent(viewport)
		holder.rotation.y = TURN
		var world := WorldEnvironment.new()
		var env := Environment.new()
		env.background_mode = Environment.BG_CLEAR_COLOR
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.55, 0.52, 0.48)
		env.ambient_light_energy = 0.9
		world.environment = env
		viewport.add_child(world)
		var key := DirectionalLight3D.new()
		key.light_color = Color(1.0, 0.86, 0.66)  # torchlight
		key.light_energy = 1.5
		key.rotation = Vector3(deg_to_rad(-35), deg_to_rad(-30), 0)
		viewport.add_child(key)
		var camera := Camera3D.new()
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.keep_aspect = Camera3D.KEEP_HEIGHT
		camera.size = height / PX_PER_M
		camera.position = Vector3(0, (feet_row - height / 2.0) / PX_PER_M, 6.0)
		viewport.add_child(camera)
		camera.current = true
		for pose: String in POSES[id]:
			var clip: String = POSES[id][pose][0]
			var share: float = POSES[id][pose][1]
			var length: float = model.player.get_animation(clip).length
			model.sample(clip, minf(length * share, length - 0.001))
			for i in 4:
				await process_frame
			var image := viewport.get_texture().get_image()
			image.save_png("%s/%s-%s.png" % [out, id, pose])
		viewport.queue_free()
		await process_frame
	var file := FileAccess.open(out + "/layout.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(layout, " "))
	file.close()
	print("rendered ", layout.keys())
	quit()
