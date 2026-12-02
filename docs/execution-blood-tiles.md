# Execution Halls blood tiles: seams fixed (#339)

ChatGPT's two blood-stained albedo candidates (`art/source/jail-execution-sharp-v2/12-stained-masonry.png`,
`13-stained-flagstones.png`) showed a visible cross where copies met, so they couldn't be repeated
across walls and floors. `art/textures/execution-blood-v1` now has seamless runtime versions
(Claude, 2026-12-02). The source paintings are unchanged.

| Tile | Material | Seam step before → after (across, down) |
| --- | --- | --- |
| `stained-masonry.png` | `stained-masonry.tres` (wall) | [1.597, 2.238] → [0.829, 0.994] |
| `stained-flagstones.png` | `stained-flagstones.tres` (floor) | [1.828, 1.532] → [1.095, 0.883] |

The seam step compares the colour change across the wrap edge with the typical change between two
neighbouring lines inside the picture. About 1 means the edge looks like any other line.

## How

`tools/execution_blood/make_seamless.py` (needs numpy and Pillow, e.g. ComfyUI's embedded Python):

1. **Overlap and cut.** For each axis, the painting is wrapped onto itself with an overlap. The two
   edges are joined along the cheapest path through the overlap, the path where they already look
   alike (image quilting's minimum-error cut). The path closes on itself so the other axis still
   wraps. It mostly runs along mortar joints, so blocks stay whole and nothing is blurred.
2. **Overlap size.** The overlap width is searched for the cheapest cut. For the masonry this
   matches the course spacing.
3. **Edge matching.** A 3 px feather softens the cut. A 24 px fade then evens out what's left of the
   edges' brightness difference.
4. **Output.** The tile is resized to 1024 px square, about 3–8% stretch, and imported at 512 px
   with mipmaps, like the other surface libraries.

Exact overlaps, cut errors and hashes are in `seams.json`; 3 × 3 repeat previews are in
`build/local-execution-blood-v1`.

The materials are opaque `StandardMaterial3D` with repeat, mipmaps, and a little specular so wet
blood catches torchlight. There are no normal or roughness maps (none were delivered). The painted
recess shading reads well under a torch.

## Checks

`tools/execution_blood/check.gd` covers:
- unchanged sources and recorded tile hashes;
- opaque, repeating, mipmapped materials at 512 px;
- the wrap-edge seam measured on the image as delivered (below 1.3);
- native captures of a 3 × 3 tiled wall and floor under torchlight.

14 checks pass headless; the native Mobile run on the hidden desktop passes with 2 captures.

## The Execution Halls theme (2026-12-02)

`themes/execution-halls.tres` (Main `EXECUTION_THEME`, chosen when `_area == "execution"`) gives the
Halls their own look instead of the Fortress's:
- **Walls:** the stained masonry, one tile per 2 m wall face (`wall_face_uv`).
- **Floor:** the stained flagstones, one tile per cell.
- **Ceiling:** the Jail's cold ceiling.
- **Transitions:** the stone stairs, as in the Jail.

Doors and gates stay the Fortress's timber hall doors and barred gate, reworded ("Heavy door",
"its bars crusted dark"). It uses the stone ambience and steps. The default dresser is unchanged, so
the arena layout and boss placement are untouched; those still wait for the owner's concepts.

`tools/area_network_check.gd` checks that the Halls use the theme.
`tools/execution_blood/live_check.gd` captures first-person views from the real Halls on the hidden
desktop (`build/local-execution-blood-v1/live`).

## Not done

- **Decals not placed.** The three decals (pool, dragged stain, wall smear) aren't used yet; they need a
  Mobile-safe overlay approach.
- No physical iPhone check.

## Blood decals (2026-12-02, #339/#350)

The three approved alpha decals are now live in the Execution Halls, for the owner's heavy,
butcher's-hall blood. `tools/execution_blood/make_decals.py` makes runtime copies from the
untouched sources: cropped to the painted area, 1024 px on the long side, with fully clear pixels
filled with nearby blood colour so mipmaps don't grow dark rims (`decals.json` records crops).

| Decal | Material | Use |
| --- | --- | --- |
| `decal-pool.png` | `decal-pool.tres` (wet: roughness 0.34) | pools: about half the arena's cells, a few in the halls |
| `decal-drag.png` | `decal-drag.tres` (matte) | trails on straight hall cells; heavy end away from the arena, tail pointing in |
| `decal-smear.png` | `decal-smear.tres` | smears on about 40% of the arena's walls and a few hall walls |

`scripts/execution_dressing.gd` is the theme's dresser: the ordinary dressing, then a `Blood`
layer of alpha quads (Godot Mobile: plain quads, not Forward+ Decal nodes). Floor quads lie
6 mm up, each a hair higher than the last so overlaps never flicker; smears sit 12 mm off the
wall. Caps: 30 pools, 12 trails, 24 smears per floor. No shadows, collision, rules or saved state;
seeded from the layout, so the blood is the same on every visit. Stairs, doors, events and quest
sites stay clean, and a smear never sits behind a wall light.

The floor decals draw before the low exploration mist (`render_priority = -1`), so the mist veils
them. They first drew on top of it, but the owner's playtest (2026-12-02) found unveiled blood
stood out oddly; the mist now also fades softly against walls, steps and props. The arena's props (block, gallows, racks) still wait for the owner's layout.

Check: `tools/execution_blood/live_check.gd` (143 checks, captures on the hidden desktop; seed
339 gives 16 pools, 7 trails, 8 smears).
