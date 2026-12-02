extends RefCounted
## The past city behind the portal (owner, 2026-12-02; design in
## docs/past-city-crossing-design.md). Its first slice: chapter 1, "fragile
## normality". The party crosses the opened archway into the living city's
## Square, a safe area; the city map (past_city_screen.gd) offers the
## Sanctuary, a lodging house, a market stall, one errand and a repeatable
## patrol. A party beaten in the past is carried out to the Sanctuary (owner
## chose rule B): the mission is lost for good, and so is what it found.
##
## Saved in CampState.past. Static helpers only (see #100).

const Quests := preload("res://scripts/quests.gd")

const ERRAND := "past_errand"
const LODGING_PRICE := 12
## What the Square's stall sells: the same gold works ("they weigh your coins").
const STALL: Array[SupplyItem] = [
	preload("res://data/items/ration.tres"),
	preload("res://data/items/dressing.tres"),
	preload("res://data/items/oil_flask.tres"),
	preload("res://data/items/torch.tres"),
]
## Gold from the lower ward's healer when the medicine arrives.
const ERRAND_REWARD := 40

const DEFAULTS := {
	"chapter": 1,
	"crossed": false,  # stepped through the archway at least once
	"treatments": 0,  # Sanctuary treatments taken (being carried out counts)
	"carried": 0,  # times a beaten party was carried out
	"mission": "",  # the mission under way ("" on the Square)
	"standing": [],  # who was on their feet when it began (only they are carried out)
	"pack": {},  # what the pack held when it began (a failed mission's finds are lost)
}


## The saved record, with anything missing filled in (older saves have none).
static func state(camp) -> Dictionary:
	for key in DEFAULTS:
		if not camp.past.has(key):
			camp.past[key] = DEFAULTS[key].duplicate() if DEFAULTS[key] is Array or DEFAULTS[key] is Dictionary else DEFAULTS[key]
	return camp.past


## What the pack holds now, to compare with after a mission.
static func snapshot(supplies) -> Dictionary:
	var items := {}
	for item: SupplyItem in supplies.items:
		items[item.resource_path] = supplies.count(item)
	return {"gold": supplies.gold, "items": items, "gear": supplies.gear.size()}


## A failed mission's finds are lost: the pack goes back to no more than it
## held when the mission began (used things stay used). Returns what was lost.
static func lose_finds(supplies, before: Dictionary) -> Array[String]:
	var lost: Array[String] = []
	if before.is_empty():
		return lost
	var had: Dictionary = before.get("items", {})
	for item: SupplyItem in supplies.items.duplicate():
		var extra: int = supplies.count(item) - int(had.get(item.resource_path, 0))
		if extra > 0:
			supplies.drop(item, extra)
			lost.append(item.display_name.to_lower())
	while supplies.gear.size() > int(before.get("gear", supplies.gear.size())):
		lost.append(supplies.gear.pop_back().display_name.to_lower())
	if supplies.gold > int(before.get("gold", supplies.gold)):
		supplies.gold = int(before["gold"])
		lost.append("gold")
	supplies.changed.emit()
	return lost


## The Sanctuary's renewal: everyone is made whole, old injuries too. In
## chapter 1 it asks nothing (the price is discovered later, H05).
static func renew(party) -> void:
	party.rest()
	for hero: Companion in party.members:
		if hero.is_with_party():
			hero.treat_injuries()
			hero.change_health(hero.effective_max_health())
			hero.change_strain(-100.0, true)


## The lodging house: a night's ordinary rest. Health and nerves recover,
## wounds and sickness end; lasting injuries stay.
static func lodge(party) -> void:
	party.rest()
	for hero: Companion in party.members:
		if hero.is_with_party():
			hero.change_health(hero.effective_max_health())


static func errand_stage(camp) -> int:
	return Quests.stage(camp, ERRAND)


## The city map's places, for the screen: each {id, title, text, action,
## enabled}. An empty action is a line to read, not a choice.
static func sites(camp, party) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var gold: int = party.supplies.gold
	out.append({"id": "sanctuary", "title": "The Sanctuary",
		"text": "The temple stands whole, its doors open. An attendant in pale linen takes your hands: rest here and everything heals, old injuries too. They ask nothing in return.",
		"action": "Be treated", "enabled": true})
	out.append({"id": "lodging", "title": "The lodging house",
		"text": "A bed, a hot meal and a door that locks. A night's rest heals what a night can; old injuries stay. %d gold." % LODGING_PRICE,
		"action": "Rest · %dg" % LODGING_PRICE, "enabled": gold >= LODGING_PRICE})
	for i in STALL.size():
		var item: SupplyItem = STALL[i]
		var price: int = maxi(1, item.price)
		out.append({"id": "buy:%d" % i, "title": "The Square" if i == 0 else "",
			"text": ("Stalls under awnings, people haggling. The stallholder weighs your old coins and shrugs: gold is gold. " if i == 0 else "") + "%s (carrying %d)." % [item.display_name, party.supplies.count(item)],
			"action": "Buy · %dg" % price, "enabled": gold >= price and party.supplies.room_for(item) > 0})
	match errand_stage(camp):
		Quests.Stage.UNKNOWN, Quests.Stage.OFFERED:
			out.append({"id": "errand", "title": "A healer from the lower ward",
				"text": "A collapse has shut the street to the lower ward, and its healer's medicine is stuck at the Sanctuary. She asks you to carry the crate through the under-streets, where things have started coming up from below.",
				"action": "Carry the medicine", "enabled": true})
		Quests.Stage.ACTIVE:
			out.append({"id": "errand", "title": "The medicine",
				"text": "The crate is in your pack. Carry it through the under-streets to the lower ward's door.",
				"action": "Go down", "enabled": true})
		Quests.Stage.RESOLVED:
			out.append({"id": "", "title": "The lower ward",
				"text": "The lower ward went without; people there won't meet your eye." if Quests.has_flag(camp, ERRAND, "failed") else "The lower ward has its medicine. Across the square, the healer raises a hand to you.",
				"action": "", "enabled": false})
	out.append({"id": "patrol", "title": "The outer ward",
		"text": "The watch is short of hands. Walk the ward's cellars with them and clear out whatever crawled up from below. They pay in supplies and thanks.",
		"action": "Go on patrol", "enabled": true})
	out.append({"id": "home", "title": "The archway",
		"text": "Back through the archway to the ruined temple, and your own time. The city will be here, just as you left it.",
		"action": "Cross home", "enabled": true})
	return out
