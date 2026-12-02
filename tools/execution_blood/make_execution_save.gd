extends SceneTree
## Writes a PRIVATE review save that starts at the Execution Halls' stair up (#339/#350 owner
## review), so the blood-stained approach and arena can be walked without the trip down.
## Never touches the owner's save: run with APPDATA pointed at a private folder and pass the
## output file:  godot --headless --path . --script res://tools/execution_blood/make_execution_save.gd -- OUT.dat
const Recruits := preload("res://scripts/recruits.gd")
const Progression := preload("res://scripts/progression.gd")
const SaveGame := preload("res://scripts/save_game.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var rng := RandomNumberGenerator.new(); rng.seed = 339
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.floor_seed = 339
	root.add_child(main)
	await create_timer(0.5).timeout
	var ps = main._party_state
	while ps.members.size() < 3:
		ps.add_member(Recruits.make(rng, [], [], 1, "Soldier"))
	ps.set_out_formation()
	# A party able to stand up to the Executioner's guards for a look round.
	for hero in ps.members:
		hero.xp = Progression.THRESHOLDS[mini(6, Progression.MAX_LEVEL)]
		Progression.auto_advance(hero)
		hero.health = hero.max_health
	for item in ["torch", "ration", "oil_flask", "dressing"]:
		var path := "res://data/items/%s.tres" % item
		if ResourceLoader.exists(path):
			ps.supplies.add_what_fits(load(path), 6)
	ps.supplies.oil = ps.supplies.LANTERN_CAPACITY
	main._go_to_area("execution", main.Arrival.FROM_ABOVE)
	await process_frame
	await create_timer(0.3).timeout
	if main._area != "execution":
		push_error("Did not reach the Execution Halls: " + main._area); quit(1); return
	SaveGame.set_save_path(out)
	main._save_now()
	var blood: Node = main._level.get_node_or_null("Blood")
	var kinds := {}
	if blood:
		for q in blood.get_children(): kinds[q.get_meta("blood")] = kinds.get(q.get_meta("blood"), 0) + 1
	print("EXECUTION_SAVE ", out, " area=", main._area, " depth=", main._depth, " levels=", ps.members.map(func(h): return h.level), " blood=", kinds)
	quit(0)
