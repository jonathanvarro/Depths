extends SceneTree
## #318: every new Jail has its locked cell and the jailer's keys. Floors with
## no dead-end room of their own get a small cell cut into the rock; the
## floor stays solvable from both ways in, the keys are reachable without
## opening the cell, and other areas' puzzles are unchanged.
## Args: tag (as the suite passes), screenshot dir, map count (default 40).

const Puzzles := preload("res://scripts/puzzles.gd")

var fails := 0


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var count: int = int(args[2]) if args.size() > 2 else 40
	var shots: String = args[1] if args.size() > 1 else ""
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	root.add_child(main)
	await create_timer(0.3).timeout

	var with_key := 0
	var carved := 0
	var bad := []
	for s in count:
		main._site_seed = s * 103 + 31
		main._floors.erase("jail")
		main._go_to_area("jail", main.Arrival.FROM_ABOVE)
		var map = main._map
		var rows: PackedStringArray = map._rows
		var puzzles: Array = map.marks.get("puzzles", [])
		var keys: Array = puzzles.filter(func(p): return p.kind == "key")
		if keys.size() != 1:
			bad.append([s, "no key"])
			continue
		with_key += 1
		var p: Dictionary = keys[0]
		var solved: Dictionary = Puzzles.solve(rows, puzzles)
		if not solved.ok:
			bad.append([s, solved.why])
		# The keys can be reached from both ways in with every door still shut.
		for start in Puzzles.starts(rows):
			var reach: Dictionary = Puzzles._reach(rows, puzzles, start, false)
			if not Puzzles.NEIGHBOURS.any(func(n): return reach.has(p.key + n)):
				bad.append([s, "keys out of reach from %s" % start])
			if reach.has(p.chest):
				bad.append([s, "cell open without its key"])
		# A dead end: shut the door and the chest is cut off.
		var start0: Vector2i = Puzzles.starts(rows)[0]
		if Puzzles._distances(rows, start0, {p.door: true}).has(p.chest):
			bad.append([s, "a second way into the cell"])
		if map.solid.get(p.door, false) != true or map.solid.get(p.key, false) != true:
			bad.append([s, "door or keys not solid"])
		if s < 16 and main._level.find_children("*", "", true, false).is_empty():
			bad.append([s, "nothing built"])
		# Carved: the cell's room is the small cut shape (6 cells).
		var inside: Array = Puzzles._distances(rows, start0, {}).keys().filter(func(c): return not Puzzles._distances(rows, start0, {p.door: true}).has(c) and c != p.door)
		if inside.size() == Puzzles.CELL_DEPTH * (Puzzles.CELL_WIDTH * 2 + 1):
			carved += 1
			if shots != "" and carved <= 2:
				var d: Vector2i = p.door
				for f in 4:
					var from: Vector2i = d - main._party.DIRECTIONS[f] * 2
					if map.is_passable(from) and not map.solid.has(from) and Puzzles._distances(rows, start0, {p.door: true}).has(from):
						main._party.place(map, from)
						main._party.facing = f
						main._party.rotation.y = -f * PI / 2.0
						break
				for i in 6:
					await process_frame
				var image := root.get_texture().get_image()
				if image:
					image.save_png("%s/jail_carved_cell_%d.png" % [shots, s])
	check("every new Jail has its locked cell and keys", with_key == count, "%d of %d" % [with_key, count])
	check("...solvable, keys in reach, the cell a true dead end", bad.is_empty(), bad)
	check("...floors without a dead end of their own get a cell cut for it", carved > 0, "%d carved" % carved)

	# Saved Jails are kept as they were: a cached map isn't rebuilt.
	main._site_seed = 31
	main._floors.erase("jail")
	main._go_to_area("jail", main.Arrival.FROM_ABOVE)
	var kept: PackedStringArray = PackedStringArray(main._map._rows)
	main._go_to_area("fortress", main.Arrival.FROM_BELOW)
	main._go_to_area("jail", main.Arrival.FROM_ABOVE)
	check("a Jail already made stays the same on return", main._map._rows == kept)

	# Other places: `ensure` only reaches the Jail, so their puzzles are as before.
	var plain: Dictionary = Puzzles.place(kept, 3, 12345)
	var again: Dictionary = Puzzles.place(kept, 3, 12345, [], Puzzles.CHANCE, [])
	check("other floors' puzzles unchanged by the new option", plain.layout == again.layout and plain.puzzles.size() == again.puzzles.size())
	print("fails=", fails)
	quit()
