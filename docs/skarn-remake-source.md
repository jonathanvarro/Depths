# Skarn source paintings (#356)

[Review four paintings](../art/concepts/skarn-remake-v1/inspector.html).
Exact built-in image_gen prompts, original output/reference hashes and alpha
measurements: `art/source/creature-remake-v1/skarn/generation.json`.

All four source paintings were owner-approved on 2026-12-03. No model, rig, live binding,
encounter, save or gameplay changes supplied.

- `body-front.png`: named Brute-family leader with uneven anatomical right
  shoulder plates and three solid bone spikes, red front trophy cloth and
  three close-fastened teeth, small belt ring, worn vest/work panels and wraps.
- `body-back.png`: actual rear seams, belt loops, heels and right shoulder kit.
- `body-side.png`: left-facing profile, near left shoulder unarmoured.
- `weapon.png`: separate heavy short cleaver with plain wrapped grip.

Direction comes from `docs/puzzle-props-and-elite-leaders.md` and the written
construction in `tools/elite_art/build_models.py` (Skarn's plates/spikes/cloth/
teeth; cleaver-arm comment). Front references only our approved original Brute;
rear/side reference new front, weapon uses written description only. No third-
party picture inputs. Original PNGs are copied unchanged with source alpha;
no bitmap edits, old approved art retained.

## Claude conversion after owner approval

Use creatures_v2 biped brute role for Skarn, retaining existing named-leader
rules and clip timing. Brief height about 1.45 m and new_spec's 5,000-tri budget
are later model targets, not inferred from pixels. Keep Brute-family build
while authoring distinct shoulder silhouette. Right plate/spikes appear front
image-left, rear image-right, far side in the left-facing profile; do not mirror
onto near left shoulder. Front cloth/teeth/ring are not rear decorations.

Fit rigid separate weapon to hand.R. Check heavy/wind-up/recover/attack and
transitions for shoulder/arm/floor clearance. Rebuild short spikes/teeth as
solid clear forms from their painted proportions rather than fragile fibres.
Complete unseen surfaces using the painted palette; keep runtime bodies opaque.
Compare actual shape and colours from all three source directions. Generated
views need alignment and are not calibrated orthographic measurements.

Use explicit reconstruction masks excluding low-alpha edge haze; preserve
unchanged alpha and complete extremities. Copy/RGBA/corner/core checks are in
gallery validation.json; model/native/play tests remain later. Sources and
gallery have `.gdignore`.

16 source checks pass. Hands, feet and cleaver ends have close but complete
framing margins; retain them. Side has a slight torso turn to show clothing;
reconcile that during multiview fitting rather than assuming calibrated 90°.
