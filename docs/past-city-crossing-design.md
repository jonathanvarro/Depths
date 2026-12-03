# The past city: crossing the portal

Claude, 2026-12-02, at the owner's request ("Design the past city so the portal
can be crossed"). **Owner approved the recommendations and the first slice
(section 8) on 2026-12-02; that slice is built** (see "Built" below). Later chapters
remain a proposal. It follows the
[approved story](approved-relic-story.md) and the
[beat map](playable-story-beat-map.md) (#305/#122) and settles the part the beat map
asks for first: the **portal expedition contract**, which covers how a party crosses,
what it finds, how it gets home, and what happens when things go wrong. Where the
approved story leaves a choice open, this doc recommends one and lists it under
"Decisions for the owner" at the end.

What exists today (built 2026-12-02): the ruined Buried City's three district finds
unseal the Temple Precinct, and three Acolytes open the sealed archway there once.
Through it the party sees the city alive, but "can't step into it yet". This design
is what happens when they can.

## Companion proposals for this review

The [compact expedition rules](past-city-expedition-rules.md) collect the decisions
and recommend precise treatment-cycle, incapacitation, loot and roster behaviour.
The [opening chapter](past-city-opening-chapter.md) develops H01–H02 around that
contract. Both are proposals, not built; the owner's carried-out choice below remains
approved. Where recommendations differ (notably repeatable patrols in the first slice),
use the compact proposal for the next review rather than silently implementing both.

## The shape of it in one paragraph

The opened archway becomes a two-way door. Stepping through puts the party in the
**living city's Square**, on a bird's-eye **city map** (like the camp and the
Overlook, not a dungeon floor). Places on the map open conversations, services
and short **first-person missions**. The past counts as an **underground camp**: the
expedition goes on, levels are kept, and the party can walk back through the
archway into the present and home whenever it likes. The city changes in
**chapters**, and only big objectives move it on. Ordinary steps, rests and days at
camp never do. The burial at the end is fixed; what the party does decides who and
what survives into the present.

## 1. Crossing

- **Who can cross:** once the archway is open, **any party**, with no Acolytes
  needed (approved story, step 3). Opening it stays the one-time three-Acolyte act.
- **The first time:** a short card in the present temple ("The picture holds still
  now. Step through?") and a short arrival scene at the Square: the dry fountain
  you passed in the ruins is running, a sanctuary attendant greets you (H01).
- **Coming back:** the archway stands in the past temple too (the Sanctuary's
  courtyard). Walking through returns the party to the present Temple Precinct, at
  the archway. From there they go home the normal way, up through the City, the
  bridge and the floors above. **No shortcut home from the past**, which keeps the
  crossing a real expedition decision.
- **What crosses:** people, packs and gear, both ways. Things bought or found in the
  past are real and stay real in the present (it is one consistent history).
  Story items are one of a kind; no duplicates from repeating a crossing.
- **Light:** the city map is lit (lamps, daylight through shafts): no oil burns
  there. Missions are normal first-person floors with the normal light rules
  (cellars, sewers, night-time wards).

## 2. The city map

A painted bird's-eye view of the **same geography the player explored as ruins**,
so they recognise it. Each place is a tappable site, built like the camp screen and
the Overlook (`layout.json` sites, keyboard/mouse/touch, safe areas).

| Site | In the ruins it was | What it does |
|---|---|---|
| **The Square** | The threshold plaza | Arrival; residents to talk to; a market stall (food, oil, dressings; limited stock, the same gold, "they weigh your coins") |
| **The Sanctuary** (temple) | The Temple Precinct | Recovery (section 4), the attendant, the archway home |
| **The lodging house** | One of the shut houses | Ordinary rest (section 4); the party's stash while in the past |
| **The Court's palace** | Above the Court's Undercroft | The Court's people and missions (from chapter 2) |
| **The Keepers' Watch** | The Keepers' Watch | The Keepers' people and missions (from chapter 2) |
| **The Public Infirmary** | The Public Infirmary | The public-healing movement's clinic (H04) |
| **The outer ward gate** | A fallen street at the city's edge | Where defence missions start (H03, H08) |

Sites open and close with the chapter. The map itself changes too (stalls, then
refugee tents, checkpoints, barricades, crowds at marked exits: the beat map's
"Overview changes the player can read").

## 3. Missions

- **Short first-person floors**, made by the existing generator and quest packages
  in their own area ids (for example `past_ward`, `past_well`), with the same
  combat, traps, light and wanderers as anywhere else. About a third the size of a
  normal floor: a mission should take minutes, not an evening.
- **Story missions happen once.** Each has an outcome that's saved (done well, done
  badly, failed) and feeds later scenes and the present finale. History is never
  replayed or re-rolled.
- **One repeatable mission per chapter** (a ward patrol, a supply run) for XP,
  gold and supplies, so a party can get stronger without spending the story. It
  never moves the chapter on.
- **Missions are chosen from the map**, with a briefing card (who asked, what's at
  stake, what kind of ground: the area hint line, as on today's arrival cards).

## 4. Recovery: the lodging house and the Sanctuary

Two kinds of rest, as the story asks: one ordinary, one too good.

- **Lodging house (ordinary):** like a night at camp. Health and strain recover as
  a camp rest does; bleeding, sickness and venom end; **lasting injuries stay**.
  It costs a little gold.
- **The Sanctuary (renewal):** everything heals, lasting injuries included, for
  free. At first it's simply the best rest in the game, and the attendant is kind
  (H01). Nothing warns the player; the owner wants the cost discovered after the
  benefit.
- **Later (H05–H06):** the party learns where the healing comes from. From then on
  the Sanctuary offers three choices, each with its cost shown before choosing:
  - **Limited treatment** (the Keepers' small flow): part healing, no injury cure.
  - **Amplified renewal**: everything heals, sometimes with a small permanent gain
    (the owner's example: +2 maximum health). Gains are bounded (a few per
    chapter, rising costs) and stay with the hero, per the approved rule.
  - **The lodging house** instead.
- **Numbers are placeholders** until the owner approves them (the approved story
  says no new healing numbers are approved yet).

## 5. Chapters

The city moves on only when the party finishes a **major objective**, never from
steps, rests, menus or days at camp. Before an objective that can't be undone, a
clear warning says so.

| Chapter | The city | Story missions (beat map) | Moves on when |
|---|---|---|---|
| 1. Fragile normality | Stalls, ordinary talk, a short queue | H01 arrival, H02 one errand for a resident | H02 is done |
| 2. First losses | Refugee tents, wounded defenders first | H03 outer ward, H04 the clinic | Both are done |
| 3. Dependence exposed | Checkpoints, donor escorts, a locked rear wing | H05 the missing donor, H06 the next recovery, H07 the limit | H07 is done |
| 4. Siege | Barricades, people relocated | H08 the breach (Soldier Shield Wall) | H08 is done |
| 5. Condemnation | Crowds at marked exits | H09 last preparations, H10 the night of burial | H10 ends the past for good |

After H10 the archway collapses and throws the party back to the present (approved
story, step 7). The past can't be visited again; the finale happens in the present
sanctuary.

## 6. When it goes wrong (owner chose B, 2026-12-02)

This is the decision that most needs the owner, because it touches the game's
normal risk. Two workable rules:

- **A. The normal rules.** A wipe in the past ends the expedition like anywhere
  else. Main heroes wake at the surface camp; other fallen heroes are lost (their
  bodies can't be fetched from a buried century). The mission stays open and can
  be tried again by a new party.
- **B. Carried out (the owner's proposal; owner chose B, 2026-12-02).** Defenders drag the
  beaten party back to the **Sanctuary**, where they wake healed, **by renewal,
  without being asked**. The price is real:
  - **The mission is failed for good.** The person or place it would have saved is
    lost, the chapter moves on without it, and the city map shows the loss.
  - **What the party picked up on that mission is lost.**
  - **The healing counts as a Sanctuary treatment**, so its cost (once the donor
    rules exist) applies, and the player learns later that even being rescued
    had a price. This follows the approved story's own logic instead of being a
    free revive.

Either way, story progress survives the party: a new party can cross and pick up
where the city stands.

## 7. Levels, saves and the present

- **Levels:** the past is an underground camp. Crossing keeps current levels; only
  returning to the surface and setting out again starts at level 1, as now.
- **The present doesn't wait or hurry:** days at camp re-seed the cave as usual, but
  the past city stands exactly where the party left it.
- **Saved state (new):** a `past` record in CampState: chapter, each story mission's
  outcome, each person met and what happened to them (helped, sheltered, lost),
  treatments taken, permanent gains. It's saved like quests are, and older saves
  start with an empty record.

## 8. The first slice to build

Small enough to playtest, and enough to say "the portal can be crossed":

1. The archway as a two-way door, with the crossing card and the way home.
2. The city map, chapter 1 only: Square (stall), Sanctuary (free full recovery, the
   attendant), lodging house (ordinary rest, stash), archway home.
3. **H02: one errand** for a resident (escorting a medicine delivery through the
   cellars), with a saved outcome the resident mentions afterwards.
4. The repeatable ward patrol.
5. The `past` save record, a check like `tools/city_temple_check.gd`, and stand-in
   art (the existing City and Overlook pieces) until ChatGPT's arrives.

The donor discovery, renewal choices, factions and later chapters come after the
owner has played this slice.

## Built, 2026-12-02 (Claude): the first slice

- `scripts/past_city.gd` (prices, the stall, renewal/lodging, the saved record
  `CampState.past`) and `scripts/past_city_screen.gd` (the city map, a list of places
  until the painted map arrives, #352 part B).
- Areas `past` (the Square, safe), `past_cellars` (the errand) and `past_ward` (the
  repeatable patrol), on short floors (Challenges `rooms`). The portal gate `leads`
  to `past`; the Square's archway (its stair up) opens the map, which has the way home.
- The errand, "Medicine for the Lower Ward" (quest `past_errand`, package
  `past_delivery`): delivered pays 40 gold; failed stays failed.
- Beaten in the past: Main `_carried_out` (rule B). Those standing when the mission
  began wake whole in the Sanctuary; the mission's finds are lost; it counts as a
  treatment. The Warden no longer returns to the temple once the portal is open.
- Stand-ins: the City and Jail looks, existing City creatures, no painted map yet.
  Not built: chapters 2–5, the donor reveal, renewal choices and factions.
- `tools/past_city_check.gd`.
- Chapter 2 built 2026-12-03: see [chapter 2 and the donor reveal](past-city-chapter-two.md),
  section "Built". Story missions are one attempt each; H05–H06 come next.

## Decisions for the owner

**Approved 2026-12-02:** the owner took the recommendations for 2–5 ("Yes, build it").

1. ~~When a party is beaten in the past~~ **Decided 2026-12-02: B, carried out.**
   Defenders bring the beaten party to the Sanctuary, healed by renewal unasked; the
   mission is failed for good and its finds are lost; the healing counts as a
   Sanctuary treatment.
2. **Can heroes die for good in the past?** Under rule B everyone in a beaten party
   is carried out. Recommended: no one dies from a lost fight in the past; the cost
   is the failed mission and the Sanctuary's price.
3. **Money:** the same gold in the past (recommended, simplest), or a separate
   coin?
4. **The Sanctuary at first:** free and heals everything, lasting injuries
   included (recommended: it should feel too good)?
5. **First errand:** a medicine delivery (recommended), recovering workers from a
   well, or protecting a survey?
