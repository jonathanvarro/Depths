extends Node3D
## City wall carving (2026-12-02): shallow height-field stone with its painting projected straight
## on. Origin at the wall face, +Z out of the wall. Static: no lights, colliders or per-frame work.
@export var material: Material

func _ready() -> void:
	for node: MeshInstance3D in find_children("*","MeshInstance3D",true,false):
		node.material_override=material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func set_motion(_enabled: bool) -> void:
	pass  # Exact still mode: always static.
