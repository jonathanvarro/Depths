# Goblin Brute source paintings (#356)

[Review four paintings](../art/concepts/goblin-brute-remake-v1/inspector.html).
Exact built-in image_gen prompts, original output/reference hashes and alpha
measurements: `art/source/creature-remake-v1/goblin-brute/generation.json`.

All four source paintings were owner-approved on 2026-12-03. No model, rig, live binding,
encounter, save or gameplay change is supplied.

- `body-front.png`: broader low-hunched goblin, thick working forearms and
  squat legs, nearly bare head, same olive-grey family skin and hooked nose.
  Worn sleeveless leather vest, oatmeal wrap, broad belt and coarse waist
  panels. One iron reinforcement cap on anatomical right shoulder only.
- `body-back.png`: actual rear body/clothing construction and right shoulder cap.
- `body-side.png`: left-facing profile; near left shoulder remains unarmoured.
- `weapon.png`: separate stone-headed maul with worn haft, grip and iron bands.
  Follows existing low square stone-maul direction in
  `tools/fortress_goblins/build_elites.py`.

Body sources hold nothing. Front references only our approved original common
goblin; rear and side reference the newly painted front. Weapon is from written
description only. No third-party input or signed/deleted lineup. All selected
PNG outputs are retained unchanged with original alpha; no bitmap edits.

## Claude conversion after source approval

Use creatures_v2 biped brute role. Brief height 1.41 m and new_spec's 4,300-tri
budget are later model targets, not measured from the paintings. Maintain family
anatomy while authoring the heavier shoulders, torso depth, forearms and legs;
do not rely on recolouring the thinner common body. Fit all three views for
shape and colours and compare actual side renders. These generated paintings
are not calibrated metric turnarounds.

Right shoulder plate must not switch sides: front image-left, rear image-right,
far side in left-facing profile. Resolve attachment thickness and strap routing
consistently. Fit rigid separate maul to actual hand centres and verify idle,
wind-up, heavy, attack, recover and transitions for body/floor clearance while
preserving existing rules/timing. Complete unseen prop surfaces in the painted
palette and keep runtime bodies opaque. Skarn remains a separate later source.

Use explicit reconstruction masks excluding low-alpha edge haze. Retain
uncropped extrema and unchanged source alpha. Copy/RGBA/corner/core-silhouette
checks are recorded in gallery validation.json; they do not certify models,
native animation or gameplay. Sources and gallery have `.gdignore`.

All 16 source checks pass. Front/back hands and maul ends have tighter margins
than requested but remain complete; do not trim them during reconstruction.
