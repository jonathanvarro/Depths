extends Node3D
## #334 static opaque prop: shared micro-texture materials over painted vertex colour, no per-frame work.
const MATERIALS := preload("res://art/materials/worked-props-v2/materials.gd")
const DIR := "res://art/dressing/regional-variety-v1/"

func _ready() -> void:
	var shared := MATERIALS.make()
	for kind in ["Fungus","Clay","Wicker"]:
		shared[kind]=load(DIR+kind.to_lower()+".tres")
	for node: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		for surface in node.mesh.get_surface_count():
			var source := node.mesh.surface_get_material(surface)
			if source and shared.has(source.resource_name):
				node.set_surface_override_material(surface,shared[source.resource_name])
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func set_motion(_enabled: bool) -> void:
	pass  # Exact still mode: the prop is always static.
