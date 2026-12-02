extends SceneTree
## Writes a PRIVATE review save that starts in the Buried City (#343/#345 owner review), so the
## doorways, blockages, fountains, roofs and boundary stones can be walked without the long trip.
## Never touches the owner's save: run with APPDATA pointed at a private folder and pass the
## output file:  godot --headless --path . --script res://tools/city_props_3d/make_city_save.gd -- OUT.dat
const Recruits := preload("res://scripts/recruits.gd")
const Gates := preload("res://scripts/gates.gd")
const Progression := preload("res://scripts/progression.gd")
const SaveGame := preload("res://scripts/save_game.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var rng := RandomNumberGenerator.new(); rng.seed = 343
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.floor_seed = 343
	root.add_child(main)
	await create_timer(0.5).timeout
	var ps = main._party_state
	while ps.members.size() < 3:
		ps.add_member(Recruits.make(rng, [], [], 1, "Fixer"))
	ps.set_out_formation()
	# A party able to look round depth 7 without being cut down at once.
	for hero in ps.members:
		hero.xp = Progression.THRESHOLDS[mini(8, Progression.MAX_LEVEL)]
		Progression.auto_advance(hero)
		hero.health = hero.max_health
	for item in ["torch", "ration", "oil_flask", "dressing"]:
		var path := "res://data/items/%s.tres" % item
		if ResourceLoader.exists(path):
			ps.supplies.add_what_fits(load(path), 6)
	main._go_to_area("reservoir", main.Arrival.FROM_ABOVE)
	var gate: Vector2i = main._map.marks["formation_gates"].keys()[0]
	main._camp_state.gates_open["bridge"] = true
	main._party.place(main._map, gate + Gates.approach(main._map, gate))
	main._on_party_interacted(gate)
	main._answer_prompt(true)
	await process_frame
	await create_timer(0.3).timeout
	if main._area != "city":
		push_error("Did not reach the Buried City: " + main._area); quit(1); return
	SaveGame.set_save_path(out)
	main._save_now()
	var dressing: Array = main._level.get_node("Dressing").get_children().map(func(p): return String(p.get_meta("dressing_id", "")))
	print("CITY_SAVE ", out, " area=", main._area, " depth=", main._depth, " levels=", ps.members.map(func(h): return h.level),
		" fountain=", dressing.count("city-dry-fountain"), " stones=", dressing.count("city-boundary-stone"),
		" steps=", dressing.count("city-doorstep"), " roofs=", dressing.count("city-collapsed-roof"))
	quit(0)
