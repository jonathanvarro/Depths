# Goblin Archer source paintings (#356)

[Review the three paintings](../art/concepts/goblin-archer-remake-v1/inspector.html).
Exact built-in image_gen prompts, unchanged output hashes and reference lineage:
`art/source/creature-remake-v1/goblin-archer/generation.json`.

Original front/back/bow paintings were owner-approved on 2026-12-03.
The additional side view was separately owner-approved on 2026-12-03. No model, rig, live
binding, encounter, save or rule change is supplied here.

- `body-front.png`: empty-handed wiry goblin with low moss hood and short cowl,
  exposed ears, sleeveless brown vest, oatmeal wrap, waist panels and bare feet.
- `body-back.png`: matching hood/cowl rear seam, vest rear seam, belt loops,
  rear panels and heels; references only the newly painted original front.
- `bow.png`: separate crooked wood stave with leather grip, without string.

Front references our approved original base goblin, props use written notes
only. No third-party inputs or deleted lineup. The first bow prompt was
moderation-rejected with no output; its exact text and successful retry remain
in generation.json. Originals were copied unchanged; no bitmap edits made.

## Claude handoff after owner source approval

Use the existing creatures_v2 biped family. Brief height 1.33 m is a later model
target, not inferred from pixels. Fit the separate bow to hand centres, author
string/nocks as geometry, preserve the existing draw/attack roles, and verify
draw clearance from hood/ears/body at phone size. Any required projectile or
arrow remains a separate piece; none is fused into these body sources. Existing
animation timing, gameplay and opaque-body contracts remain authoritative.

Compare front/back hood profile, seams, belt/hem, ears, hands and feet; rear
painting is not proof of exact registration. Ends are complete but margins
are closer than requested (about 18–30 px vertically). Do not crop the bow
tips or feet. Use an explicit object mask to exclude transparent-edge haze
from reconstruction, preserving the source alpha and original PNGs.

12 source checks pass: byte-identical copies, RGBA, near-transparent corners
and complete threshold-128 core silhouettes. Dimensions, alpha range, bounding
boxes and output/reference SHA-256 hashes are recorded. Visual inspection
confirmed rear-specific detail, empty hands and a separate stringless bow.
Model/native/play checks remain for conversion. Sources/gallery have `.gdignore`.

## Converted (Claude, 2026-12-03)

Converted from all four approved paintings (front, back, left side, bow) and live as the
Goblin Archer: `art/enemies/remake-v1/goblin-archer`, bound in `data/enemies/goblin_archer.tres`.
Measurements, bow fitting and checks: `docs/creatures-v2-pipeline.md`, "Goblin Archer: converted".
