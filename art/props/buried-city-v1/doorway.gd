extends "res://art/props/buried-city-v1/presentation.gd"
## The City's stone doorway with its door leaf on one measured hinge line (catalog.json
## "aperture"). LevelBuilder places the closed scene for a shut door and the open one after.
@export_enum("closed","open") var state := "closed":
	set(value):
		state = value
		if is_node_ready():
			_apply()
## How far the opened leaf swings back into the passage (toward -Z).
const OPEN_DEGREES := 92.0

func _ready() -> void:
	super()
	_apply()

func _apply() -> void:
	$Hinge.rotation_degrees.y = OPEN_DEGREES if state == "open" else 0.0
