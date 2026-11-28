extends SceneTree
## The Fungal Hollows all in 3D (2026-11-28): the last flat pieces (moss
## curtains, puddles, gravel, rubble) and the flat drip effect replaced by
## the Damp Caves kit's solid pieces and drips. Args: tag, screenshot dir.

var fails := 0


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 3040
	root.add_child(main)
	await create_timer(0.5).timeout
	var flat := 0
	var pieces := 0
	var drips := 0
	var lit := 0
	for s in 4:
		main._site_seed = 8800 + s * 41
		main._floors.clear()
		main._go_to_area("hollows", main.Arrival.FROM_ABOVE)
		var dressing: Node = main._level.get_node("Dressing")
		for piece in dressing.get_children():
			pieces += 1
			if not piece.find_children("*", "AnimatedSprite3D", true, false).is_empty() or not piece.find_children("*", "Sprite3D", true, false).is_empty():
				flat += 1
			if piece.get_meta("dressing_id", "") == "drip":
				drips += 1
			if String(piece.scene_file_path).ends_with("moss-curtain-lit.tscn"):
				lit += 1
	check("the Fungal Hollows are dressed all in 3D", pieces > 60 and flat == 0, "%d of %d flat" % [flat, pieces])
	check("...with solid drips falling to the floor", drips > 0 and main._level.get_node("Dressing").get_children().filter(func(p): return p.get_meta("dressing_id", "") == "drip").all(func(d): return is_equal_approx(d.fall_distance, main.WALL_HEIGHT - 0.04)), drips)
	check("...and some moss curtains faintly glowing", lit > 0, lit)
	main._go_to_area("grove", main.Arrival.FROM_ABOVE)
	var grove: Node = main._level.get_node_or_null("Dressing")
	check("the Grove too", grove != null and grove.get_children().all(func(p): return p.find_children("*", "Sprite3D", true, false).is_empty() and p.find_children("*", "AnimatedSprite3D", true, false).is_empty()))
	if args.size() > 1:
		main._go_to_area("hollows", main.Arrival.FROM_ABOVE)
		var shots := 0
		for piece in main._level.get_node("Dressing").get_children():
			if shots >= 3:
				break
			if not String(piece.get_meta("dressing_id", "")) in ["moss-curtain-lit", "moss-curtain", "drip", "flowstone"]:
				continue
			var c: Vector2i = piece.get_meta("cell")
			for f in 4:
				var d: Vector2i = main._party.DIRECTIONS[f]
				if main._map.is_passable(c - d * 2) and main._map.is_passable(c - d):
					main._party.place(main._map, c - d * 2)
					main._party.facing = f
					main._party.rotation.y = -f * PI / 2.0
					for i in 6:
						await process_frame
					var image := root.get_texture().get_image()
					if image:
						image.save_png("%s/hollows_%d.png" % [args[1], shots])
					shots += 1
					break
	print("fails=", fails)
	quit()
