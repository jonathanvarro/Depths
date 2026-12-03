# The Executioner in 3D (2026-12-02)

The Execution Halls' boss now has his own model, made from his approved painting
(`art/source/jail-execution-sharp-v3/06-executioner-undead-study.png`, #339). It replaces the
goblin-brute stand-in in `data/enemies/headsman.tres`. The rules are unchanged; only how he
looks and moves has changed.

## What's in `art/enemies/executioner-v1`

- `executioner.glb`: one skinned mesh (9,163 triangles, one draw) on a 21-bone rig. He is
  2.15 m tall, with his feet at y=0, and faces +Z.
- `executioner.png` (2048 × 1024, mipmapped) and `executioner.tres`: his painted colours, opaque.
- `executioner.tscn`: uses the shared `combat-roster-3d-v1/actor.gd` (play/sample/set_motion,
  still mode). `visual_height` is 2.15. The wind-ups, recover and pinned poses are held.
- `catalog.json`: source, budget, clip lengths and hash.

## How it was made (all in `tools/executioner_3d`)

1. **Shape**: the painting (with its own alpha) went through TripoSG in local ComfyUI and seed 7
   was kept. TripoSG gives the shape only; the Hunyuan texturer was never used. `shape.py`
   scales him to 2.15 m and removes the axe that TripoSG had fused to him: the blade and the
   handle's end are cut away, and the handle between his fists is pressed flat into the apron.
   It then closes the holes and decimates the mesh. The cut lines were measured on a
   metre-gridded render of the mesh, because the mesh follows the painting closely but not
   exactly.
2. **Colours**: `textures.py` (Pillow, numpy and OpenCV). His front takes the painting straight on,
   with the axe painted out (inpainted). Faces that point away from the viewer use a darker,
   blurred copy. The axe's blade and its unrolled handle are cut from the painting. The
   painting is lined up with the body by fitting their silhouettes, which overlap by 85%.
3. **Axe, rig and clips**: `rig.py` (Blender).
   - The axe is rebuilt as its own rigid part: a blade plate cut to the painted outline, plus
     the handle and pommel.
   - Weights come from each bone's distance, scaled by how far that bone reaches, so the apron
     doesn't follow the fists resting on it.
   - Clips are posed by placing his two fists. The axe follows, the hands hold it through IK
     (sliding along the handle the way real hands do in a swing), every frame is keyed, and
     the result is baked to plain bone keys.
   - The master with live IK is `build/local-executioner-v1/executioner-master.blend`.
4. **Review**: `review.py` renders contact sheets. `check.gd` is the Godot check (52 checks)
   and saves native captures to `build/local-executioner-v1/native`.

Rebuild: since 2026-12-02 his source is the shared creature pipeline
(`tools/creatures_v2/specs/executioner.json`, clips in `tools/creatures_v2/roles/executioner.py`,
see `docs/creatures-v2-pipeline.md`), which first rebuilt him identically:

```
python -I tools/creatures_v2/run.py executioner
```

The original scripts are kept for reference, but they still contain the old fall:

```
python -I tools/executioner_3d/textures.py
blender -b --factory-startup -P tools/executioner_3d/shape.py -- build/local-executioner-v1/raw/06-executioner-undead-study_s7_raw.glb build/local-executioner-v1/shape.blend
blender -b --factory-startup -P tools/executioner_3d/rig.py -- build/local-executioner-v1
```

**Fall fixed (owner, 2026-12-02).** The pipeline's checks found that in the fall the dropped axe
dipped up to 0.73 m under the floor (frames 6–15) and his body up to 14 cm.
- His knees now bend as his hips drop.
- The axe tips over in an arc and lands flat beside him.
- The floor guard lifts him on any frame where his body would still dip under the floor.

The guard also lifted feet that had sunk 1–6 cm in walk, attack, the back and brace wind-ups and
heavy blows, and pinned. Idle, hurt and recover are unchanged. Every clip now stays above the
floor; the lowest point is −4 mm.

(The raw TripoSG trials are local in `build/local-executioner-v1/raw`. `textures.py` also
writes `axe.json` there, which `rig.py` reads.)

## Clips (24 fps)

| Clip | Frames | Use |
|---|---|---|
| idle | 48, loop | breathing, axe across him as painted |
| walk | 24, loop | |
| attack | 18 | ordinary chop; blow lands at frame 7 (`strike_delay` 0.29 s) |
| wind-up-left / -right / -back / -brace | 24, held | one stance per wind-up (`CombatState.WINDUPS`) |
| heavy-left / -right / -back / -brace | 18 | the blow out of that wind-up; lands at frame 7 |
| wind-up, heavy | | the "right" pair, for anything that asks for the plain names |
| hurt | 12 | |
| recover | 24, held | axe head on the floor, leaning on it, catching his breath |
| pinned | 24, held | arched back on the spikes, struggling |
| fall | 26 | knees go, falls on his back, axe tips over and lands flat beside him; holds |

Every pose keeps the axe under the 2.4 m ceiling of the Execution Halls, and only the fall and
the recover touch the floor. The fists stay within a few centimetres of the handle.

## Fight hookup (`scripts/combat_screen.gd`)

- `_rest_pose`, brute tactic:
  - while he winds up, he holds `wind-up-<kind>` (falling back to `wind-up`);
  - when pinned (`Intent.PINNED`), he holds `pinned`.
- `_action_pose`: his heavy blow plays `heavy-<last_windup>`. The strike delay applies to
  `heavy-*` poses too, so the damage lands with the swing.
- `actor.gd`: in still mode, the `heavy-*` blows show their impact frame.

Other brutes have none of these clips, so they look exactly as before.

## Still open

- Owner look and play, and a check on a real iPhone.
- The arena prop layout (block, gallows and so on in `art/props/execution-halls-v1`) is still
  waiting on the owner.
- (Done 2026-12-03.) His back used to be a blurred, darker copy of his front; it is now
  ChatGPT's owner-approved painted back, `art/source/executioner-back-v1/executioner-back.png`.
  See "Painted back" below.

## Painted back (2026-12-03)

The owner approved ChatGPT's straight rear painting (`docs/executioner-back-source.md`) and it now
fills the back half of his atlas (`specs/executioner.json`, region `back`). Only his colours and
texture coordinates changed: the rebuild measured 0.0 m against the previous model, so shape, axe,
rig, the fixed fall and every clip are as they were.

- **Fit** `[-33, 34, 956, 1409]` was measured against his axe-free back silhouette
  (`views/back-body.png`, 84% overlap), not reused from the front. The painting is a little slimmer
  than the model, so the widest parts of the arms take the painting's nearest edge colours.
- **Comparison** with his axe in view is 74%: the painting leaves the axe out on purpose (it is a
  separate prop). The back region sets its own `min_overlap` 0.72 with the reason in the spec.
- **Checked:** `tools/executioner_3d/check.gd` 52, `tools/creatures_v2/check.gd` 62, and hidden-desktop
  captures from front, back and side (`build/local-creatures-v2/executioner/native`). Mantle, crossed
  apron straps, belt, trousers and boot heels read from behind; the side join shows no hard seam.
