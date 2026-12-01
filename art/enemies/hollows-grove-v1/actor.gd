extends "res://art/enemies/combat-roster-3d-v1/actor.gd"
## Pure presentation. The caller owns combat, ambient travel and useful light.
const SOLID=preload("res://art/enemies/hollows-grove-v1/surface.gdshader")
const FADE=preload("res://art/enemies/hollows-grove-v1/surface-fade.gdshader")
const CONTACT=preload("res://art/enemies/creatures-refined-v2/contact.gdshader")
const STILL={"rise":.65,"spore_puff":.5,"wind_up":0.0,"slam":.85,"recover":.4,"brace":0.0,"sweep":.6,"guard":0.0,"thrust":.5,"bloom":.5,"stagger":.25,"drift":0.0,"flee":.5,"vanish":1.0}
@export var pose_bounds: Dictionary
@export var ambient:=false
var surfaces: Array[ShaderMaterial]=[]
var _opacity:=1.0
var _envelope:=AABB()
var _glow:=false
var _phase:=0.0
var _pending_sample: Array=[]
var _contact: MeshInstance3D

func _ready() -> void:
	for box: AABB in pose_bounds.values():
		_envelope=box if _envelope.size==Vector3.ZERO else _envelope.merge(box)
	super._ready()
	for mesh: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		mesh.material_override=null
		for index in mesh.mesh.get_surface_count():
			var original:=mesh.mesh.surface_get_material(index)
			var material:=ShaderMaterial.new();material.shader=SOLID
			var kind: int={"Organic":0,"Fungus":1,"Worn":2}.get(original.resource_name,0)
			if mesh.name in ["Sword","Poleaxe","Spear","LeafShield"]:kind=2
			material.set_shader_parameter("surface_kind",kind)
			mesh.set_surface_override_material(index,material);surfaces.append(material)
	if not ambient:
		_contact=MeshInstance3D.new();_contact.name="ContactShade"
		var plane:=PlaneMesh.new();plane.size=Vector2(1.0,.8)
		_contact.mesh=plane;_contact.position.y=.003
		var shade:=ShaderMaterial.new();shade.shader=CONTACT;shade.set_shader_parameter("strength",.22)
		_contact.material_override=shade;_contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(_contact)
	set_opacity(_opacity);_update_glow()
	if not _pending_sample.is_empty():
		sample(_pending_sample[0],_pending_sample[1]);_pending_sample.clear()

func play(pose: String) -> void:
	if is_node_ready():$Model.visible=true
	super.play(pose)
	if is_node_ready() and not animate_motion and current_pose in STILL:
		sample(current_pose,float(STILL[current_pose]))

func sample(pose: String,seconds: float) -> void:
	if not is_node_ready():
		_pending_sample=[pose,seconds];current_pose=pose;return
	super.sample(pose,seconds)
	$Model.visible=not (ambient and pose=="vanish" and seconds>=player.get_animation(pose).length)

func _finished(pose: StringName) -> void:
	if pose in [&"fall",&"vanish"]:sample(String(pose),player.get_animation(pose).length)
	elif pose==&"slam":play("recover")
	else:super._finished(pose)

func framing_bounds() -> AABB:
	if _envelope.size==Vector3.ZERO:
		for box: AABB in pose_bounds.values():_envelope=box if _envelope.size==Vector3.ZERO else _envelope.merge(box)
	return _envelope.grow(.012)
func tag_clearance() -> float:return .12 if not ambient else .04

func set_equipment(piece: String,enabled: bool) -> void:
	if piece in ["Staff","Sword","Poleaxe","Spear","LeafShield"]:
		var node:=find_child(piece,true,false)
		if node is MeshInstance3D:node.visible=enabled

func set_opacity(value: float) -> void:
	_opacity=clampf(value,0.0,1.0)
	for material in surfaces:
		material.shader=SOLID if _opacity>=1.0 else FADE
		material.set_shader_parameter("opacity",_opacity)
	if _contact:_contact.visible=_opacity>=1.0

func set_glow(enabled: bool) -> void:
	_glow=enabled;_update_glow()

func _update_glow() -> void:
	var amount:=.34+.025*sin(_phase) if _glow else 0.0
	for material in surfaces:material.set_shader_parameter("glow",amount)

func _process(delta: float) -> void:
	if animate_motion and _glow:
		_phase+=delta*.5;_update_glow()
