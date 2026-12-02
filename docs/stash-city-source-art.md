# Goblin stash and Buried City source art (#343)

Owner feedback now requests [damaged/partly buried City siblings](city-ruined-variants.md)
for the current ruin. All six cleaner structural sources below remain unchanged
for possible later-story reuse. Both sets are linked in the comparison gallery.

[Open the eight-painting gallery](../art/concepts/stash-city-v1/inspector.html).
The owner requested stash repaint → City structures → City equipment icons.
During the work, the owner explicitly chose **wait for a specific item list**
for the equipment stage. This pack therefore delivers the first two stages.
No City icons or equipment definitions are invented; #343 stays open for that list.

Built-in image_gen produced all eight paintings. Unmodified PNGs, exact prompts,
original generated paths, reference/output SHA-256 hashes and alpha bounds are in
art/source/stash-city-v1/generation.json. Each is one whole assembled object,
single three-quarter view and true alpha, without scenery, floor planes, display
plinths, scale figures or effects. New source art awaits owner visual review.

## Stash repaint

Closed and searched paintings retain the existing stone cairn, leather cache,
wood marker and bone-charm identity. Five broad stones replace the scattered
small rubble; leather has intact broad folds and snug straps; one chunky bone
is fixed directly to the post. This addresses the thin frayed cloth/cords that
made the earlier TripoSG foundation shard during simplification.

The searched reference opens the same leather cache with an empty shallow
interior and short strap tabs. These are **appearance references**, not
pixel-registered geometry or two finished model states. Build one common
cairn/post/cache model, then author its closed/open-empty bag states. Do not
reconstruct both paintings independently and expect an exact morph or fit.
Preserve the real closed/empty search/save authority and existing rewards.

The old sources and local foundation remain unchanged:
- art/source/backlog96-v1/goblin-stash.png
- art/source/backlog96-v1/goblin-stash-empty.png
- build/local-goblin-stash-v1

## Buried City structural set

The retained buried-city floor source informed pale grey-buff limestone, worn
chisel faces and old buff plaster. Tarnished bronze and dark timber give the
house door its own material. Stepped diamonds and recessed bands provide a
shared abstract motif, not a faction emblem, new language or lore claim.
Existing relief fragments, empty lamp niches and inscription bands remain
available for adaptation; they are not repainted as duplicate commissions.

| Source | Proposed working envelope W × H × D (m) | Production focus |
| --- | --- | --- |
| city-doorway-frame | 1.9 × 2.35 × .42 | Connected jamb/lintel/sill, true open aperture. |
| city-door-leaf | 1.35 × 2.02 × .12 | Whole leaf, broad hinge plates, three bronze straps and ring pull. |
| city-doorstep | 1.5 × .24 × .7 | Two shallow solid treads; check walking surface/threshold height. |
| city-fallen-masonry | 1.8 × 1.15 × .85 | Connected architectural block heap and fallen lintel. |
| city-dry-fountain | 1.5 × 1.2 × 1.5 | Empty octagonal basin, solid bottom, squat central spout. |
| city-boundary-stone | .48 × 1.25 × .38 | Heavy planted marker with shallow abstract incisions. |

Envelopes are proposals, not measurements from perspective paintings. The
separately painted frame, leaf and step are **not a metrically registered kit**.
Choose the actual clear passage width/height first; adjust jambs and leaf to
one shared aperture and hinge pivot. Do not fit each painting independently
to its proposed box and assume the parts mate. Preserve ordinary actor/camera
clearance and the actual ceiling; reserve a larger footprint if needed.
No household/temple identity or final room/landmark composition is assigned.

## Coordinated conversion handoff

Claude handles the next 3D stage; avoid a parallel duplicate production pass.
Use docs/local-3d-generation.md and its explicit object-alpha mask correction.
Preserve raw foundations, source hashes and editable Blender masters.
Resolve world metres, y=0 floor contact, +Z front, physical UVs/shared opaque
materials and mobile budgets in production. Keep small grain/carving/rust in
surface detail. Explicitly inspect the frame aperture, fountain basin/spout,
stash cache cavity and post/bone attachments after reconstruction.

City closed/open door appearances, passage collision, cleared rubble, seeded
placement, quests, saves and lore remain caller-owned. The doorstep does not
add a traversal/elevation rule. The fountain is dry and grants no resource;
the marker grants no route/map knowledge. No game RNG, stat or area changes
are made by these source paintings. Equipment icons await actual item names
and visual descriptions; later exports should follow the existing 128/direct64
fitted hard-alpha/64-colour icon contract without inventing stats or bindings.

## Review and checks

python tools/stash_city_art/package.py validates immutable PNG/reference hashes,
1024px+ sources, true alpha, whole silhouettes, clear corners, explicit source
stage and the frame's transparent centre. --ingest only copies generated bytes,
refusing to overwrite different masters. It does not paint or edit PNGs.

node tools/stash_city_art/check_gallery.cjs uses isolated headless Edge, no owner
profile/visible window. It checks eight masters, both categories, prompt/hash
disclosure, light/dark alpha previews and desktop/phone overflow. Private captures:
build/local-stash-city-v1. Art-library rebuild and its ten regressions follow.
Runtime tests are not applicable to a source-only delivery; source/model approval
and actual Mobile/physical-iPhone model testing remain later.

Delivery verification: 75 source checks, 12 headless gallery checks and all ten
catalogue regressions pass. All eight masters and both light-background category
galleries were visually inspected.
