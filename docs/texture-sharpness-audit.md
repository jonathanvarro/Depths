# Texture sharpness audit (2026-12-02)

**Owner decision (2026-12-02): painted everywhere.** Tracked in #350. The painting brief is
`docs/painted-surfaces-brief.md`. The Execution Halls ceiling now uses darkened stained masonry
(256 px/m) until its painted vault arrives.

The owner asked for a check that the game has a consistent resolution feel. `tools/texture_audit/audit.gd` builds every
area in real Main and, for every surface on screen (walls, floors, ceilings, doors, stairs, props
and dressing), measures **how many texture pixels cover one metre of the world**. It uses each
surface's own UV area against its world area, the imported texture size and the material's UV
scale, so atlases, full-face wall UVs, planes and models are all measured the same way. Props that
are painted in vertex colour have no texture; their painted detail is given as **colour points per
metre** instead. Props that sit on a palette of flat colour swatches are counted separately: they
have no texture detail at all.

Run: `godot --headless --path . --script res://tools/texture_audit/audit.gd -- OUT_DIR [areas…]`.
Through `tools/testing/background_godot.py`, it also saves one wall view and one long view per area.
Results, captures and a wall comparison sheet are in `build/local-texture-audit` (local only).

## Walls, floors and ceilings (what you see most)

px/m = texture pixels per metre. "Sharp" = nearest-pixel filtering (blocky up close); "smooth" =
linear filtering with mipmaps.

| Area | Theme | Walls | Floor | Ceiling | Look |
| --- | --- | --- | --- | --- | --- |
| Abandoned Mines | cave | **12** sharp (64 px) | 32 sharp | 32 sharp | very blocky |
| Jail | jail | **12** sharp (64 px) | 32 sharp | 32 sharp | very blocky |
| Goblin Fortress | fortress | **25** sharp (128 px) | 64 sharp | 64 sharp | blocky |
| Fungal Hollows | fungal | 60 sharp (128 px) | 64 sharp | 64 sharp | pixel, readable |
| Grove | fungal | 54 sharp | 64 sharp | 64 sharp | pixel, readable |
| Drowned Galleries | galleries | 60 sharp | 64 sharp | 64 sharp | pixel, readable |
| Black Reservoir | galleries | 60 sharp | 64 sharp | 64 sharp | pixel, readable |
| Buried City | city | 60 sharp | 64 sharp | 64 sharp | pixel, readable |
| Damp Caves | damp | 240 smooth (512 px) | 256 smooth | 256 smooth | painted, smooth |
| Cavern | cavern | 256 smooth | 256 smooth (ledges) | — (open rift) | painted, smooth |
| Rest Area | cavern | 173 smooth | 256 smooth | 256 smooth | painted, smooth |
| Execution Halls | execution | 240 smooth | 256 smooth | 32 sharp (Jail's), now 256 smooth (interim vault) | painted |

There are three tiers. The sharpest walls are about **20 times** as detailed as the coarsest.

1. **Original pixel set** (Mines, Jail, Fortress): 64–128 px textures. On the cave, Jail and
   Fortress walls, Godot's box layout spreads one sixth of the texture over each wall face, so they
   are 2.6 times coarser than their own floors (12 vs 32 px/m).
2. **#126/#139 deeper-cave family** (Hollows, Grove, Galleries, Reservoir, City): 128 px textures,
   one per wall face, sharp filtering, about 60 px/m.
3. **Painted 512 px set** (Damp Caves, Cavern, Rest Area, Execution Halls): smooth, 170–256 px/m.

The Cavern's 7 px/m floor reading is the backdrop plane 17 m down in the chasm, not the floor you walk on.

## Props and dressing

| Kind | Libraries (examples) | Detail | Filter |
| --- | --- | --- | --- |
| Painted texture | cavern-rest-v1, web-silk-v2, damp-dressing-v1, damp-passages-v1, damp-sites-v1, ancient-stonework-v1 | 385–580 px/m | smooth |
| Vertex colour + fine procedural grain | buried-city-v1, story-props-3d-v1, mine-refined-v2, fortress/jail-production-v1, loot-chests-v2, puzzle-fittings-v1, static/regional dressing | 20–55 colour points/m, grain is resolution-free | smooth |
| Palette swatches (flat colours) | cave-growth-3d-v1, fortress-waterworks-3d-v1, traps-sites-3d-v1, shrine-events-3d-v1, expedition-3d-v1, most of transitions-3d-v1, some KayKit | no texture detail | sharp |
| Small textures | KayKit dungeon pieces, bone-decor-v1, fungal-caverns-v1 features, drowned water | 40–100 px/m | sharp |

The newer props, painted and vertex-coloured, sit comfortably beside the 512 px surfaces. The
flat-swatch and small-texture props match the old pixel areas instead, and look plain next to
painted surfaces.

## What it would take to make it consistent

If the target is the **painted 512 px look** (the direction of every area made since #302):
walls and floors would sit at about 170–260 px/m with smooth filtering, and props would use
either painted textures or vertex colour plus grain.

| Fix | Areas | Who | Size |
| --- | --- | --- | --- |
| Execution Halls ceiling: swap the Jail's 64 px ceiling for a painted 512 px one | Execution Halls | Claude | tiny |
| New painted 512 px wall/floor/ceiling sets, then switch the themes to full-face UVs | Mines, Jail, Fortress | ChatGPT paints, Claude hooks up | largest gain; the Mines is the first thing every player sees |
| Painted 512 px versions of the deeper-cave family | Hollows/Grove, Galleries/Reservoir, City | ChatGPT paints, Claude hooks up | medium; existing 128 px designs are the reference |
| Repaint flat-swatch props as vertex colour + grain (the recipe used for the newer props) | cave growth, fortress waterworks, traps/sites, shrines, expedition, transitions | Claude | medium, mechanical |
| KayKit pieces and bone decor: smooth filtering and the shared grain | Mines dressing | Claude | small |

The quick interim fix of switching the old 64/128 px textures to smooth filtering is **not**
recommended: at 12–60 px/m it trades blocky for blurry. Real resolution has to come from new
paintings.

If the owner prefers to keep the pixel look for the early areas instead, the target becomes about
60 px/m with sharp filtering everywhere. The four painted areas and the newer props would then be
the outliers. That direction contradicts the recent art and isn't the recommendation.

Characters, creatures, the camp painting and the interface are not covered here; this audit is the
3D world.

## Update: flat-colour props now use a painted grain (2026-12-02, #350)

The palette-swatch props keep their flat colours but are multiplied by a shared grain laid over
them in world space (one repeat per 2 m). That grain was a 64 px sharp KayKit texture, about
32 px/m, which is why these props matched the old pixel tier. It is now
`art/materials/painted-grain-v1/grain.png`: a seamless 512 px greyscale grain (soft mottling,
fine grain, speckle and a few pits, same average brightness as before) with smooth filtering and
mipmaps, about **256 px/m**. Made by `tools/art/build_painted_grain.py` (seeded, reproducible).

Swapped in the shared materials of cave-growth-3d-v1, mine-3d-v1, fortress-waterworks-3d-v1,
traps-sites-3d-v1, shrine-events-3d-v1, expedition-3d-v1, transitions-3d-v1, bone-decor-v1 (both
materials) and the KayKit pilot (`scripts/kaykit_pilot.gd`). No models, scenes, colours or hashes
changed. The audit now records `grain_px_per_m` for these rows. Enemy palettes (combat roster
including the party figures, field creatures, named leaders, rat) moved to the same grain in a
follow-up the same day; `enemy_models_check`, `named_elites_check` and `named_cast_check` pass.
The `tools/*/prepare_review.py` builders now copy the painted grain into their review projects.
The old `grain-floor1.png` is no longer used by any live material; it stays as the record.
