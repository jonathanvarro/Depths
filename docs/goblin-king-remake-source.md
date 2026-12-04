# Goblin King source paintings (#356)

Owner clothing feedback prompted a sibling revision: broad oxblood mantle,
long central tabard and iron plate clasp. These original body PNGs remain
retained earlier variants, not the proposed revised clothing selection. See
`goblin-king-clothing-v2-source.md` for new pending body views; staff unchanged.

[Review four paintings](../art/concepts/goblin-king-remake-v1/inspector.html).
Exact built-in image_gen prompts, original output/reference hashes and alpha
measurements: `art/source/creature-remake-v1/goblin-king/generation.json`.

Four source proposals await owner approval. No model, rig, live binding,
encounter, save or gameplay changes supplied.

- `body-front.png`: imposing broad low-hunched King, heavy forearms/hands,
  powerful legs, wide ears and deep-set eyes retaining goblin family features.
  Broken iron circlet, worn leather/hide vest and shoulder reinforcements,
  oatmeal wrap, broad belt, oxblood waist panels and coarse wraps. Empty hands.
- `body-back.png`: actual rear hunch, clothing seams, circlet and heels.
- `body-side.png`: left-facing profile for low hunch, muzzle/skull and torso depth.
- `staff.png`: separate horned animal-skull staff, stout wood, close leather
  bindings, plain grip and iron collar; no effects or dangling components.

Direction follows the retained written King notes; no third-party image inputs
or deleted lineup used. Front references only our approved original common
goblin as species/style guide; rear/side reference the new front. Staff uses
written descriptions only. Original PNGs copied unchanged with source alpha;
no bitmap edits and no replacement of existing approved art.

## Claude conversion after source approval

Use creatures_v2 biped king role. Brief height 1.97 m and new_spec's 6,000-tri
budget are later model targets, not inferred image measurements. Keep broad
hunch, heavy arms and face coherent across views; author actual shape depth,
then compare front/back/side renders. Generated paintings need alignment and
are not calibrated metric turnarounds. Check broken circlet continuity.

Staff remains rigid and separate. Fit actual grip, floor contact and skull/horn
depth. Rebuild slender parts as solid geometry using painted proportions and
sampled colours; preserve skull cavities and complete unseen surfaces. Existing
staff-plant animation and weight shift need hand/floor clearance through all
clips; source approval does not approve new timings or rules. Check tile
envelope, combat framing and full clip bounds. Keep runtime bodies opaque.
Skarn remains a separate later source set.

Use explicit reconstruction masks to exclude low-alpha edge haze, preserving
unchanged alpha. Source copy/RGBA/corner/core-silhouette checks in gallery
validation.json do not certify models/native animation/gameplay. Sources and
gallery have `.gdignore`; existing assets remain intact.

16 source checks pass. Front hands/feet and staff ends have very tight but
complete margins; do not trim them. Side output is 1199×1312 versus 1024×1536
for the others; align silhouettes and pose rather than assuming equal image
scale. Its torso turns slightly to reveal construction; reconcile that during
fitting rather than treating it as a calibrated 90° projection.
