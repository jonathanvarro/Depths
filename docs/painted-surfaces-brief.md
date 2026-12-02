# Brief: painted 512 px surface sets for the older areas (#350)

**For ChatGPT.** The owner decided on 2026-12-02 that every area should have the painted look:
walls, floors and ceilings about 170–260 texture pixels per metre with smooth filtering, as in
the Damp Caves (#302), Cavern/Rest Area (#308) and Execution Halls (#339). The older areas still
use 64–128 px pixel-art surfaces (12–64 px/m). See `docs/texture-sharpness-audit.md`.

Please paint new **512 px-runtime surface sets** that keep each area's existing identity. The
current small textures listed below are the design reference: same material, colour family and
mood, now painted at full resolution. Don't change or delete any existing texture; new sets go in
new folders.

## What each set needs

For each area: a **wall**, a **floor** and a **ceiling** (and a **wall variant** where the area
already has one). One square painting each, delivered like the Damp Caves surfaces in
`art/textures/damp-caves-v1`:
- **Format:** unmodified full-resolution PNG (the generator's output), exact prompt, generated path
  and SHA-256 in `generation.json`.
- **Godot setup:** a `.png.import` limited to 512 px with mipmaps, and a linear-mipmapped, opaque,
  repeating `StandardMaterial3D` (`.tres`) with roughness and specular suited to the material.
  No alpha, emission, normal maps or time-based shader terms.
- **Wall mapping:** one painting covers a whole wall face, a 2 m cell at 2.4 m wall height (the
  themes switch to full-face wall UVs). So a wall painting shows about 2 m × 2.4 m of surface:
  paint blocks, courses or rock structure at that real scale. Floor and ceiling paintings cover
  one 2 m × 2 m cell.
- **Tiling:** must repeat edge to edge (left↔right, top↔bottom). Aim for tileable paintings. Don't
  bitmap-edit them: Claude repairs any remaining seams with
  `tools/execution_blood/make_seamless.py` (minimum-error cut) and repeat-tests them.
- **Variants:** a wall variant must share the base wall's edges closely enough to sit beside it
  (as the Damp Caves variant does).
- **Lighting:** read well under warm lantern/torchlight in the dark; avoid baked strong
  directional light or deep painted shadows that fight the real lights.
- **Source contract:** exactly one flat surface, front-on, filling the canvas. No perspective,
  objects, figures, labels, frames or vignette.

## Sets, in order

### Batch 1: the early areas (largest gain; the Mines is the first area every player sees)

| Area | Theme | Current reference | Needed |
| --- | --- | --- | --- |
| Abandoned Mines | `themes/cave.tres` | `art/textures/cave-v1/wall.png`, `floor.png`, `ceiling.png` | wall, floor, ceiling |
| Jail | `themes/jail.tres` | `art/textures/stone-v1/wall_plain.png`, `wall_worn.png`, `floor.png`, `ceiling.png` (cold-tinted by `art/props/jail-production-v1/*.tres`) | wall, worn wall variant, floor (dirty straw/stone), ceiling |
| Goblin Fortress | `themes/fortress.tres` | `art/textures/fortress-v1/wall.png`, `wall-timber.png`, `floor.png`, `ceiling.png` | wall, timber wall variant, floor, ceiling |
| Execution Halls | `themes/execution-halls.tres` | interim: darkened stained masonry | one ceiling: dark masonry vault matching the #339 blood masonry, little or no blood |

### Batch 2: the deeper-cave family (#126/#139/#166/#168 designs)

| Area | Current reference | Needed |
| --- | --- | --- |
| Fungal Hollows and Grove | `art/textures/descent-walls-v1/fungal-stone.png`, `descent-surfaces-v1/fungal-stone-floor.png`, `-ceiling.png` | wall, floor, ceiling |
| Drowned Galleries | `art/textures/waterworks-v1/wet-plain.png`, `wet-channelled.png`, `descent-surfaces-v1/drowned-masonry-floor.png`, `-ceiling.png` | wall, channelled wall variant, floor, ceiling |
| Black Reservoir | `art/textures/reservoir-v1/reservoir-wall.png`, `-floor.png`, `-ceiling.png` | wall, floor, ceiling. The wall's waterline must sit at the same height at both side edges (it lines up across walls). |
| Buried City | `art/textures/descent-walls-v1/buried-city.png`, `descent-surfaces-v1/buried-city-floor.png`, `-ceiling.png` | wall, floor, ceiling; pale limestone ashlar and paving that match the #343 ruined City props |
| Water surfaces | `art/textures/drowned-water-v1/deep.png`, `shallow.png` (128 px, sharp) | painted deep and shallow water albedo at 512 px; keep the existing water scenes' shader/motion contract |

## After delivery (Claude)

Repair seams where needed, switch each theme to the new set with full-face wall UVs, and check
it in the game. Then re-run `tools/texture_audit/audit.gd`: every area should land within about
170–260 px/m. Claude separately converts the flat-colour props to vertex colour plus grain.
