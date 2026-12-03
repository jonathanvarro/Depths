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
