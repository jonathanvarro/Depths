extends Node3D
## Galleries waterworks prop (2026-12-02): shared worked-prop micro-texture over vertex colour.
## The drip (if any) is the existing ambient effect and stops in still mode. No lights/colliders.
const MATERIALS := preload("res://art/materials/worked-props-v2/materials.gd")
const Settings := preload("res://scripts/settings.gd")

func _ready() -> void:
	var shared := MATERIALS.make()
	for node: MeshInstance3D in get_node("Model").find_children("*","MeshInstance3D",true,false):
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for surface in node.mesh.get_surface_count():
			var source := node.mesh.surface_get_material(surface)
			if source and shared.has(source.resource_name):
				node.set_surface_override_material(surface,shared[source.resource_name])
	set_motion(Settings.get_value("flashes"))

func set_motion(enabled: bool) -> void:
	var drip := get_node_or_null("Drip") as AnimatedSprite3D
	if drip:
		if enabled: drip.play(&"loop")
		else: drip.pause()
