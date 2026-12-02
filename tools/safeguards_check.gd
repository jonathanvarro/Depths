extends SceneTree
## Safeguards (#188, docs/safeguards-audit.md): a retreat no longer resets a
## fight (the dead stay dead, summons don't come back); wanderers carry a
## smaller purse; chests hold more gold. Args: tag, screenshot dir.

const CombatState := preload("res://scripts/combat_state.gd")
const PartyState := preload("res://scripts/party_state.gd")
const Recruits := preload("res://scripts/recruits.gd")
const ChestTiers := preload("res://scripts/chest_tiers.gd")

var fails := 0


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func _initialize() -> void:
	var goblin: EnemyType = load("res://data/enemies/goblin.tres")
	var rat: EnemyType = load("res://data/enemies/giant_rat.tres") if ResourceLoader.exists("res://data/enemies/giant_rat.tres") else load("res://data/enemies/starved_rat.tres")
	var party = PartyState.new()
	party.add_member(Recruits.make(RandomNumberGenerator.new(), [], [], 1, "Melee"))
	var types: Array[EnemyType] = [goblin, goblin, rat]
	var state = CombatState.new(party, types)
	state.prepare(4, "")  # deeper: the foes' own types are scaled copies
	state.foes[0].health = 0
	state.foes[2].fled = true
	var guard = CombatState.Foe.new(goblin, "Goblin guard")
	state.foes.append(guard)  # a summon joins
	var left: Array = state.survivors()
	check("survivors: only the starting group's living, unfled foes", left.size() == 1 and left[0] == goblin, left)
	check("...as their own kinds, not the scaled copies", left[0].resource_path == goblin.resource_path)

	# In the game: kill one, retreat, come back.
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 188
	root.add_child(main)
	await create_timer(0.5).timeout
	main._go_to_floor(1, main.Arrival.FROM_ABOVE)
	var cell: Vector2i = main._party.cell
	var fight: Array[EnemyType] = [goblin, goblin]
	var first = CombatState.new(main._party_state, fight)
	first.foes[0].health = 0
	main._map.triggered[cell] = true
	main._after_retreat(first, cell)
	check("after a retreat the room keeps only the survivor", main._map.fight_groups.get(cell, []).size() == 1 and not main._map.triggered.has(cell), main._map.fight_groups.get(cell, []))
	var again: Array[EnemyType] = []
	again.assign(main._map.fight_groups[cell])
	var second = CombatState.new(main._party_state, again)
	check("...and coming back meets just them", second.foes.size() == 1)
	second.foes[0].health = 0
	main._map.triggered[cell] = true
	main._after_retreat(second, cell)
	check("with all who started it dead, the room stays clear", main._map.triggered.has(cell))
	main._fight_kind = "elite"
	var elite = CombatState.new(main._party_state, fight)
	elite.foes[0].health = 0
	var cell2 := cell + Vector2i(1, 0)
	main._map.triggered[cell2] = true
	main._after_retreat(elite, cell2)
	check("set fights keep their own rules", not main._map.fight_groups.has(cell2) and not main._map.triggered.has(cell2))
	main._fight_kind = ""

	# Wanderers' purses.
	var foe = CombatState.Foe.new(goblin, "Goblin")
	var plain := 0
	var wander := 0
	for i in 300:
		main._fight_kind = ""
		plain += main._take_purse(foe)
		main._fight_kind = "wander"
		wander += main._take_purse(foe)
	main._fight_kind = ""
	check("wanderers carry about a third of the purse", wander < plain * 0.45 and wander > plain * 0.2, [plain, wander])

	# Chest gold.
	var rng := RandomNumberGenerator.new()
	check("common chests hold 6 + 4 a floor", ChestTiers.loot(rng, "common", 2)["gold"] == 14)
	check("silver 20 + 10, gilded 60 + 24", ChestTiers.loot(rng, "silver", 2)["gold"] == 40 and ChestTiers.loot(rng, "gold", 2)["gold"] == 108)

	print("fails=", fails)
	quit()
