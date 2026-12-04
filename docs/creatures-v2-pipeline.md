# Creature pipeline v2: approved paintings to a game model (2026-12-02, #356)

`tools/creatures_v2` turns the Executioner's one-off scripts into one route for every remade
creature (`docs/creature-remake-brief.md`):

> approved painting → TripoSG shape → cleaned shape → colours from the paintings → carried things
> rebuilt from their own paintings → family rig and clips → checks against the paintings

Each creature is one JSON spec. No numbers are guessed from art that doesn't exist yet: the
families were tested on stand-in bodies, and the Executioner is rebuilt to prove the route.

## Run it

Use the OpenCV Python (`C:/AI/ComfyUI_windows_portable/python_embeded/python.exe`). It calls
Blender 5.2 for the Blender steps.

```
python -I tools/creatures_v2/run.py SPEC                 # all steps
python -I tools/creatures_v2/run.py SPEC --from build    # from one step on
python -I tools/creatures_v2/run.py executioner --against art/enemies/executioner-v1/executioner.glb
python -I tools/creatures_v2/run.py --testbed quadruped  # biped | quadruped | octopod
blender -b --factory-startup -P tools/creatures_v2/sheet.py -- SPEC   # contact sheets of every clip
python -I tools/creatures_v2/new_spec.py rat             # a rat's spec from templates/rat.json
godot --headless --path . --script res://tools/creatures_v2/check.gd -- CATALOG [OUT_DIR] [MAX_TRIS]
```

The Godot check takes the build's `catalog.json`. For captures, run it through
`tools/testing/background_godot.py` (hidden desktop) with an `OUT_DIR`.

`SPEC` is a name in `tools/creatures_v2/specs/` or a path. Working files go to the spec's
`work` folder under `build/` (never imported by Godot). The model goes to its `out` folder.

## The steps

| Step | Script | What it does |
|---|---|---|
| shape | `shape.py` (Blender) | Scales TripoSG's mesh to the height, feet on the floor, facing -Y. Runs the spec's cleanup ops: `remove` (faces inside an outline, a band or a box), `press` (a fused haft pushed back into the surface), `merge`, `fill`, `keep_largest`. Decimates to the budget. Keeps the untouched shape as "Raw". |
| views | `views.py` (Blender) | Silhouettes of the raw shape and the body from each painting's view. |
| atlas | `atlas.py` (OpenCV) | Fits each painting to the raw silhouette (best overlap) unless the spec gives the fit. Paints out carried things and background, then crops into atlas regions. Derived regions colour sides no painting shows (mirrored, blurred, darkened). Cuts plate and tube parts for carried things. Shelf-packs anything without a fixed place. |
| rebuild | `rebuild.py` (Blender) | Thin parts TripoSG can't make (a rat's tail) are rebuilt as a clean tapered tube. The spec gives a rough centreline in one painting's pixels; the thickness at each ring comes from that painting's own outline, measured across the path, and pixels become metres through the fit. The depth comes from the raw mesh along the same line of sight. The old part is cut away (with any loose crumbs of it), the tube added. Writes `body.blend` and `rebuild.json`. |
| build | `build.py` (Blender) | Each face takes the region it faces most, projected straight through that view. Carried things are rebuilt as rigid parts in the same mesh. Then the family skeleton (or measured joints), distance weights, clips, and planted feet and two-hand holds through IK, baked away. Exports glb, catalog, and (with `godot`) the .tres/.tscn. |
| measure | `measure.py` (Blender) | Every frame of every clip: nothing below the floor, nothing above the ceiling, loops close, fists stay on their grips. `--against` compares point by point with another glb. |
| compare | `compare.py` + `compare_images.py` | Renders the model at rest through each painting's view. Reports silhouette overlap and writes `WORK/review/index.html`: painting, model, where they differ, and the rig drawn over the painting (its left cyan, right magenta, middle yellow) to check each joint sits where the painted body bends. A region may set its own `min_overlap` (and `min_overlap_why`) when its painting leaves something out on purpose, as the Executioner's back leaves out his axe. |
| (Godot) | `check.gd` | Loads the model as the game would (or puts a testbed's together at runtime) and checks clips, loops, held poses, one mesh and draw, triangles, opaque mipmapped atlas, height, framing envelopes, fades, still mode, and that every clip starts clean whatever played before it. Optional captures on a cave floor at phone size: poses, an angle, from behind and from the side (where front and back paintings meet), lit by a lamp that moves with the camera. |

Views: `front`, `back`, `left` (its left flank, head on the painting's left), `right`, `top`
(head up), `bottom`, `high_front`, `low_back` (`common.py` CAMERAS).

## Families (`tools/creatures_v2/families/`)

Each family has template joints as fractions of the raw shape's box, bone reaches, its paintings'
views, roles with extra clips, held poses, and planted feet. A spec can replace joints and reaches
with ones measured on the creature's own mesh, as the Executioner's does.

- **biped** (goblins): 18 bones. Base clips idle, walk, attack, hurt, fall. Roles: goblin, guard
  (brace), archer (draw), drummer (drum), trapper (snare), brute (heavy, wind-up, recover),
  captain (those plus horn, rally), king (plant). A one-hand prop rides `hand.R`.
- **quadruped** (rats): 21 bones with tail and three-segment legs. Idle, walk, run, attack, hurt,
  fall.
- **octopod** (spiders): 28 bones (body, abdomen, fangs, eight three-segment legs). Idle, walk,
  attack, hurt, fall. Roles: small, spider (web, venom), broodmother (plus call).

Feet are planted: a free target bone (one per foot, on top of the counts above) holds each foot, and the leg reaches for it through IK, so
the body can crouch, rear and lunge without feet sinking or floating. Walks move the targets.
`"feet": 0` lets go (falls). The **floor guard** lifts any frame where the body would still dip
under the floor. It reports how much in the build log; anything large means the pose needs fixing.
A rebuilt tail that lies on the floor is never a reason to lift the body: where a pose would push
it into the floor, its bones bend up instead, one by one from the root, worked out as posed (so a
rat on its side bends its tail along the floor, not into it). The build log says how far.
Clip names, the blow frame (7) and the held poses match the live fight (`actor.gd`,
`combat_screen.gd`), so a new model swaps in without rule changes.

## Pose language (`posing.py`)

A pose is a dict:
- `"<bone>": (x, y, z)`: degrees about the armature axes at the bone's head;
- `"<bone>_loc"`: an offset in metres (`root_loc`, `hips_loc`, `plant.<foot>_loc`);
- `"<prop>"`: a two-hand prop, by its two fists;
- `"ik"` / `"feet"`: hand and foot holds, 0 to 1.

### Rig fit

Template joints are box fractions. Three things move them onto the creature:
- a rebuilt part's bones (`"bones"` in its `rebuild` entry) are spread along its painted centreline;
- when a long tail has stretched the box, the quadruped's `TRUNK` (nose tip to rump in template
  fractions) is fitted to the body's own length without the tail;
- `rig.set` in the spec, `{bone: [head, tail]}` in metres, corrects any joint the overlay shows
  off (or `rig.joints` replaces them all, as the Executioner's does).

## Runtime (`art/enemies/creatures-v2/actor.gd`)

Built scenes use this actor unless the spec says `"godot": {"actor": "roster"}` (the Executioner,
kept as he was). It extends the shared combat-roster actor (play, sample, set_motion, held poses)
and adds what the live rats have: `framing_bounds()` from per-pose envelopes the build measures,
`tag_clearance()` (spec `godot.tag_gap`), `set_opacity()` with a cached fading copy of the opaque
material (the ambient mouse fades in and out) and a soft `contact` shade. It mixes clips
deterministically: a bone a clip never moves goes back to rest rather than staying where the last
clip left it. That only matters when a `.glb` is loaded straight at runtime (the check does this for
testbeds): Godot's loader then drops tracks that never change, and a testbed rat's idle after its
fall stayed on its side. Imported models keep every track, so live models were never affected;
`tools/clip_reset_check.gd` proves it for all of them (52 models, 343 clip changes, 2026-12-03).

Clips are lists of (frame, pose). Every frame between keys is eased and keyed. Creature-specific
clips go in `roles/<role>.py`; the Executioner's are in `roles/executioner.py`.

## Proof so far

- **Executioner** (`specs/executioner.json`, numbers copied from `tools/executioner_3d`):
  - the atlas is pixel-identical to the live one;
  - the model has the same 9,163 triangles, 21 bones and 17 clips with the same lengths;
  - every vertex matches the live glb (0.0 m apart over 51 sampled frames);
  - the finished model overlaps the painting 83.7% (the 85% quoted earlier was the raw shape).
  - The measure step found a defect already in the live model: in `fall`, the dropped axe dipped
    up to 0.73 m under the floor and his body up to 14 cm. At the owner's request the spec then
    became his live source (`out` is `art/enemies/executioner-v1`). The fall was fixed in
    `roles/executioner.py` and the floor guard turned on. All 17 clips now stay above the floor,
    and the game's 52 Executioner checks pass.
- **Testbeds** (stand-in bodies made from each family's template, with stand-in paintings rendered
  from them off-centre, so the automatic fit has work to do):

  | Family | Fit found vs true | Overlap with paintings | Motion checks |
  |---|---|---|---|
  | biped (role "all", club prop) | within 2.5 px | 93% / 93% | 15 clips, all pass |
  | quadruped (long tail, 2026-12-03) | within 3.3 px | 97% / 97% | 6 clips, all pass |
  | octopod (role "all") | within 2.6 px | 95% / 95% | 8 clips, all pass |

  Overlaps are against paintings rendered from the stand-ins, so they show the route is
  consistent, not how real paintings will score.

  Contact sheets: `build/local-creatures-v2/testbed-*/sheets/all.png`.

- **Rat route** (2026-12-03): the quadruped testbed now has a rat's tail: long, thin, lying on the
  floor and curling sideways in the stand-in paintings, but lumpy, too thick and broken in its
  "raw" mesh, as TripoSG makes tails. From a rough eight-point path, the rebuilt tail follows the
  true one within 9.7 mm, at ×0.93 of its true thickness (×0.83–1.02 along it). The Godot
  check passes 47 checks, including fades and clean clip changes; captures in
  `build/local-creatures-v2/testbed-quadruped/native`. A rat spec made from the template, pointed
  at the stand-in paintings, ran every step (97% overlap, 3,114 triangles) and its written scene
  passed the check as the game loads it.

## For a real creature

1. The owner approves its paintings (`art/source/creature-remake-v1/<id>/`).
2. TripoSG from the main body painting, three seeds; keep the closest.
3. Make its spec: `new_spec.py <id>` for a rat (template `templates/rat.json`), else write
   `specs/<id>.json` by hand. Fill the TODOs:
   - `raw`, then run to `views` and measure any cleanup cuts on a gridded render;
   - a rat's tail path: 6–10 points along the middle of the painted tail in `body-side.png`
     pixels, root first;
   - after the first build, read the rig overlay and correct joints with `rig.set`.
4. `run.py`, then read `review/index.html` and `sheets/all.png`, and run `check.gd` on the catalog
   (with captures). `out` is under `art/enemies/remake-v1/<id>` with `godot.res_dir` to match.
5. Hook up (below) and run the fight checks. The old models stay as fallbacks until the owner
   has seen the new ones in play.

## Rats: hookup (wave 1)

| Creature | Spec | Height | Budget | Atlas | Live reference to switch |
|---|---|---|---|---|---|
| rat | `new_spec.py rat` | 0.41 m | 3,600 | 1024² | `data/enemies/rat.tres` `model`; `scripts/mine_life.gd` `MOUSE` (the ambient mouse, scaled 0.26) |
| great rat | `new_spec.py great-rat` | 0.54 m | 4,000 | 1024² | `data/enemies/great_rat.tres` `model` |
| starved rat | `new_spec.py starved-rat` | 0.35 m | 3,200 | 1024² | `data/enemies/starved_rat.tres`: sprite only today; add a `model` (the tutorial's first fight) |
| Old Whisker | `new_spec.py old-whisker` | 0.60 m | 4,200 | 2048 × 1024 | `scripts/elites.gd` `LEADER_MODELS["whisker"]` |

Budgets leave room for the rebuilt tail (about 240 triangles) inside the rank-and-file
3,000–4,500. Clip names (idle, walk, run, attack, hurt, fall) are the live rats', so no fight
rule changes. Things the live rats do that the switch must keep:
- `mine_life.gd` calls `set_opacity` and hides `contact`: the creatures-v2 actor has both.
- Combat tags and framing use `framing_bounds()`/`tag_clearance()`: both come from the build.
- Old Whisker's live actor (`creatures-refined-v2/leader.gd`) adds scars and whiskers on bones.
  His new painting should show his scars and ash-grey coat, so they come from the painting;
  whiskers are left out of paintings (brief) and would be added as separate geometry if wanted.
- Checks to run after switching: `tools/creature_refinement/occlusion_check.gd` and `review.gd`
  point at the old folders (update or retire them), plus `tools/animation_audit.gd`,
  `tools/animation_smooth_check.gd`, `tools/named_elites_check.gd`, the tutorial/first-days
  checks and the mine-life checks.

## Props painted on their own canvas (wave 2, goblins)

The Executioner's axe was painted in place on his body painting. Goblin props are painted one per
canvas (brief rule 4), so a prop now says where it goes instead (`build.py`, `atlas.py`):

- **mount** `{"bone", "grip_px", "along", "turn", "offset"}`: the prop is laid out as painted (seen
  from the front, `px_per_m` from a known length), turned about its grip pixel, and set on that
  point of the fitted bone (`along` 0 = head, 1 = tail; default 0.6), which then carries it.
- **Part kinds**, on top of plate and tube:
  - `plate` with `bulge` (metres): a domed face, for bucklers and shields;
  - `rod` `{"from", "to", "radius": metres | "alpha"}`: a round part along any painted line, its
    thickness measured across the painted outline, for grips, hafts, beaters and the staff. A
    fixed radius gives the bow string as real geometry;
  - `lathe`: turned round the painting's vertical axis from its outline, for the helm and the drum.
    The front is as painted and the back is mirrored.
- A part may name its own `painting`. A prop with `"todo": true` is skipped (waiting for its
  approved painting).
- `compare` leaves mounted props out: they are in their own paintings, not the body's.
- Limits: a plate fills any hole in its outline (a noose loop comes out solid); a rod is straight
  (a strongly curved horn wants a plate); a lathe is round (a crest or nasal needs a plate as well).

**Proof** (`run.py --testbed biped --kits`, `testbed_props.py`): stand-in props with known true
sizes, each rendered as its own "painting", in seven kits, one per goblin role. Rebuilt sizes:

| Kit (role clips) | Props: rebuilt against true size |
|---|---|
| goblin | knife within 1 mm; buckler within 1 mm |
| guard (brace) | helm within 3 mm; round shield within 1 mm; knife |
| archer (draw) | bow limbs and string within 2 mm |
| drummer (drum) | drum within 1 mm; two beaters exact |
| trapper (snare) | snare within 1 mm |
| captain (heavy, wind-up, recover, horn, rally) | horn within 5 mm (its widest ring reads a little thin); knife |
| king (plant) | horned-skull staff within 1 mm |

All seven kits pass measure (no prop or body under the floor in any clip), compare at 98% and
`check.gd` (42–60 checks each). `check.gd` now also captures each role clip (`clip-<name>.png`).
Captures: `build/local-creatures-v2/testbed-biped-<kit>/native`.

## Goblins: hookup (wave 2)

`new_spec.py <id>` writes each spec from `templates/goblin.json`. The atlas is 2048 × 1024: front
and back 640 × 1024 each, with props packed in the rest. The props start as `todo` with their
mount bones and part kinds filled in. Paintings go in `art/source/creature-remake-v1/<id>/`:
`body-front.png`, `body-back.png`, and one PNG per prop.

| Goblin | Spec | Height | Budget | Props (bone) | Role clips | Live reference to switch |
|---|---|---|---|---|---|---|
| goblin | `goblin` | 1.26 m | 3,800 | knife (hand.R), buckler (hand.L) | — | **live** (2026-12-03): `data/enemies/goblin.tres` `model` (was `fortress-goblins-3d-v1/fortress-goblin.tscn`) |
| guard | `goblin-guard` | 1.43 m | 4,300 | helm (head), round shield (hand.L), weapon (hand.R) | brace | `goblin_guard.tres` `model` (`fortress-guard.tscn`) |
| archer | `goblin-archer` | 1.33 m | 4,000 | bow with string (hand.L, turned side-on) | draw | `goblin_archer.tres` `model` (`fortress-archer.tscn`) |
| drummer | `goblin-drummer` | 1.26 m | 4,300 | war drum (spine, in front), beater (each hand) | drum | `goblin_drummer.tres` `model` (`combat-roster-3d-v1/goblin-drummer.tscn`) |
| trapper | `goblin-trapper` | 1.26 m | 4,000 | snare (hand.R), weapon (hand.L) | snare | `goblin_trapper.tres` `model` (`combat-roster-3d-v1/goblin-trapper.tscn`) |
| brute | `goblin-brute` | 1.41 m | 4,300 | weapon (hand.R) | heavy, wind-up, recover | `goblin_brute.tres` `model` (`goblin-elites-3d-v1/goblin-brute.tscn`) |
| gate captain | `gate-captain` | 1.40 m | 4,500 | horn (hand.L), weapon (hand.R) | heavy, wind-up, recover, horn, rally | `gate_captain.tres` `model` (`goblin-elites-3d-v1/gate-captain.tscn`) |
| Goblin King | `goblin-king` | 1.97 m | 6,000 | horned-skull staff (hand.R) | plant | `goblin_king.tres` `model` and `scene` (both `fortress-goblins-3d-v1/goblin-king.tscn`) |
| Skarn | `skarn` | 1.45 m | 5,000 | weapon (hand.R) | brute's | `scripts/elites.gd` `LEADER_MODELS["skarn"]` (`named-leaders-v1/skarn.tscn`) |

Heights are the live models', and so are name-tag clearances (0.68 for the brute and Skarn).
Clip names are the live ones, so no fight rules change. Things to keep at the switch:
- `combat_screen._rest_pose` holds `wind-up`, `recover` and `rally` between actions. The family
  now holds `rally` (a breathing hold with the weapon raised) as the live captain does.
- The trapper's rest pose `set-snare` exists in no live model (it falls back to idle). Add it to
  the family if the owner wants it.
- "weapon" props wait for the approved paintings, to show which weapon each role carries: a haft
  is a rod with the head as a plate, like the staff. The brute's two-handed blows can use the
  Executioner's `two_hands` hold if its weapon is two-handed.
- `goblin_queen.tres` stays as it is, for old saves.
- Checks to run after switching: `tools/fortress_check.gd`, `tools/named_elites_check.gd`,
  `tools/animation_audit.gd`, `tools/animation_smooth_check.gd`, `tools/clip_reset_check.gd`.

## Rats: converted (wave 1, 2026-12-03)

All four rats are live from their owner-approved side and top paintings
(`art/source/creature-remake-v1/<id>`), in `art/enemies/remake-v1/<id>` on the creatures-v2 actor.

| Rat | TripoSG seed | Triangles | Overlap side / top | In game |
|---|---|---|---|---|
| rat | 123 (best of 4) | 3,294 of 3,600 | 87% / 88% | `rat.tres`, ambient mouse (`mine_life.gd`) |
| great rat | 42 | 3,765 of 4,000 | 89% / 87% | `great_rat.tres` |
| starved rat | 5 (best of 10) | 2,966 of 3,200 | 86% / 84.5% | `starved_rat.tres` (new: the tutorial's first fight is 3D) |
| Old Whisker | 42 | 3,977 of 4,200 | 89% / 91% | `elites.gd` `LEADER_MODELS["whisker"]` |

- **Shape:** TripoSG from each side painting, padded with transparent margin (the paintings touch
  their canvas edges, and carry faint alpha noise to them). It sees only the side, so it guesses
  the width; the seed was chosen by the top painting's overlap. The starved rat's top region has
  its own 0.84 floor, with the reason in its spec.
- **Tails:** each centreline was traced automatically from the side painting's outline (rump to
  tip, `_traced` in the specs). The tail is laid down the middle (`depth` 0), as the top
  paintings show; TripoSG curled every tail sideways.
- **Pipeline fixes found on real paintings:**
  - `rebuild.py` now also traces TripoSG's own tail in the raw side silhouette and cuts it away
    wherever it lies. Before, a tail that hung lower than the painted one (the starved rat's)
    was left behind as a second tail.
  - Painting pixels become metres with separate across and up scales. The fit is not always
    even, and one scale put the tail too high. This also improved the testbed tail from
    9.7 mm to 3.6 mm.
  - `shape.py` reserves the rebuilt tail's triangles, so finished rats stay in budget.
- **Checks:** run.py (measure and compare) and `check.gd` (46 each) for all four; captures in
  `build/local-creatures-v2/<id>/native`. Game checks pass: enemy_models, framing, mine_life,
  named_elites, elites, monsters, map_fights, first_days, rows, encounter_save,
  animation_smooth, clip_reset (56 models), and animation_audit (a report).
- The older rat models stay in their folders (art library rule); only the references moved. The
  bat still uses `creatures-refined-v2`/`creatures-predatory-v3`.

## Goblin: converted (wave 2, 2026-12-03)

The base goblin is live from its owner-approved paintings (`art/source/creature-remake-v1/goblin`:
body front and back, knife, buckler) in `art/enemies/remake-v1/goblin`, bound in
`data/enemies/goblin.tres`. The other eight goblins wait for their own paintings.

- TripoSG from `body-front.png` centred on a transparent square 1.12× its height. Seeds 42, 7 and
  123: 42 and 7 both overlap about 92% front / 90% back; 7 was a little better. 123 left a loose
  piece below the feet (not standing, 80%).
- Nothing to cut: the painting holds nothing, so the props come only from their own paintings.
- 3,655 of 3,800 triangles: body 2,983, knife and buckler 672. Overlap 91% front, 89% back.
  `check.gd` 41 checks; captures in `build/local-creatures-v2/goblin/native`.
- Knife: the grip (485 px) is taken as a 0.10 m fist width (4,800 px/m): 0.31 m in all. The grip
  and pommel are a rod, the blade and guard a plate cut from everything above the grip. Painted
  blade-up, it ran through the wrist wrap when mounted as painted, so `turn` [90, 90, 0] points the
  blade forward out of the fist, flat to the side, edge down.
- Buckler: 1,120 px across taken as 0.28 m (4,000 px/m), domed plate, gripped at the boss.
- The side of the head stretches a little: only front and back are painted (as the Executioner).

Pipeline changes:
- `prop_reserve` (spec, triangles): `shape.py` takes it out of the body's share, as it does for
  rebuilt tails. `build.py` prints `PROPS TRIS n body m`; set the reserve from that.
- `build.py` now fails a build over `budget` (or `max_tris` where set). The Executioner sets
  `max_tris` 9,200: his axe is added after the body is cut to 9,000 (9,163 in all); he still
  rebuilds byte-identically.
- Checks after the switch: animation_smooth, clip_reset (57 models), enemy_models, framing,
  fortress, named_elites, map_fights, rows, encounter_save, monsters: all pass.

## Side paintings for bipeds (2026-12-03)

The owner found the first goblin rough from the side: with only front and back paintings, every
face that points sideways (the side of the head, the ears, the flanks) is coloured by a front or
back painting seen edge-on, so it stretches. Bipeds now get a third painting, `body-side.png`:
the **left** flank (face to the canvas's left), in the same pose. The brief records the owner's
decision.

How it is used (`templates/goblin.json`):
- `left` region from `body-side.png` (atlas 1280–1600 × 1024); `right` reads the same pixels,
  projected from the left (`"from": "left", "project": "left"`, same rect), so the right flank is
  its mirror. Props pack into the remaining 448 px strip.
- `"occlusion": true` (build.py): a face takes the view it faces most **that can see it** (a ray
  from the face towards that painting hits nothing). In a side painting the arm hides the ribs;
  without this, the ribs get the arm's colours. A face no painting sees keeps the one it faces most.
  Off by default, so earlier builds (the Executioner, the rats) are unchanged; it prints
  `OCCLUSION n of m faces ...`.
- The side silhouette is compared too, so the TripoSG seed can be picked by the side overlap as
  well (TripoSG itself still sees only the front).

Measured on the biped testbed (`run.py --testbed biped [sides|mirror] [occlusion]`). The testbed
now paints flat-lit stand-ins and its colours change front to back as well as up and down; with
`testbed_colours` build.py prints the error between each face's painted colour and the true
colour (RGB distance, linear, area-weighted):

| Paintings | Between views | Overall | Its left half |
|---|---|---|---|
| front, back | 0.030 | 0.026 | 0.031 |
| + left and right, no occlusion | 0.046 | 0.050 | |
| + left and right, occlusion | **0.021** | **0.025** | 0.029 |
| + left shared as the right (template), occlusion | | | **0.027** |

The template's mirrored right half scores 0.087 only because the testbed's right side is painted
25% darker on purpose; a goblin is near-symmetric. The testbed's colour pattern is plainer than a
real goblin's side (no ears, no vest edge), so the gain on a real painting should be larger.

Also: the testbed's club and the goblin kits sit on a body cut for the full budget, so their
specs set `prop_reserve` 40 and `max_tris` (budget + 1,000); all seven kits still rebuild every
prop within 5 mm. The Executioner rebuilds byte-identically.

Next: the goblin's `body-side.png` (and one for every goblin, including the approved guard and
archer). Then rebuild the goblin from the shape step with the template's regions.

## Goblin rebuilt with its side painting (2026-12-03)

The owner approved the goblin's `body-side.png` (left flank). Rebuilt from the shape step:
- **Depth from the side painting** (`shape.profile`, `shape.py`): TripoSG guesses depth from the
  front painting, and every seed's side silhouette matched only 80–83% of the side painting
  (lean, hunch, face and foot depth off). At each height the shape's front-to-back extent is now
  mapped onto the painting's (smoothed over about 3 cm, stretch limited to ×0.6–×1.6); x and z
  are untouched, so the front and back stay as they were. It prints `PROFILE depth ...`.
- With it, every seed reaches 90–92% from the side. Seed 5 was best on all three views:
  front 92.7%, back 91.0%, side 91.6% (was seed 7: 91% / 89%, side not compared).
- Colours from front, back and side with `occlusion` (474 of 3,080 faces take a view that sees
  them). 3,720 of 3,800 triangles (body 3,048, props 672). `check.gd` 41; animation_smooth,
  clip_reset, enemy_models, framing, fortress, monsters, map_fights, encounter_save pass.
- `atlas.py`: the prop packer looped for ever when a prop was wider than the space left beside
  full-height regions (front, back and side now fill 1,600 of 2,048 px). It now drops below
  them; earlier layouts never reached that branch, so they are unchanged (the Executioner still
  rebuilds identically).

Left: the side painting holds the hands a little further forward than the model's rig. Every new
goblin spec gets the profile and three-view comparison from `templates/goblin.json`.


## Goblin Archer: converted (2026-12-03)

From the owner-approved front, back, left side and bow paintings
(`art/source/creature-remake-v1/goblin-archer`), live in `data/enemies/goblin_archer.tres`
(`art/enemies/remake-v1/goblin-archer`). Spec `specs/goblin-archer.json`.
- **Seed:** five TripoSG seeds (front/back/side match): 42 92.1/89.3/86.7, 7 92.4/89.6/88.2,
  **5 92.1/88.8/92.6**, 2024 92.0/88.8/91.4, 123 91.8/90.0/85.5. Seed 5, with the depth profile.
- **Bow:** a `plate` (outline from the painting's alpha, 2.6 cm thick) on hand.L, with the
  string a 3 mm `rod` from nock to nock. Scale from the string's length: 1,495 px = 0.85 m
  (`px_per_m` 1,759). `turn` [105, -120, 0] was worked back from the hand's rotation at the full
  draw (frame 16), so the bow stands upright there, tilted 15° out, string towards the archer.
  284 triangles (`prop_reserve` 360 covers it and the parting caps).
- **Weights along the surface** (`"weights": "surface"`, `build.py`): a bone first claims only the
  points it can see from inside its own limb, then distance spreads along the mesh's edges.
  Raising the arms no longer drags the vest and hood. Two additions with it:
  - points blend only between neighbouring bones (a bone, its parent, children and siblings);
  - **parting** (`part_limbs`, on with surface weights): the hands are painted resting on the
    coat, so TripoSG fuses them to it. Where faces of bones three or more joints apart meet
    (hand and thigh, forearm and hips), the mesh is split, each side's hole is capped (colour
    from its rim), and scraps under 16 faces are dropped (their vertices stay, so indices don't
    move). Archer: 74 edges parted, 5 holes capped. Stretched edges at the full draw went 268 → 71.
- **Props rest on the floor** (`props_rest_on_floor`, default on): a hand-mounted prop that a
  pose pushes through the floor is turned about its grip, 4° at a time, until it rests on it.
  The archer's bow sank 16 cm in `fall`; it now turns up to 32° and rests on the floor.
- Result: 3,879 of 4,000 triangles; front 92.1%, back 88.9%, side 92.6%. `check.gd` 44, no
  failures; animation_smooth, clip_reset, enemy_models (the archer draws with its own clip),
  framing, fortress, rows and map_fights pass.

Left for review: in `attack` a coat flap near the right hand still follows the hand a little,
and the armpits stretch at the full draw. The base goblin was built before surface weights; rebuild
it with them to clear its attack shards.

## No second face from the side painting (2026-12-03)

Owner review: seen from three-quarters, the archer showed a whole face and part of a second one
beside it. Each triangle picked its painting on its own, so the head was a patchwork of front and
side triangles. The side painting's profile eye and mouth landed on the cheek and the hood beside
the front painting's face. Four atlas options (in `build.py`, set in `templates/goblin.json` and
both goblin specs) fix it:
- `normal_radius` (0.03 of height): choose by the surface's direction averaged over about 4 cm
  (only triangles facing the same way, so thin ears keep their two sides), not by each lumpy triangle.
- `prefer` {front 0.3, back 0.15}: a triangle turns to a side painting only once it faces it
  clearly more than the front or back.
- `face` {below 0.76, depth 0.4, prefer {front 0.6}}: the front 40% of the head, above the
  neck, favours the front painting much more. The side painting colours only the parts of the
  face turned well to the side (about 65° or more), where it shows cheek and temple.
- `occlusion_below` 0.76: the "can this painting see it" test runs only below the neck. Above it,
  the nose "hid" the cheeks from the front and handed them the side profile.
- `smooth` 3: each triangle takes the painting most of its neighbours use, so the joins between
  paintings run in lines.

Taking the whole head from the front and back only was tried: the second face went, but the sides
of the head smeared. Rebuilt the goblin and the archer (no shape change: the same match scores);
`check.gd` 41 and 44, game checks pass; the Executioner (none of these options) is unchanged.

## Goblin Guard and Goblin Drummer: converted (2026-12-03)

Both from their owner-approved front, back, left side and prop paintings, live in
`data/enemies/goblin_guard.tres` and `goblin_drummer.tres` (`art/enemies/remake-v1/goblin-guard`,
`goblin-drummer`). Surface weights and the goblin template's face settings, as the archer.

| | Guard (1.43 m, helm painted on) | Drummer (1.26 m) |
|---|---|---|
| Seeds front/back/side | 5: 93.4/90.1/94.3 (7, 42, 2024, 123 lower) | 2024: 92.4/89.0/90.3 (5: 92.8/88.4/89.2) |
| Triangles | 4,246 of 4,300 (props 770) | 4,249 of 4,300 (props 888) |
| Props | shield 0.50 m across (domed plate, on hand.L); cudgel 0.55 m (rod, cap comes out round, held as the knife) | drum 0.40 m across, 0.28 m tall (lathe on the spine); one beater painting, 0.38 m, in each hand |
| `check.gd` | 44, no failures | 44, no failures |

Sizes: the briefs give none, so they were chosen for the body heights and recorded in each spec's
`_px_per_m`.

New and changed:
- **Tilted lathe** (`atlas.py`, `build.py`): the drum was painted from above at an angle. A lathe
  part can now take `y` [top, bottom] (rows from the walls only), `max_hw` (handles don't widen
  the body) and `tilt_px` (each ring is read along its painted ellipse; the top cap comes from the
  painted top skin). The drum stays upright.
- **brace** (`families/biped.py`): the raised shield arm tipped the shield flat like a tray; the
  wrist now turns it back to face forward (`hand.L` 95°).
- **drum**: the hands work at the height of the drum's top skin, and the wrists roll so the
  beaters (held like knives) point inward and come down on the skin. They had stood upright.
  Pose angles turn about the body's axes in its standing pose: a roll of the hanging hand is a
  turn about the vertical (Z).
- The base goblin is rebuilt with surface weights: swinging the knife no longer drags the vest
  and skirt (`check.gd` 41).

Left for review: the drummer's forearms crumple a little at the elbows when raised; the raised beater
passes in front of his face on the up-stroke; the drum's side handles are part of the painted wall,
not modelled.
