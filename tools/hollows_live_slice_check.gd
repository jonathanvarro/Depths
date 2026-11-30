extends SceneTree
## Actual Main checks on a private desktop/profile. No owner save is read.
const H := preload("res://scripts/hollows.gd")
const Save := preload("res://scripts/save_game.gd")
const S := preload("res://scripts/supplies.gd")
const Combat := preload("res://scripts/combat_state.gd")
var main
var output: String
var checks := 0
var failures: Array[String] = []
var captures: Array[String] = []

func _initialize() -> void:
	output = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	Save.set_save_path(output.path_join("private-live.dat"))
	print("FIXTURE_PATH ", Save.path())
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures.append(label)
		push_error(label)

func settle(n := 8) -> void:
	for i in n:
		await process_frame

func shot(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await settle()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(name + ".png"))
	captures.append(name + ".png")

func press_event(prefix: String) -> void:
	for child in main._event_screen._buttons.get_children():
		if child is Button and child.text.begins_with(prefix) and not child.is_queued_for_deletion():
			child.pressed.emit()
			await settle()
			return
	check(false, "event button exists: " + prefix)

func run() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.wandering = false
	main.floor_seed = 3021
	root.add_child(main)
	await settle(16)
	main._hints_done["glow_pocket"] = true
	main._go_to_area("hollows", main.Arrival.FROM_ABOVE)
	await settle()
	main._camp.hide()
	main._preparation.hide()
	if main._hint_box.visible:
		main._finish_hint()
	var map = main._map
	var inside := Vector2i(-1, -1)
	var outside := Vector2i(-1, -1)
	for cell: Vector2i in map.marks.glow_pockets:
		if map.solid.has(cell):
			continue
		for side in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = cell + side
			if map.can_step(cell, next) and not H.in_glow(map, next) and not main.WallLights.lights_cell(map, next, main._party_state.time_elapsed):
				inside = cell
				outside = next
				break
		if inside != Vector2i(-1, -1):
			break
	check(inside != Vector2i(-1, -1), "real generated pocket has an ordinary dark boundary")
	if inside == Vector2i(-1, -1):
		finish()
		return
	# Keep the two movement-fixture cells free of interactions/fights.
	map.encounter_zones.clear()
	main._groups.clear()
	for cell in [inside, outside]:
		map.contents.erase(cell)
		map.events.erase(cell)
	var p = main._party_state
	p.supplies.source = S.Source.LANTERN
	p.supplies.oil = 0
	main._party.place(map, inside)
	main._update_lantern()
	check(p.in_glow and main._party.lit, "ambient light works with no carried oil")
	check(p.effective_light_band() > S.Light.OUT and p.supplies.light_band() == S.Light.OUT, "effective visibility remains separate from empty reserves")
	check(not main._minimap.dark and not main._full_map_view.dark, "both maps agree with useful ambient light")
	main._tactical._main = main
	check(main._tactical.light_band() == p.effective_light_band(), "tactical view uses the shared light result")
	var fight = Combat.new(p, [] as Array[EnemyType])
	var hero: Companion = p.members[0]
	hero.strain = 0
	var ambient_chance: float = fight.hero_hit_chance(hero)
	main._party.place(map, outside)
	main._update_lantern()
	var dark_chance: float = fight.hero_hit_chance(hero)
	check(ambient_chance > dark_chance, "combat accuracy benefits from real fungal light")
	check(not p.in_glow and p.effective_light_band() == S.Light.OUT and not main._party.lit, "leaving the pocket restores actual darkness")
	# A field-combat movement callback must update spatial light too.
	fight.field = true
	main._combat._state = fight
	main._in_combat = true
	main._party.cell = inside
	main._on_party_moved(inside, main._party.facing)
	check(p.in_glow, "field movement updates borrowed light on entry")
	main._party.cell = outside
	main._on_party_moved(outside, main._party.facing)
	check(not p.in_glow, "field movement updates borrowed light on departure")
	main._in_combat = false
	main._combat._state = null
	p.supplies.oil = 50
	main._party.place(map, outside)
	main._update_lantern()
	var oil_before: float = p.supplies.oil
	main._party.locked = false
	main._party.panic_chance = 0
	main._party._try_step(inside - outside)
	while main._party._busy:
		await process_frame
	check(main._party.cell == inside and is_equal_approx(oil_before, p.supplies.oil), "real step enters pocket before charging its time/fuel")
	main._party.locked = false
	main._party._try_step(outside - inside)
	while main._party._busy:
		await process_frame
	check(main._party.cell == outside and p.supplies.oil < oil_before, "real step charges ordinary fuel after leaving")
	main._party.place(map, inside)
	main._update_lantern()
	p.supplies.kindle(2)
	p.advance_time(3)
	check(p.supplies.glow_left == 0 and p.in_glow, "finite prayer expires inside an actual light pocket")
	main._message_label.text = "Ambient light test"
	main._on_light_band_changed(S.Light.OUT)
	check(main._message_label.text == "Ambient light test", "empty carried reserves do not announce false darkness in a light pocket")
	H.sicken(hero, 43)
	hero.sick_clock = 9
	main._active_cell = Vector2i(-1, -1)
	main._save_now()
	var saved: Dictionary = Save.read()
	check(saved.area == "hollows", "actual Main file records the current area")
	var before: Dictionary = map.marks.glow_pockets.duplicate()
	main._restore(saved)
	await settle(12)
	check(main._map.marks.glow_pockets == before, "actual Main restore retains useful light coverage")
	check(main._party_state.members[0].spore_sick == 43 and main._party_state.members[0].sick_clock == 9, "actual Main restore keeps poison amount and phase")
	check(main._party_state.in_glow and main._party.borrowed_light, "actual Main restore recomputes spatial light")
	main._go_to_area("damp", main.Arrival.FROM_BELOW, "hollows")
	await settle()
	check(main._party_state.members[0].spore_sick == 43 and main._party_state.members[0].sick_clock == 9, "returning to Damp Caves does not erase sickness")
	check(not main._party_state.in_glow, "Damp Caves do not inherit a stale fungal fuel saving")
	main._go_to_area("hollows", main.Arrival.FROM_ABOVE)
	await settle()
	check(main._map.marks.glow_pockets == before and main._party_state.members[0].spore_sick == 43, "paired return keeps the same Hollows and sickness")
	# A cached old map with no coverage is never silently regenerated.
	main._map.marks.erase("glow_pockets")
	main._save_now()
	main._restore(Save.read())
	await settle(12)
	check(not main._map.marks.has("glow_pockets") and not main._party_state.in_glow, "legacy cached floor retains its existing layout without new pockets")
	main._map.marks["glow_pockets"] = before
	main._party.place(main._map, inside)
	main._update_lantern()
	map = main._map
	p = main._party_state
	hero = p.members[0]
	# An explicit private review fixture exercises the real event UI. It
	# does not change live floor generation or replace a player's events.
	map.contents[inside] = main.DungeonMap.Content.STRANGE_OBJECT
	map.events[inside] = load("res://data/events/hollows_calming_caps.tres")
	main._create_room_prop(inside, map.events[inside])
	for h: Companion in p.members:
		H.cure(h)
		h.strain = 60
	map.enter(inside)
	main.call_deferred("_run_event", inside)
	await settle()
	await press_event("Leave it")
	check(not map.triggered.has(inside) and hero.spore_sick == 0, "leaving the calming caps spends no dose or sickness")
	map.enter(inside)
	main.call_deferred("_run_event", inside)
	await settle()
	check(main._event_screen.visible, "actual calming encounter opens")
	await shot("calming-choice")
	await press_event("Eat the caps")
	check(p.members.all(func(h): return h.spore_sick == H.CAPS_SICKNESS and h.strain < 31), "real raw dose gives the chosen party relief and sickness")
	await press_event("Continue")
	check(map.triggered.has(inside), "calming caps are spent after the real UI resolves")
	check(hero.health_shown() == "?", "chosen spore sickness hides current health")
	main._save_now()
	var fixture := Save.read()
	check(Save.write(fixture), "review save contains finite event aftermath")
	main._restore(fixture)
	await settle(12)
	check(main._map.triggered.has(inside), "file reload cannot duplicate the consumed calming dose")
	p = main._party_state
	hero = p.members[0]
	var antidote: SupplyItem = load("res://data/items/antidote.tres")
	p.supplies.add(antidote, 2)
	check(p.use_item(antidote, false, hero) != "" and not hero.health_hidden(), "actual selected outside-combat antidote restores health readability")
	H.sicken(hero, 30)
	main._party.place(main._map, inside)
	main._update_lantern()
	for size in [Vector2i(1278, 590), Vector2i(844, 390), Vector2i(667, 375)]:
		if DisplayServer.get_name() != "headless":
			DisplayServer.window_set_size(size)
		await settle(12)
		await shot("glow-%d" % size.x)
		main._pack.show()
		main._pack.refresh()
		await settle()
		check(main._pack._light_title.text == "Fungal light" and main._pack._lantern_label.text.contains("Glow") and main._pack._light_note.text.contains("saved"), "Pack visibly explains borrowed light at %d" % size.x)
		check(main._pack._hero_summary.text.contains("?"), "Pack preserves hidden health at %d" % size.x)
		await shot("pack-%d" % size.x)
		main._pack.set_status(true)
		await settle()
		await shot("status-%d" % size.x)
		main._pack.set_status(false)
		main._pack.hide()
	main._save_now()
	var export_data: Dictionary = main._save_data()
	var previous_path := Save.path()
	Save.set_save_path(output.path_join("export-save.dat"))
	print("EXPORT_FIXTURE_PATH ", Save.path())
	check(Save.write(export_data), "actual executable review fixture is saved separately")
	check(FileAccess.file_exists(output.path_join("export-save.dat")), "export fixture exists at its explicit path")
	Save.set_save_path(previous_path)
	# Fresh review copy: approach the same caps before deciding whether to
	# eat them. Only this private fixture's consumed mark is removed.
	main._map.triggered.erase(inside)
	main._map.contents.erase(outside)
	for h: Companion in main._party_state.members:
		H.cure(h)
		h.strain = 60
	main._party.place(main._map, outside)
	main._party.facing = main._party.DIRECTIONS.find(inside - outside)
	main._party.rotation.y = -main._party.facing * PI / 2
	main._update_lantern()
	Save.set_save_path(output.path_join("fresh-save.dat"))
	check(Save.write(main._save_data()), "fresh review copy approaches the unspent dose")
	check(FileAccess.file_exists(output.path_join("fresh-save.dat")), "fresh fixture exists at its explicit path")
	Save.set_save_path(previous_path)
	main.queue_free()
	await settle(20)
	finish()

func finish() -> void:
	var report := {"complete": true, "checks": checks, "failures": failures, "captures": captures}
	FileAccess.open(output.path_join("validation.json"), FileAccess.WRITE).store_string(JSON.stringify(report, "\t"))
	print(JSON.stringify(report))
	quit(0 if failures.is_empty() else 1)
