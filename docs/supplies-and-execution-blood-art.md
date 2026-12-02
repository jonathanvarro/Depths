# Supply icons and Execution Halls blood materials

[Offline review gallery](../art/concepts/supplies-blood-v1/inspector.html)

The owner requested the three newly playable supply items, followed by the
Execution Halls blood wall/floor textures. Five original built-in image_gen
paintings are retained unchanged in `art/source/supplies-blood-v1`, alongside
exact prompts, generated paths, old-surface references and SHA-256s. New artwork
awaits owner visual review. Earlier approved surface PNGs remain unchanged.

## Supply items

| Item | Picture | Existing resource |
| --- | --- | --- |
| Climbing spike | One battered iron piton with an eye and compact ochre rope loop. | `data/items/climbing_spike.tres` |
| Bottled Echo | Sealed smoky teal stoneware flask with brass collar and incised shoulder rings. | `data/items/bottled_echo.tres` |
| Gravewax | Cold grey wax cake in a folded buff wrapper, with an exposed scooped corner. | `data/items/gravewax.tres` |

`art/items/supplies-v2` holds 128px icons and direct-from-master 64px siblings.
These follow the existing fitted/hard-alpha/padding/no-dither/64-colour contract.
Only each resource's Texture2D icon path changes. Descriptions, effects, values,
prices, stacks, timings, use rules and all other fields are preserved; the
manifest records normalized nonvisual hashes and previous icon paths.
The old pick, brew flask and votive-candle pictures remain available.
No equipment list, item definitions or new mechanics were invented.

## Execution Halls surfaces

New edits preserve the approved cold chipped masonry, broad flagstones and
substantial dark burgundy/oxidised blood. Standard 512px RGB exports and opaque
materials live in `art/textures/execution-blood-v1`. Mipmaps are enabled.

The generated PNGs alone are **not certified seamless**: raw opposing-edge
measurements are retained in the manifest and the gallery shows plain repeats.
Use `blood-wall.tres` / `blood-floor.tres` for seamless repetition. Their shared
spatial shader blends four periodically shifted samples within 12% edge bands.
Each shifted sample is suppressed around its own wrap, with smooth weights
and explicit texture gradients to avoid hard seams and mip-level jumps.
Interior paint is unchanged; transitions can soften/double nearby stone joints.
The 3×3 rendered repeats and lit corner expose that tradeoff for review.
This is an explicit material solution, not a claim that the raw tile was repaired
to pixel-matching edges. Do not drop the PNG into a plain repeating material.

The shader uses four filtered texture samples per fragment, one draw per mesh,
no time-dependent effects, no emission and no ALPHA. It stays opaque under the
Mobile renderer. UV tile scale is caller-owned; default one tile per UV square.
No mesh dimensions, collision or light budget is assigned by the painting.
Physical iPhone performance and final arena material/style review remain.

The materials are ready for a coordinated integration pass, but are deliberately
unbound: the owner is holding final Execution Halls arena/boss composition.
No theme, arena layout, blood-decal placement, creature or save behavior changed.
Existing decals remain their own 2D art, not model-generation sources.

## Verification and rebuild

- `python tools/supplies_blood/package.py` verifies retained hashes and item
  fields, reproduces exports and gallery. First intake: `--ingest`; `--wire`
  performs only the three existing icon-path substitutions.
- `tools/supplies_blood/check.gd` checks real resource loads and all three
  pictures in Pack, loot and merchant screens at 1278×590 and 844×390 with
  phone safe-area insets. Inspection preserves inventory, time and purse.
- Native Mobile captures test 3×3 repeats through the same sampling include
  used by the spatial material, and compile/render a lit wall/floor corner.
  GPU one-sided boundary probes (epsilon versus 1-epsilon) agree within one
  encoded colour step on both axes; untreated controls show larger jumps.
  Ordinary mortar-joint contrast is recorded separately, not mistaken for a seam.
- Run GPU checks only through `tools/testing/background_godot.py` on a private
  desktop, never the owner's visible desktop; isolate APPDATA and saves.
  Local evidence: `build/local-supplies-blood-v1`.

Completed checks: 33 package checks (39 with explicit wiring), 42 headless Godot
checks, 71 native checks / 21 captures. Private launcher: exit 0, no timeout,
test never foreground. Native previews copied unchanged into the gallery.
10 headless browser checks and 10 catalogue regressions pass. Raw PNGs remain
nonseamless; the periodic-material one-sided probes agree within one encoded colour step.
