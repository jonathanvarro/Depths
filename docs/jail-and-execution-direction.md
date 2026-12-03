# Jail and Execution Halls direction (#317)

Owner direction, 2026-11-28: Jail next, followed by Execution Halls. The Jail
continues the fitted solid Fortress style, with cold dressed stone, iron cells,
dirty straw, wall shackles, jailer's desk/keys, and anonymous abandoned belongings.
Reuse existing verified CC0/production pieces and retain puzzle/loot/save authority.

The owner wants **a fair amount of blood in the Execution Halls**, referencing
the intensity of the Butcher's hall in Diablo 1. Blood-heavy stained masonry,
pools and signs of repeated use are the direction. This replaces the earlier
brief's restrained "dark and implied" blood gutters.

The owner's references and accepted role concepts have now led to #339's
[sharper character revisions and modular dressing/blood sources](jail-execution-sharp-art.md).
The owner approved these paintings on 2026-12-01; final arena composition remains separate.
Jail environment/prop work can proceed independently. New living-prisoner quests,
recruits, torture mechanics and boss identity remain separate design decisions.

## Jail implementation

`themes/jail.tres` has a cold stone/dirty-floor finish using unchanged retained
paintings, solid iron passage grilles and a clearable masonry/bent-bar blockage.
Eleven original GLBs and ten scenes in `art/props/jail-production-v1` supply
closed/open/broken cells, closed/open shackles, key-present/empty desk, straw
pallet, belongings and confiscated storage. Anonymous remains reuse the CC0 bones.
Physical UVs, vertex colours and opaque worked-prop materials follow the Fortress.

`jail_dressing.gd` places pieces at real wall faces, keeping floor furniture out
of fights/quest sites/interactions and preserving .32m centre travel clearance.
Main selects this theme only for the Jail; the Execution Halls retain their
existing placeholder until the source proposals are converted and integrated. Existing area IDs,
layout, encounters, music/sound gains and save schema are preserved.

The puzzle adapter gains an optional area argument. In the Jail, the existing
key puzzle uses a cell grille and the jailer's desk. Saved `held` and `open`
flags choose the correct appearances before ready; pickup leaves the desk and
ledger in place. The action text matches that visible source. Other areas and
other puzzle kinds keep their existing art/logic. No new key/reward rule.

The existing generator did not fit a key puzzle in nine of sixteen checked
Jails, despite its key chance being 1.0. This is a separate generation issue
in #318; the art pass preserves its layout/solvability behavior.

## Verification and private review

`tools/jail_production/check.gd`: actual imports/hashes/physical UVs/colours/
budgets, exclusive states before ready, invalid requests, exact still/material
assignment, real closed/open/broken ray clearance in four orientations, actual
Main pickup/locked-cell/opening, saved held/open reload, paired returns and the
existing Execution Halls warning. Desktop and three phone-shaped native captures.

`placement_check.gd`: sixteen actual Jail maps, all five dressing families,
actual rendered floor/roof/walking bounds, interaction/fight exclusions,
deterministic rebuilds and unchanged puzzle solvability. Existing area-network
checks pass. The Windows release continues a separate private Jail save and
asserts the actual theme, held keys, empty desk and open grille at runtime.
`--verify-jail` emits read-only metadata for that export check.

Reports, unchanged native captures, separate editable masters and private-save
play launcher: `build/local-jail-production-v1/inspector.html` and START_JAIL.cmd.
Godot 4.7.2 Mobile, isolated desktop/profile/cache; owner saves/settings and active
screen are untouched. Physical iPhone performance and owner style review remain.

## Owner playtest of the Execution Halls (2026-12-02)

The owner played the private review save (`tools/execution_blood/make_execution_save.gd`).
Verdict: "this looks amazing visually"; the music is excellent; the fight is fun.

Fixed the same day:

- A hard-edged see-through layer crossed the floor, steps, walls and props: the low exploration
  mist's flat sheets. The mist now fades softly against anything solid (all areas).
- Mist may veil the floor blood ("otherwise it stands out oddly"): floor decals draw under it.

Still to do (owner's notes, in their order):

1. Ceiling dressings (hanging bones, chains) can be converted to 3D. Done the same day: trophies, litter
   and the marked stone are 3D (`docs/goblin-camp-props-3d.md`).
2. The wall-torch flame animation could burn better.
3. Rubble stands out, mostly its texture painting.
4. Goblin animations are a little simplistic; improve them.
5. Boss fight proposals: done the same day (owner chose "Yes, boss fight"; see below).
6. Final polish: dress the approach hallway with torture chambers, mostly for looks.

### The Executioner's fight, as built (2026-12-02)

- **Wind-ups** (`EnemyType.windups`, `CombatState.WINDUPS`, `_wind_up`): his heavy blow is one
  of four, each marking the tiles it sweeps around the party (relative to the party facing him)
  and naming its answer in the intent line: cut across your right (step left), across your left
  (step right), low and wide (back away), or a shoulder charge through everything (Brace).
  Never the same twice running. It ignores the walls: standing with rock at your side or back
  is the party's own risk (owner, 2026-12-02). A committed
  wind-up swings whatever the party does, so a step the wrong way still takes it. Bracing
  turns aside only the charge; against the others it softens the blow as a normal guard.
  The sweep hits his own goblins too: any other foe on a marked tile takes a heavy blow
  (`CombatState._cleave`).
- **Shove** (`CombatState.unit_shove(dir)`): no button (owner, 2026-12-02): walking into a foe
  on the map, with any movement key, is the party's action and drives it a cell that way
  (Main's field `step_check` -> `CombatScreen.field_shove`). A brute catching its breath always goes; set and ready, big foes (threat 10+, or
  shovers) budge 25% of the time, others 70%. Open floor: it staggers back. Rock: 2 damage.
  A spiked wall: 5 damage and it hangs there, pinned (`Intent.PINNED`) for two of its turns,
  doing nothing and taking double from every blow. Works on any foe on the map; before,
  walking into a foe only bumped.
  The Execution Halls get 10 spiked faces (`Spikes.MOST_IN`), mostly round the arena.
- **The arena** (Main `_arena_fight`, `_field_hold`, `ARENA_LEAVE`): in a lair's boss fight
  the boss and his guards fight only inside the arena room. Step out and they hold; stay out
  two beats and they go back to their post: you got away, and the whole group stands there
  again next time (`CombatState.standing`).
- **Sidesteps**: Q/E and two new pad buttons (`art/ui/controls-v1/step-left/right.svg`) step
  sideways while still facing ahead, everywhere, not just in fights.
- **Danger edge**: a wide red glow fading inward from the screen's edge (about a sixth of the
  way in) that fades in when you stand on a marked tile, in place of the thin border.
- His name is now **Executioner** (`data/enemies/headsman.tres`; the file keeps its id).
- **His own model** (2026-12-02): made from his approved painting, with a held stance for each wind-up, the blow that
  follows from it, and a pinned pose on the spikes. It replaces the goblin-brute stand-in. See `docs/executioner-3d.md`.

Check: `tools/execution_fight_check.gd` (50 checks; with an output folder on the hidden
desktop it also captures a wind-up and the real fight panel).
