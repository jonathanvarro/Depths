# Court vampire concepts (#352 A1)

**Latest owner review, 2026-12-02:** selected trio approved: Thrall/Noble v3
and Warden v4. Earlier pending/hold notes below describe prior review states.
Turnarounds/models remain separate. Past-era attire is undecided; the black
high-collared sample is saved locally at
`E:/GitHub/Depths/build/art-references/court-attire/black-high-collared-reference.png`
with unchanged bytes and provenance. Reference only, not public production art.

**Latest review:** [imperfect renewal v2](court-vampires-imperfect-renewal.md)
responds to the owner's feedback that this first set looked too perfect after
centuries. The paintings and provenance below remain unchanged comparisons.

[Review the trio](../art/concepts/court-vampires-v1/inspector.html).
[Exact built-in image_gen prompts, paths and hashes](../art/source/court-vampires-v1/generation.json).

Three original 1024×1536 whole-character three-quarter paintings, with transparent
backgrounds, no scenery or scale figures. Concept proposals only. No turnaround,
model, animation, sound, binding or gameplay work is approved by this delivery.

| Concept | Design anchors | Review focus |
| --- | --- | --- |
| Court Thrall | hunched depleted body, plain linen, broad bronze donor collar | drained servant rather than a generic corpse; smallest proposed rank |
| Blood-starved Noble | thin angular body, faded asymmetric oxblood mantle, overextended mouth | failing preservation and Court privilege; retain human identity |
| The Pale Warden | upright officer, dark bronze-trimmed armour, pale mantle | immaculate dangerous authority; preserve beauty that feels wrong |

The shared bronze/linen/red palette and antiquity-influenced layers follow the
accepted City culture. The Warden's armour and larger shoulder mass distinguish
it from the two hungry figures. All three are unarmed; biting remains their
existing threat. The images are independently framed, **not a metric scale sheet**.
Heights, proportions across ranks and hidden/rear anatomy await turnaround review.

Sources are unmodified built-in outputs. Initial paintings and subsequent
transparency-refinement outputs are both retained, with separate exact prompts
and hashes. Metadata approval fields are authoritative: wording in a generation
request is not owner approval. Background RGB in transparent pixels can look like
brown haze in viewers that ignore alpha; browser and native composited captures
confirm clean cutouts. Generated body alpha peaks at 254, so these paintings are
not runtime opaque materials or certified reconstruction masks. Preserve original
alpha; validate/correct the reconstruction mask separately per #333 before any
local 3D run. Do not create duplicate live actors from this concept delivery.

## Review and checks

The gallery offers dark, light and checker backgrounds plus a small-view toggle,
source links and retained initial comparisons. Source intake passed **22 checks**
on first delivery (unchanged copies, full resolution, RGBA, transparent corners,
uncropped visible silhouettes); subsequent verification additionally checks stored
hashes. Edge gallery passed **10 checks** including controls and no overflow at
1278/844/390px. Native Godot 4.7.2 Mobile review passed **7 checks / 4 captures**
at 1278×590 and 1334×750, dark and light. Private desktop never entered foreground;
stderr clean. This checks displayed concept paintings, not 3D/gameplay performance
or a physical iPhone. Local evidence: `build/local-court-vampires-v1`.

`tools/court_vampires/package.py` verifies immutable sources and rebuilds the gallery.
`check_gallery.cjs` checks it in headless Edge. `native.gd` loads the PNGs directly:
run in an isolated minimal Mobile review project using the private-desktop launcher,
with absolute source and output directories after `--`.

Next: owner reviews the three designs, then approved turnarounds establish metric
heights, rear clothing, mouth anatomy and the Warden's command pose. Rigged models
and bite/drink/dazzled/call clips follow that approval; Claude retains live rules.
