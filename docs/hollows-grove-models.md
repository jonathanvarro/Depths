# Fungal Hollows / Grove production models (#320)

2026-11-29. The owner accepted the six turnaround proportions: "Yes, these
proportions are great." This delivers original rigged creature/ambient models,
three rooted-remains props, twelve map/bestiary contours and ten original
reaction-sound candidates. The accepted masculine Flower Knight v2 is the
boss reference. The earlier paintings and all six turnaround PNGs remain
byte-identical; their separate manifests preserve exact prompts/hashes.

## Delivered assets

| ID | Scene in art/enemies/hollows-grove-v1 | Tris | Bones | Skin draws |
| --- | --- | ---: | ---: | ---: |
| H1 | shelfbound.tscn | 2780 | 17 | 4 |
| H2 | fallen-explorer.tscn | 2678 | 17 | 4 |
| H3 | root-brute.tscn | 2668 | 16 | 3 |
| H4 | hollow-sentinel.tscn | 2600 | 17 | 4 |
| H5 | flower-knight.tscn | 4136 | 23 | 4 |
| H6 | fairy-light.tscn | 1364 | 5 | 2 |

Each combat actor can add a two-triangle unskinned contact shade, separate
from the solid body. There are no model lights or collisions. Normal biology,
fungi, armour, membranes and equipment never write alpha. Explicit fades use
the cached sibling shader, restoring the original solid shader at opacity 1.

Body height is normalised against the approved metric proposal; held weapons
and idle movement have separate bounds. Every ordinary actor/weapon pose fits
its 2 m square cell. The Knight declares a **3.2 m square lair envelope** for
its larger bloom, spear and shield reach. A normal 2.4 m corridor roof is not
its arena: reserve at least **2.75 m** from the local floor (current animated
top about 2.50 m plus framing/tag clearance), using `framing_bounds()`.
No campaign room-generation or collision code was changed to make it fit.

The Shelfbound keeps exposed curved ribs, ragged cloth, a left-hand staff
and asymmetric attached right-shoulder shelves. The Explorer keeps its hood,
coat, right sword and rooted left foot. The Brute has a low broad knotted body,
large right striking limb and smaller brace. The Sentinel has an empty helmet,
layered corroded plate, left shelves and a right-hand poleaxe. The Knight is
a masculine grown-plate duelist with an intact purple flower, right spear and
left leaf shield. Fairy Light is a small floating husk with a single pearl and
real membrane apertures, not a combatant or a useful light source.

Three static floor pieces in `art/dressing/hollows-remains-v1` use one opaque
draw each: seated-husk (628 tris), cloak-helmet-mound (292), buried-ribs (508).
These are anonymous dressing, with no search, companion or loot binding.
Use actual room edges/walls, keeping the walking centre free.

## Animation and caller contract

All clips are original, at 24 fps. Common combat idle 48 frames, attack 18,
hurt 12, fall 24, walk 24, run 16. Special clips are 24 frames except held
wind_up / brace / guard (36). Fairy idle/drift loop over 48 frames; flee and
vanish take 24. Full inventory is in `docs/animation-library.md` and the
catalogue. The rigs use proper rest-basis quaternion conversion; skin joint
connections and planted floor are checked on the imported models.

Use the wrapper's `play`, `sample` (seconds), `set_motion`, `set_opacity`,
`framing_bounds` and `tag_clearance`. Held poses loop; fall stays terminal;
slam completes into recover, then idle. Other reactions/rise return to idle.
Fairy vanish curls the husk and hides the model at its terminal frame;
another pose restores it. Its caller supplies ambient hover height/travel.
Exact still mode freezes both animation and optional glow phase.

Separate Staff, Sword, Poleaxe, Spear and LeafShield meshes follow hand bones;
`set_equipment` can hide them independently. They are not fused into the body.
Physical UVs, vertex pigment and procedural wear supply surface texture, not
palette-point sampling. Each actor owns its material instances. `set_glow`
defaults off, changes mood only and never adds a Light3D or suspends fuel.

## Validation and local review

Local inspector and separate editable Blender masters:
`build/local-hollows-grove-v1/inspector.html` and its `masters/` folder.
The gallery contains actual Godot 4.7.2 Mobile/D3D12 renders, per-clip poses,
front/side/three-quarter, torch-lit 1278×590 and 844×390 views, three props,
native small contours and listening controls. Raw native checks and launcher
metadata remain beside the images. Windows checks run only on an undisplayed
private desktop, with separate APPDATA/LOCALAPPDATA; no owner saves/settings
or visible window interaction.

`tools/hollows_grove/check.gd` samples actual imported weighted vertices over
every clip, checking connected joints, floor registration, declared tile and
framing, loop endpoints, mesh/draw/bone budgets, shader opacity and restoration,
pre-ready requests, separate equipment, still/glow behaviour, blends and phone
projection. It also checks static remains and loads the native contours.
`tools/hollows_grove/package.py` verifies all nine GLB hashes, twelve SVGs and
ten WAV payloads. Runtime files and code have no live EnemyType/event/map/save
edits. Physical iPhone performance and final owner style/listening review
remain; desktop phone-sized captures are not physical-device evidence.

Final native pass: **7,985 checks, zero failures, 101 captures**, Mobile/D3D12.
The private-desktop launcher reports no test foreground activation and the
owner's foreground window unchanged. Import/native logs have no script or
renderer errors. Package checks verify all nine model hashes, twelve SVGs,
ten non-clipping WAVs, and the retained six approved reference/output hashes.

## Audio and integration for Claude

`audio/hollows-grove-v1` contains ten original deterministic hurt/death
candidates for H1-H5, using dry bone/wood/plate/leaf friction and low rough
reactions. No external recordings, voices or rights assumptions. Mono 44.1 kHz
PCM16, no sample clipping, non-looping, intended Effects bus; seeds, hashes,
duration and peak/RMS measurements are retained. No Fairy combat reactions.
Listening/gain choice remains; no existing audio is changed or normalised.

Claude owns later live hookups:

- H1-H4 EnemyTypes/encounters and rules for rise, sickness, Brute timing and
  Sentinel brace/reach. The model only supplies poses.
- H5 replaces the Heartrot placeholder with appropriate naming, warning,
  tactics and an arena that reserves the declared envelope, preserving saves.
- H6 joins ambient life without combat, healing, guidance or usable-light
  promises. Apply caller travel/hover and fade requests.
- Static remains join fungal room dressing, not body search/recovery.
- Choose map/bestiary contours and candidate Sounds.creature reactions from
  the catalogue after style/listening review.

The selected #304 Glow and toll gameplay remains authoritative. Creature mood
glow has no influence on it. Optional named-pack/ambient Shelfbound variants,
regional reward armour and the rejected unlockable character are not added.

Rebuild: Blender background `tools/hollows_grove/build.py`, then Python
`prepare.py`, `audio.py`, headless Godot import, native `check.gd` through
`tools/testing/background_godot.py`, then `package.py`. Pass the workspace root
to build/package when using the isolated checkout. Asset and audio catalogues
record hashes, exact bounds, sources and selected output paths.

## Live hookup (Claude, 2026-11-30)

The owner approved these rules on 2026-11-30 ("Build these rules"):

- **Shelfbound** (`data/enemies/shelfbound.tres`, tactic RISER): slow staff
  swings. The first time a non-blunt blow fells it, it collapses at 1 health
  and rises on its next turn with 40%. A blunt weapon or fire kills it for
  good; any blow while it lies there finishes it. Clips: fall, rise.
- **Fallen explorer** (SPORER): quick cuts. A close blow (front row, no reach)
  bursts its spores a third of the time: the striker is spore sick (30 units,
  halved by an Acolyte or the spore veil). Clip: spore_puff.
- **Root brute** (BRUTE): swing, wind_up, slam, recover (wide open).
- **Hollow sentinel** (SENTINEL, armour 2): sweeps the whole front row for one
  less damage, braces behind its plate every third turn. Clips: sweep, brace.
- **The Flower Knight** (KNIGHT, 44 health, 4–6, armour 1): the Grove's boss
  with two Shelfbound. Its leaf shield halves every blow after the first until
  its next turn; its thrust finds the back row; once, at half health, it
  blooms and every hero is spore sick (health hidden). Clips: guard, thrust,
  bloom. The lair keeps its id "heartrot" and `heartrot.tres` stays for old
  saves. The Grove's roof is 3.2 m (Areas "wall_height") for the Knight's
  2.5 m top.
- **Fairy light**: drifts across ahead and vanishes in the Hollows and Grove
  (`scripts/mine_life.gd`), with mood glow only.
- **Rooted remains**: about one clear room-edge cell in 28 in fungal rooms
  (`fungal_dressing._dress_remains`), never searchable.
- Cries are on `Sounds.creature`; the bestiary uses the `-bestiary.svg`
  contours. The `-map.svg` contours are unused (the map draws no creatures).

Check: `tools/hollows_creatures_check.gd`. Boss probe:
`docs/equipment-model/area-probe-report.md`.
