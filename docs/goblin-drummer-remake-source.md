# Goblin Drummer source paintings (#356)

[Review five paintings](../art/concepts/goblin-drummer-remake-v1/inspector.html).
Exact built-in image_gen prompts, unchanged PNG hashes and reference lineage:
`art/source/creature-remake-v1/goblin-drummer/generation.json`.

All five selected source paintings were owner-approved on 2026-12-03. No model, rig, live binding,
encounter, save or gameplay change is supplied.

- `body-front.png`: wiry olive-grey goblin, ochre close headband, sleeveless
  leather vest and coarse wraps. Broad drum baldric over anatomical right
  shoulder to left hip. Empty hands and no attached drum.
- `body-back.png`: actual rear seams, belt loops, heels and baldric routing.
- `body-side.png`: left-facing profile for muzzle, skull and body depth;
  strap routing corrected to agree with right-shoulder/left-hip construction.
- `drum.png`: separate squat staved wooden drum, hide head, close leather
  tension bands, mounting loops; whole three-quarter view.
- `beater.png`: separate wood beater with compact leather-covered head.

Front references only the approved original base goblin. Rear/initial side
reference the newly painted original front; corrected side references the
initial side. Props use written descriptions only. No third-party inputs.
The initial side, retained under `iterations/`, is not selected: it crossed
the broad strap over the near left shoulder. Prompts/references document the
targeted correction. Selected outputs remain byte-identical to generator PNGs.

## Claude conversion after source approval

Use creatures_v2 biped drummer role, preserving existing rules and clip timing.
Brief height 1.26 m and spec target 4,300 triangles are later model targets,
not inferred measurements. Two rigid beater instances may reuse the one
painting/model: new_spec's beater/beater-2 represent right/left hands, not a
request to generate a second object painting.

Fit the drum and support strap to the actual torso/hip. Mounting-loop geometry
and unseen drum surfaces require authored completion. Check both beaters
against the skin, rim and legs throughout `drum`, attack and transition clips.
Keep body opaque and rigid props separately attached. Compare front/back/side
model renders with the approved paintings for actual shape as well as colours.
Generated drawings need alignment; they are not calibrated metric turnarounds.
Check left hip/right shoulder strap continuity and keep cloth/arms separable.

Use explicit reconstruction masks to exclude low-alpha edge haze. Keep all
original alpha unchanged and retain unselected iterations. Source copy, RGBA,
corner-alpha and complete-core-silhouette results are in the gallery's
validation.json; they do not certify models, native animation or gameplay.
Sources and review gallery have `.gdignore`; existing assets remain intact.

## Converted (Claude, 2026-12-03)

Converted from all approved paintings and live as the Goblin Drummer: `art/enemies/remake-v1/goblin-drummer`,
bound in `data/enemies/goblin_drummer.tres`. Seeds, prop sizes and checks: `docs/creatures-v2-pipeline.md`,
"Goblin Guard and Goblin Drummer: converted".
