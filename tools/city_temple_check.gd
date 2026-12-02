extends SceneTree
## The ruined city's quest (owner's approved story, 2026-12-02): "The Sealed
## Temple". Three district side areas off the Buried City each keep a find;
## with all three, the Temple Precinct (a lair: the Pale Warden) unseals, and
## three Acolytes open the portal at its heart. Also the Court's vampires.
## Args: tag, screenshot dir.

const Areas := preload("res://scripts/areas.gd")
const Gates := preload("res://scripts/gates.gd")
const Quests := preload("res://scripts/quests.gd")
const CombatState := preload("res://scripts/combat_state.gd")
const PartyState := preload("res://scripts/party_state.gd")
const Recruits := preload("res://scripts/recruits.gd")
const Packages := preload("res://scripts/packages.gd")

const DISTRICTS := {"undercroft": ["undercroft_ledgers", "preservation"], "keepers_watch": ["keepers_controls", "boundary"], "infirmary": ["infirmary_routing", "routing"]}

var fails := 0
var rng := RandomNumberGenerator.new()


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func _initialize() -> void:
	# --- The map of it -------------------------------------------------------------
	check("the city leads to three districts and the temple", Areas.info("city")["side"] == ["undercroft", "keepers_watch", "infirmary", "temple"])
	check("the temple is a lair, and the portal stands in it", Areas.is_lair("temple") and Gates.for_area("temple") == ["portal"])
	check("district sites go only in their own area", Packages.active(load("res://scripts/camp_state.gd").new(), 7).is_empty())

	# --- The Court's vampires ---------------------------------------------------------
	var noble: EnemyType = load("res://data/enemies/blood_noble.tres")
	var warden: EnemyType = load("res://data/enemies/pale_warden.tres")
	check("vampires have their own tactic", noble.tactic == EnemyType.Tactic.VAMPIRE and warden.tactic == EnemyType.Tactic.VAMPIRE)
	var party = PartyState.new()
	party.add_member(Recruits.make(rng, [], [], 1, "Melee"))
	party.members[0].health = 400
	var drank := false
	for i in 40:
		var state = CombatState.new(party, [noble] as Array[EnemyType])
		var foe = state.foes[0]
		foe.health = 5
		state.plan(foe)
		var out: Dictionary = state.enemy_act(foe)
		if out.get("hit", false):
			drank = foe.health == 5 + int(out.get("drank", 0)) and int(out.get("drank", 0)) > 0
			break
	check("a vampire's bite that lands heals it", drank)
	var lit = CombatState.new(party, [noble] as Array[EnemyType])
	check("light burns its eyes (a flare dazzles it)", CombatState.flare_effect(lit.foes[0]) == "dazzle")
	var boss_fight = CombatState.new(party, [warden] as Array[EnemyType])
	var boss = boss_fight.foes[0]
	boss.health = 10
	boss_fight.plan(boss)
	var called: Dictionary = boss_fight.enemy_act(boss)
	check("the Pale Warden, badly hurt, calls a thrall", boss_fight.foes.size() == 2 and boss_fight.foes[1].type.display_name == "Court thrall", called.get("text"))

	# --- In the game ---------------------------------------------------------------------
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 1202
	root.add_child(main)
	await create_timer(0.5).timeout
	var camp = main._camp_state
	main._go_to_area("city", main.Arrival.FROM_ABOVE)
	check("arriving in the city starts The Sealed Temple", Quests.is_active(camp, "temple_way"))
	var exits: Dictionary = main._map.marks.get("exits", {})
	check("the city's streets have a way to each district and the temple", exits.values().has("undercroft") and exits.values().has("keepers_watch") and exits.values().has("infirmary") and exits.values().has("temple"), exits.values())
	check("the temple stays sealed without the three finds", not main._temple_unsealed())
	camp.candidates.clear()
	camp._fill_fire(main._party_state)
	check("while the quest is open, an Acolyte always waits by the fire", camp.candidates.any(func(c): return c.role == "Mage"), camp.candidates.map(func(c): return c.role))
	for area: String in DISTRICTS:
		main._go_to_area(area, main.Arrival.FROM_ABOVE)
		var pid: String = DISTRICTS[area][0]
		var package: QuestPackage = Packages.find(pid)
		var event_here: bool = main._map.events.values().has(package.events[0])
		var guarded: bool = main._map.fight_groups.values().any(func(g): return g == package.fight)
		check("%s: its find is there, guarded" % Areas.area_name(area), pid in main._map.packages and event_here and guarded, [main._map.packages])
		var outcome: EventOutcome = package.events[0].choices[0].outcomes[0]
		check("...and taking it marks the quest", outcome.quest == "temple_way" and outcome.quest_flag == DISTRICTS[area][1])
		Quests.set_flag(camp, "temple_way", DISTRICTS[area][1])
	check("the undercroft draws its own vampire groups", main.ENCOUNTER_GROUPS.has("undercroft") and Areas.info("undercroft")["groups"] == "undercroft")
	check("with all three finds, the temple unseals", main._temple_unsealed())
	main._go_to_area("temple", main.Arrival.FROM_ABOVE)
	var boss_cell: Vector2i = main._map.marks.get("boss", Vector2i(-1, -1))
	check("the Pale Warden waits in the temple", boss_cell != Vector2i(-1, -1) and main._map.fight_groups[boss_cell][0].display_name == "The Pale Warden")
	var portal := Vector2i(-1, -1)
	for c: Vector2i in main._map.marks.get("formation_gates", {}):
		if Gates.at(main._map, c) == "portal":
			portal = c
	check("the sealed archway stands in the temple", portal != Vector2i(-1, -1))
	while main._party_state.members.size() < 3:
		main._party_state.add_member(Recruits.make(rng, [], [], 1, "Mage"))
	for hero in main._party_state.members:
		hero.role = "Mage"
	main._party_state.set_out_formation()
	check("three Acolytes can open it", Gates.can_open("portal", main._party_state))
	main._open_gate("portal", portal)
	check("opening it finishes The Sealed Temple", Quests.has_flag(camp, "temple_way", "portal_open") and Quests.stage(camp, "temple_way") == Quests.Stage.RESOLVED)
	check("the log has words for every step", Quests.brief(camp, "temple_way") != "" and Quests.next_step(camp, "temple_way") != "")

	print("fails=", fails)
	quit()
