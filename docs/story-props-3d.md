# Story props in 3D: lower water gate, wounded keeper, goblin stash (#341, #343)

Three story props made from ChatGPT's single-object source paintings and bound in the game
(2026-12-02). Files are in `art/props/story-props-3d-v1`.

| Scene | Used by | Size (W × H × D m) | Triangles | Surface |
| --- | --- | --- | --- | --- |
| `lower-water-gate.tscn` | `data/events/quest_lower_gate.tres` | 1.60 × 0.57 × 1.60 | 2,432 | Stone |
| `wounded-keeper-seated.tscn` | `data/events/quest_keeper.tres` | 1.26 × 1.04 × 0.99 | 6,000 | Plain |
| `goblin-stash.tscn` (closed) | `data/events/chest_goblin_stash.tres` | 0.95 × 0.69 × 0.66 | 3,000 | Stone |
| `goblin-stash.tscn` (searched) | same scene, `state = "empty"` | 0.95 × 0.67 × 0.84 | 3,000 | Stone |

`catalog.json` has exact bounds, hashes, the fitted painting view and the cleanup record.

## How they were made

Same route as the Execution Halls props (`docs/execution-halls-props-3d.md`): local TripoSG
(shape only, the paintings' own alpha), then
`blender -b --factory-startup -P tools/story_props_3d/finish_meshes.py -- RAW_DIR MASTER_DIR`
(fit the size, flat floor contact, decimate to budget, physical-metre UVs, painting-sampled
opaque vertex colour). No texturing model was used.

Differences:

- **The gate's shape is authored, not generated.** TripoSG rebuilt the grate painting as
  160–300 separate shells (every stone and bar on its own) across four seeds and a finer
  octree; decimating that to the phone budget shredded it, and a voxel remesh lost the kerb.
  The object is plain geometry, so `tools/story_props_3d/build_gate.py` builds it from bevelled
  blocks in the painting's proportions: a two-course stone kerb with taller corner stones, a dark
  pit, an iron frame with six slats, a cross strap, hasp, pull ring and rivets. Its colours are
  per-piece values measured from the painting (stone, rust iron, darker ring, black pit), with
  each stone slightly lighter or darker. Run it before the finisher:
  `blender -b --factory-startup -P tools/story_props_3d/build_gate.py -- RAW_DIR`.
- **The keeper has a plain surface.** Skin, cloth and leather share one draw, so instead of a
  wood/stone micro-texture she uses `plain.tres` (vertex colour with a faint grain, matte).
  She is a static figure, not rigged. Her front faces +Z: the package's entrance is south of
  her cell, so the party sees her face as they walk in. Her cell has no wall beside it, so she
  sits in the middle of it.
- **One stash scene, two models.** `stash.gd` keeps the old container's `state` API
  (`closed`/`empty`), so Main's `_empty_prop` shows the searched model after looting, and on
  return visits. The Damp Caves still swap in ChatGPT's wet stash (`Main.DAMP_PROPS` has the
  new path as well as the old one).

The gate needs only its closed look: opening it still turns the cell into the stair down
(`_open_gate_stair`), which removes the prop. `tools/story/build_packages.gd` now writes the new
gate path, so a package rebuild keeps it. Old scenes (`story-slice-v1/lower-water-gate.tscn`,
`cave-events-v1/goblin-stash.tscn`, the borrowed `opening-bodies-v1/fallen-a.tscn`) are retained.

Raw meshes, gate trials, Blender masters and renders are local in `build/local-story-props-v1`.

## Checks

`tools/story_props_3d/check.gd`: unmodified source paintings and models (hashes), live event
bindings, the Damp Caves swap and the package builder, one opaque draw, vertex paint/UV/UV2,
triangle budgets, envelope, floor contact, the stash's two states, exact still mode.
Headless: 54 checks pass. Native Mobile renderer on the hidden desktop: 71 checks, 17 captures.
Existing `damp_sites_check`, `quest_sites_check` and `event_prep_check` pass.

## Still to do

- Owner review (2026-12-02): the gate and stash are approved. The keeper is fine for now, but
  if she ever moves around (walks, follows the party), she should become a rigged keeper model
  animated into the seated/lying pose, not this fixed sculpt (#346).
- No physical iPhone check yet.
