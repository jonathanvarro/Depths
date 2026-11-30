# Fungal Hollows and Grove — #320

Six original rigged exports from #306's approved paintings and the six
turnarounds. Owner approved the turnaround proportions in chat, 2026-11-29:
"Yes, these proportions are great." Final model appearance is a separate
review. No private body, downloaded anatomy, external motion or third-party
mesh was used. Project Mesh/armature and export helpers are reused.

| Wrapper | Triangles | Bones | Skin draws | Additional clips |
| --- | ---: | ---: | ---: | --- |
| shelfbound.tscn | 2780 | 17 | 4 | rise |
| fallen-explorer.tscn | 2678 | 17 | 4 | spore_puff |
| root-brute.tscn | 2668 | 16 | 3 | wind_up, slam, recover |
| hollow-sentinel.tscn | 2600 | 17 | 4 | brace, sweep |
| flower-knight.tscn | 4136 | 23 | 4 | guard, thrust, bloom, stagger |
| fairy-light.tscn | 1364 | 5 | 2 | idle, drift, flee, vanish only |

Use wrappers, not naked GLBs. +Z front, metric floor, fixed outer scene origin.
Per-key internal presentation registration keeps ordinary creatures and
equipment inside their declared 2 m tile. The Knight declares a **3.2 m**
square lair animation envelope; it is not a normal corridor creature.
`approved_body_height_m` excludes held weapons; `height` includes them and
the idle motion envelope. The Fairy's 0.5 m husk/threads start near its local
floor; an ambient caller supplies hover/travel height and position.

## API and behaviour

- `play(clip)`, `sample(clip, seconds)`, `set_motion(false)`,
  `set_opacity(alpha)`, `framing_bounds()`, `tag_clearance()`.
- Requests for motion, opacity, a pose and exact sample can precede ready.
  Framing is available before ready and unions every clip, with a small
  numerical/interpolation margin. It stays stable across cross-fades.
- Common combat clips: idle 48 frames, attack 18, hurt 12, fall 24, walk 24,
  run 16, all **24 fps**. Additional clips are 24 frames, except held brace,
  guard and wind_up (36). Idle/walk/run and held poses loop. Fairy idle/drift
  are 48-frame loops, flee/vanish 24 frames. Explicit sampling is in seconds.
- Fall holds its terminal pose. Rise and normal reactions return to idle;
  slam completes into recover, then idle. The caller decides when to request
  them. No revive, damage, guard bonus, spore damage or targeting is implied.
- Fairy vanish curls its husk and hides the Model at its terminal frame;
  another pose restores it. Explicit opacity is available for ambient fades.
- `set_equipment(piece, enabled)` supports separate bone-bound Staff, Sword,
  Poleaxe, Spear and LeafShield. No weapon-changing gameplay is added.
- Normal shaders **never write ALPHA**. Only explicit `set_opacity` below 1
  selects the preloaded fade sibling; full opacity restores the exact solid
  shader. A separate optional two-triangle contact shade is unskinned, as in
  the earlier creatures, and disappears during a fade.
- `set_glow(bool)` is optional mood only, default off. Still mode freezes
  geometry and pulse phase exactly. No Light3D, collision or useful lighting.

Surfaces use vertex pigment, metre-based UVs and procedural age, fibres and
corrosion; there is no palette-point atlas or alpha membrane. Per-instance
material copies keep fade/glow independent between actors. Weapon/shield
meshes share the hand bind but can be independently hidden or replaced.

## Rebuild and review

Run Blender 5.2 in background with `--python tools/hollows_grove/build.py --
--workspace E:/GitHub/Depths`, then `python tools/hollows_grove/prepare.py`
and `python tools/hollows_grove/audio.py`. The game remains Godot 4.7.2.
Separate editable masters: `build/local-hollows-grove-v1/masters`.

Import headlessly, then use `tools/testing/background_godot.py` with
`--script res://tools/hollows_grove/check.gd -- <capture-folder>` on a private
desktop/profile. The check reads actual imported skin/meshes, samples all
clips, verifies joint connections, floor/envelopes/tile, loops and budgets,
material/fade/still state, equipment and phone silhouettes, and renders the
map/bestiary contours and remains. `tools/hollows_grove/package.py
--workspace E:/GitHub/Depths` verifies/collates the resulting local inspector.

The catalogue records actual GLB hashes, clips, bounds, equipment and icon/
candidate audio paths. `pose_bounds` are Godot coordinates; `clips.low/high`
retain Blender build coordinates as provenance. Live callers should use the
wrapper's `framing_bounds()` rather than interpreting build samples.

Physical iPhone performance and owner model/listening review remain.
No EnemyType, encounter, ambient, event, loot or save binding changes here.
Claude's later integration contract is in `docs/hollows-grove-models.md`.
