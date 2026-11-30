extends SceneTree
## Resource/save regressions shared by either Hollows tuning choice.
const P := preload("res://scripts/party_state.gd")
const H := preload("res://scripts/hollows.gd")
const S := preload("res://scripts/supplies.gd")
const Save := preload("res://scripts/save_game.gd")
const Combat := preload("res://scripts/combat_state.gd")
const Recruits := preload("res://scripts/recruits.gd")
var failures: Array[String] = []
var checks := 0
var output := ""

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)

func party():
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var p = P.new()
	for role in ["Melee", "Scout"]:
		p.add_member(Recruits.make(rng, [], [], 1, role))
	return p

func _initialize() -> void:
	output = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	call_deferred("run")

func run() -> void:
	var chosen := output.path_join("private-state.dat")
	Save.set_save_path(chosen)
	check(Save.path() == chosen, "preloaded static setter keeps the explicitly chosen save")
	var save_script: Script = Save
	check(save_script.resource_path == "res://scripts/save_game.gd", "selecting a save never renames the Script resource")
	Save.set_continue_requested(true)
	check(Save.continue_requested(), "preloaded Continue request survives the setter")
	Save.set_continue_requested(false)
	Save.set_new_game_hero("hero-probe")
	check(Save.new_game_hero() == "hero-probe", "preloaded new hero selection survives the setter")
	Save.set_new_game_hero("")
	Save.set_skip_opening(true)
	check(Save.skip_opening(), "preloaded skip-opening request survives the setter")
	Save.set_skip_opening(false)
	var p = party()
	p.in_glow = true
	p.supplies.source = S.Source.TORCH
	p.supplies.torch_left = S.TORCH_BURN_TIME
	p.supplies.kindle(3)
	var hunger: int = p.members[0].hunger
	p.advance_time(8)
	check(p.supplies.glow_left == 0, "glow pocket does not freeze a finite prayer")
	check(p.supplies.torch_left == S.TORCH_BURN_TIME, "borrowed light saves torch fuel")
	check(p.time_elapsed == 8 and p.members[0].hunger == hunger + 8, "other clocks still advance")
	p.in_glow = false
	p.advance_time(1)
	check(p.supplies.torch_left == S.TORCH_BURN_TIME - 1, "fuel resumes after leaving")
	var a = party()
	var b = party()
	for group in [a, b]:
		group.members[0].health -= 8
		group.members[0].strain = 40
		group.members[0].add_effect_over_time("health", 6, 12)
		H.sicken(group.members[0], 32)
	a.advance_time(23)
	for i in 23:
		b.advance_time(1)
	check(a.members[0].health == b.members[0].health, "healing and toxin interleave independently of time batching")
	check(is_equal_approx(a.members[0].strain, b.members[0].strain), "batched and single steps apply equal wound/toxin strain")
	check(a.members[0].sick_clock == b.members[0].sick_clock and a.members[0].spore_sick == b.members[0].spore_sick, "time batching preserves toxin phase")
	check(is_equal_approx(a.supplies.oil, b.supplies.oil), "time batching preserves fuel")
	var antidote: SupplyItem = load("res://data/items/antidote.tres")
	p = party()
	p.supplies.add(antidote, 3)
	H.sicken(p.members[0], 40)
	var fight = Combat.new(p, [] as Array[EnemyType])
	check(not fight.any_venom() and fight.any_poison(), "combat offers antidote for fungal sickness without spider venom")
	check(fight._cure_venom(antidote) != "" and p.members[0].spore_sick == 0, "combat antidote cures fungal sickness")
	check(p.supplies.count(antidote) == 2, "combat fungal cure spends one antidote")
	var actor = fight.current_actor()
	H.sicken(actor, 40)
	fight._venom[actor] = 2
	fight._venom_damage[actor] = 2
	check(fight._cure_venom(antidote) != "" and actor.spore_sick == 0 and fight.venom_turns(actor) == 0, "one antidote clears both conditions on its patient")
	check(p.supplies.count(antidote) == 1 and not fight._venom_damage.has(actor), "mixed cure spends once and removes stale venom strength")
	check(fight._cure_venom(antidote) == "" and p.supplies.count(antidote) == 1, "no patient never consumes medicine")
	H.sicken(p.members[1], 43)
	p.members[1].sick_clock = 9
	Save.set_save_path(output.path_join("private-state.dat"))
	check(Save.write({"hero": Save.pack_value(p.members[1])}), "private file save succeeds")
	check(FileAccess.file_exists(chosen), "save is actually on disk at the selected private path")
	var restored: Companion = Save.unpack_value(Save.read().hero)
	check(restored.spore_sick == 43 and restored.sick_clock == 9, "real file reload keeps remaining toxin and next-tick phase")
	var hp: int = restored.health
	H.tick(restored)
	check(restored.health == hp - 1, "reload cannot postpone the next toxin tick")
	var legacy := Companion.new()
	Save.unpack_into(legacy, {"display_name": "Legacy"})
	check(legacy.spore_sick == 0 and legacy.sick_clock == 0, "legacy hero without condition fields loads cleanly")
	var report := {"complete": true, "checks": checks, "failures": failures}
	FileAccess.open(output.path_join("logic-validation.json"), FileAccess.WRITE).store_string(JSON.stringify(report, "\t"))
	print(JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)
