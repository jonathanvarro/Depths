extends RefCounted
## The past city behind the portal (owner, 2026-12-02; design in
## docs/past-city-crossing-design.md and docs/past-city-chapter-two.md).
## The party crosses the opened archway into the living city's Square, a safe
## area; the city map (past_city_screen.gd) offers the Sanctuary, a lodging
## house, a market stall, story missions and a repeatable patrol. A party
## beaten in the past is carried out to the Sanctuary (owner chose rule B):
## the mission is lost for good, and so is what it found.
##
## Chapters (owner, 2026-12-03): 1 "fragile normality" (the medicine errand);
## 2 "first losses" (the outer ward's defence and the public clinic); 3
## "dependence exposed": H05 the rear wing's donor rolls and ledger, then H06
## the first informed Sanctuary choice (docs/past-city-donor-reveal.md).
## Story missions are one attempt each: done, abandoned (climbing back up:
## people lost, finds kept) or beaten (carried out: finds lost). The
## Sanctuary's lasting gift opens once per story mission and grows with use.
##
## Saved in CampState.past. Static helpers only (see #100).

const Quests := preload("res://scripts/quests.gd")

const ERRAND := "past_errand"
const DEFENCE := "past_defence"
const CLINIC := "past_clinic"
const REAR := "past_rear_wing"
## H05: buying the coerced donor's release.
const RELEASE_PRICE := 100
## The coerced donor: one of the party's own H03 rescues, or a boy from the tents.
const COERCED := {
	"Brennus": "They said the defence needs it. I told them I'd already bled for the defence, on the wall.",
	"Gaius": "They said my mother could keep our place in the tents if I gave. I'm fourteen.",
}
const LODGING_PRICE := 12
## What the Square's stall sells: the same gold works ("they weigh your coins").
## From chapter 2 the oil and torches go to the watch (STALL_OPEN).
const STALL: Array[SupplyItem] = [
	preload("res://data/items/ration.tres"),
	preload("res://data/items/dressing.tres"),
	preload("res://data/items/oil_flask.tres"),
	preload("res://data/items/torch.tres"),
]
const STALL_OPEN := {1: 4, 2: 2}  # chapter -> how many of STALL are for sale; later chapters 1
## Gold from the lower ward's healer when the medicine arrives.
const ERRAND_REWARD := 40
## Paying the lodging house's healer for the girl the triage turned away (H03).
const HEALER_PRICE := 40
## Funding the clinic's ordinary medicine instead of connecting it (H04): the
## junction's choice costs this (quest_past_junction.tres gold_cost).
const CLINIC_FUND := 60
## The wounded defenders the party walks back from beyond the barricade (H03).
const DEFENDERS := ["Tertia", "Brennus"]
const DEFENDER_HEALTH := 10
## The lasting gift: +1 maximum health at first, a step more for every few
## renewals the party has accepted (placeholders; owner: "small, and more
## tempting the more the relic is used").
const GIFT_EVERY := 3
const GIFT_MAX := 4

## The story missions: the area each is played in, and the flags that mean
## its objective is met (climbing back up then is success, not abandonment).
const MISSIONS := {
	ERRAND: {"area": "past_cellars", "done": ["delivered"], "people": "the lower ward",
		"leave": "The crate is still in your pack. Climb back up and the lower ward goes without, for good. Leave?"},
	DEFENCE: {"area": "past_breach", "done": [], "people": "the cut-off defenders",
		"leave": "The cut-off defenders are still down here. Climb back up without them and they're lost, for good. Leave them to their fate?"},
	CLINIC: {"area": "past_clinic", "done": ["connected", "funded"], "people": "the clinic",
		"leave": "The fitting is still in your pack. Climb back up and the clinic stays capped, for good. Leave?"},
	REAR: {"area": "past_rear_wing", "done": ["freed", "exposed", "bargained", "promised"], "people": "the donors",
		"leave": "Whoever is strapped down on the rolls stays there if you climb back up now, for good. Leave?"},
}

const DEFAULTS := {
	"chapter": 1,
	"crossed": false,  # stepped through the archway at least once
	"treatments": 0,  # renewals taken: Sanctuary treatments, gifts, being carried out
	"carried": 0,  # times a beaten party was carried out
	"mission": "",  # the mission under way ("" on the Square)
	"standing": [],  # who was on their feet when it began (only they are carried out)
	"pack": {},  # what the pack held when it began (a failed mission's finds are lost)
	"gift": false,  # the Sanctuary's lasting gift is open (once per story mission)
	"gifts": {},  # hero name -> maximum health given for good
	"mother": false,  # the mother and her baby have been met (chapter 1)
	"escort": [],  # H03's defenders following the party: [{name, health, max, role}]
	"ward": "",  # H03's triage choice: triage / gave / paid
	"rescued": [],  # H03: the defenders brought back up alive
	"court": "",  # H05: hostile (freed) / exposed / bargained / promised
	"revealed": false,  # H05 resolved: the party knows where the healing comes from
	"told": false,  # H06: the attendant has said her piece
}


## The saved record, with anything missing filled in (older saves have none).
static func state(camp) -> Dictionary:
	for key in DEFAULTS:
		if not camp.past.has(key):
			camp.past[key] = DEFAULTS[key].duplicate() if DEFAULTS[key] is Array or DEFAULTS[key] is Dictionary else DEFAULTS[key]
	return camp.past


static func chapter(camp) -> int:
	return int(state(camp)["chapter"])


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


## The Sanctuary's renewal: everyone is made whole, old injuries too. It asks
## nothing yet (the price is discovered later, H05).
static func renew(party) -> void:
	party.rest()
	for hero: Companion in party.members:
		if hero.is_with_party():
			hero.treat_injuries()
			hero.change_health(hero.effective_max_health())
			hero.change_strain(-100.0, true)


## The Keepers' small flow (H06): half health back, wounds and sickness end;
## lasting injuries stay. Nobody else pays for it.
static func renew_limited(party) -> void:
	party.rest()
	for hero: Companion in party.members:
		if hero.is_with_party() and hero.is_alive():
			hero.change_health(hero.effective_max_health() / 2)


## The lodging house: a night's ordinary rest. Health and nerves recover,
## wounds and sickness end; lasting injuries stay.
static func lodge(party) -> void:
	party.rest()
	for hero: Companion in party.members:
		if hero.is_with_party():
			hero.change_health(hero.effective_max_health())


# --- The lasting gift -----------------------------------------------------------

## How much maximum health the next gift gives: more the more the relic is used.
static func gift_size(camp) -> int:
	return clampi(1 + int(state(camp)["treatments"]) / GIFT_EVERY, 1, GIFT_MAX)


## The attendant strengthens one hero, for good (Companion.hp_bonus outlasts
## levels and expeditions). Uses up the open gift and counts as a renewal.
static func give_gift(camp, hero: Companion) -> int:
	var past := state(camp)
	if not past["gift"] or not hero.is_with_party() or not hero.is_alive():
		return 0
	var size := gift_size(camp)
	hero.hp_bonus += size
	hero.refresh_stats()
	hero.change_health(size)
	past["gift"] = false
	past["gifts"][hero.display_name] = int(past["gifts"].get(hero.display_name, 0)) + size
	past["treatments"] += 1
	return size


# --- Story missions ----------------------------------------------------------------

## The story mission played in `area` that's under way, or "".
static func mission_in(camp, area: String) -> String:
	for quest: String in MISSIONS:
		if MISSIONS[quest]["area"] == area and Quests.stage(camp, quest) == Quests.Stage.ACTIVE:
			return quest
	return ""


## Its objective is met: climbing back up now is success.
static func objective_met(camp, quest: String) -> bool:
	if quest == DEFENCE:
		return Quests.has_flag(camp, quest, "found") and not state(camp)["escort"].is_empty()
	return MISSIONS[quest]["done"].any(func(f): return Quests.has_flag(camp, quest, f))


## A stair down from the Square to a story mission's area is barred unless that
## mission is under way. Returns the reason, or "" if it's open.
static func barred_stair(camp, area: String) -> String:
	for quest: String in MISSIONS:
		if MISSIONS[quest]["area"] == area and Quests.stage(camp, quest) != Quests.Stage.ACTIVE:
			return "A watchman bars the stair. \"Nobody goes down there without the watch's word.\""
	return ""


## The mission resolves: the next lasting gift opens (once per story mission).
static func _resolve(camp, quest: String, flags: Array) -> void:
	for flag: String in flags:
		Quests.set_flag(camp, quest, flag)
	Quests.set_stage(camp, quest, Quests.Stage.RESOLVED)
	state(camp)["gift"] = true
	if quest == REAR:
		state(camp)["revealed"] = true  # the facts are never lost: the attendant tells them (H06)


## Climbing back up before the objective is met: the people are lost for
## good; the party keeps what it found. Returns a line for the city map.
static func abandon(camp, quest: String) -> String:
	_resolve(camp, quest, ["failed", "abandoned"])
	state(camp)["escort"].clear()
	match quest:
		ERRAND:
			return "You climb back up with the crate still in your pack. The lower ward will go without."
		DEFENCE:
			return "You climb back up alone. Nobody comes back from beyond the barricade, and the watch pulls the line back to the next street."
		CLINIC:
			return "You climb back up with the fitting. The clinic stays capped; the healer says nothing, and goes back to her ordinary medicine."
		REAR:
			return "You climb back up and leave the rolls as you found them. Livia looks at your faces and doesn't ask."
	return ""


## Beaten (carried out): the mission under way in `area` fails for good, and
## the rescue uses up any open gift. Returns a sentence for the waking card.
static func beaten(camp, area: String) -> String:
	var quest := mission_in(camp, area)
	var said := ""
	if quest != "" and not objective_met(camp, quest):
		_resolve(camp, quest, ["failed", "beaten"])
		said = {ERRAND: " The medicine never reached the lower ward.",
			DEFENCE: " The defenders beyond the barricade weren't so lucky.",
			CLINIC: " The fitting is gone, and the clinic stays capped.",
			REAR: " It was the Court's own orderlies who carried you, and the ledger has another line in it now."}.get(quest, "")
	state(camp)["escort"].clear()
	state(camp)["gift"] = false
	return said


## Back on the Square from `from_area`: a mission whose objective was met is
## settled. Returns {"note", "gold"} (the reward Main pays) or an empty note.
static func settle(camp, from_area: String) -> Dictionary:
	var quest := mission_in(camp, from_area)
	if quest == "" or not objective_met(camp, quest):
		return {"note": "", "gold": 0}
	match quest:
		ERRAND:
			_resolve(camp, quest, ["done"])
			return {"note": "The healer is waiting on the Sanctuary steps. She has already heard: the boy ran all the way. She presses a purse into your hands and won't take it back. (+%d gold)" % ERRAND_REWARD, "gold": ERRAND_REWARD}
		DEFENCE:
			var names: Array = state(camp)["escort"].map(func(d): return d["name"])
			state(camp)["rescued"] = names.duplicate()
			state(camp)["escort"].clear()
			Quests.set_flag(camp, quest, "rescued")  # resolved once the triage is chosen
			var who: String = " and ".join(PackedStringArray(names))
			return {"note": "You bring %s up into the Square. Orderlies in Court colours take them straight past the queue and into the Sanctuary: the Court pays for its soldiers. Outside, a resident holds a girl with a bad wound to her leg. The orderly shakes his head at her: defenders first." % who, "gold": 0}
		CLINIC:
			_resolve(camp, quest, ["done"])
			if Quests.has_flag(camp, quest, "connected"):
				return {"note": "By evening, the clinic's basins run warm. Families from the poor wards queue at its door instead of the Sanctuary's, and the healer goes from bed to bed. \"We take no one who doesn't offer,\" she tells you. \"That's the whole difference.\"", "gold": 0}
			return {"note": "The clinic stays off the channels, but its shelves are full: bitter-moss, dressings, tinctures. The healer counts it twice. \"Slower,\" she says, \"but it's ours.\"", "gold": 0}
		REAR:
			var donor: String = coerced(camp)
			var court: String = "bargained"
			if Quests.has_flag(camp, quest, "freed"):
				court = "hostile"
			elif Quests.has_flag(camp, quest, "exposed"):
				court = "exposed"
			elif Quests.has_flag(camp, quest, "promised"):
				court = "promised"
			state(camp)["court"] = court
			_resolve(camp, quest, ["done"])
			return {"note": {
				"hostile": "You bring %s up into the light. Livia takes one look and goes to fetch him water. By evening an orderly in Court colours stands across the square, watching you, and doesn't pretend otherwise." % donor,
				"exposed": "The clinic's people read the ledger aloud from the fountain's rim, page by page. A crowd gathers and stays. Orderlies come, look at the crowd, and go away again.",
				"bargained": "%s is in the attendant's ward, sleeping. The clerk's receipt is in your pack: released, debt paid." % donor,
				"promised": "%s is in the attendant's ward, sleeping. Somewhere in a ledger, your names are written down for the breach." % donor,
			}[court], "gold": 0}
	return {"note": "", "gold": 0}


## H05's coerced donor: Brennus if the party brought him back from beyond the
## barricade, otherwise Gaius, a boy from the tents.
static func coerced(camp) -> String:
	return "Brennus" if "Brennus" in state(camp)["rescued"] else "Gaius"


## The rear wing's events name the coerced donor and count the party's renewals.
static func fill_in(camp, text: String) -> String:
	var donor := coerced(camp)
	var count := int(state(camp)["treatments"])
	return text.replace("{donor}", donor).replace("{said}", COERCED[donor]) \
		.replace("{renewals}", "%d renewal%s" % [count, "" if count == 1 else "s"])


## H06: the first time back at the Sanctuary after H05, the attendant says her
## piece. Returns it once, "" otherwise.
static func reveal_talk(camp) -> String:
	var past := state(camp)
	if not past["revealed"] or past["told"]:
		return ""
	past["told"] = true
	var seen := Quests.has_flag(camp, REAR, "ledger")
	return ("" if seen else "The attendant doesn't wait to be asked. She tells you plainly where the healing comes from: the rolls under the temple, a little of someone for each of you, every time. ") \
		+ "\"Every one of them chose, or was chosen by someone who had the right to choose for them. If you refuse, what they gave is wasted.\" She means it. From now on she'll offer you the Keepers' small flow as well: slower, and nobody else pays for it."


## H06: the Sanctuary's cost, written on the button once the party knows.
static func drawn_text(camp) -> String:
	return "Drawn from the rolls: %d so far." % int(state(camp)["treatments"])


## H03's triage, chosen on the Square. Returns the line said, "" if it can't.
static func choose_triage(camp, party, choice: String) -> String:
	if not Quests.has_flag(camp, DEFENCE, "rescued") or Quests.stage(camp, DEFENCE) == Quests.Stage.RESOLVED:
		return ""
	match choice:
		"triage":
			_resolve(camp, DEFENCE, ["done", "triage"])
			state(camp)["ward"] = "triage"
			return "You let it stand. The defenders are healed by nightfall; the girl is still waiting outside when the lamps are lit. Sergeant Aulus finds you by the fountain to thank you, and doesn't look at her."
		"gave":
			_resolve(camp, DEFENCE, ["done", "gave"])
			state(camp)["ward"] = "gave"
			state(camp)["gift"] = false  # her treatment was the party's place
			return "You tell the attendant to take her in your place. She's carried in ahead of you; the attendant gives you a long look. The girl walks out on both legs. (The Sanctuary's gift for this mission went to her.)"
		"paid":
			if party.supplies.gold < HEALER_PRICE:
				return ""
			party.supplies.gold -= HEALER_PRICE
			_resolve(camp, DEFENCE, ["done", "paid"])
			state(camp)["ward"] = "paid"
			return "You pay the lodging house's healer to see to her. She sets the leg and binds it; the girl will limp, but she'll keep it. (-%d gold)" % HEALER_PRICE
	return ""


## H03: the cut-off defenders get to their feet and follow the party.
static func start_escort(camp) -> Array:
	var escort: Array = state(camp)["escort"]
	escort.clear()
	for name: String in DEFENDERS:
		escort.append({"name": name, "health": DEFENDER_HEALTH, "max": DEFENDER_HEALTH, "role": "defender"})
	Quests.set_flag(camp, DEFENCE, "escorting")
	return escort


## After a fight: fallen defenders are gone. Returns {"fallen": names, "note"}:
## a note when the last one fell (the mission is lost).
static func escort_after_fight(camp) -> Dictionary:
	var escort: Array = state(camp)["escort"]
	var fallen: Array = escort.filter(func(d): return int(d["health"]) <= 0).map(func(d): return d["name"])
	for d in escort.duplicate():
		if int(d["health"]) <= 0:
			escort.erase(d)
	var note := ""
	if not fallen.is_empty() and escort.is_empty() and Quests.stage(camp, DEFENCE) == Quests.Stage.ACTIVE:
		_resolve(camp, DEFENCE, ["failed", "lost"])
		note = "The last of the defenders is dead. There's no one left to bring back."
	return {"fallen": fallen, "note": note}


static func escort_text(camp) -> String:
	return " · ".join(PackedStringArray(state(camp)["escort"].map(func(d): return "%s %d/%d" % [d["name"], maxi(0, int(d["health"])), int(d["max"])])))


## The city moves on after its big objectives only (owner, 2026-12-02).
## Returns the new chapter's card, or "".
static func advance_chapter(camp) -> String:
	var past := state(camp)
	if past["chapter"] == 1 and Quests.stage(camp, ERRAND) == Quests.Stage.RESOLVED:
		past["chapter"] = 2
		return "Shouting at the far end of the square. Wounded defenders are carried past the fountain on doors and shutters; an orderly in Court colours clears a path to the Sanctuary. Something has come up through the outer ward. By evening there are tents where half the stalls stood."
	if past["chapter"] == 2 and Quests.stage(camp, DEFENCE) == Quests.Stage.RESOLVED and Quests.stage(camp, CLINIC) == Quests.Stage.RESOLVED:
		past["chapter"] = 3
		return "There are checkpoints on the square now. Orderlies lead grey-faced people in through the Sanctuary's side door, and come out without them."
	return ""


# --- The city map ------------------------------------------------------------------

## The city map's places, for the screen: each {id, title, text, action,
## enabled}. An empty action is a line to read, not a choice.
static func sites(camp, party) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var past := state(camp)
	var ch := chapter(camp)
	var gold: int = party.supplies.gold
	if Quests.has_flag(camp, DEFENCE, "rescued") and Quests.stage(camp, DEFENCE) != Quests.Stage.RESOLVED:
		out.append({"id": "", "title": "The girl outside the Sanctuary",
			"text": "The orderly won't let her in ahead of the defenders. Her mother looks at you.", "action": "", "enabled": false})
		out.append({"id": "triage:triage", "title": "", "text": "Let the triage stand: defenders first.", "action": "Let it stand", "enabled": true})
		out.append({"id": "triage:gave", "title": "", "text": "Give her your place: she's treated now, and the Sanctuary's gift for this mission goes to her.", "action": "Give your place", "enabled": true})
		out.append({"id": "triage:paid", "title": "", "text": "Pay the lodging house's healer to see to her the ordinary way. %d gold." % HEALER_PRICE, "action": "Pay · %dg" % HEALER_PRICE, "enabled": gold >= HEALER_PRICE})
	if past["revealed"]:  # H06: the first informed choice (2026-12-03)
		out.append({"id": "sanctuary", "title": "The Sanctuary",
			"text": "Amplified renewal: everything heals, old injuries too. You know where it comes from now. " + drawn_text(camp),
			"action": "Renew", "enabled": true})
		out.append({"id": "sanctuary_small", "title": "",
			"text": "The Keepers' small flow: half your health back, wounds and sickness end. Old injuries stay. Nobody else pays for it.",
			"action": "Small flow", "enabled": true})
	else:
		out.append({"id": "sanctuary", "title": "The Sanctuary",
			"text": ("The temple stands whole, its doors open. An attendant in pale linen takes your hands: rest here and everything heals, old injuries too. They ask nothing in return." if ch == 1
				else "Wounded defenders go in first now, on stretchers, past the queue. The attendant still finds you a bed: \"You fight for us.\" Everything heals, old injuries too."),
			"action": "Be treated", "enabled": true})
	if past["gift"]:
		out.append({"id": "", "title": "", "text": ("The attendant has something more to give: one of you can be made stronger, for good. (+%d maximum health)" % gift_size(camp))
			+ ((" " + drawn_text(camp)) if past["revealed"] else ""), "action": "", "enabled": false})
		for i in party.members.size():
			var hero: Companion = party.members[i]
			if hero.is_with_party() and hero.is_alive():
				out.append({"id": "gift:%d" % i, "title": "", "text": "%s (%d health)" % [hero.display_name, hero.effective_max_health()],
					"action": "Strengthen · +%d" % gift_size(camp), "enabled": true})
	out.append({"id": "lodging", "title": "The lodging house",
		"text": "A bed, a hot meal and a door that locks. A night's rest heals what a night can; old injuries stay. %d gold." % LODGING_PRICE,
		"action": "Rest · %dg" % LODGING_PRICE, "enabled": gold >= LODGING_PRICE})
	var square: String = {1: "Stalls under awnings, people haggling. The stallholder weighs your old coins and shrugs: gold is gold. ",
		2: "Tents fill half the square, and the stalls that are left sell what the watch doesn't need. "}.get(ch, "Checkpoints at every street. One stall is left, selling bread. ")
	if past["mother"]:
		square += {1: "By the fountain, the mother rocks her sleeping baby. ",
			2: "The mother from the Sanctuary carries water to the queue, the baby on her hip. "}.get(ch, "The mother sits by the fountain with the baby, watching the side door. ")
	var selling: int = STALL_OPEN.get(ch, 1)
	for i in selling:
		var item: SupplyItem = STALL[i]
		var price: int = maxi(1, item.price)
		out.append({"id": "buy:%d" % i, "title": "The Square" if i == 0 else "",
			"text": (square if i == 0 else "") + "%s (carrying %d)." % [item.display_name, party.supplies.count(item)],
			"action": "Buy · %dg" % price, "enabled": gold >= price and party.supplies.room_for(item) > 0})
	_mission_rows(camp, out)
	var ward_lost := Quests.has_flag(camp, DEFENCE, "failed")
	out.append({"id": "patrol", "title": "The barricade" if ward_lost else "The outer ward",
		"text": ("The outer ward is lost; the watch holds a barricade across the next street. They still need hands to clear what crawls up from below. Pay in supplies and thanks. (Repeatable; it doesn't move the story.)" if ward_lost
			else "The watch is short of hands. Walk the ward's cellars with them and clear out whatever crawled up from below. They pay in supplies and thanks. (Repeatable; it doesn't move the story.)"),
		"action": "Go on patrol", "enabled": true})
	if ch >= 3 and Quests.stage(camp, REAR) == Quests.Stage.RESOLVED:
		out.append({"id": "", "title": "What comes next",
			"text": "Treatment sites across the city have started failing together, and the Keepers are asking questions. (The story goes on from here in a later update.)",
			"action": "", "enabled": false})
	out.append({"id": "home", "title": "The archway",
		"text": "Back through the archway to the ruined temple, and your own time. The city will be here, just as you left it.",
		"action": "Cross home", "enabled": true})
	return out


## The story missions' rows: offered, under way, or how they ended.
static func _mission_rows(camp, out: Array[Dictionary]) -> void:
	var ch := chapter(camp)
	var one_try := " One attempt: climb back up before it's done and it's over."
	# H02: the lower ward's medicine (chapter 1).
	match Quests.stage(camp, ERRAND):
		Quests.Stage.UNKNOWN, Quests.Stage.OFFERED:
			out.append({"id": ERRAND, "title": "A healer from the lower ward",
				"text": "A collapse has shut the street to the lower ward, and its healer's medicine is stuck at the Sanctuary. She asks you to carry the crate through the under-streets, where things have started coming up from below." + one_try,
				"action": "Carry the medicine", "enabled": true})
		Quests.Stage.ACTIVE:
			out.append({"id": ERRAND, "title": "The medicine",
				"text": "The crate is in your pack. Carry it through the under-streets to the lower ward's door." + one_try,
				"action": "Go down", "enabled": true})
		Quests.Stage.RESOLVED:
			if ch <= 2:
				out.append({"id": "", "title": "The lower ward",
					"text": "The lower ward went without; people there won't meet your eye." if Quests.has_flag(camp, ERRAND, "failed") else "The lower ward has its medicine. Across the square, the healer raises a hand to you.",
					"action": "", "enabled": false})
	if ch >= 3:
		_rear_rows(camp, out)
	if ch < 2:
		return
	# H03: the outer ward's cut-off defenders.
	match Quests.stage(camp, DEFENCE):
		Quests.Stage.UNKNOWN, Quests.Stage.OFFERED:
			out.append({"id": DEFENCE, "title": "Sergeant Aulus of the watch",
				"text": "A cellar beyond the outer ward's barricade was cut off when the creatures came up. Two of his defenders are still alive down there, wounded. He can't spare men; can you bring them back?" + one_try,
				"action": "Bring them back", "enabled": true})
		Quests.Stage.ACTIVE:
			if not Quests.has_flag(camp, DEFENCE, "rescued"):
				out.append({"id": DEFENCE, "title": "Beyond the barricade",
					"text": "Find the cut-off defenders and walk them back to the stair. Keep them alive: they're wounded, and things will go for them." + one_try,
					"action": "Go down", "enabled": true})
		Quests.Stage.RESOLVED:
			var lines := {"triage": "The defenders you brought back are on the walls again. The girl's mother doesn't look at you.",
				"gave": "The defenders are back on the walls, and the girl you gave your place to runs errands for the watch.",
				"paid": "The defenders are back on the walls. The girl limps past the fountain with a stick, and waves."}
			out.append({"id": "", "title": "The outer ward",
				"text": "The outer ward fell. Nobody came back from beyond the barricade." if Quests.has_flag(camp, DEFENCE, "failed") else lines.get(state(camp)["ward"], ""),
				"action": "", "enabled": false})
	# H04: the public clinic.
	match Quests.stage(camp, CLINIC):
		Quests.Stage.UNKNOWN, Quests.Stage.OFFERED:
			out.append({"id": CLINIC, "title": "The Public Infirmary",
				"text": "Its healer runs a clinic for the poor wards on ordinary medicine: the Sanctuary's channels stop at the Court's districts. The pipe to her basins was capped long ago, in the waterworks below. Carry a bronze fitting down to the junction and open it. Things have been coming up the channels." + one_try,
				"action": "Take the fitting", "enabled": true})
		Quests.Stage.ACTIVE:
			out.append({"id": CLINIC, "title": "The clinic's fitting",
				"text": "Carry the bronze fitting down through the waterworks to the capped junction." + one_try,
				"action": "Go down", "enabled": true})
		Quests.Stage.RESOLVED:
			var text := "The clinic stays capped and poor. Its healer nods to you, and no more."
			if Quests.has_flag(camp, CLINIC, "connected"):
				text = "The clinic's basins run warm. Families from the poor wards queue at its door."
			elif Quests.has_flag(camp, CLINIC, "funded"):
				text = "The clinic is stocked with ordinary medicine, off the channels."
			out.append({"id": "", "title": "The Public Infirmary", "text": text, "action": "", "enabled": false})


## H05's rows: Livia asks after Decimus; the rear wing; how it ended.
static func _rear_rows(camp, out: Array[Dictionary]) -> void:
	var one_try := " One attempt: climb back up before it's done and it's over."
	var shown_way := Quests.has_flag(camp, CLINIC, "connected") or Quests.has_flag(camp, CLINIC, "funded")
	match Quests.stage(camp, REAR):
		Quests.Stage.UNKNOWN, Quests.Stage.OFFERED:
			out.append({"id": REAR, "title": "Livia at the last stall",
				"text": "Decimus went in through the Sanctuary's side door three days ago, to give, and hasn't come out. \"Find him. Just tell me he's well.\""
					+ (" The clinic's healer says her missing patients went the same way, and shows you where the service channel runs in beside her pipe." if shown_way else "") + one_try,
				"action": "Find Decimus", "enabled": true})
		Quests.Stage.ACTIVE:
			out.append({"id": REAR, "title": "Behind the Sanctuary",
				"text": "The rear service wing under the temple: find Decimus." + one_try,
				"action": "Go down", "enabled": true})
		Quests.Stage.RESOLVED:
			var court: String = state(camp)["court"]
			var text := "Decimus is still on the rolls. Livia keeps the stall, and watches the side door."
			if court == "exposed":
				text = "The ledger's pages are pasted up on the fountain. Decimus is still on the rolls; Livia keeps the stall."
			elif court == "hostile":
				text = "%s is free, and the Court's orderlies watch you across the square. Decimus is still on the rolls." % coerced(camp)
			elif court in ["bargained", "promised"]:
				text = "%s is free; the Court has your %s. Decimus is still on the rolls." % [coerced(camp), "gold" if court == "bargained" else "word"]
			out.append({"id": "", "title": "The side door", "text": text, "action": "", "enabled": false})


## Taking up a story mission, or going down for it. Returns {"said", "area"}:
## "area" set when the party goes down.
static func take_mission(camp, quest: String) -> Dictionary:
	if not MISSIONS.has(quest):
		return {"said": "", "area": ""}
	match Quests.stage(camp, quest):
		Quests.Stage.ACTIVE:
			if quest == DEFENCE and Quests.has_flag(camp, quest, "rescued"):
				return {"said": "", "area": ""}
			return {"said": "", "area": MISSIONS[quest]["area"]}
		Quests.Stage.RESOLVED:
			return {"said": "", "area": ""}
	if quest != ERRAND and chapter(camp) < (3 if quest == REAR else 2):
		return {"said": "", "area": ""}
	Quests.set_stage(camp, quest, Quests.Stage.ACTIVE)
	var said: String = {
		ERRAND: "The healer presses the crate into your arms: bandages, tinctures, bitter-moss. \"The stair down is by the fountain. Mind the cisterns.\" (New quest: Medicine for the Lower Ward.)",
		DEFENCE: "The sergeant marks the cellar on a scrap of slate. \"Tertia and Brennus. Both hurt. They'll slow you down, and anything down there will go for them first.\" (New quest: Beyond the Barricade.)",
		CLINIC: "The healer puts the fitting in your hands: heavy bronze, older than the clinic. \"The junction's under the infirmary. Open it, and the warm water comes to us too.\" (New quest: The Clinic's Water.)",
		REAR: "Livia gives you the key to the coal hatch behind the stall, which comes out beside the Sanctuary's service stair. \"He'll say he's fine. Look at him anyway.\" (New quest: Behind the Sanctuary.)",
	}[quest]
	return {"said": said, "area": ""}
