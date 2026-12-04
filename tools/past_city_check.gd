extends SceneTree
## The past city's first slice (owner, 2026-12-02; docs/past-city-crossing-design.md):
## the opened archway is a two-way door to the living city's Square; its map
## offers the Sanctuary, a lodging house, a stall, one errand and a patrol; a
## party beaten there is carried out to the Sanctuary (owner chose rule B).

const Areas := preload("res://scripts/areas.gd")
const Gates := preload("res://scripts/gates.gd")
const Quests := preload("res://scripts/quests.gd")
const PastCity := preload("res://scripts/past_city.gd")
const Packages := preload("res://scripts/packages.gd")
const Recruits := preload("res://scripts/recruits.gd")
const SaveGame := preload("res://scripts/save_game.gd")
const DungeonMap := preload("res://scripts/dungeon_map.gd")

var fails := 0
var rng := RandomNumberGenerator.new()


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func _initialize() -> void:
	check("the opened archway leads to the living city", Gates.leads("portal") == "past" and Areas.in_past("past") and Areas.is_safe("past"))
	check("its missions are short floors", int(load("res://scripts/challenges.gd").info("past_cellars").get("rooms", 13)) < 13)
	check("the errand's site goes only in the under-streets", Packages.find("past_delivery").area == "past_cellars")

	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 1203
	root.add_child(main)
	await create_timer(0.5).timeout
	var camp = main._camp_state
	var party = main._party_state
	while party.members.size() < 3:
		party.add_member(Recruits.make(rng, [], [], 1, "Melee"))
	for flag in Quests.TEMPLE_FINDS + ["portal_open"]:
		Quests.set_flag(camp, "temple_way", flag)
	Quests.set_stage(camp, "temple_way", Quests.Stage.RESOLVED)
	camp.gates_open["portal"] = true

	# --- Crossing ------------------------------------------------------------------
	main._go_to_area("temple", main.Arrival.FROM_ABOVE)
	var warden_here: bool = main._map.fight_groups.values().any(func(g): return g.any(func(t): return t.display_name == "The Pale Warden"))
	check("with the portal open, the Warden stays gone", not warden_here)
	main._go_to_area("past", main.Arrival.FROM_ABOVE)
	await process_frame
	var past: Dictionary = PastCity.state(camp)
	check("stepping through arrives in the living city's Square", main._area == "past" and past["crossed"])
	check("...and the city map opens", main._past_map.visible and main._party.locked)
	check("...telling you where you are", main._past_map._intro.text.contains("fountain runs"), main._past_map._intro.text)
	var square_contents: Array = main._map.contents.values()
	check("the Square has no fights, traps or loot lying about", not square_contents.has(DungeonMap.Content.ENCOUNTER) and not square_contents.has(DungeonMap.Content.TRAP) and not square_contents.has(DungeonMap.Content.CHEST))
	main._update_lantern()
	check("the Square is lit: no oil burns there", party.in_glow)
	var exits: Array = main._map.marks.get("exits", {}).values()
	check("its stairs lead down to both missions", exits.has("past_cellars") and exits.has("past_ward"), exits)

	# --- The Sanctuary, the lodging house and the stall ----------------------------
	var hero: Companion = party.members[0]
	var limp: Injury = load("res://data/injuries/limp.tres")
	hero.add_injury(limp)
	hero.change_health(-5)
	main._past_site("sanctuary")
	check("the Sanctuary heals everything, old injuries too", hero.injuries.is_empty() and hero.health == hero.effective_max_health() and past["treatments"] == 1)
	hero.add_injury(limp)
	hero.change_health(-5)
	party.supplies.gold = 100
	main._past_site("lodging")
	check("the lodging house rests you, but old injuries stay", hero.health == hero.effective_max_health() and not hero.injuries.is_empty() and party.supplies.gold == 100 - PastCity.LODGING_PRICE)
	hero.treat_injuries()
	var ration: SupplyItem = PastCity.STALL[0]
	var rations: int = party.supplies.count(ration)
	var gold: int = party.supplies.gold
	main._past_site("buy:0")
	check("the stall sells for the same gold", party.supplies.count(ration) == rations + 1 and party.supplies.gold == gold - maxi(1, ration.price))

	# --- The errand, failed: carried out ----------------------------------------------
	main._past_site(PastCity.ERRAND)
	check("the healer's errand becomes a quest", Quests.stage(camp, PastCity.ERRAND) == Quests.Stage.ACTIVE)
	main._past_site(PastCity.ERRAND)
	check("...and its stair goes down to the under-streets", main._area == "past_cellars" and not main._past_map.visible)
	var package: QuestPackage = Packages.find("past_delivery")
	check("the lower ward's door is there, guarded", "past_delivery" in main._map.packages and main._map.events.values().has(package.events[0]) and main._map.fight_groups.values().any(func(g): return g == package.fight))
	check("...on a short floor", main._map.rooms.size() <= 6 if "rooms" in main._map else true)
	check("the mission remembers who was standing and what you carried", past["mission"] == "past_cellars" and past["standing"].size() == party.living_members().size() and not past["pack"].is_empty())
	party.supplies.add(ration, 3)
	party.supplies.gold += 200
	var gold_before: int = past["pack"]["gold"]
	for h in party.members:
		h.health = 0
	main._end_expedition(main.Expedition.Ending.WIPED)
	await process_frame
	check("beaten in the past, the watch carries you to the Sanctuary", main._area == "past" and not main._ending and party.members.all(func(h): return h.health == h.effective_max_health()))
	check("...no one dies of it", party.living_members().size() == party.members.size())
	check("...but the errand is failed for good", Quests.has_flag(camp, PastCity.ERRAND, "failed") and Quests.stage(camp, PastCity.ERRAND) == Quests.Stage.RESOLVED)
	check("...and what you found down there is lost", party.supplies.count(ration) == rations + 1 and party.supplies.gold == gold_before)
	check("...and it counts as a treatment", past["carried"] == 1 and past["treatments"] == 2)
	check("...and a rescue never leaves a lasting gift open", not past["gift"])
	check("the errand settled, the city moves on to chapter 2", past["chapter"] == 2 and main._past_map._intro.text.contains("Wounded defenders"), main._past_map._intro.text)
	check("the map says what happened", main._past_map.visible and main._past_map._intro.text.contains("carried you up"), main._past_map._intro.text)

	# --- The errand, done (asked again of a fresh record) --------------------------------
	camp.quests.erase(PastCity.ERRAND)
	main._past_site(PastCity.ERRAND)
	main._past_site(PastCity.ERRAND)
	var door: RoomEvent = package.events[0]
	main._room_events.resolve(party, door.choices[0], 0)
	check("handing over the medicine marks it delivered", Quests.has_flag(camp, PastCity.ERRAND, "delivered"))
	var purse: int = party.supplies.gold
	main._go_to_area("past", main.Arrival.FROM_BELOW, "past_cellars")
	await process_frame
	check("back on the Square, the healer thanks and pays you", Quests.has_flag(camp, PastCity.ERRAND, "done") and party.supplies.gold == purse + PastCity.ERRAND_REWARD)
	check("...and the place is back where you came up", main._party.cell == main._exit_to("past_cellars"))

	# --- Chapter 2 (2026-12-03) -------------------------------------------------------
	var sites: Array = PastCity.sites(camp, party)
	var ids: Array = sites.map(func(s): return s["id"])
	check("chapter 2: the stall sells only food and dressings", ids.has("buy:1") and not ids.has("buy:2"), ids)
	gold = party.supplies.gold
	main._past_site("buy:2")
	check("...and won't sell oil through the back door", party.supplies.gold == gold)
	check("chapter 2 offers the outer ward's defence and the clinic", ids.has(PastCity.DEFENCE) and ids.has(PastCity.CLINIC))
	check("the errand opened a lasting gift", past["gift"] and ids.has("gift:0"))
	var strong: Companion = party.members[0]
	var bonus_before: int = strong.hp_bonus
	var max_before: int = strong.effective_max_health()
	var size: int = PastCity.gift_size(camp)
	main._past_site("gift:0")
	check("the gift makes a hero stronger for good", strong.hp_bonus == bonus_before + size and strong.effective_max_health() == max_before + size and not past["gift"], [size, strong.effective_max_health()])
	main._past_site("gift:1")
	check("...once per story mission", party.members[1].hp_bonus == 0 or not past["gift"])
	past["treatments"] = 9
	check("the more the relic is used, the bigger the next gift", PastCity.gift_size(camp) > 1)
	check("a mission's stair is barred until it's taken", PastCity.barred_stair(camp, "past_breach") != "")

	# H03: beyond the barricade, escorted back, then the triage.
	main._past_site(PastCity.DEFENCE)
	check("the sergeant's request becomes a quest", Quests.stage(camp, PastCity.DEFENCE) == Quests.Stage.ACTIVE and PastCity.barred_stair(camp, "past_breach") == "")
	main._past_site(PastCity.DEFENCE)
	check("...and goes down beyond the barricade", main._area == "past_breach")
	var cellar: RoomEvent = Packages.find("past_defenders").events[0]
	check("the cut-off cellar is there, guarded", main._map.events.values().has(cellar) and main._map.fight_groups.values().any(func(g): return g == Packages.find("past_defenders").fight))
	main._room_events.resolve(party, cellar.choices[0], 0)
	main._past_after_event()
	check("the defenders get up and follow", past["escort"].size() == 2 and main._escort_label.text.begins_with("Defenders:"), main._escort_label.text)
	var state = load("res://scripts/combat_state.gd").new(party, [load("res://data/enemies/unfolding.tres")] as Array[EnemyType])
	state.escort = camp.builders + past["escort"]
	check("in a fight they huddle behind, where blows can find them", state.escort.size() == 2)
	past["escort"][0]["health"] = 0
	var after: Dictionary = PastCity.escort_after_fight(camp)
	check("a fallen defender is gone, the other still follows", after["fallen"].size() == 1 and past["escort"].size() == 1 and after["note"] == "")
	check("with one alive, climbing up is success, not leaving them", PastCity.objective_met(camp, PastCity.DEFENCE))
	main._go_to_area("past", main.Arrival.FROM_BELOW, "past_breach")
	await process_frame
	check("back on the Square the orderlies take them in first", Quests.has_flag(camp, PastCity.DEFENCE, "rescued") and main._past_map._intro.text.contains("defenders first"), main._past_map._intro.text)
	ids = PastCity.sites(camp, party).map(func(s): return s["id"])
	check("...and the girl outside waits on your choice", ids.has("triage:triage") and ids.has("triage:gave") and ids.has("triage:paid"))
	main._past_site("triage:gave")
	check("giving her your place resolves it, and spends the mission's gift", Quests.stage(camp, PastCity.DEFENCE) == Quests.Stage.RESOLVED and past["ward"] == "gave" and not past["gift"])

	# H04: the clinic, abandoned (one attempt).
	main._past_site(PastCity.CLINIC)
	main._past_site(PastCity.CLINIC)
	check("the clinic's fitting goes down to the infirmary waterworks", main._area == "past_clinic")
	var junction: RoomEvent = Packages.find("past_junction").events[0]
	check("the capped junction is there, with a look, a connection and a gold choice", main._map.events.values().has(junction) and junction.choices.size() == 3 and junction.choices[0].investigation and junction.choices[2].gold_cost == PastCity.CLINIC_FUND)
	check("climbing back up before it's done counts as leaving", PastCity.mission_in(camp, "past_clinic") == PastCity.CLINIC and not PastCity.objective_met(camp, PastCity.CLINIC))
	party.supplies.add(ration, 1)
	var kept: int = party.supplies.count(ration)
	main._past_note = PastCity.abandon(camp, PastCity.CLINIC)
	main._go_to_area("past", main.Arrival.FROM_BELOW, "past_clinic")
	await process_frame
	check("abandoned: the clinic stays capped for good", Quests.has_flag(camp, PastCity.CLINIC, "abandoned") and Quests.stage(camp, PastCity.CLINIC) == Quests.Stage.RESOLVED)
	check("...but you keep what you found", party.supplies.count(ration) == kept)
	check("...and the next gift still opens", past["gift"])
	check("both chapter 2 missions settled: chapter 3's card", past["chapter"] == 3 and main._past_map._intro.text.contains("checkpoints"), main._past_map._intro.text)
	check("the stairs back down are barred again", PastCity.barred_stair(camp, "past_clinic") != "" and PastCity.barred_stair(camp, "past_breach") != "")

	# The other outcomes, asked of fresh records.
	camp.quests.erase(PastCity.CLINIC)
	Quests.set_stage(camp, PastCity.CLINIC, Quests.Stage.ACTIVE)
	Quests.set_flag(camp, PastCity.CLINIC, "connected")
	check("connecting the clinic settles it on the Square", PastCity.settle(camp, "past_clinic")["note"].contains("basins run warm") and Quests.has_flag(camp, PastCity.CLINIC, "done"))
	camp.quests.erase(PastCity.DEFENCE)
	Quests.set_stage(camp, PastCity.DEFENCE, Quests.Stage.ACTIVE)
	Quests.set_flag(camp, PastCity.DEFENCE, "found")
	PastCity.start_escort(camp)
	for d in past["escort"]:
		d["health"] = 0
	after = PastCity.escort_after_fight(camp)
	check("if every defender falls, the mission is lost", after["note"] != "" and Quests.has_flag(camp, PastCity.DEFENCE, "failed"))
	check("...and the patrol holds the barricade instead", PastCity.sites(camp, party).any(func(s): return s["id"] == "patrol" and s["title"] == "The barricade"))

	# --- Chapter 3: the donor reveal, H05-H06 (2026-12-03) ---------------------------
	ids = PastCity.sites(camp, party).map(func(s): return s["id"])
	check("chapter 3: Livia asks after Decimus", ids.has(PastCity.REAR))
	check("the rear wing's stair is barred until then", PastCity.barred_stair(camp, "past_rear_wing") != "")
	check("the coerced donor is one of your own rescues", PastCity.coerced(camp) == "Brennus", past["rescued"])
	main._past_map.finish()
	main._past_site(PastCity.REAR)
	main._past_site(PastCity.REAR)
	check("...down into the rear service wing", main._area == "past_rear_wing")
	var rolls: QuestPackage = Packages.find("past_rolls")
	check("the rolls, the strapped cot and the ledger are there, kept by a Court vampire",
		rolls.events.all(func(e): return main._map.events.values().has(e)) and main._map.fight_groups.values().any(func(g): return g.any(func(f): return f.display_name == load("res://data/enemies/blood_noble.tres").display_name)))
	var cot: RoomEvent = main._past_event_text(rolls.events[1])
	check("the cot names him and he speaks", cot.clue.contains("Brennus") and cot.clue.contains("bled for the defence") and cot.choices[0].label == "Free Brennus", cot.clue)
	var ledger: RoomEvent = main._past_event_text(rolls.events[2])
	var count: int = past["treatments"]
	check("the ledger counts your own renewals", ledger.choices[0].outcomes[0].text.contains("%d renewals" % count), ledger.choices[0].outcomes[0].text)
	check("...and leaves the original event untouched", rolls.events[2].choices[0].outcomes[0].text.contains("{renewals}"))
	check("the bargain costs the release price", rolls.events[1].choices[2].gold_cost == PastCity.RELEASE_PRICE)
	main._room_events.resolve(party, rolls.events[0].choices[0], 0)
	main._room_events.resolve(party, ledger.choices[0], 0)
	check("before choosing, climbing up would be leaving", not PastCity.objective_met(camp, PastCity.REAR))
	main._room_events.resolve(party, cot.choices[1], 0)
	check("taking the ledger to the clinic's people meets the objective", PastCity.objective_met(camp, PastCity.REAR))
	main._go_to_area("past", main.Arrival.FROM_BELOW, "past_rear_wing")
	await process_frame
	check("exposed: the ledger is read out on the Square", past["court"] == "exposed" and main._past_map._intro.text.contains("read the ledger aloud"), main._past_map._intro.text)
	check("H06: the attendant says her piece, once", main._past_map._intro.text.contains("what they gave is wasted") and past["told"] and PastCity.reveal_talk(camp) == "")
	sites = PastCity.sites(camp, party)
	ids = sites.map(func(s): return s["id"])
	check("the Sanctuary now offers renewal with its cost written on it, and the small flow", ids.has("sanctuary_small") and sites.any(func(s): return s["id"] == "sanctuary" and s["text"].contains("Drawn from the rolls: %d" % count)))
	hero = party.members[0]
	hero.add_injury(limp)
	hero.health = 1
	main._past_site("sanctuary_small")
	check("the small flow: half health back, injuries stay, nothing drawn", hero.health >= hero.effective_max_health() / 2 and hero.health < hero.effective_max_health() and not hero.injuries.is_empty() and past["treatments"] == count)
	main._past_site("sanctuary")
	check("amplified renewal heals everything and is drawn from the rolls", hero.injuries.is_empty() and hero.health == hero.effective_max_health() and past["treatments"] == count + 1)
	check("after the reveal, a renewal still opens the next gift", past["gift"])

	# The reveal never depends on winning: abandoned before the ledger.
	camp.quests.erase(PastCity.REAR)
	past["revealed"] = false
	past["told"] = false
	past["rescued"] = []
	check("with no defender brought back, the coerced donor is a boy from the tents", PastCity.coerced(camp) == "Gaius")
	PastCity.take_mission(camp, PastCity.REAR)
	PastCity.abandon(camp, PastCity.REAR)
	var told: String = PastCity.reveal_talk(camp)
	check("abandoned: the attendant tells you anyway", past["revealed"] and told.contains("tells you plainly"), told)

	# --- The dead stay dead ---------------------------------------------------------------
	var fallen: Companion = party.members[2]
	fallen.main_hero = false
	fallen.health = 0
	main._past_map.finish()
	main._past_site("patrol")
	check("the patrol goes to the outer ward", main._area == "past_ward")
	for h in party.members:
		h.health = 0
	main._end_expedition(main.Expedition.Ending.WIPED)
	await process_frame
	check("someone already dead before the mission isn't carried back to life", not fallen.is_alive() and party.members[0].is_alive())
	fallen.health = fallen.effective_max_health()

	# --- Home, and saving ------------------------------------------------------------------
	var packed: Dictionary = SaveGame.pack_object(camp)
	var reloaded = load("res://scripts/camp_state.gd").new()
	SaveGame.unpack_into(reloaded, packed)
	check("the past city's record is saved", reloaded.past.get("crossed", false) == true and int(reloaded.past.get("carried", 0)) == 2, reloaded.past.keys())
	main._past_map.finish()
	main._past_site("home")
	check("the archway home goes back to the ruined temple, beside it", main._area == "temple" and main._party.cell == Gates.landing(main._map, "past"))
	print("fails=", fails)
	quit()
