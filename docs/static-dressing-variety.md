# Static dressing variety (#332)

Nine additional props give the existing cave dressing more silhouettes:
three timber forms, three rock shapes and three damaged containers. The
sources follow #330's single-object, transparent three-quarter contract.
`art/dressing/static-variety-v1/README.md` lists sizes and mesh budgets;
`catalog.json` records actual bounds, triangle counts and model/source hashes.

## Production

Original generated paintings and exact prompts are retained unchanged under
`art/source/static-dressing-v1`. Each depicts one whole object, without scenery,
scale figures, labels, alternate views or effects. Broad connected volumes and
simple blunt breaks suit local reconstruction. Normal source-image alpha is
preserved; no repaint or background edit is hidden in the mesh preparation.

The local TripoSG recipe uses seed 42, 25 steps, guidance 7, octree depth 8 and
fp16. Raw outputs and the initial trials remain in ignored build folders;
production GLBs are cleaned, not a direct raw export. Blender applies source
transforms, drops small reconstruction crumbs, establishes a stable floor cut,
smooths minor noise, decimates to budget, assigns physical UVs/UV2/opaque vertex
paint and exports registered GLBs. The barrel axis uses area-weighted surface
normals because its damaged body can be shorter than its diameter, making
position PCA ambiguous. All editable `.blend` masters remain local.

Shared Wood, Stone and Iron shaders reuse the existing worked-props-v2
materials. Timber also uses a shared Bark surface; a shared Barrel shader
places clean circumferential metal bands using axial UV2 coordinates. This
keeps each prop to one or two draws without material copies or new lights.
Dimensions are in metres; the floor is y=0, independent of the source camera.

### Alpha polarity correction

Visual review caught box-like stump/barrel reconstructions even though numeric
mesh checks passed. ComfyUI LoadImage outputs a **background mask** (1-alpha).
The installed TripoSG node infers polarity using mean coverage, so it can keep
that mask inverted when an object fills more than half the canvas.

`tools/triposg/generate.py` now inserts the built-in `InvertMask` node for images
with their own alpha, supplying explicit object alpha to TripoSG. The BiRefNet
path is unchanged. No installed node code or source picture was modified. The
whole batch was regenerated with the corrected route; original raw trials
remain for comparison. Regression checks cover 25/50/75% subject coverage,
the exact workflow wiring and a shape-only node allowlist. No texture-painting
model was used or downloaded.

## Live placement

`scripts/static_dressing_variety.gd` adds a separate `StaticVariety` branch after
the existing dressing. It uses independent seeded presentation dice, never
the game's random generator, map contents, flags or save fields. Existing
libraries and placements remain intact.

- #334's regional pieces join these pools (Hollows/Grove fungi, Jail bowl/
  headrest/blanket, Galleries/Reservoir waterworks); see `docs/regional-dressing-3d.md`.
- At most six additional props per supported area, chosen from a seeded shuffle
  of every eligible cell on the floor, so they spread over the whole floor
  rather than filling the first rooms in scan order (review fix, 2026-12-01).
- Regional pools keep stump/root timber to the Hollows/Grove, and use mostly
  stone/working debris in the later occupied/water areas. Tutorial, Rest Area
  approach and unlisted boss/city areas receive no new dressing.
- A prop needs an empty cell with exactly one adjacent wall. Corridors and
  corners, interactive cells, start, door/stair approaches, formation gates,
  floor cuts and their approaches, exits, water, shallow puddles, quest-site margins, fights, landmarks,
  lost companions' bodies and existing dressing are excluded.
- Actual rotated bounds fit inside the tile, at least 8 cm from its boundary.
  The full prop stays outside the central walking envelope. Wide forms are
  scaled down in the wall-normal direction's budget; no collision is added.
- Cavern placement requires a flat landing, with Main's existing terrain
  grounding applied once to the new branch. Slopes are excluded.
- Saved maps retain all topology/progress/heights. Presentation rebuilds from
  the retained seed; no save migration is required. Cached older maps can
  gain this cosmetic variety when rebuilt under the new code.

Source concept labels and category hints do not create new loot, interaction,
wood-gathering rules, damage or path costs.

## Rebuild and review

Use the existing ComfyUI service and its Python for local shape generation:

```text
C:/AI/ComfyUI_windows_portable/python_embeded/python.exe tools/triposg/generate.py <source images> --out build/local-static-dressing-v1/raw-explicit-alpha --faces 0 --suffix _static332
blender -b --factory-startup -P tools/static_variety/finish_meshes.py -- <raw directory> <local masters directory>
python tools/static_variety/prepare.py
```

`finish_meshes.py` expects the nine `<id>-master_static332_raw.glb` filenames.
`prepare.py` validates immutable source/model hashes, writes wrappers and
`provenance.json`, and makes the source gallery. No source image is rewritten.

Review the actual native views, phone framing and live area captures in
`build/local-static-dressing-v1/inspector.html`. Raw meshes, original trials,
logs and masters are alongside it. `tools/static_variety/package_review.py`
rebuilds that local HTML after the native check. The portable source gallery
is `art/concepts/static-dressing-v1/inspector.html`.

## Verification

After syncing the live Hollows integration: 4,677 native checks / 53 captures,
73 source/pipeline checks and ten catalogue regressions pass. Earlier headless
placement/model checks passed 4,624 assertions. No physical iPhone run yet.

`tools/static_variety/check_pipeline.py` checks source hashes/alpha, model hashes,
static opaque GLB data and physical paint channels, plus the alpha regression.
Run it with Python/Pillow. `tools/static_variety/check.gd` verifies the native
imported budgets, UV/UV2/vertex paint/materials, exact still mode and bounds;
three angles and phone views for every prop; and an overview.

Placement checks span 108 generated area/seed combinations, including map-save
immutability, deterministic rebuilds, regional pools, cell/centre clearance,
and exclusions. Actual Main tests visit Mines, Damp Caves, Hollows, Grove,
Fortress, Jail, Galleries, Reservoir and Cavern, verify nested furniture/machinery
footprints and terrain grounding, save a private Cavern, and continue it with matching
heights and presentation. Rendering uses an undisplayed private desktop and
private save/settings paths. Physical iPhone performance and owner style/play
review remain unverified; native desktop captures do not establish phone FPS.
