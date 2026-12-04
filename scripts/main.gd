extends Node3D
## Exploration prototype: generates the floors of one site, dressed by an
## environment theme, and handles moving between them, plus the map, touch
## controls, messages, and debug overlay.
const UiTheme := preload("res://scripts/ui_theme.gd")

const DungeonMap := preload("res://scripts/dungeon_map.gd")
const Dressing := preload("res://scripts/dressing.gd")
const StaticVariety := preload("res://scripts/static_dressing_variety.gd")
const Landmarks := preload("res://scripts/landmarks.gd")
const Areas := preload("res://scripts/areas.gd")
const WallLights := preload("res://scripts/wall_lights.gd")
const Hollows := preload("res://scripts/hollows.gd")
const Ambience := preload("res://scripts/ambience.gd")
const Recruits := preload("res://scripts/recruits.gd")
const Trinkets := preload("res://scripts/trinkets.gd")
const GearGen := preload("res://scripts/gear_gen.gd")
const Bestiary := preload("res://scripts/bestiary.gd")
const Classes := preload("res://scripts/classes.gd")
const Brews := preload("res://scripts/brews.gd")
const Refuge := preload("res://scripts/refuge.gd")
const GearModel := preload("res://scripts/gear_model.gd")
const TURN_LEFT_ICON := preload("res://art/ui/controls-v1/turn-left.svg")
const STEP_LEFT_ICON := preload("res://art/ui/controls-v1/step-left.svg")
const STEP_RIGHT_ICON := preload("res://art/ui/controls-v1/step-right.svg")
const SPADE := preload("res://data/items/spade.tres")
const PICK := preload("res://data/items/pick.tres")
const CLEAR_PASSAGE_TIME := 4
const TURN_RIGHT_ICON := preload("res://art/ui/controls-v1/turn-right.svg")
const Party := preload("res://scripts/party.gd")
const Minimap := preload("res://scripts/minimap.gd")
const FloorGenerator := preload("res://scripts/floor_generator.gd")
const Challenges := preload("res://scripts/challenges.gd")
const Gates := preload("res://scripts/gates.gd")
const Spikes := preload("res://scripts/spikes.gd")  # spiked walls (2026-12-01)
const BOTTLED_ECHO := preload("res://data/items/bottled_echo.tres")
const CityGenerator := preload("res://scripts/city_generator.gd")
const DAMP_THEME := preload("res://themes/damp-caves.tres")
const CITY_THEME := preload("res://themes/buried-city.tres")
const LevelBuilder := preload("res://scripts/level_builder.gd")
const PartyState := preload("res://scripts/party_state.gd")
const PartyCard := preload("res://scripts/party_card.gd")
const PackScreen := preload("res://scripts/pack_screen.gd")
const EventScreen := preload("res://scripts/event_screen.gd")
const RoomEvents := preload("res://scripts/room_events.gd")
const Expedition := preload("res://scripts/expedition.gd")
const SafeArea := preload("res://scripts/safe_area.gd")
const OpeningGenerator := preload("res://scripts/opening_generator.gd")
const Wanderers := preload("res://scripts/wanderers.gd")
const Galleries := preload("res://scripts/galleries.gd")
const Roamers := preload("res://scripts/roamers.gd")
const DialogueBox := preload("res://scripts/dialogue_box.gd")
## Seconds between unprompted lines, so heroes don't chatter (#57).
const SPEECH_COOLDOWN := 6.0
const ChestScreen := preload("res://scripts/chest_screen.gd")
const CampState := preload("res://scripts/camp_state.gd")
const CampScreen := preload("res://scripts/camp_screen.gd")
const SaveGame := preload("res://scripts/save_game.gd")
const Progression := preload("res://scripts/progression.gd")
const Sounds := preload("res://scripts/sounds.gd")
const Music := preload("res://scripts/music.gd")
const Puzzles := preload("res://scripts/puzzles.gd")
const Formations := preload("res://scripts/formations.gd")
const Elites := preload("res://scripts/elites.gd")
const ChestTiers := preload("res://scripts/chest_tiers.gd")
const PuzzleProps := preload("res://scripts/puzzle_props.gd")
const Quests := preload("res://scripts/quests.gd")
const ConversationScreen := preload("res://scripts/conversation_screen.gd")
const QuestLog := preload("res://scripts/quest_log.gd")
const PastCity := preload("res://scripts/past_city.gd")  # the living city behind the portal (2026-12-02)
const PastCityScreen := preload("res://scripts/past_city_screen.gd")
const Story := preload("res://scripts/story.gd")
const Packages := preload("res://scripts/packages.gd")
const BattleStage := preload("res://scripts/battle_stage.gd")
const FoeView := preload("res://scripts/foe_view.gd")  # sprite or 3D model foes (#251)
const TacticalView := preload("res://scripts/tactical_view.gd")
const CreatureFraming := preload("res://scripts/creature_framing.gd")
## Prototype (owner, 2026-11-08): a fight on the map seen from above.
var _tactical: Node3D
var _view_button: Button  # strategic or exploration view (#248)
const SpoilsScreen := preload("res://scripts/spoils_screen.gd")
const VisionFilter := preload("res://scripts/vision_filter.gd")
## The commander waiting outside after the escape (#122, first slice).
const COMMANDER_FIRST := preload("res://data/conversations/commander_first.tres")
const CoinFlip := preload("res://scripts/coin_flip.gd")
const Settings := preload("res://scripts/settings.gd")
const SettingsScreen := preload("res://scripts/settings_screen.gd")
const PauseMenu := preload("res://scripts/pause_menu.gd")
const TITLE_SCENE := "res://scenes/title.tscn"
## Opening: remark on being lost at junctions this often (steps).
const LOST_REMARK_EVERY := 18

## The opening escape (#30, #56, #69) is "floor 0": Mara wakes among the
## bodies and bleeds through a branching maze with no map. A first stretch
## is hers to explore; past a second web come three fights, a chest after
## the first and a stumble that kills her torch after the second. Once all
## three are over and she's weak enough, daylight appears just ahead.
const OPENING_DEPTH := 0
## The Damp Caves: a drip somewhere near on about this share of steps (#310).
const DRIP_CHANCE := 0.12
const BLEED_EVERY := 16  # time units per point of health lost to bleeding
const OPENING_START_HEALTH := 10
const EXIT_HEALTH := 3  # at or below this (after the fights), daylight appears
const OPENING_MIN_HEALTH := 2  # she can't drop below this in the opening
const EXIT_DISTANCE := Vector2i(4, 6)  # steps ahead of her where daylight opens
## Steps from the second web to fight 1, from fight 1 to fight 2, from
## fight 2 to the stumble, and from the stumble to the spider. A retreat
## brings the same fight back a few steps later.
const OPENING_FIRST_FIGHT_AFTER := 6
const OPENING_SECOND_FIGHT_AFTER := 16
const OPENING_TRIP_AFTER := 6
const OPENING_SPIDER_AFTER_TRIP := 6
const OPENING_REFIGHT_AFTER := 8
const NEVER := 1 << 30
## If she walks this far past the second web, daylight opens anyway.
const OPENING_STEP_LIMIT := 110
## At or below this in the spider fight, the game makes her throw the torch.
const FORCE_THROW_HEALTH := 4
## The opening spider (owner, 2026-11-09): a few exchanges before the torch
## is suggested - after this many swings, or once Mara is down to this much
## health, whichever comes first. FORCE_THROW_HEALTH still insists below.
const SPIDER_EXCHANGES := 3
const SPIDER_HINT_HEALTH := 9
## Tutorial steps worked out from her state (see _refresh_tutorial_hint).
const TUTORIAL_STEPS := ["", "search", "equip", "drop", "light", "relight", "draught"]
const DRAUGHT := preload("res://data/items/restorative_draught.tres")
## The chest after fight 1 (#69): her first healing. No dressing: injuries
## wait for the mine proper (owner 2026-10-26).
const OPENING_CHEST := {
	preload("res://data/items/restorative_draught.tres"): 1,
}
## The opening's fights, in order: gentler tutorial creatures, a rat first.
const OPENING_FIGHTS := [
	[preload("res://data/enemies/starved_rat.tres")],
	[preload("res://data/enemies/starved_rat.tres")],
	[preload("res://data/enemies/small_spider.tres")],
]
## Daylight can open this many steps after the last fight even if she's
## not yet weak (the torch may have spared her, #59).
const OPENING_EXIT_AFTER_LAST_FIGHT := 10
## The opening's tutorial props (#58, #59): searching the two bodies gives
## torches and a sword; she starts holding a broken knife.
const TORCH := preload("res://data/items/torch.tres")
const BROKEN_KNIFE := preload("res://data/gear/broken_knife.tres")
const IRON_SWORD := preload("res://data/gear/iron_sword.tres")
const HintRing := preload("res://scripts/hint_ring.gd")
const Spotlight := preload("res://scripts/spotlight.gd")
const TorchButton := preload("res://scripts/torch_button.gd")
const Glyphs := preload("res://art/ui/backlog96-v1/glyphs.gd")
const WEBBED_ICON := preload("res://art/ui/visual105-v1/webbed.png")
const OPENING_BODY_EVENTS := [
	preload("res://data/events/opening_body_torches.tres"),
	preload("res://data/events/opening_body_sword.tres"),
]
const OPENING_START_STRAIN := 10.0
const OPENING_PANIC_STRAIN := 80.0
## Slower steps and turns, so hints and moments have room (#56).
const OPENING_MOVE_TIME := 0.42
const OPENING_TURN_TIME := 0.32
## Waking up: looking down at the floor, then lifting the head (#56).
const WAKE_PITCH_DEGREES := -60.0
const ResultsScreen := preload("res://scripts/results_screen.gd")
const PreparationScreen := preload("res://scripts/preparation_screen.gd")
## Each camp day gets its own cave: the site seed is mixed with the day (#40).
const DAY_SEED_STEP := 104729
## Injuries the F3 + K debug key picks from.
const DEBUG_INJURIES: Array[Injury] = [
	preload("res://data/injuries/deep_wound.tres"),
	preload("res://data/injuries/limp.tres"),
]
const CombatState := preload("res://scripts/combat_state.gd")
const CombatScreen := preload("res://scripts/combat_screen.gd")
const RAT := preload("res://data/enemies/rat.tres")
const SPIDER := preload("res://data/enemies/spider.tres")
const GOBLIN := preload("res://data/enemies/goblin.tres")
const ARCHER := preload("res://data/enemies/goblin_archer.tres")
const GUARD := preload("res://data/enemies/goblin_guard.tres")
const QUEEN := preload("res://data/enemies/goblin_king.tres")  # the Goblin King since #257; goblin_queen.tres stays for old saves
const GREAT_RAT := preload("res://data/enemies/great_rat.tres")
const WEBSPINNER := preload("res://data/enemies/webspinner.tres")
const DRUMMER := preload("res://data/enemies/goblin_drummer.tres")
# New monsters (#140): placeholders until #141's art.
const BAT := preload("res://data/enemies/cave_bat.tres")
const BRUTE := preload("res://data/enemies/goblin_brute.tres")
const BLOAT := preload("res://data/enemies/gas_bloat.tres")
const MINER := preload("res://data/enemies/hollow_miner.tres")
const BEETLE := preload("res://data/enemies/rock_beetle.tres")
# The Damp Caves' own (owner, 2026-11-26; stand-in models until theirs are made).
const NEWT := preload("res://data/enemies/pale_newt.tres")
const CRAWLER := preload("res://data/enemies/blind_crawler.tres")
const LEECHES := preload("res://data/enemies/leech_swarm.tres")
const VENOM_SPIDER := preload("res://data/enemies/venom_spider.tres")
const TRAPPER := preload("res://data/enemies/goblin_trapper.tres")
const LAMP_EATER := preload("res://data/enemies/lamp_eater.tres")
const HOUND := preload("res://data/enemies/breach_hound.tres")
# Slice 2's deep monsters (placeholder looks until #166).
const UNDERHOUND := preload("res://data/enemies/underhound.tres")
const BORROWED := preload("res://data/enemies/borrowed_pack.tres")
# The Buried City's own (2026-11-27); the Marrow Shepherd's first home.
const SHEPHERD := preload("res://data/enemies/marrow_shepherd.tres")
const CHOIR := preload("res://data/enemies/choir_of_one.tres")
# The Fungal Hollows' own (#320, owner 2026-11-30).
const SHELFBOUND := preload("res://data/enemies/shelfbound.tres")
const EXPLORER := preload("res://data/enemies/fallen_explorer.tres")
const ROOT_BRUTE := preload("res://data/enemies/root_brute.tres")
const SENTINEL := preload("res://data/enemies/hollow_sentinel.tres")
const UNFOLDING := preload("res://data/enemies/unfolding.tres")
const THRALL := preload("res://data/enemies/court_thrall.tres")  # the Court's Undercroft (2026-12-02)
const NOBLE := preload("res://data/enemies/blood_noble.tres")
const HOLLOW := preload("res://data/enemies/hollow_interval.tres")
const BROODMOTHER := preload("res://data/enemies/broodmother.tres")
const CAPTAIN := preload("res://data/enemies/gate_captain.tres")
## The goblin fortress (#44): floor 3 is its outskirts, floor 4 the fortress
## with the queen's hall behind a gate.
const OUTSKIRTS_DEPTH := 3
const FORTRESS_DEPTH := 4
const Fortress := preload("res://scripts/fortress.gd")
const FortressDressing := preload("res://scripts/fortress_dressing.gd")
const FORTRESS_THEME := preload("res://themes/fortress.tres")
const JAIL_THEME := preload("res://themes/jail.tres")
## Blood-stained masonry and flagstones (#339, seamless tiles 2026-12-02); doors/gates are the Fortress's.
const EXECUTION_THEME := preload("res://themes/execution-halls.tres")
const FUNGAL_THEME := preload("res://themes/fungal-caverns.tres")
const KayKitPilot := preload("res://scripts/kaykit_pilot.gd")
const GATE_FIGHT: Array = [GUARD, GUARD, ARCHER]
const QUEEN_FIGHT: Array = [QUEEN, GUARD, GUARD]
## Enemy groups an encounter can hold, by floor depth (#14; #15 will give
## them distinct tactics and tune the mix). One group is picked at random
## from those no larger than the party.
## Deeper floors mix tactics: rats pick on the weakest while a spider webs
## someone or a goblin flanks (#15).
## Floors where a full party can still meet a lone monster (encounter_pool).
const EASY_DEPTH := 2
const ENCOUNTER_GROUPS := {
	1: [[RAT], [RAT], [SPIDER], [GREAT_RAT], [RAT, RAT], [RAT, SPIDER], [GREAT_RAT, RAT], [RAT, RAT, RAT],
			[BAT], [BAT, RAT], [BAT, BAT, RAT]],
	# Floor 1 is onboarding; floor 2 is where the real game starts and
	# floor 3 warms up for the fortress (owner, 2026-10-19, #49).
	# The web/venom spider + goblin pairs moved to floor 3 (#226): together
	# they caused most floor-2 wipes.
	# The Damp Caves (2026-11-26): their newts, crawlers and leeches join
	# floor 2, in place of some goblin bands (goblins thicken toward the
	# Cavern and the fortress).
	2: [[GREAT_RAT], [GOBLIN], [GOBLIN, RAT], [SPIDER, SPIDER], [GOBLIN, SPIDER],
			[GREAT_RAT, SPIDER], [GREAT_RAT, SPIDER, RAT], [GOBLIN, RAT, RAT], [GOBLIN, SPIDER, RAT],
			[BAT, GOBLIN], [BAT, BAT, SPIDER],
			[BEETLE], [BEETLE, RAT], [BEETLE, SPIDER, RAT], [TRAPPER, GOBLIN],
			[NEWT, NEWT], [NEWT, NEWT, RAT], [CRAWLER], [CRAWLER, RAT], [CRAWLER, NEWT],
			[LEECHES], [LEECHES, NEWT], [CRAWLER, LEECHES, SPIDER]],
	# The Fungal Hollows (and the Grove): their own walking dead (#320, owner
	# 2026-11-30), with a few spiders, beetles and bats among the growth.
	"hollows": [[SHELFBOUND, SHELFBOUND], [EXPLORER, EXPLORER], [SHELFBOUND, EXPLORER], [EXPLORER, SPIDER],
			[SHELFBOUND, SPIDER, SPIDER], [SHELFBOUND, SHELFBOUND, EXPLORER], [ROOT_BRUTE], [ROOT_BRUTE, EXPLORER],
			[SENTINEL, SHELFBOUND], [SENTINEL, EXPLORER], [BEETLE, EXPLORER], [VENOM_SPIDER, SHELFBOUND], [BAT, BAT]],
	3: [[GOBLIN], [GOBLIN, ARCHER], [GOBLIN, DRUMMER], [WEBSPINNER, GOBLIN], [VENOM_SPIDER, GOBLIN],
			[GOBLIN, GOBLIN, ARCHER], [GOBLIN, WEBSPINNER, GOBLIN], [GOBLIN, GOBLIN, DRUMMER], [GUARD, GOBLIN, ARCHER],
			[GOBLIN, ARCHER, DRUMMER], [GUARD, GOBLIN, GOBLIN],
			[GOBLIN, GOBLIN, ARCHER, RAT], [GOBLIN, GOBLIN, SPIDER, SPIDER], [GOBLIN, GOBLIN, ARCHER, DRUMMER],
			# The brute, and what came up through the breach (#140).
			[BRUTE], [BRUTE, ARCHER], [BRUTE, GOBLIN, DRUMMER], [MINER], [MINER, BLOAT], [MINER, MINER],
			[BLOAT, GOBLIN, ARCHER], [BLOAT, BLOAT, MINER],
			[TRAPPER, GOBLIN, GOBLIN], [VENOM_SPIDER, GOBLIN, ARCHER], [LAMP_EATER, MINER], [LAMP_EATER, BLOAT, MINER],
			[HOUND, HOUND], [HOUND, HOUND, LAMP_EATER], [HOUND, HOUND, HOUND]],
	4: [[GOBLIN], [GOBLIN, ARCHER], [GUARD, GOBLIN], [GUARD, ARCHER], [GOBLIN, GOBLIN, ARCHER],
			[GUARD, GOBLIN, ARCHER], [GUARD, GOBLIN, GOBLIN], [GUARD, DRUMMER, GOBLIN], [GUARD, GUARD, ARCHER, GOBLIN],
			[BRUTE, GUARD], [BRUTE, ARCHER, GOBLIN], [BRUTE, GOBLIN, DRUMMER],
			[TRAPPER, GUARD, GOBLIN]],
	# The Drowned Galleries (slice 2): the breach's creatures hold the
	# water. The new monsters (#166) join when their art lands.
	5: [[MINER], [HOUND], [LAMP_EATER], [MINER, MINER], [HOUND, HOUND], [MINER, BLOAT], [LAMP_EATER, MINER],
			[HOUND, HOUND, LAMP_EATER], [BLOAT, BLOAT, MINER], [MINER, MINER, HOUND], [VENOM_SPIDER, MINER, BLOAT],
			[BRUTE, MINER], [HOUND, HOUND, HOUND], [MINER, MINER, MINER], [LAMP_EATER, HOUND, MINER, BLOAT],
			[UNDERHOUND], [UNDERHOUND, MINER], [UNDERHOUND, HOUND, HOUND], [BORROWED], [BORROWED, LAMP_EATER]],
	# The Buried City (2026-11-27): its own creatures from the approved
	# descent concepts (#151/#152), with the Marrow Shepherd tending its
	# young in the streets and a few Underhounds still roaming up from below.
	"city": [[CHOIR], [UNFOLDING], [HOLLOW, HOLLOW], [SHEPHERD], [CHOIR, HOLLOW], [UNFOLDING, HOLLOW],
			[CHOIR, UNFOLDING], [SHEPHERD, HOLLOW], [HOLLOW, HOLLOW, CHOIR], [UNFOLDING, UNFOLDING, CHOIR],
			[SHEPHERD, CHOIR], [UNDERHOUND, HOLLOW, CHOIR], [UNFOLDING, HOLLOW, HOLLOW, CHOIR]],
	# The past city's missions (2026-12-02): what comes up from below while
	# the city still stands.
	"past": [[HOLLOW], [HOLLOW, HOLLOW], [UNFOLDING], [UNFOLDING, HOLLOW], [UNDERHOUND], [UNDERHOUND, UNDERHOUND],
			[CHOIR], [SHEPHERD], [UNFOLDING, UNFOLDING], [UNDERHOUND, HOLLOW, HOLLOW]],
	# The Court's Undercroft (2026-12-02): its vampires and their thralls.
	"undercroft": [[THRALL], [THRALL, THRALL], [NOBLE], [NOBLE, THRALL], [THRALL, THRALL, THRALL],
			[NOBLE, THRALL, THRALL], [NOBLE, NOBLE], [CHOIR, THRALL], [NOBLE, NOBLE, THRALL]],
	# The Black Reservoir: the stranger things the water hid.
	6: [[UNDERHOUND], [BORROWED], [MINER, MINER], [UNDERHOUND, UNDERHOUND], [UNDERHOUND, MINER], [BORROWED, LAMP_EATER],
			[BORROWED, UNDERHOUND], [UNDERHOUND, HOUND, HOUND], [MINER, MINER, UNDERHOUND], [BLOAT, UNDERHOUND, LAMP_EATER],
			[BORROWED, MINER, BLOAT], [UNDERHOUND, UNDERHOUND, HOUND], [BORROWED, UNDERHOUND, LAMP_EATER, MINER]],
}
## The Broodmother and the gate captain aren't in these tables: they wait
## in optional lairs instead (#145, data/packages/lair_*.tres).
## Full parties meet groups close to their size (#49): never more enemies
## than heroes standing, except one extra for a full party on the deepest
## floors; and groups of at least (heroes - 1) when there are any.
## Retreat lands the party this many steps away (trial of the owner's idea).
const RETREAT_DISTANCE := Vector2i(3, 6)
const Supplies := preload("res://scripts/supplies.gd")
const StrainRules := preload("res://scripts/strain.gd")

const CELL_SIZE := 2.0
const WALL_HEIGHT := 2.4
## Mixed into the site seed so each floor of a site gets its own layout.
const FLOOR_SEED_STEP := 7919

## Hand-drawn first floor for debugging (see use_debug_layout).
## '#' wall, '.' floor, 'S' start, 'D' closed passage, 'B' blocked passage,
## other letters are contents (see dungeon_map.gd). Rows must all be the
## same length.
const DEBUG_LAYOUT := [
	"############",
	"#S.C.#..E..#",
	"#D##B#.###.#",
	"#.#..#...#.#",
	"#.#.####.#.#",
	"#...#....#.#",
	"###.#.####.#",
	"#..T..#..R.#",
	"#.###.#.##.#",
	"#...#...#.>#",
	"############",
]

## Action name -> keys. Registered at startup so the input map lives in code.
const KEY_BINDINGS := {
	"move_forward": [KEY_W, KEY_UP],
	"move_back": [KEY_S, KEY_DOWN],
	"turn_left": [KEY_A, KEY_LEFT],
	"turn_right": [KEY_D, KEY_RIGHT],
	"step_left": [KEY_Q],  # sidestep (owner playtest, 2026-12-02)
	"step_right": [KEY_E],
	"toggle_debug": [KEY_F3],
	"toggle_map": [KEY_M, KEY_TAB],
	"toggle_pack": [KEY_I, KEY_B],
	"wait": [KEY_SPACE, KEY_PERIOD],  # a beat passes (#171)
	"quick_torch": [KEY_T],  # light a torch from the pack (owner, 2026-11-09)
	"toggle_view": [KEY_V],  # strategic (overhead) or exploration view (#248)
	"debug_hurt": [KEY_H],  # only while the F3 overlay is open
	"debug_heal": [KEY_J],
	"debug_injure": [KEY_K],
	"debug_strain": [KEY_L],
}

const TOUCH_BUTTON_SIZE := Vector2(88, 88)
const MESSAGE_SECONDS := 2.0
const AMBIENCE_VOLUME_DB := -10.0
const FOOTSTEP_VOLUME_DB := -6.0
const EFFECT_VOLUME_DB := -4.0
## Bleeding feedback (#71): a red flash at the screen edges and a heartbeat
## on each point lost. Lower health: stronger flash, faster heartbeat, and
## edges that stay dark between ticks.
const HEARTBEAT := Sounds.HEARTBEAT  # credited recorded source (#96/#54)
const HEARTBEAT_VOLUME_DB := -2.0
const WOUND_SHADER := """
shader_type canvas_item;
uniform float flash = 0.0;
uniform float dim = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(1.0, 1.25);
	float edge = smoothstep(0.26, 0.72, length(p));
	float red = edge * flash;
	float dark = edge * dim;
	float alpha = clamp(red + dark, 0.0, 0.95);
	COLOR = vec4(vec3(0.6, 0.02, 0.02) * red / max(red + dark, 0.001), alpha);
}
"""

## Seed for the site; 0 picks a new random site each run. The first floor
## uses this seed directly; deeper floors derive theirs from it. Every run
## prints its seed, so a site worth revisiting can be replayed.
@export var floor_seed := 0
## Use DEBUG_LAYOUT for the first floor instead of generating it.
@export var use_debug_layout := false
## Start with the debug overlay on (F3 toggles it while playing).
@export var show_debug := false
## How the site looks and what its features are called.
@export var environment_theme: EnvironmentTheme = preload("res://themes/cave.tres")
## Floors in this site; the deepest has no way further down.
@export var floors_in_site := 4
## The lone survivor the game starts with; the other two slots fill later.
@export var starting_hero: Companion = preload("res://data/companions/mara.tres")
## What the survivor carries at the start. Amounts follow ChatGPT's economy
## research (docs/starter-cave-economy-research.md); tune freely.
@export var starting_supplies: Dictionary[SupplyItem, int] = {
	preload("res://data/items/torch.tres"): 4,  # torches first; the lantern is an upgrade
	preload("res://data/items/ration.tres"): 2,
	preload("res://data/items/restorative_draught.tres"): 1,
	preload("res://data/items/dressing.tres"): 2,
}
## Play the opening escape (#30) when a new game starts.
@export var play_opening := true
## Floor 1's KayKit stores (#224, CC0; scripts/kaykit_pilot.gd). Adopted by
## the owner 2026-11-03; off for tests that compare the bare floor.
@export var kaykit_pilot := true
## Red edge flashes when bleeding costs health (#71). Settings (#52) can
## turn this off for players sensitive to flashing.
@export var screen_flashes := true
## Art for the fallen companions in the opening room, one per body (Node3D
## scenes whose origin sits on the floor). Missing files fall back to a plain
## placeholder shape. Static anonymous 3D travellers (#285); old sprite art retained.
@export var body_scenes: PackedStringArray = [
	"res://art/props/opening-bodies-3d-v1/fallen-a.tscn",
	"res://art/props/opening-bodies-3d-v1/fallen-b.tscn",
]
## The dying fire in the opening room (a Node3D scene on the floor).
## Missing file: placeholder embers. Solid, floor-registered 3D art (#285).
@export var fire_scene_path := "res://art/features/campfire-3d-v1/scene.tscn"
## Shown as the game opens on the deepest floor, where the companions died.
@export_multiline var opening_message := "Your companions lie still. Find the way out."

## Where the party appears on a floor.
enum Arrival { OPENING, FROM_ABOVE, FROM_BELOW }
## Pretend to be a modern iPhone in landscape (camera cutout on both sides,
## home bar at the bottom) to check the HUD stays clear of them on Windows.
@export var simulate_phone_safe_area := false


var _site_seed := 0
var _first_seed := 0  # the site seed on day 1
var _camp_state = CampState.new()  # day, stash, recovery (#40)
var _escort_label: Label  # the builders' escort (#189)
var _camp_state_note := ""  # a line for the results screen (#189)
var _camp: Control  # camp_screen.gd
var _active_cell := Vector2i(-1, -1)  # a fight or event in progress (redone after loading)
## The game as it stood when that fight or event began (#113). Saving
## mid-encounter writes this instead, so Continue restarts the encounter
## with both sides as they were: no fresh enemies against a spent party.
var _encounter_checkpoint := {}
## Enemies of a fight that isn't the room's own (an ambush, the gate, the
## queen), so a resumed game starts that same fight (#113).
var _active_fight: Array[EnemyType] = []
var _wipe_pending := false  # wiped: the save already holds the aftermath
var _save_queued := false
var _settings: Control  # settings_screen.gd (#52)
var _pause_menu: Control
var _cave_theme: EnvironmentTheme  # upper mine/outskirts; floor two and fortress have their own
var _next_opening := ""  # the next fight's round-one side (#73)
var _fight_kind := ""  # "gate" or "queen" while those fights run (#44)
var _elite_id := ""  # the named pack being fought ("elite" fights; elites.gd)
## Wandering monsters (owner, 2026-10-26): the floor's clock. Checks that
## walk a floor for something else can turn them off.
var _wanderers := Wanderers.new()
var wandering := true
## Fights on the map (#171, trial): monsters stand and move on the map.
## Checks that walk into rooms for something else can turn it off.
var fights_on_map := true
var _groups: Array = []  # Roamers.Group on this floor
var _roamer_root: Node3D
var _engaged = null  # the Roamers.Group being fought
var _props := {}  # cell -> prop node for this floor's room contents (#46)
## The area the party is in (#300): its id in Areas. `_depth` is its tier.
var _area := "mines"
var _wall_light_nodes := {}  # cell -> this floor's spare torch or wall lantern (2026-11-23)
var _cell_now := Vector2i(-1, -1)
var _cell_before := Vector2i(-1, -1)  # where to step back to from the hall's door
var _party_state  # party_state.gd: heroes and time, kept across floors
var _cards: Array[PanelContainer] = []  # party_card.gd, one per slot
var _depth := 0
var _floors := {}  # depth -> dungeon_map.gd, kept so revisited floors remember their state
var _map  # dungeon_map.gd for the current floor
var _level: Node3D
var _party: Node3D
var _minimap: Control
var _full_map: Control  # full-screen overlay
var _full_map_view: Control
var _full_map_title: Label
var _full_map_close: Button
var _debug_label: Label
var _message_label: Label
var _message_tween: Tween
var _prompt: Control
var _prompt_label: Label
var _prompt_buttons: Array[Button] = []  # yes, then no
var _prompt_choices: HBoxContainer  # where _choose's buttons go
var _prompt_action := Callable()
var _prompt_no_action := Callable()
var _pack: Control  # pack_screen.gd
var _combat: Control  # combat_screen.gd
var _event_screen: Control  # event_screen.gd
var _overlook: Control
var _overlook_stash: Control
var _room_events = RoomEvents.new()
var _expedition  # expedition.gd: this expedition's record (#17)
var _results: Control  # results_screen.gd
var _preparation: Control  # preparation_screen.gd
var _ending := false
var _floor_started := false
var _in_opening := false
var _opening := {}  # opening_generator.gd output
var _bleed_clock := 0
var _exit_cell := Vector2i(-1, -1)
var _hint_box: Control
var _hint_label: Label
var _hint_ok: Button
var _hint_shade: ColorRect
var _hint_icon: TextureRect  # what the card is about, at a glance (#105)
var _hint_ring: Panel  # hint_ring.gd: circles the button to press
var _spotlight: Control  # spotlight.gd: dims all but that button (the knife drop)
var _torch_button: Button  # torch_button.gd: one-press torch and the light left
var _hint := ""  # which hint is showing
var _hint_text := ""
var _hint_inside := ""  # a "pack" card's text once the Pack is open
var _hint_mode := ""  # "act", "pack" or "ok" (see _show_hint)
var _hint_queue: Array = []  # a card waiting for an "ok" card to close
var _chest: Control  # chest_screen.gd
var _web2_at := -1  # step she broke the second web
var _starting_weapon: Equipment  # the hero's broken weapon, dropped in the tutorial
## The fallen companion's weapon this hero takes in the opening (balance report).
var _opening_weapon: Equipment = IRON_SWORD
var _trip_at := -1
var _tripped := false
var _spider_swings := 0
var _opening_chest_cell := Vector2i(-1, -1)
var _level_chest_open := false
var _chest_looted := false
var _hints_done := {}
var _tip_queue: Array = []  # first-time tips waiting their turn: [key, text]
var _steps_taken := 0
var _opening_fights_done := 0
var _next_fight_at := 0
var _last_fight_step := 0
var _panic_started := false
var _searched_bodies := {}  # body cell -> true once actually searched
var _eyelids: Control
var _dialogue_box: PanelContainer  # dialogue_box.gd
var _last_line := ""
var _last_spoke_at := -100.0
var _said := {}  # one-off remarks already made
var _rng := RandomNumberGenerator.new()  # trinket drops and rewards (#135)
## Finds that didn't fit, waiting to be offered beside the pack (#133):
## SupplyItem or Equipment -> how many.
var _overflow := {}
var _last_lost_remark := 0
var _eyelid_top: ColorRect
var _eyelid_bottom: ColorRect
var _in_combat := false
var _touch_pad: Control
var _pack_button: Button
var _safe_area: Control  # HUD lives in here, clear of notches and home bars
var _full_map_margin: MarginContainer
var _ambience_player: AudioStreamPlayer
var _footstep_player: AudioStreamPlayer
var _effect_player: AudioStreamPlayer
var _music: Node  # music.gd: a track per place (#54)
var _conversation: Control  # conversation_screen.gd (#122)
var _quest_log: Control  # quest_log.gd (#123)
var _past_map: Control  # past_city_screen.gd: the living city's places (2026-12-02)
var _past_note := ""  # what the city map says first when it next opens
var _stage: Node3D  # battle_stage.gd: fog and darkness behind every fight
var _spoils: Control  # spoils_screen.gd: retired by #231 (spoils show on the cards), kept for its arrival art
var _vision: CanvasLayer  # vision_filter.gd: the cold blue of memories and dreams
var _ambience: Node  # ambience.gd: fog, creeping darkness, eyes beyond the light (#129)
var _wound_overlay: ColorRect
var _panic_blink: ColorRect  # the eyes squeezing shut as panic bolts
var _wound_tween: Tween
var _heart_player: AudioStreamPlayer
var _bleed_ticks := 0  # bleed ticks shown this run (for tests)


func _ready() -> void:
	_register_input_actions()
	Settings.apply(get_tree())
	_build_environment()
	_cave_theme = environment_theme
	_site_seed = floor_seed if floor_seed != 0 else randi()
	_rng.randomize()
	_first_seed = _site_seed
	_camp_state.start(_first_seed, _party_state)
	_camp_state.day_passed.connect(_on_camp_day_passed)
	print("Floor seed: ", _site_seed)
	_party_state = PartyState.new()
	# The hero chosen on the title's hero screen (#95).
	if SaveGame.new_game_hero() != "" and ResourceLoader.exists(SaveGame.new_game_hero()):
		starting_hero = load(SaveGame.new_game_hero())
	SaveGame.set_new_game_hero("")
	_party_state.add_member(starting_hero)
	# The opening starts with nothing; she's restocked at camp (#69).
	if use_debug_layout or not play_opening:
		for item in starting_supplies:
			_party_state.supplies.add(item, starting_supplies[item])
	_expedition = Expedition.new(_party_state, 1)
	_room_events.loot_found.connect(func(loot): _expedition.add_found(loot))
	_room_events.gold_found.connect(func(amount): _expedition.gold_found += amount)
	_room_events.camp = _camp_state  # events can move quests on (#123)
	_room_events.gold_found.connect(func(_amount): Sounds.play(self, "coins"))
	_party_state.supplies.torch_flared.connect(func(): Sounds.play(self, "torch"))
	_party_state.supplies.torch_burnt_out.connect(func(): Sounds.play(self, "burnout", -7.0))

	_minimap = Minimap.new()
	_build_ui(_minimap)
	add_child(CreatureFraming.new(self))
	_party = Party.new()
	_party.moved.connect(_minimap.on_party_moved)
	_minimap.sensed = _sensed_cells  # a Mage's Watchful eye (#170)
	_full_map_view.sensed = _sensed_cells
	_minimap.quest_open = _quest_site_open  # quest sites still to do (#230)
	_full_map_view.quest_open = _quest_site_open
	_party.moved.connect(_full_map_view.on_party_moved)
	_party.moved.connect(_on_party_moved)
	_party.entered_cell.connect(_on_party_entered_cell)
	_party.opened_door.connect(_on_party_opened_door)
	_party.blocked_by.connect(_on_party_blocked)
	_party.interacted.connect(_on_party_interacted)
	_party.opened_door.connect(_on_opening_web_torn)
	_build_audio()
	_party.stepped.connect(func(cell):
		if _map != null and not _in_opening and _map.marks.get("shallow", {}).has(cell):
			Sounds.play(self, "step_splash", FOOTSTEP_VOLUME_DB, 0.04)  # a Damp Caves puddle (#310)
		elif _map == null or not _map.is_water(cell) or _in_opening:
			_footstep_player.play()
		if _area == "damp" and not _in_opening:
			Sounds.now_and_then(self, "drip", DRIP_CHANCE, FOOTSTEP_VOLUME_DB - 6.0))  # a drip somewhere near (#310)
	_party.stepped.connect(func(_cell):
		_update_lantern()  # the destination is already current, before its time cost
		_party_state.advance_time(_party_state.step_time()))
	_party.stepped.connect(_on_opening_step)
	_party.bumped.connect(func(_cell): _update_hints("bumped"))
	_party.opened_door.connect(func(_cell): _update_hints("web_torn"))
	_party.opened_door.connect(func(_cell): if "web" in environment_theme.closed_name.to_lower(): _say("web"))  # not the Damp Caves' root curtains
	_party.moved.connect(func(_cell, _facing): _update_hints("moved"))
	_party.bumped.connect(func(cell):
		var blocked: bool = _map != null and _map.door_at(cell) == DungeonMap.Door.BLOCKED and environment_theme.blocked_sound != null
		_play_effect(environment_theme.blocked_sound if blocked else environment_theme.bump_sound))
	_party.panicked.connect(_on_party_panicked)
	_party.bumped.connect(_on_party_bumped_wall)
	_party_state.changed.connect(_on_party_state_changed)
	_party_state.brew_revealed.connect(_reveal_floor)  # a revealing brew (#175)
	Brews.refresh(_party_state.supplies)
	_on_party_state_changed(false)  # note starting states without announcing them
	add_child(_party)
	_party.setup(CELL_SIZE)
	_ambience.attach(_party, _party.camera)
	_tactical = TacticalView.new()
	add_child(_tactical)
	_stage = BattleStage.new()  # fights take place on a dark stage (owner, 2026-10-20)
	_party.camera.add_child(_stage)
	_stage.fit(_party.camera)
	_party_state.supplies.changed.connect(_update_lantern)
	_party_state.supplies.light_band_changed.connect(_on_light_band_changed)
	_update_lantern()
	_camp_state.changed.connect(_save_soon)
	var saved: Dictionary = SaveGame.read() if SaveGame.continue_requested() else {}
	SaveGame.set_continue_requested(false)
	# #80: new story starts (or a restarted tutorial) reach a partial camp.
	# Existing campaigns and explicit debug/test starts keep their saved services.
	if play_opening and not use_debug_layout and (saved.is_empty() or saved.get("opening", false)):
		_camp_state.begin_arrivals()
	# The survivor wakes on the deepest floor and climbs out (#8). The debug
	# layout is a single hand-drawn floor, so it starts there instead.
	if not saved.is_empty() and not saved.get("opening", false):
		_restore(saved)
	elif not saved.is_empty():
		# Saved during the opening: the short scripted escape starts again,
		# in the same maze (#45).
		_site_seed = saved["seed"]
		_first_seed = _site_seed
		if saved.has("hero") and ResourceLoader.exists(saved["hero"]):
			starting_hero = load(saved["hero"])
			_party_state.members.clear()
			_party_state.add_member(starting_hero)
			_refresh_cards()
		_begin_opening()
	elif use_debug_layout or not play_opening:
		_go_to_floor(1, Arrival.OPENING)
	elif SaveGame.skip_opening():
		SaveGame.set_skip_opening(false)
		_skip_opening.call_deferred()
	else:
		_begin_opening()
	_set_debug(show_debug)
	if "--verify-cavern" in OS.get_cmdline_user_args():
		var refuge: Node3D = _props.get(_map.marks.get("refuge",Vector2i(-1,-1))) if _map else null
		print("AREA_CHECK "+JSON.stringify({"area":_area,"terrain_version":_map.terrain_version,"height_cells":_map.elevations.size(),"party_y":_party.position.y,"floor_y":_map.floor_y(_party.cell),"refuge_asset":refuge.get_meta("asset_id","") if refuge else "","refuge_state":refuge.state if refuge and "state" in refuge else ""}))
	if "--verify-fortress" in OS.get_cmdline_user_args():
		var gates: Array=[]
		for c: Vector2i in _map.marks.get("gates",[]):
			var node: Node3D=_level._door_nodes.get(c)
			if node:gates.append({"asset":node.get_meta("asset_id",""),"state":node.state})
		var hall: Array=[]
		var occupied:=_level.get_node_or_null("HallOccupation")
		if occupied:
			for node in occupied.get_children():hall.append({"asset":node.get_meta("asset_id",""),"state":node.state})
		print("FORTRESS_CHECK "+JSON.stringify({"area":_area,"gate_broken":_camp_state.gate_broken,"king_defeated":_camp_state.queen_defeated,"gates":gates,"hall":hall,"routes":_map.marks.get("descent_art",{}).values()}))
	if "--verify-jail" in OS.get_cmdline_user_args():
		var cells: Array=[]
		for p: Dictionary in _map.marks.get("puzzles",[]):
			if p.kind!="key":continue
			var door: Node3D=_level.get_node_or_null("Puzzle_%d_%d"%[p.door.x,p.door.y])
			var desk: Node3D=_level.get_node_or_null("Puzzle_%d_%d"%[p.key.x,p.key.y])
			cells.append({"held":p.held,"open":p.open,"door":door.state if door and "state" in door else "","desk":desk.state if desk and "state" in desk else ""})
		print("JAIL_CHECK "+JSON.stringify({"area":_area,"theme":environment_theme.resource_path,"cells":cells}))
	if "--verify-hollows" in OS.get_cmdline_user_args():
		print("HOLLOWS_CHECK "+JSON.stringify({"area":_area,"glowing":_party_state.in_glow,"lit":_party.lit,"band":_party_state.effective_light_band(),"pockets":Hollows.pockets(_map).size(),"sickness":_party_state.members.map(func(h): return h.spore_sick),"health_hidden":_party_state.members.map(func(h): return h.health_hidden())}))


func _unhandled_input(event: InputEvent) -> void:
	if is_instance_valid(_overlook) and _overlook.visible:
		if event.is_action_pressed("ui_cancel"):
			_overlook_target("mine")
		get_viewport().set_input_as_handled()
		return
	if _hint_mode == "ok" and event.is_action_pressed("ui_accept"):
		_finish_hint()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("toggle_debug"):
		_set_debug(not _debug_label.visible)
	elif _debug_label.visible and event.is_action_pressed("debug_hurt") and not _party_state.members.is_empty():
		_party_state.members[0].change_health(-3)
	elif _debug_label.visible and event.is_action_pressed("debug_heal") and not _party_state.members.is_empty():
		_party_state.members[0].add_effect_over_time("health", 6, 12)
	elif _debug_label.visible and event.is_action_pressed("debug_strain") and not _party_state.members.is_empty():
		_party_state.members[0].change_strain(20.0)
	elif _debug_label.visible and event.is_action_pressed("debug_injure") and not _party_state.members.is_empty():
		_party_state.members[0].add_injury(DEBUG_INJURIES.pick_random())
	elif event.is_action_pressed("wait"):
		_wait()
	elif event.is_action_pressed("quick_torch"):
		_quick_torch()
	elif event.is_action_pressed("toggle_view"):
		_toggle_view()
	elif event.is_action_pressed("toggle_map"):
		_set_full_map(not _full_map.visible)
	elif _full_map.visible and event.is_action_pressed("ui_cancel"):
		_set_full_map(false)
	elif event.is_action_pressed("toggle_pack"):
		_set_pack(not _pack.visible)
	elif _pack.visible and event.is_action_pressed("ui_cancel"):
		_open_pause_menu()
	elif _prompt.visible and event.is_action_pressed("ui_accept"):
		_answer_prompt(true)
	elif _prompt.visible and event.is_action_pressed("ui_cancel"):
		_answer_prompt(false)
	elif event.is_action_pressed("ui_cancel"):
		_open_pause_menu()
		get_viewport().set_input_as_handled()


func _open_pause_menu() -> void:
	if _settings.visible or _quest_log.visible or _pause_menu.visible or _past_map.visible:return
	_pause_menu.open()  # existing save_and_exit remains the saving authority


## Builds (or returns to) a floor. Arriving from above puts the party at the
## way up; arriving from below puts it at the way down; the opening uses the
## floor's start cell.
## True if a story quest wants a site on this floor that `map` lacks: not
## recorded, or recorded but with any of its events gone (2026-11-24).
func _missing_quest_site(map, depth: int) -> bool:
	if _in_opening or use_debug_layout:
		return false
	_repair_site_records(map, depth)
	var events: Array = map.events.values()
	for package: QuestPackage in Packages.active(_camp_state, depth, _area, Areas.on_main_path(_area)):
		if package.id not in map.packages:
			return true
		for event: RoomEvent in package.events:
			if event not in events:
				return true
	return false


## A floor that holds a quest's events but lost its note of the site (seen
## in the owner's game, 2026-11-24): the note is rebuilt from where the
## events lie, so the site is kept, marked and protected.
func _repair_site_records(map, depth: int) -> void:
	if _area == "fortress": _record_lower_gate_stair(map)
	for package: QuestPackage in Packages.active(_camp_state, depth, _area, Areas.on_main_path(_area)):
		if package.id in map.packages or package.events.is_empty():
			continue
		var cells: Array = []
		for c in map.events:
			if map.events[c] in package.events:
				cells.append(c)
		if cells.size() < package.events.size():
			continue  # really missing: the floor is built again
		var site := Rect2i(cells[0], Vector2i.ONE)
		for c in cells:
			for r in map.room_around(c):
				site = site.expand(r).expand(r + Vector2i.ONE)
		site = site.grow(1)
		map.packages.append(package.id)
		if not map.marks.has("sites"):
			map.marks["sites"] = {}
		map.marks["sites"][package.id] = site
		if Quests.INFO.has(package.quest) and not Quests.INFO[package.quest]["hidden"]:
			if not map.marks.has("quests"):
				map.marks["quests"] = {}
			map.marks["quests"][package.quest] = site
			if QUEST_SITE_NAMES.has(package.quest):
				if not map.marks.has("quest_names"):
					map.marks["quest_names"] = {}
				map.marks["quest_names"][package.quest] = QUEST_SITE_NAMES[package.quest]
		_note_site_trouble(depth, "rebuilt the record of %s from its events at %s" % [package.id, cells])


## Anything odd about quest sites goes in user://quest_sites.log, to find
## the cause if it ever happens again (2026-11-24).
func _note_site_trouble(depth: int, what: String) -> void:
	var line := "%s day %d seed %d floor %d: %s" % [Time.get_datetime_string_from_system(), _camp_state.day, _site_seed, depth, what]
	push_warning(line)
	var path := "user://quest_sites.log"
	var file := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if file:
		file.seek_end()
		file.store_line(line)


## For the F3 overlay (2026-11-24): each story site this floor should have,
## where it is and whether it's really there.
func _quest_site_report() -> String:
	if _map == null or _in_opening:
		return "-"
	var parts: Array[String] = []
	var events: Array = _map.events.values()
	for package: QuestPackage in Packages.active(_camp_state, _depth, _area, Areas.on_main_path(_area)):
		var site: Rect2i = _map.marks.get("sites", {}).get(package.id, _map.marks.get("quests", {}).get(package.quest, Rect2i()))
		var whole: bool = package.id in _map.packages and package.events.all(func(e): return e in events)
		parts.append("%s %s at %s" % [package.id, "OK" if whole else "MISSING", str(site.get_center()) if site.size != Vector2i.ZERO else "?"])
	return ", ".join(parts) if not parts.is_empty() else "none wanted here"


## Layouts tried before a floor gives up on fitting a story site.
const STORY_SITE_TRIES := 40


## Goes to the main-path area at `depth` (the old floors; tests and saves).
func _go_to_floor(depth: int, arrival: Arrival) -> void:
	_go_to_area("opening" if depth == OPENING_DEPTH else Areas.main_for(depth), arrival)


## Builds (or returns to) area `id` (#300). Arriving from above puts the
## party at its way up; from below (`from_area`, the area left), at the way
## down that leads back there.
func _go_to_area(id: String, arrival: Arrival, from_area := "") -> void:
	var previous := _area
	var depth: int = Areas.depth(id)
	var key = Areas.key(id)
	_area = id
	_party_state.area = id  # spores and the like (challenges.gd, #305)
	if not _in_opening:
		_camp_state.areas_seen[id] = true
	var waited := 0
	if _floor_started:
		# Owner rule (#8): durations finish between floors - but the time they
		# still needed is spent (#65), so the stairs aren't a free rest.
		waited = _party_state.remaining_effect_time()
		_party_state.advance_time(waited)
		_party_state.complete_pending_effects()
	_floor_started = true
	_depth = depth
	# No wanderers in the Rest Area or a boss lair.
	_wanderers.arrive_on(0 if Areas.is_safe(id) or Areas.is_lair(id) else depth, _party_state.time_elapsed, Challenges.wander_pace(id))
	_apply_theme()
	_expedition.visit_floor(depth)
	if id == "city" and not _in_opening and Quests.stage(_camp_state, "temple_way") == Quests.Stage.UNKNOWN:
		Quests.set_stage(_camp_state, "temple_way", Quests.Stage.ACTIVE)  # the ruined city's quest (2026-12-02)
		_add_to_message.call_deferred("At the city's heart stands a temple, its doors sealed with marks you can't read. Whatever opens them was kept somewhere in these streets. (New quest: The Sealed Temple.)")
	# A floor kept from earlier today, made before a quest that belongs on it
	# was taken, has no site for it: build it again (owner playtest,
	# 2026-11-22: floor 1 with no survey party, and its way down shut).
	if _floors.has(key) and _missing_quest_site(_floors[key], depth):
		_floors.erase(key)
	if not _floors.has(key):
		var layout: PackedStringArray
		var marks := {}
		var stamped: Dictionary
		# A story quest's site must fit (its floor's way on can wait for it):
		# if this layout has no room, the next one is tried (2026-11-22),
		# as many as it takes (2026-11-24: never carry on without it).
		for attempt in STORY_SITE_TRIES:
			layout = _make_layout(depth, attempt)
			marks = {}
			if id == "fortress" and not use_debug_layout:
				var fortress: Dictionary = Fortress.fortify(layout, _camp_state.gate_broken)
				layout = fortress["layout"]
				marks = {"hall": fortress["hall"], "gates": fortress["gates"]}
			# Ways on to the side areas (#300), each in a far room (never the
			# King's hall).
			if not use_debug_layout and not Areas.info(id)["side"].is_empty() and not Areas.is_lair(id):
				var side_rng := RandomNumberGenerator.new()
				side_rng.seed = hash([_site_seed, id, attempt, "exits"])
				var with_exits: Dictionary = Areas.add_side_exits(layout, id, side_rng, marks.get("hall", []) + marks.get("gates", []))
				layout = with_exits["layout"]
				marks["exits"] = with_exits["exits"]
			# Quest packages the story wants here (#123), stamped into rock.
			# Never join a package through the queen's hall or past her gates.
			var avoid: Array = marks.get("hall", []) + marks.get("gates", [])
			var join: Dictionary = {}
			if not avoid.is_empty():
				var plain = DungeonMap.new(layout, depth)
				join = plain.walking_distances(plain.find_content(DungeonMap.Content.STAIRS_UP))
			# Story sites belong to the main path; side areas have their own.
			var story: Array = [] if _in_opening else Packages.active(_camp_state, depth, id, Areas.on_main_path(id))
			var wanted: Array = story.duplicate()
			if not _in_opening and not Areas.is_safe(id) and not Areas.is_lair(id):
				wanted += Packages.lairs(depth, _site_seed + depth * 7919 + 29) + Packages.territories(depth, _site_seed + depth * 7919 + 31)
			stamped = Packages.place(layout, wanted, _site_seed + depth * 7919 + 13 + attempt * 101, avoid, join)
			if not story.any(func(p): return p.id in stamped["failed"]):
				break
			if attempt == STORY_SITE_TRIES - 1:
				# Last resort: the first layout with the story sites alone
				# (no lairs or territories competing for the rock).
				var tries_failed: Array = stamped["failed"]
				layout = _make_layout(depth, 0)
				stamped = Packages.place(layout, story, _site_seed + depth * 7919 + 13, avoid, join)
				_note_site_trouble(depth, "all %d layouts failed %s; story alone: placed %s, failed %s" % [STORY_SITE_TRIES, tries_failed, stamped["placed"], stamped["failed"]])
		var refuge := Vector2i(-1, -1)
		if id == "rest" and not use_debug_layout and not _in_opening:  # the Rest Area's camp (#300)
			var placed: Dictionary = {"layout":stamped["layout"],"cell":RestApproach.REFUGE}
			marks["rest_approach"] = RestApproach.SITE
			stamped["layout"] = placed["layout"]
			refuge = placed["cell"]
			if refuge != Vector2i(-1, -1):
				marks["refuge"] = refuge
		# Puzzles (owner, 2026-11-21): one-way doors, a lever and gate, a key
		# and locked door, kept clear of quests, the refuge and the hall,
		# and only ever placed where the floor stays solvable.
		if not use_debug_layout and not _in_opening and not Areas.is_safe(id) and not Areas.is_lair(id):
			var keep_clear: Array = stamped["events"].keys() + stamped["fights"].keys() + marks.get("hall", []) + marks.get("gates", [])
			if refuge != Vector2i(-1, -1):
				keep_clear.append(refuge)
			for site_id in stamped["sites"]:
				var site: Rect2i = stamped["sites"][site_id]
				for x in range(site.position.x - 1, site.end.x + 1):
					for y in range(site.position.y - 1, site.end.y + 1):
						keep_clear.append(Vector2i(x, y))
			# The Jail: a locked cell, always, with the jailer's keys somewhere.
			var chances: Dictionary = {"oneway": 0.3, "key": 1.0, "lever": 0.0} if id == "jail" else Challenges.puzzle_chances(id, Puzzles.CHANCE)
			var laid: Dictionary = Puzzles.place(stamped["layout"], depth, _site_seed + depth * 7919 + 43 + (posmod(hash(id), 997) if not Areas.on_main_path(id) else 0), keep_clear, chances, ["key"] if id == "jail" else [])
			stamped["layout"] = laid["layout"]
			if not laid["puzzles"].is_empty():
				marks["puzzles"] = laid["puzzles"]
		_floors[key] = DungeonMap.new(stamped["layout"], depth)
		_floors[key].marks = marks
		if marks.has("rest_approach"):
			for cell in RestApproach.FURNITURE: _floors[key].solid[cell]=true
		Puzzles.make_solid(_floors[key])  # shut doors, the lever and the key's resting place
		_assign_events(_floors[key])
		for p: Dictionary in marks.get("puzzles", []):
			if p.has("chest"):  # behind a puzzle: a silver chest (chest_tiers.gd)
				ChestTiers.set_tier(_floors[key], p["chest"], "silver")
				_floors[key].events[p["chest"]] = load(ChestTiers.HOARD_EVENT % "silver")
		if not Areas.is_safe(id) and not Areas.is_lair(id):
			_choose_elite(_floors[key], depth)
		# Each way down named on the full map once found (#300).
		if Areas.children(id).size() > 1 or not _floors[key].marks.get("exits", {}).is_empty():
			var names := {}
			for y in _floors[key].height:
				for x in _floors[key].width:
					var c := Vector2i(x, y)
					if _floors[key].content_at(c) == DungeonMap.Content.STAIRS_DOWN:
						var dest: String = _floors[key].marks.get("exits", {}).get(c, Areas.info(id)["main"])
						if dest != "":
							names[c] = Areas.area_name(dest) + (" (a boss lair)" if Areas.is_lair(dest) else "")
			_floors[key].marks["exit_names"] = names
		for cell in stamped["events"]:
			_floors[key].events[cell] = stamped["events"][cell]
		if refuge != Vector2i(-1, -1):
			_floors[key].events[refuge] = Refuge.EVENT
		_floors[key].fight_groups = stamped["fights"]
		if Areas.is_lair(id):
			_stock_lair(_floors[key], id)
		_floors[key].packages = stamped["placed"]
		# Visible quests' sites, marked on the map once seen (owner playtest, #230).
		var sites := {}
		for site_id in stamped["sites"]:
			var package: QuestPackage = Packages.find(site_id)
			if package.lair == "" and package.chance == 0.0 and Quests.INFO.has(package.quest) and not Quests.INFO[package.quest]["hidden"]:
				sites[package.quest] = stamped["sites"][site_id]
		marks["sites"] = stamped["sites"]  # every package's site, kept clear below
		# The named pack never starts inside a site (it may walk through).
		if not _floors[key].marks.get("elite", {}).is_empty():
			var start: Vector2i = _floors[key].marks["elite"]["cell"]
			if stamped["sites"].values().any(func(r: Rect2i): return r.grow(1).has_point(start)):
				_floors[key].marks.erase("elite")
		if not sites.is_empty():
			marks["quests"] = sites
			# Names are metadata; exploration reveals them like other landmarks.
			marks["quest_names"] = {}
			for quest in sites:
				if QUEST_SITE_NAMES.has(quest):
					marks["quest_names"][quest] = QUEST_SITE_NAMES[quest]
		_floors[key].lairs = stamped["lairs"]
		if id == "damp" and not use_debug_layout:
			# The Damp Caves (2026-11-26): stretches of deep water to wade in
			# the passages, and shallow puddles in rooms (looks only).
			Galleries.flood(_floors[key], _site_seed + 2 * 7919 + 37, false, 2)
			_floors[key].marks["shallow"] = Galleries.puddles(_floors[key], _site_seed + 2 * 7919 + 39)
		if Areas.theme(id) == "galleries" and not use_debug_layout:  # slice 2: water, until it's drained
			var drained := Quests.has_flag(_camp_state, "dry_passage", "opened") if depth == Galleries.DEPTH \
					else Quests.has_flag(_camp_state, "reservoir", "diverted")
			Galleries.flood(_floors[key], _site_seed + depth * 7919 + 37, drained, depth)
		if not _in_opening and not use_debug_layout:
			Gates.place(_floors[key], id, _site_seed)  # formation gates (#305), before the wall lights
			Spikes.place(_floors[key], id, _site_seed)  # spiked walls (2026-12-01)
			if id != "rest": WallLights.place(_floors[key], depth, _site_seed, Challenges.light_share(id))  # spare torches, old lanterns; few in the spores (#305)
			if Hollows.glows(id):
				Hollows.place_glow(_floors[key], _site_seed + depth * 7919 + posmod(hash(id), 997))  # glowing rooms (#304)
	_map = _floors[key]
	if _missing_quest_site(_map, depth):
		_note_site_trouble(depth, "the floor was built without a site the story needs: %s" % _quest_site_report())
	_place_bodies()  # lost in a wipe, waiting to be found (#180)
	_build_level()
	_minimap.setup(_map)
	_full_map_view.setup(_map)
	_apply_view.call_deferred()  # a new level: lift or lower the view to the player's choice (#248)
	var cell: Vector2i = _map.start_cell
	if arrival == Arrival.FROM_ABOVE:
		cell = _map.find_content(DungeonMap.Content.STAIRS_UP)
	elif arrival == Arrival.FROM_BELOW:
		cell = _exit_to(from_area)
	_party.place(_map, cell)
	_spawn_room_groups()
	if _in_opening:
		pass  # the wake-up shows the opening line once the bodies are in view
	elif arrival == Arrival.OPENING and not use_debug_layout:
		_show_message(opening_message)
	elif waited > 0:
		_show_message("%s · waited %d while it took hold" % [Areas.area_name(id), waited])
	else:
		# The arrival card: what the area leans on, and a warning if the party
		# has none of its classes (#305: learn to read an area, recruit for it).
		var character: String = Challenges.arrival_line(id, _party_state)
		_show_message(Areas.area_name(id) + (" · " + character if character != "" else ""))
	_fortress_signs(depth)
	var lost: Array = _camp_state.bodies_on(key).map(func(h): return h.display_name)
	if not lost.is_empty() and not _in_opening:  # #180
		_show_message("%s · depth %d · somewhere here lie %s" % [Areas.area_name(_area), depth, " and ".join(lost)])
	# A quest's site on this floor: say how the map shows the way (owner,
	# 2026-11-23: the survey party was still too hard to find).
	if not _in_opening and _map.marks.get("quests", {}).keys().any(_quest_site_open):
		_tip("quest_site_near", "Your quest's site is somewhere on this floor. Explore: once you're close, it's marked on your map in amber.")
	# The Rest Area reached (#300): the scouts mark the way from camp.
	if id == "rest" and not _camp_state.rest_secured and not use_debug_layout:
		_camp_state.rest_secured = true
		_show_message("The Rest Area: a bare scouts' shelter, safe from the dark. Quartermaster Garran could make it a real camp.")
	if id == "rest" and _camp_state.builders_arrived():  # the escort made it (#189)
		_refresh_escort()
		_show_message("Hob and Wenna set down their tools: the Rest Area camp is established. A full rest, a store, and the scouts' route straight here.")
	if not _in_opening and _party_state.members.size() > 1:
		_tip("row_tap", "Tap a hero's front/back tag on their card any time to change rows. Front heroes take the blows; back heroes need reach (a spear, a sling, a prayer) to strike.")
	_past_arrival(id, arrival, previous)
	_save_now()  # autosave on every floor change (#45)


## The player's view (#248, owner 2026-11-17): from above (strategic) or
## through the party's eyes (exploration), switched any time with V or the
## View button. The Settings switch is the same choice. The opening and the
## dark stage stay first person.
func _wants_overhead() -> bool:
	return _overhead_on() and not _in_opening and _map != null and not _camp.visible and not _ending


## The view from above (#248) works from this floor on. Owner, 2026-11-21:
## switched off on every floor for now (exploring from above was less fun);
## the code stays for the complex fights later. Set to 4 to bring it back
## from the fortress, and show its Settings switch again (settings_screen.gd).
const OVERHEAD_OFF := 999
@export var overhead_from_floor := OVERHEAD_OFF


func _overhead_allowed() -> bool:
	return _depth >= overhead_from_floor


## The player wants the view from above, and this floor allows it.
func _overhead_on() -> bool:
	return Settings.get_value("view_above") and _overhead_allowed()


func _toggle_view() -> void:
	if _in_opening or _camp.visible or _ending or not _overhead_allowed():
		return
	Settings.set_value("view_above", not Settings.get_value("view_above"))
	if _in_combat and _combat._state and _combat._state.field:
		if Settings.get_value("view_above"):
			_tactical.enter(self, _combat._state)
		else:
			_tactical.exit()
	elif not _in_combat:
		_apply_view()
	_update_view_button()


## Lifts or lowers the view to match the player's choice (not mid-fight).
func _apply_view() -> void:
	_update_view_button()
	if _tactical == null or _in_combat:
		return
	if _wants_overhead():
		_tactical.enter(self, null)
	else:
		_tactical.exit()
	_update_view_button()


func _update_view_button() -> void:
	if _view_button:
		_view_button.text = "Eyes" if Settings.get_value("view_above") else "Above"
		_view_button.visible = not _in_opening and _overhead_allowed()


const CavernTerrain := preload("res://scripts/cavern_terrain.gd")
const RestApproach := preload("res://scripts/rest_approach.gd")
const CAVERN_THEME := preload("res://art/props/cavern-rest-v1/theme.tres")

func _world_at(cell: Vector2i) -> Vector3:
	return _map.world_at(cell,CELL_SIZE)

func _build_level() -> void:
	if _area == "cavern" and not use_debug_layout: CavernTerrain.ensure(_map)
	_apply_area_atmosphere()
	if _area != "opening": _party.move_time = .42 if not _map.elevations.is_empty() else Party.MOVE_TIME
	if _level:
		_level.queue_free()
	_level = LevelBuilder.new()
	var visual_theme: EnvironmentTheme=environment_theme
	if _depth==OPENING_DEPTH and _in_opening and _exit_cell!=Vector2i(-1,-1):
		visual_theme=environment_theme.duplicate()
		visual_theme.ascent_scene=preload("res://art/features/transitions-3d-v1/daylight-mouth.tscn")  # 3D (#250)
	_mark_way_art()
	_level.build(_map, visual_theme, CELL_SIZE, 5.6 if _map.marks.has("rest_approach") else _wall_height())
	if _map.marks.has("rest_approach"): RestApproach.geometry(_level,CELL_SIZE,visual_theme.floor_material)
	_play_place_music()
	add_child(_level)
	_add_room_props()
	for cell in _map.marks.get("formation_gates", {}):  # #305
		_level.add_child(Gates.build_prop(_map, cell, _camp_state.gates_open.has(Gates.at(_map, cell)), CELL_SIZE))
	for cell: Vector2i in _map.marks.get("spikes", {}):  # spiked walls (2026-12-01)
		for dir: Vector2i in _map.marks["spikes"][cell]:
			_level.add_child(Spikes.build_prop(_map, cell, dir, CELL_SIZE))
	for cell in _map.water:  # floor 5's deep water (placeholder art, #166)
		var surface := Galleries.water_surface(cell,CELL_SIZE,Settings.get_value("flashes"))
		surface.position.y += _map.floor_y(cell); _level.add_child(surface)
	for cell in _map.marks.get("shallow", {}):  # the Damp Caves' puddles: looks only
		var surface := Galleries.shallow_surface(cell,CELL_SIZE,Settings.get_value("flashes"))
		surface.position.y += _map.floor_y(cell); _level.add_child(surface)
	if _depth == OPENING_DEPTH and _in_opening:
		_add_opening_dressing()
		Dressing.dress_opening(_level, _map, _site_seed, CELL_SIZE, _wall_height())  # the new 3D pieces (2026-11-09)
	elif _area == "cavern" and not use_debug_layout and _map.elevations.is_empty():
		_add_outskirts_dressing()
	var landmarks := {}
	if not _in_opening and not use_debug_layout and not _map.marks.has("rest_approach"):
		landmarks = Landmarks.place(_level, _map, _depth, _site_seed, CELL_SIZE, _wall_height(), Areas.theme(_area))  # #117; the Damp Caves' own (#302)
		_stock_lost_cache()
		_stock_dripping_hall()
	if not _in_opening:
		_add_body_props()  # #180
		_add_puzzle_props()
		_add_wall_lights()
	if _area == "fortress" and not _in_opening:
		_add_fortress_dressing()  # after the landmarks, so its cages keep out of theirs (#117)
	if not _in_opening and not use_debug_layout and not _map.marks.has("rest_approach"):
		var dresser: Script = environment_theme.dressing_script if environment_theme.dressing_script else Dressing
		dresser.dress(_level, _map, _depth, _site_seed, CELL_SIZE, _wall_height(), landmarks)  # #128
		if kaykit_pilot and not "--no-kaykit" in OS.get_cmdline_user_args():  # #224, adopted 2026-11-03
			if _map.elevations.is_empty(): KayKitPilot.dress(_level, _map, _depth, _site_seed, CELL_SIZE, landmarks)
		if _area == "galleries":  # the galleries' waterworks (#166)
			Galleries.dress_galleries(_level, _map, CELL_SIZE, _site_seed)
		if _area == "reservoir":  # water edges, then the stairs by the gate (#168)
			Galleries.dress_reservoir(_level, _map, CELL_SIZE, _site_seed, Quests.has_flag(_camp_state, "reservoir", "diverted"))
		StaticVariety.dress(_level,_map,_area,_site_seed,CELL_SIZE,landmarks,_wall_height())

	if not _map.elevations.is_empty():
		for branch in ["Dressing","Landmarks","KayKitPilot","StaticVariety"]:
			var root := _level.get_node_or_null(branch)
			if root: CavernTerrain.ground_branch(root,_map,CELL_SIZE)


## A dripping hall often has a clean pool to drink from (owner, 2026-11-23):
## two in three, rain-clear water dripped from the roof, far safer than the
## still black pools elsewhere. Chosen once per layout (`marks["dripping_pool"]`,
## (-1, -1) for none).
const DRIPPING_POOL_EVENT := preload("res://data/events/object_dripping_pool.tres")
const DRIPPING_POOL_CHANCE := 2  # in 3

func _stock_dripping_hall() -> void:
	if _map.marks.has("dripping_pool"):
		return
	for landmark: Dictionary in _map.landmarks:
		if landmark["id"] != "dripping_hall":
			continue
		_map.marks["dripping_pool"] = Vector2i(-1, -1)
		if posmod(hash([_site_seed, _depth, "dripping_pool"]), 3) >= DRIPPING_POOL_CHANCE:
			return
		var spot := Vector2i(-1, -1)
		for cell: Vector2i in landmark["cells"]:
			if _map.content_at(cell) != DungeonMap.Content.NONE or _map.solid.has(cell) or _map.door_at(cell) != DungeonMap.Door.NONE 					or cell == _party.cell or _map.marks.get("wall_lights", {}).has(cell):
				continue
			spot = cell
			if Dressing._wall_sides(_map, cell).is_empty():
				break  # out in the open, under the drips, if there's room
		if spot == Vector2i(-1, -1):
			return
		_map.contents[spot] = DungeonMap.Content.STRANGE_OBJECT
		_map.events[spot] = DRIPPING_POOL_EVENT
		_map.marks["dripping_pool"] = spot
		_create_room_prop(spot, DRIPPING_POOL_EVENT)
		return


## Tapping a card's row tag swaps that hero's row while exploring (owner,
## 2026-11-24: formations should be easy to change on the go). In a fight
## it's the Move action, which takes a turn.
func _swap_row(card) -> void:
	var hero: Companion = card.companion
	if hero == null or _in_opening or _camp.visible or _ending:
		return
	if _in_combat:
		_show_message("In a fight, changing rows takes a turn: use Move.")
		return
	hero.row = "back" if hero.row == "front" else "front"
	hero.emit_changed()
	_party_state.changed.emit()
	_show_message("%s moves to the %s row." % [hero.display_name, hero.row])


## Spare torches and old lanterns on the walls (owner, 2026-11-23): their
## art, from `map.marks["wall_lights"]` (wall_lights.gd has the rules).
func _add_wall_lights() -> void:
	_wall_light_nodes.clear()
	var lights: Dictionary = _map.marks.get("wall_lights", {})
	for cell: Vector2i in lights:
		var light: Dictionary = lights[cell]
		if light["taken"]:
			continue
		var side: Vector2i = light["side"]
		var wall := _world_at(cell) + Vector3(side.x, 0, side.y) * (CELL_SIZE / 2.0 - 0.01)
		var node: Node3D
		if light["kind"] == "torch":
			# Two fresh torches leaning against the foot of the wall: nothing
			# like the burnt stubs in the dressing's brackets (2026-11-24).
			node = WallLights.spare_torch_prop()
			node.position = wall
			node.rotation.y = Dressing._yaw_facing(-side)
			_level.add_child(node)
			var gleam := OmniLight3D.new()
			gleam.light_color = Color("f0b060")
			gleam.light_energy = 0.35
			gleam.omni_range = CELL_SIZE * 0.8
			gleam.position = Vector3(0, 1.0, 0.45)
			node.add_child(gleam)
		else:
			# A whole lantern, glass and all, hanging straight: the
			# dressing's are broken and askew.
			node = Dressing._put(_level, "lantern-hanging", wall + Vector3(0, Dressing.WALL_HEIGHTS["lantern-hanging"], 0), Dressing._yaw_facing(-side))
			Dressing.break_lantern(node, false)
			var glow := OmniLight3D.new()
			glow.name = "WallLanternLight"
			glow.light_color = Color("ffb35c")
			glow.light_energy = 1.6
			glow.omni_range = CELL_SIZE * 3.2
			glow.omni_attenuation = 1.2
			glow.position = Vector3(0, -0.2, 0.45)
			node.add_child(glow)
		node.name = "WallLight"
		_wall_light_nodes[cell] = node
	_refresh_wall_lights()


## Lit or dark, as their oil allows.
func _refresh_wall_lights() -> void:
	for cell: Vector2i in _wall_light_nodes:
		var node: Node3D = _wall_light_nodes[cell]
		var light: Dictionary = WallLights.at(_map, cell)
		if light.get("kind") == "lantern" and is_instance_valid(node):
			var on: bool = WallLights.is_lit(light, _party_state.time_elapsed)
			if "lit" in node and node.lit != on:
				node.lit = on
			node.get_node("WallLanternLight").visible = on


## Walking into the wall a light hangs on uses it (owner, 2026-11-24: on
## purpose, never just by passing).
func _on_party_bumped_wall(target: Vector2i) -> void:
	if _map == null or _in_opening or _camp.visible:
		return
	if Spikes.at(_map, _party.cell, target - _party.cell):
		_spiked(Spikes.BUMP_DAMAGE, "You walk into the spikes driven into the wall.")
		return
	if _in_combat:
		return
	var light: Dictionary = WallLights.at(_map, _party.cell)
	if not light.is_empty() and light["side"] == target - _party.cell:
		_wall_light(_party.cell)


## Spiked walls (2026-12-01): the front of the party is cut and bleeds.
func _spiked(damage: int, text: String) -> void:
	var hurt: Array[String] = []
	var first: Companion = null
	for hero: Companion in _party_state.living_members():
		if hero.row != "front" and _party_state.living_members().any(func(h: Companion): return h.row == "front"):
			continue
		hero.change_health(-mini(damage, maxi(0, hero.health - 1)) if not _in_combat else -damage)
		hero.start_bleeding(Spikes.BLEED_TIME)
		hero.change_strain(4.0)
		hurt.append(hero.display_name)
		first = hero if first == null else first
		if not _in_combat:
			break  # walking into them: whoever leads
	Sounds.play(self, "map_heavy_blow", -6.0, 0.05)
	if first:
		_bleed_pulse(first)
	_show_message("%s %s bleeding." % [text, " and ".join(hurt) + (" is" if hurt.size() == 1 else " are")])
	_tip("spikes", "Spiked walls cut. A bleeding wound costs health as time passes. Bind it with a dressing, pray Mend over it, rest, or hold it shut with gravewax.")


## Using a wall light: a spare torch is taken, an unlit lantern offered to
## light.
func _wall_light(cell: Vector2i) -> void:
	var light: Dictionary = WallLights.at(_map, cell)
	if light["kind"] == "torch":
		if light["taken"]:
			return
		if _party_state.supplies.room_for(TORCH) <= 0:
			_show_message("A spare torch sits in an old bracket, but your pack is full.")
			return
		_party_state.supplies.add(TORCH)
		light["taken"] = true
		if _wall_light_nodes.has(cell):
			_wall_light_nodes[cell].queue_free()
			_wall_light_nodes.erase(cell)
		Sounds.play(self, Sounds.for_item(TORCH), -6.0, 0.0)
		_show_message("A spare torch, left in an old bracket. You take it.")
		return
	if WallLights.is_lit(light, _party_state.time_elapsed):
		return
	_ask("An old miners' lantern hangs on the wall, a little oil still in it. Light it?",
			_light_wall_lantern.bind(cell), Callable(), ["Light it", "Leave it"])


func _light_wall_lantern(cell: Vector2i) -> void:
	WallLights.light(_map, cell, _party_state.time_elapsed)
	for hero in _party_state.living_members():
		hero.change_strain(WallLights.LIGHTING_RELIEF)
	for c in WallLights.lit_area(_map, cell):
		_map.reveal_around(c, true)
	Sounds.play(self, "torch")
	_refresh_wall_lights()
	_update_lantern()
	_minimap.queue_redraw()
	_full_map_view.queue_redraw()
	_show_message("The old lantern catches, and warm light fills the place.")
	_tip("wall_lantern", "A lit lantern lights this place for a while. In its light your map works even without a light of your own, and nerves ease a little.")


## The king's lost cache always holds something to dig out (owner,
## 2026-11-23): a buried cache among its wreckage, chosen once per floor
## layout (`marks["lost_cache"]`, saved with the map).
const LOST_CACHE_EVENT := preload("res://data/events/chest_buried_cache.tres")

func _stock_lost_cache() -> void:
	if _map.marks.has("lost_cache"):
		return
	for landmark: Dictionary in _map.landmarks:
		if landmark["id"] != "lost_cache":
			continue
		var spot := Vector2i(-1, -1)
		for cell: Vector2i in landmark["cells"]:
			if _map.content_at(cell) != DungeonMap.Content.NONE or _map.solid.has(cell) or _map.door_at(cell) != DungeonMap.Door.NONE or cell == _party.cell:
				continue
			spot = cell
			if not Dressing._wall_sides(_map, cell).is_empty():
				break  # against a wall, among the broken crates, if there's room
		if spot == Vector2i(-1, -1):
			return
		_map.contents[spot] = DungeonMap.Content.CHEST
		_map.events[spot] = LOST_CACHE_EVENT
		_map.marks["lost_cache"] = spot
		_create_room_prop(spot, LOST_CACHE_EVENT)
		return


## The depth an area's fights are drawn for: its own if it sets one (the
## Fungal Hollows), else the current depth.
## How tall this area's rooms are: the Grove's roof is higher, so the
## Flower Knight (2.5 m with its bloom and spear, #320) stands clear of it.
func _wall_height() -> float:
	return Areas.info(_area).get("wall_height", WALL_HEIGHT)


func _groups_depth():
	return Areas.info(_area).get("groups", _depth)


## A boss's threshold (#300): its warning, then how the party stands, so
## turning back is an informed choice. Backing away is always safe.
func _threshold(warning: String) -> String:
	var lines: Array[String] = []
	for hero: Companion in _party_state.members:
		if not hero.is_alive():
			continue
		var state := hero.health_shown()
		if hero.is_unconscious():
			state = "down"
		elif not hero.injuries.is_empty():
			state += ", injured"
		if hero.strain_state() >= StrainRules.State.SHAKEN:
			state += ", " + StrainRules.NAMES[hero.strain_state()].to_lower()
		lines.append("%s %s" % [hero.display_name, state])
	var light: String = Supplies.LIGHT_NAMES[_party_state.effective_light_band()].to_lower()
	return "%s\n\nYour party: %s. Light: %s, %d torches spare." % [warning, ", ".join(lines), light, _party_state.supplies.count(TORCH)]


## The ruined city's temple opens once all three districts' finds are in.
func _temple_unsealed() -> bool:
	return Quests.TEMPLE_FINDS.all(func(f): return Quests.has_flag(_camp_state, "temple_way", f))


## Where a way down at `cell` leads: a side area's exit, or the main way on.
func _exit_destination(cell: Vector2i) -> String:
	var exits: Dictionary = _map.marks.get("exits", {})
	if exits.has(cell):
		return exits[cell]
	if _area == "opening" or use_debug_layout:
		return Areas.main_for(_depth + 1)
	return Areas.info(_area)["main"]


## The way down on this floor that leads to `child` (the main one if it's
## not a side exit, or no `child` is given).
func _exit_to(child: String) -> Vector2i:
	var landing: Vector2i = Gates.landing(_map, child)
	if landing != Vector2i(-1, -1):
		return landing  # back over a formation gate (#305)
	for cell in _map.marks.get("exits", {}):
		if _map.marks["exits"][cell] == child:
			return cell
	var side_cells: Array = _map.marks.get("exits", {}).keys()
	for y in _map.height:
		for x in _map.width:
			var c := Vector2i(x, y)
			if _map.content_at(c) == DungeonMap.Content.STAIRS_DOWN and c not in side_cells:
				return c
	return _map.find_content(DungeonMap.Content.STAIRS_DOWN)


## Ways with art of their own (#302): each way down to the area it leads
## to, and the way up back into the parent. Worked out on every build, so
## floors saved before still get them.
func _mark_way_art() -> void:
	if _map == null or use_debug_layout or _in_opening:
		return
	var down := {}
	var art: Dictionary = Areas.EXIT_ART.get(_area, {})
	if not art.is_empty():
		for y in _map.height:
			for x in _map.width:
				var c := Vector2i(x, y)
				if _map.content_at(c) == DungeonMap.Content.STAIRS_DOWN:
					var dest: String = _map.marks.get("exits", {}).get(c, Areas.info(_area)["main"])
					if art.has(dest):
						down[c] = art[dest]
	_map.marks["descent_art"] = down
	var parent: String = Areas.info(_area)["parent"]
	_map.marks["ascent_art"] = Areas.RETURN_ART.get(_area, "") if Areas.EXIT_ART.get(parent, {}).has(_area) else ""


## A boss lair (#300, placeholders until the bosses' art is made): the boss
## and its followers wait at the arena's heart.
func _stock_lair(map, id: String) -> void:
	var lair: Dictionary = Areas.LAIRS[Areas.info(id)["lair"]]
	var boss := Vector2i(-1, -1)
	for cell in map.contents:
		if map.contents[cell] == DungeonMap.Content.ENCOUNTER:
			boss = cell
	if boss == Vector2i(-1, -1):
		return
	var group: Array[EnemyType] = [load(lair["boss"])]
	for path: String in lair["followers"]:
		group.append(load(path))
	map.fight_groups[boss] = group
	map.marks["boss"] = boss
	map.marks["lair"] = Areas.info(id)["lair"]


## `attempt` > 0: another layout for the same floor (a story site didn't fit).
func _make_layout(depth: int, attempt := 0) -> PackedStringArray:
	if depth == OPENING_DEPTH:
		return _opening["layout"]
	if use_debug_layout and depth == 1:
		return PackedStringArray(DEBUG_LAYOUT)
	var info: Dictionary = Areas.info(_area)
	if Areas.is_lair(_area):
		var lair_rng := RandomNumberGenerator.new()
		lair_rng.seed = hash([_site_seed, _area, attempt])
		var lair_layout: PackedStringArray = Areas.lair_layout(lair_rng)["layout"]
		if _area == "temple" and Quests.has_flag(_camp_state, "temple_way", "portal_open"):
			for y in lair_layout.size():  # the Warden is gone; the temple stays quiet (2026-12-02)
				lair_layout[y] = lair_layout[y].replace("E", ",")
		return lair_layout
	# Side areas share their tier with a main-path floor: their own seed.
	var seed_value: int = _site_seed + (depth - 1) * FLOOR_SEED_STEP + attempt * 104729
	if not Areas.on_main_path(_area):
		seed_value += posmod(hash(_area), 1000003)
	if _area == "rest" and not use_debug_layout: return RestApproach.layout()
	if _area == "city":  # streets, not rooms and corridors
		return CityGenerator.generate(seed_value, depth)
	var layout := FloorGenerator.generate(seed_value, info["main"] != "" and depth < floors_in_site, depth, "" if use_debug_layout else _area)  # weighted by the area's challenges (#305)
	if Areas.is_safe(_area):  # the Rest Area: no fights
		for y in layout.size():
			layout[y] = layout[y].replace("E", ",")
			if _area == "past":  # the living city's Square: no traps or loot lying about
				for symbol in ["T", "C", "O", "R"]:
					layout[y] = layout[y].replace(symbol, ",")
	return layout


func _on_party_entered_cell(cell: Vector2i) -> void:
	if _in_combat and _combat._state and _combat._state.field:
		_wade(cell)
		_field_moved(cell)
		_combat.field_stepped()  # the step was the party's action (#171)
		return
	_look_for_traps(cell)
	_wade(cell)
	_map_room(cell)
	_note_formation()
	_notice_gate(cell)
	if _map_beat(cell):
		return  # a fight began on the map (#171)
	_banter()
	# A landmark (#117): named the first time, marked on the map from then on.
	var landmark: Dictionary = Landmarks.at_cell(_map, cell)
	if not landmark.is_empty() and not landmark["seen"]:
		landmark["seen"] = true
		_show_message(landmark["name"] + ".")
		_minimap.queue_redraw()
		_full_map_view.queue_redraw()
	# The queen's hall (#44): a warning, then no turning back.
	if _area == "fortress" and cell in _map.marks.get("hall", []) and not _camp_state.queen_defeated:
		_ask(_threshold("The King's hall: torchlight, drums and the smell of goblin. Once you step inside, there's no turning back. Go in?"),
				_queen_fight.bind(cell), _step_back, ["Go in", "Back away"])
		return
	# Opening: the next fight comes once she's walked far enough (#56).
	if _in_opening and _opening_fights_done < OPENING_FIGHTS.size() and _steps_taken >= _next_fight_at:
		var types: Array[EnemyType] = []
		types.assign(OPENING_FIGHTS[_opening_fights_done])
		_start_combat(cell, types)
		return
	if _wander_step(cell):
		return
	# A fight fills its room: entering any part of it starts the fight.
	var fight_cell: Vector2i = _map.encounter_zones.get(cell, Vector2i(-1, -1))
	if _group_at_home(fight_cell) != null:
		fight_cell = Vector2i(-1, -1)  # it stands on the map instead (#171)
	if fight_cell != Vector2i(-1, -1) and not _map.triggered.has(fight_cell) and _map.lairs.has(fight_cell):
		var lair: QuestPackage = Packages.find(_map.lairs[fight_cell])
		if lair:  # a mini-boss's lair (#145): warned, and free to back away
			_ask(_threshold(lair.warning), _lair_fight.bind(fight_cell, lair), _step_back, ["Go in", "Back away"])
			return
	if fight_cell != Vector2i(-1, -1) and not _map.triggered.has(fight_cell) and _hears_first(fight_cell):
		_warn_ahead(fight_cell)
		return
	if fight_cell != Vector2i(-1, -1) and not _map.triggered.has(fight_cell):
		if _map.alarmed and not _in_opening and (not _map.fight_groups.has(fight_cell) or _map.heard.has(fight_cell)):
			_map.alarmed = false  # the bell warned them (#94)
			_next_opening = "foes"
			_show_message("They were ready for you - the bell gave you away.")
		_map.enter(fight_cell)
		var fixed: Array[EnemyType] = []  # a quest package's own fight (#123)
		fixed.assign(_map.fight_groups.get(fight_cell, []))
		_start_combat(fight_cell, fixed)
		return
	if _group_at_home(cell) != null:
		return  # a room fight's empty spot, its monsters out hunting (#171)
	if _map.events.get(cell) == Refuge.EVENT:
		_map.discovered[cell] = true
		_run_event(cell)
		return
	# A trap only stepped round is still set: walking onto it again springs
	# it (owner, 2026-11-23). Then it's spent.
	if _map.marks.get("set_traps", {}).has(cell) and not _in_opening:
		_map.marks["set_traps"].erase(cell)
		var set_trap: RoomEvent = _map.events.get(cell)
		var sapper: Companion = _party_state.sapper()
		if sapper:  # a Sapper pins it as the party passes (2026-11-26)
			_show_message("%s jams the %s for good as you pass." % [sapper.display_name, set_trap.title.to_lower().trim_prefix("a ") if set_trap else "trap"])
		elif set_trap and set_trap.sprung:
			_spring_trap(cell, set_trap)
			return
	if not _in_opening and not WallLights.at(_map, cell).is_empty():
		_tip("wall_light_bump", "Something hangs on the wall here. Walk into that wall to use it: light an old lantern, or take a spare torch.")
	var content: int = _map.enter(cell)
	match content:
		DungeonMap.Content.NONE:
			return
		DungeonMap.Content.STAIRS_DOWN:
			var dest := _exit_destination(cell)
			if dest == "":
				return
			if not _in_opening and dest == Areas.info(_area)["main"] and Areas.on_main_path(_area) and not Story.way_down_open(_camp_state, _depth):
				_show_message("Not yet. Commander Vael's order comes first: find where your party fell, then report to him.")  # #237
				return
			if dest == "temple" and not _temple_unsealed():
				_show_message(Quests.next_step(_camp_state, "temple_way"))
				return
			if _area == "past" and PastCity.barred_stair(_camp_state, dest) != "":
				_show_message(PastCity.barred_stair(_camp_state, dest))  # story missions are taken on the city map (2026-12-03)
				return
			var go_down := func():
				Sounds.play(self, "stairs_down", -6.0, 0.0)
				_go_to_area(dest, Arrival.FROM_ABOVE)
			if Areas.is_lair(dest):  # a boss lair: warned, and free to turn back (#300)
				_ask(_threshold(Areas.LAIRS[Areas.info(dest)["lair"]]["warning"]), go_down, Callable(), ["Go in", "Back away"])
			elif Areas.children(_area).size() > 1:
				_ask(("This way leads to the %s. %s Go on?" % [Areas.area_name(dest), Challenges.hint(dest)]).replace("  ", " "), go_down)
			else:
				_ask(environment_theme.descent_prompt, go_down)
		DungeonMap.Content.TRAP:
			var trap: RoomEvent = _map.events.get(cell)
			if trap and trap.sprung and not _in_opening and not _party_state.sees_traps() and not _map.spotted.get(cell, false):
				_spring_trap(cell, trap)  # no one saw it (#94)
			else:
				_run_event(cell)
		DungeonMap.Content.CHEST, DungeonMap.Content.STRANGE_OBJECT, DungeonMap.Content.REST_SPOT:
			_run_event(cell)
		DungeonMap.Content.STAIRS_UP:
			if _area == "past":  # the archway on the Square: the city map, with the way home
				_open_past_map()
				return
			var parent: String = Areas.info(_area)["parent"]
			if _depth <= 1 or parent == "":  # floor 1, or the opening's daylight exit
				_ask("%s Leave the mine?" % environment_theme.exit_message,
						_end_expedition.bind(Expedition.Ending.RETURNED))
			else:
				var left := _area
				var story: String = PastCity.mission_in(_camp_state, _area) if Areas.in_past(_area) else ""
				if story != "" and not PastCity.objective_met(_camp_state, story):
					# One attempt (owner, 2026-12-03): climbing back up leaves them to it.
					_ask(PastCity.MISSIONS[story]["leave"], func():
						_past_note = PastCity.abandon(_camp_state, story)
						_refresh_escort()
						Sounds.play(self, "stairs_up", -6.0, 0.0)
						_go_to_area(parent, Arrival.FROM_BELOW, left), Callable(), ["Leave", "Stay"])
					return
				_ask(environment_theme.ascent_prompt if Areas.children(parent).size() == 1 else "Climb back up to the %s?" % Areas.area_name(parent), func():
					Sounds.play(self, "stairs_up", -6.0, 0.0)
					_go_to_area(parent, Arrival.FROM_BELOW, left))
		_:
			# Placeholder for real encounters: for now contents just announce themselves.
			var content_text := DungeonMap.content_name(content)
			print("Entered %s at %s" % [content_text, cell])
			_show_message(content_text)


## Gives each chest, trap, strange object and rest spot on a floor its event,
## picked to suit the depth (#16).
func _assign_events(map) -> void:
	for cell in map.contents:
		var event: RoomEvent = _room_events.pick(map.contents[cell], map.depth, _area)
		# A wall piece (a coal seam, a shrine) needs a wall to stand on: its
		# back isn't modelled (owner, 2026-11-24). Out in the open, pick again.
		var tries := 0
		while event and (event.prop_on_wall or event.needs_wall) and Dressing._wall_sides(map, cell).is_empty() and tries < 40:
			event = _room_events.pick(map.contents[cell], map.depth, _area)
			tries += 1
		if event:
			map.events[cell] = event
			if event.prop and event.prop.resource_path.ends_with(SLICK_LEDGE):  # its own cut tile (#302)
				if not map.marks.has("floor_cut"):
					map.marks["floor_cut"] = {}
				map.marks["floor_cut"][cell] = true


## The Damp Caves' slick ledge (#302 F) brings its own floor tile with a real
## drop cut into it, and shows whether the party slipped or passed safely.
const SLICK_LEDGE := "damp-sites-v1/slick-ledge.tscn"


## What the slick ledge shows once crossed: "slipped" if someone fell (the
## outcome's "slipped" flag), else "passed". Never the generic "empty".
func _ledge_state(cell: Vector2i) -> String:
	return "slipped" if "slipped" in _map.event_flags.get(cell, []) else "passed"


## A room event (#16): clue, choices, "Leave it". Leaving keeps it for later;
## an ambush starts a fight.
func _run_event(cell: Vector2i, at_overlook := false) -> void:
	var event: RoomEvent = _map.events.get(cell)
	if event == null:
		_show_message(DungeonMap.content_name(_map.content_at(cell)))
		return
	if _area == "past_rear_wing":
		event = _past_event_text(event)  # H05 names the donor and counts the renewals (2026-12-03)
	if event == Refuge.EVENT and not at_overlook:
		_open_overlook(cell)
		return
	if event == Refuge.EVENT and not _camp_state.rest_established() and not use_debug_layout:
		event = Refuge.BARE  # a meagre rest until the camp is built (#189)
	if at_overlook:
		_map.enter(cell)
	_party.locked = true
	_begin_encounter(cell)
	_room_events.depth = _depth  # deeper floors hold richer treasure (#42)
	if not _map.event_flags.has(cell):
		_map.event_flags[cell] = []
	# A container's finds are laid out beside the pack to take (owner,
	# 2026-11-22), not tipped straight into it.
	_room_events.hold_loot = event.kind == DungeonMap.Content.CHEST and not _in_opening
	_event_screen.show_event(event, _party_state, _room_events, _map.event_flags[cell])
	if event.choices.any(func(c: EventChoice): return c.missing(_party_state) != ""):
		_tip("needs_item", "A greyed choice needs something you aren't carrying: a pick, a spade, holy water or an antidote. They take pack space, but open safer ways through.")
	var result: Dictionary = await _event_screen.finished
	_room_events.hold_loot = false
	_end_encounter()
	if _room_events.alarm_raised:  # a bell wire rang (#94)
		_room_events.alarm_raised = false
		_map.alarmed = true
	_wanderers_stirred()
	var drained: bool = _room_events.drained  # the main sluice (slice 2)
	_room_events.drained = false
	for item in result.get("no_room", {}):
		_left_over(item, result["no_room"][item])
	# A chest may hold finer gear (owner, 2026-10-21); silver and gold chests
	# much more (chest_tiers.gd, owner 2026-11-22).
	if not result["left"] and event.kind == DungeonMap.Content.CHEST and result["ambush"].is_empty() and not _in_opening:
		_open_tiered(ChestTiers.tier_at(_map, cell), event.resource_path.get_file().get_basename(), result["held"])
	if not result.get("held", {}).is_empty():
		await _offer_finds(event.title, result["held"])
	await _offer_overflow()
	_party.locked = false
	if result["left"]:
		_map.triggered.erase(cell)
		if at_overlook:
			_open_overlook(cell)
		return
	# What the trap's art shows now follows what happened (#247): it went
	# off; it was stepped round and is still set; or it was disarmed.
	var prop_state := "empty"
	if event.kind == DungeonMap.Content.TRAP and not result.get("fired", true):
		var picked: int = result.get("choice", -1)
		var passed_by: bool = picked >= 0 and picked < event.choices.size() and event.choices[picked].bypass
		prop_state = "closed" if passed_by else "open"
		if passed_by:  # still set: it springs if walked onto again
			if not _map.marks.has("set_traps"):
				_map.marks["set_traps"] = {}
			_map.marks["set_traps"][cell] = true
	if event.prop and event.prop.resource_path.ends_with(SLICK_LEDGE):
		prop_state = _ledge_state(cell)
	_empty_prop(cell, prop_state)
	if Quests.has_flag(_camp_state, "lower_gate", "seen") and not Quests.has_flag(_camp_state, "lower_gate", "ending_shown"):
		await _slice_ending(cell)
	if drained:
		await _drain_galleries(cell)
	if Quests.has_flag(_camp_state, "reservoir", "touched") and not Quests.has_flag(_camp_state, "reservoir", "vision_shown"):
		await _stonework_vision()
	if Quests.has_flag(_camp_state, "keeper", "helped") and not Quests.has_flag(_camp_state, "keeper", "heard"):
		await _keeper_talk()
	_past_after_event()
	if Quests.is_active(_camp_state, "left_behind") and Quests.has_flag(_camp_state, "left_behind", "found"):
		_tip("report_left_behind", "You have what Commander Vael wanted. Report to him at camp: he keeps his post by the path to the mine.")  # what next, said plainly (#230)
	if _in_opening and cell in _opening_body_cells():
		_searched_bodies[cell] = true
		_say("search_body", true)
		_refresh_tutorial_hint()
	_expedition.events_resolved += 1
	if at_overlook:
		_open_overlook(cell)
	if not result["ambush"].is_empty():
		var types: Array[EnemyType] = []
		types.assign(result["ambush"])
		_start_combat(cell, types)


func _open_overlook(cell: Vector2i) -> void:
	_party.locked = true
	if not is_instance_valid(_overlook):
		var layer := CanvasLayer.new()
		layer.layer = 3
		add_child(layer)
		_overlook = preload("res://art/camp/overlook-v1/scene.tscn").instantiate()
		layer.add_child(_overlook)
		_overlook.mouse_filter = Control.MOUSE_FILTER_STOP
		_overlook.target_activated.connect(_overlook_target)
		_overlook_stash = preload("res://scripts/stash_screen.gd").new()
		layer.add_child(_overlook_stash)
		_overlook_stash.closed.connect(func():
			_overlook_stash.hide()
			_save_now()
			_open_overlook(_map.marks.get("refuge",_party.cell)))
	_overlook.set_safe_area(_safe_area_insets())
	var insets := _safe_area_insets()
	_overlook_stash.content.offset_left = insets.x
	_overlook_stash.content.offset_top = insets.y
	_overlook_stash.content.offset_right = -insets.z
	_overlook_stash.content.offset_bottom = -insets.w
	_overlook.set_text_scale(Settings.TEXT_SIZES.get(Settings.get_value("text_size"), 1.0))
	_overlook.animate_lights = Settings.get_value("flashes")
	_overlook.fire_burning = not _map.triggered.has(cell)
	_overlook.set_occupants(Refuge.activities(_party_state.living_members(), _overlook.fire_burning))
	_overlook.show()


func _overlook_target(target: String) -> void:
	var cell: Vector2i = _map.marks.get("refuge",_party.cell)
	_overlook.hide()
	match target:
		"fire":
			if not _map.triggered.has(cell):
				_run_event(cell, true)
				return
			_choose("The fire has burned down to ash.", [["Back", _open_overlook.bind(cell)]])
		"stash":
			if _camp_state.rest_established() or use_debug_layout:
				_overlook_stash.open(_camp_state, _party_state)
			else:
				_choose("Nothing is stored here yet. Once the camp is established, your tent chest's things can be reached from here.", [["Back", _open_overlook.bind(cell)]])
		"survey":
			_choose("The scouts' notes place the fortress just below the refuge.",
				[["Back", _open_overlook.bind(cell)]])
		"mine":
			# The scouts' marked path home (#189): ends the expedition.
			_choose("Follow the scouts' marks back up to camp? This ends the expedition.",
				[["Back to camp", func():
					_party.locked = false
					_end_expedition(Expedition.Ending.RETURNED)],
				["Stay", func(): _party.locked = false]])
		"onward":
			_party.locked = false
			_show_message("The way to the hold is down the nearby stair.")


## A fight (#14): enemies appear ahead in the first-person view and the
## action panel replaces the movement pad until it's over.
## `types` sets the enemies (e.g. an ambush); empty picks a group for the floor.
func _start_combat(cell: Vector2i, types: Array[EnemyType] = []) -> void:
	_active_fight = types.duplicate()
	_begin_encounter(cell)
	var opening_spider := _in_opening and _opening_fights_done == OPENING_FIGHTS.size() - 1
	if types.is_empty():
		types.assign(encounter_pool(_groups_depth(), _party_state.living_members().size()).pick_random())
	var state = CombatState.new(_party_state, types)
	state.escort = _camp_state.builders + PastCity.state(_camp_state)["escort"]  # the builders huddle behind (#189); H03's wounded defenders (2026-12-03)
	state.steadfast = _fight_kind != ""  # set fights don't scare (a Bottled Echo)
	_party_state.anchored = false  # a climbing spike goes in fresh each fight
	if not _in_opening:
		state.beaten = _camp_state.bestiary.keys().filter(func(k): return int(_camp_state.bestiary[k].get("killed", 0)) > 0)  # elites only of kinds already beaten (#226)
		state.prepare(_depth, _fight_kind)  # deeper is tougher (#140)
		if _fight_kind == "elite":
			Elites.empower(state, _elite_id)  # the named pack (elites.gd)
	if _next_opening != "":
		state.set_opening(_next_opening)  # struck first, or caught out (#73)
		_next_opening = ""
	if opening_spider:
		for foe in state.foes:
			foe.has_webbed = true  # the opening's spider bites first (#59)
			foe.glancing = true  # and only fire drives it off (#69)
			state.plan(foe)
	# On the map (#171 phase 2): the fight stays where it began.
	var on_map: bool = _engaged != null and _map_fights_active()
	# Seen from above (#248), other fights take the board too: an ambush from
	# an event, a quest site's guards, and the Goblin King's hall (#257: he
	# and his guards are 3D models). Lairs and the gate keep their own stage
	# for now (the Broodmother plans differently on the board).
	var isolate_stage := _fight_kind == "queen" or (_fight_kind == "lair" and types.has(CAPTAIN)
		and CAPTAIN.view_scene() == CAPTAIN.model)
	var ambush_on_board: bool = not on_map and _map_fights_active() and _overhead_on() and _fight_kind in ["", "queen"]
	# Through the party's eyes too (owner, 2026-11-26: the survey site's
	# guards were still fought on the old dark stage): a quest site's guards,
	# and an event's ambush are fought in the cave, 3D models and all,
	# like the room fights. The King's hall, lairs and the gate keep theirs.
	var ambush_in_cave: bool = not on_map and _map_fights_active() and not _overhead_on() and _fight_kind == "" and not isolate_stage
	if ambush_in_cave:
		ambush_on_board = true
	if ambush_on_board:
		on_map = true
	if on_map:
		if ambush_on_board:
			_party.face_open(cell if cell != _party.cell else Vector2i(-1, -1))  # never fight a wall (#111)
		else:
			_face_toward(cell)  # face the one that reached you
		_begin_field_fight(state, cell)
		if ambush_in_cave and not state.foes.is_empty():
			var to: Vector2i = state.foes[0].cell - _party.cell  # turn to face what came at you
			if to != Vector2i.ZERO:
				_face_toward(_party.cell + (Vector2i(signi(to.x), 0) if absi(to.x) >= absi(to.y) else Vector2i(0, signi(to.y))))
		if _overhead_on():
			_tactical.enter(self, state)  # the camera lifts above the room
		else:
			_tactical.exit()
	else:
		_party.face_open(cell if cell != _party.cell else Vector2i(-1, -1))  # never fight a wall (#111)
		_tactical.exit()  # the dark stage is seen through the party's eyes
		_place_foes(state.foes, isolate_stage)
	_in_combat = true
	# Fog surges up from the floor and the cave fades to near-black: the
	# fight takes place on a dark stage, so enemies never meet the walls.
	if not on_map:
		_stage.enter(Settings.get_value("flashes"), isolate_stage)
	_update_hints("fight")
	_fight_tips(state)
	_say("fight_start", true, false, _any_voice())
	_party.locked = not on_map  # on the map, the pad still steps and turns
	_touch_pad.visible = on_map
	if on_map:
		_wait_button.visible = false  # no waiting in a fight: Brace instead (2026-11-25)
	_pack_button.disabled = true
	if _music:
		_music.play("combat")
	if on_map:
		_combat.run_field(state, _cards)
	else:
		_combat.run(state, _cards)
	var result: int = await _combat.finished
	for hero: Companion in _party_state.members:
		hero.fight_ended()  # fight-long boons and banes count down (#133)
	_fight_memories(state, result)
	_award_mastery(state, result)
	_builders_after_fight()
	if not _in_opening:
		Bestiary.record(_camp_state, state, _depth)  # the monster journal (#176)
	for foe in state.foes:
		if foe.health <= 0:
			_expedition.add_defeated(foe.type.display_name)
			_camp_state.count_kill(foe.type.display_name)  # today's contract (#42)
	# A win: the spoils show on the party's own cards (#231): XP bars fill,
	# "+N XP" rises off each portrait, a level-up mark pops in, and the gold
	# and contract go in the message line. Nothing stops play, so fights
	# can follow one another on the field. Otherwise purses are picked up.
	var spoils := _gather_spoils(state) if result == CombatState.Result.VICTORY else {}
	if result != CombatState.Result.VICTORY:
		for foe in state.foes:
			if foe.health <= 0:
				_loot_purse(foe)
	if not spoils.is_empty():
		_show_spoils(spoils)
	if result == CombatState.Result.VICTORY:
		_trinket_drops(state)
		if _fight_kind == "lair":
			_lair_won()
		elif _fight_kind == "elite":
			_elite_won()
		elif _map.marks.has("boss") and not _map.marks.get("boss_beaten", false):
			_area_boss_won()
		await _offer_overflow()
	if state.field:
		_end_field_fight()
	else:
		await _stage.exit()  # the fog sinks back; the cave returns
	for foe in state.foes:
		if is_instance_valid(foe.node):
			foe.node.queue_free()
	_in_combat = false
	# The fight's music eases back down into the place's (owner, 2026-11-21:
	# it used to keep playing, as this ran while still "in combat").
	_play_place_music(Music.AFTER_FIGHT)
	_apply_view()
	_end_encounter()
	_combat.only_action = ""
	_combat.no_retreat = false
	_layout_hint()
	_touch_pad.visible = true
	_pack_button.disabled = false
	match result:
		CombatState.Result.VICTORY:
			_party.locked = false
			_map_fight_over(true)
			# Won while standing on something not yet seen to (the fallen
			# party's bodies, owner playtest 2026-11-09): the fight took the
			# step that would have opened it, so open it now.
			if _map.events.has(_party.cell) and not _map.triggered.has(_party.cell):
				_on_party_entered_cell.call_deferred(_party.cell)
			if spoils.is_empty():
				_show_message("The way is clear.")
			match _fight_kind:
				"gate": _break_gates()
				"queen": _queen_defeated()
			if not _newly_ready.is_empty() and _newly_ready[0].is_alive():
				_say("level_ready", true, false, _newly_ready[0])  # #118
			else:
				_say("fight_won", true, false, _any_voice())
			_newly_ready.clear()
			_offer_level_ups.call_deferred()  # #172
			_update_hints("fight_over")
			if _in_opening:
				_on_opening_fight_won()
			_check_opening_exit()
		CombatState.Result.RETREAT:
			_party.locked = false
			_after_retreat(state, cell)
			_expedition.retreats += 1
			if state.escaped:  # by moving, on the map (#171)
				_show_message("You got away.")
				if _escape_stairs:
					_escape_stairs = false
					_on_party_entered_cell.call_deferred(_party.cell)  # the stairs' prompt
			else:
				_flee_from(cell)
			if _in_opening:
				_next_fight_at = _steps_taken + OPENING_REFIGHT_AFTER  # it follows her
			_check_opening_exit()
		CombatState.Result.DEFEAT:
			_end_expedition(Expedition.Ending.WIPED)
	_fight_kind = ""


## A retreat (#188): the dead stay dead. The room keeps only who survived
## (wounds healed); if none of the starting group did, it's clear. Set
## fights, lairs, elites and the opening keep their own rules.
func _after_retreat(state, cell: Vector2i) -> void:
	var left: Array[EnemyType] = state.survivors()
	if _arena_fight:
		left = state.standing()  # they went back to their posts, not away
		_arena_fight = false
	var remember: bool = _fight_kind == "" and not _in_opening and not (_engaged != null and _engaged.named != "")
	if remember and left.is_empty():
		_map_fight_over(true)  # all who started it are dead: the room is clear
		return
	if remember:
		_map.fight_groups[cell] = left
		if _engaged != null:
			_engaged.types = left
	_map.triggered.erase(cell)  # they're still there
	_map_fight_over(false)


# --- Experience (#47) ---------------------------------------------------

## A fight won: every hero still with the party learns from it. Ordinary
## fights draw on the floor's limited fight XP; the gate and the queen are
## one-off awards instead.
## Gold and experience from a won fight, applied now and returned for the
## spoils screen: {"gold", "heroes": [{"hero", "from", "to"}], "note",
## "contract"}. Empty when there's nothing to show (the opening).
func _gather_spoils(state) -> Dictionary:
	if _in_opening or _depth < 1:
		return {}
	var gold := 0
	for foe in state.foes:
		if foe.health <= 0:
			gold += _take_purse(foe)
	var amount := _fight_xp(state)
	var heroes := []
	var before := {}
	for hero: Companion in _party_state.members:
		if hero.is_with_party():
			before[hero] = hero.xp
	if amount > 0:
		_grant_xp(amount, true)
		for hero in before:
			heroes.append({"hero": hero, "from": before[hero], "to": hero.xp})
	var note := "Nothing more to learn on this floor." if amount <= 0 and _fight_kind in ["", "wander"] else ""
	var contract := ""
	var c: Dictionary = _camp_state.contract
	if c.has("enemy") and not c.get("paid", true):
		contract = "Contract: %d of %d %s" % [c["done"], c["count"], c["plural"]]
	if gold > 0:
		Sounds.play(self, "coins")
	if gold == 0 and heroes.is_empty() and note == "":
		return {}
	return {"gold": gold, "heroes": heroes, "note": note, "contract": contract}


## A won fight's spoils on the party cards and the message line (#231).
func _show_spoils(spoils: Dictionary) -> void:
	for entry in spoils.get("heroes", []):
		for card in _cards:
			if card.companion == entry["hero"]:
				card.show_xp_gain(entry["from"], entry["to"])
	var lead: PanelContainer = _cards[0]
	for card in _cards:
		if card.companion and card.companion.is_with_party():
			lead = card
			break
	lead.show_gold(spoils.get("gold", 0))
	var words := []
	for key in ["note", "contract"]:
		if spoils.get(key, "") != "":
			words.append(spoils[key])
	if not words.is_empty():
		_show_message(".  ".join(words))


## Tougher foes sometimes leave a trinket (#135): fine or rare jewellery,
## or on floors 2+ a cursed one. Into the pack if there's room.
func _trinket_drops(state) -> void:
	if _in_opening or _depth < 1:
		return
	for foe in state.foes:
		if foe.health > 0:
			continue
		var find = Trinkets.drop(_rng, _depth, foe.type.max_health, foe.elite != "")
		var gear: Equipment = GearGen.drop(_rng, _depth, "foe", foe.type.max_health, foe.elite != "", -1.0, _area)
		if foe.type.drop and _rng.randf() < foe.type.drop_chance:  # a hollow miner's pick (#140)
			if _party_state.supplies.add_what_fits(foe.type.drop) > 0:
				# Salvage (owner, 2026-10-31): a beast's pelt or silk sells at camp.
				var what: String = foe.type.drop.a_name if foe.type.drop.a_name != "" else foe.type.drop.display_name.to_lower()
				_show_message("You take %s from the %s. It's in the pack." % [what, foe.type.display_name.to_lower()])
			else:
				_left_over(foe.type.drop, 1)
		if gear:
			_found_gear(gear, foe.type.loot_text(_a(gear.display_name.to_lower())))  # from where it would be (#148)
		if find == null:
			continue
		var name: String = find.display_name.to_lower()
		if find is Equipment:
			if not _party_state.supplies.has_room_for_gear():
				_left_over(find, 1)  # offered beside the pack
				continue
			_party_state.supplies.gear.append(find)
			_party_state.supplies.changed.emit()
		elif _party_state.supplies.add_what_fits(find) == 0:
			_left_over(find, 1)
			continue
		_show_message(foe.type.loot_text(_a(name)) + " It's in the pack.")


## "a goblin", "an ash-shaft spear".
static func _a(noun: String) -> String:
	return ("an " if noun.substr(0, 1) in ["a", "e", "i", "o", "u"] else "a ") + noun


## Finer weapons and armour found (owner, 2026-10-21): into the pack if
## there's room, else offered beside it to swap for.
func _found_gear(gear: Equipment, line: String) -> void:
	if not _party_state.supplies.has_room_for_gear():
		_show_message(line)
		_left_over(gear, 1)
		return
	_party_state.supplies.gear.append(gear)
	_party_state.supplies.changed.emit()
	_show_message(line + " It's in the pack.")


## The fight's experience for the party, drawn from the floor's allowance.
func _fight_xp(state) -> int:
	var amount := 0
	match _fight_kind:
		"gate":
			amount = Progression.GATE_XP
		"queen":
			amount = Progression.QUEEN_XP + Progression.CLEARED_XP
		_:
			var threat := 0
			for foe in state.foes:
				if not foe.is_alive():
					threat += foe.type.threat
			amount = threat * Progression.XP_PER_THREAT  # no floor limits: levels last a trip (#172)
	return amount


## Everyone with the party gets the full award (a smaller party's isn't
## split). Level-ups are chosen there and then (#172).
func _grant_xp(amount: int, _quiet := false) -> void:
	for hero: Companion in _party_state.members:
		if not hero.is_with_party():
			continue
		var was_ready := Progression.ready_to_advance(hero)
		hero.xp += amount
		if not was_ready and Progression.ready_to_advance(hero):
			_newly_ready.append(hero)  # they say so after the fight (#118)
		hero.emit_changed()


## A revealing brew (#175): every room and corridor of this floor shows on
## the map (not what's in them).
func _reveal_floor() -> void:
	if _map == null:
		return
	for y in _map.height:
		for x in _map.width:
			var cell := Vector2i(x, y)
			if _map.is_passable(cell):
				_map.reveal_around(cell)
	_minimap.queue_redraw()
	_full_map_view.queue_redraw()


## Level-ups underground (#172): automatic since #233, a small gain each.
func _offer_level_ups() -> void:
	if _in_opening or _prompt.visible or _ending:
		return
	for hero: Companion in _party_state.members:
		if not hero.is_with_party() or not Progression.ready_to_advance(hero):
			continue
		var options := Progression.choices(hero)
		if options.is_empty():
			Progression.advance(hero, "")
			Sounds.play(self, "level_up", -5.0, 0.0)
			_show_message("%s reaches level %d: +2 health, +2%% to hit." % [hero.display_name, hero.level])
			continue
		var answers: Array = []
		for option in options:
			var id: String = option[0]
			answers.append(["%s: %s" % [option[1], option[2]], func():
				Sounds.play(self, "level_up", -5.0, 0.0)
				_camp_state.advance(hero, id)
				_offer_level_ups.call_deferred()])
		_choose("%s reaches level %d. Choose one:" % [hero.display_name, hero.level + 1], answers)
		return


# --- Gear mastery (#192/#193, owner 2026-10-31) -----------------------------

## Apply mastery from weapon hits and blows taken. Returning and merely
## participating grant nothing (#219). Level-ups are said.
func _award_mastery(state, _result: int) -> void:
	if _in_opening:
		return
	var owned := GearModel.owned_by(_party_state)
	for item in state.mastery_gain:
		var level := GearModel.award(item, state.mastery_gain[item], owned)
		if level > 0:
			var who := ""
			for hero: Companion in _party_state.members:
				if item in [hero.weapon, hero.body, hero.back]:
					who = hero.display_name + "'s "
			_show_message("%s%s reaches mastery %d." % [who, item.display_name.to_lower() if who != "" else item.display_name, level])
			_tip("mastery", "Gear learns as you use it: weapons by fighting, armour by taking blows. Each mastery level adds what its growth promises - see the item's card. At mastery 3 and 6 the smith can temper it.")


# --- Memories (#118, owner 2026-10-26) ------------------------------------

## A hero this close to the floor after a won fight remembers it.
const CLOSE_CALL_HEALTH := 2
var _trip_memories := {}  # Companion -> the memory this trip gave them
var _newly_ready: Array[Companion] = []  # ready to advance since the fight began

## What a fight leaves them remembering: being pulled from a grip, a near
## thing, a mini-boss or the queen falling.
func _fight_memories(state, result: int) -> void:
	if _in_opening:
		return
	var day: int = _camp_state.day
	for rescue in state.rescues:
		var by: Companion = rescue[0]
		var freed: Companion = rescue[1]
		if freed.is_alive():
			_trip_memories[freed] = freed.remember("rescued", "Pulled from the %s's grip by %s" % [rescue[2].to_lower(), by.display_name], day, by.display_name)
	if result != CombatState.Result.VICTORY:
		return
	for hero: Companion in _party_state.living_members():
		if hero.health <= CLOSE_CALL_HEALTH:
			_trip_memories[hero] = hero.remember("close_call", "Came through a fight on %d health, floor %d" % [hero.health, _depth], day)
	if _fight_kind in ["lair", "queen", "elite"]:
		var boss = null
		for foe in state.foes:
			if boss == null or foe.type.threat > boss.type.threat:
				boss = foe
		if boss:
			for hero: Companion in _party_state.living_members():
				_trip_memories[hero] = hero.remember("slew", "Was there when the %s fell" % boss.name, day, boss.name)


## Those who came back remember who didn't.
func _remember_the_fallen() -> void:
	if _in_opening:
		return
	var rows: Array = _expedition.hero_rows(_party_state)
	for lost in rows.filter(func(r): return not r["back"]):
		for row in rows.filter(func(r): return r["back"]):
			row["hero"].remember("lost", "Was there when %s fell" % lost["hero"].display_name, _camp_state.day, lost["hero"].display_name)


# --- Fights on the map, phase 1 (#171; DESIGN.md "The expedition loop") ----

const ROAM_STEP_TIME := 0.22

func _map_fights_active() -> bool:
	return fights_on_map and Settings.get_value("map_fights") and not _in_opening and not use_debug_layout and _map != null


## The room fights on this floor, standing in their rooms.
func _spawn_room_groups() -> void:
	_clear_groups()
	if not _map_fights_active():
		return
	var size := maxi(1, _party_state.living_members().size())
	for group in Roamers.room_groups(_map, func(_c): return encounter_pool(_groups_depth(), size).pick_random()):
		_place_group(group)
	_spawn_elite()


# --- Named elite packs (owner, 2026-11-22; elites.gd) ----------------------

## A new floor may have a named pack today (kinds the party has beaten only).
func _choose_elite(map, depth: int) -> void:
	if use_debug_layout or _in_opening:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _site_seed + depth * 7919 + 59
	var beaten: Array = _camp_state.bestiary.keys().filter(func(k): return int(_camp_state.bestiary[k].get("killed", 0)) > 0)
	var id: String = Elites.pick(depth, rng, beaten)
	if id == "":
		return
	var stairs: Vector2i = map.find_content(DungeonMap.Content.STAIRS_UP)
	var at: Vector2i = Elites.start_cell(map, stairs if stairs != Vector2i(-1, -1) else map.start_cell)
	if at != Vector2i(-1, -1):
		map.marks["elite"] = {"id": id, "cell": at, "beaten": false}


## The floor's named pack takes to the halls, if it's still out there.
func _spawn_elite() -> void:
	var elite: Dictionary = _map.marks.get("elite", {})
	if elite.is_empty() or elite["beaten"]:
		return
	var group := Roamers.Group.new()
	group.named = elite["id"]
	group.cell = elite["cell"]
	group.types.assign(Elites.types(group.named))
	_place_group(group)


## A named pack walks between rooms until it sees the party.
func _patrol(group, taken: Dictionary) -> void:
	group.rested = not group.rested
	if group.rested:
		return  # an unhurried walk: a step every other beat
	if group.patrol == Roamers.NOWHERE or group.patrol == group.cell:
		group.patrol = Elites.patrol_target(_map, _rng, group.cell)
	var from: Vector2i = group.cell
	if Roamers.step_toward(_map, group, group.patrol, taken):
		taken.erase(from)
		taken[group.cell] = true
		_move_group_node(group)
	else:
		group.patrol = Roamers.NOWHERE  # blocked: somewhere else next time


## Opens a chest's tier on top of its own contents (chest_tiers.gd).
## `container` is the event's file name: the old containers add from their
## own family instead (ChestTiers.CONTAINERS).
## `into`: a pile to add the finds to (to take beside the pack) instead of
## putting them in the pack; gold always goes straight in.
func _open_tiered(tier: String, container := "", into = null) -> void:
	var loot: Dictionary = ChestTiers.loot(_rng, tier, _depth, container, _area)
	# A boss lair's trophy (owner, 2026-11-29): its named piece, once, in its hoard.
	var lair: String = _map.marks.get("lair", "") if _map else ""
	var trophy: String = Areas.LAIRS.get(lair, {}).get("trophy", "")
	if tier == "gold" and trophy != "" and _map.marks.get("boss_beaten", false) and not ("trophy:" + lair) in _camp_state.elites_looted:
		_camp_state.elites_looted.append("trophy:" + lair)
		loot["gear"].append(GearModel.generate(_rng, trophy))
	if loot["gold"] > 0:
		_party_state.supplies.gold += loot["gold"]
		_party_state.supplies.changed.emit()
	var finds: Array = loot["gear"] + ([loot["trinket"]] if loot["trinket"] else [])
	if into is Dictionary:
		for item in loot["items"]:
			into[item] = into.get(item, 0) + loot["items"][item]
		for find in finds:
			into[find] = into.get(find, 0) + 1
		if loot["gold"] > 0:
			Sounds.play(self, "coins", -4.0)
			_show_message("%d gold, into the purse." % loot["gold"])
		return
	var names: Array = finds.map(func(g): return _a(g.display_name.to_lower()))
	for item: SupplyItem in loot["items"]:
		var count: int = loot["items"][item]
		var fitted: int = _party_state.supplies.add_what_fits(item, count)
		if fitted < count:
			_left_over(item, count - fitted)
		names.append(_a(item.display_name.to_lower()) if count == 1 else "%d %s" % [count, item.display_name.to_lower()])
	for find in finds:
		if find is Equipment:
			if _party_state.supplies.has_room_for_gear():
				_party_state.supplies.gear.append(find)
			else:
				_left_over(find, 1)
		elif _party_state.supplies.add_what_fits(find) == 0:  # a valuable (a trinket sold as treasure)
			_left_over(find, 1)
	_party_state.supplies.changed.emit()
	if tier == "common":
		if not names.is_empty():
			_show_message("Underneath: %s%s. It's in the pack." % [" and ".join(PackedStringArray(names)), (", and %d gold" % loot["gold"]) if loot["gold"] > 0 else ""])
		elif loot["gold"] > 0:
			_show_message("Loose in the bottom: %d gold." % loot["gold"])
		return
	Sounds.play(self, "coins", -4.0)
	_show_message("Inside the %s: %s%s." % [ChestTiers.NAMES[tier], ", ".join(PackedStringArray(names)), (", and %d gold" % loot["gold"]) if loot["gold"] > 0 else ""])


## Leaves a `tier` chest (a hoard) in the free cell nearest `near`: a
## fight's prize, opened like any chest. Returns false if there's no room.
func _drop_chest(near: Vector2i, tier: String) -> bool:
	var spot := Vector2i(-1, -1)
	var distances: Dictionary = _map.walking_distances(near)
	for cell: Vector2i in distances:
		if cell == _party.cell or _map.content_at(cell) != DungeonMap.Content.NONE or _map.solid.has(cell) or _map.door_at(cell) != DungeonMap.Door.NONE:
			continue
		if spot == Vector2i(-1, -1) or distances[cell] < distances[spot]:
			spot = cell
	if spot == Vector2i(-1, -1):
		return false
	_map.contents[spot] = DungeonMap.Content.CHEST
	_map.events[spot] = load(ChestTiers.HOARD_EVENT % tier)
	_map.triggered.erase(spot)
	ChestTiers.set_tier(_map, spot, tier)
	_create_room_prop(spot, _map.events[spot])
	_minimap.queue_redraw()
	_save_now()
	return true


## Its hoard: a rare find and gold, on top of what the pack itself dropped.
## A boss lair's boss is dead (#300): a gilded hoard where it fell, won
## once per lair like a named pack's.
func _area_boss_won() -> void:
	_map.marks["boss_beaten"] = true
	var lair: String = _map.marks.get("lair", "")
	var looted := "lair:" + lair
	if looted in _camp_state.elites_looted:
		return
	_camp_state.elites_looted.append(looted)
	if _drop_chest(_party.cell, "gold"):
		_show_message("The %s's hoard lies where it fell: a gilded chest." % load(Areas.LAIRS[lair]["boss"]).display_name.trim_prefix("The ").to_lower())


func _elite_won() -> void:
	var pack: Dictionary = Elites.PACKS[_elite_id]
	if _map.marks.has("elite"):
		_map.marks["elite"]["beaten"] = true
	# A named pack can come back on a later day, but its hoard is won once
	# (owner, 2026-11-25: returning, not farmable). Later kills give only
	# the fight's own experience and purses.
	if _elite_id in _camp_state.elites_looted:
		return  # the bestiary's tick shows it's been looted (owner, 2026-11-25)
	_camp_state.elites_looted.append(_elite_id)
	if _drop_chest(_party.cell, "gold"):
		_show_message("%s is dead. Where it fell lies its hoard: a gilded chest." % pack["leader"])


func _clear_groups() -> void:
	for group in _groups:
		if is_instance_valid(group.node):
			group.node.queue_free()
	_groups.clear()
	_engaged = null
	if _roamer_root == null:
		_roamer_root = Node3D.new()
		_roamer_root.name = "Roamers"
		add_child(_roamer_root)


func _place_group(group) -> void:
	_groups.append(group)
	_show_group(group)


## Its leader's sprite stands in its cell.
func _show_group(group) -> void:
	if is_instance_valid(group.node):
		group.node.queue_free()
	var node: Node3D = group.types[0].view_scene().instantiate()
	_dress_foe(node, group.types[0])
	node.position = _world_at(group.cell)
	_roamer_root.add_child(node)
	FoeView.face(node, _party.global_position)
	group.node = node
	if group.named != "":
		_mark_elite(node)
		node.add_child(Elites.glow(group.named))  # seen coming by its glow


func _group_at_home(cell: Vector2i):
	for group in _groups:
		if group.home == cell:
			return group
	return null


## A wanderer appears out of sight, already on the party's trail.
func _spawn_wanderer() -> void:
	var taken := {}
	for group in _groups:
		taken[group.cell] = true
	var spot: Vector2i = Roamers.spawn_cell(_map, _party.cell, _rng, taken)
	if spot == Roamers.NOWHERE:
		return
	var group := Roamers.Group.new()
	group.cell = spot
	group.noticed = true
	group.types.assign(encounter_pool(_groups_depth(), maxi(1, _party_state.living_members().size())).pick_random())
	_place_group(group)


## A beat on the map: they notice, they close in, and a fight begins if
## one reaches the party. True when a fight began.
func _map_beat(party_cell: Vector2i) -> bool:
	if not _map_fights_active() or _in_combat or _groups.is_empty():
		return false
	# Walked right up to one that hadn't seen you: you strike first.
	for group in _groups:
		if not group.noticed and Roamers.adjacent(group.cell, party_cell, _map):
			_next_opening = "party"
			_show_message("They haven't seen you - you strike first!")
			_engage(group)
			return true
	var band: int = _party_state.effective_light_band()
	var newly := false
	var named_seen := ""
	for group in _groups:
		if not group.noticed and Roamers.notices(_map, group, party_cell, band):
			group.noticed = true
			newly = true
			if group.named != "":
				named_seen = group.named
	if named_seen != "":
		if named_seen not in _camp_state.elites_seen:
			_camp_state.elites_seen.append(named_seen)  # in the journal from now on
		Sounds.play(self, "map_noticed", -3.0, 0.0)
		_show_message(Elites.PACKS[named_seen]["seen"])
		_tip("named_elites", "A named pack: far tougher than the floor's other monsters, but it guards a hoard. Its glow shows where it walks; wait for it to pass, or pick your ground.")
	elif newly:
		Sounds.play(self, "map_noticed", -6.0, 0.0)
		_show_message("Something ahead has seen you.")
		_tip("map_fights", "Monsters stand on the map now. Once they've seen you, they close in a step each time you move or wait. Turning is free. Fight where they can only come at you one way, or walk up on one that hasn't seen you to strike first.")
	var taken := {}
	for group in _groups:
		taken[group.cell] = true
	for group in _groups:
		if not group.noticed and group.named != "":
			_patrol(group, taken)
		elif group.noticed:
			var from: Vector2i = group.cell
			if Roamers.step_toward(_map, group, party_cell, taken):
				taken.erase(from)
				taken[group.cell] = true
				_move_group_node(group)
	for group in _groups:
		if group.noticed and Roamers.adjacent(group.cell, party_cell, _map):
			_engage(group)
			return true
	return false


## Where the floor's monsters stand, while a Mage's Watchful eye lasts (#170).
func _sensed_cells() -> Array:
	if _party_state == null or (_party_state.watch_left <= 0 and not _party_state.pathfinders()):  # Pathfinders see packs (#305)
		return []
	return _groups.map(func(g): return g.cell)


func _animate_actor(node: Node3D,from: Vector2i,to: Vector2i) -> Tween:
	var previous: Tween = node.get_meta("terrain_tween") if node.has_meta("terrain_tween") else null
	if previous and previous.is_valid(): previous.kill()
	node.position = _world_at(from)
	node.set_meta("terrain_cell",to)
	var map = _map
	var tween := node.create_tween()
	node.set_meta("terrain_tween",tween)
	tween.tween_method(func(p: float): node.position = map.step_position(from,to,p,CELL_SIZE),0.0,1.0,ROAM_STEP_TIME)
	return tween

func _move_group_node(group) -> void:
	if _party_state.watch_left > 0 or _party_state.pathfinders():
		_minimap.queue_redraw()
	if not is_instance_valid(group.node):
		return
	var from: Vector2i = group.node.get_meta("terrain_cell",Vector2i(roundi(group.node.position.x/CELL_SIZE),roundi(group.node.position.z/CELL_SIZE)))
	_animate_actor(group.node,from,group.cell)



func _engage(group) -> void:
	_engaged = group
	if group.home != Roamers.NOWHERE:
		_map.enter(group.home)
	_fight_kind = "wander" if group.is_wanderer() else ""
	if group.named != "":
		_fight_kind = "elite"
		_elite_id = group.named
	if is_instance_valid(group.node):
		group.node.visible = false
	var types: Array[EnemyType] = []
	types.assign(group.types)
	_start_combat(group.cell, types)


## After a fight on the map: the beaten group is gone; one you ran from goes
## home (a wanderer loses the trail).
func _map_fight_over(won: bool) -> void:
	var group = _engaged
	_engaged = null
	if group == null:
		return
	if group.named != "" and not won:
		group.noticed = false  # it lost you; it walks on
		group.patrol = Roamers.NOWHERE
		_show_group(group)
		return
	if won or group.is_wanderer():
		_groups.erase(group)
		if is_instance_valid(group.node):
			group.node.queue_free()
		return
	_map.triggered.erase(group.home)
	group.cell = group.home
	group.noticed = false
	_show_group(group)


# --- Fights on the map, phase 2: the fight stays in the corridor ---------

var _danger_marks: Array[Node3D] = []
var _danger_edge: Control  # a red edge while the party stands on a marked tile
const DANGER_EDGE_SHADER := """
shader_type canvas_item;
// Red at the screen's edge, fading to nothing about a sixth of the way in.
void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	vec2 size = 1.0 / px;
	vec2 at = SCREEN_UV * size;
	float edge = min(min(at.x, size.x - at.x), min(at.y, size.y - at.y));
	float band = min(size.x, size.y) * 0.17;
	float glow = 1.0 - smoothstep(0.0, band, edge);
	COLOR = vec4(0.85, 0.08, 0.05, 0.55 * glow * glow);
}
"""
## The boss's arena (owner playtest, 2026-12-02): in a lair, the boss and his
## guards fight only inside the arena room. Leave it and they hold; stay out
## this many beats and they turn back to their post - you got away.
const ARENA_LEAVE := 2
var _arena_fight := false
var _field_step_check := Callable()

## The foes take cells: the leader where it reached the party, the rest in
## the nearest free cells behind or around it. The party keeps the pad.
func _begin_field_fight(state, leader_cell: Vector2i) -> void:
	state.field = true
	state.party_cell = _party.cell
	state.facing = _party.DIRECTIONS[_party.facing]
	state.open_cell = func(c: Vector2i) -> bool: return _map.is_passable(c)
	state.linked_cell = func(a: Vector2i,b: Vector2i) -> bool: return _map.linked(a,b)
	state.spiked = func(c: Vector2i, dir: Vector2i) -> bool: return Spikes.at(_map, c, dir)
	_arena_fight = _is_arena_fight(state)
	var taken := {_party.cell: true}
	var spots: Array[Vector2i] = _free_cells_near(leader_cell, state.foes.size(), taken)
	if _fight_kind == "queen":
		spots = _throne_spots(state, spots)  # the King at his throne, guards in front (#257)
	for i in state.foes.size():
		var foe = state.foes[i]
		foe.cell = spots[mini(i, spots.size() - 1)] if not spots.is_empty() else leader_cell
		taken[foe.cell] = true
		_place_field_foe(foe)
		if _fight_kind == "elite" and i == 0 and is_instance_valid(foe.node):
			foe.node.add_child(Elites.glow(_elite_id))  # its glow comes into the fight
		if _fight_kind == "queen" and foe.type.tactic == EnemyType.Tactic.QUEEN and is_instance_valid(foe.node):
			# His throne's fires light him across the hall (#257).
			var glow := OmniLight3D.new()
			glow.light_color = Color(1.0, 0.62, 0.32)
			glow.light_energy = 2.2
			glow.omni_range = 4.5
			glow.position = Vector3(0, 2.6, 0.6)
			foe.node.add_child(glow)
	for foe in state.foes:
		state.plan(foe)  # plans from where they stand (marks the tiles)
	# The pad stays live on the map: it rises above the fight panel.
	_touch_pad.add_theme_constant_override("margin_bottom", 24 + int(_combat._actions.get_combined_minimum_size().y) + 16)
	_lift_field_foes.call_deferred()
	_unseen.clear()
	_combat.field_hooks = {"step_foe": _field_step_foe, "danger": _draw_danger, "lost": _field_lost, "hold": _field_hold}
	_combat.place_foe = func(foe):
		var busy: Dictionary = _occupied(state)
		busy[_party.cell] = true  # never on the party's own tile (#257: a called guard landed there)
		var near: Array[Vector2i] = _free_cells_near(_party.cell, 1, busy)
		foe.cell = near[0] if not near.is_empty() else _party.cell
		_place_field_foe(foe)
	_field_step_check = _party.step_check
	_party.step_check = func(target: Vector2i) -> String:
		if not _combat.awaiting_field_action:
			return "busy"
		if _occupied(state).has(target):
			# Walking into a foe shoves it (owner, 2026-12-02): the party's action.
			return "shove" if _combat.field_shove(target - _party.cell) else "blocked_by_foe"
		return ""


## The Goblin King's hall (#257, owner 2026-11-11): he waits before his
## throne and his guards stand between him and the party. One cell per foe,
## in the fight's own order; `fallback` if the hall gives no room.
func _throne_spots(state, fallback: Array[Vector2i]) -> Array[Vector2i]:
	var king: Vector2i = FortressDressing.king_cell(_map)
	if king == Vector2i(-1, -1) or king == _party.cell:
		return fallback
	var from_party: Dictionary = _map.walking_distances(_party.cell)
	var from_king: Dictionary = _map.walking_distances(king)
	if not from_party.has(king):
		return fallback
	# Guards: free cells nearer the party than the King is, closest to him.
	var between: Array = []
	for c: Vector2i in from_king:
		if c != king and c != _party.cell and from_party.has(c) and from_party[c] < from_party[king] 				and _map.content_at(c) == DungeonMap.Content.NONE:
			between.append(c)
	between.sort_custom(func(a, b): return from_king[a] < from_king[b] or (from_king[a] == from_king[b] and from_party[a] < from_party[b]))
	var out: Array[Vector2i] = []
	var next := 0
	for foe in state.foes:
		if foe.type.tactic == EnemyType.Tactic.QUEEN:
			out.append(king)
		elif next < between.size():
			out.append(between[next])
			next += 1
		else:
			return fallback
	return out


## Turns the party to face an adjacent cell (free, as turning always is).
func _face_toward(cell: Vector2i) -> void:
	var f: int = _party.DIRECTIONS.find(cell - _party.cell)
	if f < 0 or f == _party.facing:
		return
	_party.facing = f
	_party.rotation.y = -f * PI / 2.0
	_party.moved.emit(_party.cell, f)


func _end_field_fight() -> void:
	if _wants_overhead():
		_tactical.enter(self, null)  # back to exploring from above (#248)
	else:
		_tactical.exit()
	_draw_danger(true)
	_party.step_check = _field_step_check
	_field_step_check = Callable()
	_combat.place_foe = _place_extra_foe
	_combat.field_hooks = {}
	_unseen.clear()
	_wait_button.visible = true
	_touch_pad.add_theme_constant_override("margin_bottom", 24)


func _occupied(state) -> Dictionary:
	var cells := {}
	for foe in state.living_foes():
		cells[foe.cell] = true
	return cells


## Up to `count` open cells nearest `from` (by walking), not in `taken`.
func _free_cells_near(from: Vector2i, count: int, taken: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var distances: Dictionary = _map.walking_distances(from)
	var cells: Array = distances.keys()
	cells.sort_custom(func(a, b): return distances[a] < distances[b])
	for c: Vector2i in cells:
		if out.size() >= count:
			break
		if not taken.has(c) and _map.content_at(c) == DungeonMap.Content.NONE:
			out.append(c)
	return out


func _place_field_foe(foe) -> void:
	var node: Node3D = foe.type.view_scene().instantiate()
	node.position = _world_at(foe.cell)
	_dress_foe(node, foe.type)
	if foe.elite != "":
		_mark_elite(node)
	_roamer_root.add_child(node)  # not in the level: a shut door rebuilds it
	FoeView.face(node, _party.global_position)
	foe.node = node


## A foe out of reach closes one cell, by the shortest open way that isn't
## taken. True if it moved.
func _field_step_foe(foe) -> bool:
	var state = _combat._state
	var taken := _occupied(state)
	taken[_party.cell] = true
	var distances: Dictionary = _map.walking_distances(_party.cell)
	var best: Vector2i = foe.cell
	var best_d: int = distances.get(foe.cell, 999)
	for side in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		var next: Vector2i = foe.cell + side
		if taken.has(next) or not _map.can_step(foe.cell,next):
			continue
		if distances.get(next, 999) < best_d:
			best = next
			best_d = distances[next]
	if best == foe.cell:
		return false
	var from: Vector2i = foe.cell
	foe.cell = best
	if is_instance_valid(foe.node):
		_animate_actor(foe.node,from,best).tween_callback(_lift_field_foes)
	return true


## Foes stand on the floor, but one close in front would hide behind the
## fight panel. The cave's ceiling is real here (no fog stage), so rather
## than lift it high, it stands at the far side of its cell, raised a little.
const FIELD_FOE_SETBACK := 0.7  # metres toward the far side of its cell
const FIELD_FOE_MAX_LIFT := 0.45

func _lift_field_foes() -> void:
	if not _in_combat or _combat._state == null or not _combat._state.field:
		return
	for foe in _combat._state.living_foes():
		if not is_instance_valid(foe.node):
			continue
		if _tactical.active or FoeView.is_model(foe.node):  # on its tile, feet on the floor (#251)
			foe.node.position = _world_at(foe.cell)
			FoeView.face(foe.node, _party.global_position)
			continue
		var away: Vector2i = foe.cell - _party.cell
		var setback := Vector3(signi(away.x), 0, signi(away.y)) * FIELD_FOE_SETBACK if absi(away.x) + absi(away.y) == 1 else Vector3.ZERO
		foe.node.position = _world_at(foe.cell) + setback
		foe.node.position.y = _map.surface_y(foe.node.position,CELL_SIZE)
		_clear_of_panel(foe.node)
		foe.node.position.y = minf(foe.node.position.y, _map.floor_y(foe.cell)+FIELD_FOE_MAX_LIFT)


# Getting away on the map (owner 2026-10-31): no Retreat button. Stairs take
# you off the floor mid-fight; out of their sight for a few beats, they lose
# the trail; slow monsters can be outrun. Doors, once open, stay open.
const LOSE_TRAIL := 3  # beats out of sight before a foe gives up
var _escape_stairs := false
var _unseen := {}  # Foe -> beats it hasn't seen the party


## The party stepped during a fight: onto the stairs, it's away.
func _field_moved(cell: Vector2i) -> void:
	var content: int = _map.content_at(cell)
	if content in [DungeonMap.Content.STAIRS_UP, DungeonMap.Content.STAIRS_DOWN]:
		_escape_stairs = true
		_combat._state.escape()


## A lair's boss fight: the boss of this map's lair is among the foes.
func _is_arena_fight(state) -> bool:
	var lair: String = _map.marks.get("lair", "")
	if lair == "" or not Areas.LAIRS.has(lair) or _map.marks.get("boss_beaten", false):
		return false
	var boss: EnemyType = load(Areas.LAIRS[lair]["boss"])
	# A fight's foes may be toughened copies (no file path): match by name too.
	return state.foes.any(func(f): return f.type.resource_path == boss.resource_path or f.type.display_name == boss.display_name)


## In the arena (owner playtest, 2026-12-02): while the party is outside it,
## the boss and his guards hold their ground instead of following.
func _field_hold(_foe) -> bool:
	return _arena_fight and not _map._is_room_cell(_party.cell)


## True once `foe` has gone LOSE_TRAIL beats without sight of the party.
func _field_lost(foe) -> bool:
	if _arena_fight:
		if _map._is_room_cell(_party.cell):
			_unseen.erase(foe)
			return false
		_unseen[foe] = _unseen.get(foe, 0) + 1
		if _unseen[foe] < ARENA_LEAVE:
			return false
		_show_message("The %s will not leave his hall. He turns back to wait for you." % foe.name if foe.type.windups else "The %s falls back into the hall." % foe.name.to_lower())
		return true
	if _fight_kind == "queen":
		return false  # the King's hall: no turning back
	var band: int = _party_state.effective_light_band()
	var reach: int = Roamers.SIGHT.get(band, 3) + 1
	if Roamers.adjacent(foe.cell, _party.cell, _map) or Roamers.sees(_map, foe.cell, _party.cell, reach):
		_unseen.erase(foe)
		return false
	_unseen[foe] = _unseen.get(foe, 0) + 1
	if _unseen[foe] < LOSE_TRAIL:
		return false
	if is_instance_valid(foe.node):
		foe.node.visible = false
	_show_message("The %s has lost your trail." % foe.name.to_lower())
	return true


## The tiles a dangerous move will hit, marked on the floor (#171).
func _draw_danger(clear := false) -> void:
	if _danger_edge == null:
		# A wide red glow that fades inward from the screen's edge (owner
		# playtest, 2026-12-02: the old thin border was easy to miss).
		_danger_edge = ColorRect.new()
		_danger_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_danger_edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var glow := ShaderMaterial.new()
		glow.shader = Shader.new()
		glow.shader.code = DANGER_EDGE_SHADER
		_danger_edge.material = glow
		_danger_edge.visible = false
		_message_label.get_parent().add_child(_danger_edge)
	var was_shown: bool = _danger_edge.visible
	_danger_edge.visible = false
	var before := {}  # cells already marked: only a new mark sounds its warning (#217)
	for mark in _danger_marks:
		if is_instance_valid(mark):
			before[mark.position] = true
			mark.queue_free()
	_danger_marks.clear()
	if clear or _combat._state == null:
		return
	var cells := {}
	for foe in _combat._state.living_foes():
		for c: Vector2i in foe.marked_cells():
			cells[c] = true
	for c: Vector2i in cells:
		var mesh := PlaneMesh.new()
		mesh.size = Vector2(CELL_SIZE * 0.9, CELL_SIZE * 0.9)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.85, 0.12, 0.08, 0.35)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mesh.material = material
		var mark := MeshInstance3D.new()
		mark.mesh = mesh
		mark.position = _world_at(c) + Vector3.UP*.14
		add_child(mark)
		_danger_marks.append(mark)
		if not before.has(mark.position):
			Sounds.play(self, "map_heavy_blow", -6.0, 0.0)
			before[mark.position] = true
	# Where you stand is marked too: the floor under you is out of view, so
	# the screen's edge glows red while you're on a marked tile.
	var standing_on: bool = cells.has(_party.cell)
	if _danger_edge:
		_danger_edge.visible = standing_on
		if standing_on and not was_shown:
			_danger_edge.modulate.a = 0.0
			create_tween().tween_property(_danger_edge, "modulate:a", 1.0, 0.3)
	if not _danger_marks.is_empty():
		_tip("danger_tiles", "A heavy blow or a lunge is coming at the tile marked red - and when it's yours, the screen's edge glows red. Step off it and the blow hits empty stone; stepping is the party's action for the round.")


## Wait: a beat passes where the party stands.
## T: light a torch from the pack, as the Pack's Light does (2026-11-09).
## Not mid-fight (the torch is thrown there), at camp or over a screen.
func _quick_torch() -> void:
	# The opening's "light a torch" card holds her still, but this is the
	# very thing it asks for.
	var asked: bool = _in_opening and _hint in ["light", "relight"]
	if _in_combat or _party.locked or (_party.paused and not asked) or _ending or _camp.visible or _pack.visible:
		return
	var supplies = _party_state.supplies
	if supplies.torch_lit() and supplies.torch_left > supplies.TORCH_BURN_TIME * 0.25:
		_show_message("Torch: yours still burns well.")  # a quick key shouldn't waste one
		return
	var reason: String = _party_state.cannot_use_reason(TORCH)
	if reason != "":
		_show_message("Torch: " + reason.to_lower() + ".")
		return
	var message: String = _party_state.use_item(TORCH)
	Sounds.play(self, Sounds.for_item(TORCH), -6.0, 0.0)
	_show_message(message if message != "" else "You light a torch.")
	_update_lantern()
	_refresh_tutorial_hint()


func _wait() -> void:
	if _in_combat or _in_opening or _party.locked or _party.paused or _ending:
		return
	_party_state.advance_time(_party_state.step_time())
	if _wander_step(_party.cell):
		return
	_map_beat(_party.cell)


## A beaten enemy's purse (goblins, #42).
func _loot_purse(foe) -> void:
	var coins := _take_purse(foe)
	if coins > 0:
		_show_message("+%d gold" % coins)
		Sounds.play(self, "coins")


## Wanderers carry a smaller purse (owner, 2026-12-01, #188): treasure is
## found by exploring, not by waiting at the stairs for them.
const WANDER_PURSE := 0.34

## Takes a beaten enemy's purse into the pack. Returns the coins.
func _take_purse(foe) -> int:
	var purse: Vector2i = foe.type.purse
	if purse.y <= 0:
		return 0
	var coins := randi_range(purse.x, purse.y)
	if _fight_kind == "wander":
		coins = roundi(coins * WANDER_PURSE)
	_party_state.supplies.gold += coins
	_party_state.supplies.changed.emit()
	_expedition.gold_found += coins
	return coins


## The enemy groups a party of `party_size` can meet at `depth` (#49).
## Down to EASY_DEPTH any group fits; deeper, a full party meets groups
## close to its own size.
static func encounter_pool(depth, party_size: int) -> Array:
	# `depth` is a floor number, or an area's own pool ("hollows").
	var groups: Array = ENCOUNTER_GROUPS[depth] if depth is String else ENCOUNTER_GROUPS.get(clampi(depth, 1, 6))
	if depth is String:
		depth = 3
	var cap := party_size + (1 if party_size >= PartyState.MAX_MEMBERS and depth >= 3 else 0)
	var fitting := groups.filter(func(g: Array): return g.size() <= cap)
	if fitting.is_empty():
		return [[groups[0][0]]]
	if depth <= EASY_DEPTH:
		return fitting  # any size: lone monsters too (eased 2026-11-01)
	var close := fitting.filter(func(g: Array): return g.size() >= party_size - 1)
	return close if not close.is_empty() else fitting


## Ends the expedition (#17) and shows what it gained and cost.
## "Corin wakes", "Mara and Corin wake": who a wipe sends back to camp.
func _who_wakes() -> String:
	var mains: Array = _party_state.members.filter(func(h): return h.main_hero).map(func(h): return h.display_name)
	if mains.is_empty():
		return "Your leader wakes"
	if mains.size() == 1:
		return "%s wakes" % mains[0]
	return "%s and %s wake" % [", ".join(PackedStringArray(mains.slice(0, -1))), mains[-1]]


func _end_expedition(ending: int) -> void:
	if ending == Expedition.Ending.WIPED and Areas.in_past(_area) and not _ending:
		_carried_out()  # beaten in the past: carried to the Sanctuary (owner chose B, 2026-12-02)
		return
	_tactical.exit()  # camp is seen as itself (#248)
	if _ending:
		return
	_ending = true
	_set_full_map(false)
	_set_pack(false)
	_party.locked = true  # after closing overlays, which unlock on close
	var notes := {
		Expedition.Ending.RETURNED: "You stagger out into the daylight, alone." if _in_opening else "You climb out into the daylight.",
		Expedition.Ending.WIPED: "The party fell in the %s, and everything they carried is lost. %s at camp, badly hurt.%s" % [Areas.area_name(_area), _who_wakes(), " The others lie where they fell: a later trip can carry them home to the priest." if _party_state.members.any(func(h): return not h.main_hero) else ""],
		Expedition.Ending.REACHED_BOTTOM: "You stood where the others fell, and lived to climb back.",
	}
	var escorting: String = " and ".join(PackedStringArray(_camp_state.builders.map(func(b): return b["name"])))
	if _camp_state.builders_home(ending == Expedition.Ending.WIPED):  # #189
		_refresh_escort()
		if ending != Expedition.Ending.WIPED:
			_camp_state_note = "%s go back to Garran's tent, ready for another try." % escorting
	if ending == Expedition.Ending.WIPED:
		_leave_the_bodies()
		_main_heroes_wake_at_camp()
		_wipe_pending = true
		_save_now()
	if _in_opening and ending == Expedition.Ending.RETURNED:
		_hints_done[_hint] = true
		_show_hint("")  # the escape is over: no "walk into the light" on top
		_results.show_brief("Barely survived", "You stagger out into the daylight, alone.", "To camp")
	else:
		# Only what matters now (owner, 2026-11-24): after a wipe, the
		# quartermaster's top-up can wait for camp.
		var note: String = notes[ending]
		if ending != Expedition.Ending.WIPED:
			note += "\nAt camp, the quartermaster tops your pack back up: %s." % _camp_state.issue_text()
		if _camp_state_note != "":
			note += "\n" + _camp_state_note
			_camp_state_note = ""
		_remember_the_fallen()
		_results.show_results(ending, _expedition, _party_state, note, _homecoming_lines())
	_trip_memories.clear()
	await _results.continue_pressed
	_results.visible = false
	if _in_opening and ending == Expedition.Ending.RETURNED:
		# Outside, the king's forces are waiting (#122, first slice).
		await _conversation.play(COMMANDER_FIRST, _party_state.members[0], _camp_state, _party_state.members)
	if ending == Expedition.Ending.WIPED:
		_party_state.supplies.lose_everything()  # the campaign goes on (#41)
	_start_new_expedition(ending == Expedition.Ending.RETURNED)
	_wipe_pending = false


## Placeholder camp stop, then back into the cave from the top. The cave
## remembers what was explored, opened and cleared.
func _start_new_expedition(returned_alive := true) -> void:
	var returned_from_expedition := not _in_opening
	if _in_opening:
		for item in starting_supplies:  # restocked at camp (#69)
			_party_state.supplies.add(item, starting_supplies[item])
	_end_opening()
	if returned_from_expedition:
		_camp_state.expedition_returned()
		_camp_state.top_up_torches(_party_state)  # free, every return
		Story.on_return(_camp_state)  # news that waited for a return (#123)
	for hero: Companion in _party_state.members:
		hero.appearance.clear()  # washed at camp
		hero.trip_ended()  # trip-long boons and banes end (#133)
		hero.emit_changed()
	# Torches light the way; a lantern is an upgrade to buy later (owner,
	# 2026-10-17). A party that has one goes back to it at camp.
	if _party_state.supplies.has_lantern:
		_party_state.supplies.source = Supplies.Source.LANTERN
		_party_state.supplies.torch_left = 0.0
	_party_state.supplies.changed.emit()
	_update_lantern()
	# The fallen are gone (main heroes are carried, #83); heroes who stayed
	# with the nurse rejoin (#41).
	for hero: Companion in _party_state.members.duplicate():
		if not hero.is_with_party():
			if not hero.is_alive() and not hero.main_hero and not _wipe_pending:
				_camp_state.carry_home(hero)  # the others carried them out (#180)
			_party_state.remove_member(hero)
	if not _wipe_pending:
		_camp_state.bring_home()  # bodies found below, home to the nurse (#180)
	_camp_state.rejoin(_party_state)
	_camp_state.record_depth(_expedition.deepest, returned_from_expedition and returned_alive)
	var reward: int = _camp_state.collect_contract(_party_state)
	var note := ""
	if _camp_state.queen_defeated and not _camp_state.bounty_paid:
		_camp_state.bounty_paid = true
		_party_state.supplies.gold += _camp_state.QUEEN_BOUNTY
		_party_state.supplies.changed.emit()
		note = "The camp cheers. Bounty paid: %d gold. Vael only asks about the way down." % _camp_state.QUEEN_BOUNTY
	_camp_loop(reward, note)


## The campsite (#40) until the party heads down: nothing recovers by itself
## - rest in your tent. Also where a game saved at camp resumes (#45).
func _camp_loop(reward := 0, note := "") -> void:
	_ending = true
	_party.locked = true
	_camp.animate_lights = Settings.get_value("flashes")
	_camp.open(_camp_state, _party_state)
	if _ambience_player:
		_ambience_player.stop()
	if _music:
		_music.play("camp")
	if note != "":
		_camp.announce(note)
	elif reward > 0:
		_camp.announce("The king's quartermaster pays the contract: %d gold." % reward)
	_save_now()  # autosave on returning to camp (#45)
	var start_depth := 1
	# Preparation can go Back to camp (owner, 2026-11-22): nothing about the
	# trip is settled until Enter, and who stayed behind rejoins.
	while true:
		start_depth = await _camp.cave_chosen
		var explored_before: bool = _camp_state.explored_today
		_camp.visible = false
		_camp_state.leave_behind(_party_state)
		_preparation.show_for(_expedition.number + 1, _party_state, _camp_state.areas_seen)
		var entering: bool=await _preparation.decided
		# Route selection is a plan. Pay the scouts once, only after Enter;
		# Back to camp keeps both carried and stored gold unchanged (#296).
		if entering and (start_depth==1 or _camp_state.buy_route(_party_state,start_depth)):
			break
		_camp_state.rejoin(_party_state)
		_camp_state.explored_today = explored_before
		_camp.open(_camp_state, _party_state)
		if entering:_camp.announce("The scouts' route is no longer available or its fee is missing. Choose again.")
	_party_state.field_bind_used = false  # the field medic's binding: once a trip
	_party_state.field_binds = 0
	for hero: Companion in _party_state.members:
		Progression.reset(hero)  # a fresh expedition starts at level 1 (#172)
	_party_state.set_out_formation()  # who goes now makes the trip's formation (#305)
	var following: Array = _camp_state.set_out_builders()  # the Rest Area's builders (#189)
	_refresh_escort()
	_formation_id = _party_state.formation().get("id", "")
	Brews.shuffle(_party_state.supplies, _rng.randi())  # new looks for the brews (#175)
	_expedition = Expedition.new(_party_state, _expedition.number + 1)
	for key: String in _said.keys():
		if key.contains(":"):
			_said.erase(key)  # each hero's once-a-trip remarks (#118)
	_ending = false
	_party.locked = false
	_go_to_area(Areas.route_area(start_depth), Arrival.FROM_ABOVE)
	if start_depth > 1:
		for depth in range(1, start_depth):
			_expedition.visit_floor(depth)  # the scouts led them through
		_show_message("Expedition %d: the scouts' route, straight to the %s." % [_expedition.number, Areas.area_name(Areas.route_area(start_depth))])
		for hero: Companion in _party_state.members:
			if hero.is_with_party():
				hero.xp = maxi(hero.xp, Progression.route_xp(start_depth))
		_offer_level_ups.call_deferred()
	else:
		_show_message("Expedition %d: back into the mine." % _expedition.number)
	if _formation_id != "":
		_show_message("They go down as %s." % _party_state.formation()["name"])
	if not following.is_empty():
		_show_message("%s follow with their tools. Bring them to the Rest Area alive." % " and ".join(PackedStringArray(following)))
	_light_torch_if_dark()


# --- Formations (#305) ------------------------------------------------

## The formation last announced, to say when a fall steps it down or a
## hero getting up restores it.
var _formation_id := ""

# --- Formation gates (#305) ----------------------------------------------

## Close to a formation gate for the first time this floor: say what it is
## and who could open it, and remember it was seen (the fire names it).
func _notice_gate(cell: Vector2i) -> void:
	for gate_cell: Vector2i in _map.marks.get("formation_gates", {}):
		var id: String = Gates.at(_map, gate_cell)
		if _camp_state.gates_open.has(id) or absi(gate_cell.x - cell.x) + absi(gate_cell.y - cell.y) > Gates.NOTICE_RANGE:
			continue
		if _map.marks.get("gates_noticed", {}).has(gate_cell):
			continue
		if not _map.marks.has("gates_noticed"):
			_map.marks["gates_noticed"] = {}
		_map.marks["gates_noticed"][gate_cell] = true
		_camp_state.gates_seen[id] = true
		_show_message(Gates.info(id)["seen"])


## Walking into a formation gate. Returns true if it was one.
func _work_gate(cell: Vector2i) -> bool:
	var id: String = Gates.at(_map, cell)
	if id == "":
		return false
	var gate: Dictionary = Gates.info(id)
	_camp_state.gates_seen[id] = true
	if _camp_state.gates_open.has(id):
		if gate.get("home", false):  # the surveyors' climb: a way home (#305)
			_ask(gate["beyond"], _end_expedition.bind(Expedition.Ending.RETURNED), Callable(), ["Climb home", "Stay"])
		elif Gates.leads(id) != "":
			_ask(gate["beyond"], func(): _go_to_area(Gates.leads(id), Arrival.FROM_ABOVE), Callable(), ["Cross", "Stay"])
		else:
			_show_message(gate["beyond"])
	elif Gates.can_open(id, _party_state):
		_ask(gate["ask"] % gate["time"], func(): _open_gate(id, cell), Callable(), ["Yes", "Not now"])
	else:
		_show_message(gate["shut"])
		Sounds.play(self, "ui", -10.0, 0.0)
	return true


## The right party opens a gate, for good.
func _open_gate(id: String, cell: Vector2i) -> void:
	_party_state.advance_time(int(Gates.info(id)["time"]))
	_camp_state.gates_open[id] = true
	var old := _level.get_node_or_null("Gate_%d_%d" % [cell.x, cell.y])
	if old:
		old.queue_free()
		old.name += "_old"
	_level.add_child(Gates.build_prop(_map, cell, true, CELL_SIZE))
	Sounds.play(self, "level_up", -5.0, 0.0)
	_show_message(Gates.info(id)["opened"])
	if id == "portal":  # the ruined city's quest is done (2026-12-02)
		Quests.set_flag(_camp_state, "temple_way", "portal_open")
		Quests.set_stage(_camp_state, "temple_way", Quests.Stage.RESOLVED)
	if Gates.info(id).has("cache"):  # what waited at the top, once
		_open_tiered(Gates.info(id)["cache"])
	_save_now()


func _note_formation() -> void:
	if _party_state == null or _ending:
		return
	var now: Dictionary = _party_state.formation()
	var id: String = now.get("id", "")
	if id == _formation_id:
		return
	var was: String = _formation_id
	_formation_id = id
	if not _party_state.members.any(func(h: Companion): return h.set_out):
		return  # nothing set out (an older save mid-trip)
	if id == "":
		_show_message("With the party broken, the formation is lost.")
	elif was == "" or (Formations.TIERS.find(now["tier"]) < Formations.TIERS.find(was.get_slice(":", 0))):
		_show_message("Back on their feet: the %s again." % now["name"])
	else:
		_show_message("A fall breaks the formation: now %s." % now["name"])
	_party_state.steady_members()


## Pathfinders and Lookouts (#305): a room maps in full on entering it.
func _map_room(cell: Vector2i) -> void:
	if _in_opening or not _party_state.maps_rooms() or not _map._is_room_cell(cell) or _map.marks.get("rooms_mapped", {}).has(cell):
		return
	var room: Array = _map.room_around(cell)
	if not _map.marks.has("rooms_mapped"):
		_map.marks["rooms_mapped"] = {}
	for c in room:
		_map.reveal_around(c)
		_map.marks["rooms_mapped"][c] = true
	_minimap.queue_redraw()
	_full_map_view.queue_redraw()


# --- Saving (#45) -----------------------------------------------------

func _notification(what: int) -> void:
	# Closing the window, or a phone sending the app to the background.
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if is_node_ready() and _party_state:
			_save_now()


## A full wipe (#180, owner 2026-11-18): only a main hero wakes at camp; the
## others' bodies stay on this floor, worn kit and all, for a later trip to
## find. Bodies already being carried home fall here too.
func _leave_the_bodies() -> void:
	if _in_opening:
		return
	_camp_state.drop_carried(_depth)
	for hero: Companion in _party_state.members:
		if not hero.main_hero:
			_camp_state.leave_body(hero, Areas.key(_area))


## Lays the bodies lost on this floor in empty room cells (once per floor
## layout; the cave shifts each day, so a new day lays them afresh).
func _place_bodies() -> void:
	if _in_opening or use_debug_layout or _map == null:
		return
	var lying: Dictionary = _map.marks.get("bodies", {})
	var names: Array = _camp_state.bodies_on(Areas.key(_area)).map(func(h): return h.display_name)
	for cell in lying.keys():
		if lying[cell] not in names:  # already picked up
			lying.erase(cell)
			_map.solid.erase(cell)
	var rng := RandomNumberGenerator.new()
	rng.seed = _site_seed + _depth * 7919 + 41 + _camp_state.day
	var start: Vector2i = _map.find_content(DungeonMap.Content.STAIRS_UP)
	var distances: Dictionary = _map.walking_distances(start if start != Vector2i(-1, -1) else _map.start_cell)
	var far := 0
	for c in distances:
		far = maxi(far, distances[c])
	for name in names:
		if name in lying.values():
			continue
		var spots: Array = distances.keys().filter(func(c: Vector2i):
			return distances[c] * 2 >= far and _map._is_room_cell(c) and _map.content_at(c) == DungeonMap.Content.NONE 					and not _map.encounter_zones.has(c) and not _map.solid.has(c) and not lying.has(c) and c not in _map.water)
		if spots.is_empty():
			spots = distances.keys().filter(func(c: Vector2i): return c != start and _map.content_at(c) == DungeonMap.Content.NONE and not _map.solid.has(c) and not lying.has(c))
		if spots.is_empty():
			continue
		var cell: Vector2i = spots[rng.randi_range(0, spots.size() - 1)]
		lying[cell] = name
		_map.solid[cell] = true
	if not lying.is_empty():
		_map.marks["bodies"] = lying
	else:
		_map.marks.erase("bodies")


func _add_body_props() -> void:
	var lying: Dictionary = _map.marks.get("bodies", {})
	var i := 0
	for cell: Vector2i in lying:
		var path: String = body_scenes[i % body_scenes.size()] if not body_scenes.is_empty() else ""
		var body: Node3D = load(path).instantiate() if path != "" and ResourceLoader.exists(path) else _placeholder_body()
		body.position = _world_at(cell)
		body.name = "Body_%d_%d" % [cell.x, cell.y]
		_level.add_child(body)
		i += 1


## The floor's puzzles (owner, 2026-11-21; scripts/puzzles.gd), as built.
func _add_puzzle_props() -> void:
	for p: Dictionary in _map.marks.get("puzzles", []):
		_refresh_puzzle_prop(p, "door", false)
		if p.has("lever"):
			_refresh_puzzle_prop(p, "lever", false)
		if p.has("key"):
			_refresh_puzzle_prop(p, "key", false)


## Builds (or rebuilds) one puzzle piece; `animate` plays the change.
func _refresh_puzzle_prop(p: Dictionary, part: String, animate: bool) -> void:
	var cell: Vector2i = p[part]
	var name := "Puzzle_%d_%d" % [cell.x, cell.y]
	var old := _level.get_node_or_null(name)
	if old and animate and old.has_method("set_open"):
		old.set_open(true, Settings.get_value("flashes"))
		return
	if old:
		old.queue_free()
		old.name = name + "_old"
	var node: Node3D = PuzzleProps.build(p, part, _map, CELL_SIZE, _wall_height(),_area)
	if node:
		node.name = name
		_level.add_child(node)


## Walking into a puzzle's door, lever or key. Returns true if it was one.
func _work_puzzle(cell: Vector2i) -> bool:
	for p: Dictionary in _map.marks.get("puzzles", []):
		if p["door"] == cell and not p["open"]:
			match p["kind"]:
				"oneway":
					if _party.cell == p["bolt"]:
						_open_puzzle_door(p)
						_show_message("You draw the heavy bolt and the door swings open: a quicker way back.")
					else:
						_show_message("The door won't move. It's bolted from the other side.")
						Sounds.play(self, "ui", -10.0, 0.0)
				"key":
					if p["held"]:
						_open_puzzle_door(p)
						_show_message("The jailer's key turns, and the cell door swings open." if _area == "jail" else "The key turns, stiff with rust, and the door grinds open.")
					elif _party_state.tunnel_crew():  # a Tunnel Crew forces it (#305)
						_party_state.advance_time(Formations.PICK_TIME)
						_open_puzzle_door(p)
						_show_message("No key needed: the Tunnel Crew works the lock until it gives.")
					else:
						_show_message("A locked cell door. The jailer's keys must be somewhere in here." if _area == "jail" else "Locked. Somewhere on this floor there must be a key.")
				"lever":
					if _party_state.tunnel_crew():
						_party_state.advance_time(Formations.GATE_TIME)
						_open_puzzle_door(p)
						_show_message("The Tunnel Crew wedges the chains and levers the gate up by hand.")
					else:
						_show_message("An iron gate on chains, shut fast. No handle this side: something must raise it.")
			return true
		if p.get("lever", Vector2i(-1, -1)) == cell:
			if p["open"]:
				_show_message("The lever is already down.")
			else:
				_open_puzzle_door(p)
				_refresh_puzzle_prop(p, "lever", true)
				if p.get("nest", false):
					_show_message("You haul the lever down. Somewhere a gate rattles up on its chains... and something behind it stirs.")
				else:
					_show_message("You haul the lever down. Somewhere a gate rattles up on its chains.")
			return true
		if p.get("key", Vector2i(-1, -1)) == cell:
			if p["held"]:
				_show_message("The ledger lies open. You already took the jailer's keys." if _area=="jail" else "Only bones now.")
			else:
				p["held"] = true
				_refresh_puzzle_prop(p, "key", true)
				_show_message("The jailer's ring of keys lies beside an open ledger. You take it: one of these must open a cell." if _area == "jail" else "A dead explorer, still clutching an iron key. You take it: it must open something on this floor.")
				Sounds.play(self, "coins", -8.0)
				_save_now()
			return true
	return false


func _open_puzzle_door(p: Dictionary) -> void:
	p["open"] = true
	_map.solid.erase(p["door"])
	_refresh_puzzle_prop(p, "door", true)
	_play_effect(environment_theme.open_sound)
	_save_now()


## Walking into a body lost in a wipe: the party wraps it to carry home.
func _pick_up_body(cell: Vector2i) -> bool:
	var lying: Dictionary = _map.marks.get("bodies", {})
	if not lying.has(cell):
		return false
	var name: String = lying[cell]
	for hero: Companion in _camp_state.bodies_on(Areas.key(_area)):
		if hero.display_name == name:
			_camp_state.pick_up(hero)
			break
	lying.erase(cell)
	_map.solid.erase(cell)
	var prop := _level.get_node_or_null("Body_%d_%d" % [cell.x, cell.y])
	if prop:
		prop.queue_free()
	_show_message("You find %s where they fell, and wrap them in a cloak to carry home. The priest may yet bring them back." % name)
	_say("ally_down", true, false, null, {"fallen": name})
	_save_now()
	return true


## A full wipe (#83): recruits are lost, but an unconscious main hero
## wakes at camp, hurt and with a lasting injury.
func _main_heroes_wake_at_camp() -> void:
	for hero: Companion in _party_state.members:
		if hero.is_unconscious():
			hero.health = 1
			hero.add_injury(DEBUG_INJURIES[0])  # a deep wound
			_lose_worn_gear(hero)
			hero.emit_changed()


## A wipe loses what the heroes wore too, mastery and all (#174, owner
## 2026-10-30); the camp hands out a plain spare kit. Story progress, routes
## and the stash are untouched.
func _lose_worn_gear(hero: Companion) -> void:
	var kit: Array = GearModel.fallback_kit(hero)
	hero.weapon = kit[0]
	hero.body = kit[1]
	hero.back = null
	hero.trinket = null
	hero.refresh_stats()
	hero.health = clampi(hero.health, 1, hero.max_health)


## Camp changes (buying, hiring, resting) save once things settle.
func _save_soon() -> void:
	if _save_queued:
		return
	_save_queued = true
	(func():
		_save_queued = false
		if _camp.visible:
			_save_now()).call_deferred()


func save_and_exit() -> void:
	_save_now()
	get_tree().change_scene_to_file(TITLE_SCENE)


## Writes the whole campaign. During the opening only a marker is kept: the
## escape starts again on Continue. A fight or event in progress is undone
## so it happens again after loading.
## A fight or event starts at `cell`: remember the game as it is now (#113).
func _begin_encounter(cell: Vector2i) -> void:
	_active_cell = cell
	_encounter_checkpoint = {} if _in_opening else _save_data()


func _end_encounter() -> void:
	_active_cell = Vector2i(-1, -1)
	_active_fight.clear()
	_encounter_checkpoint = {}


func _save_now() -> void:
	if _in_opening:
		SaveGame.write({"opening": true, "seed": _first_seed, "hero": starting_hero.resource_path})
		return
	if _ending and not _camp.visible and not _wipe_pending:
		return  # the results screen: the camp saves next
	if not _encounter_checkpoint.is_empty():
		SaveGame.write(_encounter_checkpoint)  # mid-fight: as it stood at the start
		return
	SaveGame.write(_save_data())


## Everything a save needs, as plain data.
func _save_data() -> Dictionary:
	var people: Array = []  # every hero object once; referenced by index
	for hero in _party_state.members + _camp_state.left_behind + _camp_state.candidates + _camp_state.fallen 			+ _camp_state.carried + _camp_state.lost_bodies.map(func(b): return b["hero"]):
		if hero not in people:
			people.append(hero)
	var index := func(hero): return people.find(hero)
	var at_camp: bool = _camp.visible or _preparation.visible or _wipe_pending
	var party: Array = _party_state.members.filter(func(h: Companion): return h.is_with_party() or not _wipe_pending)
	var supplies: Dictionary = SaveGame.pack_object(_party_state.supplies)
	if _wipe_pending:  # everything carried is lost (#41)
		var nothing = Supplies.new()
		nothing.lose_everything()
		supplies = SaveGame.pack_object(nothing)
	var floors := []
	for depth in _floors:
		var map = _floors[depth]
		var undo: bool = map == _map and _active_cell != Vector2i(-1, -1) and map.triggered.has(_active_cell) and _active_fight.is_empty()
		if undo:
			map.triggered.erase(_active_cell)
		floors.append([depth, SaveGame.pack_object(map)])
		if undo:
			map.triggered[_active_cell] = true
	var recovering := []
	for hero in _camp_state.recovering:
		recovering.append([index.call(hero), _camp_state.recovering[hero]])
	var start_heroes := []
	for hero in _expedition._start_heroes:
		if hero in people:
			start_heroes.append([index.call(hero), SaveGame.pack_value(_expedition._start_heroes[hero])])
	return {
		"seed": _site_seed, "first_seed": _first_seed, "depth": _depth, "area": _area,
		"at_camp": at_camp, "cell": _party.cell, "facing": _party.facing,
		"resume": not at_camp and _active_cell != Vector2i(-1, -1),
		"resume_fight": _active_fight.map(func(t): return t.resource_path),
		"resume_kind": _fight_kind,
		"people": people.map(func(h): return SaveGame.pack_object(h)),
		"party": party.map(func(h): return index.call(h)),
		"time": _party_state.time_elapsed,
		"supplies": supplies,
		"camp": SaveGame.pack_object(_camp_state, ["stash", "candidates", "left_behind", "recovering", "rng", "fallen", "lost_bodies", "carried"]),
		"fallen": _camp_state.fallen.map(func(h): return index.call(h)),
		"lost_bodies": _camp_state.lost_bodies.map(func(b): return [index.call(b["hero"]), b["depth"]]),
		"carried": _camp_state.carried.map(func(h): return index.call(h)),
		"stash": SaveGame.pack_object(_camp_state.stash),
		"candidates": _camp_state.candidates.map(func(h): return index.call(h)),
		"left_behind": _camp_state.left_behind.map(func(h): return index.call(h)),
		"recovering": recovering,
		"camp_rng": _camp_state.rng.state,
		"expedition": SaveGame.pack_object(_expedition, ["_start_heroes"]),
		"start_heroes": start_heroes,
		"floors": floors,
		"wanderers": SaveGame.pack_object(_wanderers),  # the floor's clock, kept across a load
	}


## Rebuilds the campaign from a save and carries on where it left off.
func _restore(data: Dictionary) -> void:
	_site_seed = data["seed"]
	_first_seed = data["first_seed"]
	var people: Array = data["people"].map(func(d):
		var hero := Companion.new()
		SaveGame.unpack_into(hero, d)
		return hero)
	_party_state.members.assign(data["party"].map(func(i): return people[i]))
	_party_state.time_elapsed = data["time"]
	SaveGame.unpack_into(_party_state.supplies, data["supplies"])
	_party_state.update_capacity()  # pack space follows the party (#133)
	SaveGame.unpack_into(_camp_state, data["camp"])
	SaveGame.unpack_into(_camp_state.stash, data["stash"])
	if _camp_state.areas_seen.is_empty():  # saves from before 2026-11-26: the main path reached (#305)
		for d in _camp_state.floors_reached:
			if int(d) >= 1 and int(_camp_state.floors_reached[d]) > 0:
				_camp_state.areas_seen[Areas.main_for(int(d))] = true
		if _camp_state.rest_secured:
			_camp_state.areas_seen["rest"] = true
	_camp_state.candidates.assign(data["candidates"].map(func(i): return people[i]))
	_camp_state.left_behind.assign(data["left_behind"].map(func(i): return people[i]))
	_camp_state.fallen.assign(data.get("fallen", []).map(func(i): return people[i]))  # carried home (#180)
	_camp_state.lost_bodies.assign(data.get("lost_bodies", []).map(func(p): return {"hero": people[p[0]], "depth": p[1]}))
	_camp_state.carried.assign(data.get("carried", []).map(func(i): return people[i]))
	_refresh_escort.call_deferred()  # builders mid-escort (#189)
	_camp_state.recovering = {}
	for pair in data["recovering"]:
		_camp_state.recovering[people[pair[0]]] = pair[1]
	# Older saves' gear becomes items with mastery (#192), once.
	for hero in people:
		GearModel.instance_hero(hero)
	for kit in [_party_state.supplies, _camp_state.stash]:
		kit.gear.assign(kit.gear.map(func(g): return GearModel.ensure_instance(g)))
	_camp_state.rng.state = data["camp_rng"]
	_expedition = Expedition.new(_party_state, data["expedition"]["number"])
	SaveGame.unpack_into(_expedition, data["expedition"])
	for pair in data["start_heroes"]:
		_expedition._start_heroes[people[pair[0]]] = SaveGame.unpack_value(pair[1])
	_floors = {}
	for pair in data["floors"]:
		var map = DungeonMap.new(pair[1]["_rows"], pair[0] if pair[0] is int else Areas.depth(pair[0]))
		SaveGame.unpack_into(map, pair[1])
		_floors[pair[0]] = map
	_floor_started = true
	for hero in _party_state.members + _camp_state.candidates + _camp_state.left_behind:
		Classes.migrate(hero)  # roles become the four classes (#179)
		hero.refresh_stats()
	Brews.refresh(_party_state.supplies)  # this expedition's looks (#175)
	_party_state.changed.emit()
	_party_state.supplies.changed.emit()
	_refresh_cards()
	_on_party_state_changed(false)
	_update_lantern()
	if data["at_camp"]:
		_camp_state.rejoin(_party_state)  # saved right after a wipe: they're back
		_refresh_cards()
		_camp_loop()
		return
	_depth = data["depth"]
	_area = data.get("area", Areas.main_for(_depth))  # saves from before the network (#300)
	_party_state.area = _area
	# Continued on a floor that lacks a site the story now needs: build it
	# again, from the way in (2026-11-24).
	if _missing_quest_site(_floors[Areas.key(_area)], _depth):
		_floors.erase(Areas.key(_area))
		_go_to_area(_area, Arrival.FROM_ABOVE)
		_show_message("%s · depth %d · continued from the way in" % [Areas.area_name(_area) if not _in_opening else environment_theme.display_name, _depth])
		return
	_map = _floors[Areas.key(_area)]
	_apply_theme()
	_build_level()
	_minimap.setup(_map)
	_full_map_view.setup(_map)
	_apply_view.call_deferred()  # a new level: lift or lower the view to the player's choice (#248)
	_party.place(_map, data["cell"])
	_party.facing = data["facing"]
	_party.rotation.y = -_party.facing * PI / 2.0
	_party.moved.emit(_party.cell, _party.facing)
	_show_message("%s · depth %d · continued" % [Areas.area_name(_area) if not _in_opening else environment_theme.display_name, _depth])
	_wanderers.arrive_on(_depth, _party_state.time_elapsed, Challenges.wander_pace(_area))
	if data.has("wanderers"):  # saves from before 2026-10-27 start the quiet spell again
		SaveGame.unpack_into(_wanderers, data["wanderers"])
	_spawn_room_groups()  # back in their rooms; wanderers lose the trail
	if data["resume"]:  # an interrupted fight or event happens again
		var fight: Array[EnemyType] = []
		for path in data.get("resume_fight", []):
			if ResourceLoader.exists(path):
				fight.append(load(path))
		if fight.is_empty():
			_on_party_entered_cell.call_deferred(_party.cell)
		else:  # an ambush, the gate or the queen: the same fight again
			_fight_kind = data.get("resume_kind", "")
			_combat.no_retreat = _fight_kind == "queen"
			_start_combat.call_deferred(_party.cell, fight)


## Going in without a light: a torch is lit at the cave mouth, if there is one.
func _light_torch_if_dark() -> void:
	var supplies = _party_state.supplies
	if supplies.source == Supplies.Source.NONE and supplies.count(TORCH) > 0:
		supplies.light_torch(TORCH)


# --- Room contents (#46) ---------------------------------------------

## Chests, objects and rest spots show in their rooms. Unresolved traps need
## Keen eyes; resolved traps stay visible to everyone. Enemies still ambush.
func _add_room_props() -> void:
	_props.clear()
	if _map == null:
		return
	for cell in _map.events:
		var event: RoomEvent = _map.events[cell]
		if _map.solid.has(cell):
			continue
		if event.kind == DungeonMap.Content.TRAP and not _trap_seen(cell):
			continue  # hidden until spotted: keen eyes (#95), Trap sense, or the light (#94)
		_create_room_prop(cell,event)
		if _map.triggered.has(cell):
			_empty_prop(cell)


## In the Damp Caves some props have wet versions of their own (#302).
const DAMP_PROPS := {
	"res://art/props/cave-events-v1/goblin-stash.tscn": "res://art/dressing/damp-dressing-v1/goblin-stash.tscn",
	"res://art/props/story-props-3d-v1/goblin-stash.tscn": "res://art/dressing/damp-dressing-v1/goblin-stash.tscn",
	"res://art/props/traps-lamps-v1/lamp.tscn": "res://art/dressing/damp-dressing-v1/lamp-store.tscn",
	"res://art/props/traps-lamps-v1/lamp-store-3d.tscn": "res://art/dressing/damp-dressing-v1/lamp-store.tscn",
}

func _create_room_prop(cell: Vector2i,event: RoomEvent) -> Node3D:
	var prop: PackedScene = event.prop
	if prop and Areas.theme(_area) == "damp" and DAMP_PROPS.has(prop.resource_path):
		prop = load(DAMP_PROPS[prop.resource_path])
	var node: Node3D = prop.instantiate() if prop else _placeholder_prop(event.kind)
	if event == Refuge.EVENT and _map.marks.has("rest_approach"):
		node.free(); node = RestApproach.SCENE.instantiate()
	var tier := ChestTiers.tier_at(_map, cell)
	if event.kind == DungeonMap.Content.CHEST and tier != "common":
		node.free()
		node = ChestTiers.prop(tier, event.prop)  # silver or gold (owner, 2026-11-22)
	if node:
		node.position = _world_at(cell)
		if event == Refuge.EVENT and _map.marks.has("rest_approach"):
			node.position = _world_at(RestApproach.ANCHOR)
		if event.prop_on_wall:
			# Against a wall of its cell, facing in (the shrine's art, #132).
			for side in Dressing.SIDES:
				if _map.is_wall(cell + side):
					node.position += Vector3(side.x, 0, side.y) * (CELL_SIZE / 2.0 - 0.01)
					node.rotation.y = Dressing._yaw_facing(-side)
					break
		if node.has_method("mount_in_cell"):
			node.mount_in_cell(_map, cell, CELL_SIZE)
		if node.has_method("set_motion"):  # the stonework's slow pulse (#168)
			node.set_motion(Settings.get_value("flashes"))
		_level.add_child(node)
		_props[cell] = node
	return node


## A resolved event's prop (#247): "empty" by default (used, sprung,
## searched); a trap stepped round stays "closed" (still set) and one
## disarmed shows "open". The state is kept on the map for a return visit.
func _empty_prop(cell: Vector2i, state := "") -> void:
	if _map != null and state != "":
		if not _map.marks.has("prop_state"):
			_map.marks["prop_state"] = {}
		_map.marks["prop_state"][cell] = state
	if state == "" and _map != null:
		state = _map.marks.get("prop_state", {}).get(cell, "empty")
	var node = _props.get(cell)
	# A trap hidden from this hero gains its resolved prop immediately.
	if node == null and _map != null and _map.triggered.has(cell) and not _map.solid.has(cell):
		var event: RoomEvent = _map.events.get(cell)
		if event:node = _create_room_prop(cell,event)
	# Three Knocks (#302): the fall stays until Hask is actually out - dug
	# free by the party, or by the camp crew after a return - never just
	# because the event was resolved (marking it for a crew leaves it).
	var knocks: RoomEvent = _map.events.get(cell) if _map != null else null
	if knocks and knocks.resource_path.ends_with("quest_three_knocks.tres"):
		state = "empty" if Quests.has_flag(_camp_state, "three_knocks", "miner_at_camp") else "closed"
	if node and "state" in node:
		node.set("state", state)


## Simple shapes until the props arrive (#96): a pale stone for strange
## objects, a ring of stones for rest spots, a rock pile for anything else.
func _placeholder_prop(kind: int) -> Node3D:
	var root := Node3D.new()
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.45, 0.43, 0.4)
	match kind:
		DungeonMap.Content.STRANGE_OBJECT:
			var pale := StandardMaterial3D.new()
			pale.albedo_color = Color(0.85, 0.83, 0.76)
			var plinth := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.5, 0.5, 0.5)
			box.material = stone
			plinth.mesh = box
			plinth.position.y = 0.25
			root.add_child(plinth)
			var figure := MeshInstance3D.new()
			var capsule := CapsuleMesh.new()
			capsule.radius = 0.12
			capsule.height = 0.45
			capsule.material = pale
			figure.mesh = capsule
			figure.position.y = 0.72
			root.add_child(figure)
		DungeonMap.Content.TRAP:  # only for keen eyes: a rusted spike plate
			var plate := MeshInstance3D.new()
			var board := BoxMesh.new()
			board.size = Vector3(0.9, 0.04, 0.9)
			var rust := StandardMaterial3D.new()
			rust.albedo_color = Color(0.5, 0.25, 0.15)
			board.material = rust
			plate.mesh = board
			plate.position.y = 0.02
			root.add_child(plate)
			for i in 9:
				var spike := MeshInstance3D.new()
				var cone := CylinderMesh.new()
				cone.top_radius = 0.0
				cone.bottom_radius = 0.04
				cone.height = 0.18
				cone.material = rust
				spike.mesh = cone
				spike.position = Vector3(-0.3 + (i % 3) * 0.3, 0.12, -0.3 + (i / 3) * 0.3)
				root.add_child(spike)
		DungeonMap.Content.REST_SPOT:
			for i in 7:
				var rock := MeshInstance3D.new()
				var sphere := SphereMesh.new()
				sphere.radius = 0.09
				sphere.height = 0.12
				sphere.material = stone
				rock.mesh = sphere
				var angle := TAU * i / 7.0
				rock.position = Vector3(cos(angle) * 0.35, 0.05, sin(angle) * 0.35)
				root.add_child(rock)
		_:
			for i in 4:
				var rock := MeshInstance3D.new()
				var box := BoxMesh.new()
				box.size = Vector3(0.3, 0.22, 0.26) * (1.0 - i * 0.15)
				box.material = stone
				rock.mesh = box
				rock.position = Vector3(-0.2 + i * 0.13, 0.11, (i % 2) * 0.15)
				rock.rotation.y = i * 0.7
				root.add_child(rock)
	return root


# --- The goblin fortress (#44) ------------------------------------------

## The damp second floor has its own set; preserve custom/debug themes.
func _apply_theme() -> void:
	# Each area's look (#300); side areas borrow one until theirs is made.
	var theme: EnvironmentTheme = _cave_theme
	if not use_debug_layout:
		match Areas.theme(_area):
			"fortress":
				theme = FORTRESS_THEME
				if _area == "jail":theme = JAIL_THEME
				if _area == "execution":theme = EXECUTION_THEME
				if _area == "fortress":
					theme = FORTRESS_THEME.duplicate()
					theme.dressing_script = preload("res://scripts/fortress_occupation.gd")
			"galleries":
				if not _deep_themes.has(_depth):
					_deep_themes[_depth] = Galleries.theme_from(_cave_theme, _depth)
				theme = _deep_themes[_depth]
			"fungal":
				if _cave_theme.resource_path == "res://themes/cave.tres":
					theme = FUNGAL_THEME
			"damp":
				if _cave_theme.resource_path == "res://themes/cave.tres":
					theme = DAMP_THEME  # wet limestone (#302)
			"cavern":
				theme = CAVERN_THEME.duplicate()
				theme.display_name = Areas.area_name(_area)
				if _area == "cavern": theme.dressing_script = preload("res://scripts/cavern_dressing.gd")
			"city":
				theme = CITY_THEME  # limestone ashlar, paving and plaster (#139's buried-city family)
			# The city's districts and temple (2026-12-02): borrowed looks until their own.
			"undercroft":
				theme = JAIL_THEME.duplicate()
				theme.display_name = Areas.area_name(_area)
			"keep":
				theme = CAVERN_THEME.duplicate()
				theme.display_name = Areas.area_name(_area)
			"infirmary", "temple", "past", "past_ward":
				theme = CITY_THEME.duplicate()
				theme.display_name = Areas.area_name(_area)
			"past_cellars":  # the under-streets: cellars and cisterns (borrowed looks, 2026-12-02)
				theme = JAIL_THEME.duplicate()
				theme.display_name = Areas.area_name(_area)
	environment_theme = theme
	_apply_area_atmosphere()
	_refresh_place_ambience()


func _apply_area_atmosphere() -> void:
	if _in_combat or _tactical and _tactical.active: return
	var env: Environment = get_world_3d().environment
	if env == null: return
	var lit: bool = _party_state != null and _party_state.effective_light_band() > Supplies.Light.OUT
	var rift: bool = _area == "cavern" and not use_debug_layout and lit
	var shelter: bool = _map != null and _map.marks.has("rest_approach")
	env.ambient_light_color = Color("8dabb8") if rift else (Color("6d776d") if shelter else Color("1a2424"))
	env.ambient_light_energy = .10 if rift else (.16 if shelter else .4)
	env.fog_density = .02 if rift or shelter else .08


func _refresh_place_ambience() -> void:
	if _ambience_player == null:
		return
	# Every place's bed is foley now (#217's field ambience): Effects.
	_ambience_player.bus = "Effects"
	var stream: AudioStream = Sounds.LOOPS["outskirts"] if _area == "cavern" and not use_debug_layout and not _camp_state.queen_defeated else environment_theme.ambience
	if _ambience_player.stream != stream:
		_ambience_player.stop()
		_ambience_player.stream = stream
	if stream and not _ambience_player.playing:
		_ambience_player.play()


## Signs of the fortress: marks and drums on its outskirts, the gate below.
func _fortress_signs(depth: int) -> void:
	if use_debug_layout or _camp_state.queen_defeated:
		return
	if _area == "cavern":
		_show_message("Goblin marks daubed on the rock. Somewhere below: drums.")
	elif _area == "fortress":
		_show_message("Worked stone and timber: the goblin fortress." if _camp_state.gate_broken
				else "Worked stone and timber: the goblin fortress. The King's hall lies beyond a barred gate.")


func _gate_fight() -> void:
	_fight_kind = "gate"
	var types: Array[EnemyType] = []
	types.assign(GATE_FIGHT)
	_start_combat(_party.cell, types)


## The gate's guards are beaten: it stays broken for good, whatever the day.
## Nerves steadied when the gate falls (balance report, owner 2026-10-19).
const GATE_RELIEF := 15.0


func _break_gates() -> void:
	_camp_state.gate_broken = true
	for hero: Companion in _party_state.living_members():
		hero.change_strain(-GATE_RELIEF, true)  # courage rises as the gate splinters
	for gate in _map.marks.get("gates", []):
		_map.doors[gate] = DungeonMap.Door.OPEN
	_build_level()
	Sounds.play(self, "gate", -6.0)
	_show_message("The gate splinters. The way to the King's hall is open.")
	_save_now()


func _queen_fight(cell: Vector2i) -> void:
	_fight_kind = "queen"
	_combat.no_retreat = true
	var types: Array[EnemyType] = []
	types.assign(QUEEN_FIGHT)
	_start_combat(cell, types)


# --- Hearing them first (#73, owner 2026-10-25) --------------------------

## How often an ordinary fight is heard before it notices the party - only
## with a Scout's Sharp ears (owner playtest, 2026-10-25: too often for
## everyone, and too much to learn early on).
const HEAR_FIRST_CHANCE := 0.4
## Striking first goes wrong this often: they hear you and move first.
const STRIKE_FIRST_FAILS := 0.25
## Slip past (a Scout's talent): odds, and what the creeping costs.
const SLIP_CHANCE := 0.75
const SLIP_PER_EXTRA_HERO := 0.1
const SLIP_LOW_LIGHT := 0.1
const SLIP_TIME := 2
const SLIP_STRAIN := 4.0

## Whether an ordinary fight's room is heard first. Rolled once per fight.
## Not lairs, quest fights, the opening or set fights.
func _hears_first(fight_cell: Vector2i) -> bool:
	if _in_opening or _fight_kind != "" or _map.lairs.has(fight_cell) or (_map.fight_groups.has(fight_cell) and not _map.heard.has(fight_cell)):
		return false
	if _map.alarmed:
		return false  # a bell rang: they're listening for you (#94)
	var pathfinders: bool = _party_state.pathfinders()  # hear every fight first (#305)
	if not pathfinders and not _party_state.living_members().any(func(h: Companion): return h.has_talent("sharp_ears")):
		return false
	if not _map.heard.has(fight_cell):
		_map.heard[fight_cell] = pathfinders or _rng.randf() < HEAR_FIRST_CHANCE
	return _map.heard[fight_cell]


## They haven't noticed you: what's ahead, and what to do about it.
func _warn_ahead(fight_cell: Vector2i) -> void:
	if not _map.fight_groups.has(fight_cell):  # the same foes if you come back
		var group: Array[EnemyType] = []
		group.assign(encounter_pool(_groups_depth(), _party_state.living_members().size()).pick_random())
		_map.fight_groups[fight_cell] = group
	var group: Array = _map.fight_groups[fight_cell]
	var choices := [["Fight", _ambush_fight.bind(fight_cell, "")],
			["Strike first", _ambush_fight.bind(fight_cell, "strike")]]
	var scout := _slip_leader()
	if scout:
		choices.append(["Slip past (%d%%)" % roundi(_slip_chance() * 100), _slip_past.bind(fight_cell, scout)])
	if _party_state.supplies.count(BOTTLED_ECHO) > 0:
		choices.append(["Throw an echo", _echo_ahead.bind(fight_cell)])
	choices.append(["Back away", _step_back])
	_choose("Ahead, unaware of you: %s." % _group_words(group), choices)
	_tip("heard_first", "Sharp ears: your Scout heard them first. Strike first to act before them - though they may hear you coming - or back away and come back later. A seasoned Scout can learn to slip past.")


## A Bottled Echo thrown ahead at a heard group (2026-12-01): a roar from the
## dark sends them off for this trip, but the noise carries.
func _echo_ahead(fight_cell: Vector2i) -> void:
	_party_state.supplies.take(BOTTLED_ECHO)
	_map.triggered[fight_cell] = true
	Sounds.play(self, "brew_shatter", -5.0)
	var text := "The echo bursts in the dark ahead: a roar from nowhere. They scatter."
	if not _in_opening and wandering and _rng.randf() < 0.5 and _wanderers.stir():
		_hear_wanderers(text + " But something else heard it too.")
		return
	_show_message(text)


## Starts the heard fight: as usual, or striking first.
func _ambush_fight(fight_cell: Vector2i, how: String) -> void:
	if how == "strike":
		_strike_first()
	_map.enter(fight_cell)
	var fixed: Array[EnemyType] = []
	fixed.assign(_map.fight_groups.get(fight_cell, []))
	_start_combat(fight_cell, fixed)


## Striking first: usually you act before them, sometimes they hear you.
func _strike_first() -> void:
	if _rng.randf() < STRIKE_FIRST_FAILS:
		_next_opening = "foes"
		_show_message("A loose stone gives you away - they turn on you first!")
	else:
		_next_opening = "party"
		_show_message("You strike before they know you're there!")


## A standing Scout who has learned to slip past, or null.
func _slip_leader() -> Companion:
	for hero: Companion in _party_state.living_members():
		if hero.has_talent("slip_past"):
			return hero
	return null


func _slip_chance() -> float:
	var chance: float = SLIP_CHANCE - SLIP_PER_EXTRA_HERO * (_party_state.living_members().size() - 1)
	if _party_state.effective_light_band() <= Supplies.Light.DIM:
		chance += SLIP_LOW_LIGHT
	return clampf(chance, 0.2, 0.95)


## The Scout leads the party past, light hooded: time and nerves either
## way; unseen, the room is passed (no XP or loot); seen, they move first.
func _slip_past(fight_cell: Vector2i, scout: Companion) -> void:
	_party_state.advance_time(SLIP_TIME)
	for hero: Companion in _party_state.living_members():
		hero.change_strain(SLIP_STRAIN)
	if _rng.randf() < _slip_chance():
		_map.triggered[fight_cell] = true  # gone from here for this trip
		_show_message("%s leads the way, light hooded. You slip past unseen." % scout.display_name)
		return
	_next_opening = "foes"
	_show_message("Halfway past, something turns. They've seen you!")
	_map.enter(fight_cell)
	var fixed: Array[EnemyType] = []
	fixed.assign(_map.fight_groups.get(fight_cell, []))
	_start_combat(fight_cell, fixed)


## "two goblins and a goblin archer".
func _group_words(group: Array) -> String:
	var counts := {}
	var order: Array[String] = []
	for type in group:
		var name: String = type.display_name.to_lower()
		if not counts.has(name):
			order.append(name)
		counts[name] = counts.get(name, 0) + 1
	var parts: Array[String] = []
	for name in order:
		var n: int = counts[name]
		parts.append(_a(name) if n == 1 else "%s %ss" % [["", "one", "two", "three", "four"][mini(n, 4)], name])
	if parts.size() == 1:
		return parts[0]
	return ", ".join(parts.slice(0, parts.size() - 1)) + " and " + parts[-1]


## Into a mini-boss's lair (#145). A full party meets one more foe; one
## or two heroes face the rest as it is.
func _lair_fight(cell: Vector2i, lair: QuestPackage) -> void:
	_map.enter(cell)
	_fight_kind = "lair"
	var types: Array[EnemyType] = []
	types.assign(lair.fight)
	if _party_state.living_members().size() >= PartyState.MAX_MEMBERS:
		types.append_array(lair.full_party_extra)
	_start_combat(cell, types)


## A lair's hoard (#145): magic or rare gear for certain, and gold.
const LAIR_GOLD := 10
const LAIR_RARE_CHANCE := 0.25

func _lair_won() -> void:
	# Its hoard is a silver chest where it fell (chest_tiers.gd, owner 2026-11-22).
	if _drop_chest(_party.cell, "silver"):
		_show_message("The lair is quiet. Its hoard sits among the bones: a silver-bound chest.")
		return
	var prize: Equipment = GearModel.conceal(GearModel.random_find(_rng, _depth, 2 if _rng.randf() < LAIR_RARE_CHANCE else 1, _area))  # #192; read it later
	var gold := LAIR_GOLD + 5 * _depth
	_party_state.supplies.gold += gold
	_party_state.supplies.changed.emit()
	_found_gear(prize, "Its hoard: %s, and %d gold." % [_a(prize.display_name.to_lower()), gold])


## Declined the hall: back out the way she came.
func _step_back() -> void:
	if _cell_before != Vector2i(-1, -1) and _map.is_passable(_cell_before):
		_party.place(_map, _cell_before)


## The site is cleared (#44): a story beat, a bounty waiting at camp.
func _queen_defeated() -> void:
	_camp_state.queen_defeated = true
	preload("res://scripts/fortress_occupation.gd").set_victory(_level,true)
	Quests.set_stage(_camp_state, "queen_claim", Quests.Stage.RESOLVED)  # a side quest now (#122)
	_camp_state.contract = {}
	_save_now()
	_party.locked = true
	# His hoard holds something unique (#135).
	var owned: Array = _party_state.members.map(func(h): return h.trinket) + _party_state.supplies.gear
	var prize: Equipment = Trinkets.unique_reward(_rng, owned)
	if prize:
		if _party_state.supplies.has_room_for_gear():
			_party_state.supplies.gear.append(prize)
		else:
			_camp_state.stash.gear.append(prize)  # carried up for you
		_party_state.supplies.changed.emit()
	_drop_chest(_party.cell, "gold")  # and his own gilded chest (owner, 2026-11-22)
	# A big moment, but a side quest (#157): end by pointing deeper.
	var onward := "Whatever the commander is looking for lies further down. The way down continues." \
			if Quests.has_flag(_camp_state, "lower_gate", "seen") \
			else "But the commander didn't send you down here for him. Somewhere past the fortress, the way down continues."
	var hoard := "In his hoard: the %s. " % prize.display_name.to_lower() if prize else ""
	_results.show_brief("The Goblin King is dead",
			"His guards scatter into the dark and the drums fall silent. The camp will want to hear of this - and pay for it.\n" + hoard + onward,
			"Continue",preload("res://art/illustrations/fortress-king-v1/victory.png"))
	await _results.continue_pressed
	_results.visible = false
	_party.locked = false


## Small authored goblin occupation props in the existing outskirts rooms (#99).
func _add_outskirts_dressing() -> void:
	var scenes:= [
		preload("res://art/props/fortress-v1/palisade.tscn"),
		preload("res://art/props/fortress-v1/watch-post.tscn"),
		preload("res://art/dressing/goblin-camp-v1/goblin-mark.tscn"),
		preload("res://art/props/fortress-v1/trophies.tscn")]
	var placed := 0
	for y in _map.height:
		for x in _map.width:
			var cell := Vector2i(x, y)
			if placed >= 10 or _map.is_wall(cell) or not _map._is_room_cell(cell) or _map.content_at(cell) != DungeonMap.Content.NONE:
				continue
			if (x * 7 + y * 13) % 11 != 0:
				continue
			var art: Node3D=scenes[placed%scenes.size()].instantiate()
			art.position=_world_at(cell)+Vector3(.65,0,.65)
			art.rotation.y=-0.75*PI  # 3D pieces' fronts toward the room
			_level.add_child(art)
			placed+=1


## A decorative seat at the back of the existing hall; no new blocker.
## The fortress in 3D (#246, 2026-11-11): throne, palisades, watch post,
## brackets, walkway and cages, placed clear of the gates (fortress_dressing.gd).
func _add_fortress_dressing() -> void:
	FortressDressing.dress(_level, _map, _site_seed, CELL_SIZE, WALL_HEIGHT, _camp_state.gate_broken)
	preload("res://scripts/fortress_occupation.gd").hall(_level,_map,CELL_SIZE,_camp_state.queen_defeated)


## A foe that joins mid-fight (the queen's guards) appears beside the others.
func _place_extra_foe(foe) -> void:
	var forward := -_party.global_transform.basis.z
	var right := _party.global_transform.basis.x
	var node: Node3D = foe.type.scene.instantiate()  # the dark stage keeps the painted art
	node.position = _party.position + forward * CELL_SIZE * 1.0 + right * randf_range(-1.0, 1.0)
	if _fight_kind == "queen":
		# Reinforcements come in along the flanks, clear of the King's staff.
		var side := signf((node.position - _party.position).dot(right))
		node.position = _party.position + forward * 3.35 + right * side * 1.92
		BattleStage.dress_stage_foe(node, false)
	_dress_foe(node, foe.type)
	BattleStage.raise(node)
	_level.add_child(node)
	_clear_of_panel(node)
	foe.node = node


## Visions of the past and dreams (owner, 2026-10-20): `true` drains the
## whole screen to a cold blue, `false` brings back the present. For
## scripted memories and dreams; conversations with `vision` ticked do it
## themselves.
func set_vision(on: bool) -> void:
	if on:
		await _vision.enter(Settings.get_value("flashes"))
	else:
		await _vision.exit()


## The first story slice ends at the lower water gate (docs/first-slice-
## plan.md): a short card, then play carries on in the cave as before.
## Slice 2 (owner, 2026-10-26): the gate now opens a stair to floor 5.
func _slice_ending(cell := Vector2i(-1, -1)) -> void:
	Quests.set_flag(_camp_state, "lower_gate", "ending_shown")
	_party.locked = true
	_results.show_brief("The way down continues",
			"Below the fortress, the old channels run on into flooded galleries no map has charted. Beside the grate, worn steps go down into the dark water. Whatever the commander is looking for, it lies further down.

Report to the commander, or take the stair: the Drowned Galleries are floor 5.",
			"Continue", preload("res://art/illustrations/descent-v1/lower-gate-card.png"))
	await _results.continue_pressed
	_results.visible = false
	_party.locked = false
	if cell != Vector2i(-1, -1):
		_open_gate_stair(cell)


## The lower water gate becomes the way down (later days: gate_stair.tres).
func _open_gate_stair(cell: Vector2i) -> void:
	_map.contents[cell] = DungeonMap.Content.STAIRS_DOWN
	_map.events.erase(cell)
	_map.solid.erase(cell)
	_map.triggered.erase(cell)
	if _area == "fortress":
		_record_lower_gate_stair(_map)
		_map.marks.get_or_add("exit_names",{})[cell] = Areas.area_name("galleries")
	_build_level()
	_minimap.queue_redraw()
	_full_map_view.queue_redraw()


## The water gate's same-day stair is the completed site's replacement,
## not a missing new quest site. Also repairs old saves with that stair.
func _record_lower_gate_stair(map) -> void:
	if not Quests.has_flag(_camp_state,"lower_gate","seen") or "lower_gate" not in map.packages or "gate_stair" in map.packages: return
	var sides: Dictionary=map.marks.get("exits",{})
	for c: Vector2i in map.contents:
		if map.content_at(c)!=DungeonMap.Content.STAIRS_DOWN or sides.has(c):continue
		map.packages.append("gate_stair")
		var sites: Dictionary=map.marks.get_or_add("sites",{})
		sites["gate_stair"]=sites.get("lower_gate",Rect2i(c-Vector2i.ONE,Vector2i(3,3)))
		return


# --- The Drowned Galleries (floor 5, slice 2; galleries.gd) ---------------

var _deep_themes := {}  # depth -> the galleries' or the reservoir's look
var _wait_button: Button

## The deepest floor the story has opened.
func _deepest_open() -> int:
	if Quests.has_flag(_camp_state, "dry_passage", "opened"):
		return Galleries.RESERVOIR
	return Galleries.DEPTH if Quests.has_flag(_camp_state, "lower_gate", "seen") else floors_in_site


## Wading through deep water: time, nerves, and a guttering torch.
func _wade(cell: Vector2i) -> void:
	if _map == null or not _map.is_water(cell) or _in_opening:
		return
	Sounds.play(self, "wade", FOOTSTEP_VOLUME_DB, 0.035)
	var share: float = Challenges.wade_share(_party_state)  # a Scout finds the shallows (#305)
	_party_state.advance_time(floori(Galleries.WADE_TIME * share))
	for hero: Companion in _party_state.living_members():
		hero.change_strain(Galleries.WADE_STRAIN * share)
	if _party_state.supplies.source == Supplies.Source.TORCH:
		_party_state.supplies.burn(Galleries.WADE_TORCH_SOAK)
	_tip("wading", "Deep water: wading costs time and nerves, and a torch gutters and burns down faster. A lantern rides above it.")


## The main sluice is open: the galleries drain, today and for good.
## On floor 5 the sluice becomes the stair to floor 6; on floor 6 the
## flow gate ends slice 2. `cell`: where the wheel or gate was turned.
func _drain_galleries(cell := Vector2i(-1, -1)) -> void:
	Sounds.play(self, "drain", -6.0, 0.0)
	_map.water.clear()
	var reservoir := _area == "reservoir"
	if not reservoir:
		Quests.set_stage(_camp_state, "reservoir", Quests.Stage.ACTIVE)
		if cell != Vector2i(-1, -1):
			_open_gate_stair(cell)  # the stair down where the wheel was
	_build_level()
	_minimap.queue_redraw()
	_show_message("The reservoir pours away." if reservoir else "The water falls away. The galleries are dry.")
	var quest := "reservoir" if reservoir else "dry_passage"
	if Quests.has_flag(_camp_state, quest, "ending_shown"):
		return
	Quests.set_flag(_camp_state, quest, "ending_shown")
	_save_now()
	_party.locked = true
	if reservoir:
		_results.show_brief("The reservoir falls",
				"The black water pours away for an hour or more. When it is done, the floor of the reservoir lies bare and glistening, and in the middle of it a shaft goes down, carved, ringed with the same old stonework - down toward the slow beat you can still feel in your teeth.

This is as far as the mine goes for now. The commander will want to hear of this.",
				"Continue", preload("res://art/illustrations/descent-v1/reservoir-ending.png"))
	else:
		_results.show_brief("The galleries drain",
				"All through the galleries, the water drains away down channels cut for it long ago. Where the wheel turned, a stair of black stone goes down toward the sound of a great weight of water, moving in the dark.

The Black Reservoir, floor 6, is open.",
				"Continue", preload("res://art/illustrations/descent-v1/galleries-drained-card.png"))
	await _results.continue_pressed
	_results.visible = false
	_party.locked = false


## The wounded keeper reads the map (floor 5), with her own portrait (#166).
func _keeper_talk() -> void:
	Quests.set_flag(_camp_state, "keeper", "heard")
	_party.locked = true
	var lead: Companion = _party_state.living_members()[0] if not _party_state.living_members().is_empty() else _party_state.members[0]
	await _conversation.play(Story.conversation("keeper_talk"), lead, _camp_state, _party_state.members)
	_party.locked = false


## The old stonework (floor 6): the first vision, in the blue tint.
func _stonework_vision() -> void:
	Quests.set_flag(_camp_state, "reservoir", "vision_shown")
	_party.locked = true
	var lead: Companion = _party_state.living_members()[0] if not _party_state.living_members().is_empty() else _party_state.members[0]
	await _conversation.play(Story.conversation("vision_stonework"), lead, _camp_state, _party_state.members)
	_party.locked = false
	_save_now()


## Optional legacy presentation adjustments; new art has its own native scale.
func _dress_foe(node: Node3D, type: EnemyType) -> void:
	if FoeView.is_model(node):
		# A 3D model (#251) is made to size: no sprite scale or tint.
		FoeView.set_motion(node, Settings.get_value("flashes"))
		return
	node.scale *= type.sprite_scale
	var sprite := node.get_node_or_null("Sprite")
	if sprite and type.tint != Color.WHITE:
		sprite.modulate = type.tint


## A new camp day (#40): the cave re-randomizes - new layouts, fresh enemies.
func _on_camp_day_passed(day: int) -> void:
	_site_seed = _first_seed + (day - 1) * DAY_SEED_STEP
	_floors.clear()


## Stands the enemies in front of the party, spread across the corridor.
func _place_foes(foes: Array, isolate_stage := false) -> void:
	var forward := -_party.global_transform.basis.z
	var right := _party.global_transform.basis.x
	# The battle stage hides the cave, so enemies always take the same spots,
	# whatever the walls (walls can't hide or clip them: BattleStage.raise).
	var ahead_open := true
	var distance := CELL_SIZE * 1.2
	var spread := {1: [0.0], 2: [-0.5, 0.5], 3: [-0.85, 0.0, 0.85], 4: [-1.05, -0.35, 0.35, 1.05]}
	# Front and back rows (#72): spread across the corridor together (so
	# their tags don't overlap), with the back row a little further off.
	var ordered: Array = foes.filter(func(f): return not f.in_back()) + foes.filter(func(f): return f.in_back())
	var offsets: Array = spread.get(ordered.size(), [0.0])
	var king_stage := _fight_kind == "queen"
	var guard_side := -1.0
	for i in ordered.size():
		var foe = ordered[i]
		var depth := distance + (CELL_SIZE * 0.5 if foe.in_back() and ahead_open else 0.0)
		# The captain's lair stays on the dark stage. Use its model there so
		# the horn and cleaver poses are visible in the captain's own encounter.
		var art: PackedScene = foe.type.view_scene() if _fight_kind == "lair" and foe.type == CAPTAIN else foe.type.scene
		var node: Node3D = art.instantiate()
		node.position = _party.position + forward * depth + right * offsets[mini(i, offsets.size() - 1)]
		if king_stage:
			var is_king: bool = foe.type == QUEEN
			if is_king:
				node.position = _party.position + forward * 3.05
			else:
				node.position = _party.position + forward * 2.65 + right * guard_side * 1.47
				guard_side *= -1.0
		if isolate_stage:
			BattleStage.dress_stage_foe(node, FoeView.is_model(node))
		_dress_foe(node, foe.type)
		if foe.elite != "":
			_mark_elite(node)
		BattleStage.raise(node)
		_level.add_child(node)
		FoeView.raise_model(node)  # a model draws over the fog too (#251)
		FoeView.face(node, _party.global_position)
		_clear_of_panel(node)
		foe.node = node


## An elite (#140) stands a little larger, with a hot rim of colour.
func _mark_elite(node: Node3D) -> void:
	node.scale *= 1.1  # a 3D model too; only sprites take the colour rim
	var sprite: SpriteBase3D = node.get_node_or_null("Sprite")
	if sprite:
		sprite.modulate = sprite.modulate * Color(1.25, 0.95, 0.85)


## Fights take place on a dark stage with no floor in view, so a foe whose
## feet would sit behind the action panel or the party's cards (a rat, a
## guard's shield) is lifted until it stands clear of them.
func _clear_of_panel(node: Node3D) -> void:
	var camera: Camera3D = _party.camera
	var screen_height: float = get_viewport().get_visible_rect().size.y
	# The panel's top, from its own size: it may not be laid out yet when
	# the first fight starts. 16 is the fight screen's margin.
	var line: float = screen_height - 16.0 - _combat._actions.get_combined_minimum_size().y - 8.0
	if FoeView.is_model(node):
		# A 3D model keeps its feet on the floor (#251): instead of lifting
		# it, step it back until its feet show above the panel.
		var away := -camera.global_transform.basis.z
		away.y = 0.0
		away = away.normalized()
		for step in 8:
			if camera.is_position_behind(node.global_position) or camera.unproject_position(node.global_position).y <= line:
				return
			node.global_position += away * 0.35
		return
	for attempt in 2:  # the second pass corrects for perspective
		var lowest := -INF
		var distance := 0.0
		var sprites: Array = node.find_children("*", "SpriteBase3D", true, false)
		if node is SpriteBase3D:
			sprites.append(node)
		for sprite: SpriteBase3D in sprites:
			var box := sprite.get_aabb()
			var foot: Vector3 = sprite.global_transform * Vector3(box.get_center().x, box.position.y, 0.0)
			if camera.is_position_behind(foot):
				continue
			var y := camera.unproject_position(foot).y
			if y > lowest:
				lowest = y
				distance = (foot - camera.global_position).dot(-camera.global_transform.basis.z)
		if lowest <= line or distance <= 0.0:
			return
		var metres_per_pixel := 2.0 * distance * tan(deg_to_rad(camera.fov) / 2.0) / screen_height
		node.position.y += (lowest - line) * metres_per_pixel


## Retreat (trial): bolt to a random spot a few steps away, losing time
## (and so lantern oil) on the way.
# --- Wandering monsters (owner, 2026-10-26; scripts/wanderers.gd) -------

const WANDER_SOUNDS := [
	"Claws scrape somewhere behind you.",
	"Something shuffles in the dark, coming closer.",
	"Far off, stones click. Then again, nearer.",
	"A low chittering, from the way you came.",
]

## Each step: wanderers heard, or arriving. True when they've arrived (a
## fight, or the Scout's choice, has begun).
func _wander_step(cell: Vector2i) -> bool:
	if _in_opening or _in_combat or not wandering:
		return false
	var clear: bool = _map.content_at(cell) == DungeonMap.Content.NONE and not _map.encounter_zones.has(cell)
	if _smelt_blood():
		return false
	match _wanderers.step(_party_state.time_elapsed, _rng, clear):
		"stir":
			var index := Sounds.warning_index()
			_hear_wanderers(WANDER_SOUNDS[index], index)
		"arrive":
			_wanderers_arrive(cell)
			return true
	return false


## The Court's Undercroft (owner, 2026-12-02): while anyone bleeds openly, the
## vampires may catch the scent and come. True when they've been heard.
const BLOOD_SCENT := 0.06  # a step
func _smelt_blood() -> bool:
	if _area != "undercroft" or not _party_state.living_members().any(func(h: Companion): return h.smells_of_blood()):
		return false
	if _rng.randf() >= BLOOD_SCENT or not _wanderers.stir():
		return false
	_hear_wanderers("Somewhere in the dark, something draws a long breath through its nose. It has smelt your blood.")
	_tip("blood_scent", "The Court's vampires smell open wounds. Bind bleeding with a dressing or Mend, or hold it shut with gravewax, and they lose the scent.")
	return true


func _hear_wanderers(sound: String, sound_index := -1) -> void:
	var index := Sounds.warning_index() if sound_index < 0 else sound_index
	Sounds.play(self, Sounds.WANDER_KEYS[index], -12.0, 0.025)
	_show_message(sound)
	_tip("wanderers", "Linger on a floor and things come looking. When you hear them, make for the stairs or make ready. Deeper floors stir sooner.")


## A noisy event (falling stones, a rung bell): they're coming. `before`
## keeps the event's own message in front.
func _wanderers_stirred(before := "") -> void:
	if not _room_events.stirred:
		return
	_room_events.stirred = false
	if not _in_opening and wandering and _wanderers.stir():
		_hear_wanderers(before + "Something out there heard that.")


## They've found the party: a Scout with sharp ears may hear them first.
func _wanderers_arrive(cell: Vector2i) -> void:
	if _map_fights_active():
		_spawn_wanderer()  # they come looking across the map (#171)
		return
	var group: Array[EnemyType] = []
	group.assign(encounter_pool(_groups_depth(), _party_state.living_members().size()).pick_random())
	var hears: bool = not _map.alarmed and _party_state.living_members().any(func(h: Companion): return h.has_talent("sharp_ears"))
	if hears and _rng.randf() < HEAR_FIRST_CHANCE:
		var choices := [["Fight", _wander_fight.bind(cell, group, "")],
				["Strike first", _wander_fight.bind(cell, group, "strike")]]
		var scout := _slip_leader()
		if scout:
			choices.append(["Slip past (%d%%)" % roundi(_slip_chance() * 100), _wander_slip.bind(cell, group, scout)])
		_choose("Wanderers, not yet aware of you: %s." % _group_words(group), choices)
		return
	_wander_fight(cell, group, "")


## A wandering group: the floor's usual foes, never elites.
func _wander_fight(cell: Vector2i, group: Array, how: String) -> void:
	if how == "strike":
		_strike_first()
	elif _party_state.effective_light_band() == Supplies.Light.OUT:
		_next_opening = "foes"
		_show_message("In the dark, they find you first.")
	var types: Array[EnemyType] = []
	types.assign(group)
	_fight_kind = "wander"
	_start_combat(cell, types)


func _wander_slip(cell: Vector2i, group: Array, scout: Companion) -> void:
	_party_state.advance_time(SLIP_TIME)
	for hero: Companion in _party_state.living_members():
		hero.change_strain(SLIP_STRAIN)
	if _rng.randf() < _slip_chance():
		_show_message("%s draws everyone into the shadows. They pass by." % scout.display_name)
		return
	_next_opening = "foes"
	_show_message("One of them stops, and sniffs. They've found you!")
	var types: Array[EnemyType] = []
	types.assign(group)
	_fight_kind = "wander"
	_start_combat(cell, types)


func _flee_from(cell: Vector2i) -> void:
	var distances: Dictionary = _map.walking_distances(cell)
	var options: Array[Vector2i] = []
	for c in distances:
		var in_range: bool = distances[c] >= RETREAT_DISTANCE.x and distances[c] <= RETREAT_DISTANCE.y
		# Somewhere empty, and not back inside the fight's room.
		if in_range and _map.content_at(c) == DungeonMap.Content.NONE and not _map.encounter_zones.has(c):
			options.append(c)
	if options.is_empty():
		for c in distances:
			if c != cell and _map.content_at(c) == DungeonMap.Content.NONE and not _map.encounter_zones.has(c):
				options.append(c)
	if options.is_empty():
		return
	_party_state.advance_time(CombatState.RETREAT_TIME)
	_party.place(_map, options.pick_random())
	_show_message("You flee blindly into the dark, and lose your way.")


var _strain_states := {}  # Companion -> last strain state, to announce changes
var _standing := {}  # Companion -> was standing, to notice a fall (#118)
var _hunger_states := {}  # Companion -> 0 fed, 1 hungry, 2 starving (#64)


## Strain (#12): announce state changes and let panic take over some moves.
func _on_party_state_changed(announce := true) -> void:
	_party_state.update_capacity()  # a limp, dressed or not, changes the pack (#104)
	_update_wound_dim()
	# A friend falls: someone still standing cries out (#118).
	for member: Companion in _party_state.members:
		var up := member.is_alive()
		if announce and not _in_opening and _standing.get(member, up) and not up:
			var others: Array[Companion] = _party_state.living_members()
			if not others.is_empty():
				_say("ally_down", true, false, others.pick_random(), {"fallen": member.display_name})
		_standing[member] = up
	for member: Companion in _party_state.living_members():
		if not member.changed.is_connected(_on_party_state_changed):
			member.changed.connect(_on_party_state_changed)  # e.g. strain from a trap
		var state := member.strain_state()
		var before: int = _strain_states.get(member, state)
		_strain_states[member] = state
		var hunger := 0 if not member.is_hungry() else (2 if member.hunger >= StrainRules.STARVING_AFTER else 1)
		var hunger_before: int = _hunger_states.get(member, hunger)
		_hunger_states[member] = hunger
		if not announce:
			continue
		# Worse nerves or a growing hunger: the card shows it (#64).
		var card = _card_for(member)
		if state > before:
			if card:
				card.alert(PartyCard.NERVES_ICON, PartyCard.STRAIN_BORDERS[state])
			if state == StrainRules.State.PANICKING and not _in_opening:
				_say("panic", true, false, member)
			elif state == StrainRules.State.SHAKEN and not _in_opening:
				_say("shaken", false, true, member)
		if hunger > hunger_before and card:
			card.alert(PartyCard.RATION.icon, Color("e0542f") if hunger == 2 else Color.WHITE)
		# First time each gets worse, say what it does and what helps (#64).
		if state > before and state >= StrainRules.State.UNEASY:
			_tip("nerves", "%s's nerves are fraying: see the card's border and icon. Shaken heroes fight worse, and panicking ones may bolt. Light, food and rest calm them. %s a card to read what's wrong." % [member.display_name, "Tap" if _is_touch() else "Click"])
		if hunger > hunger_before:
			_tip("hunger", "%s is hungry, so their nerves fray faster. Eat a ration from the pack." % member.display_name)
		var hurt: Array = member.injuries.filter(func(i): return i not in member.dressed)
		if not hurt.is_empty():
			_tip("injury", "%s has a %s. %s %s their card to read it again." % [member.display_name, hurt[0].display_name.to_lower(), hurt[0].description, "Tap" if _is_touch() else "Click"])
		if member.is_cursed() or member.cursed_gear():
			_tip("cursed", "Cursed: %s can't take it off. Holy water lifts a curse, or the priest at camp can, for %dg." % [member.display_name, CampState.LIFT_BANE_PRICE])
		if member.boons.any(func(b): return b["boon"].bane):
			_tip("bane", "A bane weighs on %s for a few fights; their card shows it. Holy water or the camp's priest lifts it." % member.display_name)
		elif not member.boons.is_empty():
			_tip("boon", "A blessing on %s for a few fights; their card shows it. It fades as the fights go by." % member.display_name)
	# No random bolting during the opening: panic shows, but the controls
	# tutorial shouldn't fight the player (#30).
	var panicking: bool = _party_state.panicking_member() != null and not _in_opening
	_party.panic_chance = StrainRules.PANIC_BOLT_CHANCE if panicking else 0.0
	# Badly hurt: say so once per expedition (not during fights).
	for member: Companion in _party_state.living_members():
		if announce and not _in_combat and member.health * 4 <= member.effective_max_health():
			_say("hurt", false, true, member)
	# Falling outside a fight (a trap, a bad drink) ends the expedition too.
	if announce and _party_state.living_members().is_empty() and not _in_combat and not _ending:
		_end_expedition.call_deferred(Expedition.Ending.WIPED)


func _card_for(hero: Companion):
	for card in _cards:
		if card.companion == hero:
			return card
	return null


func _on_party_panicked() -> void:
	var who: Companion = _party_state.panicking_member()
	_show_message("%s panics and bolts!" % (who.display_name if who else "Someone"))
	# Something has to show what happened (owner, 2026-11-23): a racing
	# heart and a blink of the eyes while the party wheels round.
	_heart_player.pitch_scale = 1.25
	for i in 4:
		get_tree().create_timer(i * 0.22).timeout.connect(_heart_player.play)
	if not screen_flashes or not Settings.get_value("flashes"):
		return
	if _panic_blink == null:
		_panic_blink = ColorRect.new()
		_panic_blink.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_panic_blink.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_panic_blink.color = Color(0, 0, 0, 0)
		_wound_overlay.add_sibling(_panic_blink)
	var blink := create_tween()
	blink.tween_property(_panic_blink, "color:a", 0.85, 0.08)
	blink.tween_property(_panic_blink, "color:a", 0.0, 0.3)


# --- Opening escape (#30) -------------------------------------------------

## The title's "Skip the tutorial" (owner, 2026-11-21): the hero is out of
## the cave with the fallen companion's weapon, meets the commander, and
## the story goes on at camp exactly as after the escape.
func _skip_opening() -> void:
	var hero: Companion = _party_state.members[0]
	var weapon: Equipment = hero.companion_weapon if hero.companion_weapon else IRON_SWORD
	hero.weapon = GearModel.ensure_instance(weapon.duplicate())
	hero.refresh_stats()
	hero.health = hero.effective_max_health()
	# Out of the escape with torches only, as the opening leaves you: the
	# lantern is bought later (owner, 2026-11-22).
	_party_state.supplies.has_lantern = false
	_party_state.supplies.source = Supplies.Source.NONE
	_party_state.supplies.changed.emit()
	_in_opening = true  # so the camp stop below restocks and ends the opening
	_ending = true
	_party.locked = true
	_minimap.visible = false
	await _conversation.play(COMMANDER_FIRST, hero, _camp_state, _party_state.members)
	_start_new_expedition()


func _begin_opening() -> void:
	_in_opening = true
	_opening = OpeningGenerator.generate(_site_seed)
	var hero: Companion = _party_state.members[0]
	# Hurt, bleeding and filthy, but panic is held back until later (#56, #69).
	hero.health = roundi(hero.effective_max_health() * OPENING_START_HEALTH / 20.0)  # half, as Mara's 10/20
	_starting_weapon = hero.weapon
	_opening_weapon = hero.companion_weapon if hero.companion_weapon else IRON_SWORD
	hero.strain = OPENING_START_STRAIN
	hero.strain_locked = true
	hero.min_health = OPENING_MIN_HEALTH
	hero.appearance = ["blood", "dirt"]
	hero.bleeding = true
	hero.emit_changed()  # redraw the card with the overlays
	_refresh_cards()  # just Mara: no empty slots during the escape
	_party.move_time = OPENING_MOVE_TIME
	_party.turn_time = OPENING_TURN_TIME
	_next_fight_at = NEVER  # fights wait until she's through the second web
	# No lantern: the fire lights the room; torches must be found (#59).
	# The torch doesn't burn down here; she loses it by tripping (#69).
	_party_state.supplies.has_lantern = false
	_party_state.supplies.source = Supplies.Source.NONE
	_party_state.supplies.torch_burns = false
	_party_state.supplies.changed.emit()
	_update_lantern()
	_party.step_check = _opening_step_check
	if not _party.refused.is_connected(_on_step_refused):
		_party.refused.connect(_on_step_refused)
		_party_state.supplies.torch_burnt_out.connect(_on_torch_burnt_out)
		_combat.enemy_acted.connect(_on_combat_enemy_acted)
		_combat.hero_acted.connect(_on_combat_hero_acted)
		_party_state.changed.connect(_refresh_tutorial_hint)
	_minimap.visible = false  # no map during the escape
	_on_party_state_changed(false)
	_go_to_floor(OPENING_DEPTH, Arrival.OPENING)
	for i in OPENING_BODY_EVENTS.size():
		var body: Vector2i = _opening_body_cells()[i]
		_map.contents[body] = DungeonMap.Content.CHEST  # searchable, via its event
		var body_event: RoomEvent = OPENING_BODY_EVENTS[i]
		if body_event.choices[0].outcomes[0].gear.has(IRON_SWORD):
			# This hero's own fitting weapon instead of the shared sword.
			body_event = body_event.duplicate(true)
			var gear: Array[Equipment] = [_opening_weapon]
			body_event.choices[0].outcomes[0].gear = gear
		_map.events[body] = body_event
		_map.solid[body] = true  # searched from beside, not stood on (#69)
	_map.solid[_opening_fire_cell()] = true
	# Wake facing down the room toward the way out, the bodies in view.
	_party.facing = 1
	_party.rotation.y = -PI / 2.0
	_party.moved.emit(_party.cell, _party.facing)
	_wake_up()


## Eyes open slowly and the head lifts from the floor; then the bodies are
## in view and the line about them appears. She keeps blinking a while
## after she's up (#69).
func _wake_up() -> void:
	_party.locked = true
	_party.camera.rotation.x = deg_to_rad(WAKE_PITCH_DEGREES)
	_set_eyelids(0.0)
	_eyelids.visible = true
	var lids := create_tween()
	lids.tween_interval(1.0)
	lids.tween_method(_set_eyelids, 0.0, 0.35, 0.8)
	lids.tween_method(_set_eyelids, 0.35, 0.0, 0.35)
	lids.tween_interval(0.6)
	lids.tween_callback(_say.bind("wake", true))
	lids.tween_method(_set_eyelids, 0.0, 0.7, 0.9)
	lids.tween_method(_set_eyelids, 0.7, 0.15, 0.3)
	lids.tween_method(_set_eyelids, 0.15, 0.85, 1.1)
	var look := create_tween()
	look.tween_interval(2.2)
	look.tween_property(_party.camera, "rotation:x", 0.0, 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await look.finished
	_party.locked = false
	_show_message(opening_message)
	_update_hints("start")
	# Still dazed: a few heavy blinks while she finds her feet.
	var blinks := create_tween()
	for gap in [0.5, 1.1, 1.6]:
		blinks.tween_interval(gap)
		blinks.tween_method(_set_eyelids, 0.85, 0.0, 0.18)
		blinks.tween_interval(0.12)
		blinks.tween_method(_set_eyelids, 0.0, 0.9, 0.35)
	blinks.tween_method(_set_eyelids, 0.9, 1.0, 0.6)
	blinks.tween_callback(func(): _eyelids.visible = false)
	await get_tree().create_timer(2.6).timeout
	_say("bodies", true, true)


## 0 = eyes shut, 1 = wide open.
func _set_eyelids(open: float) -> void:
	var cover := (1.0 - open) * 0.5
	_eyelid_top.anchor_bottom = cover
	_eyelid_bottom.anchor_top = 1.0 - cover


func _end_opening() -> void:
	if not _in_opening:
		return
	_in_opening = false
	for hero: Companion in _party_state.members:
		hero.min_health = 0
		hero.strain_locked = false
		hero.bleeding = false
		hero.emit_changed()
	_party.move_time = Party.MOVE_TIME
	_party.turn_time = Party.TURN_TIME
	_party.step_check = Callable()
	_party_state.supplies.torch_burns = true
	_minimap.visible = true
	_show_hint("")
	_refresh_cards()


## Bleeding: a point of health every few steps until daylight appears.
func _on_opening_step(_cell: Vector2i) -> void:
	if not _in_opening:
		return
	_steps_taken += 1
	_bleed_clock += _party_state.step_time()
	var hero: Companion = _party_state.members[0]
	if _bleed_clock >= BLEED_EVERY and hero.bleeding:
		_bleed_clock = 0
		hero.change_health(-1)
		_bleed_pulse(hero)
		_say("bleeding", true, true)
	# Explain the bleeding once nothing more pressing is on screen.
	if not _hints_done.has("bleeding") and _said.has("bleeding") and _hint in ["", "turn"]:
		_show_hint("Bleeding: %s loses health with every step. Find a way out." % hero.display_name, "bleeding", "ok")
	if _steps_taken == _trip_at:
		_trip()
	# Lost and hurrying: now and then at a junction, and once to find the exit.
	if _opening_fights_done >= 1:
		_say("find_exit", false, true)
	if _steps_taken - _last_lost_remark >= LOST_REMARK_EVERY and _open_ways(_party.cell) >= 3:
		_last_lost_remark = _steps_taken
		_say("explore" if _web2_at < 0 else "lost")
	_check_opening_exit()


## One point lost to bleeding (#71): the edges flash red and her heart
## thumps, harder and faster the weaker she is. The first is the strongest
## of the early ones, to go with the bleeding card.
func _bleed_pulse(hero: Companion) -> void:
	_bleed_ticks += 1
	var weakness := 1.0 - clampf(float(hero.health) / hero.effective_max_health(), 0.0, 1.0)
	var beats := 2 + roundi(weakness * 3.0)
	var gap := lerpf(0.8, 0.4, weakness)
	_heart_player.pitch_scale = lerpf(1.0, 1.15, weakness)
	for i in beats:
		get_tree().create_timer(i * gap).timeout.connect(_heart_player.play)
	if not screen_flashes or not Settings.get_value("flashes"):
		return
	var peak := lerpf(0.45, 0.85, weakness)
	if _bleed_ticks == 1:
		peak = maxf(peak, 0.75)
	if _wound_tween:
		_wound_tween.kill()
	_wound_tween = create_tween()
	_wound_tween.tween_method(_set_wound_flash, 0.0, peak, 0.07)
	_wound_tween.tween_method(_set_wound_flash, peak, 0.0, lerpf(0.45, 0.9, weakness))


func _set_wound_flash(amount: float) -> void:
	_wound_overlay.material.set_shader_parameter("flash", amount)


## Badly hurt and bleeding: the edges stay dark between ticks, closing in
## as health falls below half (#71). Clears when the bleeding stops.
func _update_wound_dim() -> void:
	if _wound_overlay == null:
		return
	var dim := 0.0
	var living: Array[Companion] = _party_state.living_members()
	if screen_flashes and Settings.get_value("flashes") and not living.is_empty() and living[0].bleeding:
		var fraction := float(living[0].health) / living[0].effective_max_health()
		dim = clampf((0.5 - fraction) / 0.5, 0.0, 1.0) * 0.55
	_wound_overlay.material.set_shader_parameter("dim", dim)


func _open_ways(cell: Vector2i) -> int:
	return Party.DIRECTIONS.filter(func(d): return _map.is_passable(cell + d)).size()


## Through the second web: from here on the fights come (#69).
func _on_opening_web_torn(cell: Vector2i) -> void:
	if not _in_opening or cell != _opening["web2"] or _web2_at >= 0:
		return
	_web2_at = _steps_taken
	_next_fight_at = _steps_taken + OPENING_FIRST_FIGHT_AFTER
	_say("web2", true)


func _on_opening_fight_won() -> void:
	_opening_fights_done += 1
	match _opening_fights_done:
		1:  # a chest turns up, with her first healing (#69)
			_next_fight_at = _steps_taken + OPENING_SECOND_FIGHT_AFTER
			_place_opening_chest()
		2:  # she trips soon after, and the torch goes out
			_next_fight_at = NEVER
			_trip_at = _steps_taken + OPENING_TRIP_AFTER
		_:
			_last_fight_step = _steps_taken


## Once all three fights are over and she's weak enough, daylight opens a
## few steps ahead (or anyway, if she's walked a very long way). The ways
## off the path to it close behind her, so it can't be avoided (#69).
func _check_opening_exit() -> void:
	if not _in_opening or _in_combat or _exit_cell != Vector2i(-1, -1):
		return
	var hero: Companion = _party_state.members[0]
	var fights_over := _opening_fights_done >= OPENING_FIGHTS.size()
	var can_leave := fights_over and (hero.health <= EXIT_HEALTH or _steps_taken - _last_fight_step >= OPENING_EXIT_AFTER_LAST_FIGHT)
	var walked_too_far := _web2_at >= 0 and _steps_taken - _web2_at >= OPENING_STEP_LIMIT
	if not can_leave and not walked_too_far:
		return
	_exit_cell = _pick_exit_cell()
	_map.contents[_exit_cell] = DungeonMap.Content.STAIRS_UP
	_seal_off_path(_map.walking_path(_party.cell, _exit_cell))
	hero.bleeding = false  # the cold air: she's past caring
	hero.emit_changed()
	_build_level()
	_show_message("Cold air on your face. Daylight, just ahead!")
	_update_hints("exit")
	_say("daylight", true)


## Walls up every side way off `path`, so it leads only to the daylight.
func _seal_off_path(path: Array[Vector2i]) -> void:
	var on_path := {}
	for cell in path:
		on_path[cell] = true
	for cell in path:
		for d in Party.DIRECTIONS:
			var side: Vector2i = cell + d
			if on_path.has(side) or _map.is_wall(side) or _map.solid.has(side):
				continue
			_map.set_symbol(side, "#")
			_map.contents.erase(side)


## A spot a few steps away, preferably ahead of her rather than behind.
func _pick_exit_cell() -> Vector2i:
	var behind: Vector2i = _party.cell - Party.DIRECTIONS[_party.facing]
	var room: Rect2i = _opening["room"]
	for avoid_behind in [true, false]:
		var distance := {_party.cell: 0}
		var queue: Array[Vector2i] = [_party.cell]
		var i := 0
		var options: Array[Vector2i] = []
		var farthest: Vector2i = _party.cell
		while i < queue.size():
			var c := queue[i]
			i += 1
			for d in Party.DIRECTIONS:
				var n: Vector2i = c + d
				if distance.has(n) or not _map.is_passable(n) or (avoid_behind and n == behind):
					continue
				distance[n] = distance[c] + 1
				if distance[n] > EXIT_DISTANCE.y:
					continue
				queue.append(n)
				if room.has_point(n) or _map.door_at(n) != DungeonMap.Door.NONE:
					continue
				if distance[n] >= EXIT_DISTANCE.x:
					options.append(n)
				if distance[n] > distance.get(farthest, 0):
					farthest = n
		if not options.is_empty():
			return options.pick_random()
		if avoid_behind == false and farthest != _party.cell:
			return farthest
	return _party.cell + Party.DIRECTIONS[_party.facing]


## After the first fight: a chest turns up (#69). If the wall right beside
## her can take a niche, it's cut there, in view; otherwise the chest sits
## in the nearest dead end ahead. Either way it never blocks a passage.
## The "A chest!" card comes when she first sees it.
func _place_opening_chest() -> void:
	var here: Vector2i = _party.cell
	var forward: Vector2i = Party.DIRECTIONS[_party.facing]
	var left: Vector2i = Party.DIRECTIONS[wrapi(_party.facing - 1, 0, 4)]
	var right: Vector2i = Party.DIRECTIONS[wrapi(_party.facing + 1, 0, 4)]
	var ahead := here + forward
	var cell := Vector2i(-1, -1)
	for c: Vector2i in [ahead, ahead + left, ahead + right, here + left, here + right]:
		if _can_be_niche(c):
			_map.set_symbol(c, ".")
			cell = c
			break
	if cell == Vector2i(-1, -1):
		cell = _nearest_dead_end(here, here - forward)
	if cell == Vector2i(-1, -1):
		return
	_map.contents[cell] = DungeonMap.Content.CHEST
	_map.solid[cell] = true
	_opening_chest_cell = cell
	_build_level()
	_check_chest_in_view()


## The closest dead end (one way in) from `from`, not going back through
## `behind` or through a web, and not the room. (-1, -1) if none.
func _nearest_dead_end(from: Vector2i, behind: Vector2i) -> Vector2i:
	var room: Rect2i = _opening["room"]
	for avoid_behind in [true, false]:
		var seen := {from: true}
		var queue: Array[Vector2i] = [from]
		var i := 0
		while i < queue.size():
			var c := queue[i]
			i += 1
			if c != from and not room.has_point(c) and _open_ways(c) == 1:
				return c
			for d in Party.DIRECTIONS:
				var n: Vector2i = c + d
				if seen.has(n) or not _map.is_passable(n) or _map.door_at(n) != DungeonMap.Door.NONE:
					continue
				if avoid_behind and n == behind:
					continue
				seen[n] = true
				queue.append(n)
	return Vector2i(-1, -1)


## Once the chest is in sight (straight ahead, or right beside her), Mara
## spots it and the card says how to open it.
func _check_chest_in_view() -> void:
	if not _in_opening or _opening_chest_cell == Vector2i(-1, -1) or _said.has("chest_seen"):
		return
	var cell: Vector2i = _party.cell
	var in_view := false
	for d in Party.DIRECTIONS:
		if cell + d == _opening_chest_cell:
			in_view = true
	for step in range(1, 5):
		var c: Vector2i = cell + Party.DIRECTIONS[_party.facing] * step
		if c == _opening_chest_cell:
			in_view = true
		if not _map.is_passable(c):
			break
	if not in_view:
		return
	_say("chest_seen", true, true)
	_show_hint("A chest! Walk into it to open it.", "chest_find")


## A buried wall cell touching exactly one floor cell: opening it makes a
## dead-end niche, never a new way through.
func _can_be_niche(cell: Vector2i) -> bool:
	if cell.x < 1 or cell.y < 1 or cell.x >= _map.width - 1 or cell.y >= _map.height - 1:
		return false
	if not _map.is_wall(cell) or _opening["room"].grow(1).has_point(cell):
		return false
	var floors := 0
	for d in Party.DIRECTIONS:
		if not _map.is_wall(cell + d):
			floors += 1
	return floors == 1


## Something found that didn't fit: kept aside to offer when the moment ends.
func _left_over(item, count: int) -> void:
	_overflow[item] = _overflow.get(item, 0) + count


## Offers whatever didn't fit, if anything, then forgets it.
func _offer_overflow() -> void:
	if _overflow.is_empty():
		return
	var finds := _overflow.duplicate()
	_overflow.clear()
	await _offer_no_room(finds)


## A container's finds (owner, 2026-11-22): its contents on the left, the
## pack on the right; take one, drag, or take all. What's left stays behind.
func _offer_finds(title: String, finds: Dictionary) -> void:
	_chest.open(title, finds, _party_state)
	_tip("container_take", "Point at a find to read it. Double-click (or Take) to take it, drag it into your pack, or press Take all. Whatever you leave stays behind.")
	await _chest.closed
	_chest.visible = false


## Finds that didn't fit (#133): shown like a chest beside the pack, so the
## player can leave something else instead. Whatever stays is left behind.
func _offer_no_room(finds: Dictionary) -> void:
	_chest.open("No room in your pack", finds, _party_state)
	_tip("pack_full", "Your pack is full. Select a stack in your pack, then choose Put back to make room, or close to leave these finds behind. A backpack adds space; a limp takes some away.")
	await _chest.closed
	_chest.visible = false


func _open_opening_chest(cell: Vector2i) -> void:
	_update_hints("chest_opened")
	_party.locked = true
	_chest.open("A battered chest", OPENING_CHEST, _party_state)
	Sounds.play(self, "chest")
	_say("chest", true)
	_show_hint("Double-click an item to take it, drag it into your pack, or press Take all.", "chest_take")
	await _chest.closed
	_chest.visible = false
	_party.locked = false
	if _chest.is_empty():
		_map.triggered[cell] = true
		_level_chest_open = true
		_build_level()
	if _hint == "chest_take":
		_finish_hint()
	_layout_hint()
	_refresh_tutorial_hint()


func _on_chest_took(_item, _quantity: int) -> void:
	_chest_looted = true
	if _chest.is_empty() and _hint == "chest_take":
		_show_hint("That's everything. Close the chest.", "chest_take")


## The party walked into something solid: search a body, open the chest,
## or warm her hands at the fire (#69).
func _on_party_interacted(cell: Vector2i) -> void:
	if _map.marks.has("rest_approach") and cell in RestApproach.FURNITURE:
		_open_overlook(_map.marks["refuge"])
		return
	if _in_opening and cell == _opening_chest_cell:
		if not _map.triggered.has(cell):
			_open_opening_chest(cell)
		else:
			_show_message("The chest is empty.")
		return
	if _in_opening and cell == _opening_fire_cell():
		_show_message("The fire is dying. It won't last, and it can't be carried.")
		_say("fire", false, true)
		return
	if _pick_up_body(cell):
		return
	if _work_puzzle(cell):
		return
	if _work_gate(cell):
		return
	if _map.triggered.has(cell):
		_show_message("Nothing more to take.")
		return
	if _map.content_at(cell) != DungeonMap.Content.NONE:
		_map.enter(cell)
		_run_event(cell)


## After fight 2 she stumbles in the dark; the torch flies from her hand
## and dies. She has to light the spare (#69).
func _trip() -> void:
	_tripped = true
	await _fall(func():
		_party_state.supplies.lose_torch()
		Sounds.play(self, "burnout", -9.0)
		_show_message("You stumble - the torch flies from your hand and hisses out.")
		_say("trip", true))
	_next_fight_at = _steps_taken + OPENING_SPIDER_AFTER_TRIP
	_refresh_tutorial_hint()


## Going down (#94; first made for the opening's trip, #69): the view
## pitches to the floor with a thud, `on_ground` happens, then a slow rise.
func _fall(on_ground := Callable()) -> void:
	_party.locked = true
	var camera: Camera3D = _party.camera
	var fall := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(camera, "rotation:x", deg_to_rad(-55.0), 0.3)
	fall.parallel().tween_property(camera, "rotation:z", deg_to_rad(14.0), 0.3)
	fall.parallel().tween_property(camera, "position:y", 0.45, 0.3)
	await fall.finished
	Sounds.play(self, "stumble", -6.0)
	if on_ground.is_valid():
		on_ground.call()
	await get_tree().create_timer(1.4).timeout
	var rise := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	rise.tween_property(camera, "rotation:x", 0.0, 1.6)
	rise.parallel().tween_property(camera, "rotation:z", 0.0, 1.6)
	rise.parallel().tween_property(camera, "position:y", Party.EYE_HEIGHT, 1.6)
	await rise.finished
	_party.locked = false


# --- Traps (#94, owner 2026-10-25) --------------------------------------

## Without keen eyes or Trap sense, spotting a trap comes down to the light.
const SPOT_CHANCE := {Supplies.Light.BRIGHT: 0.5, Supplies.Light.STEADY: 0.35, Supplies.Light.DIM: 0.15, Supplies.Light.OUT: 0.0}

func _trap_seen(cell: Vector2i) -> bool:
	return _party_state.sees_traps() or _map.spotted.get(cell, false) or _map.triggered.has(cell)


## Coming near a trap: someone may spot it (rolled once per trap).
func _look_for_traps(cell: Vector2i) -> void:
	if _in_opening or _map == null:
		return
	for side in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		var near: Vector2i = cell + side
		var event: RoomEvent = _map.events.get(near)
		if event == null or event.kind != DungeonMap.Content.TRAP or _map.triggered.has(near) or _map.spotted.has(near) or _party_state.sees_traps():
			continue
		_map.spotted[near] = _rng.randf() < SPOT_CHANCE[_party_state.effective_light_band()]
		if _map.spotted[near]:
			_create_room_prop(near, event)
			var lead: Companion = _party_state.living_members()[0]
			_show_message("%s spots something: %s." % [lead.display_name, event.title.to_lower()])


## Walking into a trap no one saw: it springs on whoever leads, with a fall.
func _spring_trap(cell: Vector2i, trap: RoomEvent) -> void:
	_party.locked = true
	var choice := EventChoice.new()
	choice.time_cost = 1
	choice.outcomes.assign([trap.sprung])
	var lead: Companion = _party_state.living_members()[0]
	var health_before := lead.health
	await _fall(func():
		_room_events.resolve(_party_state, choice)
		for hero in _party_state.living_members():  # caught: the shock of it (#236)
			hero.change_strain(StrainRules.TRAP if hero == lead else StrainRules.TRAP / 2.0)
		_show_message(trap.sprung.text)
		if lead.health < health_before:
			_bleed_pulse(lead))
	if _room_events.alarm_raised:
		_room_events.alarm_raised = false
		_map.alarmed = true
	_wanderers_stirred(trap.sprung.text + " ")
	_create_room_prop(cell, trap)
	_empty_prop(cell)
	_expedition.events_resolved += 1
	_tip("trap_sprung", "Traps you don't spot spring as you walk in. Brighter light helps you see them, and so do keen eyes and a Scout's Trap sense. Spotted, a trap can be stepped over, disarmed or left alone.")
	_party.locked = false


## The companions' bodies, the fire, the chest, and the daylight once the
## exit is open.
func _add_opening_dressing() -> void:
	var cells := _opening_body_cells()
	_add_fire(_opening_fire_cell())  # the far corner: in view, lighting the bodies and doorway
	for i in cells.size():
		var path: String = body_scenes[i] if i < body_scenes.size() else ""
		var body: Node3D
		if path != "" and ResourceLoader.exists(path):
			body = load(path).instantiate()  # static floor-registered model (#285)
		else:
			body = _placeholder_body()
			body.rotation.y = PI / 2.0 + randf_range(-0.5, 0.5)  # lying across her view
		body.position = Vector3(cells[i].x * CELL_SIZE, 0.0, cells[i].y * CELL_SIZE)
		_level.add_child(body)
	if _opening_chest_cell != Vector2i(-1, -1):
		_add_chest(_opening_chest_cell, _level_chest_open)
	if _exit_cell != Vector2i(-1, -1):
		var daylight := OmniLight3D.new()
		daylight.light_color = Color(0.82, 0.88, 1.0)
		daylight.light_energy = 3.0
		daylight.omni_range = CELL_SIZE * 4.0
		daylight.position = Vector3(_exit_cell.x * CELL_SIZE, WALL_HEIGHT - 0.3, _exit_cell.y * CELL_SIZE)
		_level.add_child(daylight)


## Where the two bodies lie: the far corners, in view as she wakes.
func _opening_body_cells() -> Array[Vector2i]:
	var start: Vector2i = _opening["start"]
	return [start + Vector2i(2, -1), start + Vector2i(2, 1)]


func _opening_fire_cell() -> Vector2i:
	return _opening["start"] + Vector2i(3, -1)


## The opening's chest: ChatGPT's chest art (closed, then empty once
## looted, #70); a plain box and lid if the art is missing.
const CHEST_SCENE := "res://art/props/tutorial-chest-v1/scene.tscn"


func _add_chest(cell: Vector2i, opened: bool) -> void:
	if ResourceLoader.exists(CHEST_SCENE):
		var art: Node3D = load(CHEST_SCENE).instantiate()
		art.position = _world_at(cell)
		art.set("state", "empty" if opened else "closed")
		_level.add_child(art)
		return
	var chest := Node3D.new()
	chest.position = _world_at(cell)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.42, 0.28, 0.16)
	wood.roughness = 1.0
	var band := StandardMaterial3D.new()
	band.albedo_color = Color(0.32, 0.3, 0.27)
	band.metallic = 0.6
	var box := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(0.9, 0.45, 0.6)
	box_mesh.material = wood
	box.mesh = box_mesh
	box.position.y = 0.225
	chest.add_child(box)
	var lid := MeshInstance3D.new()
	var lid_mesh := BoxMesh.new()
	lid_mesh.size = Vector3(0.94, 0.12, 0.64)
	lid_mesh.material = band
	lid.mesh = lid_mesh
	lid.position = Vector3(0.0, 0.51, 0.0)
	if opened:
		lid.position = Vector3(0.0, 0.62, -0.3)
		lid.rotation.x = -1.2
	chest.add_child(lid)
	# Turn it to face the passage it opens onto.
	for f in Party.DIRECTIONS.size():
		if not _map.is_wall(cell + Party.DIRECTIONS[f]):
			chest.rotation.y = -f * PI / 2.0 + PI
	# A faint glint so it reads in the dark.
	var glint := OmniLight3D.new()
	glint.light_color = Color(1.0, 0.8, 0.5)
	glint.light_energy = 0.4
	glint.omni_range = CELL_SIZE * 1.2
	glint.position.y = 0.9
	chest.add_child(glint)
	_level.add_child(chest)


## A dying fire: the room's only light until she finds a torch (#59).
## Placeholder embers until there's art.
func _add_fire(cell: Vector2i) -> void:
	if fire_scene_path != "" and ResourceLoader.exists(fire_scene_path):
		var art: Node3D = load(fire_scene_path).instantiate()
		art.position = _world_at(cell)
		if "follow_settings" in art:art.follow_settings = true
		if art.has_method("set_motion"):art.set_motion(Settings.get_value("flashes"))
		_level.add_child(art)
		# A soft fill so the whole small room reads, not just the fire.
		var fill := OmniLight3D.new()
		fill.light_color = Color(1.0, 0.55, 0.25)
		fill.light_energy = 1.0
		fill.omni_range = CELL_SIZE * 3.6
		var middle: Vector2i = _opening["start"] + Vector2i(1, 0)  # lights the bodies from the front
		fill.position = Vector3(middle.x * CELL_SIZE, 1.4, middle.y * CELL_SIZE)
		_level.add_child(fill)
		return
	var fire := Node3D.new()
	fire.position = _world_at(cell)
	var embers := MeshInstance3D.new()
	var mound := SphereMesh.new()
	mound.radius = 0.18
	mound.height = 0.12
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.9, 0.35, 0.1)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.4, 0.1)
	glow.emission_energy_multiplier = 0.8
	mound.material = glow
	embers.mesh = mound
	embers.position.y = 0.05
	fire.add_child(embers)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.55, 0.25)
	light.light_energy = 1.8
	light.omni_range = CELL_SIZE * 3.6
	light.position.y = 0.5
	fire.add_child(light)
	var flicker := create_tween().set_loops()
	flicker.bind_node(light)
	flicker.tween_property(light, "light_energy", 1.4, 0.18)
	flicker.tween_property(light, "light_energy", 1.95, 0.23)
	flicker.tween_property(light, "light_energy", 1.65, 0.15)
	_level.add_child(fire)


## Opening: she won't go on without a light (#58, #59): not out of the
## room before she has one, and not anywhere once she's tripped and lost
## it while the spare is still unlit (#69).
func _opening_step_check(target: Vector2i) -> String:
	if not _in_opening or _party_state.supplies.torch_lit() or _panic_started:
		return ""
	if _tripped and _party_state.supplies.count(TORCH) > 0:
		return "too_dark"
	var room: Rect2i = _opening["room"]
	if room.has_point(target) or not room.has_point(_party.cell):
		return ""
	return "too_dark"


func _on_step_refused(reason: String) -> void:
	if reason == "too_dark":
		_say("too_dark", true)
		_refresh_tutorial_hint()


func _on_torch_burnt_out() -> void:
	if not _in_opening:
		var spare := " Light another from the pack." if _party_state.supplies.count(TORCH) > 0 else " That was the last one."
		_show_message("Your torch burns out." + spare)
		_say("torch_out")


## Fight 3: the spider bites and bites; once she's nearly down, the game
## makes her throw the torch (#69).
func _on_combat_enemy_acted(_foe, _outcome: Dictionary) -> void:
	if _outcome.has("shove"):
		_shove_party(_outcome["shove"])
	if not _in_opening or _opening_fights_done != OPENING_FIGHTS.size() - 1:
		return
	if not _party_state.supplies.torch_lit():
		return
	var hero: Companion = _party_state.members[0]
	if hero.health <= SPIDER_HINT_HEALTH:
		_suggest_throw()
	if hero.health <= FORCE_THROW_HEALTH and _combat.only_action == "":
		_combat.only_action = "throw"
		_say("forced_throw", true)
		_show_hint("Throw your torch! It's the only thing the spider fears.", "force_throw", "ok")


## A brute's shove on the board (2026-12-01): the party is driven a cell back,
## still facing it; with no room behind, it slams into the wall: rock bruises
## and shakes, spikes cut and start a bleed.
const SHOVE_SLAM := 1
const SHOVE_SPIKES := 3


func _shove_party(dir: Vector2i) -> void:
	var state = _combat._state
	var from: Vector2i = _party.cell
	var to := from + dir
	if _map.can_step(from, to) and not _map.solid.has(to) and not _occupied(state).has(to):
		var face: int = _party.facing
		_party.place(_map, to)
		_party.facing = face
		_party.rotation.y = _party._facing_to_yaw(face)
		_party.moved.emit(to, face)
		return
	if Spikes.at(_map, from, dir):
		_spiked(SHOVE_SPIKES, "Driven back onto the spiked wall!")
		return
	for hero: Companion in _party_state.living_members():
		if state.hero_in_front(hero):
			hero.change_health(-SHOVE_SLAM)
			hero.change_strain(3.0)
	Sounds.play(self, "map_heavy_blow", -8.0, 0.05)
	_show_message("Slammed back against the rock!")


## Fight 3: her blows glance off; after a swing or two, the throw is taught.
func _on_combat_hero_acted(_hero: Companion, action: Dictionary, outcome: Dictionary) -> void:
	if action["kind"] == "shove" and outcome.get("moved", false) and outcome.get("foe") and is_instance_valid(outcome["foe"].node):
		_animate_actor(outcome["foe"].node, outcome["from"], outcome["foe"].cell).tween_callback(_lift_field_foes)
	if action["kind"] in ["brew", "cast", "echo", "shove"] and outcome.get("text", "") != "":
		_show_message(outcome["text"])  # what the thrown brew (#175) or the prayer (#170) did
	if outcome.get("lure", false) and not _in_opening and wandering and _wanderers.stir():
		_hear_wanderers.call_deferred("Something out there heard the echo.")
	if not _in_opening or _opening_fights_done != OPENING_FIGHTS.size() - 1:
		return
	if action["kind"] != "attack":
		return
	_spider_swings += 1
	if outcome.get("glanced", false):
		_say("spider_glance", true)
	if _spider_swings >= SPIDER_EXCHANGES:
		_suggest_throw()


## The torch hint, once: after a few exchanges or once she's hurt (#69).
func _suggest_throw() -> void:
	if not _hints_done.has("throw") and _hint not in ["throw", "force_throw"] and _party_state.supplies.torch_lit():
		_show_hint("Blades glance off. Throw your torch!", "throw")


## Without any light left, she panics: the panic mechanic, explained.
func _start_opening_panic() -> void:
	_panic_started = true
	var hero: Companion = _party_state.members[0]
	hero.strain_locked = false
	hero.strain = OPENING_PANIC_STRAIN
	_on_party_state_changed()
	_show_hint("No light: %s panics and fights worse. Light, food and rest calm %s." % [hero.display_name, hero.pronouns[1]], "panic", "ok")
	_hints_done["panic_at"] = _steps_taken
	_say("panic", true)


## The next thing the tutorial wants, worked out from where she is: search
## the bodies, equip the sword, drop the broken knife, light a torch, drink
## the draught from the chest, light the spare after tripping.
## Pack steps hold her still until the Pack is open (#69).
func _refresh_tutorial_hint() -> void:
	if not _in_opening or not _hints_done.has("start"):
		return
	if _hint not in TUTORIAL_STEPS:
		return
	var supplies = _party_state.supplies
	var touch := _is_touch()
	var open_pack := "Tap Pack" if touch else "Press I (or click Pack)"
	var hero: Companion = _party_state.members[0]
	var text := ""
	var inside := ""
	var key := ""
	if not _opening_body_cells().all(func(c): return _searched_bodies.has(c)):
		key = "search"
		text = "Walk into your fallen companions to search them."
	elif hero.weapon != _opening_weapon and _opening_weapon in supplies.gear:
		key = "equip"
		text = "%s to open your pack." % open_pack
		inside = "Equip the %s." % _opening_weapon.display_name.to_lower().trim_prefix("companion's ")
	elif _starting_weapon and _starting_weapon in supplies.gear:
		key = "drop"
		text = "%s to open your pack." % open_pack
		inside = "Drop the %s. Anything you drop is left behind for good." % _starting_weapon.display_name.to_lower()
	elif not supplies.torch_lit() and not _hints_done.has("light") and supplies.count(TORCH) > 0:
		key = "light"
		text = "Too dark. %s to open your pack." % open_pack
		inside = "Use a torch to light it."
	elif _tripped and not supplies.torch_lit() and supplies.count(TORCH) > 0 and not _panic_started:
		key = "relight"
		text = "Your torch is out! %s and light the spare." % open_pack
		inside = "Light the spare torch."
	elif _chest_looted and supplies.count(DRAUGHT) > 0 and hero.pending_effects.is_empty() and not _hints_done.has("draught"):
		key = "draught"
		text = "Badly hurt. %s and drink the draught." % open_pack
		inside = "Drink the draught: it heals as you walk."
	if key == "":
		if _hint in TUTORIAL_STEPS and _hint != "":
			_finish_hint()
		return
	if _hint != key or _hint_text != text:
		_show_hint(text, key, "pack" if inside != "" else "act", inside)  # the next step replaces the last; nothing is skipped


## A dark, cloth-wrapped shape lying on the floor, until there's real art.
func _placeholder_body() -> Node3D:
	var root := Node3D.new()
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.36, 0.29, 0.22)
	cloth.roughness = 1.0
	var torso := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.5, 0.2, 1.35)
	box.material = cloth
	torso.mesh = box
	torso.position.y = 0.1
	root.add_child(torso)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.14
	sphere.height = 0.26
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.55, 0.45, 0.38)
	sphere.material = skin
	head.mesh = sphere
	head.position = Vector3(0.0, 0.13, -0.8)
	root.add_child(head)
	return root


## Just-in-time hints, worded for keyboard or touch. Each shows once, until
## the player has done the thing it describes.
func _update_hints(event: String) -> void:
	if not _in_opening:
		return
	var touch := _is_touch()  # computers: keys, with clicking as an alternative
	var turn_text := "Tap the curved arrows to turn" if touch else "Turn: A and D, or ← and → (or click the curved arrows)"
	match event:
		"start":
			_show_hint("Tap ▲ to move forward" if touch else "Move forward: W or ↑ (or click ▲)")
		"moved":
			if _hint == "start" and _steps_taken >= 1:
				_finish_hint()
			_refresh_tutorial_hint()
			var ahead: Vector2i = _party.cell + Party.DIRECTIONS[_party.facing]
			var can_go: bool = _party_state.supplies.torch_lit() or _panic_started  # not before she has light
			if can_go and not _hints_done.has("web") and _hint == "" and (_map.door_at(ahead) == DungeonMap.Door.CLOSED or _map.door_at(ahead + Party.DIRECTIONS[_party.facing]) == DungeonMap.Door.CLOSED):
				_show_hint("Walk into the web to tear through it.", "web")
			elif not _hints_done.has("turn") and _hints_done.has("start") and _hint == "" and not _map.is_passable(ahead) and not _map.solid.has(ahead):
				_show_hint(turn_text, "turn")
			elif _hint == "turn" and _map.is_passable(ahead):
				_finish_hint()
			elif _hint == "chest_find" and _map.triggered.has(_opening_chest_cell):
				_finish_hint()
			_check_chest_in_view()
		"bumped":
			if not _hints_done.has("turn") and _hint == "":
				_show_hint(turn_text, "turn")
		"web_torn":
			if _hint == "web":
				_finish_hint()
		"chest_opened":
			if _hint == "chest_find":
				_finish_hint()
		"fight":
			if not _hints_done.has("fight"):
				_show_hint(("Tap" if touch else "Click") + " an enemy to target it, then Attack. Its icon shows its next move. Defend softens a blow and stops a heavy one.", "fight", "ok")
		"fight_over":
			if _hint in ["fight", "throw", "force_throw"]:
				_finish_hint()
		"pack":
			_refresh_tutorial_hint()
		"exit":
			_show_hint("Daylight! Walk into the light to get out.", "exit")


## Tutorial cards (#69): centred and prominent. `mode`:
## "act"  - stays until she does what it says (moving, turning...);
## "pack" - holds her still until the Pack is open, then shows `inside`;
## "ok"   - pauses everything until dismissed (Got it / Enter).
## While a screen is open (Pack, chest, fight) the card moves aside.
func _show_hint(text: String, key := "start", mode := "act", inside := "") -> void:
	if text != "" and _hint_mode == "ok" and mode != "ok" and _hint != key:
		_hint_queue = [text, key, mode, inside]  # don't cut off an explanation
		return
	_hint = key if text != "" else ""
	_hint_text = text
	_hint_inside = inside
	_hint_mode = mode if text != "" else ""
	_layout_hint()


func _layout_hint() -> void:
	if _hint_box == null:
		return
	# Never over an event's or a prompt's own words (owner, 2026-11-22): the
	# card waits, and comes back when they close.
	var waiting: bool = (_event_screen != null and _event_screen.visible) or (_prompt != null and _prompt.visible)
	var shown := _hint != "" and not waiting
	var in_pack := _pack.visible
	var screen_open := in_pack or _chest.visible or _in_combat or _event_screen.visible
	_hint_label.text = _hint_inside if _hint_mode == "pack" and in_pack and _hint_inside != "" else _hint_text
	_hint_ok.visible = _hint_mode == "ok"
	_hint_shade.visible = shown and _hint_mode == "ok"
	_hint_icon.texture = _hint_icon_for(_hint) if shown else null
	_hint_icon.visible = _hint_icon.texture != null
	_hint_ring.finder = _hint_target if shown else Callable()
	_hint_box.visible = shown
	if not waiting:
		_party.paused = shown and (_hint_mode == "ok" or (_hint_mode == "pack" and not in_pack))
	if not shown:
		return
	_hint_box.reset_size()
	var size := _hint_box.get_combined_minimum_size()
	var insets := _safe_area_insets()
	var view := get_viewport().get_visible_rect().size
	var y := view.y * 0.4 - size.y / 2.0  # the middle, a little high
	if _in_combat:
		y = insets.y + 200.0  # below the fight's log, above the enemies
	elif in_pack or _chest.visible or _event_screen.visible:
		y = view.y - insets.w - size.y - 24.0  # along the bottom, clear of the header
	if not screen_open and _hint_mode == "ok":
		y = view.y * 0.42 - size.y / 2.0
	var x := (view.x - size.x) / 2.0
	# Never over the Pack's item card and its buttons (#232): beside it on
	# the left, or above it if there's no room.
	if in_pack and _pack._details.visible:
		var card: Rect2 = _pack._details.get_global_rect().grow(12.0)
		if card.intersects(Rect2(Vector2(x, y), size)):
			var left := insets.x + 16.0
			if card.position.x - size.x >= left:
				x = minf(x, card.position.x - size.x)
			else:
				y = maxf(insets.y + 70.0, card.position.y - size.y)
	_hint_box.position = Vector2(x, y)


## The picture for a tutorial card (#105).
func _hint_icon_for(key: String) -> Texture2D:
	match key:
		"bleeding": return Glyphs.STATUS["bleeding"]
		"throw", "force_throw", "light", "relight": return TORCH.icon
		"draught": return DRAUGHT.icon
		"equip": return _opening_weapon.icon
		"drop": return _starting_weapon.icon if _starting_weapon else null
		"web": return WEBBED_ICON
		"fight": return Glyphs.intention(CombatState.Intent.ATTACK)
	return null


## The button a tutorial card wants pressed, ringed so the words can be few.
func _hint_target() -> Control:
	if _hint.begins_with("tip_foe_") and _in_combat:
		return _combat._rules_button  # where to read it again (#146)
	if _hint in ["throw", "force_throw"] and _in_combat:
		var name := "Throw torch" if _combat._item_buttons.visible else "Item"
		for row in [_combat._item_buttons, _combat._action_buttons]:
			for button in row.get_children():
				if button.text == name:
					return button
	if _hint_mode == "pack" and not _pack.visible:
		return _pack_button
	if _guiding_pack():
		return _guided_pack_target()
	return null


## The opening's Pack steps are guided: the rest of the screen dims, the
## Pack stays open, and the next thing to press is lit. The knife drop
## first (owner, 2026-11-22), then equipping the sword and lighting a
## torch too (2026-11-24). [item, action] for the step under way, or [].
func _guided_step() -> Array:
	if not _in_opening or not _pack.visible:
		return []
	var supplies = _party_state.supplies
	match _hint:
		"equip":
			if _opening_weapon in supplies.gear:
				return [_opening_weapon, "equip"]
		"drop":
			if _starting_weapon != null and _starting_weapon in supplies.gear:
				return [_starting_weapon, "drop"]
		"light", "relight":
			if supplies.count(TORCH) > 0 and not supplies.torch_lit():
				return [TORCH, "use"]
	return []


func _guiding_pack() -> bool:
	return not _guided_step().is_empty()


func _guided_pack_target() -> Control:
	var step := _guided_step()
	return _pack.guide_target(step[0], step[1]) if not step.is_empty() else null


func _finish_hint() -> void:
	_hints_done[_hint] = true
	var was_ok := _hint_mode == "ok"
	_hint_mode = ""
	_show_hint("")
	if was_ok and not _hint_queue.is_empty():
		var queued: Array = _hint_queue
		_hint_queue = []
		_show_hint(queued[0], queued[1], queued[2], queued[3])
	_refresh_tutorial_hint()
	_next_tip()


## First-time tips past the opening (2026-10-25): each newer system is
## explained once, when it first matters, and remembered between campaigns
## in the settings file. Test runs show them only when asked to.
func _tip(key: String, text: String) -> void:
	if _in_opening or _camp.visible or _preparation.visible or ("--script" in OS.get_cmdline_args() and not Engine.has_meta("depths_tips")):
		return
	var seen: Array = Settings.get_value("tips_seen")
	if key in seen:
		return
	Settings.set_value("tips_seen", seen + [key])
	_tip_queue.append([key, text])
	_next_tip()


func _next_tip() -> void:
	if _tip_queue.is_empty() or _hint_mode == "ok":
		return
	var tip: Array = _tip_queue.pop_front()
	_show_hint(tip[1], "tip_" + tip[0], "ok")


## Monsters the opening already taught, or whose intro is only scenery.
const UNTAUGHT_FOES := ["Rat", "Starved rat", "Spider", "Small spider", "Goblin", "Webspinner", "Goblin queen", "Goblin King"]

## A fight's first-time tips: elites, and each kind of monster the first
## time it's met (#146), from its own intro line.
func _fight_tips(state: CombatState) -> void:
	if _party_state.supplies.can_flare():
		_tip("flare", "Under Item: Flare spends 10 oil, or some of your torch, to blind them all. Beasts lose their next action and armed foes aim worse - though not every creature minds the light. The ? beside an enemy's move says how it takes one.")
	if state.foes.any(func(f): return f.elite != ""):
		_tip("elite", "Elites carry their edge in their name: Hardened (more health), Savage (hits harder), Swift (acts first) or Venomous (poisons). There's more to learn from beating one.")
	var met := {}
	for foe in state.foes:
		var kind: String = foe.type.display_name
		if kind in UNTAUGHT_FOES or met.has(kind) or foe.type.intro == "":
			continue
		met[kind] = true
		_tip("foe_" + kind.to_snake_case(), foe.type.intro + "  (%s ? beside its move to read this again.)" % ("Tap" if _is_touch() else "Click"))


## Speech box just above the portrait cards (#57).
func _build_dialogue_box(ui: Control) -> void:
	var corner := MarginContainer.new()
	corner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	corner.grow_vertical = Control.GROW_DIRECTION_BEGIN
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.add_theme_constant_override("margin_left", 16)
	corner.add_theme_constant_override("margin_bottom", 196)  # sits above the cards
	ui.add_child(corner)
	_dialogue_box = DialogueBox.new()
	corner.add_child(_dialogue_box)


## The lead hero says something fitting `situation` (#57): a line from their
## library, in the box above the cards, while their portrait talks.
## Unforced lines respect a short cooldown; `once` lines are said only once.
## `who` speaks if given (the hurt or frightened hero, #118); otherwise the
## lead. A `once` line from a given hero is once per hero per expedition.
func _say(situation: String, force := false, once := false, who: Companion = null, names := {}) -> void:
	var key := situation if who == null else "%s:%s" % [situation, who.display_name]
	if once and _said.has(key):
		return
	var now := Time.get_ticks_msec() / 1000.0
	if not force and now - _last_spoke_at < SPEECH_COOLDOWN:
		return
	var living: Array[Companion] = _party_state.living_members()
	if living.is_empty():
		return
	var hero: Companion = who if who else living[0]
	var lines: DialogueLines = Recruits.lines_for(hero)
	if lines == null:
		return
	var line: String = lines.pick(situation, _last_line)
	if line == "":
		return
	for name in names:  # e.g. {"fallen": "Bren"}
		line = line.replace("{%s}" % name, names[name])
	_said[key] = true
	_last_line = line
	_last_spoke_at = now
	var seconds: float = _dialogue_box.say(hero.display_name, line)
	for card in _cards:
		if card.companion == hero:
			card._portrait.talk(minf(seconds, 2.5))


## Now and then a hero voices what the party needs (owner playtest,
## 2026-10-25): hunger, frayed nerves, a wound or failing light - the most
## pressing first, by whoever it troubles. Never chatty.
const BANTER_EVERY := 30  # steps, at least, between such remarks
var _banter_steps := 0

func _banter() -> void:
	if _in_opening or _in_combat:
		return
	_banter_steps += 1
	if _banter_steps < BANTER_EVERY:
		return
	var need := _pressing_need()
	if need.is_empty():
		return
	_banter_steps = 0
	_say(need[0], false, false, need[1])


## [situation, hero] for the most pressing need, or [].
func _pressing_need() -> Array:
	var living: Array[Companion] = _party_state.living_members()
	if living.is_empty():
		return []
	if _party_state.effective_light_band() <= Supplies.Light.DIM:
		return ["need_light", living.pick_random()]
	for hero in living:
		if hero.is_hungry():
			return ["need_hunger", hero]
	for hero in living:
		if hero.strain_state() >= StrainRules.State.SHAKEN:
			return ["need_nerves", hero]
	for hero in living:
		if hero.health * 2 < hero.effective_max_health() or hero.injuries.any(func(i): return i not in hero.dressed):
			return ["need_hurt", hero]
	return []


## Anyone standing may call out in a fight, not only the lead (#118).
func _any_voice() -> Companion:
	var living: Array[Companion] = _party_state.living_members()
	return living.pick_random() if not living.is_empty() else null


## One line from each hero who made it back (#118): grief if someone
## didn't, their wounds if badly hurt, otherwise relief. Only facts the
## game knows - who fell, how hurt they are.
func _homecoming_lines() -> Dictionary:
	var rows: Array = _expedition.hero_rows(_party_state)
	var fallen: Array = rows.filter(func(r): return not r["back"]).map(func(r): return r["hero"].display_name)
	var said := {}
	for row in rows:
		var hero: Companion = row["hero"]
		var lines: DialogueLines = Recruits.lines_for(hero)
		if not row["back"] or lines == null:
			continue
		var line := ""
		if not fallen.is_empty():
			line = lines.pick("camp_grief").replace("{fallen}", fallen.pick_random())
		if line == "" and _trip_memories.has(hero):  # what this trip gave them
			var memory: Dictionary = _trip_memories[hero]
			line = lines.pick("memory_" + memory["kind"]).replace("{who}", memory["about"]).replace("{foe}", memory["about"])
		if line == "" and hero.health * 2 < hero.effective_max_health():
			line = lines.pick("camp_hurt")
		if line == "":
			line = lines.pick("camp_return")
		if line != "":
			said[hero] = line
	return said


## Two black lids that close over the screen from top and bottom.
func _build_eyelids(canvas: CanvasLayer) -> void:
	_eyelids = Control.new()
	_eyelids.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_eyelids.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(_eyelids)
	_eyelid_top = ColorRect.new()
	_eyelid_top.color = Color.BLACK
	_eyelid_top.anchor_right = 1.0
	_eyelid_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_eyelids.add_child(_eyelid_top)
	_eyelid_bottom = ColorRect.new()
	_eyelid_bottom.color = Color.BLACK
	_eyelid_bottom.anchor_right = 1.0
	_eyelid_bottom.anchor_bottom = 1.0
	_eyelid_bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_eyelids.add_child(_eyelid_bottom)
	_eyelids.visible = false


## The tutorial card (#69): its own layer, above the Pack, chest and fight
## screens. "ok" cards dim the view behind them and wait for Got it.
func _build_hint() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_hint_shade = ColorRect.new()
	_hint_shade.color = Color(0, 0, 0, 0.45)
	_hint_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hint_shade.mouse_filter = Control.MOUSE_FILTER_STOP  # play waits
	_hint_shade.visible = false
	layer.add_child(_hint_shade)
	_spotlight = Spotlight.new()
	_spotlight.finder = func(): return _guided_pack_target()
	layer.add_child(_spotlight)
	_hint_box = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = UiTheme.overlay_colour(0.94)
	style.border_color = Color("d7b174")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(18)
	_hint_box.add_theme_stylebox_override("panel", style)
	_hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_box.add_child(column)
	_hint_icon = TextureRect.new()
	_hint_icon.custom_minimum_size = Vector2(56, 56)
	_hint_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hint_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hint_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_hint_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hint_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_icon.visible = false
	column.add_child(_hint_icon)
	_hint_label = Label.new()
	_hint_label.add_theme_font_size_override("font_size", 25)
	_hint_label.add_theme_color_override("font_color", Color("e6dac1"))
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_label.custom_minimum_size = Vector2(540, 0)
	column.add_child(_hint_label)
	_hint_ok = Button.new()
	_hint_ok.text = "Got it"
	_hint_ok.custom_minimum_size = Vector2(170, 56)
	_hint_ok.focus_mode = Control.FOCUS_NONE
	_hint_ok.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_hint_ok.add_theme_font_size_override("font_size", 22)
	_hint_ok.pressed.connect(_finish_hint)
	column.add_child(_hint_ok)
	layer.add_child(_hint_box)
	_hint_box.visible = false
	_hint_ring = HintRing.new()
	layer.add_child(_hint_ring)


func _update_lantern() -> void:
	_apply_area_atmosphere()
	# A lit wall lantern's light counts as the party's own (2026-11-23).
	var borrowed: bool = _map != null and not _in_opening and WallLights.lights_cell(_map, _party.cell, _party_state.time_elapsed)
	var glowing: bool = _map != null and not _in_opening and (Hollows.in_glow(_map, _party.cell) or _area == "past")  # the Hollows' glowing rooms (#304); the living city's lit Square (2026-12-02)
	if glowing and not borrowed:
		_tip("glow_pocket", "The caps here glow enough to see by: in this room your lantern burns nothing and nerves ease. The passages between stay dark.")
	borrowed = borrowed or glowing
	_party_state.in_glow = glowing
	_party.borrowed_light = borrowed
	_party_state.near_light = borrowed
	_party.set_light(_party_state.effective_light_fraction())
	if borrowed:
		_map.reveal_around(_party.cell, true)
	_minimap.dark = not _party.lit
	if _music:
		_music.dark = not _party.lit  # only the underground places swell
	_full_map_view.dark = not _party.lit


func _on_light_band_changed(band: Supplies.Light) -> void:
	var supplies = _party_state.supplies
	if supplies.source == Supplies.Source.TORCH and band != Supplies.Light.OUT:
		if _in_opening and not _hints_done.has("light"):
			_hints_done["light"] = true
			_say("torch_lit", true)
		if band == Supplies.Light.DIM:
			_show_message("Your torch gutters.")
		return
	if _in_opening and band == Supplies.Light.OUT:
		if _in_combat:
			_say("throw_torch", true)
		if not _panic_started and supplies.count(TORCH) == 0 and _hints_done.has("light"):
			_start_opening_panic()
		return
	if _party_state.effective_light_band() > band:
		return  # carried fuel can fade while environmental light still sees us through
	match band:
		Supplies.Light.DIM:
			_show_message("The lantern burns low.")
			_say("dark")
		Supplies.Light.OUT:
			_show_message("The lantern gutters out. Only a faint glow remains.")
	if band <= Supplies.Light.DIM:
		_tip("dark", "The light is failing. In dim light nerves fray faster, and in the dark much faster. Pour oil into the lantern, or light a torch, from the pack.")


func _on_party_opened_door(cell: Vector2i) -> void:
	_level.refresh_door(cell)
	_play_effect(environment_theme.open_sound)
	# A web (#236): a lit torch burns it; tearing it by hand frays nerves,
	# and teaches Slip the web in time (#233).
	if "web" in environment_theme.closed_name.to_lower() and not _in_opening and _party_state.supplies.source != Supplies.Source.TORCH:
		for hero in _party_state.living_members():
			hero.change_strain(StrainRules.WEB_BARE)
		if not _party_state.living_members().is_empty():
			Progression.note_deed(_party_state.living_members()[0], "webs")
		_show_message("You tear through the web by hand. It clings; skin crawls. (A lit torch would burn it.)")
		return
	_show_message(environment_theme.closed_open_message)


## A skill learned for good (#233): said, with the level-up sound.
func _on_skill_learned(id: String, hero: Companion) -> void:
	Sounds.play(self, "level_up", -5.0, 0.0)
	_show_message(Progression.learned_text(hero, id))


func _on_party_blocked(cell: Vector2i) -> void:
	if _area == "fortress" and cell in _map.marks.get("gates", []) and not _camp_state.gate_broken:
		_ask("A barred gate, and goblin guards behind it. Break it down? They'll fight.", _gate_fight)
		return
	# A spade or pick clears a blocked passage (#133).
	var tool: SupplyItem = null
	for item: SupplyItem in [SPADE, PICK]:
		if _party_state.supplies.count(item) > 0:
			tool = item
			break
	if tool and _area != "fortress":
		_ask("Something chokes the passage. Clear it with the %s? (%d time)" % [tool.display_name.to_lower(), CLEAR_PASSAGE_TIME], _clear_passage.bind(cell), Callable(), ["Clear it", "Leave it"])
		return
	# A Sapper clears blockages without a tool (#179; once the Brawler's).
	var fixer: Companion = _party_state.sapper()
	if fixer and _area != "fortress":
		_ask("Something chokes the passage. %s knows how to shift it. (%d time)" % [fixer.display_name, CLEAR_PASSAGE_TIME], _clear_passage.bind(cell), Callable(), ["Clear it", "Leave it"])
		return
	if _area != "fortress" and not _in_opening:
		# Or force it (#236): it can be done, but it costs nerve and skin.
		_ask("Something chokes the passage. Force a way through by hand? (%d time; it will fray everyone's nerves)" % (CLEAR_PASSAGE_TIME * 2), _force_passage.bind(cell), Callable(), ["Force it", "Leave it"])
		return
	_show_message(environment_theme.blocked_message + ("" if _area == "fortress" else " A spade or a pick would clear it - or a Sapper."))


## Forcing a blocked passage with no tool (#236): slow, bloody, unnerving.
func _force_passage(cell: Vector2i) -> void:
	_party_state.advance_time(CLEAR_PASSAGE_TIME)  # _clear_passage adds the rest
	for hero in _party_state.living_members():
		hero.change_strain(StrainRules.FORCED)
	if not _party_state.living_members().is_empty():
		_party_state.living_members()[0].change_health(-2)
	_clear_passage(cell)
	_show_message("You claw a way through, hands torn. No one likes the sound the rock made.")


## Hacks through a blocked passage with a spade or pick (#133).
func _clear_passage(cell: Vector2i) -> void:
	_party_state.advance_time(CLEAR_PASSAGE_TIME)
	_map.doors[cell] = DungeonMap.Door.OPEN
	_map.marks["cleared"] = _map.marks.get("cleared", []) + [cell]  # no torn web left behind (#230)
	_level.refresh_door(cell)
	_play_effect(environment_theme.blocked_sound if environment_theme.blocked_sound else environment_theme.open_sound)
	_show_message("You hack your way through.")


## What to do on reaching a visible quest's site (#230).
## Named quest sites (#234): shown on the map once seen, announced on
## entering, listed with the floor's discoveries.
const QUEST_SITE_NAMES := {
	"left_behind": "Where the survey party fell",
	"temple_way": "What the temple's way in needs",
}
const QUEST_SITE_HINTS := {
	"left_behind": "This is where your party fell. Walk into the bodies to search them for what Commander Vael asked for.",
}


## Whether a quest's site on this floor still has something to do (#230).
func _quest_site_open(quest: String) -> bool:
	return Packages.active(_camp_state, _depth, _area, Areas.on_main_path(_area)).any(func(p): return p.quest == quest)


## A quest's site goes on the map once the party is close: within
## QUEST_NEAR_STEPS of walking, about a room or a hallway (owner,
## 2026-11-25). Kept in `marks["quests_near"]` from then on.
const QUEST_NEAR_STEPS := 12

func _notice_quest_sites(cell: Vector2i) -> void:
	var sites: Dictionary = _map.marks.get("quests", {})
	for quest in sites:
		if _map.marks.get("quests_near", {}).has(quest) or not _quest_site_open(quest):
			continue
		var site: Rect2i = sites[quest]
		if absi(cell.x - site.get_center().x) + absi(cell.y - site.get_center().y) > QUEST_NEAR_STEPS * 2:
			continue  # far off: no need to walk it
		var steps: int = _map.walking_path(cell, site.get_center()).size()
		if steps > 0 and steps <= QUEST_NEAR_STEPS:
			if not _map.marks.has("quests_near"):
				_map.marks["quests_near"] = {}
			_map.marks["quests_near"][quest] = true
			Sounds.play(self, "map_noticed", -6.0, 0.0)
			var name: String = _map.marks.get("quest_names", {}).get(quest, "")
			_show_message(("You're close to %s: it's on your map." % (name.left(1).to_lower() + name.substr(1))) if name != "" else "The quest's site is close: it's on your map.")
			_minimap.queue_redraw()
			_full_map_view.queue_redraw()


## Stepping into a visible quest's site: say what to do there, once (#230).
func _note_quest_site(cell: Vector2i) -> void:
	var sites: Dictionary = _map.marks.get("quests", {})
	for quest in sites:
		if sites[quest].has_point(cell) and _quest_site_open(quest):
			var name: String = _map.marks.get("quest_names", {}).get(quest, "")
			if name != "" and not sites[quest].has_point(_cell_before):
				_show_message(name + ".")  # announced like a landmark (#234)
			if quest == "left_behind" and Quests.has_flag(_camp_state, quest, "found"):
				_tip("report_left_behind", "Evidence collected. Report to Commander Vael at camp, by the path to the mine.")
			else:
				_tip("site_" + quest, QUEST_SITE_HINTS.get(quest, 'This is the place for "%s".' % Quests.INFO[quest]["title"]))


func _on_party_moved(cell: Vector2i, facing: int) -> void:
	if _in_combat and _combat._state and _combat._state.field:
		if cell != _combat._state.party_cell:
			_party_state.anchored = false  # stepping pulls the climbing spike
		_combat._state.party_cell = cell  # where the unit stands and faces (#171)
		_combat._state.facing = _party.DIRECTIONS[facing]
		_lift_field_foes.call_deferred()
	if cell != _cell_now:
		_cell_before = _cell_now
		_cell_now = cell
		_notice_quest_sites(cell)
		_note_quest_site(cell)
		_refresh_wall_lights()
		_update_lantern()  # field combat also crosses borrowed-light boundaries
	var content: int = _map.content_at(cell)
	var state := ""
	if content != DungeonMap.Content.NONE:
		state = " (used)" if _map.triggered.has(cell) else ""
	var seed_text: String = "debug layout" if use_debug_layout and _depth == 1 else str(_site_seed)
	_debug_label.text = "Seed: %s  Depth: %d/%d\nCell: %s  Facing: %s\nHere: %s%s\nContents on floor: %d  Passages: %d\nParty: %s\nTime: %d  Oil: %.1f (%s)\nQuest sites: %s" % [
		seed_text, _depth, _deepest_open(), cell, ["N", "E", "S", "W"][facing],
		DungeonMap.content_name(content), state, _map.contents.size(), _map.doors.size(),
		_party_state.summary(), _party_state.time_elapsed, _party_state.supplies.oil,
		Supplies.LIGHT_NAMES[_party_state.effective_light_band()], _quest_site_report()]


## Shows a yes/no question; `on_yes` runs if the player agrees, `on_no` if not.
## `answers`: the two buttons' words, yes first (a lair: "Go in", "Back away").
func _ask(question: String, on_yes: Callable, on_no := Callable(), answers: Array = ["Go", "Stay"]) -> void:
	_prompt_label.text = question
	for child in _prompt_choices.get_children():
		if child not in _prompt_buttons:
			child.queue_free()  # a several-answer question's buttons (_choose)
	for i in _prompt_buttons.size():
		_prompt_buttons[i].text = answers[i]
		_prompt_buttons[i].visible = true
	_prompt_action = on_yes
	_prompt_no_action = on_no
	_prompt.visible = true
	_party.locked = true


## Shows a question with several answers, [[label, Callable], ...]. Enter
## picks the first, Escape the last.
func _choose(question: String, choices: Array) -> void:
	for button in _prompt_buttons:
		button.visible = false
	for child in _prompt_choices.get_children():
		if child not in _prompt_buttons:
			child.queue_free()
	for choice in choices:
		var button := Button.new()
		button.text = choice[0]
		button.custom_minimum_size = Vector2(120, 72)
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 24)
		var action: Callable = choice[1]
		button.pressed.connect(func():
			_prompt_action = action
			_answer_prompt(true))
		_prompt_choices.add_child(button)
	_prompt_label.text = question
	_prompt_action = choices[0][1]
	_prompt_no_action = choices[-1][1]
	_prompt.visible = true
	_party.locked = true


func _answer_prompt(yes: bool) -> void:
	_prompt.visible = false
	_party.locked = false
	var action := _prompt_action if yes else _prompt_no_action
	_prompt_action = Callable()
	_prompt_no_action = Callable()
	if action.is_valid():
		action.call()


func _set_debug(enabled: bool) -> void:
	_debug_label.visible = enabled
	_minimap.reveal_all = enabled
	_full_map_view.reveal_all = enabled


## Opens or closes the pack screen; like the map, the party waits meanwhile.
func _set_pack(open: bool) -> void:
	if not open and _guiding_pack():
		return  # not until the guided step is done
	if open and is_instance_valid(_overlook) and (_overlook.visible or _overlook_stash.visible):
		return
	if open and (_prompt.visible or _full_map.visible or _in_combat or _event_screen.visible or _chest.visible):
		return
	if open and _camp.visible and _camp.is_busy():
		return  # not over a trade or the stash
	_pack.visible = open
	_party.locked = open or _camp.visible
	_update_hints("pack")
	_pack.refresh()
	_layout_hint()


## Opens or closes the full-screen map. The party can't move while it's open,
## and it can't open over a yes/no prompt.
func _set_full_map(open: bool) -> void:
	if open and is_instance_valid(_overlook) and (_overlook.visible or _overlook_stash.visible):
		return
	if open and (_prompt.visible or _pack.visible or _in_combat or _event_screen.visible or _in_opening or _camp.visible):
		return
	_full_map.visible = open
	_party.locked = open
	if open:
		_full_map_title.text = Areas.area_name(_area) if not _in_opening else environment_theme.display_name
		_full_map_close.grab_focus.call_deferred()


## Adds `text` under the message showing now (the arrival card), or shows it.
func _add_to_message(text: String) -> void:
	if _message_label.modulate.a > 0.0 and _message_label.text != "":
		text = _message_label.text + "
" + text
	_show_message(text)


func _show_message(text: String) -> void:
	if _message_tween:
		_message_tween.kill()
	_message_label.text = text
	_message_label.modulate.a = 1.0
	_message_tween = create_tween()
	_message_tween.tween_interval(maxf(MESSAGE_SECONDS, text.length() / 18.0))  # time to read a long one (#64)
	_message_tween.tween_property(_message_label, "modulate:a", 0.0, 0.5)


## Placeholder sound: the theme's ambience loops, footsteps vary in sample
## and pitch, and one-off effects share a player.
func _build_audio() -> void:
	Settings.ensure_buses()
	_ambience_player = AudioStreamPlayer.new()
	_ambience_player.bus = "Music"
	_ambience_player.stream = environment_theme.ambience
	_ambience_player.volume_db = AMBIENCE_VOLUME_DB
	add_child(_ambience_player)
	_refresh_place_ambience()

	var steps := AudioStreamRandomizer.new()
	for sound in environment_theme.footstep_sounds:
		steps.add_stream(-1, sound)
	steps.random_pitch = 1.12
	steps.random_volume_offset_db = 2.0
	_footstep_player = AudioStreamPlayer.new()
	_footstep_player.bus = "Effects"
	_footstep_player.stream = steps
	_footstep_player.volume_db = FOOTSTEP_VOLUME_DB
	add_child(_footstep_player)

	_heart_player = AudioStreamPlayer.new()
	_heart_player.bus = "Effects"
	_heart_player.stream = HEARTBEAT
	_heart_player.volume_db = HEARTBEAT_VOLUME_DB
	add_child(_heart_player)

	_music = Music.new()
	add_child(_music)
	_effect_player = AudioStreamPlayer.new()
	_effect_player.bus = "Effects"
	_effect_player.volume_db = EFFECT_VOLUME_DB
	_effect_player.max_polyphony = 2
	add_child(_effect_player)


## The cave's music, or the fortress's on its floor (#54).
func _play_place_music(fade := -1.0) -> void:
	if _music and not _in_combat:
		_music.play_with_fade(fade, "galleries" if Areas.theme(_area) == "galleries" and not _in_opening else ("fortress" if Areas.theme(_area) == "fortress" and not _in_opening else "cave"))


func _play_effect(sound: AudioStream) -> void:
	if sound:
		_effect_player.stream = sound
		_effect_player.play()


func _register_input_actions() -> void:
	for action in KEY_BINDINGS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in KEY_BINDINGS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)


func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("1a2424")
	env.ambient_light_energy = 0.4
	env.fog_enabled = true
	env.fog_light_color = Color.BLACK
	env.fog_density = 0.08
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)


func _build_ui(minimap: Control) -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	# Bleeding vignette (#71): under the HUD, over the view, never in the way.
	_wound_overlay = ColorRect.new()
	_wound_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wound_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wound_material := ShaderMaterial.new()
	wound_material.shader = Shader.new()
	wound_material.shader.code = WOUND_SHADER
	_wound_overlay.material = wound_material
	wound_material.set_shader_parameter("flash", 0.0)
	wound_material.set_shader_parameter("dim", 0.0)
	canvas.add_child(_wound_overlay)
	_ambience = Ambience.new()
	_ambience.main = self
	add_child(_ambience)
	canvas.add_child(_ambience.overlay)
	canvas.move_child(_ambience.overlay, 0)  # under the wound vignette and the HUD
	# Everything except full-screen backgrounds goes inside the safe area.
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui)
	_safe_area = ui
	var held_light:=preload("res://scripts/held_light_view.gd").new()
	held_light.name="HeldLight"
	ui.add_child(held_light)
	held_light.setup(self)

	var map_corner := MarginContainer.new()
	map_corner.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	map_corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_set_margins(map_corner, 16)
	var map_column := VBoxContainer.new()
	map_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_corner.add_child(map_column)
	# Supplies live in the pack, not on the HUD (#10).
	var pack_button := Button.new()
	_pack_button = pack_button
	pack_button.text = "Pack"
	pack_button.custom_minimum_size = Vector2(96, 52)
	pack_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	pack_button.focus_mode = Control.FOCUS_NONE
	pack_button.modulate.a = 0.8
	pack_button.pressed.connect(func(): _set_pack(true))
	# The view (#248, owner 2026-11-17): from above or through the party's
	# eyes, whenever the player likes.
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 8)
	buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view_button = Button.new()
	_view_button.custom_minimum_size = Vector2(96, 52)
	_view_button.focus_mode = Control.FOCUS_NONE
	_view_button.modulate.a = 0.8
	_view_button.tooltip_text = "Switch between the view from above and the party's eyes (V)"
	_view_button.pressed.connect(_toggle_view)
	buttons.add_child(_view_button)
	# One press lights a torch, and its bar shows the light left (owner,
	# 2026-11-22), so neither needs the Pack.
	_torch_button = TorchButton.new()
	_torch_button.party_state = _party_state
	_torch_button.pressed.connect(_quick_torch)
	buttons.add_child(_torch_button)
	buttons.add_child(pack_button)
	map_column.add_child(buttons)
	# Keep Pack at the top-right safe-area anchor in the dungeon and camp.
	# Showing/hiding the map no longer moves the item button.
	map_column.add_child(minimap)
	_update_view_button()
	ui.add_child(map_corner)

	_debug_label = Label.new()
	_debug_label.position = Vector2(16, 16)
	_debug_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	ui.add_child(_debug_label)

	_message_label = Label.new()
	# Across the top, clear of the map, wrapping a long line (a hero's
	# conditions read out, #64) rather than running off the screen.
	_message_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_message_label.offset_left = 260
	_message_label.offset_right = -260
	_message_label.offset_top = 48
	_message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message_label.add_theme_font_size_override("font_size", 32)
	_message_label.add_theme_color_override("font_color", Color("e6dac1"))
	_message_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	_message_label.modulate.a = 0.0
	ui.add_child(_message_label)

	# Touch pad:   [ ↺ ] [ ▲ ] [ ↻ ]
	#                    [ ▼ ]
	var pad_corner := MarginContainer.new()
	pad_corner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	pad_corner.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pad_corner.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_set_margins(pad_corner, 24)
	var pad := GridContainer.new()
	pad.columns = 4
	# The turn and sidestep arrows are drawn, not typed: the web build has no
	# system font to fall back on for ↺ and ↻. Sidesteps (owner playtest,
	# 2026-12-02) keep the party facing ahead.
	for spec in [[TURN_LEFT_ICON, "turn_left"], ["▲", "move_forward"], [TURN_RIGHT_ICON, "turn_right"], ["", ""],
			[STEP_LEFT_ICON, "step_left"], ["▼", "move_back"], [STEP_RIGHT_ICON, "step_right"]]:
		pad.add_child(_make_touch_button(spec[0], spec[1]))
	# Wait (#171): a beat passes where you stand - they come to you.
	var wait_button := Button.new()
	wait_button.text = "Wait"
	wait_button.custom_minimum_size = TOUCH_BUTTON_SIZE
	wait_button.focus_mode = Control.FOCUS_NONE
	wait_button.add_theme_font_size_override("font_size", 20)
	wait_button.modulate.a = 0.75
	wait_button.pressed.connect(_wait)
	pad.add_child(wait_button)
	_wait_button = wait_button
	pad_corner.add_child(pad)
	ui.add_child(pad_corner)
	_touch_pad = pad_corner

	_build_party_cards(ui)
	_build_dialogue_box(ui)
	_build_hint()
	_build_prompt(ui)
	_build_full_map(canvas)
	_pack = PackScreen.new()
	canvas.add_child(_pack)
	_pack.setup(_party_state)
	_pack.visible = false
	_pack.closed.connect(_set_pack.bind(false))
	# The Pack's item card can open under a tutorial card: move it aside (#232).
	_pack._details.visibility_changed.connect(func(): _layout_hint.call_deferred())
	_pack._details.item_rect_changed.connect(func(): _layout_hint.call_deferred())
	_pack.save_and_exit.connect(save_and_exit)
	_pack.used.connect(_show_message)
	_pack.used.connect(func(_m): _refresh_tutorial_hint())
	_combat = CombatScreen.new()
	canvas.add_child(_combat)
	_event_screen = EventScreen.new()
	ui.add_child(_event_screen)
	# A tutorial card waits while an event's own words are up (owner, 2026-11-22).
	_event_screen.visibility_changed.connect(func(): _layout_hint.call_deferred())
	_chest = ChestScreen.new()
	canvas.add_child(_chest)
	_chest.took.connect(_on_chest_took)
	_results = ResultsScreen.new()
	canvas.add_child(_results)
	_build_eyelids(canvas)
	# The coin flip (#77) sits above everything, tutorial cards included.
	var coin_layer := CanvasLayer.new()
	coin_layer.layer = 6
	# Conversations (#122) sit above the screens they follow.
	var talk_layer := CanvasLayer.new()
	talk_layer.layer = 4
	add_child(talk_layer)
	_conversation = ConversationScreen.new()
	talk_layer.add_child(_conversation)
	_quest_log = QuestLog.new()
	talk_layer.add_child(_quest_log)
	_past_map = PastCityScreen.new()
	talk_layer.add_child(_past_map)
	_past_map.chose.connect(_past_site)
	_past_map.closed.connect(func(): _party.locked = false)
	_spoils = SpoilsScreen.new()
	talk_layer.add_child(_spoils)
	_vision = VisionFilter.new()
	add_child(_vision)
	_conversation.vision = _vision
	_pack.open_quests.connect(func(): _quest_log.open(_camp_state))
	add_child(coin_layer)
	var coin := CoinFlip.new()
	coin_layer.add_child(coin)
	_combat.coin = coin
	_combat.place_foe = _place_extra_foe
	_combat.reframe = _clear_of_panel  # a bat landing (#141)
	_combat.keep_clear = _message_label  # tags stay below the top line
	# Settings (#52), above everything, from the Pack or the camp.
	var settings_layer := CanvasLayer.new()
	settings_layer.layer = 8
	add_child(settings_layer)
	_settings = SettingsScreen.new()
	_settings.process_mode=Node.PROCESS_MODE_ALWAYS
	settings_layer.add_child(_settings)
	_settings.closed.connect(_update_wound_dim)
	_settings.closed.connect(_apply_view)  # the view may have changed (#248); not mid-fight
	_settings.closed.connect(func(): _camp.animate_lights = Settings.get_value("flashes"))
	_pack.open_settings.connect(func(): _settings.open())
	var pause_layer:=CanvasLayer.new()
	pause_layer.layer=7
	add_child(pause_layer)
	_pause_menu=PauseMenu.new();pause_layer.add_child(_pause_menu)
	_pause_menu.options_overlay=_settings
	_pack.open_menu.connect(_open_pause_menu)
	_pause_menu.options_requested.connect(func():_settings.open())
	_pause_menu.save_requested.connect(func():
		_pause_menu.finish()
		save_and_exit())
	_event_screen.coin = coin
	_camp = CampScreen.new()
	canvas.add_child(_camp)
	_camp.save_and_exit.connect(save_and_exit)
	_camp.open_settings.connect(func(): _settings.open())
	_camp.open_pack.connect(_set_pack.bind(true))
	canvas.move_child(_pack, _camp.get_index())  # just above the camp, so it opens there too (#229)
	_camp.conversation = _conversation  # people at camp with news (#123)
	_preparation = PreparationScreen.new()
	canvas.add_child(_preparation)
	minimap.pressed.connect(_set_full_map.bind(true))
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


## The living city behind the portal (2026-12-02, past_city.gd) ---------------

## Arriving somewhere in the past: the Square opens its map (after a crossing,
## a mission or being carried out); a mission remembers how it began.
func _past_arrival(id: String, arrival: Arrival, previous: String) -> void:
	if not Areas.in_past(id) or _in_opening:
		return
	var past: Dictionary = PastCity.state(_camp_state)
	if id != "past":
		if previous == "past":  # a mission begins
			past["mission"] = id
			past["standing"] = _party_state.living_members().map(func(h: Companion): return h.display_name)
			past["pack"] = PastCity.snapshot(_party_state.supplies)
		return
	past["mission"] = ""
	var note := _past_note
	_past_note = ""
	if note == "" and arrival == Arrival.FROM_ABOVE:
		note = "Back through the archway, into the living city." if past["crossed"] else "You step through. The hum of the archway fades behind you. This is the square you crossed in the ruins, but the fountain runs, lamps are lit along the colonnade, and nobody here has heard of a fall. An attendant in pale linen is already coming down the Sanctuary steps to meet you."
		past["crossed"] = true
	elif note == "":
		var settled: Dictionary = PastCity.settle(_camp_state, previous)  # a mission done (2026-12-03)
		note = settled["note"]
		if settled["gold"] > 0:
			_party_state.supplies.gold += settled["gold"]
			_party_state.supplies.changed.emit()
		_refresh_escort()
	var card: String = PastCity.advance_chapter(_camp_state)  # the city moves on (chapter 2, 2026-12-03)
	if card != "":
		note = (note + "

" if note != "" else "") + card
	var talk: String = PastCity.reveal_talk(_camp_state)  # H06: the attendant's piece, once
	if talk != "":
		note = (note + "

" if note != "" else "") + talk
	_open_past_map.call_deferred(note)


## H05's events with their names and numbers filled in (PastCity.fill_in). A
## copy: the event's choices and outcomes keep their flags.
func _past_event_text(event: RoomEvent) -> RoomEvent:
	if not (event.clue + str(event.choices.map(func(c): return c.label))).contains("{") and not event.choices.any(func(c): return c.outcomes.any(func(o): return o.text.contains("{"))):
		return event
	var copy: RoomEvent = event.duplicate(true)
	copy.clue = PastCity.fill_in(_camp_state, copy.clue)
	for choice: EventChoice in copy.choices:
		choice.label = PastCity.fill_in(_camp_state, choice.label)
		for outcome: EventOutcome in choice.outcomes:
			outcome.text = PastCity.fill_in(_camp_state, outcome.text)
	return copy


## After a room event in the past: H03's defenders, once found, follow the
## party (2026-12-03).
func _past_after_event() -> void:
	if Quests.has_flag(_camp_state, PastCity.DEFENCE, "found") and not Quests.has_flag(_camp_state, PastCity.DEFENCE, "escorting") 			and Quests.stage(_camp_state, PastCity.DEFENCE) == Quests.Stage.ACTIVE:
		PastCity.start_escort(_camp_state)
		_refresh_escort()
		_tip("past_escort", "The defenders follow behind your back row. Foes that reach past your front row can strike them; get at least one back up the stair alive.")


## The city map: its places and what they offer (past_city_screen.gd).
func _open_past_map(note := "") -> void:
	if _area != "past" or _ending or _in_combat:
		return
	_party.locked = true
	_past_map.open(PastCity.sites(_camp_state, _party_state), note)


## A place on the city map, chosen.
func _past_site(id: String) -> void:
	var past: Dictionary = PastCity.state(_camp_state)
	var supplies = _party_state.supplies
	var said := ""
	match id:
		"sanctuary":
			PastCity.renew(_party_state)
			past["treatments"] += 1
			Sounds.play(self, "level_up", -12.0, 0.0)
			said = "The attendant settles you on clean linen in a quiet ward. Warmth, then sleep. You wake whole: wounds closed, old injuries gone, as if they'd never been."
			if not past["mother"]:  # the mother and her baby (chapter 1, 2026-12-03)
				past["mother"] = true
				said = "In the doorway a young mother waits with a baby who has stopped crying, which is worse. The attendant takes him from her arms without a word and carries him inside; in a little while he is brought back pink and furious, and she laughs out loud.

" + said
		"sanctuary_small":  # H06: the Keepers' small flow (2026-12-03)
			if not past["revealed"]:
				return
			PastCity.renew_limited(_party_state)
			said = "The attendant takes you to a side room where the water runs from an older, plainer basin. It's slow, and it only goes so far: you're on your feet, no more. Nobody else is lying on a cot for it."
		"lodging":
			if supplies.gold < PastCity.LODGING_PRICE:
				return
			supplies.gold -= PastCity.LODGING_PRICE
			PastCity.lodge(_party_state)
			said = "A night behind a locked door, a hot meal, the city quiet outside. Rested, though old injuries ache as they did."
		PastCity.ERRAND, PastCity.DEFENCE, PastCity.CLINIC, PastCity.REAR:  # story missions (2026-12-03)
			var taken: Dictionary = PastCity.take_mission(_camp_state, id)
			if taken["area"] != "":
				_past_map.finish()
				Sounds.play(self, "stairs_down", -6.0, 0.0)
				_go_to_area(taken["area"], Arrival.FROM_ABOVE)
				return
			if taken["said"] == "":
				return
			said = taken["said"]
		"patrol":
			_floors.erase(Areas.key("past_ward"))  # a fresh patrol each time (2026-12-03)
			_past_map.finish()
			Sounds.play(self, "stairs_down", -6.0, 0.0)
			_go_to_area("past_ward", Arrival.FROM_ABOVE)
			return
		"home":
			_past_map.finish()
			Sounds.play(self, "stairs_up", -6.0, 0.0)
			_go_to_area("temple", Arrival.FROM_BELOW, "past")
			return
		_:
			if id.begins_with("gift:"):  # the Sanctuary's lasting gift (2026-12-03)
				var hero: Companion = _party_state.members[int(id.trim_prefix("gift:"))]
				var size: int = PastCity.give_gift(_camp_state, hero)
				if size == 0:
					return
				Sounds.play(self, "level_up", -8.0, 0.0)
				said = "The attendant lays a hand flat on %s's chest and holds it there. Warmth, deeper than healing, and something settles that wasn't there before. (+%d maximum health, for good)" % [hero.display_name, size]
			elif id.begins_with("triage:"):  # H03's choice outside the Sanctuary
				said = PastCity.choose_triage(_camp_state, _party_state, id.trim_prefix("triage:"))
				if said == "":
					return
				var card: String = PastCity.advance_chapter(_camp_state)
				if card != "":
					said += "

" + card
			elif not id.begins_with("buy:") or int(id.trim_prefix("buy:")) >= PastCity.STALL_OPEN.get(PastCity.chapter(_camp_state), 1):
				return
			if id.begins_with("buy:"):
				said = _past_buy(int(id.trim_prefix("buy:")))
				if said == "":
					return
	supplies.changed.emit()
	_refresh_cards()
	_save_now()
	_past_map.say(said, PastCity.sites(_camp_state, _party_state))


## Buying at the Square's stall. Returns what was said, "" if it couldn't.
func _past_buy(i: int) -> String:
	var supplies = _party_state.supplies
	var item: SupplyItem = PastCity.STALL[i]
	var price: int = maxi(1, item.price)
	if supplies.gold < price or supplies.room_for(item) <= 0:
		return ""
	supplies.gold -= price
	supplies.add(item)
	Sounds.play(self, "coins", -8.0, 0.05)
	return "You buy %s." % item.display_name.to_lower()


## Beaten in the past (owner chose rule B, 2026-12-02): the watch carries the
## party out to the Sanctuary, where they wake healed, unasked. The mission is
## failed for good, and what it found is lost. Only those standing when it
## began come back; the dead from before stay dead.
func _carried_out() -> void:
	var past: Dictionary = PastCity.state(_camp_state)
	var was := _area
	var standing: Array = past.get("standing", [])
	for hero: Companion in _party_state.members:
		if hero.health <= 0 and (hero.main_hero or hero.display_name in standing):
			hero.health = 1
	var lost: Array[String] = PastCity.lose_finds(_party_state.supplies, past.get("pack", {}))
	var failed: String = PastCity.beaten(_camp_state, was)  # the story mission fails for good; the rescue uses the gift
	_refresh_escort()
	PastCity.renew(_party_state)
	past["treatments"] += 1
	past["carried"] += 1
	_party.locked = false
	_past_note = "The watch found you in %s and carried you up to the Sanctuary. You wake on clean linen, whole again. The attendant says you were lucky.%s%s" % [
		Areas.area_name(was).replace("The ", "the "), failed, (" What you found down there is gone: %s." % ", ".join(PackedStringArray(lost))) if not lost.is_empty() else ""]
	_refresh_cards()
	_go_to_area("past", Arrival.FROM_BELOW, was)


## Keeps the HUD out from under the iPhone's camera cutout, rounded corners
## and home bar. On desktop there's nothing to avoid.
func _apply_safe_area() -> void:
	var insets := _safe_area_insets()
	for menu in [_settings, _quest_log, _pause_menu, _past_map]:
		if menu: menu.set_safe_area(insets)
	for control: Control in [_safe_area, _full_map_margin, _pack.content, _combat.content, _results.content, _preparation.content, _chest.content, _camp.content]:
		control.offset_left = insets.x
		control.offset_top = insets.y
		control.offset_right = -insets.z
		control.offset_bottom = -insets.w


## Left, top, right, bottom insets in UI pixels.
func _safe_area_insets() -> Vector4:
	return SafeArea.insets(get_viewport(), simulate_phone_safe_area)


## Full-screen sketch with self-explanatory symbols; tapping anywhere closes it.
func _build_full_map(ui: CanvasLayer) -> void:
	_full_map = Control.new()
	_full_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_full_map.mouse_filter = Control.MOUSE_FILTER_STOP
	_full_map.gui_input.connect(func(event: InputEvent):
		if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			_set_full_map(false))
	ui.add_child(_full_map)

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.03, 1.0)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_map.add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_margins(margin, 24)
	_full_map.add_child(margin)
	_full_map_margin = margin
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)

	var header:=HBoxContainer.new()
	column.add_child(header)
	_full_map_title = Label.new()
	_full_map_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_full_map_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_full_map_title.add_theme_font_size_override("font_size", 28)
	_full_map_title.add_theme_color_override("font_color", Color("e6dac1"))
	header.add_child(_full_map_title)
	_full_map_close=Button.new()
	UiTheme.Brass.apply(_full_map_close,UiTheme.Brass.Edge.RIGHT,6)
	_full_map_close.text="Close"
	_full_map_close.custom_minimum_size=Vector2(96,52)
	_full_map_close.pressed.connect(_set_full_map.bind(false))
	header.add_child(_full_map_close)

	_full_map_view = Minimap.new()
	_full_map_view.full_view = true
	_full_map_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_full_map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_full_map_view)

	var hint := Label.new()
	hint.text = "Tap anywhere or press M to close"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.5))
	column.add_child(hint)
	_full_map.visible = false


## Portrait cards along the bottom-left, one per party slot.
func _build_party_cards(ui: Control) -> void:
	var corner := MarginContainer.new()
	corner.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	corner.grow_vertical = Control.GROW_DIRECTION_BEGIN
	corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_margins(corner, 16)
	ui.add_child(corner)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	corner.add_child(row)
	for i in PartyState.MAX_MEMBERS:
		var card := PartyCard.new()
		row.add_child(card)
		_cards.append(card)
		card.tapped.connect(func(c): _show_message(c.condition_words()))  # #64
		card.row_tapped.connect(_swap_row)
	_party_state.changed.connect(_refresh_cards)
	_refresh_cards()
	# The builders' escort (#189): who follows, and how hurt, above the cards.
	_escort_label = Label.new()
	_escort_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_escort_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_escort_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_escort_label.add_theme_font_size_override("font_size", 16)
	_escort_label.add_theme_color_override("font_color", Color(0.93, 0.78, 0.5))
	_escort_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_escort_label.add_theme_constant_override("outline_size", 6)
	ui.add_child(_escort_label)
	_party_state.rested.connect(func():
		_camp_state.rest_builders()
		_refresh_escort())
	_refresh_escort()


## The builders' line above the party cards, sat just over the cards.
func _refresh_escort() -> void:
	if not is_instance_valid(_escort_label):
		return
	var text: String = _camp_state.builders_text()
	text = "Builders: " + text if text != "" else ""
	if PastCity.escort_text(_camp_state) != "":
		text = "Defenders: " + PastCity.escort_text(_camp_state)  # H03's wounded (2026-12-03)
	_escort_label.text = text
	_escort_label.visible = text != ""
	var cards_top := 0.0
	if not _cards.is_empty() and is_instance_valid(_cards[0]):
		cards_top = _cards[0].get_parent().get_parent().size.y
	_escort_label.offset_left = 20
	_escort_label.offset_bottom = -maxf(cards_top, 140.0) - 2


## After a fight (#189): a builder who fell ends the escort.
func _builders_after_fight() -> void:
	var fallen: Array = _camp_state.builders_after_fight()
	var defenders: Dictionary = PastCity.escort_after_fight(_camp_state)  # H03 (2026-12-03)
	_refresh_escort()
	if not fallen.is_empty():
		_show_message("%s is dead. The other builder won't go on, and slips back up the scouts' marks. Garran will need new builders." % " and ".join(PackedStringArray(fallen)))
	elif not defenders["fallen"].is_empty():
		_show_message(("%s is dead. " % " and ".join(PackedStringArray(defenders["fallen"]))) + (defenders["note"] if defenders["note"] != "" else "Keep the other one alive."))


func _refresh_cards() -> void:
	for i in _cards.size():
		var card = _cards[i]
		if i < _party_state.members.size():
			var hero: Companion = _party_state.members[i]
			if not hero.changed.is_connected(card.refresh):
				hero.changed.connect(card.refresh)
			if not hero.learned_skill.is_connected(_on_skill_learned):
				hero.learned_skill.connect(_on_skill_learned.bind(hero))
			card.show_row = _party_state.members.size() > 1
			card.show_companion(hero)
		else:
			card.show_empty()
		# The escape is Mara's alone: no empty slots on screen (#69).
		card.visible = i < _party_state.members.size() or not _in_opening


## Centred yes/no box for deliberate choices like descending. Big buttons
## for touch; Enter/Escape also answer.
func _build_prompt(ui: Control) -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(center)

	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	_prompt_label = Label.new()
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 28)
	_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # a lair's warning is long (#145)
	_prompt_label.custom_minimum_size.x = 640
	box.add_child(_prompt_label)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	box.add_child(buttons)
	for spec in [["Go", true], ["Stay", false]]:
		var button := Button.new()
		button.text = spec[0]
		button.custom_minimum_size = Vector2(140, 72)
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 28)
		button.pressed.connect(_answer_prompt.bind(spec[1]))
		buttons.add_child(button)
		_prompt_buttons.append(button)
	_prompt_choices = buttons  # _choose adds its own buttons alongside
	_prompt = center
	_prompt.visible = false
	_prompt.visibility_changed.connect(func(): _layout_hint.call_deferred())


## Holding the button holds the action, exactly like holding the key.
## A phone, or a tablet playing in the browser (an iPad's Safari reports
## itself as a Mac, so ask the screen rather than the system).
func _is_touch() -> bool:
	return OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())


## `label` is a short text or an icon.
func _make_touch_button(label, action: String) -> Control:
	if action.is_empty():
		var spacer := Control.new()
		spacer.custom_minimum_size = TOUCH_BUTTON_SIZE
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return spacer
	var button := Button.new()
	if label is Texture2D:
		button.icon = label
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		button.text = label
	button.custom_minimum_size = TOUCH_BUTTON_SIZE
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 36)
	button.modulate.a = 0.75
	button.button_down.connect(Input.action_press.bind(action))
	button.button_up.connect(Input.action_release.bind(action))
	return button


func _set_margins(container: MarginContainer, pixels: int) -> void:
	for side in ["left", "top", "right", "bottom"]:
		container.add_theme_constant_override("margin_" + side, pixels)
