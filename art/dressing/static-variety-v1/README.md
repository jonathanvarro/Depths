# Static dressing variety · #332

Nine original one-object source concepts become local TripoSG foundations,
then fitted low-poly static props with physical UVs and opaque shared materials.
This is an additional library; no previous model or source was replaced.

| Asset | Family | Target width | Triangle budget |
| --- | --- | ---: | ---: |
| fallen-log-long | Timber | 1.25 m | 1,800 |
| fallen-log-knotted | Timber | 0.85 m | 1,600 |
| sawn-stump | Timber | 0.65 m | 1,600 |
| boulder-rounded | Rock | 0.85 m | 1,400 |
| rock-upright | Rock | 0.55 m | 1,400 |
| slab-low | Rock | 0.95 m | 1,300 |
| crate-collapsed | Debris | 0.65 m | 2,000 |
| barrel-split | Debris | 0.62 m | 2,000 |
| ore-bucket-dented | Debris | 0.48 m | 1,600 |

The scene origin is centred on the floor at y=0. `catalog.json` contains actual
post-cleanup bounds, triangle counts, surfaces and hashes. Each prop uses one
or two surfaces, no collider, light, sprite, process callback or animation.
`set_motion` is a no-op because these are permanently still. Runtime instances
reuse read-only materials; no per-instance material duplication.

`presentation.gd` applies worked-props-v2 Wood/Stone/Iron and the local shared
Bark/Barrel materials by GLB material name. UV0 is measured in metres. UV2.x
marks endgrain or the barrel's axial fraction, UV2.y supplies a fixed surface
phase. All vertex alpha is 1; normal shaders never write transparency.
Barrel bands are evaluated in the shader, avoiding jagged per-triangle colour
borders. The imported geometry supplies the damaged silhouette and openings.

Exact image prompts and unchanged masters: `art/source/static-dressing-v1`.
The sources are original built-in ImageGen drawings, one whole three-quarter
object each on real alpha transparency, without scale figures or scenery.
Hidden RGB under alpha-zero pixels is retained byte-for-byte in those masters.
No new third-party art was used. TripoSG's MIT shape workflow and the existing
project material shaders are recorded in `provenance.json`; no restricted
texture-painting workflow was run.

Dense meshes, initial mask trials, logs and editable Blender masters remain
local in `build/local-static-dressing-v1`. Rebuild steps and live placement
contracts: `docs/static-dressing-variety.md`. Native review:
`build/local-static-dressing-v1/inspector.html`. Source-only portable review:
`art/concepts/static-dressing-v1/inspector.html`.
