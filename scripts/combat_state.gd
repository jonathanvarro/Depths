extends RefCounted
## Turn-based combat rules (#14), with no visuals: the combat screen drives
## it and animates the results, and tests can run it directly.
##
## Owner decisions: a hero's turn is attack, defend or use an item (magic
## later). Retreat is a trial of the owner's idea: flee to a random nearby
## spot at a cost of time and light. All numbers are first guesses to tune.

const GearModel := preload("res://scripts/gear_model.gd")
const Hollows := preload("res://scripts/hollows.gd")
const Supplies := preload("res://scripts/supplies.gd")

enum Result { ONGOING, VICTORY, DEFEAT, RETREAT }

## Hero hit chance adjusted by the lantern: light is an advantage (#10).
## Enemies see in the dark, so it doesn't affect them.
const LIGHT_ACCURACY := {Supplies.Light.BRIGHT: 0.1, Supplies.Light.STEADY: 0.0, Supplies.Light.DIM: -0.1, Supplies.Light.OUT: -0.25}
const MIN_HIT_CHANCE := 0.1
const MAX_HIT_CHANCE := 0.95
## Time each round costs (the lantern burns and strain builds meanwhile).
const ROUND_TIME := 1
## Time lost fleeing.
const RETREAT_TIME := 6

## Enemy tactics (#15).
## Spider web: the victim's next action is this much less accurate.
const WEB_PENALTY := 0.25
## Spider venom: damage at the start of the victim's turns, for this many
## turns. A new bite refreshes it rather than stacking.
const VENOM_DAMAGE := 1
const VENOM_TURNS := 2
## Rats may dart off once below half health; goblins may raise a shield.
const RAT_FLEE_CHANCE := 0.5
const GOBLIN_SHIELD_CHANCE := 0.4

## Enemy intentions (#60): every enemy shows what it will do on its next
## turn - the action, never the target - so Defend, targeting and items are
## real choices. Each is planned after the enemy acts (and at the start).
enum Intent { ATTACK, LUNGE, DART, WEB, BITE, SWING, HEAVY, SHIELD, KILLING_BLOW, SHOOT, BASH, BRACE, CALL, SCREECH, CLEAVER, RUSH, RECOVER, BEAT, SWOOP, SWELL, GRAB, CURL, SNARE, DRAIN, RALLY, BROOD, REACH, BITES, BIRTH, KEEN, RISE, SWEEP, THRUST, BLOOM, SHOVE, PINNED }
const INTENT_TEXT := {
	Intent.ATTACK: "attacking",
	Intent.LUNGE: "lunging",
	Intent.DART: "darting back",
	Intent.WEB: "spinning a web",
	Intent.BITE: "poised to bite",
	Intent.SWING: "swinging",
	Intent.HEAVY: "winding up a heavy blow",
	Intent.SHIELD: "raising a shield",
	Intent.KILLING_BLOW: "lining up a killing blow",
	Intent.SHOOT: "nocking an arrow",
	Intent.BASH: "readying a shield bash",
	Intent.BRACE: "bracing behind its shield",
	Intent.CALL: "calling for guards",
	Intent.SCREECH: "drawing breath to bellow",
	Intent.CLEAVER: "raising his staff",
	Intent.RUSH: "bunching to rush",
	Intent.RECOVER: "catching its breath",
	Intent.BEAT: "beating a war drum",
	Intent.SWOOP: "circling to swoop",
	Intent.SWELL: "swelling, about to burst",
	Intent.GRAB: "reaching to grab",
	Intent.CURL: "curling up",
	Intent.SNARE: "laying a snare",
	Intent.DRAIN: "drawn to your light",
	Intent.RALLY: "raising its horn to rally",
	Intent.BROOD: "calling her brood",
	Intent.REACH: "its jaw sliding forward",
	Intent.BITES: "every head snapping",
	Intent.BIRTH: "its belly opening",
	Intent.KEEN: "drawing a long, rising note",
	Intent.RISE: "its cords tightening",
	Intent.SWEEP: "drawing back for a sweep",
	Intent.THRUST: "levelling its spear",
	Intent.BLOOM: "its flower opening",
	Intent.SHOVE: "setting its shoulder to shove",
	Intent.PINNED: "caught on the spikes, wrenching free",
}
## The Executioner's wind-ups (owner playtest, 2026-12-02): stepping back
## was always the answer, so each heavy blow now asks for its own. The
## tiles it sweeps are marked (relative to where the party stands, facing
## him); the one answer is the tile or the guard it leaves alone.
## kind -> [intent words, how to get clear]
const WINDUPS := {
	"left": ["hauling the axe back to cut across your right", "Step left, out of the cut."],
	"right": ["hauling the axe back to cut across your left", "Step right, out of the cut."],
	"back": ["swinging the axe low and wide across the whole width", "Back away out of the sweep."],
	"brace": ["lowering his shoulder to crash through everything", "Nowhere to step: Brace for it."],
}
## Shoving a foe (owner playtest, 2026-12-02): the front row drives the foe
## ahead back a cell. A foe off balance (a brute catching its breath) always
## goes; otherwise big ones rarely do. Into a spiked wall it hangs there,
## helpless and taking double from every blow, for PINNED_TURNS of its turns.
const SHOVE_CHANCE := 0.7
const SHOVE_BIG_CHANCE := 0.25
const SHOVE_BIG_THREAT := 10
const SHOVE_SPIKE_DAMAGE := 5
const SHOVE_ROCK_DAMAGE := 2
const PINNED_TURNS := 2
const PINNED_MULTIPLIER := 2
## The Choir of One's keening (the Buried City, 2026-11-27): every standing
## hero's nerves fray this much.
const KEEN_STRAIN := 5.0
## The Fungal Hollows' own (#320, owner 2026-11-30). A fallen Shelfbound
## rises once with this share of its health, unless a blunt blow or fire
## felled it. A Fallen Explorer struck up close bursts spores this often,
## sickening the striker this long (hollows.gd rules: an Acolyte or the
## spore veil halves it). A Sentinel braces every this many turns, and its
## sweep hits each front-row hero this much lighter. The Flower Knight's
## leaf shield halves every blow after the first until its next turn; its
## thrust reaches the back row; once, at half health, it blooms and the
## pollen sickens every hero.
const RISE_SHARE := 0.4
const SPORE_CHANCE := 0.34
const SPORE_SICKNESS := 30
const SENTINEL_BRACE_EVERY := 3
const SWEEP_LIGHTER := 1
const BLOOM_SICKNESS := 40
## The rest of #140's monsters. A curled beetle takes at most this much
## from a blow. A snared hero acts last next round. A lamp-eater drinks
## this much oil, or this much of a torch's life. Hounds hit harder while
## another hound stands. The Broodmother calls this many hatchlings, once,
## and rages below half health. A gate captain's rally braces an ally.
const CURLED_DAMAGE := 1
const SNARE_INITIATIVE := 10
const DRAIN_OIL := 12.0
const DRAIN_TORCH := 12.0
const PACK_DAMAGE := 1
## The Court's vampires and blood (owner, 2026-12-02): they go for a bleeding
## hero past any guard and bite harder; a bite that lands opens a wound.
const BLOOD_FRENZY_DAMAGE := 2
const VAMPIRE_BITE_BLEED := 40
const BROOD_HATCHLINGS := 2
## The deep monsters (slice 2): the Underhound's long lunge hits this much
## harder; the Borrowed Pack has this many heads; the Marrow Shepherd's
## cage holds this many unfinished hounds.
const REACH_DAMAGE := 2
const HYDRA_HEADS := 3
const SHEPHERD_BIRTHS := 3
## New monsters (#140). A brute recovering from its heavy blow is wide open:
## blows land this much harder. A gas-bloat's burst: damage to the front
## and back rows and strain for all; killed from the back row, the gas
## mostly misses; set alight by a thrown torch, it flashes instead,
## burning the other foes more than the party.
const BRUTE_OPENING := 2
const GAS_DAMAGE := {"front": 2, "back": 1}
const GAS_STRAIN := 6.0
const FLASH_FOE_DAMAGE := 3
const FLASH_HERO_DAMAGE := 1
## Elites (#140, owner 2026-10-21): from floor 2, some foes carry one
## modifier and a coloured nameplate. They're worth a little more XP and
## hold most of the drop chance (trinkets.gd, gear_gen.gd). At most this
## many per fight.
const ELITE_CHANCE := {2: 0.06, 3: 0.18, 4: 0.18, 5: 0.25, 6: 0.28}  # nudged up 2026-10-25, after the free torches; floor 2 eased 2026-11-01 (was 0.12), floor 4 2026-11-02 (was 0.22)
const MAX_ELITES := {2: 1, 3: 2, 4: 2, 5: 2, 6: 2}
const ELITES := ["Hardened", "Savage", "Swift", "Venomous"]
## Random elites in ordinary fights (#140) gave way to named packs that
## patrol a floor (owner, 2026-11-22; elites.gd). Off in the game; a test or
## the bot can turn it back on per fight.
const RANDOM_ELITES := false
var random_elites := RANDOM_ELITES
const HARDENED_HEALTH := 1.5
const SAVAGE_DAMAGE := 1
const SWIFT_INITIATIVE := 3
## Deeper floors bite harder (owner, 2026-10-21): foes' health and damage
## scale by floor, the queen and her guards included.
const DEPTH_SCALE := {2: 1.0, 3: 1.15, 4: 1.15, 5: 1.35, 6: 1.45}  # was 3: 1.1, 4: 1.2 (retuned 2026-10-25 to ~24/30); floor 2 was 1.05 until 2026-11-01, floor 4 1.25 until 2026-11-02
## New monsters (#47): a great rat's rush hits harder; a drummer's beat
## makes each other goblin's next hit stronger.
const RUSH_DAMAGE := 2
const DRUM_DAMAGE := 1
## The fortress (#44). Guards brace now and then; the queen calls up to
## QUEEN_CALLS guards, screeches (strain for everyone) and swings a cleaver
## the coin decides. Below half health she's enraged: she steps forward,
## hits harder and swings the cleaver more often.
const GUARD_BRACE_CHANCE := 0.3
const GUARD_WALL_FACTOR := 0.5
const QUEEN_CALLS := 1
const QUEEN_CALL_CHANCE := 0.4
const QUEEN_CLEAVER_CHANCE := 0.25
const QUEEN_ENRAGED_CLEAVER_CHANCE := 0.45
const QUEEN_SCREECH_CHANCE := 0.15  # was 0.2 (balance report, owner 2026-10-19)
const SCREECH_STRAIN := 8.0  # was 15
const ENRAGED_DAMAGE := 2

## A foe joined mid-fight (the queen's guards): the screen adds its tag.
signal foe_joined(foe)
## Goblin: now and then a killing blow, decided by the coin (#77). Heads it
## misses; tails it hits double, past any guard, and leaves an injury.
## Defending the target, and luck, bend the odds.
const GOBLIN_KILLING_CHANCE := 0.1
const KILLING_DEFEND_BONUS := 0.2
const MAX_HEADS_CHANCE := 0.85
## Goblin: a telegraphed heavy blow hits this many times harder; a hero
## who Defends turns it aside completely.
const HEAVY_MULTIPLIER := 2
const GOBLIN_HEAVY_CHANCE := 0.3
## Spider: chance to spin another web after a bite.
const SPIDER_REWEB_CHANCE := 0.25


## One enemy in this fight.
class Foe:
	var type: EnemyType
	var name: String
	var health: int
	var node: Node3D  # set by the combat screen
	var fled := false
	var shielded := false  # goblin: halves damage until its next turn
	var has_webbed := false  # spider: opens with a web once
	var tasted := false  # tasted blood when a hero fell: a Savage of its own making
	var intent := Intent.ATTACK  # what it does next turn (#60)
	## Blows glance off: 0-1 damage and it never falls (the opening's
	## spider, which only fire drives off, #69). Its health isn't shown.
	var glancing := false
	var marked: Companion  # a killing blow's target, chosen before the coin
	var row_override := ""  # "front" once the enraged queen steps forward
	var enraged := false
	var calls := 0
	var elite := ""  # "Hardened", "Savage", "Swift" or "Venomous" (#140)
	var curled := false  # rock beetle: blows barely scratch it until its next turn
	var heads := 0  # Borrowed Pack: heads still biting (slice 2)
	var cell := Vector2i(-1, -1)  # where it stands, in a fight on the map (#171)
	var marked_cell := Vector2i(-1, -1)  # the tile its dangerous move will hit
	var gave_up := false  # lost the party's trail (#171): out of the fight
	var rested := false  # a slow foe: rested its last turn, acts the next
	var acted_once := false  # a slow foe has had its first turn
	var staggered := false  # Borrowed Pack: lost a head this turn (its pose)
	var downed := false  # Shelfbound: collapsed, and its cords will drag it up next turn
	var risen := false  # Shelfbound: it has risen once already
	var turns := 0  # Hollow Sentinel: its turns so far (it braces every third)
	var bloomed := false  # the Flower Knight: its one bloom
	var windup := ""  # the Executioner: which wind-up its heavy blow is (WINDUPS)
	var last_windup := ""
	var extra_marks: Array[Vector2i] = []  # more tiles its wind-up sweeps
	var pinned := 0  # shoved onto spikes: its turns left hanging there

	## Whether its marked blow will land on `c`.
	func marks(c: Vector2i) -> bool:
		return marked_cell != Vector2i(-1, -1) and (c == marked_cell or c in extra_marks)

	## Every tile its marked blow will land on.
	func marked_cells() -> Array[Vector2i]:
		var out: Array[Vector2i] = []
		if marked_cell != Vector2i(-1, -1):
			out.append(marked_cell)
			out.append_array(extra_marks)
		return out

	func in_back() -> bool:
		return (row_override if row_override != "" else type.row) == "back"

	func _init(enemy_type: EnemyType, label: String) -> void:
		type = enemy_type
		name = label
		health = enemy_type.max_health
		if enemy_type.tactic == EnemyType.Tactic.HYDRA:
			heads = HYDRA_HEADS

	## Still in the fight (not dead and not fled).
	func is_alive() -> bool:
		return health > 0 and not fled


var party  # party_state.gd
var foes: Array[Foe] = []
## Gear mastery earned this fight (#192/#193): Equipment -> points, capped
## per item per fight. main.gd and the playtest bot award it afterwards.
## A blow taken while bracing teaches armour and shield this much of a
## normal one (owner, 2026-11-12, #219).
const BRACED_MASTERY := 0.5
var mastery_gain := {}
var region := 1  # the floor's region, for how much a foe teaches
## Moves each foe made this fight, for the monster journal (#176): Foe -> [Intent].
var seen_moves := {}
## Kinds a revealing brew lit up this fight: the journal learns them (#175).
var studied: Array = []
## A fight on the map (#171 phase 2; DESIGN.md "The party as one unit"): the
## party is one unit in one cell, facing a way. Blows from the front land on
## the front row; from the side or behind, on the back row - harder from
## behind. Dangerous moves mark the party's tile and miss if it has moved.
var field := false
## The party got away on the map (stairs, or every foe lost the trail).
var escaped := false
var party_cell := Vector2i.ZERO
var facing := Vector2i.UP  # the way the front row faces
## How far a reaching or shooting attack carries along a straight line.
const FIELD_REACH := 2
## A blow from behind lands this much harder.
const REAR_DAMAGE := 1.5
## Moves that mark the tile they'll hit (so stepping off it avoids them).
const MARKED_INTENTS: Array[Intent] = [Intent.HEAVY, Intent.REACH, Intent.KILLING_BLOW, Intent.CLEAVER, Intent.THRUST, Intent.SHOVE]
## Moves that don't need to reach the party: summons, drums, shields...
const FAR_INTENTS: Array[Intent] = [Intent.PINNED, Intent.CALL, Intent.BROOD, Intent.BIRTH, Intent.BEAT, Intent.SHIELD, Intent.BRACE, Intent.RALLY, Intent.CURL, Intent.SCREECH, Intent.RECOVER, Intent.SWELL, Intent.DRAIN, Intent.KEEN, Intent.RISE, Intent.BLOOM]
## Whether a cell can be stood in or seen through (set by main.gd).
var open_cell := Callable()
## Optional: whether the wall on side `dir` of `cell` is spiked (Main).
var spiked := Callable()
## Optional legal terrain edge. Height differences are not walls to shoot
## through, nor a free melee connection between neighbouring cliff ledges.
var linked_cell := Callable()
var round := 1
var result := Result.ONGOING
var rng := RandomNumberGenerator.new()

var _order: Array = []  # Companion or Foe, this round's acting order
## Who moves first in round one (#73): "party" after striking first, "foes"
## when they heard you coming; "" goes by initiative as usual.
var opening := ""
var _turn := 0
var _defending := {}  # Companion -> true until their next turn
var _webbed := {}  # Companion -> true until their next action
var _venom := {}  # Companion -> turns left
var _venom_damage := {}  # Companion -> damage per tick (a venom spider's is worse)
var _opened := {}  # Companion -> true after their first attack (opening shot, #47)
const Progression := preload("res://scripts/progression.gd")
const StrainRules := preload("res://scripts/strain.gd")
var _dazzled := {}  # Foe -> true: a flare costs it its next action (#74)
var _bound := {}  # Foe -> turns it is held in place by a Mage's Bind (#170)
var _squinting := {}  # Foe -> true: worse aim on its next action (#74)
var _drummed := {}  # Foe -> true: their next hit is stronger (goblin drummer)
var _grabbed := {}  # Companion -> Foe holding them (hollow miner, #140)
## [rescuer, freed, foe name] each time a hero's blow freed another from a
## grip (#118: the freed hero remembers it).
var rescues: Array = []
var depth_scale := 1.0  # see prepare()
var floor_depth := 1  # the floor this fight is on (prepare)
## Killers evolve (#177) from this floor down; 1: everywhere (the live rule).
## The playtest bot can raise it to test balance.
var taste_from := 1
var _snared := {}  # Companion -> true: acts last next round (goblin trapper)
var _snared_this_round := {}  # who's acting last now, for the card's mark
## Things that happened between actions (venom ticking...). The combat
## screen shows and clears these after each advance().
var events: PackedStringArray = []


## The kinds the fight started with, in order (foes[i] is base_types[i]):
## summons join after them.
var base_types: Array[EnemyType] = []


## Who from the starting group is still standing (not fled), as their own
## unscaled kinds: what a room holds after a retreat (#188: the dead stay
## dead, so a retreat can't reset a fight for more purses and mastery).
## The starting group still on its feet, whether it fought on or fell back
## to its post (a lair's arena, owner playtest 2026-12-02).
func standing() -> Array[EnemyType]:
	var left: Array[EnemyType] = []
	for i in mini(base_types.size(), foes.size()):
		if foes[i].health > 0:
			left.append(base_types[i])
	return left


func survivors() -> Array[EnemyType]:
	var left: Array[EnemyType] = []
	for i in mini(base_types.size(), foes.size()):
		if foes[i].is_alive() and not foes[i].fled:
			left.append(base_types[i])
	return left


func _init(party_state, enemy_types: Array[EnemyType]) -> void:
	party = party_state
	base_types = enemy_types.duplicate()
	rng.randomize()
	var seen := {}
	for type in enemy_types:
		seen[type] = seen.get(type, 0) + 1
	var numbered := {}
	for type in enemy_types:
		numbered[type] = numbered.get(type, 0) + 1
		var label := type.display_name if seen[type] == 1 else "%s %d" % [type.display_name, numbered[type]]
		foes.append(Foe.new(type, label))
	for foe in foes:
		if foe.type.tactic == EnemyType.Tactic.SWOOPER:
			foe.row_override = "back"  # a bat starts in the air
		plan(foe)
	_build_order()


## Sets the fight up for its floor (#140): deeper foes are tougher, and
## some become elites. `kind`: "", "gate" or "queen" (set fights have no
## elites). The game and the playtest bot both call this, so they match.
## Monster kinds (display names) the party has beaten before: only those
## can come as elites, so a Savage goblin never comes before a plain one
## (owner playtest, #226). null: any kind can (tests that build fights).
var beaten = null


func prepare(depth: int, kind := "") -> void:
	depth_scale = DEPTH_SCALE.get(depth, 1.0)
	floor_depth = depth
	region = GearModel.region_of(depth)
	for foe in foes:
		_scale(foe)
	if kind == "" and random_elites:
		var chance: float = ELITE_CHANCE.get(depth, 0.0)
		var made := 0
		for foe in foes:
			if made < MAX_ELITES.get(depth, 0) and rng.randf() < chance and (beaten == null or foe.type.display_name in beaten):
				make_elite(foe, ELITES[rng.randi_range(0, ELITES.size() - 1)])
				made += 1
	# Their first moves were planned when the fight was set up; planning
	# again here skipped each pattern's opening (the Broodmother bit before
	# calling her brood, the captain swung before rallying, #145). The order
	# is rebuilt for a Swift elite.
	_build_order()


## Deeper, tougher: health and damage times the floor's scale.
func _scale(foe: Foe) -> void:
	if is_equal_approx(depth_scale, 1.0):
		return
	var type: EnemyType = foe.type.duplicate()
	type.max_health = roundi(type.max_health * depth_scale)
	type.damage_min = roundi(type.damage_min * depth_scale)
	type.damage_max = roundi(type.damage_max * depth_scale)
	foe.type = type
	foe.health = type.max_health


## Makes `foe` an elite of `kind`. Its kind keeps its own name for contracts
## and the expedition record; the fight shows "Hardened goblin".
func make_elite(foe: Foe, kind: String) -> void:
	var type: EnemyType = foe.type.duplicate()
	match kind:
		"Hardened":
			type.max_health = roundi(type.max_health * HARDENED_HEALTH)
		"Savage":
			type.damage_min += SAVAGE_DAMAGE
			type.damage_max += SAVAGE_DAMAGE
		"Swift":
			type.initiative += SWIFT_INITIATIVE
	type.threat += 1  # a little more to learn from
	foe.type = type
	foe.health = type.max_health
	foe.elite = kind
	foe.name = "%s %s" % [kind, foe.name.substr(0, 1).to_lower() + foe.name.substr(1)]


## A slumber brew (#175): the foe loses its next turn, as a dazzle does.
func put_to_sleep(foe: Foe) -> void:
	_dazzled[foe] = "asleep"


## Throws a brew at `target` (#175); see brews.gd.
func hero_throw_brew(hero: Companion, target: Foe, brew: SupplyItem) -> Dictionary:
	_webbed.erase(hero)
	var out: Dictionary = load("res://scripts/brews.gd").throw_at(self, brew, target)
	_check_end()
	return out


## Killers evolve (#177, owner 2026-10-30): a foe that downs a hero becomes
## a Savage elite on the spot, keeping the wounds it already has.
func _taste_blood(foe: Foe) -> void:
	var health := foe.health
	make_elite(foe, "Savage")
	foe.tasted = true
	foe.health = mini(health, foe.type.max_health)


## Picks what `foe` will do on its next turn (shown to the player).
## Call again after changing a foe's state from outside (e.g. has_webbed).
func plan(foe: Foe) -> void:
	foe.windup = ""
	foe.extra_marks.clear()
	if foe.pinned > 0:
		foe.intent = Intent.PINNED
		foe.marked_cell = Vector2i(-1, -1)
		return
	_plan(foe)
	foe.marked_cell = party_cell if field and foe.intent in MARKED_INTENTS else Vector2i(-1, -1)
	if field and foe.intent == Intent.HEAVY and foe.type.windups:
		_wind_up(foe)


## A wind-up sweeps its tiles whoever stands there (owner, 2026-12-02): any
## other foe on them takes the blow too. Returns [[Foe, damage], ...].
func _cleave(foe: Foe) -> Array:
	var out := []
	for other in living_foes():
		if other != foe and foe.marks(other.cell):
			var damage := rng.randi_range(foe.type.damage_min, foe.type.damage_max) * HEAVY_MULTIPLIER
			damage = maxi(1, damage - other.type.armour)
			other.health = maxi(0, other.health - damage)
			out.append([other, damage])
	return out


## The party's left and right, standing where it does and facing `foe`.
func _sides(foe: Foe) -> Array[Vector2i]:
	var toward := foe.cell - party_cell
	if absi(toward.x) + absi(toward.y) != 1:
		toward = facing
	return [Vector2i(toward.y, -toward.x), Vector2i(-toward.y, toward.x)]


## Picks one of WINDUPS (never the same twice running) and marks the tiles it
## sweeps. It doesn't care where the walls are: standing with rock at your
## side or back is the party's own risk (owner, 2026-12-02).
func _wind_up(foe: Foe) -> void:
	var sides := _sides(foe)
	var left: Vector2i = party_cell + sides[0]
	var right: Vector2i = party_cell + sides[1]
	var toward := foe.cell - party_cell
	var back: Vector2i = party_cell - (toward if absi(toward.x) + absi(toward.y) == 1 else facing)
	var safe := {"left": left, "right": right, "back": back}
	var choices: Array[String] = []
	for kind: String in WINDUPS:
		if kind != foe.last_windup:
			choices.append(kind)
	var kind: String = choices[rng.randi_range(0, choices.size() - 1)]
	foe.windup = kind
	foe.last_windup = kind
	foe.marked_cell = party_cell
	for cell: Vector2i in [left, right, back]:
		if kind == "brace" or cell != safe[kind]:
			foe.extra_marks.append(cell)


func _plan(foe: Foe) -> void:
	var hurt := foe.health * 2 < foe.type.max_health
	if foe.downed:
		foe.intent = Intent.RISE  # a fallen Shelfbound's cords drag it up (#320)
		return
	match foe.type.tactic:
		EnemyType.Tactic.DARTING:
			foe.intent = Intent.DART if hurt and not foe.glancing and rng.randf() < RAT_FLEE_CHANCE else Intent.LUNGE
		EnemyType.Tactic.WEB_AND_VENOM:
			var reweb := foe.intent == Intent.BITE and rng.randf() < foe.type.web_chance
			foe.intent = Intent.WEB if not foe.has_webbed or reweb else Intent.BITE
		EnemyType.Tactic.CUNNING:
			if not foe.shielded and foe.health * 2 <= foe.type.max_health and rng.randf() < GOBLIN_SHIELD_CHANCE:
				foe.intent = Intent.SHIELD
			elif foe.intent not in [Intent.HEAVY, Intent.KILLING_BLOW] and rng.randf() < GOBLIN_KILLING_CHANCE:
				foe.intent = Intent.KILLING_BLOW
			elif foe.intent not in [Intent.HEAVY, Intent.KILLING_BLOW] and rng.randf() < GOBLIN_HEAVY_CHANCE:
				foe.intent = Intent.HEAVY
			else:
				foe.intent = Intent.SWING
		EnemyType.Tactic.ARCHER:
			foe.intent = Intent.SHOOT
		EnemyType.Tactic.RUSHER:
			foe.intent = Intent.RECOVER if foe.intent == Intent.RUSH else Intent.RUSH
		EnemyType.Tactic.DRUMMER:
			foe.intent = Intent.SWING if foe.intent == Intent.BEAT else Intent.BEAT
		EnemyType.Tactic.GUARD:
			foe.intent = Intent.BRACE if not foe.shielded and foe.intent != Intent.BRACE and rng.randf() < GUARD_BRACE_CHANCE else Intent.BASH
		EnemyType.Tactic.QUEEN:
			if not foe.enraged and foe.health * 2 <= foe.type.max_health:
				foe.enraged = true
				foe.row_override = "front"
				events.append("The Goblin King roars and storms forward, enraged!")
			var guards := living_foes().filter(func(f: Foe): return f.type.tactic == EnemyType.Tactic.GUARD).size()
			var cleaver := QUEEN_ENRAGED_CLEAVER_CHANCE if foe.enraged else QUEEN_CLEAVER_CHANCE
			var roll := rng.randf()
			if foe.type.summons and foe.calls < QUEEN_CALLS and guards < 2 and foe.intent != Intent.CALL and roll < QUEEN_CALL_CHANCE:
				foe.intent = Intent.CALL
			elif foe.intent != Intent.CLEAVER and rng.randf() < cleaver and (not field or side_of(foe) != "far"):
				foe.intent = Intent.CLEAVER  # on the board, only once he's beside you (#257)
			elif foe.intent != Intent.SCREECH and rng.randf() < QUEEN_SCREECH_CHANCE:
				foe.intent = Intent.SCREECH
			else:
				foe.intent = Intent.SWING
		EnemyType.Tactic.SWOOPER:
			foe.intent = Intent.SWOOP if foe.in_back() else Intent.BITE
		EnemyType.Tactic.BRUTE:
			match foe.intent:
				Intent.SWING: foe.intent = Intent.HEAVY
				Intent.HEAVY: foe.intent = Intent.RECOVER
				Intent.RECOVER: foe.intent = Intent.SHOVE if foe.type.shoves else Intent.SWING
				_: foe.intent = Intent.SWING
		EnemyType.Tactic.BLOAT:
			foe.intent = Intent.SWELL if hurt else Intent.ATTACK
		EnemyType.Tactic.GRABBER:
			var holding := _grabbed.values().has(foe)
			foe.intent = Intent.SWING if holding or foe.intent == Intent.GRAB else Intent.GRAB
		EnemyType.Tactic.CURLER:
			foe.intent = Intent.CURL if foe.intent == Intent.BITE else Intent.BITE
		EnemyType.Tactic.TRAPPER:
			foe.intent = Intent.SHOOT if foe.intent == Intent.SNARE else Intent.SNARE
		EnemyType.Tactic.DRAINER:
			foe.intent = Intent.DRAIN if party.supplies.light_band() != Supplies.Light.OUT else Intent.BITE
		EnemyType.Tactic.PACK:
			foe.intent = Intent.LUNGE
		EnemyType.Tactic.BROOD:
			if not foe.enraged and hurt:
				foe.enraged = true
				events.append("The %s shrieks and lunges, enraged!" % foe.name.to_lower())
			foe.intent = Intent.BROOD if foe.calls == 0 and foe.intent != Intent.BROOD and not foe.enraged else Intent.BITE
		EnemyType.Tactic.CAPTAIN:
			match foe.intent:
				Intent.RALLY: foe.intent = Intent.HEAVY
				Intent.HEAVY: foe.intent = Intent.SWING
				_: foe.intent = Intent.RALLY if living_foes().size() > 1 else Intent.HEAVY
		EnemyType.Tactic.LUNGER:
			foe.intent = Intent.REACH if foe.intent == Intent.BITE else Intent.BITE
		EnemyType.Tactic.HYDRA:
			foe.intent = Intent.BITES
		EnemyType.Tactic.CHOIR:
			foe.intent = Intent.ATTACK if foe.intent == Intent.KEEN else Intent.KEEN
		# The Fungal Hollows' own (#320).
		EnemyType.Tactic.RISER, EnemyType.Tactic.SPORER:
			foe.intent = Intent.SWING
		EnemyType.Tactic.SENTINEL:
			foe.intent = Intent.BRACE if (foe.turns + 1) % SENTINEL_BRACE_EVERY == 0 else Intent.SWEEP
		EnemyType.Tactic.VAMPIRE:  # the Court's vampires (2026-12-02)
			if foe.type.summons and foe.calls < 1 and hurt and living_foes().size() < 4:
				foe.intent = Intent.CALL
			else:
				foe.intent = Intent.BITE
		EnemyType.Tactic.KNIGHT:
			if not foe.bloomed and foe.health * 2 <= foe.type.max_health:
				foe.intent = Intent.BLOOM
			else:
				foe.intent = Intent.SWING if foe.intent == Intent.THRUST else Intent.THRUST
		EnemyType.Tactic.SHEPHERD:
			var room := living_foes().size() < 4
			foe.intent = Intent.BIRTH if foe.calls < SHEPHERD_BIRTHS and foe.intent != Intent.BIRTH and room else Intent.SWING
		_:
			foe.intent = Intent.ATTACK


## The queen's call: another guard joins the fight.
func _call_guard(queen: Foe) -> Dictionary:
	queen.calls += 1
	# By name: depth scaling gives each foe its own copy of its kind (#140).
	var count := foes.filter(func(f: Foe): return f.type.display_name == queen.type.summons.display_name).size() + 1
	var guard := Foe.new(queen.type.summons, "%s %d" % [queen.type.summons.display_name, count])
	_scale(guard)
	foes.append(guard)
	plan(guard)
	foe_joined.emit(guard)
	return {"target": null, "hit": false, "damage": 0, "injury": null,
			"text": "The King bellows - %s rushes in to guard him!" % guard.name.to_lower()}


func _screech(queen: Foe) -> Dictionary:
	for hero: Companion in party.living_members():
		hero.change_strain(SCREECH_STRAIN)
	return {"target": null, "hit": false, "damage": 0, "injury": null,
			"text": "The King's bellow rattles everyone's nerves."}


## The coin's result for the next killing blow: 1 heads, 0 tails, -1 not
## flipped (then it's rolled here, e.g. in simulations).
var coin := -1


## Picks who a killing blow is aimed at, so the coin's odds can show.
func prepare_killing_blow(foe: Foe) -> Companion:
	foe.marked = _choose_target(foe)
	return foe.marked


func killing_blow_odds(target: Companion) -> float:
	var chance: float = 0.5 + party.luck()[0]
	if target and is_defending(target):
		chance += KILLING_DEFEND_BONUS
	return minf(chance, MAX_HEADS_CHANCE)


func _killing_blow(foe: Foe) -> Dictionary:
	var target: Companion = foe.marked if foe.marked and foe.marked.is_alive() else _choose_target(foe)
	foe.marked = null
	var outcome := {"target": target, "hit": false, "damage": 0, "injury": null}
	if target == null:
		return outcome
	var heads: bool = coin == 1 if coin != -1 else rng.randf() < killing_blow_odds(target)
	coin = -1
	if heads:
		outcome["text"] = "The %s's %s whistles past %s!" % [foe.name.to_lower(), "staff" if foe.intent == Intent.CLEAVER else "killing blow", target.display_name]
		return outcome
	var damage: int = maxi(1, foe.type.damage_max * HEAVY_MULTIPLIER - target.damage_reduction())
	target.change_health(-damage)
	outcome["hit"] = true
	outcome["damage"] = damage
	outcome["text"] = "The %s's %s lands on %s for %d!" % [foe.name.to_lower(), "staff" if foe.intent == Intent.CLEAVER else "killing blow", target.display_name, damage]
	if target.is_alive() and not foe.type.injuries.is_empty():
		var injury: Injury = foe.type.injuries[rng.randi_range(0, foe.type.injuries.size() - 1)]
		if target.add_injury(injury):
			outcome["injury"] = injury
			outcome["text"] += " %s suffers a %s!" % [target.display_name, injury.display_name.to_lower()]
	if not target.is_alive():
		outcome["text"] += _fall_text(target)
	_check_end()
	return outcome


## How the intent reads on screen, e.g. "winding up a heavy blow".
static func intent_text(foe) -> String:
	if foe.intent == Intent.HEAVY and foe.windup != "":
		return WINDUPS[foe.windup][0]
	return INTENT_TEXT[foe.intent]


## Whoever acts now: a Companion or a Foe.
func current_actor():
	return _order[_turn] if _turn < _order.size() else null


func living_foes() -> Array[Foe]:
	return foes.filter(func(f: Foe): return f.is_alive())


func is_defending(hero: Companion) -> bool:
	return _defending.has(hero)


## Moves to the next living actor, starting a new round (and spending its
## time) when everyone has acted.
func advance() -> void:
	_check_end()
	if result != Result.ONGOING:
		return
	_turn += 1
	while true:
		if _turn >= _order.size():
			round += 1
			party.advance_time(ROUND_TIME)
			_check_end()
			if result != Result.ONGOING:
				return
			_build_order()
			_turn = 0
		var actor = _order[_turn]
		if actor.is_alive():
			if actor is Companion:
				_defending.erase(actor)  # a defence lasts until their next turn
				_tick_venom(actor)
				_check_end()
				if result != Result.ONGOING:
					return
				if actor.is_alive() and is_grabbed(actor):
					# Held fast (#140): the turn goes on struggling, and
					# they wrench free at the end of it (#143).
					events.append("%s struggles in the %s's grip and wrenches free." % [actor.display_name, _grabbed[actor].name.to_lower()])
					_grabbed.erase(actor)
				elif actor.is_alive():
					return
			else:
				actor.shielded = false  # a shield lasts until its next turn
				actor.curled = false  # and a beetle unfolds
				return
		_turn += 1


## A goblin guard stands in front: those behind it take half damage (#44).
func guard_wall_up() -> bool:
	return living_foes().any(func(f: Foe): return f.type.tactic == EnemyType.Tactic.GUARD and not f.in_back())


# --- Rows (#72) -------------------------------------------------------
# The front row takes melee and shields the back. A row stands alone (no
# one left in front of it) counts as the front.

func hero_in_front(hero: Companion) -> bool:
	return hero.row == "front" or not party.living_members().any(func(h: Companion): return h.row == "front")


func foe_in_front(foe: Foe) -> bool:
	return not foe.in_back() or not living_foes().any(func(f: Foe): return not f.in_back())


## Where `foe` stands relative to the party: "front", "side", "rear", or
## "far" (not beside it). A distant foe in a straight line counts by its
## direction when it reaches (see in_line).
func side_of(foe: Foe) -> String:
	var d := foe.cell - party_cell
	if absi(d.x) + absi(d.y) != 1 or linked_cell.is_valid() and not linked_cell.call(party_cell,foe.cell):
		return "far"
	return "front" if d == facing else ("rear" if d == -facing else "side")


## A straight, open line from the party to `foe`, at most `reach` cells.
## Returns the direction of the line, or Vector2i.ZERO.
func line_to(foe: Foe, reach := FIELD_REACH) -> Vector2i:
	var d := foe.cell - party_cell
	if (d.x != 0 and d.y != 0) or d == Vector2i.ZERO or absi(d.x) + absi(d.y) > reach:
		return Vector2i.ZERO
	var step := Vector2i(signi(d.x), signi(d.y))
	var cell := party_cell + step
	var previous := party_cell
	while cell != foe.cell:
		if linked_cell.is_valid() and not linked_cell.call(previous,cell): return Vector2i.ZERO
		if open_cell.is_valid() and not open_cell.call(cell):
			return Vector2i.ZERO
		if foes.any(func(f: Foe): return f.is_alive() and f.cell == cell):
			return Vector2i.ZERO  # another foe stands in the way
		previous = cell
		cell += step
	if linked_cell.is_valid() and not linked_cell.call(previous,foe.cell): return Vector2i.ZERO
	return step


## The foe in the cell the front row faces, or null.
func foe_ahead() -> Foe:
	for foe in living_foes():
		if foe.cell == party_cell + facing and (not linked_cell.is_valid() or linked_cell.call(party_cell,foe.cell)):
			return foe
	return null


## Whether the foe's blow comes from behind the party.
func from_behind(foe: Foe) -> bool:
	return field and line_to(foe, FIELD_REACH) == -facing


## Whether `foe` can act against the party from where it stands.
func foe_in_range(foe: Foe) -> bool:
	if not field or foe.intent in FAR_INTENTS:
		return true
	if foe.intent == Intent.HEAVY and foe.windup != "":
		return true  # a wind-up is committed: it sweeps its tiles, whoever's there
	if side_of(foe) != "far":
		return true
	# The Goblin King's long reach is the dark stage's back row; on the board
	# he walks up to swing his staff (#257), his guards meeting you first.
	var long_reach: bool = foe.type.reach_back and foe.type.tactic != EnemyType.Tactic.QUEEN
	var reaches: bool = long_reach or foe.type.tactic == EnemyType.Tactic.ARCHER or foe.intent in [Intent.REACH, Intent.SWOOP, Intent.SHOOT, Intent.THRUST]
	return reaches and line_to(foe) != Vector2i.ZERO


## Whether `hero` can attack `foe` from where they stand.
func can_hit(hero: Companion, foe: Foe) -> bool:
	if not foe.is_alive():
		return false
	if field:
		# The front row strikes the foe it faces; reach carries along the
		# line ahead, from either row.
		if hero_in_front(hero) and foe == foe_ahead():
			return true
		return hero.has_reach() and line_to(foe) == facing
	if not hero_in_front(hero) and not hero.has_reach():
		return false  # back row without reach: defend or use items
	return foe_in_front(foe) or hero.has_reach()


func targets_for(hero: Companion) -> Array[Foe]:
	return living_foes().filter(func(f: Foe): return can_hit(hero, f))


## Whether `foe` can strike `hero` (melee reaches only the front; a bat's
## swoop reaches anyone).
func foe_can_reach(foe: Foe, hero: Companion) -> bool:
	if field:
		# Direction is the formation: the front takes blows from ahead, the
		# back row from the sides and behind (if there's no back row, anyone).
		var side := side_of(foe)
		if side == "far":
			var line := line_to(foe)
			side = "front" if line == facing else ("rear" if line == -facing else "side")
		if foe.intent == Intent.SWOOP:
			return true
		if side == "front":
			return hero_in_front(hero)
		var back: Array = party.living_members().filter(func(h: Companion): return h.row == "back")
		return back.is_empty() or hero.row == "back"
	return foe.type.reach_back or foe.intent in [Intent.SWOOP, Intent.REACH, Intent.THRUST] or hero_in_front(hero)


## Held by a hollow miner (#140): loses their next turn struggling free,
## unless someone hits the miner first (#143).
func is_grabbed(hero: Companion) -> bool:
	if not _grabbed.has(hero):
		return false
	if not _grabbed[hero].is_alive():
		_grabbed.erase(hero)
		return false
	return true


## A grabber took a blow: everyone it held is free. `by`: whose blow.
func _release(foe: Foe, by: Companion = null) -> void:
	for hero in _grabbed.keys():
		if _grabbed[hero] == foe:
			_grabbed.erase(hero)
			if by and by != hero:
				rescues.append([by, hero, foe.name])


## Steps to the other row; takes the hero's turn.
func hero_move(hero: Companion) -> String:
	hero.row = "back" if hero.row == "front" else "front"
	_webbed.erase(hero)
	hero.emit_changed()
	return "%s steps to the %s." % [hero.display_name, hero.row]


func hero_hit_chance(hero: Companion) -> float:
	var chance: float = hero.hit_accuracy() * hero.effectiveness() + LIGHT_ACCURACY[party.effective_light_band()]
	# A trinket or boon that favours bright light, and pays for the dark (#135).
	match party.effective_light_band():
		Supplies.Light.BRIGHT:
			chance += hero.boon_total("light_accuracy")
		Supplies.Light.DIM, Supplies.Light.OUT:
			chance -= hero.boon_total("light_accuracy")
	if is_webbed(hero):
		chance -= WEB_PENALTY
	return clampf(chance, MIN_HIT_CHANCE, MAX_HIT_CHANCE)


func is_webbed(hero: Companion) -> bool:
	return _webbed.has(hero)


func venom_turns(hero: Companion) -> int:
	return _venom.get(hero, 0)


## Returns {"hit": bool, "damage": int, "killed": bool, "text": String}.
func hero_attack(hero: Companion, target: Foe) -> Dictionary:
	var outcome := {"hit": false, "damage": 0, "killed": false}
	if not can_hit(hero, target):
		outcome["text"] = "%s can't reach the %s from there." % [hero.display_name, target.name.to_lower()]
		return outcome
	var hit := rng.randf() < hero_hit_chance(hero)
	_webbed.erase(hero)  # the web only spoils one action
	if hit and target.glancing:
		var scratch := rng.randi_range(0, 1)
		target.health = maxi(1, target.health - scratch)
		outcome = {"hit": true, "damage": scratch, "killed": false, "glanced": true}
		outcome["text"] = "%s's blow glances off the %s's hard legs." % [hero.display_name, target.name.to_lower()]
	elif hit:
		var reach := hero.attack_range()
		var damage := maxi(1, roundi(rng.randi_range(reach.x, reach.y) * hero.effectiveness()))
		if hero.trait_id == "grudge" and target.type.display_name.begins_with("Goblin"):
			damage += 1  # Corin's grudge (#95)
		if hero.has_talent("berserker") and hero.health * 2 < hero.effective_max_health():
			damage += 2
		if hero.health * 2 < hero.effective_max_health():
			damage += int(hero.boon_total("low_health_damage"))  # a bloodstone (#135)
		if hero.row == "back":
			damage += int(hero.boon_total("back_row_damage"))  # a slinger's ring
		if hero.has_talent("opening_shot") and not _opened.has(hero):
			damage += 2
		if not _opened.has(hero):
			Progression.note_deed(hero, "opened")  # first blow of the fight (#233)
		if hero.health * 2 < hero.effective_max_health():
			Progression.note_deed(hero, "fought_hurt")
		Progression.note_deed(hero, "hits")
		_opened[hero] = true
		if target.type.tactic == EnemyType.Tactic.BRUTE and target.intent == Intent.RECOVER:
			damage += BRUTE_OPENING  # a brute catching its breath is wide open (#140)
		if target.pinned > 0:
			damage *= PINNED_MULTIPLIER  # hanging on the spikes, helpless
		damage = _versus_armour(hero.weapon, target, damage)  # #192
		if target.curled:
			damage = mini(damage, CURLED_DAMAGE)  # a curled beetle: a scratch at most
		if target.shielded:
			damage = maxi(1, damage / 2)
		if target.in_back() and guard_wall_up():
			damage = maxi(1, floori(damage * GUARD_WALL_FACTOR))
		target.health = maxi(0, target.health - damage)
		_release(target, hero)
		var collapsed := _collapse(target, hero)
		outcome = {"hit": true, "damage": damage, "killed": not target.is_alive(), "downed": collapsed}
		outcome["text"] = "%s strikes the %s for %d.%s" % [hero.display_name, target.name.to_lower(), damage, " It falls." if outcome["killed"] else ""]
		if collapsed:
			outcome["text"] += " It collapses - but the cords in its bones are still twitching."
		if target.is_alive() and target.type.tactic == EnemyType.Tactic.KNIGHT and not target.shielded:
			target.shielded = true  # the leaf shield comes up after the first blow (#320)
			outcome["text"] += " The knight turns its leaf shield to meet the next blow."
		if target.type.tactic == EnemyType.Tactic.SPORER and hero_in_front(hero) and not hero.has_reach() and rng.randf() < SPORE_CHANCE:
			var units: int = Hollows.sickness_for(party, SPORE_SICKNESS)
			Hollows.sicken(hero, units)
			outcome["spores"] = true
			outcome["text"] += " Its growth bursts - spores in %s's face." % hero.display_name
		_credit(hero.weapon, "hit", target)
		if outcome["killed"]:
			Progression.note_deed(hero, "felled")
		if outcome["killed"] and target.type.tactic == EnemyType.Tactic.BLOAT:
			outcome["text"] += " " + _burst(target, "back" if not hero_in_front(hero) else "near")
	else:
		outcome["text"] = "%s misses the %s." % [hero.display_name, target.name.to_lower()]
	_check_end()
	return outcome


## A Shelfbound brought to 0 (#320): the first time, unless a blunt blow
## felled it, it collapses at 1 health and its cords drag it up on its next
## turn. Any blow while it lies there finishes it. Fire (a thrown torch)
## goes round this, so it burns for good.
func _collapse(target: Foe, hero: Companion) -> bool:
	if target.type.tactic != EnemyType.Tactic.RISER or target.health > 0 or target.risen or target.downed:
		return false
	if hero and strike_of(hero) == "smash":
		return false
	target.health = 1
	target.downed = true
	target.risen = true
	target.shielded = false
	plan(target)
	return true


## The Shelfbound's rise: the cords drag it upright with some of its health.
func _rise(foe: Foe) -> Dictionary:
	foe.downed = false
	foe.health = maxi(foe.health, ceili(foe.type.max_health * RISE_SHARE))
	return {"target": null, "hit": false, "damage": 0, "injury": null, "rose": true,
			"text": "Cords of mycelium tighten, and drag the %s back upright." % foe.name.to_lower()}


## How a hero's blows land: their weapon's kind; bare hands smash, and a
## sling (reach without a weapon) pierces (as CombatScreen.strike_of).
static func strike_of(hero: Companion) -> String:
	if hero.weapon:
		return hero.weapon.strike
	return "pierce" if hero.has_reach() else "smash"


## The Hollow Sentinel's sweep: every front-row hero it can reach, a little
## lighter than a single blow. The first hit is the outcome's target;
## the rest are in "also".
func _sweep(foe: Foe) -> Dictionary:
	var caught: Array = party.living_members().filter(func(h: Companion): return hero_in_front(h) and foe_can_reach(foe, h))
	var outcome := {"target": null, "hit": false, "damage": 0, "injury": null, "also": []}
	var parts := PackedStringArray()
	for hero: Companion in caught:
		if rng.randf() >= _foe_accuracy(foe):
			parts.append("%s ducks" % hero.display_name)
			continue
		var damage := maxi(1, rng.randi_range(foe.type.damage_min, foe.type.damage_max) - SWEEP_LIGHTER)
		if is_defending(hero):
			damage = maxi(1, floori(damage * hero.guard_factor))
		damage = maxi(1, damage - hero.damage_reduction() - _gear_guard(foe, hero))
		hero.change_health(-damage)
		hero.change_strain(StrainRules.STRUCK)
		Progression.note_deed(hero, "struck")
		_credit_blow(hero, foe)
		if outcome["target"] == null:
			outcome["target"] = hero
			outcome["hit"] = true
			outcome["damage"] = damage
		else:
			outcome["also"].append(hero)
		parts.append("%s for %d%s" % [hero.display_name, damage, "" if hero.is_alive() else ", down"])
	if caught.is_empty():
		outcome["text"] = "The %s's poleaxe sweeps through empty air." % foe.name.to_lower()
	else:
		outcome["text"] = "The %s sweeps its poleaxe across the front: %s." % [foe.name.to_lower(), ", ".join(parts)]
		if outcome["target"] == null:
			outcome["target"] = caught[0]
	_check_end()
	return outcome


## The Flower Knight's bloom, once: the pollen sickens every hero.
func _bloom(foe: Foe) -> Dictionary:
	foe.bloomed = true
	for hero: Companion in party.living_members():
		Hollows.sicken(hero, Hollows.sickness_for(party, BLOOM_SICKNESS))
	return {"target": null, "hit": false, "damage": 0, "injury": null, "bloomed": true,
			"text": "The %s's flower opens. Pale pollen drifts over everyone - and suddenly no one can tell how badly they're hurt." % foe.name.to_lower()}


## Halves damage until the hero's next turn and draws enemy attacks.
func hero_defend(hero: Companion) -> String:
	_defending[hero] = true
	_webbed.erase(hero)
	Progression.note_deed(hero, "braced")  # Bulwark (#233)
	var steadies: float = hero.boon_total("defend_steadies")  # a shield-bearer's token (#135)
	if steadies > 0.0:
		for member in party.living_members():
			member.change_strain(-steadies, true)
	return "%s braces, guarding the party." % hero.display_name


func hero_use_item(item: SupplyItem) -> String:
	if current_actor() is Companion:
		_webbed.erase(current_actor())
	if item.effect == SupplyItem.Effect.CURE_VENOM:
		return _cure_venom(item)
	return party.use_item(item, true)


func any_venom() -> bool:
	return _venom.values().any(func(turns): return turns > 0)


func any_poison() -> bool:
	return any_venom() or party.living_members().any(func(h: Companion): return h.spore_sick > 0)


## An antidote (#133): the acting hero first if poisoned, else whoever is.
func _cure_venom(item: SupplyItem) -> String:
	var actor = current_actor()
	var patient = actor if actor is Companion and (venom_turns(actor) > 0 or actor.spore_sick > 0) else null
	if patient == null:
		for hero in _venom:
			if _venom[hero] > 0:
				patient = hero
				break
	if patient == null:
		patient = party._sickest()
	if patient == null or not party.supplies.take(item):
		return ""
	_venom.erase(patient)
	_venom_damage.erase(patient)
	load("res://scripts/hollows.gd").cure(patient)
	return "%s: %s" % [patient.display_name, item.use_message]


# --- Unit actions, on the map (#171; owner 2026-10-31) --------------------

## Strike: every front-row hero attacks the foe they face.
func unit_strike() -> Array:
	var outcomes := []
	var target := foe_ahead()
	for hero: Companion in party.living_members():
		if target == null or not target.is_alive():
			break
		if hero_in_front(hero) and not is_grabbed(hero):
			var outcome := hero_attack(hero, target)
			outcome["hero"] = hero
			outcomes.append(outcome)
	return outcomes


## Shove (owner playtest, 2026-12-02): walking into a foe on the map puts the
## front row's shoulders into it, driving it the way the party stepped. Returns {"foe", "moved", "pinned", "damage", "text"};
## an empty "foe" when there's no one ahead. A brute catching its breath
## always goes; big foes otherwise rarely. Behind it: open floor (it staggers
## back a cell), rock (it slams into it) or spikes (it hangs there, pinned).
func unit_shove(dir := Vector2i.ZERO) -> Dictionary:
	if dir == Vector2i.ZERO:
		dir = facing
	var out := {"foe": null, "moved": false, "pinned": false, "damage": 0, "text": ""}
	var foe: Foe = null
	for f in living_foes():
		if f.cell == party_cell + dir and (not linked_cell.is_valid() or linked_cell.call(party_cell, f.cell)):
			foe = f
	if foe == null or not party.living_members().any(func(h: Companion): return hero_in_front(h) and not is_grabbed(h)):
		return out
	out["foe"] = foe
	var who := foe.name.to_lower()
	var off_balance := foe.intent == Intent.RECOVER or foe.pinned > 0
	var chance := SHOVE_BIG_CHANCE if foe.type.threat >= SHOVE_BIG_THREAT or foe.type.shoves else SHOVE_CHANCE
	if not off_balance and rng.randf() >= chance:
		out["text"] = "You throw your weight into the %s. It doesn't budge." % who
		return out
	var behind := foe.cell + dir
	var open: bool = (not open_cell.is_valid() or open_cell.call(behind)) and (not linked_cell.is_valid() or linked_cell.call(foe.cell, behind)) 			and not living_foes().any(func(f: Foe): return f.cell == behind) and behind != party_cell
	out["from"] = foe.cell
	if open:
		foe.cell = behind
		out["moved"] = true
		out["text"] = "You drive the %s back a step." % who
	elif spiked.is_valid() and spiked.call(foe.cell, dir):
		foe.health = maxi(0, foe.health - SHOVE_SPIKE_DAMAGE)
		foe.pinned = PINNED_TURNS
		out["pinned"] = true
		out["damage"] = SHOVE_SPIKE_DAMAGE
		out["text"] = "You drive the %s onto the spiked wall! It hangs there, caught - strike now." % who
	else:
		foe.health = maxi(0, foe.health - SHOVE_ROCK_DAMAGE)
		out["damage"] = SHOVE_ROCK_DAMAGE
		out["text"] = "You slam the %s into the rock behind it." % who
	if foe.is_alive() and foe.pinned > 0:
		plan(foe)  # its wind-up is lost: it hangs there
	_check_end()
	return out


## Shoot: the back row's reaching attacks at `target`, along the line ahead.
func unit_shoot(target: Foe) -> Array:
	var outcomes := []
	for hero: Companion in party.living_members():
		if target == null or not target.is_alive():
			break
		if not hero_in_front(hero) and hero.has_reach() and can_hit(hero, target) and not is_grabbed(hero):
			var outcome := hero_attack(hero, target)
			outcome["hero"] = hero
			outcomes.append(outcome)
	return outcomes


## Who could Shoot at `target` now.
func shooters(target: Foe) -> Array[Companion]:
	return party.living_members().filter(func(h: Companion): return not hero_in_front(h) and h.has_reach() and target != null and can_hit(h, target))


## Brace: the whole party defends until its next action.
func unit_brace() -> void:
	for hero: Companion in party.living_members():
		hero_defend(hero)


## The start of the party's action on the map: last round's guard drops,
## venom bites, held heroes struggle free.
func field_round_start() -> void:
	_defending.clear()
	for hero: Companion in party.living_members():
		_tick_venom(hero)
		if hero.is_alive() and is_grabbed(hero) and not _grab_fresh.has(hero):
			events.append("%s struggles in the %s's grip and wrenches free." % [hero.display_name, _grabbed[hero].name.to_lower()])
			_grabbed.erase(hero)
	_grab_fresh.clear()
	_check_end()


## The end of a round on the map: time passes.
func field_round_end() -> void:
	round += 1
	party.advance_time(ROUND_TIME)
	_snared = {}
	_check_end()


var _grab_fresh := {}  # Companion -> grabbed this round (held one more turn)


## Carries out the foe's shown intent, then plans its next one.
## Returns {"target": Companion, "hit": bool, "damage": int,
## "injury": Injury or null, "text": String}.
func enemy_act(foe: Foe) -> Dictionary:
	if _bound.has(foe):  # held by a prayer (#170): no move, no blow
		_bound[foe] -= 1
		if _bound[foe] <= 0:
			_bound.erase(foe)
		return {"target": null, "hit": false, "damage": 0, "injury": null,
				"text": "The %s strains against the binding." % foe.name.to_lower()}
	if _dazzled.has(foe):  # blinded by a flare: this turn is lost (#74)
		var asleep: bool = _dazzled[foe] is String and _dazzled[foe] == "asleep"
		_dazzled.erase(foe)
		return {"target": null, "hit": false, "damage": 0, "injury": null,
				"text": ("The %s sways, asleep on its feet." if asleep else "The %s reels from the glare, eyes screwed shut.") % foe.name.to_lower()}
	foe.staggered = false
	if foe.type.tactic == EnemyType.Tactic.HYDRA:
		var left := clampi(ceili(float(HYDRA_HEADS) * foe.health / maxi(1, foe.type.max_health)), 1, HYDRA_HEADS)
		if left < foe.heads:  # a head died since its last turn
			foe.heads = left
			foe.staggered = true
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": "One of the %s's heads hangs dead, and its weight drags the others off balance." % foe.name.to_lower()}
	foe.shielded = false if field else foe.shielded  # a shield lasts until its next turn
	foe.curled = false if field else foe.curled
	var acted := foe.intent
	if not seen_moves.has(foe):
		seen_moves[foe] = []
	if acted not in seen_moves[foe]:
		seen_moves[foe].append(acted)
	var standing: Array = party.members.filter(func(h): return h.is_alive())
	var outcome := _carry_out(foe)
	var cleaved: Array = outcome.get("cleaved", [])
	if not cleaved.is_empty() and not outcome.get("dodged", false):
		outcome["text"] = str(outcome.get("text", "")) + " The sweep carves into %s too!" % " and ".join(cleaved.map(func(c): return "the " + c[0].name.to_lower()))
		_check_end()
	foe.turns += 1
	if foe.is_alive() and foe.elite == "" and floor_depth >= taste_from and standing.any(func(h): return not h.is_alive()):
		var was_name := foe.name.to_lower()
		_taste_blood(foe)
		outcome["evolved"] = true
		outcome["text"] = str(outcome.get("text", "")) + " The %s tastes blood - %s!" % [was_name, foe.name]
	if field:
		for hero in _grabbed:
			if _grabbed[hero] == foe and outcome.get("target") == hero and acted == Intent.GRAB:
				_grab_fresh[hero] = true
	_squinting.erase(foe)  # its eyes have cleared
	if foe.type.tactic == EnemyType.Tactic.SWOOPER and foe.is_alive():
		# A bat lands after its swoop, then rises again after biting (#140).
		foe.row_override = "front" if acted == Intent.SWOOP else "back"
	if foe.is_alive():
		plan(foe)
	return outcome


## A set fight (a lair, the gates, the King, a named pack): its foes don't
## scare. Main sets it; a Bottled Echo only rattles them.
var steadfast := false
## A shove (owner, 2026-12-01): on the board the party is driven back a cell
## (Main moves it, or slams it into the wall behind: rock or spikes); on the
## stage the front hero is thrown into the back row. A stepped-off tile, a
## hammered climbing spike or a miss saves it.
const SHOVE_DAMAGE := 1


func _shove(foe: Foe) -> Dictionary:
	var who := foe.name.to_lower()
	var none := {"target": null, "hit": false, "damage": 0, "injury": null}
	if field and foe.marked_cell != Vector2i(-1, -1) and not foe.marks(party_cell):
		foe.marked_cell = Vector2i(-1, -1)
		none["text"] = "The %s's shoulder meets empty air where you stood." % who
		none["dodged"] = true
		return none
	if field and side_of(foe) == "far":
		none["text"] = "The %s lunges to shove, but you're out of its reach." % who
		return none
	var target := _choose_target(foe)
	if target == null:
		return none
	if party.anchored:
		none["text"] = "The %s throws its weight at you - the climbing spike holds, and you don't give an inch." % who
		none["anchored"] = true
		return none
	if is_defending(target) or rng.randf() >= _foe_accuracy(foe):
		none["target"] = target
		none["text"] = "The %s barrels into %s, who keeps their footing." % [who, target.display_name]
		return none
	target.change_health(-SHOVE_DAMAGE)
	var out := {"target": target, "hit": true, "damage": SHOVE_DAMAGE, "injury": null}
	if field:
		out["shove"] = party_cell - foe.cell  # Main drives the party that way
		out["text"] = "The %s slams into %s and drives the party back!" % [who, target.display_name]
	elif target.row == "front" and party.living_members().size() > 1:
		target.row = "back"
		target.emit_changed()
		out["text"] = "The %s shoves %s clean into the back row!" % [who, target.display_name]
	else:
		out["text"] = "The %s shoves %s off their feet." % [who, target.display_name]
	_check_end()
	return out


## A Bottled Echo thrown at `target` (owner, 2026-12-01): a hit bursts beside
## its ear and it bolts; set-fight foes only flinch. A miss bursts against the
## stone and carries: something out there hears (Main stirs wanderers).
func hero_throw_echo(hero: Companion, target: Foe, item: SupplyItem) -> Dictionary:
	var outcome := {"fled": false, "lure": false, "damage": 0, "killed": false, "text": ""}
	if target == null or not target.is_alive() or party.supplies.count(item) <= 0:
		return outcome
	_webbed.erase(hero)
	party.supplies.take(item)
	var who := target.name.to_lower()
	if rng.randf() >= hero_hit_chance(hero):
		outcome["lure"] = true
		outcome["text"] = "%s's echo bursts against the stone - the noise rolls away down the passages." % hero.display_name
		return outcome
	if steadfast or target.elite != "" or target.type.tactic in [EnemyType.Tactic.QUEEN, EnemyType.Tactic.KNIGHT, EnemyType.Tactic.SHEPHERD]:
		_dazzled[target] = true  # it only rattles them: a lost turn
		outcome["text"] = "The echo bursts beside the %s's head. It reels, but holds its ground." % who
		return outcome
	target.fled = true
	outcome["fled"] = true
	outcome["text"] = "The echo bursts beside the %s - a roar from nowhere. It bolts!" % who
	_check_end()
	return outcome


## Builders escorted to the Rest Area (#189): CampState.builders, shared.
## They huddle behind the back row: a blow aimed at the back row, or from a
## foe that reaches over the front, finds one of them this often instead.
var escort: Array = []
const ESCORT_HIT := 0.35


## A blow meant for `target` lands on a builder instead, or {} if not.
func _hit_escort(foe: Foe, target: Companion, reaching: bool) -> Dictionary:
	var standing: Array = escort.filter(func(b): return int(b["health"]) > 0)
	if standing.is_empty() or not (not hero_in_front(target) or reaching or foe.type.reach_back):
		return {}
	if rng.randf() >= ESCORT_HIT:
		return {}
	var builder: Dictionary = standing[rng.randi_range(0, standing.size() - 1)]
	var damage := rng.randi_range(foe.type.damage_min, foe.type.damage_max)
	if foe.enraged:
		damage += ENRAGED_DAMAGE
	if foe.intent == Intent.HEAVY:
		damage *= HEAVY_MULTIPLIER
	builder["health"] = int(builder["health"]) - damage
	var text := "The %s gets past the party to %s the %s, for %d" % [foe.name.to_lower(), builder["name"], builder.get("role", "builder"), damage]
	text += (". %s falls!" % builder["name"]) if int(builder["health"]) <= 0 else " (%d/%d)." % [int(builder["health"]), int(builder["max"])]
	_check_end()
	return {"target": null, "hit": true, "damage": damage, "injury": null, "text": text, "builder": builder["name"]}


func _carry_out(foe: Foe) -> Dictionary:
	match foe.intent:
		Intent.DART:
			foe.fled = true
			_check_end()
			return {"target": null, "hit": false, "damage": 0, "injury": null, "fled": true,
					"text": "The %s squeals and scurries away." % foe.name.to_lower()}
		Intent.WEB:
			foe.has_webbed = true
			var victim := _choose_target(foe)
			if victim and victim.has_talent("slip_web"):
				return {"target": victim, "hit": false, "damage": 0, "injury": null,
						"text": "The %s spits a web at %s, who slips free." % [foe.name.to_lower(), victim.display_name]}
			if victim:
				_webbed[victim] = true
				return {"target": victim, "hit": false, "damage": 0, "injury": null,
						"text": "The %s spits a web over %s. Their next move will be clumsy." % [foe.name.to_lower(), victim.display_name]}
		Intent.SHIELD:
			foe.shielded = true
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": "The %s raises a battered shield." % foe.name.to_lower()}
		Intent.KILLING_BLOW, Intent.CLEAVER:
			return _killing_blow(foe)
		Intent.BRACE:
			foe.shielded = true
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": "The %s braces behind its shield." % foe.name.to_lower()}
		Intent.CALL:
			var called := _call_guard(foe)
			if foe.type.tactic == EnemyType.Tactic.VAMPIRE:
				called["text"] = "The %s hisses a name - a %s shambles in to shield it." % [foe.name.to_lower().trim_prefix("the "), foe.type.summons.display_name.to_lower()]
			return called
		Intent.RECOVER:
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": "The %s pants, catching its breath." % foe.name.to_lower()}
		Intent.BEAT:
			for other in living_foes():
				if other != foe:
					_drummed[other] = true
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": "The %s pounds its drum - the others snarl and surge." % foe.name.to_lower()}
		Intent.SCREECH:
			return _screech(foe)
		Intent.RISE:
			return _rise(foe)
		Intent.SWEEP:
			if field and side_of(foe) == "far":
				return {"target": null, "hit": false, "damage": 0, "injury": null, "text": "The %s's poleaxe sweeps at nothing." % foe.name.to_lower()}
			return _sweep(foe)
		Intent.BLOOM:
			return _bloom(foe)
		Intent.SHOVE:
			return _shove(foe)
		Intent.PINNED:
			foe.pinned = maxi(0, foe.pinned - 1)
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": ("The %s wrenches at the spikes, still caught." if foe.pinned > 0 else "The %s tears itself free of the spikes, bleeding.") % foe.name.to_lower()}
		Intent.KEEN:
			for hero: Companion in party.living_members():
				hero.change_strain(KEEN_STRAIN)
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": "The %s keens: one voice, then many, from every side of the stone. Nerves fray." % foe.name.to_lower()}
		Intent.SWELL:
			foe.health = 0
			var swollen := "The %s swells and tears open! %s" % [foe.name.to_lower(), _burst(foe, "near")]
			_check_end()
			return {"target": null, "hit": false, "damage": 0, "injury": null, "text": swollen}
		Intent.CURL:
			foe.curled = true
			return {"target": null, "hit": false, "damage": 0, "injury": null,
					"text": "The %s curls into a stony ball." % foe.name.to_lower()}
		Intent.SNARE:
			var caught := _choose_target(foe)
			if caught == null:
				return {"target": null, "hit": false, "damage": 0, "injury": null, "text": ""}
			_snared[caught] = true
			return {"target": caught, "hit": true, "damage": 0, "injury": null,
					"text": "The %s's snare catches %s's ankle. They'll be last to act next round." % [foe.name.to_lower(), caught.display_name]}
		Intent.DRAIN:
			return _drain(foe)
		Intent.RALLY:
			var allies := living_foes().filter(func(f: Foe): return f != foe)
			if not allies.is_empty():
				var ally: Foe = allies[rng.randi_range(0, allies.size() - 1)]
				ally.shielded = true
				return {"target": null, "hit": false, "damage": 0, "injury": null,
						"text": "The %s blasts its horn - the %s braces behind its guard." % [foe.name.to_lower(), ally.name.to_lower()]}
			return {"target": null, "hit": false, "damage": 0, "injury": null, "text": ""}
		Intent.BROOD:
			return _call_brood(foe)
		Intent.BITES:
			return _many_bites(foe)
		Intent.BIRTH:
			return _birth(foe)
		Intent.GRAB:
			var held := _choose_target(foe)
			if held == null:
				return {"target": null, "hit": false, "damage": 0, "injury": null, "text": ""}
			if is_defending(held) or rng.randf() >= _foe_accuracy(foe):
				return {"target": held, "hit": false, "damage": 0, "injury": null,
						"text": "The %s grabs at %s, who twists free." % [foe.name.to_lower(), held.display_name]}
			_grabbed[held] = foe
			return {"target": held, "hit": true, "damage": 0, "injury": null,
					"text": "The %s seizes %s! Hit it to break the hold, or they lose their next turn struggling free." % [foe.name.to_lower(), held.display_name]}
	var heavy := foe.intent == Intent.HEAVY
	var reaching := foe.intent == Intent.REACH
	var thrusting := foe.intent == Intent.THRUST
	var cleaved := _cleave(foe) if heavy and field and foe.windup != "" else []
	if field and foe.marked_cell != Vector2i(-1, -1) and not foe.marks(party_cell):
		var missed := "The %s's %s smashes into the empty stone where you stood." % [foe.name.to_lower(), "lunge" if reaching else "blow"]
		if not cleaved.is_empty():
			missed = "The %s's blow misses you and carves into %s!" % [foe.name.to_lower(), " and ".join(cleaved.map(func(c): return "the " + c[0].name.to_lower()))]
		foe.marked_cell = Vector2i(-1, -1)
		_check_end()
		return {"target": null, "hit": false, "damage": 0, "injury": null, "text": missed, "dodged": true, "cleaved": cleaved}
	var target := _choose_target(foe)
	var outcome := {"target": target, "hit": false, "damage": 0, "injury": null, "cleaved": cleaved}
	if target == null:
		return outcome
	var on_builder := _hit_escort(foe, target, reaching or thrusting)
	if not on_builder.is_empty():
		return on_builder
	if rng.randf() < _foe_accuracy(foe):
		var damage := rng.randi_range(foe.type.damage_min, foe.type.damage_max)
		if foe.enraged:
			damage += ENRAGED_DAMAGE
		if foe.intent == Intent.RUSH:
			damage += RUSH_DAMAGE
		if reaching:
			damage += REACH_DAMAGE
		if foe.type.tactic == EnemyType.Tactic.PACK and living_foes().any(func(f: Foe): return f != foe and f.type.tactic == EnemyType.Tactic.PACK):
			damage += PACK_DAMAGE  # hounds hunt together (#140)
		var frenzy: bool = foe.type.tactic == EnemyType.Tactic.VAMPIRE and target.smells_of_blood()
		if frenzy:
			damage += BLOOD_FRENZY_DAMAGE  # the smell of blood drives it on (2026-12-02)
		if _drummed.has(foe):
			damage += DRUM_DAMAGE
			_drummed.erase(foe)
		if heavy:
			damage *= HEAVY_MULTIPLIER
		var behind := from_behind(foe)
		if behind:
			damage = ceili(damage * _rear_damage(target))  # struck from behind (#171)
		if heavy and is_defending(target) and foe.windup in ["", "brace"]:
			damage = 0  # braced for it: the heavy blow is turned aside
		elif is_defending(target):
			damage = maxi(1, floori(damage * target.guard_factor))
		if damage > 0:
			damage = maxi(1, damage - target.damage_reduction() - _gear_guard(foe, target))  # toughness, talents, armour (#93), gear (#192)
		if heavy and damage == 0:
			outcome["text"] = "%s braces and turns aside the %s's heavy blow!" % [target.display_name, foe.name.to_lower()]
			_check_end()
			return outcome
		target.change_health(-damage)
		target.change_strain(StrainRules.STRUCK)  # every blow shakes (#236)
		Progression.note_deed(target, "struck")  # Stalwart, Iron hide (#233)
		_credit_blow(target, foe)  # armour and shield learn from blows (#192, #219)
		outcome["hit"] = true
		outcome["damage"] = damage
		var verb: String = "brings down a heavy blow on" if heavy else ("lunges, jaw stretching, at" if reaching else ("thrusts its spear past the front at" if thrusting else foe.type.attack_verb))
		outcome["text"] = "The %s %s %s for %d%s." % [foe.name.to_lower(), verb, target.display_name, damage, " - from behind" if behind else ""]
		outcome["behind"] = behind
		if ((foe.type.tactic in [EnemyType.Tactic.WEB_AND_VENOM, EnemyType.Tactic.BROOD] and foe.type.venomous) or foe.elite == "Venomous") and target.is_alive():
			_venom[target] = VENOM_TURNS
			_venom_damage[target] = maxi(foe.type.venom_damage, 1)
			outcome["text"] += " Venom burns in the wound."
		if target.is_alive() and not foe.type.injuries.is_empty() and rng.randf() < foe.type.injury_chance:
			var injury: Injury = foe.type.injuries[rng.randi_range(0, foe.type.injuries.size() - 1)]
			if target.add_injury(injury):
				outcome["injury"] = injury
				outcome["text"] += " %s suffers a %s!" % [target.display_name, injury.display_name.to_lower()]
		if frenzy:
			outcome["frenzy"] = true
			outcome["text"] += " It smells the blood."
		if foe.type.tactic == EnemyType.Tactic.VAMPIRE and target.is_alive():
			target.start_bleeding(VAMPIRE_BITE_BLEED)  # the bite stays open
			outcome["text"] += " The bite bleeds."
		if foe.type.tactic == EnemyType.Tactic.VAMPIRE and foe.health < foe.type.max_health:
			var drunk := mini(damage, foe.type.max_health - foe.health)
			foe.health += drunk  # it drinks (2026-12-02)
			outcome["drank"] = drunk
			outcome["text"] += " It drinks, and its wounds close (+%d)." % drunk
		if not target.is_alive():
			outcome["text"] += _fall_text(target)
	else:
		outcome["text"] = "The %s lunges at %s and misses." % [foe.name.to_lower(), target.display_name]
	_check_end()
	return outcome


## A flare (#74, owner 2026-10-25): goblins and miners squint this much
## worse on their next action.
const SQUINT := 0.2

## What a flare does to `foe`: "dazzle" (a beast that fears fire loses its
## next action), "squint" (worse aim), "drink" (a lamp-eater feeds on it)
## or "" (a gas-bloat: only a thrown torch sets one off).
static func flare_effect(foe: Foe) -> String:
	match foe.type.tactic:
		EnemyType.Tactic.DRAINER:
			return "drink"
		EnemyType.Tactic.BLOAT:
			return ""
		EnemyType.Tactic.VAMPIRE:
			return "dazzle"  # light burns a vampire's eyes (2026-12-02)
	return "dazzle" if foe.type.fears_fire else "squint"


## Flares the party's light at every foe: it takes the hero's turn and
## burns 10 oil, or 15 of a torch. Returns {"text", "dazzled", "squinting"}.
func hero_flare(hero: Companion) -> Dictionary:
	var outcome := {"text": "", "dazzled": [], "squinting": []}
	if not party.supplies.can_flare():
		return outcome
	party.supplies.spend_flare()
	var drank := false
	for foe in living_foes():
		match flare_effect(foe):
			"dazzle":
				_dazzled[foe] = true
				outcome["dazzled"].append(foe)
				if foe.type.tactic == EnemyType.Tactic.SWOOPER and foe.in_back():
					foe.row_override = "front"  # the glare knocks a bat out of the air
					plan(foe)
			"squint":
				_squinting[foe] = true
				outcome["squinting"].append(foe)
			"drink":
				drank = true
	var parts := PackedStringArray()
	if not outcome["dazzled"].is_empty():
		parts.append("the beasts reel back, blinded")
	if not outcome["squinting"].is_empty():
		parts.append("the others squint and curse")
	if drank:
		parts.append("the lamp-eater drinks it in")
	outcome["text"] = "%s flares the light%s" % [hero.display_name, (" - " + ", ".join(parts) + ".") if not parts.is_empty() else "."]
	return outcome


## A Mage's prayer in a fight (#170, spells.gd): Mend, Holy light or Bind
## (at `target`). Returns {"text", "failed", "healed", "dazzled"}.
func hero_cast(hero: Companion, id: String, target: Foe = null) -> Dictionary:
	var Spells = load("res://scripts/spells.gd")
	var outcome := {"text": "", "failed": false, "healed": null, "dazzled": []}
	if Spells.cannot_cast(hero, id, true) != "" or (id == "bind" and (target == null or not target.is_alive())):
		return outcome
	_webbed.erase(hero)
	var failed: String = Spells.spend(hero, rng)
	if failed != "":
		outcome["failed"] = true
		outcome["text"] = failed
		return outcome
	match id:
		"mend":
			outcome["healed"] = party.most_hurt()
			outcome["text"] = Spells.mend(party, null, hero)
		"light":
			party.supplies.kindle(Spells.light_time(hero))
			for foe in living_foes():
				if flare_effect(foe) == "dazzle":
					_dazzled[foe] = true
					outcome["dazzled"].append(foe)
				elif flare_effect(foe) == "squint":
					_squinting[foe] = true
			outcome["text"] = "%s calls down a holy light%s" % [hero.display_name, " - the beasts reel back, blinded." if not outcome["dazzled"].is_empty() else "."]
		"sin_eating":  # owner, 2026-12-01 (#186)
			outcome["text"] = Spells.sin_eat(party, hero)
		"bind":
			var turns: int = Spells.BIND_BOSS_TURNS if target.type.tactic == EnemyType.Tactic.QUEEN else Spells.bind_turns(hero)
			_bound[target] = turns
			outcome["text"] = "%s's prayer binds the %s in place." % [hero.display_name, target.name.to_lower()]
	# A staff or wand learns from the prayers cast through it (#260).
	if hero.weapon and hero.weapon.focus:
		var about: Foe = target if target else (living_foes()[0] if not living_foes().is_empty() else null)
		if about:
			_credit(hero.weapon, "hit", about)
	return outcome


func is_bound(foe: Foe) -> bool:
	return _bound.has(foe)


func is_dazzled(foe: Foe) -> bool:
	return _dazzled.has(foe)


func is_squinting(foe: Foe) -> bool:
	return _squinting.has(foe)


func _foe_accuracy(foe: Foe) -> float:
	return foe.type.accuracy - (SQUINT if _squinting.has(foe) else 0.0)


## Burn damage when a thrown torch hits something that doesn't fear fire.
const TORCH_BURN := Vector2i(3, 5)

## Throws the burning torch at `target` (#59, #115): beasts that fear fire
## flee; goblins (the queen too) are burned but stand their ground.
## The torch is gone; without a lantern, the party is in the dark.
## Returns {"fled", "damage", "killed", "text"}.
func hero_throw_torch(hero: Companion, target: Foe) -> Dictionary:
	var outcome := {"fled": false, "damage": 0, "killed": false, "text": ""}
	if not party.supplies.torch_lit():
		return outcome
	_webbed.erase(hero)
	party.supplies.lose_torch()
	if target.type.fears_fire:
		target.fled = true
		outcome["fled"] = true
		outcome["text"] = "%s hurls the burning torch - the %s flees from the flames!" % [hero.display_name, target.name.to_lower()]
	elif target.type.tactic == EnemyType.Tactic.BLOAT:
		# Fire and gas (#140): it goes up in a flash, burning its friends.
		outcome["damage"] = target.health
		target.health = 0
		outcome["killed"] = true
		outcome["text"] = "%s hurls the burning torch - %s" % [hero.display_name, _burst(target, "fire")]
	else:
		var burn := rng.randi_range(TORCH_BURN.x, TORCH_BURN.y) + int(hero.boon_total("torch_burn"))
		target.health = maxi(0, target.health - burn)
		_release(target, hero)
		outcome["damage"] = burn
		outcome["killed"] = not target.is_alive()
		outcome["text"] = "%s hurls the burning torch - the %s is burned for %d, but stands its ground." % [hero.display_name, target.name.to_lower(), burn]
	_check_end()
	return outcome


## Snared: acting last this round (#140), for the card's mark.
func is_snared(hero: Companion) -> bool:
	return _snared_this_round.has(hero) or _snared.has(hero)


## A lamp-eater drinks the light (#140): oil from the lantern, or a held
## torch's remaining life. Out of light, it bites instead (planned so).
func _drain(foe: Foe) -> Dictionary:
	var supplies = party.supplies
	var text := ""
	if supplies.torch_lit():
		supplies.torch_left = maxf(0.0, supplies.torch_left - DRAIN_TORCH)
		if supplies.torch_left <= 0.0:
			supplies.burn(1)  # it gutters out
		text = "The %s settles on the torch and drinks its flame low." % foe.name.to_lower()
	elif supplies.has_lantern and supplies.oil > 0.0:
		supplies.oil = maxf(0.0, supplies.oil - DRAIN_OIL)
		text = "The %s clings to the lantern and drinks - the light gutters." % foe.name.to_lower()
	supplies.changed.emit()
	return {"target": null, "hit": false, "damage": 0, "injury": null, "drained": true, "text": text}


## The Broodmother calls her hatchlings (#140), once.
func _call_brood(mother: Foe) -> Dictionary:
	mother.calls += 1
	var hatchling: EnemyType = mother.type.summons
	if hatchling == null:
		return {"target": null, "hit": false, "damage": 0, "injury": null, "text": ""}
	for i in BROOD_HATCHLINGS:
		var count := foes.filter(func(f: Foe): return f.type.display_name == hatchling.display_name).size() + 1
		var young := Foe.new(hatchling, "%s %d" % [hatchling.display_name, count])
		_scale(young)
		foes.append(young)
		plan(young)
		foe_joined.emit(young)
	return {"target": null, "hit": false, "damage": 0, "injury": null,
			"text": "The %s's sac splits - hatchlings swarm out!" % mother.name.to_lower()}


# --- Gear in the fight (#192/#193; owner decisions 2026-10-31) -------------

## A blow against `target`'s armour: blunt ignores 1, Biting ignores 1 more;
## a blade does +1 to a foe with none; goblin-bane and hound-breaker bite
## their kind. At least 1 gets through.
func _versus_armour(weapon: Equipment, target: Foe, damage: int) -> int:
	var traits: Dictionary = weapon.traits if weapon else {}
	var strike: String = weapon.strike if weapon else "smash"
	var armour: int = target.type.armour - int(traits.get("ignore_armour", 0)) - (1 if strike == "smash" else 0)
	if strike == "slash" and target.type.armour == 0:
		damage += 1
	var versus: Dictionary = traits.get("damage_vs", {})
	damage += int(versus.get(target.type.family, 0))
	if target.type.family == "breach":
		damage += int(versus.get("beast", 0))  # hound-breaker: beasts and breach creatures
	return maxi(1, damage - maxi(0, armour))


## Gear's extra protection from `foe`'s blow: a shield guards against blows
## from the front; Braced armour while bracing.
func _gear_guard(foe: Foe, hero: Companion) -> int:
	var extra := 0
	if _shield_blocks(foe, hero):
		extra += hero.back.guard
	if hero.body and is_defending(hero):
		extra += int(hero.body.traits.get("brace_armour", 0))
	if party and party.has_method("formation_guard"):
		extra += party.formation_guard(hero)  # a Shield Wall or Spearhead (#305)
	return extra


## How much harder a blow from behind lands on `hero` (Sure-footed gear
## softens it).
func _rear_damage(hero: Companion) -> float:
	var rear := REAR_DAMAGE
	for item in [hero.body, hero.back]:
		if item and item.traits.has("rear_damage_taken"):
			rear = minf(rear, float(item.traits["rear_damage_taken"]))
	return rear


## A shield's guard stops this foe's blow: it comes from the front.
func _shield_blocks(foe: Foe, hero: Companion) -> bool:
	return hero.back != null and hero.back.guard > 0 and (not field or side_of(foe) == "front" or line_to(foe) == facing)


## A landed blow teaches the hero's armour, and their shield if its guard
## stopped part of it (owner, 2026-11-12, #219). Taken while bracing, it
## teaches half: bracing a weak foe on purpose is slow, not free.
func _credit_blow(hero: Companion, foe: Foe) -> void:
	var share := BRACED_MASTERY if is_defending(hero) else 1.0
	_credit(hero.body, "struck", foe, share)
	if _shield_blocks(foe, hero):
		_credit(hero.back, "struck", foe, share)


## Mastery credit for `item` (#192): a hit, a miss, a kill, or a blow taken,
## scaled by how threatening the foe is for the region; capped per fight.
func _credit(item: Equipment, kind: String, foe: Foe, share := 1.0) -> void:
	if item == null or item.base_id == "":
		return
	var t: Dictionary = GearModel.tables()["mastery"]
	var key := "weapon_credit" if item.slot == "weapon" else "armour_credit"
	var amount: float = float(t[key].get(kind, 0.0)) * GearModel.threat_factor(foe.type.threat, region) * share
	var cap: float = float(t[key]["per_fight_cap"])
	mastery_gain[item] = minf(cap, float(mastery_gain.get(item, 0.0)) + amount)


## The Borrowed Pack (slice 2): each head still alive bites someone.
func _many_bites(foe: Foe) -> Dictionary:
	var hits: Array[String] = []
	var falls := ""
	var total := 0
	var first: Companion = null
	for i in foe.heads:
		var target := _choose_target(foe)
		if target == null:
			break
		if first == null:
			first = target
		if rng.randf() >= _foe_accuracy(foe):
			continue
		var damage := rng.randi_range(foe.type.damage_min, foe.type.damage_max)
		if is_defending(target):
			damage = maxi(1, floori(damage * target.guard_factor))
		damage = maxi(1, damage - target.damage_reduction() - _gear_guard(foe, target))
		if from_behind(foe):
			damage = ceili(damage * _rear_damage(target))
		target.change_health(-damage)
		_credit_blow(target, foe)  # as in enemy_act (#219)
		total += damage
		hits.append("%s (%d)" % [target.display_name, damage])
		if not target.is_alive():
			falls += _fall_text(target)
	_check_end()
	var text := "The %s's %d heads snap - and miss." % [foe.name.to_lower(), foe.heads] if hits.is_empty() \
			else "The %s's %d heads snap: %s.%s" % [foe.name.to_lower(), foe.heads, ", ".join(hits), falls]
	return {"target": first, "hit": total > 0, "damage": total, "injury": null, "text": text}


## The Marrow Shepherd (slice 2): one unfinished hound from its cage.
func _birth(shepherd: Foe) -> Dictionary:
	shepherd.calls += 1
	var young_type: EnemyType = shepherd.type.summons
	if young_type == null:
		return {"target": null, "hit": false, "damage": 0, "injury": null, "text": ""}
	var count := foes.filter(func(f: Foe): return f.type.display_name == young_type.display_name).size() + 1
	var young := Foe.new(young_type, "%s %d" % [young_type.display_name, count])
	_scale(young)
	foes.append(young)
	plan(young)
	foe_joined.emit(young)
	var left := SHEPHERD_BIRTHS - shepherd.calls
	return {"target": null, "hit": false, "damage": 0, "injury": null,
			"text": "The %s's belly opens like a seedpod - %s slides out, wet and not quite finished.%s" % [shepherd.name.to_lower(), young.name.to_lower(), " The cage is empty." if left <= 0 else ""]}


## A gas-bloat bursts (#140). `how`: "near" (killed up close, or it
## swelled until it tore), "back" (killed from the back row: the gas mostly
## misses) or "fire" (a thrown torch: a flash that burns the other foes).
## Returns what happened, and adds it to the events.
func _burst(bloat: Foe, how: String) -> String:
	var text := ""
	if how == "fire":
		for foe in living_foes():
			foe.health = maxi(0, foe.health - FLASH_FOE_DAMAGE)
			_release(foe)
		for hero: Companion in party.living_members():
			hero.change_health(-FLASH_HERO_DAMAGE)
		text = "the gas catches in a roaring flash! Everything nearby is scorched."
	else:
		var softer := how == "back"
		for hero: Companion in party.living_members():
			var hurt: int = GAS_DAMAGE["front" if hero_in_front(hero) else "back"] - (1 if softer else 0)
			if hurt > 0:
				hero.change_health(-hurt)
			hero.change_strain(GAS_STRAIN * (0.5 if softer else 1.0))
		text = "Gas billows out of the %s%s" % [bloat.name.to_lower(), " - most of it rolls past." if softer else " over everyone. Eyes stream, lungs burn."]
	events.append(text)
	_check_end()
	return text


## The owner's retreat idea (trial): the fight ends, the party flees.
## Where they end up and the time cost are handled by the caller.
## A slow foe on the map (owner 2026-10-31) moves or strikes only every
## other turn: it acts on its first turn, rests the next, and so on. Call
## once per foe per foes' turn; true when it rests this one.
func rests_this_turn(foe: Foe) -> bool:
	if not field or not foe.type.slow:
		return false
	foe.rested = not foe.rested if foe.acted_once else false
	foe.acted_once = true
	return foe.rested


## Whether a slow foe will rest on its coming turn (for the intent line).
func will_rest(foe: Foe) -> bool:
	return field and foe.type.slow and foe.acted_once and not foe.rested


## On the map, the party got away: up or down the stairs, or out of sight.
func escape() -> void:
	escaped = true
	result = Result.RETREAT


## A foe lost the party's trail and leaves the fight. If none are left
## hunting, the party has got away.
func give_up(foe: Foe) -> void:
	foe.gave_up = true
	foe.fled = true
	if living_foes().is_empty():
		escape()


func retreat() -> String:
	result = Result.RETREAT
	return "You flee blindly into the dark."


## Who an enemy goes after, by tactic. Normally a defender draws attacks.
func _choose_target(foe: Foe = null) -> Companion:
	var living: Array[Companion] = party.living_members()
	if foe:
		living = living.filter(func(h: Companion): return foe_can_reach(foe, h))
	if living.is_empty():
		return null
	var guards := living.filter(func(h: Companion): return is_defending(h))
	var exposed := living.filter(func(h: Companion): return not is_defending(h))
	var tactic: int = foe.type.tactic if foe else EnemyType.Tactic.BASIC
	var pool: Array = living
	match tactic:
		EnemyType.Tactic.WEB_AND_VENOM:
			pool = living  # it drops from above; a defender covers no one
		EnemyType.Tactic.CUNNING:
			pool = exposed if not exposed.is_empty() else living  # flanks
		EnemyType.Tactic.DARTING:
			pool = guards if not guards.is_empty() else [_weakest(living)]
		EnemyType.Tactic.PACK:
			pool = [_weakest(living)]  # hounds go for the weakest, braced or not
		EnemyType.Tactic.LUNGER, EnemyType.Tactic.KNIGHT:
			# The long lunge (or thrust) is for the back row; its bite, for whoever's near.
			var back := living.filter(func(h: Companion): return not hero_in_front(h))
			pool = back if foe.intent in [Intent.REACH, Intent.THRUST] and not back.is_empty() else living
		EnemyType.Tactic.HYDRA:
			pool = living  # each head picks its own
		EnemyType.Tactic.VAMPIRE:
			# It smells blood: an open wound draws it past any guard (2026-12-02).
			var bleeding := living.filter(func(h: Companion): return h.smells_of_blood())
			pool = bleeding if not bleeding.is_empty() else (guards if not guards.is_empty() else living)
		EnemyType.Tactic.GRABBER:
			# It swings at whoever it holds; it grabs whoever isn't braced.
			var held: Array = living.filter(func(h: Companion): return _grabbed.get(h) == foe)
			pool = held if not held.is_empty() else (exposed if not exposed.is_empty() else living)
		_:
			pool = guards if not guards.is_empty() else living
	return pool[rng.randi_range(0, pool.size() - 1)]


func _weakest(heroes: Array[Companion]) -> Companion:
	var weakest := heroes[0]
	for hero in heroes:
		if hero.health < weakest.health:
			weakest = hero
	return weakest


func _tick_venom(hero: Companion) -> void:
	var turns: int = _venom.get(hero, 0)
	if turns <= 0:
		return
	var burn: int = _venom_damage.get(hero, VENOM_DAMAGE)
	hero.change_health(-burn)
	turns -= 1
	if turns > 0:
		_venom[hero] = turns
	else:
		_venom.erase(hero)
	var text := "Venom burns %s (%d)." % [hero.display_name, burn]
	if not hero.is_alive():
		text += _fall_text(hero)
	events.append(text)


func _fall_text(hero: Companion) -> String:
	if hero.is_unconscious():
		return " %s collapses, unconscious." % hero.display_name
	return " %s falls." % hero.display_name


## Sets who goes first in round one (#73) and reorders it.
func set_opening(side: String) -> void:
	opening = side
	_build_order()


func _build_order() -> void:
	_order.clear()
	var snared := _snared.duplicate()  # a snare lasts one round (#140)
	for hero in party.living_members():
		_order.append(hero)
	for foe in living_foes():
		_order.append(foe)
	# Higher initiative first; ties go to the party. In round one, a side
	# that struck first (or was caught out) goes before the other (#73).
	_order.sort_custom(func(a, b):
		if round == 1 and opening != "" and (a is Companion) != (b is Companion):
			return (a is Companion) == (opening == "party")
		var ia: int = (a.effective_initiative() - (SNARE_INITIATIVE if _snared.has(a) else 0)) if a is Companion else a.type.initiative
		var ib: int = (b.effective_initiative() - (SNARE_INITIATIVE if _snared.has(b) else 0)) if b is Companion else b.type.initiative
		if ia != ib:
			return ia > ib
		return a is Companion and not b is Companion)
	_snared = {}
	_snared_this_round = {}
	for hero in snared:
		_snared_this_round[hero] = true


func _check_end() -> void:
	if result != Result.ONGOING:
		return
	if party.living_members().is_empty():
		result = Result.DEFEAT
	elif living_foes().is_empty():
		# Any that lost your trail are still out there: you got away, you
		# didn't win (#171).
		result = Result.RETREAT if foes.any(func(f: Foe): return f.gave_up) else Result.VICTORY
		escaped = result == Result.RETREAT
