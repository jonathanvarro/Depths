extends Node3D
## Anonymous static dressing, never a searchable body or companion.
const SOLID=preload("res://art/enemies/hollows-grove-v1/surface.gdshader")
func _ready() -> void:
	for mesh: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material:=ShaderMaterial.new();material.shader=SOLID
		mesh.material_override=material

func set_motion(_enabled: bool) -> void:pass
