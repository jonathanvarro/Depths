# Goblin trophies, litter and marked stone in 3D

Owner playtest of the Execution Halls (2026-12-02), note 1: "the ceiling dressings can be
converted to 3D". The goblin areas (Fortress, Jail, Execution Halls) had three flat pictures
left; they are now solid models in `art/dressing/goblin-camp-v1`:

| Piece | Replaces | Mount | Model |
|---|---|---|---|
| `hanging-trophies` | `cave-v1/hanging-trophies.png` | ceiling origin, hangs ~0.7 m | crooked stick on two cords, four drops holding KayKit bones and a skull (smoke-darkened `bone-smoked.tres`) |
| `goblin-litter` | `cave-v1/goblin-litter.png` (floor decal) | floor origin, ~0.7 m across | four pot shards, a filthy rag, grit, two KayKit bones |
| `goblin-mark` | `fortress-v1/goblin-mark.png` | floor origin, 0.63 m tall, front +Z | heaped stone; the red hand and claw marks (`cave-v1/goblin-daubs.png`) projected onto its face as an alpha-scissor layer |

- Authored in Blender from simple shapes by `tools/goblin_props_3d/build.py` (no painting or
  TripoSG: sticks and cords shatter in the image-to-3D tool). Editable masters:
  `build/local-goblin-props-v1/masters`. 244 / 364 / 662 triangles plus the bone instances.
- Shared `worked-props-v2` Wood/Stone/Cloth materials over vertex colour (`presentation.gd`);
  static, no lights or colliders, no shadows.
- Hookup: `Dressing.MODELS` (ceiling trophies get a per-cell angle so the seeded placement of
  everything else is unchanged; litter keeps its decal slot), `Landmarks.GOBLIN_MARK` (trophy
  crossing faces the crossing, cage drift faces the way in) and Main's Cavern outskirts list.
- The wall daubs (`cave-v1/goblin-daubs`) stay flat: they are paint on the rock. They now use
  smooth, mipmapped filtering instead of sharp pixels.
- Check: `tools/goblin_props_3d/check.gd` (40 checks: scenes, origins, materials, budget, no flat
  goblin sprite left in the three areas; native captures in `build/local-goblin-props-v1/captures`).
