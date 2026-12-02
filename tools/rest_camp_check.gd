extends SceneTree
## The Rest Area camp (#189, owner 2026-12-01): bare until established. A
## meagre rest, no store and no route; Garran funds it for gold and
## materials; two builders follow the next expedition, can be struck in
## fights and heal on a rest; brought there alive, the camp is built. A
## builder's death or a wipe means hiring new ones. Args: tag, screenshot dir.

const CampState := preload("res://scripts/camp_state.gd")
const PartyState := preload("res://scripts/party_state.gd")
const CombatState := preload("res://scripts/combat_state.gd")
const Refuge := preload("res://scripts/refuge.gd")
const SaveGame := preload("res://scripts/save_game.gd")
const Recruits := preload("res://scripts/recruits.gd")

var fails := 0


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func _initialize() -> void:
	# --- The rules, without Main.
	var camp = CampState.new()
	var party = PartyState.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 189
	party.add_member(Recruits.make(rng, [], [], 1, "Melee"))
	check("found but bare: no route to the Rest Area", not camp.route_open(3) and camp.rest_camp == CampState.RestCamp.BARE)
	camp.rest_secured = true
	check("...still no route once found", not camp.route_open(3))
	check("funding needs gold and materials", camp.rest_camp_shortfall(party).contains("gold") and camp.rest_camp_shortfall(party).contains("coal") and not camp.fund_rest_camp(party), camp.rest_camp_shortfall(party))
	camp.stash.gold = CampState.REST_CAMP_GOLD + 5
	for id: String in CampState.REST_CAMP_MATERIALS:
		camp.stash.add(load(CampState.ISSUE_ITEM % id), int(CampState.REST_CAMP_MATERIALS[id]))
	check("...which may come from the tent chest", camp.rest_camp_shortfall(party) == "" and camp.fund_rest_camp(party), camp.rest_camp_shortfall(party))
	check("...and are spent", camp.stash.gold == 5 and camp.stash.count(load(CampState.ISSUE_ITEM % "coal")) == 0 and camp.rest_camp == CampState.RestCamp.FUNDED)
	check("funded isn't established: still no route", not camp.route_open(3) and not camp.rest_established())
	check("the builders wait for the next expedition", camp.builders_waiting())
	var names: Array = camp.set_out_builders()
	check("two builders follow it", names == CampState.BUILDER_NAMES and camp.builders.size() == 2, names)

	# Fights: a blow meant for the back row can find a builder; the front row shields them.
	var foe_type: EnemyType = load("res://data/enemies/goblin.tres")
	var types: Array[EnemyType] = [foe_type]
	var hero: Companion = party.members[0]
	var hits := {"front": 0, "back": 0}
	for row in ["front", "back"]:
		for i in 400:
			for b: Dictionary in camp.builders:
				b["health"] = 999
			hero.row = "front"
			var second: Companion = Recruits.make(rng, [], [], 1, "Scout")
			second.row = row
			var two = PartyState.new()
			two.add_member(hero)
			two.add_member(second)
			var state = CombatState.new(two, types)
			state.escort = camp.builders
			if not state._hit_escort(state.foes[0], second, false).is_empty():
				hits[row] += 1
	check("a blow at the front row never finds a builder", hits["front"] == 0, hits)
	check("...one at the back row sometimes does (about %d%%)" % int(CombatState.ESCORT_HIT * 100), hits["back"] > 100 and hits["back"] < 190, hits)
	for b: Dictionary in camp.builders:
		b["health"] = CampState.BUILDER_HEALTH
	var state = CombatState.new(party, types)
	state.escort = camp.builders
	camp.builders[0]["health"] = 2
	var struck := {}
	for i in 60:
		struck = state._hit_escort(state.foes[0], hero, true)
		if not struck.is_empty() and struck["builder"] == camp.builders[0]["name"]:
			break
	check("a reaching blow can find a builder, and says so", struck.get("text", "").contains("builder"), struck.get("text", ""))
	camp.builders[0]["health"] = 3
	party.rest()  # Main connects this; here by hand
	camp.rest_builders()
	check("a rest heals the builders", camp.builders.all(func(b): return b["health"] == b["max"]))
	camp.builders[1]["health"] = 0
	check("a builder's death ends the escort", camp.builders_after_fight() == ["Wenna"] and camp.builders.is_empty() and camp.builders_lost and not camp.builders_waiting())
	party.supplies.gold = CampState.BUILDER_REHIRE
	check("new builders cost the rehire fee", camp.rehire_builders(party) and party.supplies.gold == 0 and camp.builders_waiting())
	camp.set_out_builders()
	check("home alive: they wait for another try", camp.builders_home(false) and camp.builders_waiting())
	camp.set_out_builders()
	check("a wipe loses them", camp.builders_home(true) and camp.builders_lost)
	party.supplies.gold = CampState.BUILDER_REHIRE
	camp.rehire_builders(party)
	camp.set_out_builders()
	camp.builders[0]["health"] = 5
	var packed: Dictionary = SaveGame.pack_object(camp)
	var copy = CampState.new()
	SaveGame.unpack_into(copy, packed)
	check("the escort is saved mid-trip", copy.builders.size() == 2 and int(copy.builders[0]["health"]) == 5 and copy.rest_camp == CampState.RestCamp.FUNDED)
	check("arriving with them builds the camp", camp.builders_arrived() and camp.rest_established() and camp.route_open(3) and camp.builders.is_empty())

	# --- In the game.
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 189
	root.add_child(main)
	await create_timer(0.5).timeout
	main._go_to_area("rest", main.Arrival.FROM_ABOVE)
	check("reaching the Rest Area finds it, bare", main._camp_state.rest_secured and not main._camp_state.route_open(3))
	var cell: Vector2i = main._map.marks.get("refuge", Vector2i(-1, -1))
	check("the refuge is there", cell != Vector2i(-1, -1) and main._map.events.get(cell) == Refuge.EVENT)
	main._run_event(cell, true)
	await process_frame
	check("its fire is only a meagre rest", main._event_screen._event == Refuge.BARE and not Refuge.BARE.choices[0].outcomes[0].recover)
	main._event_screen.hide()
	main._event_screen.finished.emit({"left": true, "ambush": [], "held": {}})
	await process_frame
	main._overlook_target("stash")
	check("no store yet", not main._overlook_stash.visible and main._prompt.visible)
	main._party.locked = false
	main._overlook_target("mine")
	var labels: Array = main._prompt_choices.get_children().filter(func(b): return b is Button and b.visible).map(func(b): return b.text)
	check("the scouts' marks lead home from here", "Back to camp" in labels and "Stay" in labels, labels)
	for b in main._prompt_choices.get_children():
		if b is Button and b.text == "Stay":
			b.pressed.emit()
	await process_frame
	check("...or stay", not main._party.locked)

	# Garran's desk.
	var desk = load("res://scripts/quartermaster_screen.gd").new()
	root.add_child(desk)
	desk.open(main._camp_state, main._party_state)
	await process_frame
	var texts: Array = []
	var stack: Array = [desk]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node is Button or node is Label:
			texts.append(node.text)
		stack.append_array(node.get_children())
	check("Garran offers to fund the camp", texts.any(func(t): return t.begins_with("Fund the camp")), texts.filter(func(t): return t.contains("camp")))
	check("...and says the route waits for it", texts.any(func(t): return t.contains("Establish the Rest Area camp first")))
	desk.queue_free()

	# The escort in Main: set out, struck down, arrive.
	main._camp_state.rest_camp = CampState.RestCamp.FUNDED
	main._camp_state.builders_lost = false
	main._camp_state.set_out_builders()
	main._refresh_escort()
	check("the builders show above the cards", main._escort_label.visible and main._escort_label.text.contains("Hob"), main._escort_label.text)
	main._party_state.rest()
	check("a rest in the game heals them", main._camp_state.builders.all(func(b): return b["health"] == b["max"]))
	main._go_to_area("cavern", main.Arrival.FROM_ABOVE)
	main._go_to_area("rest", main.Arrival.FROM_ABOVE)
	check("bringing them to the Rest Area establishes the camp", main._camp_state.rest_established() and main._camp_state.route_open(3) and not main._escort_label.visible)
	main._run_event(cell, true)
	await process_frame
	check("...and its fire is the full rest", main._event_screen._event == Refuge.EVENT)
	main._event_screen.hide()
	main._event_screen.finished.emit({"left": true, "ambush": [], "held": {}})
	await process_frame
	main._overlook_target("stash")
	await process_frame
	check("...with the store to hand", main._overlook_stash.visible)

	print("fails=", fails)
	quit()
