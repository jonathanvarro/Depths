# Buried City ruins and waterworks pieces in 3D (#343, #345)

Nine props made from ChatGPT's ruined City paintings (`art/source/city-ruined-v2`, #343) and the
approved architecture batch (`art/source/regional-architecture-v1`, #345), converted and placed
in the game (Claude, 2026-12-02). Files are in `art/props/buried-city-v1`.

| Scene | Where it appears | Size (W × H × D m) | Triangles |
| --- | --- | --- | --- |
| `city-doorway.tscn` (frame + leaf, `state` closed/open) | Buried City shut doors (`themes/buried-city.tres` `closed_scene`) | frame 2.00 × 2.39 × 0.60, leaf 1.18 × 1.94 × 0.09 | 3,600 + 2,400 |
| `city-doorway-open.tscn` | the same doors once opened (`opened_scene`) | as above, leaf swung back | — |
| `city-fallen-masonry.tscn` | "Fallen stone" street blockages (`blocked_scene`) | 2.01 × 1.14 × 1.75 | 3,600 |
| `city-dry-fountain.tscn` | at most one per City floor, in an open plaza | 1.76 × 0.82 × 1.80 | 3,600 |
| `city-boundary-stone.tscn` | City street edges | 0.59 × 0.86 × 0.50 | 1,799 |
| `city-doorstep.tscn` | against City house walls | 0.77 × 0.32 × 0.80 | 2,000 |
| `city-collapsed-roof.tscn` | against City house walls | 1.51 × 0.89 × 0.75 | 3,000 |
| `waterworks-valve.tscn` | Drowned Galleries rooms, against a wall | 0.71 × 0.71 × 0.50 | 2,400 |
| `waterworks-silt-culvert.tscn` | Drowned Galleries rooms, against a wall | 1.60 × 1.17 × 0.93 | 3,000 |

`catalog.json` has exact bounds, hashes, the fitted painting view, the doorway's measured aperture
and the cleanup record. Each model is one opaque draw (shared Stone, Wood or Iron micro-texture over
painting-sampled vertex colour), no shadows, lights or collision, always still.

## How they were made

Same route as the story props (`docs/story-props-3d.md`): local TripoSG (shape only, the paintings'
own alpha), then

    blender -b --factory-startup -P tools/city_props_3d/finish_meshes.py -- RAW_DIR MASTER_DIR
    python tools/city_props_3d/write_scenes.py

What's new in this finisher:

- **Squaring up.** The paintings are three-quarter views. Each shape is turned about the vertical
  until its footprint box is smallest, which puts its faces on the axes. Of those turns, the
  nearest one keeps the painted front toward the viewer (+Z in Godot). The doorstep's footprint is
  nearly square, so its turn is fixed by hand (`turn_extra`) to keep the treads facing out.
- **One measured doorway.** The frame is scaled exactly to a passage cell: 2.0 m wide (wall to wall)
  and 2.4 m (the wall height). Then rays are cast front to back through it to measure the open
  aperture: x −0.59 to 0.51 m, top 1.91 m. The door leaf is fitted to that aperture, 4 cm into
  each jamb and the lintel so no light shows round it. It hangs on a `Hinge` node at the left jamb,
  at the frame's depth centre. `doorway.gd` swings it 92° back into the passage for `open`. The
  painted silt at the doorway's foot is only the model's look: travel and collision are unchanged.
- **Wall-foot origin.** Doorstep, roof, valve and culvert scenes have their back face at z = 0, so
  placing the scene on the wall line stands them flush against it.
- The fallen masonry is stretched upward ×1.2 before fitting, so the heap reads as a blockage
  rather than scattered stones.

TripoSG held every shape this time, including the roof's slabs and beams and the valve's wheel and
flanges, so nothing had to be authored by hand.

## Placement (looks only)

- `themes/buried-city.tres`: shut doors use the doorway, opened doors the open doorway, and blocked
  streets the masonry. Doors still open, and blockages still block and clear, exactly as before.
  Cleared blockages show nothing, as in other themes.
- `scripts/city_dressing.gd`: boundary stones on street cells (1 in 14), doorsteps and fallen roof
  sections on house cells against a wall (1 in 11), and one fountain per floor on a plaza cell whose
  eight neighbours are clear floor. All of these use the dresser's existing clear-cell, fight and
  avoid rules.
- `scripts/galleries.gd` `ROOM_WALL_PIECES`: valve or culvert on room cells against a wall (1 in
  16). Corridors are excluded because the culvert is nearly a metre deep. The sluice and flow gate
  remain the working machinery.

The older cleaner City paintings in `art/source/stash-city-v1` are kept unconverted for possible later
story use. Raw meshes, Blender masters, review renders and captures are local in `build/local-city-v1`.

## Checks

`tools/city_props_3d/check.gd` covers:
- unmodified sources and models (hashes), budgets, one opaque draw, vertex paint, UV and UV2;
- envelope, floor contact, wall-foot backs at z = 0, the 2 m doorway span;
- the shut leaf covering the measured aperture, and the open leaf swinging back inside the walls;
- the theme and Galleries bindings;
- seeded placement over 12 City floors and 8 Galleries floors.

Results: 703 headless checks pass. On the native Mobile renderer (hidden desktop), 731 checks pass
with 29 captures.

The existing `city_check`, `city_creatures_check` and `descent_finish_check` also pass. Their
"resources still in use at exit" message comes from music still playing when the test quits.

## Walking it

`tools/city_props_3d/make_city_save.gd` writes a private review save that starts at the City's stair
up with a level-4 party (run with APPDATA pointed at a private folder; it never touches the real
save). The local launcher `build/local-city-v1/START_CITY.cmd` starts the game from a fresh copy of
that save each time.

## Still to do

- Owner review of the nine models and their placement.
- No physical iPhone check yet.
- City equipment icons still wait for the owner's item list (#343).
