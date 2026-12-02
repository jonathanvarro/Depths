extends SceneTree
## Shoves, spiked walls and the ideas-list items (owner, 2026-12-01):
## brutes shove the party back (into rock or spikes), spiked walls cut and
## start a bleed, and the climbing spike, Bottled Echo, Gravewax and the
## Sin-eating prayer. Args: tag, screenshot dir.

const CombatState := preload("res://scripts/combat_state.gd")
const PartyState := preload("res://scripts/party_state.gd")
const Recruits := preload("res://scripts/recruits.gd")
const Spells := preload("res://scripts/spells.gd")
const Spikes := preload("res://scripts/spikes.gd")
const SupplyItem := preload("res://scripts/supply_item.gd")

var fails := 0
var rng := RandomNumberGenerator.new()


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func party_of(n: int):
	var party = PartyState.new()
	for i in n:
		party.add_member(Recruits.make(rng, [], [], 1, "Melee"))
	return party


func _initialize() -> void:
	var wax: SupplyItem = load("res://data/items/gravewax.tres")
	var echo: SupplyItem = load("res://data/items/bottled_echo.tres")
	var spike: SupplyItem = load("res://data/items/climbing_spike.tres")
	var dressing: SupplyItem = load("res://data/items/dressing.tres")
	var brute: EnemyType = load("res://data/enemies/goblin_brute.tres")
	var goblin: EnemyType = load("res://data/enemies/goblin.tres")

	# --- Bleeding -------------------------------------------------------------
	var party = party_of(2)
	var hero: Companion = party.members[0]
	var full := hero.health
	hero.start_bleeding(Spikes.BLEED_TIME)
	party.advance_time(Companion.BLEED_EVERY * 3)
	check("a bleeding wound costs health as time passes", hero.health == full - 3 and hero.bleeding, [full, hero.health])
	hero.health = 2
	hero.start_bleeding(400)
	party.advance_time(Companion.BLEED_EVERY * 5)
	check("...but never takes the last point", hero.health == 1)
	hero.health = full
	party.supplies.add(wax)
	check("gravewax is offered only to a bleeder", party.cannot_use_reason(wax, false, party.members[1]) != "" and party.cannot_use_reason(wax, false, hero) == "")
	party.use_item(wax, false, hero)
	var held := hero.health
	party.advance_time(40)
	check("gravewax holds the wound shut for a while", hero.health == held and hero.bleed_left > 0 and hero.waxed > 0, [held, hero.health, hero.waxed])
	party.supplies.add(dressing)
	party.use_item(dressing, false, hero)
	check("a dressing binds it: the bleeding stops", hero.bleed_left == 0 and not hero.bleeding)
	hero.start_bleeding(60)
	party.rest()
	check("a rest stops it too", hero.bleed_left == 0)
	hero.start_bleeding(60)
	hero.health -= 3
	Spells.mend(party, hero, party.members[1])
	check("and Mend", hero.bleed_left == 0)

	# --- Sin-eating ----------------------------------------------------------
	var acolyte: Companion = party.members[1]
	hero.strain = 50.0
	acolyte.strain = 0.0
	check("Sin-eating needs someone else strained", Spells.sin_bearer(party, hero) == null or Spells.sin_bearer(party, hero) == acolyte)
	var text := Spells.sin_eat(party, acolyte)
	check("Sin-eating moves strain onto the caster, none lost", is_equal_approx(hero.strain, 20.0) and acolyte.strain >= 29.0 and acolyte.strain <= 31.0, [hero.strain, acolyte.strain, text])
	check("...and is in the prayers' order, with a tome to find", "sin_eating" in Spells.ORDER and ResourceLoader.exists("res://data/items/tome_sin_eating.tres"))

	# --- The shove ------------------------------------------------------------
	party = party_of(2)
	var state = CombatState.new(party, [brute] as Array[EnemyType])
	var foe = state.foes[0]
	var seen := []
	for i in 6:
		state.plan(foe)
		seen.append(foe.intent)
		foe.turns += 1
	check("a goblin brute works a shove into its rhythm", CombatState.Intent.SHOVE in seen, seen)
	check("...and plain goblins don't", not goblin.shoves and brute.shoves)
	state.field = true
	state.party_cell = Vector2i(5, 5)
	state.facing = Vector2i.UP
	foe.cell = Vector2i(5, 4)
	foe.intent = CombatState.Intent.SHOVE
	foe.marked_cell = state.party_cell
	party.anchored = true
	var out: Dictionary = state._shove(foe)
	check("a hammered climbing spike holds against it", not out.has("shove") and out.get("anchored", false), out.get("text"))
	party.anchored = false
	var shoved := {}
	for i in 30:
		foe.marked_cell = state.party_cell
		out = state._shove(foe)
		if out.has("shove"):
			shoved = out
			break
	check("on the board a shove drives the party away from the foe", shoved.get("shove") == Vector2i(0, 1), shoved)
	foe.marked_cell = Vector2i(9, 9)
	out = state._shove(foe)
	check("stepping off the marked tile dodges it", out.get("dodged", false))
	var stage = CombatState.new(party, [brute] as Array[EnemyType])
	party.members[0].row = "front"
	party.members[1].row = "back"
	var thrown := false
	for i in 30:
		party.members[0].row = "front"
		party.members[0].health = party.members[0].effective_max_health()
		out = stage._shove(stage.foes[0])
		if out.get("hit", false) and out.get("target") == party.members[0]:
			thrown = party.members[0].row == "back"
			break
	check("on the stage a shove throws the front hero into the back row", thrown)
	party.supplies.add(spike)
	check("the climbing spike is for fights only", party.cannot_use_reason(spike, false) != "" and party.cannot_use_reason(spike, true) == "")
	party.use_item(spike, true)
	check("...hammered in, it's kept", party.anchored and party.supplies.count(spike) == 1)

	# --- Bottled Echo ------------------------------------------------------------
	var fled := 0
	var lured := 0
	for i in 40:
		var p2 = party_of(1)
		p2.supplies.add(echo)
		var s2 = CombatState.new(p2, [goblin] as Array[EnemyType])
		s2.rng.seed = i
		var o: Dictionary = s2.hero_throw_echo(p2.members[0], s2.foes[0], echo)
		fled += 1 if o["fled"] else 0
		lured += 1 if o["lure"] else 0
		if p2.supplies.count(echo) != 0:
			fails += 1
	check("a thrown echo scares a creature off on a hit, lures on a miss", fled > 0 and lured > 0 and fled > lured, [fled, lured])
	var held_ground := true
	for i in 20:
		var p3 = party_of(1)
		p3.supplies.add(echo)
		var s3 = CombatState.new(p3, [goblin] as Array[EnemyType])
		s3.steadfast = true
		if s3.hero_throw_echo(p3.members[0], s3.foes[0], echo)["fled"]:
			held_ground = false
	check("set fights' foes don't bolt from it", held_ground)
	var stock: Array = load("res://scripts/camp_state.gd").MERCHANT_STOCK
	check("the merchant sells gravewax, echoes and spikes", stock.has(wax) and stock.has(echo) and stock.has(spike))

	# --- In the game: spiked walls --------------------------------------------
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 1201
	root.add_child(main)
	await create_timer(0.5).timeout
	main._go_to_area("fortress", main.Arrival.FROM_ABOVE)
	var spikes: Dictionary = main._map.marks.get("spikes", {})
	check("the Goblin Fortress has spiked walls", spikes.size() >= 3 and spikes.size() <= Spikes.MOST, spikes.size())
	var cell: Vector2i = spikes.keys()[0] if not spikes.is_empty() else Vector2i.ZERO
	var dir: Vector2i = spikes[cell][0] if not spikes.is_empty() else Vector2i.UP
	check("...on real wall faces, with their props built", main._map.is_wall(cell + dir) and main._level.get_node_or_null("Spikes_%d_%d_%d_%d" % [cell.x, cell.y, dir.x, dir.y]) != null)
	main._party.place(main._map, cell)
	var lead: Companion = main._party_state.living_members()[0]
	for h in main._party_state.members:
		h.row = "front" if h == lead else "back"
	var before := lead.health
	main._on_party_bumped_wall(cell + dir)
	check("walking into them cuts the lead hero and starts a bleed", lead.health < before and lead.bleed_left > 0, [before, lead.health])
	lead.stop_bleeding()

	# A shove on the board: back a cell, still facing the foe; or onto spikes.
	var fstate = CombatState.new(main._party_state, [brute] as Array[EnemyType])
	fstate.field = true
	main._combat._state = fstate
	fstate.foes[0].cell = Vector2i(-50, -50)
	var open := Vector2i(-1, -1)
	var back := Vector2i.ZERO
	for c: Vector2i in main._map.walking_distances(cell):
		for d: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			if main._map.can_step(c, c + d) and not main._map.solid.has(c + d):
				open = c
				back = d
				break
		if open != Vector2i(-1, -1):
			break
	main._party.place(main._map, open)
	main._party.facing = 0
	main._shove_party(back)
	check("a shove moves the party back a cell, still facing the same way", main._party.cell == open + back and main._party.facing == 0, [open, main._party.cell, main._party.facing])
	main._party.place(main._map, cell)
	before = lead.health
	main._shove_party(dir)
	check("shoved into a spiked wall: cut, bleeding, not moved", main._party.cell == cell and lead.health < before and lead.bleed_left > 0)
	main._combat._state = null

	print("fails=", fails)
	quit()
