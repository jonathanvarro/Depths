extends SceneTree
## The Executioner's fight (owner playtest, 2026-12-02): wind-ups with their
## own answers (step left, right, back, or Brace), Shove onto spiked walls,
## the arena he won't leave, sidesteps and the wider red danger edge.
##   godot --headless --path . --script res://tools/execution_fight_check.gd [-- OUT_DIR]
## With OUT_DIR and a real display (tools/testing/background_godot.py), it
## also saves captures of a marked wind-up from where the party stands.

const CombatState := preload("res://scripts/combat_state.gd")
const PartyState := preload("res://scripts/party_state.gd")
const Recruits := preload("res://scripts/recruits.gd")

var checks := 0
var fails := 0
var rng := RandomNumberGenerator.new()


func check(label: String, ok: bool, detail = "") -> void:
	checks += 1
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func party_of(n: int):
	var party = PartyState.new()
	for i in n:
		party.add_member(Recruits.make(rng, [], [], 1, "Melee"))
	return party


## A fight on an open 9x9 floor: party at (4,4) facing up, the foe above it.
func board(type: EnemyType, walls := {}):
	var state = CombatState.new(party_of(2), [type] as Array[EnemyType])
	state.field = true
	state.party_cell = Vector2i(4, 4)
	state.facing = Vector2i.UP
	state.open_cell = func(c: Vector2i) -> bool: return c.x >= 0 and c.y >= 0 and c.x < 9 and c.y < 9 and not walls.has(c)
	state.foes[0].cell = Vector2i(4, 3)
	return state


func wind_up(state, kind_wanted := "") -> String:
	var foe = state.foes[0]
	for i in 60:
		foe.intent = CombatState.Intent.SWING  # a brute's swing leads to its heavy blow
		state.plan(foe)
		if kind_wanted == "" or foe.windup == kind_wanted:
			return foe.windup
	return foe.windup


func _initialize() -> void:
	call_deferred("run")


func run() -> void:
	var headsman: EnemyType = load("res://data/enemies/headsman.tres")
	var brute: EnemyType = load("res://data/enemies/goblin_brute.tres")
	var sure: EnemyType = headsman.duplicate()
	sure.accuracy = 1.0
	check("the Executioner winds up; an ordinary brute doesn't", headsman.windups and not brute.windups)

	# --- Wind-ups --------------------------------------------------------------
	var state = board(headsman)
	var foe = state.foes[0]
	var kinds := {}
	var repeats := 0
	var last := ""
	for i in 80:
		var k := wind_up(state)
		kinds[k] = true
		repeats += 1 if k == last else 0
		last = k
	check("all four wind-ups come up", kinds.size() == 4, kinds.keys())
	check("...never the same one twice running", repeats == 0, repeats)
	var left := Vector2i(3, 4)
	var right := Vector2i(5, 4)
	var back := Vector2i(4, 5)
	var answers := {"left": [left], "right": [right], "back": [back], "brace": []}
	for kind: String in answers:
		wind_up(state, kind)
		var marked: Array = foe.marked_cells()
		var safe: Array = answers[kind]
		var expected := [state.party_cell, left, right, back].filter(func(c): return c not in safe)
		check("%s: it sweeps every tile but the answer" % kind, foe.windup == kind and marked.size() == expected.size() and expected.all(func(c): return c in marked), [kind, marked])
		check("%s: its words say what to do" % kind, CombatState.intent_text(foe) == CombatState.WINDUPS[kind][0])
	var boxed = board(headsman, {left: true, right: true, back: true})
	var any := {}
	for i in 60:
		any[wind_up(boxed)] = true
	check("walls don't change his choice: positioning is the party's own risk", any.size() == 4, any.keys())

	# His sweep cuts his own side on the swept tiles.
	var crowd = CombatState.new(party_of(2), [sure, brute, brute] as Array[EnemyType])
	crowd.field = true
	crowd.party_cell = Vector2i(4, 4)
	crowd.facing = Vector2i.UP
	crowd.open_cell = func(c: Vector2i) -> bool: return true
	crowd.foes[0].cell = Vector2i(4, 3)
	crowd.foes[1].cell = Vector2i(3, 4)  # on the party's left
	crowd.foes[2].cell = Vector2i(5, 3)  # beside him: never swept
	wind_up(crowd, "back")
	crowd.party_cell = Vector2i(4, 5)  # the right answer
	var before_hp: int = crowd.foes[1].health
	var cut: Dictionary = crowd.enemy_act(crowd.foes[0])
	check("a goblin on a swept tile takes the blow", crowd.foes[1].health < before_hp and not cut.get("cleaved", []).is_empty(), cut.get("text"))
	check("...one off the swept tiles doesn't", crowd.foes[2].health == crowd.foes[2].type.max_health)
	check("...and the party that stepped clear is untouched", cut.get("dodged", false))

	# Landing: the answer is safe; anywhere else it lands.
	for kind: String in ["left", "right", "back"]:
		var s2 = board(sure)
		wind_up(s2, kind)
		s2.party_cell = answers[kind][0]
		check("%s: it's in reach even after the step" % kind, s2.foe_in_range(s2.foes[0]))
		var o: Dictionary = s2.enemy_act(s2.foes[0])
		check("%s: stepping the right way leaves it hitting stone" % kind, o.get("dodged", false) and not o.get("hit", false), o.get("text"))
		var s3 = board(sure)
		wind_up(s3, kind)
		var wrong: Vector2i = [left, right, back].filter(func(c): return c != answers[kind][0])[0]
		s3.party_cell = wrong
		o = s3.enemy_act(s3.foes[0])
		check("%s: stepping the wrong way still takes it" % kind, o.get("hit", false) and o.get("damage", 0) > 0, [wrong, o.get("text")])
	var s4 = board(sure)
	wind_up(s4, "brace")
	s4.unit_brace()
	var o4: Dictionary = s4.enemy_act(s4.foes[0])
	check("brace: a braced party turns the crash aside", not o4.get("hit", false) and o4.get("damage", 0) == 0, o4.get("text"))
	var s5 = board(sure)
	wind_up(s5, "back")
	s5.unit_brace()
	var o5: Dictionary = s5.enemy_act(s5.foes[0])
	check("back: bracing against a sweep only softens it", o5.get("hit", false) and o5.get("damage", 0) > 0, o5.get("damage"))

	# --- Shove ---------------------------------------------------------------
	var spiked_state = board(headsman)
	spiked_state.foes[0].cell = Vector2i(4, 1)
	spiked_state.party_cell = Vector2i(4, 2)
	spiked_state.open_cell = func(c: Vector2i) -> bool: return c.y >= 1 and c.x >= 0 and c.x < 9 and c.y < 9
	spiked_state.spiked = func(c: Vector2i, dir: Vector2i) -> bool: return c == Vector2i(4, 1) and dir == Vector2i.UP
	var boss = spiked_state.foes[0]
	boss.intent = CombatState.Intent.RECOVER
	var health: int = boss.health
	var shove: Dictionary = spiked_state.unit_shove(Vector2i.UP)
	check("a foe catching its breath always goes; onto spikes it's pinned", shove["pinned"] and boss.pinned == CombatState.PINNED_TURNS and boss.health == health - CombatState.SHOVE_SPIKE_DAMAGE, shove["text"])
	check("...its plan is to hang there, marking nothing", boss.intent == CombatState.Intent.PINNED and boss.marked_cells().is_empty())
	var hero: Companion = spiked_state.party.members[0]
	var hits_pinned := []
	for i in 12:
		var before: int = boss.health
		boss.health = 50
		var a: Dictionary = spiked_state.hero_attack(hero, boss)
		if a.get("hit", false): hits_pinned.append(a["damage"])
	var hit_states := []
	boss.pinned = 0
	for i in 12:
		boss.health = 50
		boss.intent = CombatState.Intent.SWING
		var a: Dictionary = spiked_state.hero_attack(hero, boss)
		if a.get("hit", false): hit_states.append(a["damage"])
	var mean := func(a: Array) -> float: return float(a.reduce(func(x, y): return x + y, 0)) / maxf(1, a.size())
	check("pinned, every blow lands twice as hard", not hits_pinned.is_empty() and mean.call(hits_pinned) > mean.call(hit_states) * 1.5, [hits_pinned, hit_states])
	boss.pinned = CombatState.PINNED_TURNS
	boss.intent = CombatState.Intent.PINNED
	spiked_state.enemy_act(boss)
	check("...it wrenches at the spikes", boss.pinned == 1 and boss.intent == CombatState.Intent.PINNED)
	spiked_state.enemy_act(boss)
	check("...then tears free and fights on", boss.pinned == 0 and boss.intent != CombatState.Intent.PINNED, CombatState.Intent.keys()[boss.intent])
	var open_state = board(headsman)
	open_state.foes[0].intent = CombatState.Intent.RECOVER
	shove = open_state.unit_shove()
	check("with open floor behind it, it staggers back a cell", shove["moved"] and open_state.foes[0].cell == Vector2i(4, 2) and shove["from"] == Vector2i(4, 3))
	var rock = board(headsman)
	rock.party_cell = Vector2i(4, 1)
	rock.foes[0].cell = Vector2i(4, 0)
	rock.foes[0].intent = CombatState.Intent.RECOVER
	shove = rock.unit_shove()
	check("against bare rock it only slams", not shove["moved"] and not shove["pinned"] and shove["damage"] == CombatState.SHOVE_ROCK_DAMAGE)
	var budged := 0
	for i in 400:
		var s6 = board(headsman)
		s6.rng.seed = i
		s6.foes[0].intent = CombatState.Intent.SWING
		budged += 1 if s6.unit_shove()["moved"] else 0
	check("set and ready, the Executioner rarely budges", budged > 50 and budged < 160, budged)
	var none = board(headsman)
	none.foes[0].cell = Vector2i(6, 6)
	check("no one there: nothing to shove", none.unit_shove(Vector2i.UP)["foe"] == null)
	var side = board(headsman)
	side.foes[0].cell = Vector2i(5, 4)
	side.foes[0].intent = CombatState.Intent.RECOVER
	shove = side.unit_shove(Vector2i.RIGHT)
	check("sidestepping into a foe shoves it sideways", shove["moved"] and side.foes[0].cell == Vector2i(6, 4))

	# --- Getting away ----------------------------------------------------------
	var two = CombatState.new(party_of(2), [headsman, brute] as Array[EnemyType])
	two.give_up(two.foes[0])
	check("fallen back to his post, he still stands for next time", two.standing().size() == 2 and two.survivors().size() == 1)

	# --- In the game ------------------------------------------------------------
	var out_dir: String = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else ""
	root.size = Vector2i(1278, 590)
	var main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 339
	root.add_child(main)
	await create_timer(0.5).timeout
	check("Q and E sidestep", InputMap.has_action("step_left") and InputMap.has_action("step_right"))
	var labels: Array = main._touch_pad.find_children("*", "Button", true, false).map(func(b): return b.text if b.text != "" else String(b.icon.resource_path).get_file())
	check("the pad has sidestep buttons", "step-left.svg" in labels and "step-right.svg" in labels, labels)
	main._go_to_area("execution", main.Arrival.FROM_ABOVE)
	await create_timer(0.5).timeout
	var map = main._map
	var boss_cell: Vector2i = map.marks.get("boss", Vector2i(-1, -1))
	var arena_spikes: int = map.marks.get("spikes", {}).keys().filter(func(c): return map._is_room_cell(c)).size()
	check("the arena has spiked walls to shove him onto", arena_spikes >= 6, arena_spikes)
	var fight = CombatState.new(main._party_state, [headsman, brute] as Array[EnemyType])
	main._party.place(map, boss_cell + Vector2i(0, 1))
	main._begin_field_fight(fight, boss_cell)
	check("the boss's fight is an arena fight", main._arena_fight)
	check("in the arena, he fights", not main._field_hold(fight.foes[0]))
	var outside := Vector2i(-1, -1)
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			if map.is_passable(c) and not map._is_room_cell(c) and outside == Vector2i(-1, -1):
				outside = c
	main._party.place(map, outside)
	check("out of the arena, he holds his ground", main._field_hold(fight.foes[0]))
	var gave := false
	for beat in main.ARENA_LEAVE:
		gave = main._field_lost(fight.foes[0])
	check("...and after a moment turns back to his post", gave)

	# The danger edge and the marked tiles.
	main._party.place(map, boss_cell + Vector2i(0, 1))
	main._party.facing = 0
	main._party.rotation.y = main._party._facing_to_yaw(0)
	fight.party_cell = main._party.cell
	fight.facing = Vector2i.UP
	fight.foes[0].cell = boss_cell
	fight.foes[1].cell = boss_cell + Vector2i(2, 0)
	wind_up(fight, "back")
	main._combat._state = fight
	main._draw_danger()
	check("every swept tile is marked red", main._danger_marks.size() == 3, main._danger_marks.size())
	check("standing on one, the screen's edge glows red", main._danger_edge is ColorRect and main._danger_edge.visible)
	if out_dir != "" and DisplayServer.get_name() != "headless":
		DirAccess.make_dir_recursive_absolute(out_dir)
		for f in 16: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out_dir.path_join("windup-back.png"))
		wind_up(fight, "brace")
		main._draw_danger()
		for f in 16: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out_dir.path_join("windup-brace.png"))
	main._draw_danger(true)
	main._combat._state = null
	main._end_field_fight()
	main._arena_fight = false
	# The real fight: walk up to him and let it start, then look at the panel.
	if out_dir != "" and DisplayServer.get_name() != "headless":
		main._party.place(map, boss_cell + Vector2i(0, 1))
		main._party.facing = 0
		main._party.rotation.y = main._party._facing_to_yaw(0)
		main._start_combat(boss_cell, map.fight_groups.get(boss_cell, [headsman]))
		for f in 90: await process_frame
		var live = main._combat._state
		check("walking into him starts the arena fight", live != null and main._arena_fight, live)
		if live:
			var boss_foe = live.foes[0]
			boss_foe.intent = CombatState.Intent.SWING
			live.plan(boss_foe)
			main._combat._update_intent_line()
			main._draw_danger()
		for f in 30: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out_dir.path_join("fight-panel.png"))
		if live:
			# Walk into whichever foe stands beside the party.
			var beside = live.foes[0]
			var front: Vector2i = main._party.cell + Vector2i.UP
			if live.living_foes().all(func(f): return f.cell != front) and map.is_passable(front):
				beside.cell = front  # he steps up to the party
				main._lift_field_foes()
			else:
				for f in live.living_foes():
					if absi(f.cell.x - main._party.cell.x) + absi(f.cell.y - main._party.cell.y) == 1:
						beside = f
			check("someone stands beside the party to shove", beside != null, [main._party.cell, live.foes.map(func(f): return f.cell)])
			if beside:
				beside.intent = CombatState.Intent.RECOVER  # off balance: it always goes
				var was: Vector2i = beside.cell
				var hp: int = beside.health
				var answer: String = main._party.step_check.call(was)
				for f in 90: await process_frame
				check("walking into a foe is a shove, the party's action", answer == "shove", answer)
				check("...and it moves it, pins it or slams it", beside.cell != was or beside.pinned > 0 or beside.health < hp, [was, beside.cell, beside.health, main._message_label.text])
	print("EXECUTION_FIGHT ", checks, " failures=", fails)
	quit(0 if fails == 0 else 1)
