# Goblin Fortress production pass (#315)

The next main-path stretch now has solid doors/gates, distinct Jail and Drowned
Galleries routes, occupied room dressing and a persistent King's hall aftermath.
It builds on merged Cavern/Rest integration #314. Existing seeded floor layouts,
encounters, costs, quests, optional King victory and the area graph retain their
authority. The Throne Room remains the existing gated hall within the Fortress;
there is no new separate boss floor or mandatory King victory on the way deeper.

## Art and placement

`art/props/fortress-production-v1` contains fifteen original GLBs and fifteen
registered scenes. Worn split doors, iron barred/broken gates and the crown
threshold replace the four painted features in `themes/fortress.tres`. The
Jail uses a raised iron grate and shackles; the Galleries use a water-worn radial
culvert, side tide marks and recessed stone descent. Both have matching returns.
Existing CC0-derived stone stair flights supply the floor aperture/apron, leaving
the old sources unchanged. All new meshes use physical grain UVs, vertex colours
and opaque shared materials. Separate editable masters remain local.

New room pieces: two-tier straw bunk, spear rack, hide drum/stand, rough mess
table with empty bowls, low screened latrine, ragged crown banners and lit/cold
iron braziers. All are static; emissive flame geometry adds no gameplay lights.
State restoration is immediate. The generic `set_motion` API is an exact still
operation. Actual imported bounds/triangles/surfaces are in the asset catalogue.

`scripts/fortress_occupation.gd` replaces the generic mine dresser only in the
Fortress. Rooms receive sparse wall groups where they fit; fight rooms get shallow
banners rather than floor furniture. Furniture avoids quest sites, existing
landmarks, solid/event/door/exit cells and wall lamps, leaving the cell-centre
walking cylinder clear. Its deterministic ordering consumes no gameplay RNG.
Furnished room names use the existing discovery/map system and retain seen state.

The older solid throne/platform, palisades, watch post, overhead walkway, brackets
and cages remain in `FortressDressing`. New hall banners and braziers respect
those placements and use `queen_defeated` for torn/cold appearances on victory
and reload. The King encounter retains its existing isolated battle stage and
guard rules. The existing victory handler still awards the real golden hoard;
there is no decorative duplicate chest or new reward.

## Return travel and saves

Opening the lower water gate now records `gate_stair` as the same site's completed
replacement, retaining the original protected footprint. Previously the next
visit could interpret the replacement as missing and regenerate the Fortress.
The repair also recognizes a saved converted stair with its `lower_gate` record,
without replacing the map or erasing progress. Other quest-site repairs remain
intact. The Galleries route is checked with all King's gates still barred.

Art is selected on build, so cached Fortress maps gain the new appearance without
being regenerated. Gate/King campaign flags remain the save authority. The
serializer needs no version change. The optional read-only `--verify-fortress`
argument reports live area, gate/hall states and route asset bindings for exported
build checks; it does not select an area or alter progress.

## Review and verification

Delivery evidence: 323 native checks / 29 captures, 2,521 placement checks across
20 generated maps, all 220 quest-site floors and area-network checks pass. The
actual Windows release restores both barred and victory saves with asserted
gate/hall/route bindings and clean logs. These are desktop/phone-shaped captures,
not a claim of physical iPhone performance.

- `tools/fortress_production/check.gd`: imported file hashes, physical UV/colour
  presence and triangle budgets; opaque materials; states before ready, invalid
  requests, exclusive visibility and exact still mode; real ray clearance through
  open/broken gates in four orientations. Actual Main binds the distinct routes,
  opens the Galleries independently, makes paired return trips, repairs a legacy
  stair record in place, reloads broken gates, invokes the existing King's victory
  and golden hoard, reloads the hall aftermath, and captures landscape phones.
- `layout_check.gd`: twenty actual generated Fortress maps, both optional branches
  outside the King's gates, true rendered furniture bounds/roof/floor/travel
  clearance, interaction/quest/fight exclusions, stable placements, all seven
  occupied prop types represented and discovered room names retained on rebuild.
- Existing area-network and quest-site checks cover the surrounding campaign.
- A self-contained Windows release continues separate private barred/victory saves
  and asserts actual runtime asset/state bindings. GPU checks use the isolated
  desktop launcher and a private profile; owner saves/settings remain untouched.

Reports, original native captures, editable masters and private-save play launchers
are in `build/local-fortress-production-v1/inspector.html`. Physical iPhone
performance and owner visual/playtest acceptance remain. No source raster, old
GLB, audio file, engine version or original animation library was changed.
