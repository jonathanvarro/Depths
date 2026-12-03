extends Control
## The combat screen (#14): the round (top-left), a tag over each enemy that
## you tap to target it, and the action panel (bottom-right, in place of the
## movement pad). Runs the fight with combat_state.gd and shows what happens
## as slashes, claw marks, numbers and icons rather than sentences (#105).
## Layout follows ChatGPT's combat study (art/expedition-v1/combat-*.png).
const UiTheme := preload("res://scripts/ui_theme.gd")

signal finished(result: int)  # combat_state.gd Result
## After each enemy turn (the opening reacts to the spider's poison, #59).
signal enemy_acted(foe, outcome: Dictionary)
signal _action_chosen(action: Dictionary)

const CombatState := preload("res://scripts/combat_state.gd")
const Glyphs := preload("res://art/ui/backlog96-v1/glyphs.gd")
const CombatFx := preload("res://scripts/combat_fx.gd")
const Spells := preload("res://scripts/spells.gd")
const Sounds := preload("res://scripts/sounds.gd")
const FoeView := preload("res://scripts/foe_view.gd")  # sprites or 3D models (#251)
const COLOR_TEXT := Color("e6dac1")
const COLOR_DIM_TEXT := Color(0.85, 0.8, 0.7, 0.75)
const ENEMY_PAUSE := 0.45
const TAG_HEIGHT := 0.9  # metres above an enemy's feet
const TAG_ICON := 30
## Native 32px glyphs matching the #96 interface art (#105).
const MARKS := {
	"rush": preload("res://art/ui/visual105-v1/rush.png"),
	"recover": preload("res://art/ui/visual105-v1/recover.png"),
	"beat": preload("res://art/ui/visual105-v1/beat.png"),
	"webbed": preload("res://art/ui/visual105-v1/webbed.png"),
	"venom": preload("res://art/ui/visual105-v1/venom.png"),
	"guard": preload("res://art/ui/visual105-v1/guard.png"),
	"armour": preload("res://art/ui/visual105-v1/armour.png"),
	"drummed": preload("res://art/ui/visual105-v1/drummed.png"),
	"miss": preload("res://art/ui/visual105-v1/miss.png"),
}
const TORCH := preload("res://data/items/torch.tres")

var content: MarginContainer  # main.gd keeps this inside the safe area

var _state  # combat_state.gd
var _cards: Array = []  # party_card.gd, to mark whose turn it is
var _target  # CombatState.Foe
var _turn_label: Label
## The selected enemy's next move in words (#116): an icon and a short line
## on the action panel, so touch and keyboard players needn't hover.
var _intent_icon_rect: TextureRect
var _intent_label: Label
## "?" beside the selected enemy's move (#146): a card above the actions
## says how it fights - its intro line - for every enemy picked, until
## pressed again. A card, not a taller panel, so tags keep their room.
var _rules_button: Button
var _rules_card: PanelContainer
var _rules_label: Label
var show_rules := false
var _fx: Control  # combat_fx.gd
var _health_seen := {}  # Companion -> health, to show each change as a number
## How the last enemy fell to a hero: "slash", "smash", "pierce" or "fire"
## (the spoils arrive the same way, owner 2026-10-20).
var last_blow := "slash"
var _last_number := {}  # Companion -> msec of their last number, to stagger the next
var _actions: Control
var _action_buttons: HBoxContainer
var _item_buttons: HBoxContainer
var _tags := {}  # Foe -> Button
var _busy := {}  # Foe -> true while a one-off pose (attack, hurt) plays
var _fading := {}  # Foe -> true once its fade has started
## The new monsters' art (#141): intent and status marks, and the gas burst.
const MONSTER_INTENTS := {
	CombatState.Intent.SWOOP: preload("res://art/ui/monsters-v1/intent/swoop.png"),
	CombatState.Intent.SWELL: preload("res://art/ui/monsters-v1/intent/swell.png"),
	CombatState.Intent.GRAB: preload("res://art/ui/monsters-v1/intent/grab.png"),
	CombatState.Intent.CURL: preload("res://art/ui/monsters-v1/intent/curl.png"),
	CombatState.Intent.SNARE: preload("res://art/ui/monsters-v1/intent/set-snare.png"),
	CombatState.Intent.DRAIN: preload("res://art/ui/monsters-v1/intent/drain-light.png"),
	CombatState.Intent.RALLY: preload("res://art/ui/monsters-v1/intent/rally.png"),
	CombatState.Intent.BROOD: preload("res://art/ui/monsters-v1/intent/call-brood.png"),
}
const SNARED_MARK := preload("res://art/ui/monsters-v1/status/snared.png")
const LIGHT_DRAINED := preload("res://art/ui/monsters-v1/fx/light-drained.png")
const GRABBED_MARK := preload("res://art/ui/monsters-v1/status/grabbed.png")
## How a monster takes a flare (#74), for the ? card.
const FLARE_NOTE := {
	"dazzle": "A flare blinds it: it loses its next action.",
	"squint": "A flare makes it squint: it aims worse next time.",
	"drink": "A flare only feeds it.",
	"": "A flare does nothing to it; a thrown torch sets it off.",
}
## Each elite kind's own mark on its tag (#147), so the four aren't told
## apart by the shared red-orange plate alone.
const ELITE_MARKS := {
	"Hardened": preload("res://art/ui/visual105-v1/heart.png"),
	"Savage": preload("res://art/ui/boons-v2/blood-of-the-deep.png"),
	"Swift": preload("res://art/ui/visual105-v1/rush.png"),
	"Venomous": preload("res://art/ui/visual105-v1/venom.png"),
}
## A state that changes what works, marked on the tag while it lasts (#147).
const STATE_MARKS := {
	"airborne": preload("res://art/ui/monsters-v1/intent/swoop.png"),
	"curled": preload("res://art/ui/monsters-v1/intent/curl.png"),
	"holding": preload("res://art/ui/monsters-v1/status/grabbed.png"),
	# ChatGPT's #178/#166 marks (art/ui/expedition-v1).
	"off_balance": preload("res://art/ui/expedition-v1/combat/off-balance.png"),
	"tastes_blood": preload("res://art/ui/expedition-v1/combat/tastes-blood.png"),
}
const LONG_LUNGE := preload("res://art/ui/expedition-v1/combat/long-lunge.png")
const BIRTHING := preload("res://art/ui/expedition-v1/combat/birthing.png")
const ELITE_COLOUR := Color("e0632f")
const ELITE_ABOUT := {
	"Hardened": "Hardened: half again as much health.",
	"Savage": "Savage: hits 1 harder.",
	"Swift": "Swift: acts sooner.",
	"Venomous": "Venomous: its hits poison.",
}
const GAS_BURST := preload("res://art/effects/monsters-v1/gas-burst.tres")
## "" allows every action; "throw" allows only Item > Throw torch (the
## opening forces the throw when Mara is nearly down, #69).
var only_action := ""
var _hero: Companion  # whose turn it is (rows decide who they can reach, #72)
## The coin flip overlay (coin_flip.gd), set by main.gd (#77).
var coin: Control
## No running away (the queen's hall, #44).
var no_retreat := false
## Places a foe that joins mid-fight in the world (set by main.gd).
var place_foe := Callable()
## Keeps a foe clear of the action panel after its height changes (a bat
## landing, #141); set by main.gd.
var reframe := Callable()
## The top message line (main.gd): while it shows, tags keep below it so a
## back-row foe's tag isn't hidden under the words.
var keep_clear: Control
## Emitted after each hero action (the opening reacts to glancing blows).
signal hero_acted(hero: Companion, action: Dictionary, outcome: Dictionary)


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build()


## Runs a whole fight; emits `finished` with the result when it's over.
## Fights on the map (#171 phase 2): main.gd's hooks. "step_foe":
## Callable(foe) -> bool moves a foe a cell closer; "danger": Callable()
## redraws the marked tiles.
var field_hooks := {}
## Waiting for the party's one action this round (a step counts).
var awaiting_field_action := false
var _field_buttons: HBoxContainer


## A fight on the map: the party acts once as a unit, then every foe acts
## if it can reach, or closes in.
func run_field(state, cards: Array) -> void:
	_begin(state, cards)
	if state.opening == "foes":
		await _field_foes_turn()
	while state.result == CombatState.Result.ONGOING:
		state.field_round_start()
		if not state.events.is_empty():
			_show_health_changes(MARKS["venom"])
			state.events.clear()
		if state.result != CombatState.Result.ONGOING:
			break
		_refresh()
		_hero = state.party.living_members()[0]
		_mark_turn(null)
		_redraw_danger()
		_show_field_actions(true)
		awaiting_field_action = true
		var action: Dictionary = await _action_chosen
		awaiting_field_action = false
		_show_field_actions(false)
		await _field_action(action)
		if state.result != CombatState.Result.ONGOING:
			break
		await _field_foes_turn()
		if state.result != CombatState.Result.ONGOING:
			break
		state.field_round_end()
	_redraw_danger(true)
	await _end_run()


## The party stepped during its action: that was its move this round.
func field_stepped() -> void:
	if awaiting_field_action:
		_action_chosen.emit({"kind": "step"})


## The party walked into a foe (owner, 2026-12-02): that's a shove, its
## action this round. Returns false when it isn't the party's turn.
func field_shove(dir: Vector2i) -> bool:
	if not awaiting_field_action:
		return false
	_action_chosen.emit({"kind": "shove", "dir": dir})
	return true


func _field_foes_turn() -> void:
	var order: Array = _state.living_foes()
	order.sort_custom(func(a, b): return a.type.initiative > b.type.initiative)
	for foe in order:
		if not foe.is_alive() or _state.result != CombatState.Result.ONGOING:
			continue
		if _state.is_bound(foe):  # held by a prayer: it neither moves nor strikes (#170)
			await get_tree().create_timer(ENEMY_PAUSE).timeout
			await _enemy_action(foe)
			continue
		if _state.rests_this_turn(foe):
			continue  # slow: it moves or strikes only every other turn (#171)
		if field_hooks.has("hold") and field_hooks["hold"].call(foe):
			# The party left the boss's arena: it holds, then gives it up.
			if field_hooks.has("lost") and field_hooks["lost"].call(foe):
				_state.give_up(foe)
				if _tags.has(foe):
					_tags[foe].visible = false
			continue
		if _state.foe_in_range(foe):
			await get_tree().create_timer(ENEMY_PAUSE).timeout
			await _enemy_action(foe)
		elif field_hooks.has("lost") and field_hooks["lost"].call(foe):
			_state.give_up(foe)  # out of sight too long: it's lost you
			if _tags.has(foe):
				_tags[foe].visible = false
		elif field_hooks.has("step_foe") and field_hooks["step_foe"].call(foe):
			_state.plan(foe)  # its plan, from where it now stands
	_refresh()
	_redraw_danger()


func _redraw_danger(clear := false) -> void:
	if field_hooks.has("danger"):
		field_hooks["danger"].call(clear)


func _field_action(action: Dictionary) -> void:
	_note_health()
	var outcome := {}
	match action["kind"]:
		"strike":
			var target = _state.foe_ahead()
			for o in _state.unit_strike():
				await _show_attack(o["hero"], target, o)
		"shoot":
			var target = _target
			for o in _state.unit_shoot(target):
				await _show_attack(o["hero"], target, o)
		"shove":
			outcome = _state.unit_shove(action.get("dir", Vector2i.ZERO))
			var pushed = outcome["foe"]
			if pushed != null:
				var at := _foe_point(pushed)
				if outcome["damage"] > 0:
					Sounds.play(self, "map_heavy_blow", -4.0, 0.05)
					_fx.slash(at, outcome["pinned"])
					_fx.number(at + Vector2(70, -50), str(outcome["damage"]), CombatFx.COLOR_DAMAGE, CombatFx.NUMBER_SIZE, 0.12)
					await _play(pushed, "hurt", 0.35)
					if not pushed.is_alive():
						await _fade_out(pushed)
				elif outcome["moved"]:
					Sounds.play(self, "hit", -8.0)
				else:
					Sounds.play(self, "block", -8.0)
		"brace":
			_state.unit_brace()
			Sounds.play(self, "block", -10.0)
			for hero in _state.party.living_members():
				_fx.icon(_card_point(hero), MARKS["guard"], 48.0)
		"step", "wait":
			pass
		_:
			await _hero_action(_hero, action)  # an item, a flare, the torch, retreat
			return
	_show_health_changes()
	_refresh()
	hero_acted.emit(_hero, action, outcome)
	await get_tree().create_timer(0.2).timeout


func _show_field_actions(shown: bool) -> void:
	_actions.visible = shown
	_action_buttons.visible = false
	_item_buttons.visible = false
	_field_buttons.visible = shown
	_update_field_buttons()
	_update_intent_line()


## Strike needs a foe ahead; Shoot needs someone with reach behind and a
## target along the line ahead.
func _update_field_buttons() -> void:
	if _field_buttons == null or _state == null or not _state.field:
		return
	for button: Button in _field_buttons.get_children():
		match button.text:
			"Strike":
				button.disabled = _state.foe_ahead() == null
			"Shoot":
				button.disabled = _state.shooters(_target).is_empty()
			"Retreat":
				button.disabled = no_retreat
			"Cast":
				button.visible = _state.party.living_members().any(func(h): return Spells.is_caster(h))
				button.disabled = _caster() == null


func run(state, cards: Array) -> void:
	_begin(state, cards)
	while state.result == CombatState.Result.ONGOING:
		var actor = state.current_actor()
		_refresh()
		if actor is Companion:
			_hero = actor
			var reachable: Array = state.targets_for(actor)
			if not reachable.is_empty() and not state.can_hit(actor, _target):
				_select_target(reachable[0])
			_mark_turn(actor)
			_show_actions(true)
			var action: Dictionary = await _action_chosen
			_show_actions(false)
			await _hero_action(actor, action)
		else:
			_mark_turn(null)
			await get_tree().create_timer(ENEMY_PAUSE).timeout
			await _enemy_action(actor)
		if state.result != CombatState.Result.ONGOING:
			break
		state.advance()
		if not state.events.is_empty():
			_show_health_changes(MARKS["venom"])  # venom ticking
		state.events.clear()
		if _target == null or not _target.is_alive():
			var living: Array = state.living_foes()
			if not living.is_empty():
				_select_target(living[0])
	await _end_run()


func _end_run() -> void:
	_mark_turn(null)
	_hero = null
	_refresh()
	await get_tree().create_timer(0.8).timeout
	visible = false
	finished.emit(_state.result)


func _begin(state, cards: Array) -> void:
	_state = state
	_cards = cards
	last_blow = "slash"
	_note_health()
	for tag in _tags.values():
		tag.queue_free()
	_tags.clear()
	for foe in state.foes:
		_add_tag(foe)
	state.foe_joined.connect(func(foe):
		if place_foe.is_valid():
			place_foe.call(foe)
		_add_tag(foe))
	_select_target(state.living_foes()[0])
	visible = true


## An enemy's tag (#105): its next move as an icon, its name, a health bar,
## and small marks (shield, drum). The words live in the tooltip.
func _add_tag(foe) -> void:
	var tag := Button.new()
	tag.focus_mode = Control.FOCUS_NONE
	tag.custom_minimum_size = Vector2(110, 48)
	tag.add_theme_font_size_override("font_size", 15)
	tag.expand_icon = false
	tag.add_theme_constant_override("icon_max_width", TAG_ICON)
	tag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tag.pressed.connect(_select_target.bind(foe))
	if foe.elite != "":
		# An elite's nameplate (#140): a hot red-orange border.
		var plate := StyleBoxFlat.new()
		plate.bg_color = Color(0.12, 0.08, 0.07, 0.92)
		plate.border_color = ELITE_COLOUR
		plate.set_border_width_all(2)
		plate.set_content_margin_all(6)
		for state_name in ["normal", "hover", "pressed"]:
			tag.add_theme_stylebox_override(state_name, plate)
		tag.tooltip_text = ELITE_ABOUT[foe.elite]
	var bar := ProgressBar.new()
	bar.name = "Health"
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -7
	bar.offset_bottom = -3
	bar.offset_left = 6
	bar.offset_right = -6
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.12, 0.08, 0.07)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("c0392b")
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	tag.add_child(bar)
	var marks := HBoxContainer.new()
	marks.name = "Marks"
	marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks.add_theme_constant_override("separation", 1)
	marks.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	marks.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	marks.position.y = -10
	tag.add_child(marks)
	var odds := Label.new()  # the current hero's chance to hit, on the target
	odds.name = "Odds"
	odds.add_theme_font_size_override("font_size", 14)
	odds.add_theme_color_override("font_color", Color("f2d27a"))
	odds.add_theme_color_override("font_outline_color", Color.BLACK)
	odds.add_theme_constant_override("outline_size", 5)
	odds.position = Vector2(2, -12)
	odds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(odds)
	add_child(tag)
	move_child(_fx, -1)  # effects stay on top
	_tags[foe] = tag


func _hero_action(hero: Companion, action: Dictionary) -> void:
	var outcome := {}
	_note_health()
	match action["kind"]:
		"attack":
			var target = _target
			outcome = _state.hero_attack(hero, target)
			await _show_attack(hero, target, outcome)
		"defend":
			_state.hero_defend(hero)
			Sounds.play(self, "block", -10.0)
			_fx.icon(_card_point(hero), MARKS["guard"], 56.0)
		"move":
			_state.hero_move(hero)
		"item":
			_state.hero_use_item(action["item"])
			Sounds.play(self, Sounds.for_item(action["item"]), Sounds.item_volume(action["item"]))
			_fx.icon(_card_point(hero) + Vector2(0, -40), action["item"].icon, 48.0)
		"retreat":
			_state.retreat()
		"flare":
			outcome = _state.hero_flare(hero)
			_glare()
			Sounds.play(self, "torch", -4.0)
			for foe in outcome["dazzled"] + outcome["squinting"]:
				_fx.icon(_foe_point(foe), TORCH.icon, 44.0)
			for foe in outcome["dazzled"]:
				_play(foe, "hurt", 0.35)
		"brew":
			var target = _target
			outcome = _state.hero_throw_brew(hero, target, action["item"])
			Sounds.play(self, "brew_shatter", -5.0)
			var at := _foe_point(target)
			_fx.splash(at, load("res://scripts/brews.gd").liquid_colour(_state.party.supplies, action["item"]))
			_fx.icon(at, action["item"].icon, 56.0)
			if outcome["damage"] > 0:
				_fx.number(at + Vector2(60, -40), str(outcome["damage"]), Color("b5d36a"), CombatFx.NUMBER_SIZE, 0.12)
				await _play(target, "hurt", 0.35)
			if outcome["killed"]:
				last_blow = "fire"
				await _fade_out(target)
		"echo":  # a Bottled Echo (2026-12-01)
			var target = _target
			outcome = _state.hero_throw_echo(hero, target, action["item"])
			Sounds.play(self, "brew_shatter", -5.0)
			_fx.icon(_foe_point(target), action["item"].icon, 56.0)
			if outcome["fled"]:
				await _fade_out(target)
		"cast":  # a Mage's prayer (#170)
			var caster: Companion = action["caster"]
			var target = _target if action["spell"] == "bind" else null
			outcome = _state.hero_cast(caster, action["spell"], target)
			Sounds.play(self, Sounds.prayer(action["spell"], outcome["failed"]), -6.0, 0.0)
			if outcome["failed"]:
				_fx.number(_card_point(caster), "falters", CombatFx.COLOR_DULL, 34)
			elif action["spell"] == "light":
				_glare()
				for foe in outcome["dazzled"]:
					_play(foe, "hurt", 0.35)
			elif action["spell"] == "bind":
				_fx.icon(_foe_point(target), GRABBED_MARK, 56.0)
		"throw":
			var target = _target
			outcome = _state.hero_throw_torch(hero, target)
			if outcome["killed"] or outcome["fled"]:
				last_blow = "fire"
			var at := _foe_point(target)
			_fx.icon(at, TORCH.icon, 64.0)
			if outcome["fled"]:
				await _fade_out(target)  # beasts flee the flames (#115)
			else:  # goblins are burned but hold their ground
				_fx.number(at + Vector2(60, -40), str(outcome["damage"]), Color("ff9a3c"), CombatFx.NUMBER_SIZE, 0.12)
				await _play(target, "hurt", 0.35)
				if outcome["killed"]:
					await _fade_out(target)
	_show_health_changes()
	_refresh()
	hero_acted.emit(hero, action, outcome)
	await get_tree().create_timer(0.25).timeout


## A hero's blow at `target`, as the screen shows it.
func _show_attack(hero: Companion, target, outcome: Dictionary) -> void:
	var at := _foe_point(target)
	if not outcome["hit"]:
		Sounds.play(self, "miss", -8.0)
		_fx.number(at, "miss", CombatFx.COLOR_DULL, 34)
	elif outcome.get("glanced", false):
		Sounds.play(self, "block")
		_fx.slash(at)
		_fx.icon(at + Vector2(0, -30), MARKS["armour"])  # its hard legs turn the blade
		_fx.number(at + Vector2(60, -40), str(outcome["damage"]), CombatFx.COLOR_DULL, 34, 0.12)
	else:
		if outcome["killed"]:
			last_blow = strike_of(hero)
		_fx.slash(at, outcome["damage"] >= 5)
		Sounds.play(self, "block" if target.shielded else "hit")
		if target.shielded:
			_fx.icon(at + Vector2(-50, -20), MARKS["guard"], 34.0)
		# The slash lands, then the number follows it (#105).
		_fx.number(at + Vector2(70, -50), str(outcome["damage"]), CombatFx.COLOR_DAMAGE, 72 if outcome["killed"] else CombatFx.NUMBER_SIZE, 0.12)
		if outcome.get("spores", false):
			_fx.icon(_card_point(hero), MARKS["venom"], 44.0)
		await _play(target, "spore_puff" if outcome.get("spores", false) and FoeView.has_pose(target.node, "spore_puff") else "hurt", 0.35)
		if outcome["killed"]:
			await _fade_out(target)


func _enemy_action(foe) -> void:
	if foe.intent in [CombatState.Intent.KILLING_BLOW, CombatState.Intent.CLEAVER] and coin and not _state.is_bound(foe):
		# The coin decides (#77): shown in the open, no turning it down.
		var target: Companion = _state.prepare_killing_blow(foe)
		if target:
			var notes := PackedStringArray()
			if _state.is_defending(target):
				notes.append("%s is defending" % target.display_name)
			var luck: Array = _state.party.luck()
			if luck[1] != "":
				notes.append("%s's luck" % luck[1])
			var title := "The King raises his staff over %s!" % target.display_name if foe.intent == CombatState.Intent.CLEAVER else "The %s lunges for %s's throat!" % [foe.name.to_lower(), target.display_name]
			var heads: bool = await coin.flip(title,
					"the blow whistles past", "a crushing hit and a lasting injury",
					_state.killing_blow_odds(target), ", ".join(notes))
			_state.coin = 1 if heads else 0
	_note_health()
	var intent: int = foe.intent
	var was_webbed := {}
	for hero in _state.party.members:
		was_webbed[hero] = _state.is_webbed(hero)
	var outcome: Dictionary = _state.enemy_act(foe)
	enemy_acted.emit(foe, outcome)
	if outcome.get("fled", false):
		await _fade_out(foe)
		return
	var pose := _action_pose(foe, intent, outcome)
	# A slow swing (the Goblin King's staff, #257): the blow lands when the
	# clip reaches it, not when the windup starts.
	var delay: float = foe.type.strike_delay if (pose in ["attack", "heavy"] or pose.begins_with("heavy-")) and is_instance_valid(foe.node) and FoeView.is_model(foe.node) and outcome.get("target") != null else 0.0
	_play(foe, pose, maxf(0.4, delay + 0.4))
	if delay > 0.0:
		await get_tree().create_timer(delay).timeout
	if outcome.get("drained", false):
		# A lamp-eater drinks the light (#141's pop, over the held light).
		_fx.icon(Vector2(size.x * 0.66, size.y * 0.78), LIGHT_DRAINED, 56.0)
	_show_enemy_outcome(foe, intent, outcome, was_webbed)
	for cut in outcome.get("cleaved", []):  # his sweep caught his own (owner, 2026-12-02)
		var other = cut[0]
		_fx.slash(_foe_point(other), true)
		_fx.number(_foe_point(other) + Vector2(70, -50), str(cut[1]), CombatFx.COLOR_DAMAGE, CombatFx.NUMBER_SIZE, 0.12)
		if other.is_alive():
			_play(other, "hurt", 0.35)
		else:
			_fade_out(other)
	_refresh()
	await get_tree().create_timer(0.5).timeout


## What an enemy's turn did, drawn over the heroes' cards and the enemies.
func _show_enemy_outcome(foe, intent: int, outcome: Dictionary, was_webbed: Dictionary) -> void:
	var target: Companion = outcome.get("target")
	var at := _foe_point(foe)
	match intent:
		CombatState.Intent.SHIELD, CombatState.Intent.BRACE:
			Sounds.play(self, "block", -10.0)
			_fx.icon(at, MARKS["guard"], 56.0)
		CombatState.Intent.RECOVER:
			_fx.icon(at, MARKS["recover"], 56.0)
		CombatState.Intent.BEAT:
			Sounds.play(self, "drum", -8.0)
			_fx.icon(at, MARKS["beat"], 56.0)
			for other in _state.living_foes():
				if other != foe:
					_fx.icon(_foe_point(other), MARKS["drummed"], 40.0)
		CombatState.Intent.CALL, CombatState.Intent.SCREECH, CombatState.Intent.KEEN:
			if intent == CombatState.Intent.SCREECH:
				Sounds.play(self, "queen", -8.0)
			_fx.icon(at, _intent_icon(intent), 64.0)
		CombatState.Intent.WEB:
			Sounds.play(self, "web", -7.0)
			if target:
				var stuck: bool = _state.is_webbed(target) and not was_webbed.get(target, false)
				_fx.icon(_card_point(target), MARKS["webbed"] if stuck else MARKS["miss"], 64.0)
			return
	if target == null:
		if outcome.has("builder"):
			Sounds.play(self, "hit", -4.0)  # a builder struck (#189)
		_show_health_changes()
		return
	var card_at := _card_point(target)
	for other: Companion in outcome.get("also", []):
		_fx.claw(_card_point(other))  # the Sentinel's sweep (#320)
	if outcome.get("hit", false):
		Sounds.play(self, "hit", -2.0)
		_fx.claw(card_at)
		if target.body and target.body.armour > 0:
			_fx.icon(card_at + Vector2(40, 30), MARKS["armour"], 30.0)
		if _state.venom_turns(target) > 0 and foe.type.venomous and foe.type.tactic == EnemyType.Tactic.WEB_AND_VENOM:
			Sounds.play(self, "venom", -10.0)
			_fx.icon(card_at + Vector2(-40, 30), MARKS["venom"], 34.0)
		if outcome.get("injury"):
			var injury: Injury = outcome["injury"]
			_fx.icon(card_at + Vector2(0, 40), Glyphs.STATUS["limp" if injury.icon_kind == "limp" else "deep-wound"], 40.0)
	elif _state.is_defending(target):
		Sounds.play(self, "block")
		_fx.icon(card_at, MARKS["guard"], 56.0)  # braced and turned aside
	else:
		Sounds.play(self, "miss", -8.0)
		_fx.number(card_at, "miss", CombatFx.COLOR_DULL, 34)
	_show_health_changes()


## The pose for what a foe just did: the Underhound's lunge, the Borrowed
## Pack staggering, the Shepherd giving birth; an attack otherwise.
func _action_pose(foe, intent: int, outcome: Dictionary) -> String:
	if foe.type.tactic == EnemyType.Tactic.HYDRA and foe.staggered:
		return "off-balance"
	match intent:
		CombatState.Intent.REACH: return "lunge"
		CombatState.Intent.BIRTH: return "birthing"
	if intent == CombatState.Intent.BITE and foe.type.tactic == EnemyType.Tactic.SWOOPER and FoeView.is_model(foe.node):
		return "bite"
	# A 3D model's own gesture for the move, where it has one (#251): the
	# spiders' web and venom bite, the drummer's beat, the trapper's snare,
	# the Broodmother calling her brood, the guard bracing, the archer's draw.
	var gesture: String = {CombatState.Intent.WEB: "web", CombatState.Intent.BITE: "venom", CombatState.Intent.BEAT: "drum",
			CombatState.Intent.SNARE: "snare", CombatState.Intent.BROOD: "call", CombatState.Intent.CALL: "call",
			CombatState.Intent.BRACE: "brace", CombatState.Intent.SHOOT: "draw", CombatState.Intent.HEAVY: "heavy",
			CombatState.Intent.RALLY: "horn", CombatState.Intent.RECOVER: "recover", CombatState.Intent.SWOOP: "swoop",
			CombatState.Intent.CURL: "curled", CombatState.Intent.GRAB: "grab", CombatState.Intent.DRAIN: "drain",
			CombatState.Intent.LUNGE: "lunge", CombatState.Intent.RISE: "rise", CombatState.Intent.SWEEP: "sweep",
			CombatState.Intent.THRUST: "thrust", CombatState.Intent.BLOOM: "bloom", CombatState.Intent.SHOVE: "heavy"}.get(intent, "")
	# The Executioner's heavy blow follows from the wind-up it came out of.
	if intent == CombatState.Intent.HEAVY and foe.last_windup != "" and FoeView.is_model(foe.node) and FoeView.has_pose(foe.node, "heavy-" + foe.last_windup):
		return "heavy-" + foe.last_windup
	if gesture != "" and FoeView.is_model(foe.node) and FoeView.has_pose(foe.node, gesture):
		return gesture
	# The Goblin King (#257) plants his staff to call his guards or bellow.
	if intent in [CombatState.Intent.CALL, CombatState.Intent.SCREECH] and FoeView.is_model(foe.node) and FoeView.has_pose(foe.node, "plant"):
		return "plant"
	return "attack"


func _play(foe, animation: String, seconds: float) -> void:
	var node: Node3D = foe.node if foe.node and is_instance_valid(foe.node) else null
	if node == null or (FoeView.sprite_of(node) == null and not FoeView.is_model(node)):
		return
	if animation == "hurt":  # one cry per blow: its death if it fell (#217)
		Sounds.play(self, Sounds.creature(foe.type) + ("_death" if foe.health <= 0 else "_hurt"), -6.0)
	_busy[foe] = true
	FoeView.play(node, animation)  # a sprite animation or a model's clip (#251)
	await get_tree().create_timer(seconds).timeout
	_busy.erase(foe)
	if is_instance_valid(node) and foe.is_alive():
		FoeView.play(node, _rest_pose(foe, node), "idle")


## Gas rolls over the party when a bloat bursts (#141's four-frame cloud).
## A flare's glare (#74): a warm white wash over the scene that fades.
func _glare() -> void:
	var wash := ColorRect.new()
	wash.color = Color(1.0, 0.92, 0.7, 0.55)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fx.add_child(wash)
	var fade := wash.create_tween()
	fade.tween_property(wash, "color:a", 0.0, 0.5)
	fade.tween_callback(wash.queue_free)


func _gas_cloud() -> void:
	var cloud := AnimatedSprite2D.new()
	cloud.sprite_frames = GAS_BURST
	cloud.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cloud.scale = Vector2(4, 4)
	cloud.position = Vector2(size.x * 0.32, size.y * 0.72)  # over the party
	_fx.add_child(cloud)
	cloud.play(&"once")
	cloud.animation_finished.connect(cloud.queue_free)


## The pose a foe holds between actions (#141's state drawings): a bat on
## the ground, a brute winding up or catching its breath, a bloat swelling,
## a miner holding someone. Idle otherwise, or when the art lacks the pose.
func _rest_pose(foe, node: Node) -> String:
	var pose := "idle"
	match foe.type.tactic:
		EnemyType.Tactic.SWOOPER:
			pose = "idle" if foe.in_back() else "landed"
		EnemyType.Tactic.BRUTE:
			pose = {CombatState.Intent.HEAVY: "wind-up", CombatState.Intent.RECOVER: "recover", CombatState.Intent.PINNED: "pinned"}.get(foe.intent, "idle")
			# The Executioner's own stance for each wind-up (owner, 2026-12-02).
			if pose == "wind-up" and foe.windup != "" and FoeView.has_pose(node, "wind-up-" + foe.windup):
				pose = "wind-up-" + foe.windup
		EnemyType.Tactic.BLOAT:
			pose = "swell" if foe.intent == CombatState.Intent.SWELL else "idle"
		EnemyType.Tactic.GRABBER:
			pose = "grab" if _state.party.living_members().any(func(h): return _state._grabbed.get(h) == foe) else "idle"
		EnemyType.Tactic.CURLER:
			pose = "curled" if foe.curled else "idle"
		EnemyType.Tactic.TRAPPER:
			pose = "set-snare" if foe.intent == CombatState.Intent.SNARE else "idle"
		EnemyType.Tactic.CAPTAIN:
			pose = {CombatState.Intent.RALLY: "rally", CombatState.Intent.HEAVY: "wind-up"}.get(foe.intent, "idle")
		EnemyType.Tactic.BROOD:
			pose = "enraged" if foe.enraged else ("call" if foe.intent == CombatState.Intent.BROOD else "idle")
		# Slice 2's deep monsters (#166's families).
		EnemyType.Tactic.LUNGER:
			pose = "windup" if foe.intent == CombatState.Intent.REACH else "idle"
		EnemyType.Tactic.HYDRA:
			pose = "off-balance" if foe.staggered else "idle"
		EnemyType.Tactic.SHEPHERD:
			pose = "birthing" if foe.intent == CombatState.Intent.BIRTH else "tending"
		# The Fungal Hollows' own (#320).
		EnemyType.Tactic.RISER:
			pose = "fall" if foe.downed else "idle"
		EnemyType.Tactic.SENTINEL:
			pose = "brace" if foe.shielded else "idle"
		EnemyType.Tactic.KNIGHT:
			pose = "guard" if foe.shielded else "idle"
	return pose if FoeView.has_pose(node, pose) else "idle"


func _fade_out(foe) -> void:
	if _fading.has(foe):
		return
	_fading[foe] = true
	if FoeView.is_model(foe.node):
		# A 3D model (#251) falls and lies still, then goes from the board.
		_busy[foe] = true
		FoeView.play(foe.node, "fall", "fall")
		if foe.type.tactic == EnemyType.Tactic.BLOAT:
			_gas_cloud()
		await get_tree().create_timer(FoeView.fade_time(foe.node)).timeout
		if is_instance_valid(foe.node):
			foe.node.visible = false
		return
	var sprite: AnimatedSprite3D = foe.node.get_node_or_null("Sprite") if foe.node else null
	if sprite and sprite.sprite_frames.has_animation("burst"):
		# A gas-bloat tears open (#141), and the gas rolls over the party.
		_busy[foe] = true
		sprite.play("burst")
		_gas_cloud()
		await get_tree().create_timer(0.35).timeout
	elif sprite and sprite.sprite_frames.has_animation("defeated") and foe.health <= 0:
		_busy[foe] = true  # the newer families collapse before they fade (#166)
		sprite.play("defeated")
		await get_tree().create_timer(0.5).timeout
	if sprite:
		var tween := create_tween()
		tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
		await tween.finished
		foe.node.visible = false


func _process(_delta: float) -> void:
	if not visible or _state == null:
		return
	if _actions.visible:
		_update_intent_line()  # always the selected enemy's current plan (#116)
		if _state.field:
			if _target == null or not _target.is_alive():
				var living: Array = _state.living_foes()
				if not living.is_empty():
					_select_target(living[0])
			_update_field_buttons()
	else:
		_rules_card.visible = false  # back with the actions on the party's turn
	if _rules_card.visible:  # just above the actions, as wide (#146)
		var panel := _actions.get_global_rect()
		_rules_card.custom_minimum_size.x = panel.size.x
		_rules_card.reset_size()
		_rules_card.global_position = Vector2(panel.position.x, panel.position.y - _rules_card.size.y - 8.0)
		if _rules_card.get_index() != get_child_count() - 1:
			move_child(_rules_card, -1)  # above tags added since
	var camera := get_viewport().get_camera_3d()
	var placed: Array[Rect2] = []  # tags already set this frame
	for foe in _tags:
		if foe.node and foe.node.has_method("set_combat_state"):
			foe.node.set_combat_state(foe.enraged,foe.shielded)
		# The held pose for its state, between actions (#141).
		var held: AnimatedSprite3D = foe.node.get_node_or_null("Sprite") if foe.node else null
		if held and foe.is_alive() and not _busy.has(foe):
			var pose := _rest_pose(foe, foe.node)
			if held.animation != pose:
				held.play(pose)
				if foe.type.tactic == EnemyType.Tactic.SWOOPER and reframe.is_valid():
					reframe.call(foe.node)
		elif FoeView.is_model(foe.node) and foe.is_alive() and not _busy.has(foe):
			var pose := _rest_pose(foe, foe.node)  # a model holds its state's clip too
			if FoeView.current(foe.node) != FoeView.model_pose(foe.node, pose):
				FoeView.play(foe.node, pose, "idle")
		# Fallen without a blow of ours (a gas burst, its own swell): fade it.
		if foe.node and foe.node.visible and not foe.is_alive() and not foe.fled and not _fading.has(foe):
			_fade_out(foe)
		var tag: Button = _tags[foe]
		tag.visible = foe.is_alive() and foe.node != null and foe.node.visible and not camera.is_position_behind(foe.node.global_position)  # unseen in the dark: no tag (#248)
		if tag.visible:
			# Back-row tags sit higher, so a row behind doesn't hide the row in front (#72).
			# Neighbours alternate heights too, so tags don't collide.
			var lift: float = float(foe.node.get_meta("visual_height",TAG_HEIGHT)) + 0.12 + (0.6 if not _state.foe_in_front(foe) else 0.0) + 0.25 * (foe.node.scale.y - 1.0) + 0.35 * (_state.foes.find(foe) % 2)
			if foe.node.has_method("framing_bounds"):
				var tag_gap: float=foe.node.tag_clearance() if foe.node.has_method("tag_clearance") else .12
				lift=FoeView.height(foe.node)*foe.node.scale.y+tag_gap+.12*(_state.foes.find(foe)%2)
			var screen := camera.unproject_position(foe.node.global_position + Vector3(0, lift, 0))
			# What it does next as an icon (#60, #105); the words on hover.
			tag.icon = _intent_icon(foe.intent)
			tag.text = foe.name
			tag.tooltip_text = "%s: %s" % [foe.name, CombatState.intent_text(foe)] + ("\n" + ELITE_ABOUT[foe.elite] if foe.elite != "" else "")
			var bar: ProgressBar = tag.get_node("Health")
			bar.visible = not foe.glancing  # no health to whittle down (#69)
			bar.max_value = foe.type.max_health
			bar.value = foe.health
			var marks: Array = _state_marks(foe)
			if foe.shielded:
				marks.append(MARKS["guard"])
			if _state._drummed.has(foe):
				marks.append(MARKS["drummed"])
			_set_marks(tag.get_node("Marks"), marks)
			var odds: Label = tag.get_node("Odds")
			odds.visible = foe == _target and _hero != null and _state.can_hit(_hero, foe)
			if odds.visible:
				odds.text = "%d%%" % roundi(_state.hero_hit_chance(_hero) * 100)
			# Kept on screen and above the action panel (#147): a back-row
			# tag on a phone at Larger text would otherwise float off the top.
			var view := get_viewport().get_visible_rect()
			var floor_y: float = (_actions.get_global_rect().position.y if _actions.visible else view.end.y) - tag.size.y - 4.0
			var spot := screen - tag.size / 2.0
			# On the steep board camera the Brute's maul crosses the usual
			# label position. Leave room beside its model for the intent tag.
			var clearance: float = foe.node.get_meta("board_tag_clearance", 0.0)
			if _state.field and clearance > 0.0:
				var direction := 1.0 if screen.x <= view.get_center().x else -1.0
				var anchor: Vector3 = foe.node.global_position + Vector3.UP * lift
				var edge := camera.unproject_position(anchor + camera.global_basis.x * clearance * direction)
				spot.x = edge.x + (4.0 if direction > 0.0 else -tag.size.x - 4.0)
			var top: float = view.position.y + 14.0
			if keep_clear and keep_clear.modulate.a > 0.05 and keep_clear.text != "":
				var words: Rect2 = keep_clear.get_global_rect()
				if words.position.x < spot.x + tag.size.x and spot.x < words.end.x:
					top = maxf(top, words.end.y + 6.0)
			tag.position = Vector2(clampf(spot.x, view.position.x + 4.0, view.end.x - tag.size.x - 4.0), clampf(spot.y, top, maxf(top, floor_y)))
			# Two tags pushed to the same height (below the top line, say)
			# stack rather than overlap, while there's room above the actions.
			for i in placed.size():
				var mine := Rect2(tag.position, tag.size)
				var hit: Array = placed.filter(func(r: Rect2): return r.intersects(mine))
				if hit.is_empty() or hit[0].end.y + 4.0 > floor_y:
					break
				tag.position.y = hit[0].end.y + 4.0
			placed.append(Rect2(tag.position, tag.size))
			var reachable: bool = _hero == null or _state.can_hit(_hero, foe)
			tag.modulate = Color.WHITE if foe == _target else Color(1, 1, 1, 0.65 if reachable else 0.35)


func _set_marks(row: HBoxContainer, textures: Array) -> void:
	var shown: Array = row.get_children().map(func(c): return c.texture)
	if shown == textures:
		return
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()
	for texture in textures:
		var mark := TextureRect.new()
		mark.texture = texture
		mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mark.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mark.custom_minimum_size = Vector2(24, 24)  # legible on a phone (#147)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(mark)


## The #96 intention glyphs, with placeholders for the newer moves.
func _intent_icon(intent: int) -> Texture2D:
	match intent:
		CombatState.Intent.RUSH: return MARKS["rush"]
		CombatState.Intent.RECOVER: return MARKS["recover"]
		CombatState.Intent.BEAT: return MARKS["beat"]
		CombatState.Intent.SWOOP, CombatState.Intent.SWELL, CombatState.Intent.GRAB, CombatState.Intent.CURL, \
				CombatState.Intent.SNARE, CombatState.Intent.DRAIN, CombatState.Intent.RALLY, CombatState.Intent.BROOD:
			return MONSTER_INTENTS[intent]
		# Slice 2's deep monsters: their own marks (#166/#178).
		CombatState.Intent.REACH: return LONG_LUNGE
		CombatState.Intent.BITES: return Glyphs.intention(CombatState.Intent.BITE)
		CombatState.Intent.BIRTH: return BIRTHING
		CombatState.Intent.KEEN: return Glyphs.intention(CombatState.Intent.SCREECH)  # until its own mark
		# The Fungal Hollows' own (#320), with borrowed marks.
		CombatState.Intent.RISE: return MARKS["recover"]
		CombatState.Intent.SWEEP: return Glyphs.intention(CombatState.Intent.HEAVY)
		CombatState.Intent.THRUST: return LONG_LUNGE
		CombatState.Intent.BLOOM: return Glyphs.intention(CombatState.Intent.SCREECH)
		CombatState.Intent.SHOVE: return MARKS["rush"]  # until its own mark
		CombatState.Intent.PINNED: return MARKS["recover"]
	return Glyphs.intention(intent)


## How `hero`'s blows land: their weapon's kind; bare hands smash, and a
## sling (reach without a weapon) pierces.
static func strike_of(hero: Companion) -> String:
	if hero.weapon:
		return hero.weapon.strike
	return "pierce" if hero.has_reach() else "smash"


## Where an enemy is on screen (for slashes and numbers).
func _foe_point(foe) -> Vector2:
	var camera := get_viewport().get_camera_3d()
	if foe == null or foe.node == null or camera == null:
		return get_viewport_rect().size / 2.0
	var scale_y: float = foe.node.scale.y
	return camera.unproject_position(foe.node.global_position + Vector3(0, 0.45 * scale_y, 0))


## The middle of a hero's portrait card.
func _card_point(hero: Companion) -> Vector2:
	for card in _cards:
		if card.companion == hero:
			return card.global_position + Vector2(card.size.x / 2.0, card.size.y * 0.4)
	return get_viewport_rect().size / 2.0


func _note_health() -> void:
	_health_seen.clear()
	if _state == null:
		return
	for hero in _state.party.members:
		_health_seen[hero] = hero.health


## Every hero whose health changed since the last note gets a number on
## their card: red for a loss, green for a gain.
func _show_health_changes(extra_icon: Texture2D = null) -> void:
	for hero in _health_seen:
		var change: int = hero.health - _health_seen[hero]
		if change == 0:
			continue
		var at := _card_point(hero)
		var now := Time.get_ticks_msec()
		if now - _last_number.get(hero, -10000) < 700:
			at += Vector2(34, 26)  # don't land on the number still rising
		_last_number[hero] = now
		if change < 0:
			_fx.number(at + Vector2(0, -20), str(change), CombatFx.COLOR_HURT, CombatFx.NUMBER_SIZE, 0.1)
			if extra_icon:
				_fx.icon(at + Vector2(-40, 30), extra_icon, 34.0)
		else:
			_fx.number(at + Vector2(0, -20), "+%d" % change, CombatFx.COLOR_HEAL)
	_note_health()


func _select_target(foe) -> void:
	_target = foe
	_update_attack()
	_update_intent_line()


## "Goblin: winding up a heavy blow" for the selected enemy (#116).
func _update_intent_line() -> void:
	if _intent_label == null or _target == null:
		return
	_intent_icon_rect.texture = _intent_icon(_target.intent)
	var words: Array = ["%s: %s." % [_target.name, CombatState.intent_text(_target)]]
	words.append_array(_state_words(_target))
	if _state.field and _target.type.slow:
		words.append("Slow: it rests this turn." if _state.will_rest(_target) else "Slow: it acts this turn, then rests.")
	if _state.field and _target.marks(_state.party_cell):
		if _target.windup != "":
			words.append(CombatState.WINDUPS[_target.windup][1])  # owner playtest, 2026-12-02
		else:
			words.append("It will land where you stand: step away, or Brace.")  # #171
	_intent_label.text = " ".join(words)
	_rules_card.visible = show_rules and _target.type.intro != "" and _actions.visible
	_rules_label.text = _target.type.intro + "\n" + FLARE_NOTE.get(CombatState.flare_effect(_target), "")  # it names the monster itself


## Shows or hides the selected enemy's rules (#146). Costs no turn.
func toggle_rules() -> void:
	_rules_button.button_pressed = not _rules_button.button_pressed  # emits toggled


## What sets `foe` apart right now, as marks for its tag (#147): its elite
## kind, a stronger venom than a common spider's, and a state that changes
## what works against it (in the air, curled up, holding someone).
func _state_marks(foe) -> Array:
	var marks := []
	if foe.tasted:
		marks.append(STATE_MARKS["tastes_blood"])
	elif foe.elite != "":
		marks.append(ELITE_MARKS[foe.elite])
	elif _strong_venom(foe):
		marks.append(MARKS["venom"])
	if _airborne(foe):
		marks.append(STATE_MARKS["airborne"])
	if foe.curled:
		marks.append(STATE_MARKS["curled"])
	if foe.staggered:
		marks.append(STATE_MARKS["off_balance"])
	if _holding(foe) != null:
		marks.append(STATE_MARKS["holding"])
	if _state.is_dazzled(foe) or _state.is_squinting(foe):
		marks.append(TORCH.icon)  # in a flare's glare (#74)
	return marks


## The same, in words, for the selected enemy's line: readable by touch and
## keyboard, never only on hover.
func _state_words(foe) -> Array:
	var words := []
	if foe.tasted:
		words.append("Tasted blood when one of you fell: hits 1 harder.")
	elif foe.elite != "":
		words.append(ELITE_ABOUT[foe.elite])
	elif _strong_venom(foe):
		words.append("Its venom burns twice as hard.")
	if _airborne(foe):
		words.append("In the air: only reach can hit it.")
	if foe.curled:
		words.append("Curled up: blows barely scratch it.")
	if foe.staggered:
		words.append("Off balance: a dead head drags at the rest.")
	var held: Companion = _holding(foe)
	if held:
		words.append("Holding %s." % held.display_name)
	if foe.enraged:
		words.append("Enraged: hits harder.")
	if _state.is_dazzled(foe):
		words.append("Blinded: loses its next action.")
	elif _state.is_squinting(foe):
		words.append("Squinting: aims worse next time.")
	return words


func _strong_venom(foe) -> bool:
	return foe.type.tactic == EnemyType.Tactic.WEB_AND_VENOM and foe.type.venomous and foe.type.venom_damage >= 2


func _airborne(foe) -> bool:
	return foe.type.tactic == EnemyType.Tactic.SWOOPER and foe.in_back()


func _holding(foe) -> Companion:
	for hero in _state._grabbed:
		if _state._grabbed[hero] == foe and hero.is_alive():
			return hero
	return null


## Keyboard (#116): Tab, or the turn keys (A/D, ←/→), pick the next or
## previous enemy while choosing an action.
func _unhandled_input(event: InputEvent) -> void:
	if not visible or _state == null or not _actions.visible or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey and event.physical_keycode in [KEY_SLASH, KEY_F1]:
		toggle_rules()  # how the selected enemy fights (#146)
		get_viewport().set_input_as_handled()
		return
	var step := 0
	if event.is_action("ui_focus_next") or event.is_action("turn_right"):
		step = 1
	elif event.is_action("ui_focus_prev") or event.is_action("turn_left"):
		step = -1
	if step == 0:
		return
	var living: Array = _state.living_foes()
	if living.is_empty():
		return
	var i: int = living.find(_target)
	_select_target(living[(i + step + living.size()) % living.size()])
	get_viewport().set_input_as_handled()


## Attack only when the current hero can reach the target (#72).
func _update_attack() -> void:
	if _action_buttons == null or _state == null or _hero == null:
		return
	for button: Button in _action_buttons.get_children():
		if button.text == "Attack":
			button.disabled = only_action != "" or not _state.can_hit(_hero, _target)
		elif button.text == "Move":
			button.visible = _state.party.living_members().size() > 1
			button.disabled = only_action != ""
		elif button.text == "Retreat":
			button.disabled = only_action != "" or no_retreat


## The round, and each hero's fight conditions as icons on their card.
func _refresh() -> void:
	_turn_label.text = "Round %d" % _state.round
	var ongoing: bool = _state.result == CombatState.Result.ONGOING
	for card in _cards:
		var hero: Companion = card.companion
		if hero == null:
			continue
		var marks := []
		if ongoing and _state.is_webbed(hero):
			marks.append([MARKS["webbed"], "Webbed: their next move is clumsy"])
		if ongoing and _state.venom_turns(hero) > 0:
			marks.append([MARKS["venom"], "Venom: loses health each turn"])
		if ongoing and _state.is_grabbed(hero):
			marks.append([GRABBED_MARK, "Grabbed: loses their next turn struggling free, unless someone hits the one holding them"])
		if ongoing and _state.is_snared(hero):
			marks.append([SNARED_MARK, "Snared: acts last this round"])
		if ongoing and _state.is_defending(hero):
			marks.append([MARKS["guard"], "Defending: takes less damage"])
		card.set_marks(marks)


func _mark_turn(hero: Companion) -> void:
	for card in _cards:
		card.set_active(hero != null and card.companion == hero)


func _show_actions(shown: bool) -> void:
	_actions.visible = shown
	_action_buttons.visible = true
	_item_buttons.visible = false
	for button: Button in _action_buttons.get_children():
		button.disabled = only_action != "" and button.text != "Item"
	_update_attack()
	_update_intent_line()  # its intention may have changed since it acted
	if shown and only_action == "throw":
		_show_items()


## The Mage who can cast now (#170): the first conscious caster with casts.
func _caster() -> Companion:
	for hero: Companion in _state.party.living_members():
		if Spells.is_caster(hero) and hero.casts > 0:
			return hero
	return null


## The Mage's prayers, as the Item list shows items.
func _show_spells() -> void:
	for child in _item_buttons.get_children():
		child.queue_free()
	var caster := _caster()
	if caster != null:
		for id: String in Spells.known(caster):
			if not Spells.SPELLS[id]["fight"]:
				continue
			var button := _button("%s (%d)" % [Spells.name_of(id), caster.casts])
			button.tooltip_text = Spells.describe(id, caster)
			button.disabled = only_action != "" or (id == "bind" and (_target == null or not _target.is_alive()))
			if id == "mend" and _state.party.most_hurt() == null:
				button.disabled = true
			if id == "sin_eating" and Spells.sin_bearer(_state.party, caster) == null:
				button.disabled = true
			button.pressed.connect(func(): _action_chosen.emit({"kind": "cast", "spell": id, "caster": caster}))
			_item_buttons.add_child(button)
	var back := _button("Back")
	back.pressed.connect(func():
		_action_buttons.visible = not _state.field
		_field_buttons.visible = _state.field
		_item_buttons.visible = false)
	_item_buttons.add_child(back)
	_action_buttons.visible = false
	_field_buttons.visible = false
	_item_buttons.visible = true


func _show_items() -> void:
	for child in _item_buttons.get_children():
		child.queue_free()
	if _state.party.supplies.torch_lit():
		# Throw the burning torch: the target flees the flames (#59).
		var throw := _button("Throw torch")
		throw.pressed.connect(func(): _action_chosen.emit({"kind": "throw"}))
		_item_buttons.add_child(throw)
	# Flare the light at them all (#74): oil, or some of the torch.
	var supplies = _state.party.supplies
	var flare := _button("Flare (torch)" if supplies.torch_lit() else "Flare (%d oil)" % roundi(supplies.FLARE_OIL))
	flare.disabled = not supplies.can_flare() or only_action != ""
	if not supplies.can_flare():
		flare.text = "Too dark to flare" if not supplies.has_lantern or supplies.oil <= 0.0 else "Too little oil to flare"
	flare.tooltip_text = "Blinds them: beasts lose their next action, goblins and miners aim worse, lamp-eaters drink it."
	flare.pressed.connect(func(): _action_chosen.emit({"kind": "flare"}))
	_item_buttons.add_child(flare)
	for item: SupplyItem in _state.party.supplies.items:
		if item.effect == SupplyItem.Effect.BREW:  # thrown at the chosen foe (#175)
			var lob := _button("Throw %s ×%d" % [item.display_name.to_lower(), _state.party.supplies.count(item)])
			lob.icon = item.icon
			lob.disabled = only_action != ""
			lob.pressed.connect(func(): _action_chosen.emit({"kind": "brew", "item": item}))
			_item_buttons.add_child(lob)
			continue
		if item.effect == SupplyItem.Effect.ECHO:  # thrown at the chosen foe too
			var echo := _button("Throw %s ×%d" % [item.display_name.to_lower(), _state.party.supplies.count(item)])
			echo.icon = item.icon
			echo.tooltip_text = item.description
			echo.disabled = only_action != "" or _target == null or not _target.is_alive()
			echo.pressed.connect(func(): _action_chosen.emit({"kind": "echo", "item": item}))
			_item_buttons.add_child(echo)
			continue
		if not item.usable_in_combat:
			continue
		var reason: String = _state.party.cannot_use_reason(item, true)
		if reason == "" and item.effect == SupplyItem.Effect.CURE_VENOM and not _state.any_poison():
			reason = "No one is poisoned"
		var button := _button("%s ×%d" % [item.display_name, _state.party.supplies.count(item)] if reason == "" else reason)
		button.disabled = reason != "" or only_action != ""
		button.pressed.connect(func(): _action_chosen.emit({"kind": "item", "item": item}))
		_item_buttons.add_child(button)
	var back := _button("Back")
	back.disabled = only_action != ""
	back.pressed.connect(func():
		_action_buttons.visible = not _state.field
		_field_buttons.visible = _state.field
		_item_buttons.visible = false)
	_item_buttons.add_child(back)
	_action_buttons.visible = false
	_field_buttons.visible = false
	_item_buttons.visible = true


func _build() -> void:
	content = MarginContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["left", "top", "right", "bottom"]:
		content.add_theme_constant_override("margin_" + side, 16)
	add_child(content)
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(layer)

	_turn_label = _label("", 22, COLOR_TEXT)
	layer.add_child(_turn_label)

	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var style := UiTheme.Brass.panel(10)
	panel.add_theme_stylebox_override("panel", style)
	layer.add_child(panel)
	_actions = panel
	var rows := VBoxContainer.new()
	panel.add_child(rows)
	var intent_row := HBoxContainer.new()
	intent_row.add_theme_constant_override("separation", 8)
	_intent_icon_rect = TextureRect.new()
	_intent_icon_rect.custom_minimum_size = Vector2(28, 28)
	_intent_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_intent_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_intent_icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	intent_row.add_child(_intent_icon_rect)
	_intent_label = _label("", 18, COLOR_TEXT)
	_intent_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # a state or two can follow (#147)
	_intent_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	intent_row.add_child(_intent_label)
	_rules_button = Button.new()
	_rules_button.text = "?"
	_rules_button.toggle_mode = true
	_rules_button.focus_mode = Control.FOCUS_NONE
	_rules_button.custom_minimum_size = Vector2(44, 44)
	_rules_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_rules_button.add_theme_font_size_override("font_size", 22)
	_rules_button.tooltip_text = "How it fights (? or F1)"
	# Gold-edged so it's noticed (owner playtest: easy to miss).
	UiTheme.Brass.apply(_rules_button,UiTheme.Brass.Edge.RIGHT,6)
	_rules_button.add_theme_color_override("font_color", Color("f2d27a"))
	_rules_button.toggled.connect(func(on: bool):
		show_rules = on
		_update_intent_line())
	intent_row.add_child(_rules_button)
	_rules_card = PanelContainer.new()
	_rules_card.add_theme_stylebox_override("panel", style)
	_rules_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rules_card.visible = false
	_rules_label = _label("", 18, COLOR_TEXT)
	_rules_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rules_card.add_child(_rules_label)
	add_child(_rules_card)  # drawn over the tags while open (see _process)
	rows.add_child(intent_row)
	_action_buttons = HBoxContainer.new()
	_action_buttons.add_theme_constant_override("separation", 8)
	rows.add_child(_action_buttons)
	for spec in [["Attack", "attack"], ["Defend", "defend"], ["Move", "move"], ["Item", ""], ["Retreat", "retreat"]]:
		var button := _button(spec[0])
		var kind: String = spec[1]
		if kind == "":
			button.pressed.connect(_show_items)
		else:
			button.pressed.connect(func(): _action_chosen.emit({"kind": kind}))
		_action_buttons.add_child(button)
	# On the map (#171): one action for the whole party; stepping (the
	# movement pad) and turning (free) happen on the map itself.
	_field_buttons = HBoxContainer.new()
	_field_buttons.add_theme_constant_override("separation", 8)
	_field_buttons.visible = false
	rows.add_child(_field_buttons)
	# No Retreat on the map (owner 2026-10-31): you get away by moving - the
	# stairs, a door shut behind you, or out of their sight.
	# No Wait in a fight (owner, 2026-11-25: it adds little next to Brace);
	# Wait stays on the exploration pad, where a beat passes.
	for spec in [["Strike", "strike"], ["Shoot", "shoot"], ["Brace", "brace"], ["Cast", "cast"], ["Item", ""]]:
		var button := _button(spec[0])
		var kind: String = spec[1]
		if kind == "cast":
			button.pressed.connect(_show_spells)  # a Mage's prayers (#170)
			button.visible = false
		elif kind == "":
			button.pressed.connect(_show_items)
		else:
			button.pressed.connect(func(): _action_chosen.emit({"kind": kind}))
		_field_buttons.add_child(button)
	var tips := {"Strike": "Your front row strikes the enemy you face. Turning is free.",
		"Shoot": "Your back row's reach attacks the chosen enemy, along the line you face.",
		"Brace": "Everyone defends: heavy blows are turned aside.",
		"Cast": "Your Acolyte prays: a few casts each trip."}
	for button: Button in _field_buttons.get_children():
		button.tooltip_text = tips.get(button.text, "")
	_item_buttons = HBoxContainer.new()
	_item_buttons.add_theme_constant_override("separation", 8)
	_item_buttons.visible = false
	rows.add_child(_item_buttons)
	_actions.visible = false
	_fx = CombatFx.new()  # above everything else on the fight screen
	add_child(_fx)
	visible = false


func _button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(112, 56)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 20)
	return button


func _label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	return label
