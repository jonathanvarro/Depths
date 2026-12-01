# Fungal Hollows and Grove: models brief (for ChatGPT)

Owner request, 2026-11-28. Turn the owner-approved concepts from #306
(`art/concepts/fungal-hollows-grove-v1`, roles in
`docs/fungal-hollows-grove-concepts.md`) into game-ready 3D models for the
Fungal Hollows and the Grove. The approved plates set the look; this brief
sets what each model must do in the game so Claude can hook it up.

**What's live today (Claude):** the Hollows (area `hollows`, depth 3, a side
route off the Damp Caves) use `themes/fungal-caverns.tres` and
`scripts/fungal_dressing.gd`, now dressed entirely in 3D. Their fights draw on
borrowed cave creatures (`ENCOUNTER_GROUPS["hollows"]` in `scripts/main.gd`:
spiders, rats, beetles, bats). The Grove is a small boss lair off the Hollows;
its boss is the placeholder **Heartrot** (`data/enemies/heartrot.tres`, the
Broodmother's model and rules). These models replace those stand-ins.

**Not in this brief:** gameplay numbers and rules (Claude sets them), the
#304 light/strain/poison identity (owner chose Claude's Glow and toll; built), the regional
reward armour (an idea only), and the rejected unlockable-character study.

## Style

Follow the plates and their shared material language: damp brown, old ivory,
muted plum fungi, mycelial cords and decayed equipment. The fairy light is the
gentle contrast; the Flower Knight's immaculate purple bloom marks an
exceptional encounter. Dark and gritty, never cartoonish
(`docs/enemy-art-direction.md`). Every creature must read from the front at
combat distance on a phone (1278×590 and 844×390): learn from the rat review
(#294) and the Damp Caves creatures (#302 I).

## Step 1: turnarounds (owner check)

The plates are single paintings. Before modelling, make one turnaround sheet
per creature (front, side, three-quarter, with a party figure for scale) that
stays faithful to its plate. The owner checks these quickly; they are not a
new design round. Keep the plates unchanged and record prompts and hashes as
before.

Turnaround candidates are now in
`art/concepts/hollows-grove-turnarounds-v1/inspector.html` (#320);
`docs/hollows-grove-turnarounds.md` records proposed metric proportions and
the remaining painted-view/scale limitations. The owner approved the six
proportions on 2026-11-29: "Yes, these proportions are great."
Production assets, validation and integration handoff are recorded in
`docs/hollows-grove-models.md`; this brief remains their contract.

## Step 2: the 3D contract (as `damp-creatures-v1`)

- Metric floor origin, **+Z front**, a constant floor registration in every
  clip; fits a 2 m cell with its declared animation envelope (the Flower
  Knight may use a larger arena envelope, stated in the catalogue).
- API: `play(clip)`, `sample(clip, seconds)`, `set_motion(false)` (exact still
  pose), `set_opacity(a)` (cached fade siblings; normal bodies never write
  ALPHA, #297), `framing_bounds()` unioned over all clips, `tag_clearance()`.
- Clips at 24 fps, short, clean loop seams: `idle` (loop), `attack`, `hurt`,
  `fall`, `walk` (loop), `run` (loop), plus the extras below.
- Budget: ordinary creatures about 1,500–3,000 triangles; elites up to about
  4,000; the Flower Knight up to about 6,000. Humanoid rigs may use up to 40
  bones; at most 4 skinned draws. Separate opaque surfaces (bone/ivory,
  fungus, cloth/leather, metal) like the refined creatures.
- Weapons and shields as separate bound meshes (like the goblin's knife and
  buckler), so a later swap is possible.
- Fungal glow is **mood only**: optional, off by default, with exact still
  mode, and no Light3D that could read as gameplay light.
- For each: a map silhouette and a bestiary thumbnail (`Bestiary.thumbnail`
  style), and hurt and death cries if you can (`Sounds.creature` families,
  Effects bus, CC0 or original, credits recorded).
- CC0 or original only; record sources, licences and changes. No private
  models, downloaded anatomy or external motion.

## The roster

Roles are suggestions so the poses make sense; Claude sets the rules and
numbers when hooking them up.

| # | Plate | Model | Suggested role in a fight | Extra clips |
|---|---|---|---|---|
| H1 | 02 | **Shelfbound**: the tall, asymmetric old skeleton moved by mycelium, shelf fungi, plain broken staff | Ordinary front-row creature, slow, heavy staff swing; the mycelium may drag it back up once after it falls | `rise` (pulled upright from the floor by cords) |
| H2 | 07 | **Fallen Explorer**: stooped old explorer, worn coat and leather, short sword, asymmetric growth | Ordinary creature, quicker, cuts; when struck, its growth may puff spores | `spore_puff` (a short burst from its growth) |
| H3 | 03 | **Root Brute**: broad, low, aggressive, heavy striking forelimb, knotted roots, no armour | Elite: winds up a heavy blow, then is wide open (like the goblin brute's rhythm) | `wind_up`, `slam`, `recover` |
| H4 | 06 | **Hollow Sentinel**: corroded plate and poleaxe moved by roots, empty helmet, fungal shelves | Armoured elite: braces behind its plate, sweeps with the poleaxe's reach | `brace` (hold), `sweep` (long reach) |
| H5 | 08 v2 | **Flower Knight** (masculine, selected v2): composed duelist, intact purple bloom, grown green plate, spear and leaf shield | The Grove's secret boss, replacing the Heartrot placeholder: guards with the leaf shield, thrusts to the back row, and has one rare blossoming moment | `guard` (hold), `thrust` (long reach), `bloom` (the flower opens; petals or pollen), `stagger` |
| H6 | 01 | **Fairy light**: a small floating light in a delicate fungal husk | **Not an enemy.** An ambient presence like the mine's drifting wildlife (`scripts/mine_life.gd`): hovers, drifts, keeps its distance, vanishes. No combat, guiding, healing or light mechanic is decided | `idle` (hover loop), `drift` (loop), `flee`, `vanish`; no attack/hurt/fall needed |

Keep the Flower Knight beautiful and controlled in every clip, including
`hurt` and `fall`; its threat is precision, not mass. Keep its spear and
shield readable at phone size, and its bloom intact (it isn't a wound).

## Rooted remains (plate 05): dressing, not creatures

Three static solid pieces for the Hollows' rooms, in the style of
`art/dressing/damp-dressing-v1` (one opaque draw each, +Z out of the wall or
floor origin y=0, catalogue bounds and budget):

- **Seated husk** fused into roots against a wall.
- **Cloak and helmet mound** on the floor.
- **Partly buried ribs** at a room's edge.

Grounded, distinct silhouettes; keep a room's walkable centre clear. They are
anonymous remains: never searchable bodies, companions or tutorial bodies.

## Optional, P2

- A **named pack** leader variant (like `art/enemies/named-leaders-v1`), for
  example a Hollow Sentinel leading Shelfbound, with its own fitted look.
- Ambient versions with `set_opacity`: a Shelfbound slumped against a wall
  that never stands (dressing), a fairy light at the end of a passage.

## Delivery

A `codex/` branch with the turnarounds, the models and scenes under
`art/enemies/hollows-grove-v1` (and the remains under
`art/dressing/hollows-remains-v1`), catalogue/README with exact contracts and
budgets, a local inspector with native desktop and phone captures (private
desktop, `tools/testing/background_godot.py`), and a handoff doc. No live
EnemyType, encounter, event or rule changes: Claude hooks them up.

## Integration notes for Claude (afterwards)

- New EnemyTypes for H1–H4 (rules: Shelfbound's one-time rise, the Explorer's
  spores using the agreed #304 sickness rules, the Brute on the BRUTE rhythm,
  the Sentinel on brace/reach), and `ENCOUNTER_GROUPS["hollows"]` drawing on
  them instead of borrowed cave creatures.
- The Grove: the Flower Knight replaces the Heartrot in `Areas.LAIRS["heartrot"]`
  (rename the lair and its threshold warning; keep old saves loading), with
  its own tactic using `guard`/`thrust`/`bloom`.
- The fairy light joins `scripts/mine_life.gd`'s ambient actors for the
  Hollows.
- The rooted remains go into `scripts/fungal_dressing.gd`.
