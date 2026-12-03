# Common rat source paintings (#356)

[Primary review](../art/concepts/rat-remake-v1/inspector.html).
Source: `art/source/creature-remake-v1/rat/body-side.png`.
Exact built-in imagegen prompt, unmodified output path/hash, dimensions and alpha
measurements are in its `generation.json`.

New original painting from written descriptions only; no third-party image input.
Left-facing clean profile, calm standing stance, four feet down, tapered muzzle,
small rear-set ears, coarse brown fur, red-brown non-glowing eye, fleshy continuous
tail. Whiskers omitted for reconstruction. This is the common rat, not the Great,
Starved or named leader variant. See `docs/creature-remake-brief.md`.

**Owner approved both primary side and matching top paintings on 2026-12-03.**
The source pair is ready for Claude conversion and subsequent model/play review. Top is directly
overhead, head up/tail down, based on the approved side with its exact reference
hash retained. Both source PNGs remain unchanged from generator output.
The new top painting shows inferred dorsal width/colour and a neutral four-paw
stance; it does not certify exact cross-view geometric registration. Claude
should reconcile projection and foot/ear/tail alignment in the model review.
The brief's current 0.41 m target remains a model fit, not an image measurement.

Claude owns shape/colours/rig/clips/hookup after approval, through the existing
`tools/creatures_v2` route. Rebuild the tail from the painted contour per brief.
Do not run TripoSG or invent raw/spec values yet. Current models remain fallbacks;
no borrowed mesh, model/runtime/rule/save changes supplied.

Delivery checks: original output copied unchanged, SHA-256 retained; RGBA,
near-transparent corners and complete core silhouette verified. Generated alpha
contains low nonzero quantisation (one corner is 1/255); inspect the explicit
object mask before reconstruction rather than treating every nonzero pixel as
part of the rat. No bitmap edits,
resizing, reconstruction or native model checks performed. Source and review
folders are Godot-ignored. Files are directly in the shared working copy for
owner review and Claude handoff; not committed by this source delivery.

**Converted by Claude on 2026-12-03** and live in the game: `art/enemies/remake-v1/<id>`
(see `docs/creatures-v2-pipeline.md`, "Rats: converted"). The painted PNGs were used unchanged;
TripoSG was given a copy padded with transparent margin (the side paintings touch their canvas).
