class_name EnemyType
extends Resource
## A kind of enemy (#14, #15): its look and fighting numbers.
## Definitions live in `data/enemies/*.tres`; a fight creates instances.
## Numbers are first guesses to tune.

@export var display_name := "Enemy"
## A Node3D scene with an AnimatedSprite3D named "Sprite" that has
## "idle", "attack" and "hurt" animations (see art/enemies/).
@export var scene: PackedScene
## A 3D model for the same foe (#251): shown instead of `scene` while the
## "enemy_models" setting is on. `scene` stays as the sprite fallback.
@export var model: PackedScene


## The art to show for this foe: the 3D model if there is one and models
## are on, else the sprite scene.
func view_scene() -> PackedScene:
	if model and load("res://scripts/settings.gd").get_value("enemy_models"):
		return model
	return scene
@export var max_health := 6
@export var damage_min := 1
@export var damage_max := 3
## Chance to hit before a defending target halves the damage.
@export_range(0.0, 1.0) var accuracy := 0.7
## Higher acts earlier in the round.
@export var initiative := 10
## Chance that a hit also leaves a lasting injury.
@export_range(0.0, 1.0) var injury_chance := 0.1
@export var injuries: Array[Injury] = []
## Verb used in the combat log ("The rat bites Mara").
@export var attack_verb := "attacks"

## How it fights (#15). See combat_state.gd for what each does.
enum Tactic {
	BASIC,  ## attacks anyone; respects a defender
	DARTING,  ## goes for the weakest; may flee when badly hurt (rats)
	WEB_AND_VENOM,  ## opens with a web, bites poison; ignores defenders (spiders)
	CUNNING,  ## flanks whoever isn't defending; shields up when hurt (goblins)
	ARCHER,  ## shoots from the back row, reaching anyone (goblin archer, #44)
	GUARD,  ## shield wall: goblins behind it take half damage (goblin guard)
	QUEEN,  ## calls guards, screeches, and her cleaver is decided by the coin
	RUSHER,  ## rushes, then catches its breath (great rat, #47)
	DRUMMER,  ## beats a war drum: the others hit harder next (goblin drummer)
	SWOOPER,  ## in the air (only reach hits it), swoops at anyone, lands, rises (cave bat, #140)
	BRUTE,  ## swings, winds up a heavy blow, then recovers - wide open (goblin brute)
	BLOAT,  ## drifts and puffs; swells when hurt; bursts gas over the party when it dies (gas-bloat)
	GRABBER,  ## grabs a hero, who can't act until it's hit; swings its pick (hollow miner)
	CURLER,  ## bites, then curls up: blows barely scratch it until it unfolds (rock beetle)
	TRAPPER,  ## sets a snare (the hero acts last next round), then throws (goblin trapper)
	DRAINER,  ## drinks the party's light - lantern oil or a torch's life (lamp-eater)
	PACK,  ## lunges at the weakest; hits harder while another of its pack stands (breach hound)
	BROOD,  ## calls hatchlings once, bites with venom, rages below half health (Broodmother)
	CAPTAIN,  ## rallies an ally behind a raised guard, winds up, strikes (gate captain)
	# Slice 2's deep monsters (#150, owner-approved plan 2026-10-26).
	LUNGER,  ## bites, then a long jaw-stretching lunge that reaches the back row (Underhound)
	HYDRA,  ## three heads, one hide: a bite per head; losing a head throws it off balance (Borrowed Pack)
	SHEPHERD,  ## births an unfinished hound every other turn until its cage is empty (Marrow Shepherd)
	# The Buried City's own (2026-11-27).
	CHOIR,  ## keens (everyone's nerves fray), then strikes from the back row, in turn (Choir of One)
	# The Fungal Hollows' own (#320, owner 2026-11-30).
	RISER,  ## slow staff swings; the first time it falls the cords drag it up again, unless it was smashed or burned (Shelfbound)
	SPORER,  ## quick cuts; struck up close, its growth may burst spores in the striker's face (Fallen Explorer)
	SENTINEL,  ## sweeps the whole front row, braces behind its plate every third turn (Hollow Sentinel)
	KNIGHT,  ## guards with its leaf shield once struck, thrusts at the back row, blooms once (the Flower Knight)
	# The ruined city's Court (owner story, 2026-12-02).
	VAMPIRE,  ## bites, and drinks: a bite that lands heals it; light burns its eyes; badly hurt, calls its summons once (Court vampires)
}
@export var tactic := Tactic.BASIC
## Shown when the fight starts: a hint at how it fights.
@export var intro := ""
## Where a find on its body comes from (#148), "%s" for the item ("a
## silver locket"): goblins steal, beasts drag things to their nests,
## spiders wrap old meals. Not the hollow miner's pick, which has its own.
@export var loot_line := ""
## Gold dropped when beaten, min-max (goblins carry purses, #42).
@export var purse := Vector2i.ZERO
## Armour (owner, 2026-10-31, #192): taken off each of the party's blows
## (at least 1 gets through). A blunt weapon ignores 1; a blade does +1 to
## a foe with none.
@export var armour := 0
## "goblin", "beast" or "breach": what a goblin-bane or hound-breaker
## weapon bites into.
@export var family := ""
## Slow on the map (#171, owner 2026-10-31): it moves only every other beat,
## so a party can outrun it. Hounds and the like keep pace.
@export var slow := false
## A thrown torch (#115, owner 2026-10-19): beasts that fear fire flee from
## it; goblins stand their ground and are burned instead.
@export var fears_fire := true
## Threat points (#47): an encounter's cost; XP is 4 per point. 0 for the
## opening's scripted enemies.
@export var threat := 1
## Where it stands in a fight (#72): back-row enemies can only be hit with
## reach until the front row is down.
@export_enum("front", "back") var row := "front"
## Attacks reach the heroes' back row (a spider drops from above).
@export var reach_back := false
## Shoves the party (owner, 2026-12-01): every third turn, a blow that drives
## the party back a step, into a wall or spikes if one's behind.
@export var shoves := false
## The Executioner (owner playtest, 2026-12-02): its heavy blow comes as one
## of several wind-ups, each with its own answer (CombatState.WINDUPS).
@export var windups := false
## Spiders: chance to web again after a bite, and whether bites poison.
@export_range(0.0, 1.0) var web_chance := 0.25
@export var venomous := true
## Venom per tick for a bite that poisons (a venom spider's is worse, #140).
@export var venom_damage := 1
## Who it calls into the fight (the queen's guards, #44).
@export var summons: EnemyType
## Placeholder look until its own art exists: a tint and a size for the
## shared sprite (#99).
@export var tint := Color.WHITE
@export var sprite_scale := 1.0
## Seconds into its 3D model's attack clip when the blow lands (#257): the
## hit, sound and damage wait for it, so a slow windup reads. 0 = at once.
@export var strike_delay := 0.0
## Something it may leave behind when beaten (a hollow miner's pick, #140).
@export var drop: SupplyItem
@export_range(0.0, 1.0) var drop_chance := 0.0


## The line for gear or a trinket found on it (#148).
func loot_text(item: String) -> String:
	var line := loot_line if loot_line.contains("%s") else "Near the fallen " + display_name.to_lower() + ": %s."
	return line % item
