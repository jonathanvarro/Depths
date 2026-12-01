extends RefCounted
## The Fungal Hollows' own pressure (#304, owner's choice "Glow and toll",
## 2026-11-28). Easier on light and nerves than other areas, with spores as
## the price:
##
## - Glow pockets: about a third of the Hollows' (and the Grove's) rooms hold
##   glowing caps that light the room. Standing in one counts as the party's
##   own light, like a lit wall lantern: the lantern burns nothing there and
##   nerves ease. The links between them stay dark. Only these rooms are real
##   light; other fungus is still mood only.
## - Calmer air: strain builds more slowly here (Challenges "calm").
## - Spore sickness: from eating calming caps or a burst puffball. A sick
##   hero loses a point of health every few steps for a while, never below
##   one. An antidote, a rest or the Mend prayer clears it. An Acolyte (Mage)
##   with the party knows the safer caps: what they eat sickens for half as
##   long.
##
## Static helpers only (no static variables: see #100). Numbers are first
## guesses, to tune in playtests.

const AREAS := ["hollows", "grove"]
## Share of the area's rooms that glow; at least this many on any floor.
const GLOW_SHARE := 0.34
const MIN_POCKETS := 2
## Spore sickness: a point of health every this many time units.
const SICK_EVERY := 10
## How long eating calming caps or a burst puffball sickens (time units).
const CAPS_SICKNESS := 60
const PUFFBALL_SICKNESS := 50
## An Acolyte with the party halves sickness from what's eaten or breathed.
const ACOLYTE_SHARE := 0.5


static func glows(area: String) -> bool:
	return area in AREAS


## Picks the glowing rooms of a new Hollows or Grove map, seeded, and keeps
## them in `marks["glow_pockets"]` (cell -> true) so saves keep them.
static func place_glow(map, seed_value: int) -> void:
	var rooms: Array = []
	var seen := {}
	for y in map.height:
		for x in map.width:
			var cell := Vector2i(x, y)
			if seen.has(cell) or not map._is_room_cell(cell):
				continue
			var room: Array = map.room_around(cell)
			for c in room:
				seen[c] = true
			if room.size() >= 4:
				rooms.append(room)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_value, "glow-pockets"])
	var count: int = mini(rooms.size(), maxi(MIN_POCKETS, roundi(rooms.size() * GLOW_SHARE)))
	var pockets := {}
	for i in count:
		var room: Array = rooms.pop_at(rng.randi_range(0, rooms.size() - 1))
		for c in room:
			pockets[c] = true
	map.marks["glow_pockets"] = pockets


static func in_glow(map, cell: Vector2i) -> bool:
	return map != null and map.marks.get("glow_pockets", {}).has(cell)


## The glowing rooms, each as a list of cells.
static func pockets(map) -> Array:
	var cells: Dictionary = map.marks.get("glow_pockets", {})
	var out: Array = []
	var seen := {}
	for c in cells:
		if seen.has(c):
			continue
		var room: Array = map.room_around(c).filter(func(r): return cells.has(r))
		if room.is_empty():
			room = [c]
		for r in room:
			seen[r] = true
		out.append(room)
	return out


## How long sickness lasts for `party` (an Acolyte halves it).
static func sickness_for(party, units: int) -> int:
	if party != null and party.living_members().any(func(h: Companion): return h.role == "Mage"):
		return roundi(units * ACOLYTE_SHARE)
	return units


## Makes `hero` spore sick for `units` (the longer of what they have and this).
static func sicken(hero: Companion, units: int) -> void:
	units = roundi(units * hero.boon_product("spore_sickness"))  # the spore veil (owner, 2026-11-29)
	if units <= 0:
		return
	hero.spore_sick = maxi(hero.spore_sick, units)
	hero.emit_changed()


static func cure(hero: Companion) -> bool:
	if hero.spore_sick <= 0:
		return false
	hero.spore_sick = 0
	hero.sick_clock = 0
	hero.emit_changed()
	return true


## One time unit of sickness. Returns true when it cost a point of health.
static func tick(hero: Companion) -> bool:
	if hero.spore_sick <= 0 or not hero.is_alive():
		return false
	hero.spore_sick -= 1
	hero.sick_clock += 1
	var hurt := false
	if hero.sick_clock >= SICK_EVERY:
		hero.sick_clock = 0
		if hero.health > 1:
			hero.change_health(-1)
			hurt = true
	if hero.spore_sick <= 0:
		hero.sick_clock = 0
		hero.emit_changed()
	return hurt
