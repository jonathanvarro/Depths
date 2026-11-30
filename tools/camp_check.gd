extends SceneTree
## The first campsite pass (#40): arrive after an expedition, use every
## place, rest through the days, and head back into a re-randomized cave.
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
		image.save_png(S + "/camp_" + tag + "_" + name + ".png")


func _press(node, label: String) -> bool:
	for b in node.find_children("*", "Button", true, false):
		if (b.text.begins_with(label) or b.accessibility_name.begins_with(label)) and b.is_visible_in_tree() and not b.disabled:
			b.pressed.emit()
			return true
	return false


## In the stash: picks the first item on `side` ("left" stash, "right" pack)
## and presses its action.
func _stash_move(side: String, action: String) -> bool:
	var view = main._camp._stash_view
	for b in view.find_children("*", "Button", true, false):
		if b.has_meta("exchange_side") and b.get_meta("exchange_side") == side and b.has_meta("item") and b.get_meta("item") is SupplyItem and b.is_visible_in_tree():
			b.pressed.emit()
			return _press(view, action)
	return false


## The open camp activity fits without scrolling (owner, 2026-10-25).
func _fits() -> bool:
	for i in 3:
		await process_frame
	var bar: VScrollBar = main._camp._scroll.get_v_scroll_bar()
	return bar.max_value <= main._camp._scroll.size.y + 1.0


func _body_text() -> String:
	if main._camp._quartermaster_view.is_visible_in_tree():
		return " | ".join(main._camp._quartermaster_view.find_children("*","Label",true,false).map(func(l):return l.text))
	return " | ".join(main._camp._body.find_children("*", "Label", true, false).map(func(l): return l.text))


func _open(id: String) -> void:
	main._camp._close_activity()
	main._camp._buttons[id].pressed.emit()
	await process_frame


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	tag = args[0]
	S = args[1]
	main = load("res://scenes/main.tscn").instantiate()
	main.play_opening = false
	main.floor_seed = 11
	main.simulate_phone_safe_area = tag == "phone"
	root.add_child(main)
	await create_timer(0.5).timeout
	var hero: Companion = main._party_state.members[0]
	var supplies = main._party_state.supplies
	var ration: SupplyItem = load("res://data/items/ration.tres")
	var wound: Injury = load("res://data/injuries/deep_wound.tres")
	hero.add_injury(wound)
	hero.health = 6
	hero.strain = 60.0
	supplies.take(ration)
	supplies.take(ration)
	var day1_layout: PackedStringArray = main._map._rows

	main._end_expedition(main.Expedition.Ending.RETURNED)
	await process_frame
	main._results.continue_pressed.emit()
	await create_timer(0.3).timeout
	check("after the results comes the camp", main._camp.visible and main._camp_state.day == 1)
	check("arriving heals nothing by itself", hero.health == 6 and wound in hero.injuries)
	var visible_places: Array = main._camp._buttons.values().filter(func(b): return b.visible)
	check("six initial labelled places", visible_places.size() == 6 and visible_places.all(func(b): return b.text != "" and b.size.x >= 44 and b.size.y >= 44))
	await _snap("clearing")
	check("keyboard focus starts on a place", main._camp._buttons.values().any(func(b): return b.has_focus()))

	# Merchant: tops up to the starting supplies, once a day.
	await _open("supplies")
	check("merchant view with his portrait", main._camp.is_open("supplies") and main._camp._merchant_view._portrait.texture != null and main._camp._merchant_view.visible)
	await _snap("merchant")
	supplies.gold = 8
	main._camp._refresh_activity()
	var merchant=main._camp._merchant_view
	merchant.select_item(ration,"left")
	merchant._primary.pressed.emit()
	merchant._primary.pressed.emit()
	check("buy rations back for 4g each", supplies.count(ration) == 2 and supplies.gold == 0)

	# Escape goes back to the clearing.
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	Input.parse_input_event(esc)
	await process_frame
	await process_frame
	check("Escape clears merchant inspection first", main._camp._current == "supplies" and merchant._key == null)
	Input.parse_input_event(esc)
	await process_frame
	await process_frame
	check("Escape returns to the clearing", main._camp._current == "" and main._camp._buttons["supplies"].visible)

	# Smith: stock shown, nothing for sale yet.
	var GearModel := load("res://scripts/gear_model.gd")
	var find: Equipment = GearModel.generate(RandomNumberGenerator.new(), "iron_sword", "fine", 1)
	find.mods = PackedStringArray(["keen"])  # one property: a magic piece, 10 gold to read
	GearModel.conceal(find)
	supplies.gear.append(find)
	supplies.gold = 30
	await _open("smith")
	check("the smith shows today's wares, like the merchant (#196)", main._camp._smith_view.visible and not main._camp._camp.smith_wares().is_empty())
	var smith = main._camp._smith_view
	check("...and offers to identify a found piece (2026-11-03)", smith._identify.visible and smith._identify.text == "Identify (1)" and smith._identify.get_global_rect().end.x <= smith.get_viewport_rect().size.x)
	await _snap("smith")
	smith._show_identify()
	smith._identify_menu.hide()
	smith._on_identify(0)
	await process_frame
	check("...reading it for gold: the note says what it is", find.identified and supplies.gold == 20 and smith._read_note.visible and smith._read_note.text.begins_with("Identified") and not smith._identify.visible)
	await _snap("smith_read")

	# Nurse: treatment takes Mara out for the wound's days.
	await _open("treatment")
	await _snap("nurse")
	check("treatment warns no one else is fit", _body_text().contains("no one else is fit"))
	check("nurse offers treatment with its ready day", _press(main._camp, "Treat Mara (2 nights)"))
	check("treated: no injury, recovering until day 3", hero.injuries.is_empty() and main._camp_state.is_recovering(hero) and main._camp_state.ready_on(hero) == 3)

	# Cave path: no one fit.
	await _open("cave")
	await _snap("cave_blocked")
	check("cave path: no one fit, no way down", _body_text().contains("No one is fit") and not _press(main._camp, "Head back down"))

	# Tent: rest (day 2), stash.
	await _open("rest")
	var tent_buttons: Array = main._camp._body.find_children("*", "Button", true, false)
	check("the tent has cot/chest/records targets and header Back (#271)", tent_buttons.size() == 3 and tent_buttons.all(func(b): return b.has_meta("tent_target")) and main._camp._back.is_visible_in_tree())
	check("rest says injuries need the priest (its tooltip)", tent_buttons[0].tooltip_text.contains("Injuries need the priest"))
	var seed_before: int = main._site_seed
	check("the tent fits without scrolling", await _fits())
	check("a Rest button, without a day count (owner, 2026-10-25)", _press(main._camp, "Rest"))
	await create_timer(.16).timeout  # brief native press feedback before resting
	check("rest: day 2, full health, calm", main._camp_state.day == 2 and hero.health == hero.effective_max_health() and hero.strain == 0.0)
	check("a new day re-seeds the cave", main._site_seed != seed_before and main._floors.is_empty())
	check("a new contract is posted on the new day", main._camp_state.contract.has("enemy"))
	var stash_total := func() -> int:
		var n: int = main._camp_state.stash.gear.size()
		for item in main._camp_state.stash.items:
			n += main._camp_state.stash.count(item)
		return n
	await _snap("tent")
	check("the chest can be selected", _press(main._camp, "Store"))
	await create_timer(.16).timeout
	check("Store opens the stash, beside the pack", main._camp._stash_view.visible and not main._camp._activity.visible)
	await process_frame
	check("store an item in the stash", _stash_move("right", "Store") and stash_total.call() == 1)
	await _snap("stash")
	check("take it back", _stash_move("left", "Take") and stash_total.call() == 0)
	main._camp._stash_view.closed.emit()
	await process_frame
	check("closing the stash returns to the tent", main._camp._activity.visible and not main._camp._stash_view.visible)
	check("still recovering on day 2", main._camp_state.is_recovering(hero))
	_press(main._camp, "Rest")
	await create_timer(.16).timeout
	check("fit again on day 3", main._camp_state.day == 3 and not main._camp_state.is_recovering(hero))

	await _open("fire")
	check("recruits wait by the fire", _body_text().contains("By the fire") and main._camp_state.candidates.size() == 3)
	check("the campfire fits without scrolling, recruits as cards", await _fits(), str(main._camp._scroll.get_v_scroll_bar().max_value))
	var edge: float = main._camp._scroll.get_global_rect().end.x
	var cards: Array = main._camp._body.find_children("*", "PanelContainer", true, false)
	var recruit_cards: Array = cards.filter(func(c): return c.find_children("*", "Button", true, false).any(func(b): return b.text == "Invite"))
	check("...all three cards (and the party lineup) inside the panel", recruit_cards.size() == 3 and cards.all(func(c): return c.get_global_rect().end.x <= edge + 1.0), str(cards.map(func(c): return c.get_global_rect().end.x)) + " vs %.0f" % edge)
	await _snap("fire")

	# Cave path -> preparation -> a new cave.
	await _open("cave")
	check("the cave path names who goes, briefly", _body_text().contains("Going: Mara"))
	check("the mine path fits without scrolling", await _fits())
	check("head back down", _press(main._camp, "Head back down"))
	await create_timer(0.2).timeout
	check("preparation follows the cave path", not main._camp.visible and main._preparation.visible)
	# Back to camp from it (owner, 2026-11-22): nothing about the trip settled.
	var number: int = main._expedition.number
	check("preparation has a way back to camp", _press(main._preparation, "Back to camp"))
	await create_timer(0.2).timeout
	check("...which returns to camp with the trip not begun", main._camp.visible and not main._preparation.visible and main._expedition.number == number and main._camp_state.left_behind.is_empty())
	await _open("cave")
	check("...and the mine path still works", _press(main._camp, "Head back down"))
	await create_timer(0.2).timeout
	_press(main._preparation, "Enter the mine")
	await create_timer(0.4).timeout
	check("back in the cave on floor 1", main._depth == 1 and not main._party.locked)
	check("a different cave on day 3", main._map._rows != day1_layout)
	check("the message names the expedition, not the day", main._message_label.text.begins_with("Expedition"), main._message_label.text)
	print("fails=", fails)
	quit(1 if fails else 0)
