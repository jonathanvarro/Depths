extends "res://art/props/fortress-production-v1/presentation.gd"
## Same immediate, opaque/static appearance contract. Live puzzle flags own it.
@export_enum("cell","desk","static") var kind := "static"
@export var bolt_side := 1.0 # The existing puzzle adapter's interface.

func set_open(opened: bool,_animate:=true) -> void:
	if kind=="cell":set_state("open" if opened else "closed")
	elif kind=="desk":set_state("empty" if opened else "keys")
