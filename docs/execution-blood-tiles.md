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

## Not done

- **Not bound to a theme.** The Execution Halls still borrow the Fortress look. Giving them their own
  theme with these surfaces is the next step, separate from the arena layout the owner is still
  deciding.
- **Decals not placed.** The three decals (pool, dragged stain, wall smear) aren't used yet; they need a
  Mobile-safe overlay approach.
- No physical iPhone check.
