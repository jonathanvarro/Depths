# Surveyors’ climb, Hob and Wenna — source concepts (#348)

[Offline review gallery](../art/concepts/surveyors-builders-v1/inspector.html)

The owner commissioned the Surveyors’ climb next, followed by builder concepts
for Hob and Wenna. These four original built-in image_gen paintings are source
proposals awaiting visual approval. Each shows one whole subject in one
three-quarter view on genuine alpha, without scenery, scale figures or effects.
The PNGs remain byte-identical to the generated outputs; exact prompts, output
hashes and the secured climb's reference hash are in
`art/source/surveyors-builders-v1/generation.json`.

## Surveyors’ climb

Two paintings describe the existing Cavern gate (#305): a narrow recessed rock
fissure with six staggered worn iron pegs, two broken stubs, scratched survey
chevrons and an upper eye anchor; then the same design with a stout hemp rope
tied through the anchor. The rope clears the surviving peg tops. The cracked
rock is a shallow wall module, not an open doorway or a separate landscape.
No chest, ladder, platform or traversable upper floor is invented by the art.

For production, author **one shared rock/peg foundation** and a separate secured
rope. The perspective images are not metrically registered state meshes. Do not
reconstruct them independently and swap whole rocks, or infer repaired pegs from
the opened state. Model broad fractures, peg roots and ring opening deliberately;
keep grain, small scratches and rope fibres as surface detail. No thin fringe.
The upper tie and lower rope end must remain attached/contained in the envelope.

The current stand-in is about 3 m tall and is anchored at `map.floor_y` on the
far wall of a 2 m cell. This is existing code context, not a dimension measured
from the painting or a new approved model envelope. Fit the real wall/roof and
preserve camera clearance before binding. Saved gate state must select rope
visibility immediately. Existing formation, cache, cost, home-return and
expedition-ending rules remain authoritative in `scripts/gates.gd`.

## Builder appearance proposals

| Existing NPC | Proposed visual identity |
| --- | --- |
| Hob | Short broad middle-aged man, cropped greying hair and beard, rust shirt, worn leather jerkin and ochre canvas apron. Belt hammer and tucked gloves; empty hands. |
| Wenna | Taller lean sturdy adult woman, dark-brown skin, compact braided bun, slate-blue work tunic, leather apron and reinforced trousers. Sheathed chisel at belt; empty hands. |

Age, build, hair and clothing are visual proposals, not approved backstory,
personality, class, stat or reward definitions. Both have balanced quiet standing
poses, visible hands and complete boots; this is not a finished animation rig,
portrait sheet, camp occupant sprite or escort interface. Names and escort
authority already exist in CampState (#189); no new NPC mechanics are supplied.

After owner source approval, coordinate character production before conversion.
If they walk/follow the party, use rigged characters animated into their poses;
a reconstructed standing sculpt is only a foundation. Rebuild clean deforming
anatomy, separate the belt tools from limb deformation and test apron/hand/boot
contacts. Do not overwrite existing companions or private body/animation masters.
No height ratio is established by separate canvases; metric proportions need
their own review. Do not assume the two paintings use the same source scale.

## Delivery and reproduction

Sources: `art/source/surveyors-builders-v1`. No model, runtime binding, route,
gate, escort, encounter, portrait or save changes. Existing paintings remain.
City equipment icons and other outstanding art work are separate.

- `python tools/surveyors_builders/package.py` validates retained source hashes,
  alpha, whole framing and reference lineage, then rebuilds the gallery.
  `--ingest` is for initial unchanged PNG intake only.
- `python tools/surveyors_builders/register.py` refreshes the four source-stage
  catalogue rows without assigning scenes or aliases. Stage files before
  running `python tools/art_library/build_catalogue.py`.
- `node tools/surveyors_builders/check_gallery.cjs` runs isolated headless Edge,
  checks all four sources/toggles/disclosures and desktop/phone overflow, and
  saves light/dark previews to `build/local-surveyors-builders-v1`.

Godot/runtime checks are unnecessary for these ignored source-only folders.
Owner art approval and later model/rig/placement reviews remain separate.

Delivery verification: 35 source/hash/alpha/framing checks, 10 isolated headless
gallery checks and 10 catalogue regressions pass. All four masters inspected
in dark/light previews; no visible browser or owner profile used. Local captures:
`build/local-surveyors-builders-v1`.
