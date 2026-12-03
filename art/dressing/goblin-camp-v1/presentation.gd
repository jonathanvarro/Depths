extends Node3D
## Goblin-camp prop (owner playtest, 2026-12-02): shared worked-prop micro-texture over vertex
## colour, KayKit bones under "Bones" in the shared bone material, the daub in its own
## alpha-scissor material. Static: no lights, colliders or per-frame work.
const MATERIALS := preload("res://art/materials/worked-props-v2/materials.gd")
const DAUB := preload("res://art/dressing/goblin-camp-v1/daub.tres")
const BONE := preload("res://art/dressing/bone-decor-v1/material-halloween.tres")
## Bones hung up in the smoke go dark; litter bones match the scattered bones on the floor.
@export var smoked := false
const SMOKED := preload("res://art/dressing/goblin-camp-v1/bone-smoked.tres")

func _ready() -> void:
	var shared := MATERIALS.make()
	shared["Daub"]=DAUB
	var bones := get_node_or_null("Bones")
	for node: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if bones and bones.is_ancestor_of(node):
			node.material_override=SMOKED if smoked else BONE
			continue
		for surface in node.mesh.get_surface_count():
			var source := node.mesh.surface_get_material(surface)
			if source and shared.has(source.resource_name):
				node.set_surface_override_material(surface,shared[source.resource_name])

func set_motion(_enabled: bool) -> void:
	pass  # Exact still mode: always static.

