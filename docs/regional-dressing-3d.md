# Regional dressing models (#334)

The nine #334 source paintings (`art/source/regional-dressing-v1`, see
`docs/regional-dressing-sources.md`) are now static 3D dressing in
`art/dressing/regional-variety-v1` (Claude, 2026-12-01). They follow #332's
recipe (`docs/static-dressing-variety.md`) and join its placement.

| Prop | Region | Mount | Size (m, w × h × d) | Triangles / ceiling | Surface |
| --- | --- | --- | --- | --- | --- |
| hollows-cup-fungus | Fungal Hollows | floor | .58 × .37 × .46 | 1,400 / 1,400 | Fungus |
| hollows-split-bole | Fungal Hollows | floor | .40 × .43 × .40 | 1,800 / 1,800 | Fungus |
| hollows-hanging-lobe | Fungal Hollows | ceiling | .32 × .35 × .32 | 1,600 / 1,600 | Fungus |
| jail-ration-bowl | Jail | floor | .28 × .07 × .22 | 1,100 / 1,100 | Iron |
| jail-wooden-headrest | Jail | floor | .36 × .16 × .17 | 1,200 / 1,200 | Wood |
| jail-folded-blanket | Jail | floor | .38 × .14 × .31 | 1,400 / 1,400 | Cloth |
| waterworks-drain-elbow | Galleries / Reservoir | floor | .47 × .35 × .36 | 1,600 / 1,600 | Clay |
| waterworks-fish-trap | Galleries / Reservoir | floor | .52 × .33 × .32 | 1,798 / 1,800 | Wicker |
| waterworks-mooring-post | Galleries / Reservoir | floor | .25 × .50 × .24 | 1,200 / 1,200 | Wood |

Every piece fits its proposed envelope with one uniform scale (the largest
that fits), so the narrowest proposed dimension sets the size.

## How they were made

1. **Shapes:** `tools/triposg/generate.py` on each unchanged `*-master.png`
   (own alpha, seed 42, 25 steps, depth 8), 11–13 s each. The cup fungus came
   out as a wide, shallow wavy cup with every seed tried (42, 7, 1234); seed
   42 was cleanest. Raw meshes stay local in `build/local-regional-dressing-3d-v1/raw`.
2. **Finish:** `tools/regional_dressing/finish_meshes.py` (headless Blender
   5.2), adapted from #332's finisher: drop crumbs, turn long pieces across the
   view, fit the envelope, cut a small flat floor contact (or, for the hanging
   lobe, a flat pad at y=0 with the body below), light smoothing, decimate to
   the ceiling, physical-metre UVs (wood follows the long axis) and UV2 phase.
3. **Colour:** unlike #332's flat base tones, each prop's opaque vertex
   colours are sampled from a softened copy of its source painting,
   projected from the front (converted from the PNG's sRGB to linear).
   Vertices just outside the painted silhouette take the nearest painted
   colour, so no transparent-background black leaks in.
4. **Surfaces:** one draw each. Shared micro-texture shaders add detail over
   the painted colour: the existing worked-props-v2 Wood, Iron (metal) and
   Cloth, plus three new ones here: `fungus.gdshader` (mottling, veins,
   pores), `clay.gdshader` (grit, throwing rings, silt) and `wicker.gdshader`
   (an over-under weave as shading only; the mesh stays a solid shell). All
   opaque, no ALPHA. `presentation.gd` swaps them in by surface name; props
   are always still and cast no shadows.

Editable masters: `build/local-regional-dressing-3d-v1/masters`.

## Placement

`scripts/static_dressing_variety.gd` adds each region's three to its #332 pool
(Hollows/Grove: the fungi; Jail: bowl, headrest, blanket; Galleries/Reservoir:
the waterworks pieces). The same rules apply: at most six per floor from a
seeded shuffle of wall-edge cells, with interactions, story sites, fights,
water, doors/stairs, gates, floor cuts, lost bodies and existing dressing
excluded, no collision, no gameplay dice or save fields. Ceiling-mounted
pieces hang from the area's real roof height (`Main._wall_height()`, e.g.
3.2 m in the Grove).

## Checks

- `tools/regional_dressing/check.gd`: hashes of models and unchanged
  paintings, budgets, one draw, opaque painting-sampled colour, physical UVs,
  shared micro-texture surface, envelope fit, floor/ceiling origin, always
  still, no lights/collision. Headless 100/0; native on the hidden desktop
  137/0 with 37 captures (`build/local-regional-dressing-3d-v1/native`).
- `tools/static_variety/check.gd`: 5,274/0, now expecting all 18 prop types
  (#332 + #334) across its seeded maps and checking each mount height.
- Art catalogue rebuilt; 10/10 tests.

Still open: owner style review, physical iPhone performance, and a playtest
look at the Hollows, Jail and Galleries with the new pieces.
