# Starved Rat and Old Whisker source pairs (#356)

[Review all four paintings](../art/concepts/rat-remake-final-pairs-v1/inspector.html).

- `art/source/creature-remake-v1/starved-rat/body-side.png` and `body-top.png`:
  wasted narrow brown rat, pronounced ribs/hip contours and pinched flanks.
- `art/source/creature-remake-v1/old-whisker/body-side.png` and `body-top.png`:
  aged broad ash-grey female leader, pale worn muzzle, strong incisors/tail.

Each folder retains original unmodified generator PNGs, exact built-in prompts,
output hashes and reference lineage in generation.json. Side paintings use
approved original project Common/Great Rat art as family references; top
paintings use their own newly painted sides. No third-party pictures or meshes.
Whiskers omitted even for Old Whisker, per reconstruction brief. Her existing
green leader light is separate, not baked into the paintings.

**Owner approved all four source paintings on 2026-12-03.** Claude conversion
and model/native/play review remain. All four rat source pairs are now approved;
per the wave brief, goblin production follows a successful playable rat wave.
Same neutral four-feet-down pose is intended, side facing left and top head-up.
Exact matching of foot placement, tail length, head/ear geometry and projection
needs Claude's side/top model comparison; source paintings alone don't certify
registration. Common/Great Rat source approvals/hashes remain unchanged.

The current brief targets (~0.35 m Starved Rat, ~0.6 m Old Whisker) belong to later
model fitting, not image-derived measurements. No new stats, combat rules, raw
mesh/spec values, rig, live bindings or fallback removals supplied. Claude owns
approved paintings -> TripoSG shape -> painted atlas -> quadruped rig/clips ->
model/native/play checks through creatures_v2. Retain the side tail contour for
the explicit rebuild route; inspect masks around paws/ears/tail before sampling.

Delivery verification: 20 source checks cover four existing approved-source hashes
and four new exact PNG copies, RGBA, near-transparent corners and full core
silhouettes. Low nonzero alpha quantisation and tight margins may remain; use an
explicit object mask, not every nonzero-alpha pixel. No bitmap editing/resizing,
model or native gameplay checks performed. Source/review folders Godot-ignored.
Files are directly in the shared working copy, uncommitted for coordinated handoff.

**Converted by Claude on 2026-12-03** and live in the game: `art/enemies/remake-v1/<id>`
(see `docs/creatures-v2-pipeline.md`, "Rats: converted"). The painted PNGs were used unchanged;
TripoSG was given a copy padded with transparent margin (the side paintings touch their canvas).
