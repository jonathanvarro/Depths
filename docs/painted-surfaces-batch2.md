# Painted surfaces: Batch 2 (#350)

Review: [all fifteen sources and raw repeats](../art/concepts/painted-batch2-v1/inspector.html).
Exact built-in image_gen prompts, generated paths, reference hashes and immutable output hashes:
[generation.json](../art/source/painted-batch2-v1/generation.json).

## Delivery

| Set | Paintings | Identity |
| --- | --- | --- |
| Fungal Hollows / Grove | wall, floor, ceiling | muted olive stone, moss and fungal crust |
| Drowned Galleries | wall, channelled wall, floor, ceiling | cold blue slate masonry and silt |
| Black Reservoir | wall, floor, ceiling | charcoal masonry, mineral deposits and old tide mark |
| Buried City | wall, floor, ceiling | pale dusty limestone ashlar and cracked paving |
| Water | deep, shallow | dark green water / subdued grey-brown bed |

All fifteen 1254px square PNGs are unchanged tool outputs in
`art/textures/painted-batch2-v1`. Godot imports limit runtime textures to 512px,
lossless with mipmaps. Each has an opaque repeating StandardMaterial3D candidate
with linear mipmapped sampling, no emission, normal map or time terms. Walls
and the variant map one image per 2m × 2.4m face (256 × 213px/m); other surfaces
cover a 2m square (256px/m). These are mapping contracts, not live UV changes.
Existing textures, themes, shader, water scenes, gameplay and saves are unchanged.

## Water materials

The ordinary `.tres` beside each water PNG is a smooth static albedo preview.
The additional `.water.tres` candidates reference the **unchanged** existing
`drowned-water-v1/water.gdshader`, replacing only `surface_texture` and preserving
`motion_enabled=true` and `tile_meters=2.0`. That shader is opaque and uses world
XZ coordinates, two samples and the existing movement rates. It explicitly uses
nearest sampling; no smooth-water shader change is bundled in this source delivery.
Claude should review sampling during integration rather than change the shared
shader silently. Native water captures use duplicated materials with motion off;
the delivered candidates retain the original defaults. Keep the water scene's
`configure(cell, cell_size, motion_enabled)` and map-water authority intact.

## Seam and junction handoff to Claude

Raw 2×2 repeats are visible in the gallery. No painting is certified seamless.
Use `tools/execution_blood/make_seamless.py` on derived runtime siblings, retaining
these source bytes. Opposite-edge mean absolute RGB differences are recorded as
diagnostics only: they do not prove invisible seams or matching courses.

- City wall/floor have the strongest vertical-edge differences (20.74 / 14.85
  RGB levels). Repair before assigning them to a theme.
- Galleries channelled wall was edited from the new base. Its mean base-border
  difference is 4.47 RGB levels, so jointly repair the pair and test alternating
  base/variant faces; independent seam cuts can destroy the shared courses.
- Reservoir's tide mark is painted horizontally near 65% from the image top.
  Preserve its height through repair and verify left/right joins and corners
  in world space. The line is an old stain, not authority for actual water height.
  Avoid independent vertical shifts of wall tiles. The vertical raw repeat
  duplicates the tide mark; tall walls need deliberate UV/layout review.
- Water must repeat under both offset samples and while moving. Preserve the
  deep/shallow distinction. Source alpha is opaque; do not add transparency.

After seam work, switch themes with full-face wall UVs, check lantern-lit game
views and run `tools/texture_audit/audit.gd`. Physical iPhone performance and owner
art review remain. No City equipment icons are commissioned by this batch.

## Verification and reproduction

- Immutable source/reference/format checks: **62 pass**.
- Isolated Godot 4.7.2 headless texture/material checks: **98 pass**.
- Native Mobile renderer, private desktop: **128 pass, 30 captures**, clean stderr,
  never foreground. Includes both water shader candidates with preserved defaults.
- Offline Edge gallery: **13 pass**, filters and all images, no overflow at
  1280/844/390px. Catalogue unit tests: **10 pass**.

Run `tools/painted_batch2/package.py` to verify sources/rebuild materials and gallery;
`prepare.py` builds the ignored minimal review project. Canonical `.png.import`
settings are already included. Import that minimal project before `check.gd`;
pass an absolute output directory after `--`. For native rendering use only
`tools/testing/background_godot.py` on a private desktop. Local captures live in
`build/local-painted-batch2-v1/{native,browser,headless}`. `register.py` adds the
source rows to the catalogue, then rebuild with `tools/art_library/build_catalogue.py`.
