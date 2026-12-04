# Sharper Jail / Execution Halls sources (#339)

Follow-up: [supply icons and periodic blood materials](supplies-and-execution-blood-art.md)
adds two surface edits and opaque seamless-repeat ShaderMaterials. The original
masters here remain unchanged; raw PNG edits alone still have edge mismatches.
Use the supplied materials for repeats. Arena placement remains held.

[Open the sixteen-piece gallery](../art/concepts/jail-execution-sharp-v2/inspector.html).
The built-in image_gen tool painted six character revisions, five modular props,
two opaque albedo candidates and three alpha decals. Original PNG bytes, exact
prompts, dimensions, input/output SHA-256 hashes and framing iterations are in
[the source manifest](../art/source/jail-execution-sharp-v2/generation.json).

The owner accepted the six earlier role concepts, explicitly preferring the
original references' spikes and elongated sharp metal, and commissioned this
revision followed by Execution Halls dressing and blood surfaces. These new
paintings are owner-approved source art; they are not approved models or
live game assets. The six earlier PNGs are retained unchanged as before/after
references. Owner feedback confirms The Executioner's name and special-boss
role for the Jail area and The Caged's hostile undead direction. False King's
identity/dialogue remain undecided.

| Source | Revision / purpose |
| --- | --- |
| Shackled | Low reaching diseased/undead adult prisoner; ashen mottled skin, grime, sharp yoke ends and cuff flanges. |
| Gaoler | Compact goblin guard; shield spikes, pointed helm and pauldrons. Shield left, cleaver right. |
| Goblin Overseer | Lean prison authority; long pointed cell-bar staff finial and metal fittings. |
| The Caged | Owner-approved hostile skeletal undead encounter; hunched standing pose, reaching hand and tall spiked head cage. |
| False King | Proud elderly prisoner; elongated crown prongs, pointed half-mask, stocks and downward blade. |
| The Executioner | Owner-approved Jail special boss, formerly labelled Headsman. Massive build, tall sharp hood/axe and cadaverous grey-green skin. |
| Execution block | Stained oak block, neck-rest recess, iron straps and stable feet. |
| Gallows frame | Whole braced fixture, pointed iron caps and one simplified rope/noose. |
| Pike fixture | Three fixed long lancet pikes on one integral stand. |
| Tool rack | One fixture carrying cleaver, mallet and hook in broad brackets. |
| Blood-gutter trough | Short open-ended stone/iron channel; straight modular mating ends. |
| Stained masonry / flagstones | Blood-heavy wall and floor albedo candidates. |
| Pool / dragged stain / wall smear | Separate isolated flat alpha decal masters. |

Every character/prop is one complete assembled subject in a single
three-quarter view on transparency, without scenery, scale figures, labels,
flames or glow. A seat and held gear belong to the character assembly.
Surface masters deliberately use orthographic views, not the object-source
format. Sharp metal has broad roots and readable tips; preserve that silhouette
when cleaning geometry instead of returning to the old blunt treatment.
Source tips can be tightly framed but are wholly inside their canvases; use
the recorded alpha bounding boxes rather than cropping by black RGB pixels.
Generated alpha may contain tiny quantisation values; do not flatten onto black.

## Conversion handoff

### Owner feedback, 2026-12-01

The Shackled silhouette was accepted but the skin read too clean/healthy.
The selected revision adds cold ash-grey/yellow-green mottling, bruised joints,
dark veins, small dry lesions, wasted tendons and ingrained dirt. The previous
sharp source remains linked in the gallery, unchanged. New source PNGs and
exact prompts are in art/source/jail-execution-sharp-v3; selected hashes are
also checked by the pack's generation.json. The owner has approved the new skin
tones and all selected artwork on 2026-12-01.

The owner replaced the passive Caged Witness direction with **The Caged**, a
hostile horror encounter. The approved revision has a weathered skull inside
the tall pointed cage, skeletal/decaying limbs, a hunched standing stance and
one reaching hand. The stool is removed. The non-hostile conversation proposal
is superseded, not a remaining design decision. Enemy stats/moves and live
bindings are later integration work; no rescue/recruitment quest is implied.

The owner has named the former Headsman **The Executioner**, the Jail area's
special boss. The existing route plan puts the Execution Halls lair off the Jail;
this art feedback does not relocate it. The new skin study tests muted corpse-grey
with a green cast, bruising and disease while retaining the boss's powerful mass.
The owner approved that skin treatment. The current live placeholder calls him
a goblin; the approved cadaverous appearance does not define new undead combat
rules. Historical filenames/record IDs keep headsman and caged-witness for
provenance; use The Executioner and The Caged as the current character names.
Live display-name/copy and model bindings still need the coordinated integration
pass. The five regional equipment pictures are separate.

Coordinate one production pass with Claude; do not build a parallel duplicate.
For props, use the current local generation workflow and verify object-alpha
mask polarity. Retain raw foundations and editable Blender masters separately.
Check the gallows rope opening, rack tool separation, gutter cavity/open ends,
and thin spike tips explicitly. Small rope twists, stitching and rust belong
in surface detail. Reconstruct long metal with deliberate solid geometry where
the AI foundation rounds it off. Real floor contact, world scale, physical UVs,
shared opaque materials and mobile draw/triangle budgets remain production work.

Character sources are appearance references. Reconstruction alone does not
deliver a rig or animation. Follow the existing animation/base contracts for
anatomy, separate weapons/shield, authored clips, floor origin and explicit
cached fades. Normal bodies must remain opaque. Resolve The Caged's standing
cage/hand clearance and False King's hand/stocks interaction before rigging.
No metric heights or movement envelopes are approved by these paintings.

## Blood surfaces

The blood intensity follows the owner's Butcher-hall direction: layered
oxblood staining, broad pools, dragged marks and wall drips. This is substantially
bloodier than the Jail. Material response and lighting should keep it readable
under torchlight rather than flattening everything to black.

The two masonry/flagstone PNGs are **albedo candidates, not certified seamless
runtime textures**. Their 2 × 2 repeat previews and measured boundary colour
differences are in the gallery/manifest. Block and mortar edges do not match
reliably enough to promise infinite tiling. Use them as bounded panels initially,
or repair boundary topology and repeat-test before making runtime tiles.
There are no authored normals/roughness maps in this delivery. Painted masonry
contains recess shading; assess that under real lighting before final materials.

The three decals have genuine alpha and no underlying wall/floor. The dragged
stain has a selected matte revision; the earlier glossy reframing remains a
retained comparison. Keep floor and vertical smear orientation distinct.
For Godot Mobile/iPhone, choose a supported receiving material/overlay approach
and check sorting, mip edges, overdraw and depth separation. Do not assume
Forward+ decal support. Keep blood a presentation layer; no collision,
slipperiness, damage or trail mechanic is introduced here.

## Scope and validation

This pack authorises source artworks and modular dressing proposals. Final
arena composition, prop placement, boss combat, story/prisoner identities and
runtime binding remain separate. Current live Jail and Execution resources
are untouched. Source/concept folders have .gdignore and stay out of runtime.

Run:
```text
python tools/execution_art_v2/package.py
node tools/execution_art_v2/check_gallery.cjs
python tools/art_library/build_catalogue.py
python -m unittest discover -s tools/art_library -p test_catalogue.py
```

The packer validates PNG hashes, source resolution, alpha, complete silhouettes,
reference hashes and truthful source stages; it never paints or rewrites a PNG.
--ingest only copies generated bytes, refusing to overwrite different bytes.
The browser check uses isolated headless Edge, no owner profile/visible window,
and verifies all images, category filters, earlier plates, repeat previews,
light/dark backgrounds and desktop/phone overflow. Runtime/GPU/iPhone testing
belongs to later model/material integration.

Delivery verification: 148 source/reference/hash/alpha/framing checks, 15
headless gallery checks and all 10 catalogue regressions pass. All sixteen
selected masters and six earlier plates were visually inspected. Private
gallery captures: build/local-execution-art-v2. No visible browser was opened.
