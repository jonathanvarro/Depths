extends SceneTree
## The Pathfinders' gate (#305, owner 2026-12-01): the surveyors' climb in
## the Cavern. Only three Scouts open it; the cache at the top pays once;
## afterwards it's a way home for any party. Args: tag, screenshot dir.

const Gates := preload("res://scripts/gates.gd")
const Recruits := preload("res://scripts/recruits.gd")

var fails := 0
var rng := RandomNumberGenerator.new()


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func set_party(ps, roles: Array) -> void:
	while ps.members.size() < roles.size():
		ps.add_member(Recruits.make(rng, [], [], 1, "Melee"))
	for i in roles.size():
		ps.members[i].role = roles[i]
	ps.set_out_formation()


func prompt_labels(main) -> Array:
	return main._prompt_buttons.filter(func(b): return b.visible).map(func(b): return b.text) + main._prompt_choices.get_children().filter(func(b): return b is Button and b.visible).map(func(b): return b.text)


func _initialize() -> void:
	check("the climb is the Pathfinders' gate, in the Cavern", Gates.info("climb")["formation"] == "pure:Scout" and Gates.for_area("cavern") == ["climb"])
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 305
	root.add_child(main)
	await create_timer(0.5).timeout
	var found := 0
	var cell := Vector2i(-1, -1)
	for seed_value in [305, 306, 307, 308, 309]:
		main._site_seed = seed_value
		main._floors.clear()
		main._go_to_area("cavern", main.Arrival.FROM_ABOVE)
		for c: Vector2i in main._map.marks.get("formation_gates", {}):
			if Gates.at(main._map, c) == "climb":
				found += 1
				cell = c
	check("it's placed in every Cavern tried", found == 5, found)
	check("...as a solid cell the floor doesn't need", main._map.solid.has(cell) and main._map.walking_distances(main._map.find_content(main.DungeonMap.Content.STAIRS_UP)).size() > 10)
	var prop: Node3D = main._level.get_node_or_null("Gate_%d_%d" % [cell.x, cell.y])
	check("its crack stands on the Cavern's own floor", prop != null and prop.get_node_or_null("Crack") != null and is_equal_approx(prop.position.y, main._map.floor_y(cell)), [prop.position.y if prop else null, main._map.floor_y(cell)])

	set_party(main._party_state, ["Melee", "Scout", "Scout"])
	main._work_gate(cell)
	check("a mixed party can't climb it", not main._camp_state.gates_open.has("climb") and main._camp_state.gates_seen.has("climb"))
	set_party(main._party_state, ["Scout", "Scout", "Scout"])
	main._work_gate(cell)
	check("Pathfinders are asked", prompt_labels(main).has("Yes"), prompt_labels(main))
	var gold: int = main._party_state.supplies.gold
	var time: int = main._party_state.time_elapsed
	main._open_gate("climb", cell)
	check("opening it takes time and opens it for good", main._camp_state.gates_open.has("climb") and main._party_state.time_elapsed >= time + 20)
	check("the surveyors' cache pays out (silver)", main._party_state.supplies.gold > gold, [gold, main._party_state.supplies.gold])
	prop = main._level.get_node_or_null("Gate_%d_%d" % [cell.x, cell.y])
	check("a rope hangs down it now", prop != null and prop.get_node_or_null("Rope") != null)
	set_party(main._party_state, ["Melee", "Mage", "Fixer"])
	main._work_gate(cell)
	check("afterwards any party can climb home", prompt_labels(main).has("Climb home"), prompt_labels(main))

	print("fails=", fails)
	quit()
