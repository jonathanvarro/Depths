extends SceneTree
## The Fungal Hollows' "Glow and toll" (#304, owner 2026-11-28): glowing
## rooms that light the way and burn no oil, calmer air, spore sickness from
## calming caps and puffball traps, and its cures. Args: tag, screenshot dir.

const Hollows := preload("res://scripts/hollows.gd")
const Challenges := preload("res://scripts/challenges.gd")
const Recruits := preload("res://scripts/recruits.gd")
const SaveGame := preload("res://scripts/save_game.gd")
const Spells := preload("res://scripts/spells.gd")
const PartyState := preload("res://scripts/party_state.gd")

var fails := 0
var rng := RandomNumberGenerator.new()


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func party_of(roles: Array):
	var party = PartyState.new()
	for role in roles:
		party.add_member(Recruits.make(rng, [], [], 1, role))
	return party


func _snap(path: String) -> void:
	for i in 6:
		await process_frame
	var image := root.get_texture().get_image()
	if image:
		image.save_png(path)


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var shots: String = args[1] if args.size() > 1 else ""
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 3021
	root.add_child(main)
	await create_timer(0.3).timeout

	# Glowing rooms.
	var pocket_counts := []
	for s in 6:
		main._site_seed = 700 + s * 41
		main._floors.erase("hollows")
		main._go_to_area("hollows", main.Arrival.FROM_ABOVE)
		pocket_counts.append(Hollows.pockets(main._map).size())
	check("every Hollows floor has glowing rooms", pocket_counts.all(func(n): return n >= Hollows.MIN_POCKETS), pocket_counts)
	var map = main._map
	var pockets: Array = Hollows.pockets(map)
	var lights: Array = main._level.get_node("Dressing").get_children().filter(func(n): return n is OmniLight3D and n.get_meta("dressing_id", "") == "glow-pocket")
	check("...each with its own soft light", lights.size() == pockets.size(), [lights.size(), pockets.size()])
	var caps: Array = main._level.get_node("Dressing").get_children().filter(func(n): return not n is OmniLight3D and String(n.get_meta("dressing_id", "")).begins_with("glow-"))
	check("...and glowing caps along their walls", caps.size() >= pockets.size() and caps.all(func(n): return n.glow_enabled), caps.size())
	var all_rooms := 0
	var seen := {}
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			if map._is_room_cell(c) and not seen.has(c):
				for r in map.room_around(c): seen[r] = true
				all_rooms += 1
	check("...about a third of the rooms, not all", pockets.size() < all_rooms, [pockets.size(), all_rooms])
	main._floors.erase("damp")
	main._go_to_area("damp", main.Arrival.FROM_ABOVE)
	check("other areas have none", Hollows.pockets(main._map).is_empty())
	main._floors.erase("grove")
	main._go_to_area("grove", main.Arrival.FROM_ABOVE)
	check("the Grove glows too", not Hollows.pockets(main._map).is_empty())

	# In a glowing room: the room's light counts as the party's, and the
	# lantern burns nothing.
	main._go_to_area("hollows", main.Arrival.FROM_ABOVE)
	map = main._map
	var inside: Vector2i = Hollows.pockets(map)[0].filter(func(c): return not map.solid.has(c) and map.content_at(c) == 0)[0]
	var outside := Vector2i(-1, -1)
	for c in map.walking_distances(main._party.cell):
		if not Hollows.in_glow(map, c) and not map.solid.has(c) and map.content_at(c) == 0 and not main.WallLights.lights_cell(map, c, main._party_state.time_elapsed):
			outside = c
			break
	var supplies = main._party_state.supplies
	supplies.source = supplies.Source.LANTERN
	supplies.oil = 50.0
	supplies.torch_left = 0.0
	main._party.place(map, inside)
	main._update_lantern()
	var oil_before: float = supplies.oil
	main._party_state.advance_time(10)
	check("in a glowing room the lantern burns nothing", is_equal_approx(supplies.oil, oil_before), [oil_before, supplies.oil])
	check("...and it counts as the party's light", main._party.borrowed_light and main._party_state.near_light)
	main._party.place(map, outside)
	main._update_lantern()
	main._party_state.advance_time(10)
	check("outside one the lantern burns as usual", supplies.oil < oil_before, supplies.oil)
	check("...and the passages stay dark", not main._party.borrowed_light)

	# Calmer air.
	var soldiers = party_of(["Melee", "Melee"])
	soldiers.area = "hollows"
	soldiers.steady_members()
	check("the Hollows' air is calmer", Challenges.strain_factor("hollows") < 1.0 and soldiers.members[0].party_calm < 1.0, soldiers.members[0].party_calm)
	check("...and its arrival line says so", Challenges.hint("hollows").to_lower().contains("glow") and Challenges.hint("hollows").contains("sicken"))

	# Events: only in the Hollows and Grove.
	var events = main._room_events
	var found := {}
	for i in 400:
		for kind in [3, 4]:
			var e: RoomEvent = events.pick(kind, 3, "hollows")
			if e: found[e.title] = found.get(e.title, 0) + 1
	check("the Hollows have calming caps and puffballs", found.has("Calming caps") and found.has("Puffballs"), found)
	check("...and puffballs are the commonest trap there", found.keys().all(func(t): return t in ["Puffballs", "Calming caps"] or found[t] < found.get("Puffballs", 0)), found)
	var elsewhere := false
	for i in 300:
		for kind in [3, 4]:
			var e: RoomEvent = events.pick(kind, 3, "cavern")
			if e and e.title in ["Calming caps", "Puffballs"]: elsewhere = true
	check("...never elsewhere", not elsewhere)

	# Calming caps: calm for spores.
	var caps_event: RoomEvent = load("res://data/events/hollows_calming_caps.tres")
	var party = party_of(["Melee", "Scout"])
	for h in party.members: h.strain = 60.0
	var result: Dictionary = events.resolve(party, caps_event.choices[0])
	check("eating the caps calms everyone", party.members.all(func(h): return h.strain <= 31.0), party.members.map(func(h): return h.strain))
	check("...and makes them spore sick", party.members.all(func(h): return h.spore_sick == Hollows.CAPS_SICKNESS), party.members.map(func(h): return h.spore_sick))
	check("...which the result shows", result["changes"].any(func(c): return c["text"].contains("sick")))
	check("...warned before choosing", caps_event.choices[0].label.contains("sick"))
	var acolytes = party_of(["Melee", "Mage"])
	events.resolve(acolytes, caps_event.choices[0])
	check("an Acolyte knows the safer caps: half as long", acolytes.members.all(func(h): return h.spore_sick == roundi(Hollows.CAPS_SICKNESS * Hollows.ACOLYTE_SHARE)))

	# Sickness: health every few steps, never below one, then it passes.
	var sick: Companion = party.members[0]
	sick.health = sick.effective_max_health()
	var start: int = sick.health
	party.advance_time(Hollows.SICK_EVERY * 3)
	check("spore sickness costs health as they walk", sick.health == start - 3, [start, sick.health])
	sick.health = 1
	party.advance_time(Hollows.SICK_EVERY * 2)
	check("...never below one", sick.health == 1)
	party.advance_time(Hollows.CAPS_SICKNESS)
	check("...and passes in time", sick.spore_sick == 0)

	# Cures: antidote (out of a fight now), rest, Mend.
	var antidote: SupplyItem = load("res://data/items/antidote.tres")
	var cured = party_of(["Melee", "Mage"])
	cured.supplies.add(antidote, 2)
	check("an antidote isn't wasted when no one is sick", cured.cannot_use_reason(antidote) != "")
	Hollows.sicken(cured.members[0], 40)
	check("...but works on spore sickness outside a fight", cured.cannot_use_reason(antidote) == "" and cured.use_item(antidote) != "" and cured.members[0].spore_sick == 0)
	Hollows.sicken(cured.members[0], 40)
	cured.rest()
	check("a rest clears it", cured.members[0].spore_sick == 0)
	Hollows.sicken(cured.members[0], 40)
	cured.members[0].health -= 5
	Spells.mend(cured, cured.members[0], cured.members[1])
	check("so does Mend", cured.members[0].spore_sick == 0)

	# Puffballs: a burst sickens; a torch burns them safely.
	var puff: RoomEvent = load("res://data/events/trap_puffball.tres")
	var walker = party_of(["Melee"])
	var choice := EventChoice.new()
	choice.outcomes.assign([puff.sprung])
	events.resolve(walker, choice)
	check("a burst puffball makes the lead spore sick", walker.members[0].spore_sick == Hollows.PUFFBALL_SICKNESS)
	var torch: SupplyItem = load("res://data/items/torch.tres")
	var burner = party_of(["Melee"])
	burner.supplies.add(torch, 1)
	var burn: EventChoice = puff.choices[1]
	events.resolve(burner, burn)
	check("burning them costs a torch and nothing else", burn.requires == torch and burner.supplies.count(torch) == 0 and burner.members[0].spore_sick == 0)
	check("a careful step can still burst one", puff.choices[0].outcomes.any(func(o): return o.sickness > 0) and puff.choices[0].bypass)

	# Sick heroes' health can't be read (owner, 2026-11-29).
	var clouded = party_of(["Melee"])
	var hero: Companion = clouded.members[0]
	var card = load("res://scripts/party_card.gd").new()
	root.add_child(card)
	hero.health -= 4
	card.companion = hero
	card.refresh()
	var shown_well: String = card._health_text.text
	Hollows.sicken(hero, 30)
	card.refresh()
	check("a sick hero's health can't be read on their card", shown_well.contains("/") and card._health_text.text == "?" and card._bar.value == card._bar.max_value, [shown_well, card._health_text.text, card._bar.value])
	check("...nor at a threshold, the camp or in the Pack", hero.health_shown() == "?")
	Hollows.cure(hero)
	card.refresh()
	check("...and shows again once cured", card._health_text.text == "%d/%d" % [hero.health, hero.effective_max_health()])
	card.queue_free()

	# Saves keep it.
	var packed: Dictionary = SaveGame.pack_object(sick)
	check("saves keep spore sickness", packed.has("spore_sick") and packed.has("sick_clock"))
	check("...and the glowing rooms (map marks)", map.marks.has("glow_pockets"))

	if shots != "":
		main._party.place(map, inside)
		for f in 4:
			var ahead: Vector2i = inside + main._party.DIRECTIONS[f] * 2
			if Hollows.in_glow(map, ahead):
				main._party.facing = f
				main._party.rotation.y = -f * PI / 2.0
		main._update_lantern()
		await _snap("%s/hollows_glow_room.png" % shots)
		main._party.place(map, outside)
		main._update_lantern()
		await _snap("%s/hollows_dark_passage.png" % shots)
		Hollows.sicken(main._party_state.members[0], 30)
		main._refresh_cards()
		await _snap("%s/hollows_sick_card.png" % shots)
	print("fails=", fails)
	quit()
