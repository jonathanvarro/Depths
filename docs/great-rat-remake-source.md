# Great Rat source pair (#356)

[Review side and top](../art/concepts/great-rat-remake-v1/inspector.html).
Sources are `art/source/creature-remake-v1/great-rat/body-side.png` and
`body-top.png`, with exact built-in prompts, unchanged original hashes and
reference lineage in `generation.json`.

Both source paintings were owner-approved on 2026-12-03. Claude conversion
and subsequent model/play review remain. The side uses the approved original common-rat side as its family
reference; top uses the newly painted Great Rat side as its identity reference.
No third-party images or borrowed meshes were used.

Great Rat has a broader lower body, heavier forequarters/neck, strong haunches,
sturdy paws, visible incisors, coarse shoulder/rump fur and a thicker continuous
tail. Side faces left; top is directly overhead, head up/tail down. Four feet down,
no whiskers, no carried objects. Side/top are intended to show the same animal,
but exact foot, ear, tail-length and body registration must be reconciled in
Claude's projection/model checks; these paintings do not certify geometric
agreement. The brief's current 0.54 m target belongs to later model fitting.

After approval, use the existing creatures_v2 quadruped route. Rebuild the tail
from the side outline and paint it from these sources, retaining all originals.
No raw mesh/spec values, rig, clips or live bindings were generated here.
Common Rat paintings/hashes remain unchanged. Existing models remain fallbacks.

Checks: exact generator copies and SHA-256/reference hashes, RGBA, near-transparent
corners and complete core silhouettes verified. Low alpha quantisation may remain;
use an explicit reconstruction object mask. No bitmap editing, resizing, model or
native gameplay checks performed. Source/review are Godot-ignored and supplied
directly in the shared working copy, uncommitted for coordinated handoff.

**Converted by Claude on 2026-12-03** and live in the game: `art/enemies/remake-v1/<id>`
(see `docs/creatures-v2-pipeline.md`, "Rats: converted"). The painted PNGs were used unchanged;
TripoSG was given a copy padded with transparent margin (the side paintings touch their canvas).
