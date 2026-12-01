extends SceneTree
## Gear after the area network (owner, 2026-11-29; docs/equipment-areas-proposal.md):
## each area's own pool and pieces, the five new pieces, the spore veil, the
## Hollows' tempering material, the Headsman's trophy, armour for four
## creatures and the two boss tunings. Args: tag, screenshot dir.

const GearModel := preload("res://scripts/gear_model.gd")
const Hollows := preload("res://scripts/hollows.gd")
const Recruits := preload("res://scripts/recruits.gd")
const PartyState := preload("res://scripts/party_state.gd")
const Elites := preload("res://scripts/elites.gd")

var fails := 0


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func finds(area: String, depth: int, n := 800) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(area)
	var out := {}
	for i in n:
		var item: Equipment = GearModel.random_find(rng, depth, 0, area)
		out[item.base_id] = out.get(item.base_id, 0) + 1
	return out


func region_of_base(id: String) -> int:
	return int(GearModel.base(id).get("region", 0))


func _initialize() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	root.add_child(main)
	await create_timer(0.3).timeout

	# Pools by area.
	var hollows := finds("hollows", 3)
	check("the Hollows drop no goblin gear", not hollows.keys().any(func(id): return id.begins_with("goblin") or id == "jailers_cudgel"), hollows.keys())
	var own: int = hollows.get("rootwood_maul", 0) + hollows.get("spore_veil", 0)
	check("...and their own maul and veil about a quarter of the time", own > 800 * 0.18 and own < 800 * 0.36, own)
	var cavern := finds("cavern", 3)
	check("the Cavern keeps its goblin-ground pool and its own spear and cape, without the Jail's or Hollows' pieces", cavern.keys().all(func(id): return region_of_base(id) == 2 or id == "wool_cape") and not cavern.has("jailers_cudgel") and not cavern.has("rootwood_maul"), cavern.keys())
	var jail := finds("jail", 4)
	check("the Jail's own pieces include the jailer's cudgel", jail.get("jailers_cudgel", 0) > 800 * 0.06, jail.get("jailers_cudgel", 0))
	var damp := finds("damp", 2)
	check("the Damp Caves drop region-1 gear, spears and cloaks more often", damp.keys().all(func(id): return region_of_base(id) == 1) and damp.get("ash_spear", 0) > finds("mines", 1).get("ash_spear", 0), [damp.get("ash_spear", 0), finds("mines", 1).get("ash_spear", 0)])
	var city := finds("city", 7)
	check("the Buried City falls back to region-3 gear until its own exists", not city.is_empty() and city.keys().all(func(id): return region_of_base(id) == 3), city.keys())
	var galleries := finds("galleries", 5)
	check("the sluice hammer turns up in the Galleries", galleries.get("sluice_hammer", 0) > 0)
	check("the Headsman's axe is never a random find", not finds("execution", 4, 2000).has("headsmans_axe"))
	var plain := RandomNumberGenerator.new()
	plain.seed = 7
	var a: Equipment = GearModel.random_find(plain, 2)
	plain.seed = 7
	var b: Equipment = GearModel.random_find(plain, 2, 0, "")
	check("without an area, finds are as before", a.base_id == b.base_id and a.quality == b.quality)

	# The new pieces.
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for id in ["rootwood_maul", "spore_veil", "jailers_cudgel", "headsmans_axe", "sluice_hammer"]:
		var item: Equipment = GearModel.generate(rng, id)
		check("%s is a real piece" % id, item.display_name != "" and item.icon != null and item.price > 0, [item.display_name, item.price])
	var axe: Equipment = GearModel.generate(rng, "headsmans_axe")
	check("the Headsman's axe is always Unwieldy, fine, and keeps its name", "unwieldy" in axe.mods and axe.quality == "fine" and axe.display_name == "The Headsman's axe" and axe.attack_max >= 8, [axe.mods, axe.display_name])
	var maul: Equipment = GearModel.generate(rng, "rootwood_maul")
	check("Hollows pieces temper with spider silk", GearModel.temper_cost(maul)["material_id"] == "spider_silk")
	check("...others with their region's material", GearModel.temper_cost(GearModel.generate(rng, "iron_sword"))["material_id"] == "goblin_scrap")

	# The spore veil.
	var party = PartyState.new()
	var r2 := RandomNumberGenerator.new()
	party.add_member(Recruits.make(r2, [], [], 1, "Melee"))
	party.add_member(Recruits.make(r2, [], [], 1, "Melee"))
	var veil: Equipment = GearModel.generate(rng, "spore_veil")
	party.supplies.gear.append(veil)
	party.equip(party.members[0], veil)
	Hollows.sicken(party.members[0], 60)
	Hollows.sicken(party.members[1], 60)
	check("the spore veil halves spore sickness", party.members[0].spore_sick == 30 and party.members[1].spore_sick == 60, [party.members[0].spore_sick, party.members[1].spore_sick])
	check("...and says so", veil.effect != null and veil.effect.description.contains("spore sickness"), veil.effect.description if veil.effect else "")

	# Creatures and bosses.
	for pair in [["blind_crawler", 1], ["rock_beetle", 2], ["unfolding", 1], ["marrow_shepherd", 1]]:
		check("%s has armour %d" % pair, load("res://data/enemies/%s.tres" % pair[0]).armour == pair[1])
	var headsman: EnemyType = load("res://data/enemies/headsman.tres")
	check("the Headsman: 55 health, 5-8", headsman.max_health == 55 and headsman.damage_min == 5 and headsman.damage_max == 8)
	var mother: Dictionary = Elites.PACKS["drowned"]
	check("the Drowned Mother: x4 health and two leech swarms", float(mother["leader_health"]) == 4.0 and mother["types"].count("leech_swarm") == 2)

	# The Headsman's trophy: once, in his hoard.
	main._floors.erase("execution")
	main._go_to_area("execution", main.Arrival.FROM_ABOVE)
	main._map.marks["boss_beaten"] = true
	var held: Array = []
	main._party_state.supplies.gear.clear()
	main._open_tiered("gold")
	held = main._party_state.supplies.gear.filter(func(g): return g.base_id == "headsmans_axe")
	check("the Headsman's hoard holds his axe", held.size() == 1)
	main._open_tiered("gold")
	held = main._party_state.supplies.gear.filter(func(g): return g.base_id == "headsmans_axe")
	check("...once", held.size() == 1)
	print("fails=", fails)
	quit()
