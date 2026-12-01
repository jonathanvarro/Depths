extends Node3D
const Shared := preload("res://art/materials/worked-props-v2/materials.gd")
func _ready() -> void:
	var materials:=Shared.make()
	for key in ["Fungus","Ceramic","Wicker"]:materials[key]=load("res://art/dressing/regional-production-v1/"+key.to_lower()+".tres")
	for node: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		for surface in node.mesh.get_surface_count():
			var original:=node.mesh.surface_get_material(surface)
			if original and materials.has(original.resource_name):node.set_surface_override_material(surface,materials[original.resource_name])
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func set_motion(_enabled: bool) -> void:
	pass
