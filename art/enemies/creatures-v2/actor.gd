extends "res://art/enemies/combat-roster-3d-v1/actor.gd"
## Creatures built by tools/creatures_v2 (#356): the shared actor plus what live creatures need.
## Per-pose framing envelopes (creature_framing, combat tags), an opaque material that swaps to a
## cached fading copy only below full opacity (ambient mice fade in and out), and a soft contact shade.
@export var pose_bounds: Dictionary
@export var tag_gap := .12
@export var contact_size := Vector2.ZERO  ## zero: sized from the idle envelope
const CONTACT := preload("res://art/enemies/creatures-refined-v2/contact.gdshader")
var contact: MeshInstance3D
var _solid: Material
var _fade: StandardMaterial3D

func _ready() -> void:
	super._ready()
	# A .glb loaded at runtime loses the tracks of bones a clip never moves (imported ones keep them,
	# tools/clip_reset_check.gd); deterministic mixing puts such a bone
	# back at rest instead of leaving it where the last clip left it (idle after a fall).
	player.deterministic = true
	_solid = palette_material
	contact = MeshInstance3D.new(); contact.name = "ContactShade"
	var plane := PlaneMesh.new()
	var size := contact_size
	if size == Vector2.ZERO:
		var idle: AABB = framing_bounds()
		size = Vector2(idle.size.x, idle.size.z) * 1.15
	plane.size = size
	contact.mesh = plane; contact.position = Vector3(0, .006, 0)
	var shade := ShaderMaterial.new(); shade.shader = CONTACT
	contact.material_override = shade; contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(contact)

func framing_bounds() -> AABB:
	return pose_bounds.get(current_pose, pose_bounds.get("idle", AABB(Vector3(-.4, 0, -.4), Vector3(.8, float(get_meta("visual_height", 1.0)), .8))))

func tag_clearance() -> float:
	return tag_gap

func set_opacity(value: float) -> void:
	value = clampf(value, 0.0, 1.0)
	var material: Material = _solid
	if value < 1.0:
		if _fade == null:
			_fade = (_solid as StandardMaterial3D).duplicate()
			_fade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		_fade.albedo_color.a = value
		material = _fade
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if mesh != contact and mesh.material_override != material: mesh.material_override = material
	if contact: contact.visible = value > .9
