# Gate Captain source paintings (#356)

[Review five paintings](../art/concepts/gate-captain-remake-v1/inspector.html).
Exact built-in image_gen prompts, unchanged output/reference hashes and alpha
measurements: `art/source/creature-remake-v1/gate-captain/generation.json`.

All five source paintings were owner-approved on 2026-12-03. No model, rig, live binding,
encounter, save or gameplay change supplied.

- `body-front.png`: lean strong goblin veteran, forked iron helm crest, modest
  torso reinforcement, layered anatomical LEFT shoulder plates, faded maroon
  waist tabard, worn leather and coarse wraps. Empty hands, no attached props.
- `body-back.png`: actual rear helmet/armour, seams, belt loops and heels.
- `body-side.png`: left-facing profile with near left layered shoulder plates.
- `horn.png`: separate curved dull-brass signal horn with plain close grip bands.
- `weapon.png`: separate stout short cleaver with plain wrapped grip.

Follows existing armour/horn/cleaver direction in
`tools/fortress_goblins/build_elites.py`. Front references only our approved
original Guard; back/side reference the newly painted front. Props use written
descriptions only. No third-party inputs or deleted lineup. Selected PNGs are
copied unchanged with original alpha, no bitmap edits.

## Claude conversion after owner approval

Use creatures_v2 biped captain role. Brief height 1.40 m and new_spec's 4,500-tri
budget are later model targets, not image measurements. Keep lean strong build
distinct from Brute. Left plates appear front image-right, rear image-left,
near side in left-facing profile; do not mirror them onto both shoulders.
Reconcile all three views for actual skull/helm/crest and torso depth, seams,
plate attachment and feet. Generated paintings are not calibrated turnarounds.

Rigid horn belongs in hand.L and cleaver in hand.R. Fit mouthpiece to mouth
through horn/rally animation and preserve horn bell opening as hollow geometry,
not a flat dark disc. Complete unseen prop surfaces using painted palette.
Check heavy/wind-up/horn/rally/recovery transitions, hand/arm/head clearance and
tile envelope while preserving existing rules/timing. Keep bodies opaque.
Model/native/play review is separate from source approval.

Explicit reconstruction masks must exclude low-alpha edge haze; retain source
alpha and complete extremities. Copy/RGBA/corner/core-silhouette checks recorded
in gallery validation.json do not certify models or animation. Sources/gallery
have `.gdignore`; existing assets remain intact.

20 source checks pass. Crest tips and feet have tight but complete margins;
do not trim them. The side source has some torso turn to reveal construction;
align that turn during fitting rather than projecting it as a calibrated 90° view.
