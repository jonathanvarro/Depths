extends SceneTree
## Actual imported skin/material/animation and native Mobile capture check for #320.
const FOLDER="res://art/enemies/hollows-grove-v1/"
var output: String
var checks:=0
var failures: Array[String]=[]
var captures: Array[String]=[]
var world: Node3D
var camera: Camera3D
var env: Environment
var key: DirectionalLight3D
var lamp: OmniLight3D
var label: Label

func _initialize() -> void:
	output=OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "res://build/hollows-model-check"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	call_deferred("run")

func check(message: String,ok: bool) -> void:
	checks+=1
	if not ok:failures.append(message);push_error(message)

func settle() -> void:
	for i in 5:await process_frame

func points(actor: Node3D) -> PackedVector3Array:
	var result:=PackedVector3Array()
	var skeleton: Skeleton3D=actor.find_children("*","Skeleton3D",true,false)[0]
	skeleton.force_update_all_bone_transforms()
	for mesh: MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
		if mesh.skin==null:continue
		for surface in mesh.mesh.get_surface_count():
			var arrays:=mesh.mesh.surface_get_arrays(surface)
			var verts: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array=arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array=arrays[Mesh.ARRAY_WEIGHTS]
			var influences:=int(weights.size()/verts.size())
			for v in verts.size():
				var p:=Vector3.ZERO
				for k in influences:
					var index:=v*influences+k
					if weights[index]<=0:continue
					var bind:=bones[index];var bone:=mesh.skin.get_bind_bone(bind)
					if bone<0:bone=skeleton.find_bone(mesh.skin.get_bind_name(bind))
					p+=(skeleton.get_bone_global_pose(bone)*mesh.skin.get_bind_pose(bind)*verts[v])*weights[index]
				result.append(skeleton.global_transform*p)
	return result

func bounds(vertices: PackedVector3Array) -> AABB:
	var box:=AABB(vertices[0],Vector3.ZERO)
	for p in vertices:box=box.expand(p)
	return box

func gap(a: PackedVector3Array,b: PackedVector3Array) -> float:
	var distance:=0.0
	for i in mini(a.size(),b.size()):distance=maxf(distance,a[i].distance_to(b[i]))
	return distance

func shot(name: String) -> void:
	if DisplayServer.get_name()=="headless":return
	await settle();await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(name+".png"));captures.append(name+".png")

func view(box: AABB,angle: String,torch: bool=false) -> void:
	var target:=box.get_center()
	var direction:=Vector3(0,.17,1) if angle=="front" else (Vector3(1,.19,0) if angle=="side" else Vector3(.7,.35,1))
	var extent:=maxf(box.size.x,maxf(box.size.y,box.size.z))
	camera.position=target+direction.normalized()*maxf(.8,extent*1.65);camera.look_at(target);camera.fov=52
	env.ambient_light_energy=.24 if torch else .72;key.light_energy=0 if torch else 1.1
	lamp.light_energy=1.8 if torch else 0;lamp.position=camera.position+Vector3(.25,.20,0)

func run() -> void:
	world=Node3D.new();root.add_child(world)
	env=Environment.new();env.background_mode=Environment.BG_COLOR;env.background_color=Color("141c1b")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.ambient_light_color=Color("c8c4b8")
	var environment:=WorldEnvironment.new();environment.environment=env;world.add_child(environment)
	key=DirectionalLight3D.new();key.rotation_degrees=Vector3(-35,-25,0);world.add_child(key)
	lamp=OmniLight3D.new();lamp.omni_range=10;lamp.light_color=Color(1,.79,.52);world.add_child(lamp)
	camera=Camera3D.new();camera.near=.02;camera.current=true;world.add_child(camera)
	var floor_node:=MeshInstance3D.new();var plane:=PlaneMesh.new();plane.size=Vector2(8,8);floor_node.mesh=plane
	var ground:=StandardMaterial3D.new();ground.albedo_color=Color("34342b");ground.roughness=1;floor_node.material_override=ground;floor_node.position.y=-.006;world.add_child(floor_node)
	var ui:=CanvasLayer.new();root.add_child(ui);label=Label.new();ui.add_child(label);label.position=Vector2(12,8);label.add_theme_font_size_override("font_size",18)
	var catalog: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FOLDER+"catalog.json"))
	for row: Dictionary in catalog.assets:
		var id: String=row.id
		var actor: Node3D=load(row.scene).instantiate()
		check(id+" pre-ready framing",actor.framing_bounds().size.y>0)
		actor.set_motion(false);actor.set_opacity(.6);actor.sample("idle",0);world.add_child(actor);await settle()
		check(id+" pre-ready fade retained",actor.surfaces.all(func(m):return m.shader==actor.FADE));actor.set_opacity(1)
		check(id+" export hash",FileAccess.get_sha256(row.model)==row.sha256)
		check(id+" no lights/collision",actor.find_children("*","Light3D",true,false).is_empty() and actor.find_children("*","CollisionObject3D",true,false).is_empty())
		var skeleton: Skeleton3D=actor.find_children("*","Skeleton3D",true,false)[0]
		check(id+" bone budget",skeleton.get_bone_count()==int(row.bones) and int(row.bones)<=40)
		var triangles:=0;var draws:=0
		for mesh: MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
			if mesh.skin==null:continue
			for surface in mesh.mesh.get_surface_count():
				var arrays:=mesh.mesh.surface_get_arrays(surface);triangles+=arrays[Mesh.ARRAY_INDEX].size()/3;draws+=1
				var material: ShaderMaterial=mesh.get_active_material(surface)
				check(id+" genuinely opaque surface",material.shader==actor.SOLID and not material.shader.code.contains("ALPHA="))
				check(id+" vertex pigment and physical UV",arrays[Mesh.ARRAY_COLOR]!=null and arrays[Mesh.ARRAY_TEX_UV]!=null)
		check(id+" exact mesh budget",triangles==int(row.triangles) and triangles<=int(row.budget_triangles) and draws==int(row.skinned_draws) and draws<=4)
		for equipment: String in row.equipment:
			check(id+" separate bound "+equipment,actor.find_child(equipment,true,false) is MeshInstance3D)
			actor.set_equipment(equipment,false);check(id+" independently hides "+equipment,not actor.find_child(equipment,true,false).visible);actor.set_equipment(equipment,true)
		for pose: String in row.clips:
			check(id+" clip "+pose,actor.player.has_animation(pose))
			var animation: Animation=actor.player.get_animation(pose);var loop:=animation.loop_mode;animation.loop_mode=Animation.LOOP_NONE
			check(id+" duration "+pose,absf(animation.length-float(row.clips[pose].frames)/24)<.002)
			var first:=PackedVector3Array();var last:=PackedVector3Array()
			for step in 9:
				actor.sample(pose,animation.length*step/8.0);await process_frame
				var vertices:=points(actor);var box:=bounds(vertices)
				check(id+" finite "+pose+str(step),box.position.is_finite() and box.size.length()<5)
				if not row.ambient:check(id+" floor "+pose+str(step),box.position.y>=-.004 and box.position.y<.025)
				var half: float=float(row.footprint_m)/2
				check(id+" tile "+pose+str(step),box.position.x>=-half and box.end.x<=half and box.position.z>=-half and box.end.z<=half and actor.transform==Transform3D.IDENTITY)
				check(id+" envelope "+pose+str(step),actor.framing_bounds().grow(.014).encloses(box))
				for join: Dictionary in row.skin_joins:
					var a:=skeleton.find_bone(join.a);var b:=skeleton.find_bone(join.b)
					var rest:=skeleton.get_bone_global_rest(b).origin
					var p:=skeleton.get_bone_global_pose(a)*skeleton.get_bone_global_rest(a).affine_inverse()*rest
					check(id+" joint "+join.b+pose+str(step),p.distance_to(skeleton.get_bone_global_pose(b).origin)<.003)
				if step==0:first=vertices
				last=vertices
			if pose in row.loops:check(id+" closed loop "+pose,gap(first,last)<.004)
			animation.loop_mode=loop
			actor.sample(pose,animation.length if pose in ["fall","vanish"] else animation.length*.5)
			root.size=Vector2i(960,640);view(actor.framing_bounds(),"three-quarter");label.text=id+" · "+pose
			await shot(id+"-"+pose)
		actor.sample("idle",0)
		for angle: String in ["front","side","three-quarter"]:
			root.size=Vector2i(1280,720);view(bounds(points(actor)),angle);label.text=id+" · "+angle+" · "+str(triangles)+" triangles"
			await shot(id+"-"+angle)
		for size in [Vector2i(1278,590),Vector2i(844,390)]:
			for pose: String in (["idle","flee"] if row.ambient else ["idle","attack","fall"]):
				actor.sample(pose,actor.player.get_animation(pose).length*(1 if pose=="fall" else .5))
				root.size=size;view(actor.framing_bounds(),"front",true)
				var framed:=true
				for p in points(actor):
					if camera.is_position_behind(p) or not Rect2(Vector2(5,32),Vector2(size)-Vector2(10,38)).has_point(camera.unproject_position(p)):framed=false
				check(id+" whole phone silhouette "+pose+str(size),framed);label.text=id+" · "+pose+" · torch · "+str(size.x)+"×"+str(size.y);await shot(id+"-phone-"+pose+"-"+str(size.x))
		actor.set_motion(false);actor.play("idle");actor.set_glow(true)
		var still:=points(actor);var phase: float=actor._phase;var time: float=actor.player.current_animation_position
		await create_timer(.08).timeout
		check(id+" exact still geometry and glow",gap(still,points(actor))<.00001 and phase==actor._phase and time==actor.player.current_animation_position)
		actor.set_glow(false);check(id+" glow exactly off",actor.surfaces.all(func(m):return is_zero_approx(m.get_shader_parameter("glow"))))
		actor.set_opacity(.3);check(id+" cached fade",actor.surfaces.all(func(m):return m.shader==actor.FADE and is_equal_approx(m.get_shader_parameter("opacity"),.3)))
		actor.set_opacity(1);check(id+" restores solid",actor.surfaces.all(func(m):return m.shader==actor.SOLID))
		var envelope: AABB=actor.framing_bounds()
		actor.set_motion(true);actor.play("idle");actor.player.advance(.1);actor.play("flee" if row.ambient else "attack");actor.player.advance(.10);await process_frame
		check(id+" blend envelope stable",actor.framing_bounds()==envelope and envelope.grow(.014).encloses(bounds(points(actor))))
		actor.set_motion(false)
		if row.ambient:
			actor.sample("vanish",1);check("fairy vanish hides",not actor.get_node("Model").visible);actor.play("idle");check("fairy returns",actor.get_node("Model").visible)
		else:
			actor.sample("fall",1);actor._finished(&"fall");check(id+" held fall",actor.current_pose=="fall")
		actor.queue_free();await settle()
	var props: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art/dressing/hollows-remains-v1/catalog.json"))
	for row: Dictionary in props.assets:
		var prop: Node3D=load(row.scene).instantiate();world.add_child(prop);await settle()
		check(row.id+" static one draw",prop.find_children("*","Skeleton3D",true,false).is_empty() and prop.find_children("*","MeshInstance3D",true,false).size()==1)
		var mesh: MeshInstance3D=prop.find_children("*","MeshInstance3D",true,false)[0]
		check(row.id+" exact mesh and opaque",mesh.mesh.get_faces().size()/3==int(row.triangles) and mesh.material_override.shader.code.find("ALPHA=")==-1)
		root.size=Vector2i(960,640);view(mesh.get_aabb(),"three-quarter");label.text=row.id+" · anonymous dressing";await shot(row.id);prop.queue_free();await settle()
	var card:=ColorRect.new();card.color=Color("141c1b");ui.add_child(card);card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var list:=VBoxContainer.new();list.position=Vector2(18,35);card.add_child(list)
	for row: Dictionary in catalog.assets:
		var line:=HBoxContainer.new();line.add_theme_constant_override("separation",18);list.add_child(line)
		var title:=Label.new();title.text=row.id;title.custom_minimum_size=Vector2(230,48);line.add_child(title)
		for size in [16,24,32,64]:
			var icon:=TextureRect.new();icon.texture=load(row.map_symbol if size<=32 else row.bestiary_thumbnail);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.custom_minimum_size=Vector2(size,48);line.add_child(icon)
			check(row.id+" native contour "+str(size),icon.texture!=null)
	root.size=Vector2i(844,390);await shot("map-bestiary-symbols")
	FileAccess.open(output.path_join("validation.json"),FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"captures":captures,"renderer":RenderingServer.get_current_rendering_method(),"physical_iPhone":false,"live_bindings_changed":false},"  "))
	world.queue_free();ui.queue_free();await settle();print("HOLLOWS_CHECKS=",checks," failures=",failures.size());quit(0 if failures.is_empty() else 1)
