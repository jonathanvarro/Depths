# Execution Halls props in 3D (#339)

Five static props made from the owner-approved #339 paintings
(`art/source/jail-execution-sharp-v2`, 07–11). They are in
`art/props/execution-halls-v1` and are **not placed in the game yet**: the
Execution Halls arena composition is held for the owner
(`docs/jail-and-execution-direction.md`).

| Scene | Size (W × H × D m) | Triangles | Surface |
| --- | --- | --- | --- |
| `execution-block.tscn` | 0.90 × 0.55 × 0.79 | 3,000 | Wood |
| `gallows-frame.tscn` | 2.00 × 2.12 × 0.95 | 2,999 | Wood |
| `pike-fixture.tscn` | 1.00 × 1.91 × 0.46 | 2,600 | Iron |
| `tool-rack.tscn` | 1.10 × 1.57 × 0.69 | 2,998 | Wood |
| `blood-gutter.tscn` | 1.00 × 0.21 × 0.51 | 2,396 | Stone |

`catalog.json` has the exact bounds, hashes, fitted painting view and cleanup
record for each one.

## How they were made

Same route as the #334 regional props (`docs/regional-dressing-3d.md`):

1. Local TripoSG, shape only, from the unmodified paintings
   (`tools/triposg/generate.py ... --faces 0 --suffix _exec`; seed 42, 25 steps,
   octree 8, fp16, the paintings' own alpha). No texturing model was used.
2. `blender -b --factory-startup -P tools/execution_props/finish_meshes.py -- RAW_DIR MASTER_DIR`:
   keep the solid object, fit the size, cut a flat floor contact at y=0,
   decimate to the budget, physical-metre UVs, and opaque vertex colour
   sampled from the painting. The painted blood rides in that vertex colour.
3. `presentation.gd` swaps the GLB's material for the shared worked-props-v2
   Wood/Iron/Stone surface. One opaque draw each, no lights, collision or
   per-frame work, no shadow casting.

Differences from the regional recipe:

- **Colour from the painting's own viewpoint.** The paintings look down on
  their subjects at three-quarters, so a straight-on projection put the
  gutter's red channel over its grey stone rim. The finisher now tries turns
  of −70° to 70° and elevations of 0° to 60°, keeps the one whose projected
  outline best matches the painted alpha, and samples from there
  (`painting_view` in the catalogue: block −20°/25°, gutter −40°/35°).
- **No smoothing pass.** These are hard-edged timber, iron and stone pieces,
  and smoothing rounded the block's straps and the gutter's stones.
- **Thin metal survived.** The noose, pike tips, rack cleaver/mallet/hook and
  spiked finials all reconstructed as solid shapes; they got slightly larger
  budgets (2,600–3,000) so decimation keeps their points.
- **Gallows stretched 20% taller.** The painting is nearly square; its plain
  posts were stretched so the noose hangs at a believable height under the
  2.4 m ceiling.
- **Modular gutter.** Each piece is exactly 1 m long with both ends cut flat
  and centred, so two make a cell and runs of any length mate end to end
  (`metadata/modular_length_m`).

Raw TripoSG meshes, editable Blender masters, clay renders and native
captures are local in `build/local-execution-props-v1`.

## Checks

`tools/execution_props/check.gd`: unmodified paintings and models (hashes),
one opaque shared-surface draw, vertex paint/UV/UV2, triangle budgets, size
envelope, floor contact, clearance under the 2.4 m ceiling, exact still mode,
and the gutter's exact 1 m centred length. Headless: 62 checks pass. Native
Mobile renderer on the hidden desktop: 83 checks, 21 captures (three views
and a phone view per prop, plus an overview with a three-piece gutter run).

## Still to do

- Owner review of the models.
- Placement, once the Execution Halls arena composition is decided. They are
  floor props that sit against a wall; the gallows needs a 2 m-wide clear
  stretch, and gutters run along walls or across a floor in 1 m pieces.
- The six characters (rigging/animation) and the blood surfaces/decals from
  #339 are separate work.
- No physical iPhone check yet.
