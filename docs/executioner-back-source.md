# Executioner: painted back source for Claude

**Owner approved this painting on 2026-12-03; Claude fitted it into the live model the same day**
(see `docs/executioner-3d.md`, "Painted back").

Ready to fit: `art/source/executioner-back-v1/executioner-back.png`.
[Compare front/back](../art/concepts/executioner-back-v1/inspector.html).
Exact built-in imagegen prompt, immutable output hash and both input hashes are
in [generation.json](../art/source/executioner-back-v1/generation.json).

The owner requested this painting specifically to replace the blurred darker
front copy on the existing model. It matches the approved tall-hooded undead
source, not the separately retained swept-horn styling reference. Straight rear
view is intentional for camera projection, an exception to the usual three-quarter
reconstruction-source format. Closed riveted helmet back, short rough mantle,
rear apron harness, cadaverous skin, simple rear belt and boot heels are painted.
Rear construction is necessarily inferred. Axe omitted because it is a separate
prop; do not project a new weapon onto his body or regenerate the mesh.

Existing work checked read-only:
`tools/creatures_v2/specs/executioner.json` currently derives back from front with
`project: front`, `blur: 7`, `dark: 0.72`. The route supports a painted back.

Suggested back-region replacement (Claude owns the actual edit):
```json
{
  "name": "back",
  "painting": "art/source/executioner-back-v1/executioner-back.png",
  "camera": "back",
  "rect": [732, 0, 732, 1024]
}
```
Remove the old `from`, `project`, `blur` and `dark` fields for that region.
Measure/inspect its fit against the current back-camera views; do not reuse the
front fit or mirror the painting. Auto-fit uses raw silhouette, which may include
removed prop mass; inspect helmet/spikes, shoulder line, waist, elbows/hands,
apron edges and feet, then set a measured fit if needed. This source is not
certified registered to the model; no overlap score or texture-seam proof is
claimed. In particular, hands/pose and unseen garment boundaries need checking.

Preserve the current front, axe, material opacity, topology, rig, fixed fall
and all clips. Use the current creatures_v2 route rather than the superseded
executioner_3d rebuild, which would restore old fall defects. Check front/back
transition seams, colour under neutral/torch light, movement and rear combat
views after binding. All existing numeric rules remain unchanged.

Delivery is source-only. Original PNG copied unchanged; reference hashes, RGBA,
transparent corner and complete core silhouette verified. No bitmap edits, atlas
rebuild, model changes or native model tests were performed. Original front hash
is retained; current Claude pipeline edits were not touched. These new source,
review and handoff files are present directly in the shared main working copy
for Claude to include with the coordinated model change; they are not committed
by this delivery. The artisan remains tabled.
