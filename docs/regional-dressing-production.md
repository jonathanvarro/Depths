# Regional 3D dressing (#336)

Nine static models follow the owner's production order: Fungal Hollows, Jail,
then Drowned Galleries/Black Reservoir. The unchanged #334 paintings and their
exact prompt/hash record are included from PR #335, alongside its source review
and proposed-envelope brief. This production delivery contains that source pack
as well as the models and live placement; the separate source PR is superseded.

`art/dressing/regional-production-v1/catalog.json` is the actual mesh inventory:
final metric bounds, triangle counts, material surfaces, source/raw/final hashes
and cleanup records. `provenance.json` pins the local recipe and tool versions;
text recipe hashes use LF normalisation for portable Windows checkouts.

## Production and mounts

The owner's existing ComfyUI/TripoSG service generated shape-only foundations,
using original alpha, seed 42, 25 steps, guidance 7, octree depth 8 and fp16.
The current explicit mask inversion/corner guard from #333 is retained. Jobs
already running were left undisturbed. No texture generator was used.

Raw outputs and editable Blender masters remain under
`build/local-regional-production-v1/{raw,masters}`. Sources are unchanged.
Blender removes disconnected crumbs, uniformly fits the source envelopes,
voxel-repairs the solid, establishes a real mounting cut, smooths surface noise,
decimates, clears imported split normals and checks closed surface boundaries.
The native review caught rough wedges/colour discontinuities in the initial
Hollows trial; the retained final version has smooth normals and continuous
vertex colour. The cup remains hollow; the bowl, pipe and trap keep their
visible cavities rather than being capped across the opening.

Floor scenes have y=0 contact and +Z front. The ceiling lobe's attachment pad
is y=0 and its body extends into negative y. Source-camera framing never defines
the runtime mount. The proposed envelopes are fitting ceilings with small voxel
tolerance, not exact physical measurements from a perspective painting.

Materials are shared opaque resources: worked-props-v2 Wood/Iron/Cloth plus
Fungus, Ceramic and Wicker. Physical UV/UV2 and opaque vertex colours carry the
surface inputs. Fungal and ceramic grain uses continuous local coordinates;
wicker uses surface UVs for shallow weave. No separate reed strands, cloth alpha,
glow, lights, collision, animations or per-frame processing is added. Every
piece has an exact static `set_motion` no-op. Scenes use one or two surfaces.

## Live placement

`scripts/regional_dressing.gd` runs after the established dressers and #333's
generic variety, through a small Main call. It places at most four additional
props in each supported area, with an independent seeded shuffle across eligible
wall-edge cells. Hollows/Grove, Jail and Galleries/Reservoir have separate pools.
Other areas, the tutorial and the whole Rest approach stay outside this pass.

Existing dressing, furniture, machinery and generic-prop cells are reserved.
The existing eligibility contract excludes interactions, events, walls, doors,
start/stair approaches, quest margins, fights, bodies, deep/shallow water,
floor cuts, formation gates and slopes. Complete rotated bounds stay inside
the tile and outside the centre walking envelope. Ceiling pieces attach to the
caller's actual roof and leave at least two metres of clear headroom. Floor
pieces use `map.world_at`; height is not added a second time by Main.

The pass does not mutate map contents, exploration, quest state, gameplay RNG
or save fields. It deterministically rebuilds from saved area/seed data. Existing
cached maps can gain cosmetic dressing when their visuals rebuild. No visual
here grants food, loot, stress relief, poison, light or a new interaction.

## Rebuild and review

```text
# Run each region in the agreed order against the existing idle service:
ComfyPython tools/triposg/generate.py <three source PNGs> --out <raw directory> --faces 0 --suffix _regional336
Blender -b --factory-startup -P tools/regional_dressing/finish.py -- hollows <raw directory> <masters directory>
# Repeat finish.py for jail, then waterworks.
python tools/regional_dressing/prepare_models.py
ComfyPython tools/regional_dressing/check_models.py <raw directory>
```

Native review uses `tools/regional_dressing/models_check.gd`; live seeded and
save/continue checks use `tools/regional_dressing/live_check.gd`. Both run with
private settings/save paths and the undisplayed desktop launcher. The production
gallery is `build/local-regional-production-v1/inspector.html`, with multi-angle,
overhead and phone model views and actual region captures. Physical iPhone
performance and owner style/play review remain outstanding.

Final verification: 86 pipeline/provenance checks, 139 native model checks / 46
captures, 2,439 headless live checks, 2,463 native live checks / 24 captures and
ten catalogue regressions pass. Seeded placement spans 80 regional maps; actual
Main visits and private save/continue cover all five supported areas. Native
logs are clean, the test never became foreground, and the desktop stayed
undisplayed. All nine canonical models resolve as current 3D in the catalogue.
