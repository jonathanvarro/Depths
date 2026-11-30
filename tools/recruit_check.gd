extends SceneTree
## Recruitment at the fire (#41), heroes staying with the nurse, a full wipe
## that continues at camp, and torches as the light (lantern is an upgrade).
## Args: tag ("desk" or "phone"), screenshot dir.

var fails := 0
var tag := "desk"
var S := ""
var main


func check(label: String, ok: bool, detail = "") -> void:
	if not ok: fails += 1
	print("PASS " if ok else "FAIL ", label, "  ", detail)


func _snap(name: String) -> void:
	for i in 4:
		await process_frame
	var image := root.get_texture().get_image()
	if image:  # none when run headless (no window): skip the picture
		image.save_png(S + "/recruit_" + tag + "_" + name + ".png")


func _press(node, label: String) -> bool:
	for b in node.find_children("*", "Button", true, false):
		if b.text.begins_with(label) and b.is_visible_in_tree() and not b.disabled:
			b.pressed.emit()
			return true
	return false


func _open(id: String) -> void:
	main._camp._close_activity()
	main._camp._buttons[id].pressed.emit()
	await process_frame


func _to_camp(ending: int) -> void:
	main._end_expedition(ending)
	await process_frame
	main._results.continue_pressed.emit()
	await create_timer(0.3).timeout


func _head_down() -> void:
	await _open("cave")
	_press(main._camp, "Head back down")
	await create_timer(0.2).timeout
	_press(main._preparation, "Enter the mine")
	await create_timer(0.3).timeout


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	tag = args[0]
	S = args[1]
	main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.floor_seed = 23
	main.simulate_phone_safe_area = tag == "phone"
	root.add_child(main)
	await create_timer(0.5).timeout
	var ps = main._party_state
	var mara: Companion = ps.members[0]
	check("Mara is the founder", mara.founder)
	await _to_camp(main.Expedition.Ending.RETURNED)

	# The fire: three recruits with a role, strength and weakness.
	var camp = main._camp_state
	check("three recruits by the fire", camp.candidates.size() == 3)
	check("each has a role, strength and weakness", camp.candidates.all(func(c): return c.role in ["Melee", "Scout", "Mage", "Fixer"] and c.strength != "" and c.weakness != "" and c.portrait != null))
	# A Fixer has only a placeholder silhouette until its faces arrive (#163).
	var faced: Array = camp.candidates.filter(func(c): return c.role != "Fixer")
	var sets: Array = faced.map(func(c): return c.portrait_set)
	check("each has an animated face from the roster, no two alike", sets.all(func(p): return p != null) and sets.all(func(p): return sets.count(p) == 1))
	check("names differ", camp.candidates.map(func(c): return c.display_name).size() == 3 and camp.candidates[0].display_name != camp.candidates[1].display_name)
	await _open("fire")
	await _snap("fire")
	var first: Companion = camp.candidates[0]
	check("invite the first", _press(main._camp, "Invite") and ps.members.size() == 2 and ps.members[1].display_name == first.display_name)
	check("they leave the fire", first not in camp.candidates)
	_press(main._camp, "Invite")
	check("a third joins; the party is full", ps.members.size() == 3 and not _press(main._camp, "Invite"))
	await _snap("full")
	check("Mara can't be dismissed", not camp.dismiss(ps, mara))
	# Dismiss: pick a member in the lineup first (owner, 2026-11-21).
	check("no Dismiss until someone is picked", not _press(main._camp, "Dismiss"))
	main._camp._place_chosen(ps.members[2], ps.members[2].row)
	await process_frame
	var sent: Companion = ps.members[2]
	check("dismiss sends one away", _press(main._camp, "Dismiss") and ps.members.size() == 2)
	# They wait by the fire with their gear until the party heads down or
	# rests (owner, 2026-11-24), and can be invited back meanwhile.
	check("...to wait by the fire, gear and all", sent in camp.candidates and sent.dismissed and sent.weapon != null)
	check("...and can be invited back", camp.hire(ps, sent) and not ps.members[-1].dismissed and ps.members[-1].display_name == sent.display_name and ps.members.size() == 3)
	camp.dismiss(ps, ps.members[-1])
	# On a camp of their own, so the rest of this check's camp is unchanged.
	var other_camp = load("res://scripts/camp_state.gd").new()
	var other_party = load("res://scripts/party_state.gd").new()
	other_party.add_member(load("res://data/companions/mara.tres"))
	other_camp.start(7, other_party)
	for leaving_by in ["heading down", "a night's rest"]:
		other_camp.hire(other_party, other_camp.candidates[0])
		var leaver_now: Companion = other_party.members[-1]
		other_camp.dismiss(other_party, leaver_now)
		if leaving_by == "heading down":
			other_camp.leave_behind(other_party)
			other_camp.rejoin(other_party)
		else:
			other_camp.rest(other_party)
		check("after %s, the dismissed move on" % leaving_by, leaver_now not in other_camp.candidates)

	# The lineup (owner, 2026-11-21): front and back rows, picked or dragged into.
	await _open("fire")
	var lineup := func(): return main._camp.find_children("*", "Button", true, false).filter(func(b): return b.tooltip_text.begins_with("Open place") or b.tooltip_text.contains(", front row") or b.tooltip_text.contains(", back row"))
	check("the lineup shows two rows of three places", lineup.call().size() == 6, lineup.call().size())
	var mover: Companion = ps.members[1]
	var other := "back" if mover.row == "front" else "front"
	main._camp._place_chosen(mover, mover.row)
	main._camp._place_chosen(null, other)
	check("a member picked and placed moves row", mover.row == other)
	var newcomer: Companion = camp.candidates[0]
	main._camp._drop_on_place({"recruit": newcomer}, null, "front")
	check("a recruit dragged to an open place joins in that row", ps.members.size() == 3 and ps.members[2].display_name == newcomer.display_name and ps.members[2].row == "front", [ps.members.size(), newcomer.display_name, ps.members.map(func(m): return [m.display_name, m.row])])
	await _snap("lineup")
	camp.candidates.append(load("res://scripts/recruits.gd").make(camp.rng))
	var waiter: Companion = camp.candidates[-1]
	var leaver: Companion = ps.members[2]
	main._camp._place_chosen(null, "front")  # nothing picked: nothing happens
	main._camp._picked_recruit = waiter
	main._camp._place_chosen(mara, mara.row)
	check("Mara can't be swapped out", mara in ps.members and waiter in camp.candidates)
	main._camp._place_chosen(leaver, leaver.row)
	check("picking a recruit, then a member, swaps them; the member waits by the fire", ps.members.size() == 3 and leaver not in ps.members and leaver in camp.candidates and ps.members[2].display_name == waiter.display_name and ps.members[2].row == leaver.row)
	camp.dismiss(ps, ps.members[2])

	# Any hero can take up carried gear; the Pack compares before and after (#67).
	var knife: Equipment = load("res://data/gear/plain_knife.tres")
	ps.supplies.gear.append(knife)
	main._pack.visible = true
	main._pack.refresh()
	var helper: Companion = ps.members[1]
	main._pack.select_hero(helper)
	main._pack.inspect_item(knife)
	main._camp.visible = false
	await _snap("pack_gear")
	main._camp.visible = true
	var pack_text := " | ".join(main._pack._list.find_children("*", "Label", true, false).map(func(l): return l.text))
	var comparison_hero: Companion = helper.duplicate()
	comparison_hero.weapon = knife
	var expected_span := comparison_hero.attack_range()
	var expected_damage := str(expected_span.x) if expected_span.x == expected_span.y else "%d–%d" % [expected_span.x,expected_span.y]
	# #273 (owner-approved): the knife's numbers for this hero under its name,
	# and what they hold now beneath.
	var stats: String = main._pack._detail_stats.text
	var held: String = main._pack._detail_comparison.text
	check("pack compares the knife for selected hero", main._pack._selected_hero == helper and stats.contains(expected_damage+" damage") and held.begins_with("Equipped: "), [stats, held])
	check("a recruit equips it", _press(main._pack._detail_actions, "Equip") and helper.weapon == knife)
	main._pack.refresh()
	main._pack.inspect_item(helper.weapon,true,"weapon")
	check("and can put it away again", _press(main._pack._detail_actions, "Take off") and helper.weapon == null and knife in ps.supplies.gear)
	ps.supplies.gear.erase(knife)
	main._pack.visible = false

	# A day passes: one leaves the fire, one arrives.
	var waiting: Array = camp.candidates.duplicate()
	camp.rest(ps)
	check("a new day: someone new by the fire", camp.candidates.size() == camp.candidate_count(ps) and camp.candidates.any(func(c): return c not in waiting), [waiting.size(), camp.candidates.size()])

	# Mara is treated; the recruit goes down alone and she rejoins later.
	mara.add_injury(load("res://data/injuries/deep_wound.tres"))
	camp.treat(mara)
	var recruit: Companion = ps.members[1]
	await _open("cave")
	var roster := " | ".join(main._camp._quartermaster_view.find_children("*", "Label", true, false).map(func(l): return l.text))  # Garran's desk (#296)
	check("roster: who goes, who stays and when", roster.contains("Going: %s" % recruit.display_name) and roster.contains("with the priest: Mara (2 nights)"), roster)
	await _head_down()
	check("Mara stays with the nurse", ps.members.size() == 1 and ps.members[0] == recruit and mara in camp.left_behind)
	await _to_camp(main.Expedition.Ending.RETURNED)
	check("she rejoins at camp", mara in ps.members and camp.left_behind.is_empty())

	# Combat roles: a defending Warden takes a quarter; a Brawler an extra point.
	var CS = load("res://scripts/combat_state.gd")
	var warden := Companion.new(); warden.guard_factor = 0.25
	var brawler := Companion.new(); brawler.toughness = -1
	var goblin: EnemyType = load("res://data/enemies/goblin.tres")
	var acc := goblin.accuracy
	goblin.accuracy = 1.0
	for pair in [[warden, true], [brawler, false]]:
		var p = load("res://scripts/party_state.gd").new()
		p.add_member(pair[0])
		var hero: Companion = p.members[0]
		hero.health = 20
		var c = CS.new(p, [goblin] as Array[EnemyType])
		if pair[1]: c.hero_defend(hero)
		c.foes[0].intent = CS.Intent.SWING
		var out: Dictionary = c.enemy_act(c.foes[0])
		var rolled: int = out["damage"]
		print("  %s took %d" % ["warden (defending)" if pair[1] else "brawler", rolled])
		if pair[1]:
			check("warden defending takes a quarter (2-4 -> 1)", rolled == 1)
		else:
			check("brawler takes an extra point (2-4 -> 3-5)", rolled >= 3 and rolled <= 5)
	goblin.accuracy = acc

	# A full wipe: everything carried is lost, the camp and stash remain.
	var ration: SupplyItem = load("res://data/items/ration.tres")
	camp.store(ps, ration)
	await _head_down()
	for hero: Companion in ps.members:
		hero.min_health = 0
		hero.change_health(-999)
	await create_timer(0.3).timeout
	if main._results.visible:
		main._results.continue_pressed.emit()
	else:
		await _to_camp(main.Expedition.Ending.WIPED)
	await create_timer(0.3).timeout
	check("after a wipe: the camp, not a restart", main._camp.visible and camp.day == 2)
	check("the fallen are gone; Mara, still with the nurse, survived", ps.members.size() == 1 and ps.members[0] == mara and camp.is_recovering(mara))
	check("everything carried is gone, lantern too - but the quartermaster's 3 torches", ps.supplies.items.all(func(i): return ps.supplies.count(i) == (3 if i == main.TORCH else 0)) and not ps.supplies.has_lantern)
	check("the stash survived", camp.stash.count(ration) == 1)
	await _open("cave")
	check("cave path: no one fit to go", not _press(main._camp, "Head back down"))
	await _snap("wiped")
	await _open("fire")
	_press(main._camp, "Invite")
	await _open("supplies")
	check("with nothing left, the free torches mean no loan is needed", not main._camp_state.needs_charity(ps) and ps.supplies.count(main.TORCH) == 3)
	await _head_down()
	check("a recruit goes down with a lit torch", ps.members.size() == 1 and ps.supplies.torch_lit() and main._depth == 1)
	print("fails=", fails)
	quit()
