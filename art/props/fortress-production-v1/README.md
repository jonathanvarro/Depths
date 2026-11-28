# Fortress production fittings (#315)

Fifteen original solid GLBs, physical grain UVs and vertex colours, built with
the retained mine/worked-prop helpers. The catalogue records exact exported
bounds, hashes, triangle counts and surface groups. New models use the existing
opaque `art/materials/worked-props-v2` library. No new downloaded model, raster,
private character data or animation clip. Separate named-piece Blender masters:
`build/local-fortress-production-v1/masters`.

The paired route scenes reuse the unchanged stone stairs from
`art/features/transitions-3d-v1`. Their retained CC0 KayKit source and licence
are in `art/third-party/kaykit-transitions-v1`; this set adds its own raised
grate/shackle frame and water-worn radial culvert. The older throne, platform,
watch post, palisades, brackets, cages and walkway remain the verified #246
library, including its CC0 chair source in `kaykit-fortress-v1`.

## Mounts and states

- All roots are floor-registered at y=0. Wall-facing props use local +Z into
  the room; passages use -Z onward. Fit to a 2m cell and 2.4m roof.
- Hall doors: `closed` / `open`. Gate: `closed` / `broken`. Matching named
  scene defaults serve LevelBuilder's existing door-state replacement.
- Banner: `fresh` / `torn`. Brazier: `lit` / `cold`. `empty`, `used`, `open`
  and `broken` alias the second appearance; `closed`, `fresh`, `ready` alias
  the first. Invalid states are rejected. Restoring before ready is immediate.
- `set_state`, `set_searched`, `set_motion` are presentation only. All geometry
  is static, including the lit brazier's opaque emissive flame. No new light,
  animation loop, physics blocker, fuel rule or search/reward authority.
- Onward stairs include a recessed floor apron: caller omits its floor tile.
  Return stairs retain the caller floor. Frame roots add no central floor or
  backdrop that could cover the aperture. Water colour is an opaque side inset,
  not flooding, wading or a new water hazard.
- Wall furniture sits .74m from its cell centre; thin banners sit .96m toward
  an actual wall. The rendered furniture clears a .32m travel cylinder. Ordinary
  fight rooms receive only shallow banners; furniture avoids quest sites,
  landmarks, interactions, wall lights, solid cells and nearby exits/doors.

## Live use

Fortress theme replaces four painted hall/gate features. `Areas` binds paired
Jail/Galleries passages. `fortress_occupation.gd` creates sparse drum hall,
bunks, mess, armoury/gate-yard groups where the generated floor permits, using
its own stable ordering. Real furnished rooms use existing landmark discovery
and map markers; seen names survive rebuilding and saves. The existing King's
hall gets banners and braziers; the campaign victory flag selects torn/cold
appearances immediately and on reload. Existing gate fight, King fight stage,
guards, threshold warning, golden hoard and progression rules remain authoritative.

Rebuild with Blender 5.2 background `tools/fortress_production/build_models.py
-- --workspace E:/GitHub/Depths`, then Python `prepare_assets.py`. See
`docs/fortress-production-pass.md` for live/save validation and private play.
