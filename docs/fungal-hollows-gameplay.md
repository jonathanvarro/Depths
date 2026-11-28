# Fungal Hollows gameplay proposal (#304)

Owner requested this design pass on 2026-11-28. This is a concrete first-playtest
proposal based on the owner's approved regional direction and #306's concepts.
The numerical rules below are recommendations awaiting owner review, not new
approvals or implemented balance. No live rules, resources or saves change here.

## The experience

The Hollows offer a tempting reprieve from the descent: pockets of living light,
quiet movement and a chance to steady one exhausted companion. The cost moves
from constant fuel and nerves toward recognising dangerous growth, choosing a
route, spending time/tools and deciding whether relief is worth poisoning someone.

The route remains Damp Caves -> Fungal Hollows -> optional Grove, returning to
the Damp Caves. The Grove is an exceptionally difficult optional lair. Relief
does not require entering it, and its rewards do not gate the main descent.

## 1. Living light

Only explicitly authored **glow beds** provide useful light. In their marked
cells, automatic light use gives **Steady** visibility and combat accuracy,
and pauses carried lantern/torch consumption. It never refills oil or torch
life. Ordinary small luminous mushrooms and the fairy light remain decoration.

At a glow bed the party automatically banks its carried flame; it resumes on
leaving. A contextual **Use carried light here** action lets the player use
their actual carried source/band at the normal fuel rate, for example to gain
Bright accuracy. Leaving that pocket resets the override to automatic. No new
global light-management screen. With no usable carried light, the action is
disabled. A full but banked lantern does not grant free Bright light.

- Lit cells reveal nearby map cells under the existing lit-map rules. They do
  not reveal an entire room/floor or grant sight through walls.
- The same effective band serves rendering, map, trap inspection, strain,
  combat accuracy, HUD and first-person encounters. Combat in the same lit
  cells retains the bed's Steady light and fuel saving. A dark stage must
  communicate the same effective light; a wandering fight uses its actual
  battlefield, not a stale exploration position.
- Holy light retains its existing finite Bright effect. Its duration, poison,
  hunger, effects and encounter timers continue in a pocket. Only fuel pauses.
  Explicit fuel costs such as flare/torch clearing still consume their stated
  amounts. Do not implement this by repeatedly refreshing Holy light.
- Steady light removes darkness pressure but gives no passive strain healing.
  The bed alone therefore cannot recover strain by waiting. Ordinary bright
  personal light/Holy light retain their existing benefits and costs/duration.
- A bed's coverage is a saved set of reachable floor cells, bounded by the
  room/line of sight and closed barriers. No spherical glow through adjacent
  stone walls. Only that coverage grants the benefit. Check departure/arrival
  and every actual time tick; multi-cell movement/retreat must not apply the
  starting pocket to an entire journey.
- Show **Fungal light · Steady · fuel saved** in the existing light/status area.
  Leaving restores the actual carried-source label. Shape and text distinguish
  this light; colour or animation alone never carries the rule.

Target about **40–50% of an ordinary round trip's walking time** under glow,
with dark links still requiring planning. This is a measured layout target,
not a multiplier on the whole floor. Guarantee an entrance pocket and at
least one interior pocket on a route toward the Grove threshold; seek two
additional pockets where the map fits them. Show the next pocket from some
approaches, not all. No hazardous entry toll for using the entrance light.

## 2. Strain becomes a choice

For the Hollows, replace the current **1.35 spore strain multiplier with 1.0**,
regardless of class. Keep the existing time, darkness, hunger, wounds, injury,
combat shock, Resolve, formation and boon rules. In particular, do not globally
halve damage shock or make the whole floor a safe rest. No passive airborne
spore tax. Update the arrival/formation copy that currently promises Mage
immunity to that tax. Sparse wall lanterns can remain: real glow beds supply
the useful light instead.

Provide **two calming beds, one dose each**, separate from ordinary light beds.
Each dose treats **one chosen conscious companion**, cannot be carried away,
and is consumed once per generated floor instance. Waiting or returning from
the Grove does not replenish it. The existing new-day regeneration policy can
produce new beds; do not add a separate daily timer.

| Choice | First-playtest result | Cost |
| --- | --- | --- |
| Take the raw dose | Ease 20 strain; apply fungal poison: 4 total health over 8 time | 2 time; one bed charge |
| Prepare with antidote | Same relief, no fungal poison | 2 time; one antidote; one bed charge |
| Leave it | Keep the dose for later | No charge or item spent |

This uses the existing deliberate-relief behavior: it also ends current panic.
At very high strain that can exceed a literal 20-point reduction; retain that
rule and show **Ease 20 strain; ends panic**. Do not silently cap its benefit
or claim the resulting state remains Panicking. Natural strain can rise again.

Before confirmation show the recipient, relief, exact damage/timing and costs:
**Mara: ease 20 strain, ends panic. Poison: 4 health over 8 time. Costs 2 time.**
Warn explicitly if the full remaining damage could fell that hero. Apply the
normal action time first, revalidate that the selected hero remains conscious,
then atomically spend charge/antidote and apply the result. Cancellation,
missing supplies or an invalid recipient never spends the charge. Do not let
the player take another raw dose while already fungus-poisoned; the safe
preparation remains available with its stated cost and preserves any existing
poison. A bed is not a poison cure.

Existing Calming herbs remain the portable, safe **party-wide 20 relief** for
2 time. The local single-recipient dose does not replace their value. No new
food, brew-identification gamble, dependency meter or harvestable trading loop.

## 3. One bounded fungal poison condition

Reuse the poison visual language and antidote item, with a persistent
party-owned **fungal poison** condition. This needs new support: current
spider venom is owned by CombatState and does not serve exploration poisoning.
Do not represent poison as unlabelled negative healing or a curse.

- Each affected hero takes **1 health at 2, 4, 6 and 8 elapsed time** after
  exposure. It uses game time, never wall-clock time. Opening menus/reading
  choices cannot cause extra ticks. Combat's ordinary round time counts once.
- Track remaining ticks and time to next tick. A second fungal exposure
  refreshes to at most four remaining ticks; it adds no parallel damage stream.
  Already suffered damage is not undone. Different heroes keep separate state.
- One antidote clears all remaining fungal poison on one selected hero before
  its 1-time use cost elapses, outside or inside combat. When that hero also
  has ordinary combat venom, the same antidote clears that venom too. Ordinary
  spider venom retains its current two-turn/refresh behavior; it is not
  silently converted to a persistent eight-time condition.
- Existing health-loss strain applies once to actual lost health. Deliberate
  raw-dose poisoning and these fungal contact hazards do not also fire the
  generic trap fall, +15 lead/+7.5 party shock or new injury. Ordinary mechanical
  traps elsewhere keep their existing shock/handling.
- Save/reload, combat start/end, retreat and floor travel cannot erase the
  condition or reset its next-tick clock. No damage from rendering callbacks.
  If travel/rest completes pending effects, settle the remaining toxin through
  the ordinary elapsed-time authority before arrival/rest recovery, with the
  remaining damage shown before committing. The player can decline travel and
  use an antidote. No free cure by going through the return stair.
- On incapacitation, stop that hero's toxin clock; it is neither cured nor
  advanced off-screen. If revived before proper treatment, the saved remainder
  resumes. Camp treatment clears it with the camp's explicit recovery process;
  do not let this revive/cure a dead companion or alter body/recovery rules.
- One poison icon on each affected portrait. Touch/hover details say, for
  example, **Fungal poison: 3 health remaining; next damage in 2 time**. If both
  venom kinds are present, details list both; one icon must not hide the other.

At neutral Resolve with no modifiers, 4 lost health also produces 6 strain.
The raw dose's ordinary benefit is therefore about 14 net strain relief before
time/wound costs, at the cost of 4 health. This is a tangible tradeoff, not a
hidden health loss after an apparently safe cure. It may still be a bad choice
for a wounded hero; existing Mend or medicine consumes its normal resources.

## 4. Numerous hazards, readable responses

Aim for **four dedicated poison hazards** on a normal Hollows map (acceptable
3–5 when space permits), using all three families below. These replace the
area's generic trap allocation rather than adding four on top. Never place a
hazard under an arrival/return cell, calming bed, quest objective, interaction
footprint or active combat room. Keep glow beds safe to stand beside. A room
may contain safe light plus a clearly separated hazardous edge.

| Hazard / cue | Safe response available to everyone | Useful extra option | Reckless contact |
| --- | --- | --- | --- |
| Puffball cluster: swollen ribbed bulbs across the next step, dusty split skins | Prod from a distance, 3 time; spent bulbs stay collapsed | Held torch: 1 time plus 6 remaining torch time; consumes no spare torch item | Lead hero receives fungal poison |
| Mold carpet: a visibly thick low mat with brittle stalks, clear boundary | Scrape a narrow path, 5 time; path remains safe | Carry a spade, or conscious Sapper: 2 time; tool kept | Lead hero receives fungal poison |
| Needle-cap cache: spined caps visibly growing around optional loot | Strip the caps carefully, 4 time; loot remains available | Carry a pick: 2 time; tool kept | Lead hero receives fungal poison; loot still needs its ordinary collection |

These safe actions are deterministic once selected. No hidden 25% failure on
the supposed safe method, no automatic loot collection or extra reward roll.
Torch heat is suitable for puffballs in this first pass: no explosive-gas
exception with the same appearance. If fewer than 6 torch time remain, disable
that method with its reason, preserving the no-item method. Burning permanently
clears that hazard without destroying neighbouring useful light or its reward.
No new noise/ambush consequence in v1 unless separately designed and warned.

Each hazard's cue is available before the dangerous step in useful light,
without a successful random trap-spot roll. Approaching opens a short contextual
warning/choice; backing away is free. This overrides the ordinary hidden-trap
dispatch only for the new Hollows hazards. In real darkness, inspect/cross
still stops before exposure and says **You cannot make out the growth. Light
the way, withdraw, or push through (poison: 4 health over 8 time).** Do not
hide an unavoidable poison hit behind colour, low visibility or a missing Scout.

Scout/Keen eyes retain their broader trap advantage: fungal hazards become
marked at the earlier adjacent-cell approach and inspection takes 2 rather
than 3 time for puffballs. Non-Scouts still receive the final pre-contact cue.
Distinguish **bypassed but live**, **cleared/spent** and **unresolved** states.
With a layout bypass, the player can go around; with a required passage, the
slow no-item clearing method is always available. No class, tool or antidote
is required to reach the Grove threshold or return to the Damp Caves.

## 5. Creatures, preparation and reward

Use #306's approved designs and the existing models brief. The following combat
roles are integration guidance, not approved move stats or new model commissions:

| Entity | Contribution to the regional identity |
| --- | --- |
| Shelfbound | Slow physical obstruction; a possible once-only rise tests finishing priorities rather than adding another poison source. |
| Fallen Explorer | Primary creature poison threat. A puff must have a planned visible intent and a useful response; no guaranteed puff on every incoming hit or unavoidable chain of on-death poison. Specific counter/move rules are a later combat brief. |
| Root Brute | Telegraphed heavy physical blow and recovery window; provides variety beyond poison. |
| Hollow Sentinel | Armour, reach and deliberate defence; also primarily physical. |
| Fairy light | Curious ambient presence; no mandatory hostility, guiding, healing, fuel saving or loot. |
| Male Flower Knight | Optional Grove precision boss; beauty, spear, leaf shield and intact bloom preserved. Separate move/arena design; do not inherit Heartrot attacks just because a resource key is retained. |

For the first slice, make Shelfbound/Fallen Explorer groups the normal encounters,
with no more than one Explorer per group until the puff's counterplay is tested.
Offer one Brute or Sentinel encounter on an optional loot detour; do not put
both elite types together or make an elite guard the only exit. Retain existing
party-size encounter caps, retreat authority and patrol budgets. Do not raise
fight density as well as poison density in the first balance pass. The fairy
light is never an entry in the hostile encounter pool.

Acolytes help through existing finite Mend, Holy light and Bind; remove passive
spore immunity along with the blanket penalty. No new cleansing prayer or free
class immunity is needed for the first pass. Scouts read hazards earlier,
Sappers clear mold faster, and carrying a torch/pick/spade opens specific choices.
Keep preparation copy about these benefits rather than saying a missing class
means unavoidable poison. A normal pack for a deliberate visit can include
antidotes, one spare torch, food and medicine; no supply is a hard entry check.

Ordinary loot uses the established loot/equipment economy. Put at least one
useful consumable find behind a careful optional detour, favoring existing
antidote/herb/medicine resources without guaranteeing that every hazard refunds
its cure. No enemy toxin drop economy in v1. The special green/branch armour
idea remains separate reward design; no unique item/stats promised here.

The Grove's threshold stays clear of traps and warns of an exceptional boss
before entry. A stable Steady-lit arena is the recommendation so difficulty
comes from the duel, not a revived blanket 1.5 spore penalty. Final arena and
boss mechanics need their own brief; retain save IDs/defeat state on integration.
Clearing the Hollows is not contingent on defeating the Flower Knight.

## Implementation and validation handoff

Build in order: (1) a shared effective-light resolver and saved glow coverage,
(2) persistent fungal poison plus explicit recipient antidote use,
(3) single-use calming beds and three hazard states/choices,
(4) new-floor placement and updated challenge/arrival copy, then creature rules.
Do not ship a bed that poisons before the outside-combat cure/status UI exists.

| Current authority | Required change after design acceptance |
| --- | --- |
| `scripts/challenges.gd`, `party_state.gd` | Replace Hollows' 1.35 penalty; stop using `near_light`'s unconditional Bright override for fungal light. Grove's 1.5 is also an explicit later revision, not automatically fixed by Hollows. |
| `scripts/supplies.gd`, `party.gd`, Main `_update_lantern` | Separate carried light from effective spatial light/fuel pause. Preserve banked supply, Holy light expiry and real movement coverage. |
| `scripts/combat_state.gd`, Main `_look_for_traps` | Read effective band instead of carried oil alone; distinguish existing combat venom from persistent fungal toxin. |
| `scripts/companion.gd`, `party_state.gd`, `save_game.gd` and Main's save/restore assembly | Persist labelled fungal state, advance exactly once through game time, implement cure/transition/fall behavior and legacy defaults. The existing generic script-variable serializer helps, but Main's runtime-only exclusions/reconstruction still require auditing. |
| `scripts/room_events.gd`, `event_outcome.gd`, `event_screen.gd`, Main trap handlers | Explicit selected patient/poison outcome, deterministic safe methods, pre-contact warnings, atomic charges and retained aftermath; generic ONE currently targets the lead. |
| Generator/quest placement and `DungeonMap.marks` | Saved/versioned glow/bed/hazard records after protected site allocation, stable independent RNG; actual material brightness never defines rules. |
| `fungal_dressing.gd` and prop wrappers | Separate readable useful-light, calming and hazard silhouettes; exact still mode leaves gameplay identical. |

Only new generated Hollows receive new placements initially. Cached old floors
retain topology/events/loot: no silent regeneration or replacement of resolved
events. Missing new fields mean no beds/glow/toxin. A later explicit additive
migration can be designed if wanted. Do not move the Damp Caves bitter-moss
quest or change priest arrival requirements. Exit-room growth is already live
from the Damp Caves dressing pass; its glow remains mood-only until explicitly
authored coverage is supplied. No destination IDs or route topology change.

Acceptance before live release:

- Across seeded real layouts, report glow coverage, 3–5 distinct hazards,
  finite bed counts, protected cells and a no-item safe route to each exit.
  If space cannot satisfy all targets, retain safe travel and report the
  shortfall; do not overwrite quest/arrival cells to satisfy counts.
- At 0/low/full oil and with fresh/dying/no torch, map/render/HUD/combat/trap
  rules agree in/out of pockets and behind walls/doors. Automatic and override
  fuel costs match; menus/still mode do not change them. No bright-idle exploit.
- Raw/safe/cancelled doses, low-health and 100-strain heroes, wrong recipients,
  missing antidotes and two beds never duplicate relief or lose charges.
- Exact four toxin ticks, repeat exposure, simultaneous spider venom, curing
  before next tick, field/tactical combat, retreat, file reload, incapacitation,
  revive, rest and floor departure neither erase nor double damage.
- Resolved hazards stay safe on return/reload; a merely bypassed one stays
  live. Non-Scout/no-tool parties can always inspect and clear; no fire surprise.
- Phone landscape with larger text: recipient, benefit, damage, timing and
  Leave/withdraw are readable and touchable in shared Reliquary Brass menus.
- Real exported Windows build restores new and legacy saved state; native
  captures use the isolated desktop. Physical iPhone review remains separate.

Source audit: the current scripts above, `data/items/antidote.tres`,
`data/items/calming_herbs.tres`, `scripts/spells.gd`, `scripts/strain.gd`,
`scripts/floor_generator.gd`, `scripts/areas.gd` and the two concept/model briefs.
This document is a source-reviewed design, not a runtime implementation or
claimed balance playtest. Exact values should be tuned with a playable slice.
