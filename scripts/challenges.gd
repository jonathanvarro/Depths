extends RefCounted
## Areas as challenge families (#305, owner 2026-11-26). Each area leans on
## a kind of problem, so the party you build at the fire suits some areas
## better than others. No area ever needs a class: every obstacle has a
## cheap or safe way for the right class and a costlier way (time, light,
## health, nerves) for the rest.
##
## First pass ("build order" in DESIGN.md): the existing obstacles weighted
## by area. Class- and formation-specific challenges come later.
##
## - Abandoned Mines: rubble (a Sapper clears it free).
## - Damp Caves: traps, shut passages and deep water (a Scout spots traps and
##   finds the shallows: wading costs half the nerves and no time).
## - Cavern / Goblin Fortress / Execution Halls: fights and patrols (Soldier).
## - Jail: locks and cells (Sapper).
## - Fungal Hollows / Grove (#304, "Glow and toll"): few wall lights but
##   glowing rooms that light the way, calmer air, and spores that sicken
##   (puffball traps, calming caps); an Acolyte knows the safer caps
##   (hollows.gd).
## - Drowned Galleries / Black Reservoir: water, traps, gates (Sapper and Scout).
##
## Static helpers only (no static variables: see #100). Numbers are first
## guesses, to tune in playtests.

## Per area:
## - leans: the classes (role ids: Melee, Scout, Fixer = Sapper, Mage =
##   Acolyte) the area favours.
## - hint: the arrival card's line about the area's character.
## - content: added to the floor generator's room-content weights.
## - blocked / closed: rubble and shut-passage chances per doorway (the
##   generator's defaults when absent).
## - puzzles: Puzzles.place chances (its defaults when absent).
## - lights: how many of the usual wall lights the area keeps.
## - calm: strain gains are scaled by this (below 1: the air is easier).
## - wander: wandering packs' quiet spell on arrival is scaled by this.
const AREAS := {
	"mines": {"leans": ["Fixer"], "hint": "Rubble and old workings: Sapper ground.",
		"blocked": 0.24},  # puzzle odds stay usual: floor 1 holds the first story site
	"damp": {"leans": ["Scout"], "hint": "Deep water, hidden traps and shut passages: Scout ground.",
		"content": {"T": 2}, "closed": 0.42},
	"cavern": {"leans": ["Melee"], "hint": "Open halls and packs on the move: Soldier ground.",
		"content": {"E": 2, "T": -1}, "blocked": 0.04, "wander": 0.6},
	"fortress": {"leans": ["Melee"], "hint": "Gates, guards and the goblins' hall: Soldier ground.",
		"content": {"E": 1}},
	"jail": {"leans": ["Fixer"], "hint": "Locks, cells and keys: Sapper ground.",
		"closed": 0.45},
	"execution": {"leans": ["Melee"], "hint": "One brute and its guards: Soldier ground."},
	"hollows": {"leans": ["Mage"], "hint": "Glowing caps light some rooms and the air is calm, but spores sicken: an Acolyte knows the safer caps.",
		"calm": 0.85, "lights": 0.4, "content": {"T": 2}},
	"grove": {"leans": ["Mage"], "hint": "Glowing rot and thick spores: an Acolyte knows the safer caps.",
		"calm": 0.9, "lights": 0.0},
	# The Court's Undercroft (owner, 2026-12-02): built to bleed intruders, and
	# what lives there smells it.
	"undercroft": {"leans": ["Fixer"], "hint": "Blades in the floor, spiked walls and things that smell blood: Sapper ground. Bind every wound.",
		"content": {"T": 3}, "closed": 0.4},
	# The past city's missions (2026-12-02): short floors ("rooms": the
	# generator's room cap), lit like a lived-in place.
	"past": {"leans": ["Mage"], "hint": "The living city: safe ground. The Sanctuary's attendants greet an Acolyte as one of their own.", "rooms": 6},
	"past_cellars": {"leans": ["Scout"], "hint": "Cellars and cisterns under the streets, and things come up from below: Scout ground.", "rooms": 5, "lights": 1.0},
	"past_ward": {"leans": ["Melee"], "hint": "The ward's cellars, with the watch: Soldier ground.", "rooms": 5, "lights": 1.0, "content": {"E": 2}},
	"past_breach": {"leans": ["Melee"], "hint": "Cellars beyond the barricade, with wounded to bring back: Soldier ground.", "rooms": 5, "content": {"E": 1}},
	"past_clinic": {"leans": ["Scout"], "hint": "Channels and cisterns under the infirmary, and things come up them: Scout ground.", "rooms": 5, "lights": 1.0},
	"past_rear_wing": {"leans": ["Mage"], "hint": "The Sanctuary's rear wing, kept by the Court: an Acolyte is let through where others are stopped.", "rooms": 5, "lights": 1.0},
	"city": {"leans": ["Scout"], "hint": "Streets that all look alike, fallen lanes and shut houses: Scout ground.",
		"blocked": 0.14, "lights": 0.3},
	"galleries": {"leans": ["Fixer", "Scout"], "hint": "Floods, sluices and gates: Sapper and Scout ground.",
		"content": {"T": 1}, "puzzles": {"oneway": 0.6, "key": 0.5, "lever": 0.8}},
	"reservoir": {"leans": ["Fixer", "Scout"], "hint": "Black water and old gates: Sapper and Scout ground.",
		"content": {"T": 1}, "puzzles": {"oneway": 0.6, "key": 0.5, "lever": 0.8}},
}

## Class names for players (classes.gd's NAMES; kept here so this stays a
## plain table).
const CLASS_NAMES := {"Melee": "Soldier", "Scout": "Scout", "Fixer": "Sapper", "Mage": "Acolyte"}

## A Scout in the party finds the shallows: wading costs this much of the
## usual nerves, and no extra time (the time is rounded down).
const SCOUT_WADE := 0.5


static func info(area: String) -> Dictionary:
	return AREAS.get(area, {})


static func leans(area: String) -> Array:
	return info(area).get("leans", [])


static func hint(area: String) -> String:
	return info(area).get("hint", "")


## The room-content weights for `area`, from the generator's `base`.
static func content_weights(area: String, base: Dictionary) -> Dictionary:
	var out := base.duplicate()
	var bias: Dictionary = info(area).get("content", {})
	for symbol in bias:
		out[symbol] = maxi(0, int(out.get(symbol, 0)) + int(bias[symbol]))
	return out


static func blocked_chance(area: String, default: float) -> float:
	return info(area).get("blocked", default)


static func closed_chance(area: String, default: float) -> float:
	return info(area).get("closed", default)


static func puzzle_chances(area: String, default: Dictionary) -> Dictionary:
	return info(area).get("puzzles", default)


static func light_share(area: String) -> float:
	return info(area).get("lights", 1.0)


static func wander_pace(area: String) -> float:
	return info(area).get("wander", 1.0)


## Strain is scaled by this in `area`: calmer air (the Hollows, #304).
static func strain_factor(area: String, _party = null) -> float:
	return info(area).get("calm", 1.0)


## Wading costs this share of the usual time and nerves for `party`.
static func wade_share(party) -> float:
	if party != null and party.living_members().any(func(h: Companion): return h.role == "Scout"):
		return SCOUT_WADE
	return 1.0


## The arrival card: "Damp Caves · Deep water ...: Scout ground." plus, if
## the party has none of the classes it leans on, a warning.
static func arrival_line(area: String, party) -> String:
	var line := hint(area)
	if line == "":
		return ""
	var wanted := leans(area)
	if party != null and not wanted.is_empty() and not party.living_members().any(func(h: Companion): return h.role in wanted):
		line += " You have no %s with you: it will cost you." % " or ".join(wanted.map(func(r): return CLASS_NAMES.get(r, r)))
	return line


## The areas in `seen` (ids) that favour a class among `heroes`, in AREAS
## order: for the fire and the preparation screen.
static func suited(heroes: Array, seen: Dictionary) -> Array[String]:
	var roles := {}
	for hero: Companion in heroes:
		roles[hero.role] = true
	var out: Array[String] = []
	for area: String in AREAS:
		if seen.has(area) and leans(area).any(func(r): return roles.has(r)):
			out.append(area)
	return out
