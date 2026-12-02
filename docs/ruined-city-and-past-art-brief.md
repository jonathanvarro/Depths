# The ruined city's quest and the past city: art brief (for ChatGPT)

Owner request, 2026-12-02: "create an art request for ChatGPT" for the ruined
city's quest that Claude built the same day ("The Sealed Temple", beat map R01–R05),
the Court's vampires and their bleeding traps, and the past city behind the portal.

Read first: `docs/approved-relic-story.md` (especially **City identity**: warm stone,
bronze and public renewal; greater imperial richness reserved for the Court),
`docs/playable-story-beat-map.md`, `docs/enemy-art-direction.md`,
`docs/painted-surfaces-brief.md` and `docs/local-3d-generation.md` (the single-object
source-painting contract, #330). Original or CC0 work only; the repo is public.

## What's live today, all stand-ins (Claude)

| In the game | Today's stand-in | Code |
|---|---|---|
| Court thrall, Blood-starved noble, **the Pale Warden** (boss) | The Hollows' fallen explorer model, tinted | `data/enemies/court_thrall.tres`, `blood_noble.tres`, `pale_warden.tres` |
| The Court's Undercroft | The Jail's theme and dressing | Areas `undercroft`, Main `_apply_theme` |
| The Keepers' Watch | The Cavern's theme | Areas `keepers_watch` |
| The Public Infirmary, the Temple Precinct | The Buried City's theme | Areas `infirmary`, `temple` |
| Razor wire trap | `traps-sites-3d-v1/tripwire` | `data/events/trap_undercroft_wire.tres` |
| Bleeding floor trap | `traps-sites-3d-v1/hollow-floor` | `data/events/trap_undercroft_slots.tres` |
| Spiked wall faces (Fortress, Jail, Execution, now Undercroft) | Plain grey cones | Main, `scripts/spikes.gd` |
| The three finds | Warden's desk, waterworks valve, silt culvert | `data/events/quest_*` |
| The sealed archway (portal) | A plain grey box | `scripts/gates.gd` `build_prop` |

The rules, numbers and placements are Claude's; this brief is looks and sound only.
Keep every existing gameplay contract: floor-centre origins, +Z front, metric
2 m cells, `state` / `set_state` / `set_motion`, exact still mode.

## How the vampires behave (so the art can show it)

- **They drink.** A bite that lands heals the vampire and leaves the victim
  bleeding.
- **They smell blood.** They go for any bleeding hero, past a braced guard, and bite
  harder. In the Undercroft an open wound draws them from afar. Gravewax hides the
  scent.
- **Light hurts their eyes.** A flare dazzles them for a turn.
- **The Pale Warden**, badly hurt, hisses a name and a thrall shambles in to shield
  it.

Story: the Court's rulers chose enduring youth paid for with other people's lives.
They are the city's former elite, not animal monsters: Court dress, bronze and
dark-red finery gone to rot, beauty kept and wrong. Thralls are drained donors kept
as servants. Dark and gritty, never cartoon or romance-novel vampires; no capes with
high collars, no bat wings, no fangs as the whole design.

## Part A: build now (priority order)

### A1. The three Court vampires (concepts → turnarounds → rigged models)

**Owner direction update:** present-day survivors show centuries of decay and
imperfect restoration, including badly fitted regenerated flesh and clothing
reduced to remnants. A 500–800 year gap is a reasonable working range, not an
exact date. This supersedes the pristine/immaculate presentation below. Rank
survives through posture and fragments of dress/armour. See
`docs/court-vampires-imperfect-renewal.md`; v2 concept approval remains pending.

1. **Concept paintings** for the owner, one per creature, then a turnaround sheet
   once approved (as in #320).
   - **Court thrall:** a drained donor in servant's linen and a bronze collar;
     grey, starved, obedient, wrong. Common enemy, the smallest of the three.
   - **Blood-starved noble:** a courtier whose youth is failing between feedings:
     fine layered mantle over a too-thin body, rings, a mouth that opens too far.
   - **The Pale Warden** (boss): the Undercroft's keeper, tall and immaculate,
     still beautiful, an old Court officer's bronze-trimmed armour under a pale
     mantle. Must read as the most dangerous person in the room at phone size.
2. **Rigged models** after the owner approves the turnarounds, following the
   Hollows/Damp Caves creature contract (24 fps clips, fixed floor origin, +Z
   front, opaque bodies, cached fades only through `set_opacity`, framing that unions
   all clip bounds). Clips: idle, walk, attack (bite), **drink** (after a bite lands),
   hurt, die, **dazzled** (recoil from light). The Warden also needs **call**.
3. Sounds: a hiss, a bite, a drinking sound, a death and the Warden's call
   (CC0-derived or original, as in `audio/damp-caves-v1`).

### A2. The Court's Undercroft: a place built to bleed intruders

- **Surfaces** (painted, 512 px, smooth filtering, per the painted-surfaces brief):
  wall, floor and ceiling. Dark marble and fitted stone under the Court's faded
  red plaster and bronze; channels cut to carry blood to drains.
- **Traps as 3D props** (source paintings per the #330 contract, then models).
  Each needs states:
  - **Razor wire** across a passage at shin height, with its anchor pin: `ready`,
    `slack` (pin drawn).
  - **Bleeding floor**: a slotted flagstone section with gutters along the edge:
    `ready`, `jammed` (rubble in the slots), `sprung` (blades up).
  - **Spiked wall face**: a wall-mounted iron spike panel to replace the grey
    cones, used in the Fortress, Jail and Execution Halls too. One plain iron set
    plus an Undercroft variant in bronze. Mount it on the wall face; it must not
    stick out more than 0.35 m into the cell.
- **Dressing** (6–8 static props): feeding chairs with straps, a donor cot, bronze
  basins, a collapsed Court banquet table, preserved-body niches. Reuse the
  Execution Halls blood gutter where it fits.

### A3. The three finds (single-object source paintings for 3D)

- **Preservation ledgers** (Undercroft): a bronze-bound archive case of records.
- **Boundary controls** (Keepers' Watch): an old Keeper mechanism of dark fitted
  stone with one turnable notch. When turned, "something far off answers".
- **Routing records** (Public Infirmary): a ward register cabinet with labelled
  drawers.

### A4. The Keepers' Watch, the Public Infirmary and the Temple Precinct

Three surface sets (wall/floor/ceiling, painted, 512 px), smaller than A2:

- **Keepers' Watch:** older dark fitted stone, deep recesses, restrained
  geometry (approved Keeper look).
- **Public Infirmary:** limestone, faded red plaster, bath and fountain fittings,
  ward benches. The warm civic city, ruined.
- **Temple Precinct:** the richest of the three; mosaic floor, bronze, a sense
  of a heart. Leave room for the archway.

### A5. The sealed archway

- **The archway** as a 3D source painting: Keeper stone with the same marks as the
  three finds, sized to a 2 m cell (fits under a 2.4 m ceiling and a 3.2 m lair
  ceiling). States `closed` and `open` (the stone parts or a seal falls away).
- **The view through it** as a separate 2D painting (not part of the 3D model): the
  ruined plaza seen alive, with lamps lit, the fountain running and people. It's
  shown inside the open arch. Keep it calm and desirable, not sinister.

## Part B: concepts only, until the owner approves the past-city design

`docs/past-city-crossing-design.md` is a proposal the owner hasn't decided on yet.
Paint these as **concepts for review**, not production art:

- **The living city map, chapter 1:** a bird's-eye painting in the Overlook's
  language, the same geography as the ruined City's threshold plaza, Temple and
  three districts, showing fragile normality. Mark where the seven sites would sit:
  Square, Sanctuary, lodging house, Court's palace, Keepers' Watch, Public
  Infirmary, outer ward gate.
- **The sanctuary attendant** (portrait concept, a role, not a named character).
- **One resident** the party helps in the first errand.

Later city states (refugee tents, checkpoints, siege) wait for owner approval.

## Delivery

As before: immutable sources with exact prompts and hashes under `art/source/`, an
offline `inspector.html` under `art/concepts/` or `build/local-…`, a handoff doc,
native phone-size checks and AGENTS.md/NOTES.md entries. Hand conversion and live
binding back to Claude where the earlier pattern did (TripoSG props). No gameplay,
rule, placement or save changes.
