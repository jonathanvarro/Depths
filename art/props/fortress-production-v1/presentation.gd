extends Node3D
## Immediate restored visual states. No gate/travel/loot or light authority.
const Materials := preload("res://art/materials/worked-props-v2/materials.gd")
@export var states := PackedStringArray(["static"])
@export var state := "static":
	set(value):
		var resolved := resolve(value)
		if resolved == "": return
		state = resolved
		if is_node_ready(): show_state()

func resolve(value: String) -> String:
	if value in states: return value
	if value in ["closed","fresh","ready"]: return states[0]
	if states.size()>1 and value in ["open","empty","used","broken"]: return states[-1]
	return ""

func _ready() -> void:
	var materials := Materials.make()
	var ember := StandardMaterial3D.new()
	ember.vertex_color_use_as_albedo = true
	ember.emission_enabled = true
	ember.emission = Color("ad5925")
	ember.emission_energy_multiplier = .45
	ember.roughness = 1
	materials["Ember"] = ember
	Materials.apply(self,materials)
	show_state()
	set_process(false)

func show_state() -> void:
	for child in get_children():
		if child is Node3D and child.has_meta("appearance_state"):
			child.visible = child.get_meta("appearance_state") == state

func set_state(value: String,_animate := false) -> bool:
	if resolve(value)=="": return false
	state = value
	return true

func set_motion(_enabled: bool) -> void:
	set_process(false) # Exact still, including flame geometry; no new light nodes.

func set_searched(value: bool) -> void:
	state = states[-1] if value else states[0]
