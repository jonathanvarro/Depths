# Painted surface upgrade — Batch 1 (#350)

[Review all twelve paintings and raw repeats](../art/concepts/painted-batch1-v1/inspector.html).

Delivered per `painted-surfaces-brief.md`: Mines wall/floor/ceiling; Jail wall,
worn wall, dirty straw/stone floor and ceiling; Fortress wall, timber variant,
floor and wooden ceiling; Execution Halls dark masonry vault lining.

Unmodified full-resolution square PNGs and matching candidate materials are in
`art/textures/painted-batch1-v1/{mines,jail,fortress,execution}`. Godot imports
limit each to 512 px with mipmaps. Materials are opaque, repeating
StandardMaterial3D, linear with mipmaps (`texture_filter=3`), roughness 0.94–0.98
and specular 0.10–0.16. No alpha, emission, normal maps, custom shader or motion.
No theme/resource/gameplay/save bindings changed. Existing textures remain.

Built-in image_gen made the paintings. Exact prompts, paths, old design-reference
hashes, new-base variant lineage and immutable output hashes are retained in
`art/source/painted-batch1-v1/generation.json`. Two initial portrait-shaped wall
trials are retained there; selected walls were repainted square by imagegen,
not cropped/stretched. Packaging never bitmap-edits any painting. The full PNG
is the master and import source; 512px is the Godot import limit, not a rewritten
master. New images/material appearances await owner review.

## Required Claude integration pass

The supplied materials are **candidates**, not seamless-certified live surfaces.
Raw opposing-edge and base/variant edge differences are measured in the manifest.
Repeat previews expose mismatched joints and colour transitions. The two variant
edits preserve the broad base course structure, but do not have byte-identical
edges. Repair them jointly with their bases, retaining a common boundary strip;
independent seam cuts can shift the courses differently and break adjacency.
Use the brief's `tools/execution_blood/make_seamless.py` on separate derived
runtime siblings, never overwrite these unchanged masters. Repeat-test both axes
and alternating base/variant walls, including corners, before theme assignment.

Use one full-face wall painting per 2m × 2.4m face (256 × 213px/m), and one
floor/ceiling painting per 2m × 2m cell (256px/m). These square canvases assume
the intended UV mapping; they are not square-metre stone-size claims. Keep the
new Jail colours as painted instead of blindly reapplying the old cold multiplier.
Keep the ceiling's low blood level and existing Execution blood walls/floors.
The vault PNG is flat unwrapped lining, not arch geometry or a new arena layout.

Claude owns seam repair, full-face theme hookup and the final live density audit.
Batch 2 and props/enemy grain work remain separate. #350 stays open.

## Validation and reproduction

- `python tools/painted_batch1/package.py`: 53 master/reference/opacity/shape
  checks; measured seam diagnostics and regenerated materials/gallery.
  `--ingest` is initial unchanged-output intake only.
- `tools/painted_batch1/prepare.py` creates the ignored minimal review project.
  Import headlessly, then run `check.gd` there: 72 headless checks pass.
- Native Mobile: 96 checks / 24 neutral and warm-light captures pass, using
  `tools/testing/background_godot.py` on a private desktop, never displayed.
  Native fixtures cover the specified wall-face/cell proportions. No physical
  iPhone or live theme/UV audit is claimed.
- `node tools/painted_batch1/check_gallery.cjs`: 12 headless browser checks,
  four region filters, source dimensions, prompt disclosure and phone overflow.
  All twelve paintings and repeats visually inspected. Evidence:
  `build/local-painted-batch1-v1`.

Refresh catalogue records with `tools/painted_batch1/register.py`, stage the
new art, then run `tools/art_library/build_catalogue.py`. Existing catalogue
regressions remain the guard against unsafe unused-art conclusions.
