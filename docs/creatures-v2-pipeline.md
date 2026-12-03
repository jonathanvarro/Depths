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
```

`SPEC` is a name in `tools/creatures_v2/specs/` or a path. Working files go to the spec's
`work` folder under `build/` (never imported by Godot). The model goes to its `out` folder.

## The steps

| Step | Script | What it does |
|---|---|---|
| shape | `shape.py` (Blender) | Scales TripoSG's mesh to the height, feet on the floor, facing -Y. Runs the spec's cleanup ops: `remove` (faces inside an outline, a band or a box), `press` (a fused haft pushed back into the surface), `merge`, `fill`, `keep_largest`. Decimates to the budget. Keeps the untouched shape as "Raw". |
| views | `views.py` (Blender) | Silhouettes of the raw shape and the body from each painting's view. |
| atlas | `atlas.py` (OpenCV) | Fits each painting to the raw silhouette (best overlap) unless the spec gives the fit. Paints out carried things and background, then crops into atlas regions. Derived regions colour sides no painting shows (mirrored, blurred, darkened). Cuts plate and tube parts for carried things. Shelf-packs anything without a fixed place. |
| build | `build.py` (Blender) | Each face takes the region it faces most, projected straight through that view. Carried things are rebuilt as rigid parts in the same mesh. Then the family skeleton (or measured joints), distance weights, clips, and planted feet and two-hand holds through IK, baked away. Exports glb, catalog, and (with `godot`) the .tres/.tscn. |
| measure | `measure.py` (Blender) | Every frame of every clip: nothing below the floor, nothing above the ceiling, loops close, fists stay on their grips. `--against` compares point by point with another glb. |
| compare | `compare.py` + `compare_images.py` | Renders the model at rest through each painting's view. Reports silhouette overlap and writes `WORK/review/index.html`: painting, model, and where they differ. |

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
Clip names, the blow frame (7) and the held poses match the live fight (`actor.gd`,
`combat_screen.gd`), so a new model swaps in without rule changes.

## Pose language (`posing.py`)

A pose is a dict:
- `"<bone>": (x, y, z)`: degrees about the armature axes at the bone's head;
- `"<bone>_loc"`: an offset in metres (`root_loc`, `hips_loc`, `plant.<foot>_loc`);
- `"<prop>"`: a two-hand prop, by its two fists;
- `"ik"` / `"feet"`: hand and foot holds, 0 to 1.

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
  | quadruped | within 2.9 px | 98% / 99.7% | 6 clips, all pass |
  | octopod (role "all") | within 2.6 px | 95% / 95% | 8 clips, all pass |

  Overlaps are against paintings rendered from the stand-ins, so they show the route is
  consistent, not how real paintings will score.

  Contact sheets: `build/local-creatures-v2/testbed-*/sheets/all.png`.

## For a real creature

1. The owner approves its paintings (`art/source/creature-remake-v1/<id>/`).
2. TripoSG from the main body painting, three seeds; keep the closest.
3. Write `specs/<id>.json`:
   - start with `family`, `role`, `raw`, `height`, `budget` and the atlas regions;
   - run to `views`;
   - measure cleanup cuts on a gridded render;
   - after a first build, measure joints if the template doesn't sit well.
   Thin legs and tails are rebuilt by hand in the shape step.
4. `run.py`, then read `review/index.html` and `sheets/all.png`. Set `out` under
   `art/enemies/<set>` and `godot.res_dir` for the live files. Hook up and run the fight checks.

Still to add when the paintings arrive:
- rebuilding thin parts (spider legs, rat tails) to the painted outline;
- per-creature joint fitting beyond the box template;
- a Godot `check.gd` per family.
