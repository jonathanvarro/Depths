extends SceneTree
## The Fungal Hollows' own creatures (#320, owner 2026-11-30): the
## Shelfbound's one rise, the Fallen Explorer's spores, the Root Brute's
## rhythm, the Hollow Sentinel's sweep and brace, the Flower Knight in the
## Grove (shield, thrust, bloom), the Grove's taller roof, fairy lights and
## the rooted remains. Args: tag, screenshot dir.

const CombatState := preload("res://scripts/combat_state.gd")
const GearModel := preload("res://scripts/gear_model.gd")
const Recruits := preload("res://scripts/recruits.gd")
const PartyState := preload("res://scripts/party_state.gd")
const Areas := preload("res://scripts/areas.gd")
const Sounds := preload("res://scripts/sounds.gd")
const FoeView := preload("res://scripts/foe_view.gd")
const Bestiary := preload("res://scripts/bestiary.gd")

const SHELFBOUND := preload("res://data/enemies/shelfbound.tres")
const EXPLORER := preload("res://data/enemies/fallen_explorer.tres")
const ROOT_BRUTE := preload("res://data/enemies/root_brute.tres")
const SENTINEL := preload("res://data/enemies/hollow_sentinel.tres")
const KNIGHT := preload("res://data/enemies/flower_knight.tres")

var fails := 0
var rng := RandomNumberGenerator.new()


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


## A party of `roles`, each front-row hero armed with `weapon` (a base id).
func party_of(roles: Array, weapon := "iron_sword"):
	var party = PartyState.new()
	for role in roles:
		var hero: Companion = Recruits.make(rng, [], [], 3, role)
		hero.health = hero.effective_max_health()
		party.add_member(hero)
	for hero: Companion in party.members:
		var item: Equipment = GearModel.generate(rng, weapon)
		party.supplies.gear.append(item)
		party.equip(hero, item)
		hero.health = hero.effective_max_health()
	return party


func fight(party, types: Array) -> CombatState:
	var typed: Array[EnemyType] = []
	typed.assign(types)
	var state := CombatState.new(party, typed)
	state.rng.seed = 5
	return state


## Hits `foe` until `until` says stop (or 60 tries).
func hit_until(state: CombatState, hero: Companion, foe, until: Callable) -> Dictionary:
	var out := {}
	for i in 60:
		out = state.hero_attack(hero, foe)
		if until.call(out):
			break
	return out


func _snap(path: String) -> void:
	for i in 6:
		await process_frame
	var image := root.get_texture().get_image()
	if image:
		image.save_png(path)


func _initialize() -> void:
	rng.seed = 320
	for type: EnemyType in [SHELFBOUND, EXPLORER, ROOT_BRUTE, SENTINEL, KNIGHT]:
		var node: Node = type.model.instantiate()
		check("%s has its own 3D model" % type.display_name, type.model.resource_path.begins_with("res://art/enemies/hollows-grove-v1/") and FoeView.is_model(node))
		check("...and its own cries", Sounds.creature(type) != "deep" and Sounds.EFFECTS.has(Sounds.creature(type) + "_hurt") and Sounds.EFFECTS.has(Sounds.creature(type) + "_death"), Sounds.creature(type))
		node.free()
		var sprite: Node = type.scene.instantiate()
		var frames: SpriteFrames = FoeView.sprite_of(sprite).sprite_frames if FoeView.sprite_of(sprite) else null
		check("...and its own sprite fallback, rendered from its model", type.scene.resource_path.begins_with("res://art/enemies/hollows-grove-v1/sprites/") and frames != null and ["idle", "attack", "hurt", "defeated"].all(func(p): return frames.has_animation(p)))
		sprite.free()

	# The Shelfbound: down once, then up again - unless smashed or burned.
	var party = party_of(["Melee", "Scout"])
	var state := fight(party, [SHELFBOUND])
	var bones = state.foes[0]
	var hero: Companion = party.members[0]
	var out := hit_until(state, hero, bones, func(o): return o.get("downed", false) or o.get("killed", false))
	check("a Shelfbound brought down by a blade collapses instead of dying", out.get("downed", false) and bones.is_alive() and bones.health == 1 and bones.intent == CombatState.Intent.RISE, out.get("text", ""))
	state.enemy_act(bones)
	check("...and its cords drag it up with some of its health", not bones.downed and bones.health == ceili(bones.type.max_health * CombatState.RISE_SHARE), bones.health)
	out = hit_until(state, hero, bones, func(o): return o.get("downed", false) or o.get("killed", false))
	check("...only once: the next fall is for good", out.get("killed", false) and not bones.is_alive())
	state = fight(party, [SHELFBOUND])
	bones = state.foes[0]
	state.hero_attack(hero, bones)
	out = hit_until(state, hero, bones, func(o): return o.get("downed", false) or o.get("killed", false))
	state.hero_attack(hero, bones) if bones.downed else null
	check("...a blow while it lies there finishes it", not bones.is_alive())
	var mace_party = party_of(["Melee"], "light_mace")
	state = fight(mace_party, [SHELFBOUND])
	bones = state.foes[0]
	out = hit_until(state, mace_party.members[0], bones, func(o): return o.get("downed", false) or o.get("killed", false))
	check("...a blunt weapon smashes it for good", out.get("killed", false) and not out.get("downed", false))
	party.supplies.torch_left = 50.0
	party.supplies.source = party.supplies.Source.TORCH
	state = fight(party, [SHELFBOUND])
	bones = state.foes[0]
	bones.health = 2
	out = state.hero_throw_torch(hero, bones)
	check("...and fire burns it for good", out.get("killed", false) and not bones.is_alive(), out.get("text", ""))

	# The Fallen Explorer: struck up close, its spores.
	party = party_of(["Melee", "Scout"])
	hero = party.members[0]
	var bursts := 0
	for i in 40:
		state = fight(party, [EXPLORER])
		state.rng.seed = i
		hero.spore_sick = 0
		out = state.hero_attack(hero, state.foes[0])
		if out.get("spores", false):
			bursts += 1
			check("a Fallen Explorer's spores sicken the hero who struck it", hero.spore_sick == CombatState.SPORE_SICKNESS, hero.spore_sick) if bursts == 1 else null
	check("...about a third of the blows that land", bursts >= 5 and bursts <= 22, bursts)
	var spear_party = party_of(["Melee"], "boar_spear")
	var none := true
	for i in 30:
		state = fight(spear_party, [EXPLORER])
		state.rng.seed = i
		if state.hero_attack(spear_party.members[0], state.foes[0]).get("spores", false):
			none = false
	check("...a spear's length keeps you clear", none)

	# The Root Brute: the brute's rhythm, with its own slam.
	state = fight(party, [ROOT_BRUTE])
	var brute = state.foes[0]
	var seen := []
	for i in 3:
		seen.append(brute.intent)
		state.enemy_act(brute)
	check("a Root Brute swings, winds up, then recovers wide open", seen == [CombatState.Intent.SWING, CombatState.Intent.HEAVY, CombatState.Intent.RECOVER], seen)
	var model: Node = ROOT_BRUTE.model.instantiate()
	root.add_child(model)
	await process_frame
	check("...its model shows the wind-up and the slam", FoeView.model_pose(model, "wind-up") == "wind_up" and FoeView.model_pose(model, "heavy") == "slam")
	model.queue_free()

	# The Hollow Sentinel: sweep, sweep, brace.
	party = party_of(["Melee", "Melee", "Scout"])
	party.members[2].row = "back"
	state = fight(party, [SENTINEL])
	var sentinel = state.foes[0]
	sentinel.type = sentinel.type.duplicate()
	sentinel.type.accuracy = 1.0
	seen = []
	var swept := {}
	for i in 3:
		seen.append(sentinel.intent)
		out = state.enemy_act(sentinel)
		if i == 0:
			swept = out
	check("a Hollow Sentinel sweeps twice, then braces", seen == [CombatState.Intent.SWEEP, CombatState.Intent.SWEEP, CombatState.Intent.BRACE] and sentinel.shielded, seen)
	check("...its sweep catches the whole front row, not the back", swept.get("target") != null and swept.get("also", []).size() == 1 and party.members[2].health == party.members[2].effective_max_health(), swept.get("text", ""))

	# The Flower Knight.
	party = party_of(["Melee", "Melee", "Scout"])
	party.members[2].row = "back"
	state = fight(party, [KNIGHT])
	var knight = state.foes[0]
	hero = party.members[0]
	out = hit_until(state, hero, knight, func(o): return o["hit"])
	check("the Flower Knight raises its leaf shield once struck", knight.shielded)
	state.rng.seed = 9
	var halved: int = hit_until(state, party.members[1], knight, func(o): return o["hit"])["damage"]
	check("...which halves the next blow", halved <= 5, halved)
	check("...its thrust is for the back row", knight.intent == CombatState.Intent.THRUST and state.foe_can_reach(knight, party.members[2]))
	var targets := {}
	for i in 20:
		knight.intent = CombatState.Intent.THRUST
		targets[state._choose_target(knight)] = true
	check("...and finds it", targets.keys() == [party.members[2]], targets.keys().map(func(h): return h.display_name))
	knight.health = knight.type.max_health / 2
	state.plan(knight)
	check("at half health its flower opens", knight.intent == CombatState.Intent.BLOOM)
	state.enemy_act(knight)
	check("...and the pollen sickens everyone (health hidden)", party.living_members().all(func(h): return h.spore_sick > 0 and h.health_hidden()), party.living_members().map(func(h): return h.spore_sick))
	check("...once", knight.bloomed and knight.intent != CombatState.Intent.BLOOM)

	# The Grove and the Hollows in the game.
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	root.add_child(main)
	await create_timer(0.3).timeout
	check("the Grove's boss is the Flower Knight, with two Shelfbound", load(Areas.LAIRS["heartrot"]["boss"]) == KNIGHT and Areas.LAIRS["heartrot"]["followers"].all(func(p): return load(p) == SHELFBOUND))
	var pool: Array = main.encounter_pool("hollows", 3)
	check("the Hollows' fights are mostly their own creatures, never goblins", pool.all(func(g): return not g.any(func(t): return t.display_name.begins_with("Goblin"))) and pool.filter(func(g): return g.any(func(t): return t in [SHELFBOUND, EXPLORER, ROOT_BRUTE, SENTINEL])).size() * 2 > pool.size())
	main._floors.erase("grove")
	main._go_to_area("grove", main.Arrival.FROM_ABOVE)
	check("the Grove holds the Knight", main._map.fight_groups.get(main._map.marks.get("boss"), [null])[0] == KNIGHT)
	var knight_node: Node3D = KNIGHT.model.instantiate()
	root.add_child(knight_node)
	check("...under a roof high enough for him", main._level.wall_height >= 3.2 and FoeView.height(knight_node) < main._level.wall_height - 0.2, [main._level.wall_height, FoeView.height(knight_node)])
	knight_node.queue_free()
	check("...and the Grove's other fights are the Hollows'", main._groups_depth() == "hollows")
	var remains := 0
	for s in 4:
		main._site_seed = 900 + s * 37
		main._floors.erase("hollows")
		main._go_to_area("hollows", main.Arrival.FROM_ABOVE)
		check("the Hollows keep the normal roof", main._level.wall_height == main.WALL_HEIGHT) if s == 0 else null
		remains += main._level.get_node("Dressing").get_children().filter(func(n): return String(n.get_meta("dressing_id", "")) in ["seated-husk", "cloak-helmet-mound", "buried-ribs"]).size()
	check("rooted remains lie in the Hollows' rooms", remains >= 4, remains)
	var life = main._ambience.mine_life if main._ambience else null
	check("fairy lights are allowed in the Hollows", life != null and life.allowed(), life)
	if life and life.allowed():
		life.clear()
		var shown: bool = life.show_effect("fairy")
		check("...one drifts and vanishes, with no light of its own", shown and life._actor != null and life._actor.find_children("*", "Light3D", true, false).is_empty())
		for i in 10:
			life._elapsed = life._duration * i / 10.0
			life.animate()
		life.clear()
	check("the bestiary shows the Hollows' own pictures", Bestiary.thumbnail(main._camp_state, "Shelfbound") != null)
	var args := OS.get_cmdline_user_args()
	if args.size() > 1 and args[1] != "":
		# A picture for review: the Knight and two Shelfbound under the Grove's roof.
		main._floors.erase("grove")
		main._go_to_area("grove", main.Arrival.FROM_ABOVE)
		main._start_combat(main._party.cell, [KNIGHT, SHELFBOUND, SHELFBOUND] as Array[EnemyType])
		await create_timer(2.0).timeout
		await _snap(args[1] + "/grove_knight.png")
	print("fails=", fails)
	quit()
