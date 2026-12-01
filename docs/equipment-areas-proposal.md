# Equipment after the area network: a proposal (#193 follow-up)

Claude, 2026-11-29. **The owner approved all five on 2026-11-29, and they are built** (see "Built" at the end). The numbers below are the proposal as reviewed.

## Where equipment stands

The equipment model in [equipment-model.md](equipment-model.md) is approved
(the owner's six decisions, 2026-10-31) and built. It covers:

- **Items:** found pieces are their own items with a quality (cracked to
  exceptional), stat rolls, a growth pace and up to two modifiers. Some are
  unidentified until the smith, a touchstone or Discern reads them.
- **Mastery:** it comes from combat. The smith tempers an item at mastery 3
  and 6, using material from the item's own region.
- **Armour and the back slot:** light, medium and heavy armour; a shield,
  cape or pack in the back slot.
- **Combat rules:** enemy armour and strike types are real (blunt ignores 1
  armour; blades do +1 to unarmoured foes).

What it predates is **the area network**. Gear still works by old floor
numbers:

- **Drops:** `GearModel.region_of(depth)` gives region 1 for floors 1–2,
  region 2 for floors 3–4 and region 3 from floor 5. So the Fungal Hollows
  (depth 3) drop goblin gear, and the Cavern drops the same gear as the
  Fortress.
- **Gaps:** no gear belongs to the Damp Caves, Hollows, Cavern, Galleries or
  Buried City. Region 3 has only two pieces (the drowned pick and keeper's
  mail), and the City (depth 7) has none of its own.
- **Untested bosses:** the three bosses added since have never been
  balance-tested against the gear: the Drowned Mother, the Heartrot and the
  Headsman.

## 1. Gear regions follow areas, not depth

| Gear region | Areas | Tempering material | Today |
|---|---|---|---|
| 1 · Upper workings | Abandoned Mines, Damp Caves | copper ore | same |
| 2 · Goblin ground | Cavern, Rest Area, Goblin Fortress, Jail, Execution Halls | goblin scrap | same numbers |
| 2 · The Hollows | Fungal Hollows, Grove | spider silk (proposed: spiders live there; no new art) | was goblin gear |
| 3 · Drowned works | Drowned Galleries, Black Reservoir | black ore | same |
| 4 · Buried City | Buried City | to decide; needs its own art | none yet |

The Hollows keep region 2's strength but get their own pool and material.
The City becomes region 4, whose pieces come with its art.

## 2. Each area has a few pieces of its own

An area's drops come from its region's pool, plus its own "signature"
pieces about a quarter of the time. That gives each area a reason to visit
and keeps the existing pieces in play. Every piece here is a proposal; new
ones need icons.

| Area | Its own pieces | Why |
|---|---|---|
| Damp Caves | ash spear and oilcloth cloak, weighted up (existing) | Reach strikes the Drowned Mother's back-row newts; the cloak helps with traps |
| Cavern | boar spear, wool cape (existing) | Open halls and packs |
| Fungal Hollows / Grove | **rootwood maul** (new: blunt 3–6, slow) and **spore veil** (new cape, with a new modifier that halves spore sickness) | A blunt answer to shelled things, and a cape that fits #304's spores, like the Scout's trap cape |
| Goblin Fortress / Jail | goblin cleaver, goblin scale, goblin round shield (existing) + **jailer's cudgel** (new: blunt 3–5) | Goblin guards are armoured; blunt matters |
| Execution Halls | **the Headsman's axe** (new: a named piece in the lair's chest; heavy blade 5–8, Unwieldy) | A trophy that's strong but slow |
| Galleries / Reservoir | drowned pick, keeper's mail (existing) + **sluice hammer** (new: blunt 4–7) | Region 3 needs more than two pieces |
| Buried City | a region-4 set made with its art | Later |

## 3. Armour for the newer creatures

Most creatures added since the model have armour 0, so blunt weapons rarely
matter outside the Fortress. I propose armour only where the creature's
shape says "shell", so blunt weapons and Biting count in the Hollows and the
City:

- **Blind crawler:** 1 (plated).
- **Rock beetle:** 2 (shell).
- **The Unfolding:** 1.
- **Marrow Shepherd:** 1.

Everything else stays at 0.

## 4. The bosses: what the probe found

`python tools/balance/area_probe.py --seed 1931 --fights 4000` simulates
each boss fight with the live item numbers (full table:
[area-probe-report.md](equipment-model/area-probe-report.md)). The fight
model is simple and is a lower bound, like the Goblin Queen's: both front
heroes strike, with no Brace, Flare, prayers or back-row attacks. The goal
from #193 was that **fresh gear handles ordinary foes, while mastery and the
right counter handle the boss, by more than one route.**

**The Drowned Mother's brood (Damp Caves, a named pack): too easy.**
- **Today:** wins 98–100%, even with a riveted knife.
- **Proposed** (her health ×4 instead of ×3, and a second leech swarm in
  front): fresh gear wins 89–99%, a deep start at level 1 wins 98%, and the
  weak knife falls to 49%. Gear choice starts to matter, but she stays fair
  for floor 2.

**The Heartrot (the Grove): about right.**
- **Fresh gear:** 39%.
- **Mastered sword:** 82%.
- **Heavy cleaver:** 94%.
- **Boar spear and goblin scale:** 79%.
- **Exceptional find:** 75%.

That gives several routes, and none of them needs perfect rolls. It will be
re-checked when the Flower Knight replaces it (#320).

**The Headsman (Execution Halls): nearly impossible.**
- **Today:** 70 health, 6–10 damage, armour 2, with a guard and a goblin.
  No region-2 gear reaches "boss-ready": fresh 0%, mastered sword 1%,
  goblin-bane 32%, and only a light mace at mastery 6 gets to 50%.
- **Proposed** (55 health and 5–8 damage, everything else the same):
  - fresh gear still loses (1%), as an "exceptionally difficult" lair should;
  - three different counters win once mastered: goblin-bane 90%, Biting
    cleaver 85%, light mace at mastery 3 66% and at mastery 6 95%;
  - region-3 gear brought back up wins 38% fresh.

## Decisions for the owner

1. **Gear regions by area** as in section 1, including the Hollows' own
   pool, with spider silk as their tempering material.
2. **The signature pieces** in section 2: which new ones to make (rootwood
   maul, spore veil, jailer's cudgel, the Headsman's axe, sluice hammer).
   Each needs an icon from ChatGPT.
3. **Armour for the newer creatures** (crawler 1, beetle 2, Unfolding 1,
   Shepherd 1).
4. **The Drowned Mother tuning** (health ×4, a second leech swarm).
5. **The Headsman tuning** (55 health, 5–8 damage).

Once decided, I'd change `region_of` to read the area, add the approved
bases to `data/equipment/bases.json`, apply the enemy numbers and rerun both
probes and the suite. No save changes are needed: found items keep their
stored base and region.

## Files

- **Fight table:** `data/equipment/area_bosses.json`. The game doesn't read
  it; `GearModel.tables()` loads only its five named tables.
- **Probe:** `tools/balance/area_probe.py`, which reuses
  `tools/balance/equipment_probe.py`'s formulas.
- **Report:** `docs/equipment-model/area-probe-report.md`.

## Built (2026-11-29)

- **Gear by area:** `data/equipment/bases.json` "areas" (region, signature
  pieces, pieces left out, `signature_share` 0.25). `GearModel.region_for`
  and `random_find(..., area)`; foe drops, chests and lair prizes pass the
  area. An area's own pieces (bases with `areas`) come only as its signature,
  and the smith doesn't sell them. Region 4 falls back to region 3.
- **New pieces:** rootwood maul, spore veil (`effect.spore_sickness` 0.5,
  read by `Hollows.sicken` through the new `Boon.spore_sickness`), jailer's
  cudgel, sluice hammer, and the Headsman's axe. The axe is fine, always
  Unwieldy and keeps its name; it is the Execution Halls' trophy, given once
  in its gilded hoard (`Areas.LAIRS["headsman"]["trophy"]`). The Hollows'
  pieces temper with spider silk (base `material`). All five borrow existing
  icons until ChatGPT's.
- **Creature armour and boss numbers** as proposed.
- **Checks:** `tools/area_gear_check.gd`. `tools/balance/area_probe.py` now
  reads the live numbers; its report is the as-built result.
- **The Flower Knight (2026-11-30, #320):** it replaced the Heartrot; tuned with the probe to 44 health, 4–6, armour 1 (fresh 32%, mastered sword 84%, other routes 92–98%).
