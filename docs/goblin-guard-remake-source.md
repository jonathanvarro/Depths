# Goblin Guard source paintings (#356)

Additional `body-side.png` supplied 2026-12-03 at the owner's request: matching
left-facing profile, empty hands, helmet shell/crest and cheek guard depth,
reinforced jack, bare feet. This side was owner-approved 2026-12-03; original
front/back/shield/cudgel remain approved. Exact built-in prompt/output/front
reference hashes are appended to generation.json; gallery includes the side.
Four additional copy/RGBA/corner-alpha/core-silhouette checks pass (20 total).
Fit all three views together and check actual side geometry before model review;
generated views are not calibrated turnarounds. Original PNGs unchanged.

[Review all four paintings](../art/concepts/goblin-guard-remake-v1/inspector.html).
Original unchanged PNGs and exact built-in image_gen prompts/hashes:
`art/source/creature-remake-v1/goblin-guard/generation.json`.

All four source paintings were owner-approved on 2026-12-03. No model, live binding, rig,
encounter, save or gameplay change is supplied here.

- `body-front.png`: empty-handed guard, narrow crested iron helmet, exposed
  ears, reinforced sleeveless leather jack, simple waist panels and wraps.
- `body-back.png`: matching rear helmet bands, upper-back plate, leather centre
  seam, rear belt loops and heels. Uses the newly generated front as input.
- `shield.png`: separate full round wooden shield, corroded iron rim and boss.
- `cudgel.png`: separate wooden club with compact iron cap and leather grip.
  This follows the existing guard kit in `tools/fortress_goblins/build.py`.

The front references only our approved original base goblin painting. The props
use written descriptions only; no third-party image or deleted lineup was used.
The guard retains the same wiry family anatomy rather than becoming a brute.

## Conversion handoff after source approval

Claude uses the existing creatures_v2 biped route. Keep shield and cudgel rigid
and separate, fit them to actual hand centres, and verify brace/attack clearance.
The brief's 1.43 m including helm is a later model target, not a measurement
inferred from this image. Preserve existing idle/attack/hurt/fall plus brace
roles and opaque runtime materials. Model and play review remain separate.

Shield rear grip/thickness and the cudgel's hidden surface need authored geometry
and matching sampled colours. Compare both body views for helmet/ear alignment,
hand pose, cloth seams, hem and feet; a generated back is not a registration
certificate. Crest tips are complete but have only 8–9 pixels of top margin;
do not trim them. Transparent-edge haze/low-alpha pixels must not become mesh:
use an explicit object mask for reconstruction and retain these PNGs unchanged.

## Verification

16 source checks passed: exact byte copies, RGBA, near-transparent corners and
complete core silhouettes. Output/reference SHA-256 hashes, dimensions, alpha
range and threshold-128 bounding boxes are in generation.json. Visual inspection
confirmed empty hands, distinct rear detail and separate props. These checks do
not certify reconstruction, rigging or native gameplay. No bitmap edits made.

Sources and gallery have `.gdignore`; saved directly in the shared working copy
for owner review and Claude handoff. Existing assets remain intact.

## Converted (Claude, 2026-12-03)

Converted from all approved paintings and live as the Goblin Guard: `art/enemies/remake-v1/goblin-guard`,
bound in `data/enemies/goblin_guard.tres`. Seeds, prop sizes and checks: `docs/creatures-v2-pipeline.md`,
"Goblin Guard and Goblin Drummer: converted".
