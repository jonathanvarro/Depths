# City and waterworks architectural source batch

[Offline review gallery](../art/concepts/regional-architecture-v1/inspector.html)

The owner selected another 2D art batch after the ruined City structures.
This source-only batch follows the outstanding roof, valve and blocked-culvert
directions in `area-production-briefs.md`. It adds three original paintings,
not replacement models, new interaction rules or a new story commission.
City equipment icons still wait for the owner's specific item list (#343).

| Source | Appearance and intended handoff |
| --- | --- |
| City collapsed roof | Thick broken limestone slabs, exposed timber support, buff plaster and stepped motifs. Nonwalkable house roof/wall-edge module; fit to actual roof height and enclosing cave rock during production. |
| Waterworks valve | Compact opaque iron shutoff assembly, hollow flanges and robust wheel spokes. Pipe-axis mount. Appearance candidate only: existing sluice/flow-gate machinery and rules stay authoritative. |
| Silt-choked culvert | Shallow collapsed arch with a connected silt wedge. Blocked passage appearance candidate, not a dig/clear mechanic. Caller must select the actual passage state and collision. |

These fill different silhouettes from the existing drain elbow, fish trap,
mooring post, gate and gutter. Existing paintings, converted props and cleaner
City sources remain untouched. The roof is a structural fragment, not a whole
building or scene. Silt is attached to the culvert footprint, not a terrain disk.

Each selected painting is one whole object in one three-quarter view with
genuine alpha, no scenery, figures, scale markers, flames, glow or water.
Built-in image_gen made the paintings. `art/source/regional-architecture-v1/generation.json`
retains exact prompts, generated paths, selected-file SHA-256s, alpha bounds
and the valve's framing edit lineage. The original valve trial is retained
as an explicitly unselected source; the selected sibling gives it more margin.
Generated PNG bytes and alpha are copied unchanged, never cropped or repainted.
Very low alpha edge noise is retained; recorded silhouette bounds use alpha > 8.

Owner approved all three selected 2D paintings on 2026-12-01 ("Approved").
The unselected valve framing trial remains unapproved. Coordinated Claude
conversion is next; this records source-art approval, not approval of future
models, placements or gameplay.
Do not launch duplicate model production. Follow `local-3d-generation.md`:
explicit object-mask polarity, measured mounts/floor origins, opaque materials,
physical UVs and mobile budgets. Major breaks need deliberate geometry;
pitting, grain and crust belong in materials. Source perspective gives no
certified dimensions, fit, watertightness, collision or animation registration.
The valve trial and selected image are not registered animation states.

No live assets, equipment, game bindings, placements, routes, saves or Godot
settings were changed. No Godot runtime checks are needed for ignored source art.

Rebuild/validate: `python tools/regional_architecture/package.py`.
First intake only: add `--ingest` to copy original built-in PNGs without editing.
Browser review: `node tools/regional_architecture/check_gallery.cjs` (isolated
headless Edge; no owner profile or visible window). Source validation checks
RGBA, retained hashes, resolution, transparency, margins and exact metadata.

Delivery validation: 27 source/hash/alpha checks, 9 isolated headless gallery
checks and 10 catalogue regressions pass. All three paintings were inspected
on light and dark previews. Gallery captures: `build/local-regional-architecture-v1`.
Rebuild catalogue metadata with `python tools/regional_architecture/register.py`,
then stage the new files and run `python tools/art_library/build_catalogue.py`.
