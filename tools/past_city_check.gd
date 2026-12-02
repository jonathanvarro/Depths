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
	main._past_site("errand")
	check("the healer's errand becomes a quest", Quests.stage(camp, PastCity.ERRAND) == Quests.Stage.ACTIVE)
	main._past_site("errand")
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
	check("the map says what happened", main._past_map.visible and main._past_map._intro.text.contains("carried you up"), main._past_map._intro.text)

	# --- The errand, done (asked again of a fresh record) --------------------------------
	camp.quests.erase(PastCity.ERRAND)
	main._past_site("errand")
	main._past_site("errand")
	var door: RoomEvent = package.events[0]
	main._room_events.resolve(party, door.choices[0], 0)
	check("handing over the medicine marks it delivered", Quests.has_flag(camp, PastCity.ERRAND, "delivered"))
	var purse: int = party.supplies.gold
	main._go_to_area("past", main.Arrival.FROM_BELOW, "past_cellars")
	await process_frame
	check("back on the Square, the healer thanks and pays you", Quests.has_flag(camp, PastCity.ERRAND, "done") and party.supplies.gold == purse + PastCity.ERRAND_REWARD)
	check("...and the place is back where you came up", main._party.cell == main._exit_to("past_cellars"))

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
