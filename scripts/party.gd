extends Node3D
## The party's first-person viewpoint. Moves one grid cell at a time.
##
## Controls (keyboard or the on-screen buttons, which press the same actions):
##   move_forward  W / Up       move_back   S / Down
##   turn_left     A / Left     turn_right  D / Right
## Holding an action repeats it once each move finishes.

const DungeonMap := preload("res://scripts/dungeon_map.gd")

signal moved(cell: Vector2i, facing: int)
## Fires when a step into a new cell finishes (not on turns or wall bumps).
signal entered_cell(cell: Vector2i)
## The party opened a closed passage instead of stepping (it stays put).
signal opened_door(cell: Vector2i)
## The party walked into a blocked passage.
signal blocked_by(cell: Vector2i)
## A step into a new cell has started (for footsteps).
signal stepped(cell: Vector2i)
## The party walked into a wall or blocked passage.
signal bumped(cell: Vector2i)
## Panic took over a move: the party bolted in a random direction (#12).
signal panicked
## A step was refused by `step_check` (e.g. too dark to leave, #58).
signal refused(reason: String)
## The party walked into something solid it can use: a body, a chest (#69).
signal interacted(cell: Vector2i)

## Facing index: 0 north, 1 east, 2 south, 3 west.
const DIRECTIONS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const MOVE_TIME := 0.22
const TURN_TIME := 0.16
const BOLT_TURN_TIME := 0.2  # per quarter turn when panic bolts
const BUMP_DISTANCE := 0.15
## Pushing through a web or opening a door: slower than a step (#56).
const TEAR_TIME := 0.9
const TEAR_PUSH := 0.35
const EYE_HEIGHT := 1.2

var map  # dungeon_map.gd
var cell_size: float
var cell := Vector2i.ZERO
var facing := 0

## While true the party ignores movement input (e.g. a prompt is open).
var locked := false
## Held still by a tutorial card (#69), separately from `locked`.
var paused := false
## Chance that a step bolts in a random open direction instead (set while
## someone is panicking).
var panic_chance := 0.0
## After a bolt, nerves settle for a few steps before another can happen
## (owner, 2026-11-24: rare, but never twice in a row). Counted in steps
## taken, the bolt's own run included.
const PANIC_COOLDOWN := 8
var panic_rest := 0
## How long a step and a turn take; the opening slows them down (#56).
var move_time := MOVE_TIME
var turn_time := TURN_TIME
var camera: Camera3D
## Optional: called with the target cell before each step; returning a
## non-empty reason refuses the step (the party bumps instead).
var step_check := Callable()

var _busy := false
var _lantern: OmniLight3D


## Creates the camera and lantern. Call once, then place() on each floor.
func setup(size: float) -> void:
	cell_size = size
	camera = Camera3D.new()
	camera.position.y = EYE_HEIGHT
	camera.fov = 70.0
	add_child(camera)

	# The party's lantern: the only light in the dungeon.
	var lantern := OmniLight3D.new()
	_lantern = lantern
	lantern.position = Vector3(0.3, EYE_HEIGHT - 0.2, 0.0)
	lantern.light_color = Color("e8a84a")
	lantern.light_energy = 1.6
	lantern.omni_range = cell_size * 3.5
	lantern.omni_attenuation = 1.2
	add_child(lantern)


## Lantern brightness and reach from its oil level, 0 (out) to 1 (full).
## Out isn't pitch black: a faint glow keeps the way back findable.
## Whether there's real light to see by: the map shows one tile further.
var lit := true
## Standing in someone else's light: a lit wall lantern (2026-11-23).
var borrowed_light := false

## What the party learns of the floor at `at`: in the light, the cells
## around it; in the dark only the cell itself, felt underfoot (owner,
## 2026-11-22: the map can't do the seeing for you).
func _reveal(at: Vector2i) -> void:
	if lit:
		map.reveal_around(at, true)
	else:
		map.explored[at] = true


func set_light(fraction: float) -> void:
	lit = fraction > 0.0 or borrowed_light
	if fraction <= 0.0:
		# No light: a faint glow that reaches only the next square (owner,
		# 2026-11-22).
		_lantern.light_energy = 1.6
		_lantern.omni_range = cell_size * 2.5
		_lantern.omni_attenuation = 2.5  # falls away fast past the next square
		_lantern.light_color = Color("8a7660")
		return
	_lantern.omni_attenuation = 1.2
	_lantern.light_color = Color("e8a84a")
	_lantern.light_energy = lerpf(0.8, 1.9, fraction)
	_lantern.omni_range = cell_size * lerpf(2.4, 4.2, fraction)


## Puts the party on a floor at `at`, facing an open direction.
func place(dungeon_map, at: Vector2i) -> void:
	map = dungeon_map
	cell = at
	for f in DIRECTIONS.size():
		if map.can_step(cell,cell + DIRECTIONS[f]):
			facing = f
			break
	position = _cell_to_world(cell)
	rotation.y = _facing_to_yaw(facing)
	_reveal(cell)
	moved.emit(cell, facing)


func _process(_delta: float) -> void:
	if _busy or locked or paused:
		return
	var stepping := Input.is_action_pressed("move_forward") or Input.is_action_pressed("move_back") 			or Input.is_action_pressed("step_left") or Input.is_action_pressed("step_right")
	if stepping and bolts_now():
		_bolt()
	elif Input.is_action_pressed("move_forward"):
		_try_step(DIRECTIONS[facing])
	elif Input.is_action_pressed("move_back"):
		_try_step(-DIRECTIONS[facing])
	elif Input.is_action_pressed("step_left"):
		_try_step(DIRECTIONS[(facing + 3) % 4])  # sidestep, still facing ahead
	elif Input.is_action_pressed("step_right"):
		_try_step(DIRECTIONS[(facing + 1) % 4])
	elif Input.is_action_pressed("turn_left"):
		_turn(-1)
	elif Input.is_action_pressed("turn_right"):
		_turn(1)


## Whether panic takes this step: its chance, once the cooldown is over.
func bolts_now() -> bool:
	return panic_chance > 0.0 and panic_rest <= 0 and randf() < panic_chance


func _try_step(direction: Vector2i) -> void:
	_busy = true
	var target := cell + direction
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var reason: String = step_check.call(target) if step_check.is_valid() else ""
	if reason == "" and not map.is_wall(target) and not map.linked(cell,target): reason = "There is no path across that edge."
	if reason != "":
		refused.emit(reason)
		var nudge := position + Vector3(direction.x, 0, direction.y) * BUMP_DISTANCE
		tween.tween_property(self, "position", nudge, move_time * 0.4)
		tween.tween_property(self, "position", position, move_time * 0.4)
	elif map.solid.has(target):
		interacted.emit(target)
		var reach := position + Vector3(direction.x, 0, direction.y) * BUMP_DISTANCE
		tween.tween_property(self, "position", reach, move_time * 0.4)
		tween.tween_property(self, "position", position, move_time * 0.4)
	elif map.door_at(target) == DungeonMap.Door.CLOSED:
		map.open_door(target)
		_reveal(target)
		opened_door.emit(target)
		# Lean into it and push through, then settle back.
		var push := position + Vector3(direction.x, 0, direction.y) * TEAR_PUSH
		tween.tween_property(self, "position", push, TEAR_TIME * 0.55)
		tween.tween_property(self, "position", position, TEAR_TIME * 0.45)
	elif not map.can_step(cell,target):
		if map.door_at(target) == DungeonMap.Door.BLOCKED:
			blocked_by.emit(target)
		bumped.emit(target)
		# Bump against the wall so the player knows the input registered.
		var bump := position + Vector3(direction.x, 0, direction.y) * BUMP_DISTANCE
		tween.tween_property(self, "position", bump, move_time * 0.4)
		tween.tween_property(self, "position", position, move_time * 0.4)
	else:
		var from := cell
		cell = target
		panic_rest = maxi(0, panic_rest - 1)
		stepped.emit(cell)
		tween.tween_method(func(progress: float): position = map.step_position(from,target,progress,cell_size), 0.0, 1.0, move_time)
		_reveal(cell)
		moved.emit(cell, facing)
		tween.finished.connect(func(): entered_cell.emit(cell))
	tween.finished.connect(func(): _busy = false)


## Startled into a fight with a wall ahead (#111): turn to face an open
## way - toward `toward` if given (the fight's room), else the nearest
## turn, with straight back last - so enemies never stand inside the rock.
func face_open(toward := Vector2i(-1, -1)) -> void:
	if map == null or map.can_step(cell,cell + DIRECTIONS[facing]):
		return
	var options: Array[int] = []
	for turn in [1, -1, 2]:  # right, left, then about-face
		var f: int = (facing + turn + 4) % 4
		if map.can_step(cell,cell + DIRECTIONS[f]):
			options.append(f)
	if options.is_empty():
		return
	var best: int = options[0]
	if toward != Vector2i(-1, -1):
		var closest := INF
		for f in options:
			var d := Vector2(cell + DIRECTIONS[f]).distance_squared_to(Vector2(toward))
			if d < closest:
				closest = d
				best = f
	facing = best
	rotation.y = _facing_to_yaw(facing)
	moved.emit(cell, facing)


## Panic: spin to face a random open direction and run that way.
func _bolt() -> void:
	var open: Array[int] = []
	for f in DIRECTIONS.size():
		if map.can_step(cell,cell + DIRECTIONS[f]):
			open.append(f)
	if open.is_empty():
		_try_step(DIRECTIONS[facing])
		return
	panic_rest = PANIC_COOLDOWN
	var to: int = open.pick_random()
	var turn := wrapi(to - facing + 2, 0, 4) - 2  # -2 (about face) to 1
	facing = to
	panicked.emit()
	moved.emit(cell, facing)
	if turn == 0:
		_try_step(DIRECTIONS[facing])
		return
	# A fast, lurching spin rather than a cut (owner, 2026-11-23): you see
	# yourself wheel round before you run.
	_busy = true
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation:y", rotation.y - turn * PI / 2.0, BOLT_TURN_TIME * absi(turn))
	tween.finished.connect(func():
		_busy = false
		_try_step(DIRECTIONS[facing]))


## step: -1 turns left (counter-clockwise), 1 turns right (clockwise).
func _turn(step: int) -> void:
	_busy = true
	facing = wrapi(facing + step, 0, 4)
	# Rotate relative to the current yaw so the turn never spins the long way round.
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "rotation:y", rotation.y - step * PI / 2.0, turn_time)
	tween.finished.connect(func(): _busy = false)
	moved.emit(cell, facing)


func _cell_to_world(c: Vector2i) -> Vector3:
	return map.world_at(c,cell_size)


func _facing_to_yaw(f: int) -> float:
	return -f * PI / 2.0
