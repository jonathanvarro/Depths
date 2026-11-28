# Jail production kit (#317)

Eleven original static physical-UV/vertex-colour GLBs and ten registered scenes.
The original mine/worked-prop helpers and existing opaque materials are reused;
no new downloaded geometry, bitmap, character or animation input. Editable
named-piece Blender masters remain in `build/local-jail-production-v1/masters`.
The catalogue records hashes, triangles, surface groups and exported bounds.

- Iron cell grille: closed, open, broken; recessed lock, latch and jamb rivets.
  The open leaf folds along the passage side. It clears the travel cylinder
  while extending into the adjacent clear corridor; do not treat the open
  leaf's full depth as a single-cell decoration footprint.
- Wall shackles: closed/open cuff appearances, real interlocked chain geometry.
- Jailer desk: keys/empty, with ledger, ink pot and worn metal key ring.
- Dirty straw pallet, abandoned bundle/boots, confiscated storage shelf.
- Jammed cell: fallen masonry and bent bars, for the existing clearable blockage.
- Anonymous remains reference the unchanged verified CC0 small bones under
  `art/dressing/bone-decor-v1`, at reduced scale. No invented prisoner identity.

Roots mount at floor y=0; wall front is +Z. Keep the 2m cell/2.4m roof contract.
The script extends the Fortress's immediate opaque/static state presentation.
`set_state` rejects invalid requests; before-ready restore is immediate.
`set_open` adapts only the existing cell/key puzzle API. `set_motion` is exact
still. Geometry adds no collision, lights, loot, damage or quest authority.

The Jail theme references the retained stone paintings with cold/dirty tints;
original PNGs/imports remain unchanged. Straw is solid floor dressing. The
Jail-only dresser places props at actual walls and leaves .32m travel clearance.
Floor furniture avoids encounter rooms, quest sites, interaction cells, wall
lights, solid cells and door/exit neighbours. Fight rooms get wall shackles.

The existing key puzzle selects a real desk and cell grille. Pickup removes only
the key appearance; the desk remains. Saved `held`/`open` flags select the correct
appearances before ready. Other areas and other puzzle kinds retain their props.
The action text now describes the visible desk/ledger. Existing generator rules
can fail to fit a key puzzle; this is tracked separately in #318.

Rebuild: Blender background `tools/jail_production/build_models.py -- --workspace
E:/GitHub/Depths`, then Python `prepare_assets.py`. Existing sources include
the worked-prop helpers/materials, stone texture family, Fortress presentation
API and retained CC0 bones. Their originals and licences stay in their libraries.
No new character animation clip was added. Execution Halls direction and review:
`docs/jail-and-execution-direction.md`.
