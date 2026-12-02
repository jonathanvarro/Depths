extends "res://art/props/story-props-3d-v1/presentation.gd"
## #343 goblin stash: the closed and searched models share one floor origin and envelope; the
## game's resolved state only picks which one shows (same `state` API as cave-events-v1/container.gd).
@export_enum("closed","empty") var state := "closed":
	set(value):
		state=value
		if is_node_ready():_apply()

func _ready() -> void:
	super()
	_apply()

func _apply() -> void:
	$Closed.visible = state != "empty"
	$Empty.visible = state == "empty"
