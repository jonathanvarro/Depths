# Regional dressing source paintings (#334)

Nine original source proposals expand the Fungal Hollows, Jail and Drowned
Galleries/Black Reservoir. [Review the paintings](../art/concepts/regional-dressing-v1/inspector.html).
The [#336 production follow-up](regional-dressing-production.md) now supplies
the corresponding cleaned models and live regional dressing.
This delivery is the painting stage of the owner's ChatGPT → local 3D workflow.
It supplies no meshes, scene bindings or gameplay changes. Owner style review,
local reconstruction, cleanup and in-game review follow.

Each PNG is one complete object in a three-quarter view, on genuine alpha,
without scenery, figures or effects. Built-in image_gen made the sources;
`art/source/regional-dressing-v1/generation.json` retains the exact prompts,
original output locations, unmodified-file SHA-256s and image/alpha metadata.
No source picture has been cropped, recoloured, composited or resaved.

## Library audit and distinctions

| Region | Existing library retained | New source silhouettes |
| --- | --- | --- |
| Hollows | `cave-growth-3d-v1`: mushroom clump, shelf fungus, fungal mat and root mounts; `damp-dressing-v1`: exit mold/mushrooms, moss and curtains; `hollows-remains-v1`: three rooted bodies | Veined open cup; split fungal bole with layered exposed core; pendant lobe with a thick attachment neck. These expand volume and silhouette beyond capped mushrooms and flat mats. |
| Jail | `jail-production-v1`: cell states, wall shackles, desk, straw pallet, bundled belongings, confiscated store and remains | Empty dented iron ration bowl; small wooden sleeping headrest; one folded blanket. Humble daily-life objects, separate from the existing grouped furniture and possessions. |
| Galleries / Reservoir | `fortress-waterworks-3d-v1`: metal broken pipe, gutter and gate machinery; `damp-dressing-v1`: drowned debris, crates and barrel; #332 adds general rocks/timber/containers | Thick ceramic drain elbow; dense woven fish trap; short waterlogged mooring post. Clay, wicker and tide-stained timber provide material variety alongside the industrial iron kit. |

No old model or painting is retired. The existing goblin stash, lamp and
ancient-stonework work are separate; the latter is actively being refined by
Claude. This pack does not replace functional props with cosmetic lookalikes.

## Proposed conversion envelopes

Width × height × depth in metres. These are fitting envelopes, not measured
dimensions from a perspective picture. Preserve the generated shape with
uniform scale; use the largest scale that fits the envelope. Budget values are
proposed ceilings, not actual model counts. A lower budget is welcome where
the silhouette survives. Keep one shared opaque surface where possible,
maximum two; physical UVs and opaque vertex colour follow worked-props-v2.

| ID | Mount | Proposed envelope | Triangle ceiling | Cleanup focus |
| --- | --- | --- | --- | --- |
| hollows-cup-fungus | floor | .58 × .38 × .46 | 1,400 | Preserve a thick cup rim and hollow; veins stay paint/normal detail. |
| hollows-split-bole | floor | .42 × .75 × .40 | 1,800 | Keep the broad split and layered core; simplify tiny pores and fibrous noise. |
| hollows-hanging-lobe | ceiling | .38 × .66 × .32 | 1,600 | Top pad is the ceiling origin; the body extends downward. Blunt pores are surface detail. |
| jail-ration-bowl | floor | .28 × .09 × .25 | 1,100 | Preserve the open bowl and solid bottom; avoid an inverted cap or paper-thin rim. |
| jail-wooden-headrest | floor | .42 × .16 × .21 | 1,200 | Seat saddle and two joined feet; inspect the underside cavity and floor contacts. |
| jail-folded-blanket | floor | .48 × .14 × .34 | 1,400 | Broad connected folds; weave and stitching are material detail, never loose geometry. |
| waterworks-drain-elbow | floor | .52 × .35 × .37 | 1,600 | Keep both hollow mouths and thick ceramic walls. Inspect the unseen bend for caps. |
| waterworks-fish-trap | floor | .64 × .33 × .36 | 1,800 | Model the shell/ribs and entrance funnel. Keep weave as shallow relief/texture, not an open lattice. Wear is mild in the source; do not require a separately broken state. |
| waterworks-mooring-post | floor | .26 × .62 × .24 | 1,200 | Flat floor contact, softened notch and solid collar; deep cracks must not shred into strips. |

Use y=0 floor and +Z front in Godot. For the hanging lobe, y=0 is the ceiling
pad and negative y contains the object. Floor shapes have a real flat contact
or planted foot, independent of the source camera. No added display pedestal.

All pieces are proposed static cosmetic dressing. Reconstructed solids remain
opaque; glow, cloth translucency, lights and floating debris are unnecessary.
No poison, sickness, borrowed light, loot or interaction rules come from these
appearances. In particular the cup and pendant must remain distinguishable
from the existing usable calming-cap and trap props.

## Local production handoff

1. Use the immutable `*-master.png` files and retain raw outputs beside local
   Blender masters, outside tracked runtime folders.
2. Confirm the owner's ComfyUI queue is idle before generation. Use its
   shape-only workflow and explicit object alpha. #333 fixes the terminal
   generator's mask polarity when an object fills most of the source; check
   that fix is present before running these high-coverage sources. BiRefNet
   should not be needed for these alpha PNGs. Do not download/run a texturer.
3. Inspect the first raw shape before batching. Hollow bowls, pipes and the
   trap may need manual cavity repair; discard reconstruction crumbs and fill
   only unintended holes. Keep source veins, weave, pores and cracks out of
   the silhouette budget where possible.
4. Retopologise/decimate, register the proposed mount/envelope, add physical UVs
   and shared materials, and record actual counts/bounds/raw and final hashes.
5. Make registered static scenes and review front/rear/side views on native
   Mobile at phone framing before assigning them to regional dressers.
6. Future placement should use independent presentation dice, exclude quest,
   interaction/fight/water/door/exit clearance and existing furniture, and use
   the caller's actual floor/ceiling height. Validate saved maps and elevation
   without changing gameplay RNG or save fields. Wet debris can sit beside
   water; it must not create invisible stepping stones or cover navigation.

## Rebuild the source review

With Python/Pillow, run `python tools/regional_dressing/package.py`. It reads
and validates the source hashes, alpha, margins, resolution and stage metadata,
then writes the portable gallery without modifying the PNGs. Viewers can switch
between dark and light preview backgrounds and filter by region. The source
folder and concept gallery have `.gdignore`; no Godot import or export is needed
for this source-only pack. No animations were added or changed.

Delivery checks: 65 source validations and 12 headless gallery checks pass.
The gallery check loads all nine sources, filters three per region, switches
preview backgrounds, opens exact prompts and checks overflow at 1280, 844 and
390 pixels wide. Screenshots/report are in `build/local-regional-dressing-v1`.
For an installed Edge engine, set `DEPTHS_BROWSER_CHANNEL=msedge` and run
`node tools/regional_dressing/check_gallery.cjs` with Playwright on NODE_PATH.
