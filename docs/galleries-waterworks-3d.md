# Galleries waterworks in 3D: dripping channel and silted lamp

Owner request (2026-12-02, "Yes, Galleries pair"). The Galleries' last two flat pieces (#166,
`art/dressing/waterworks-v1`) are now 3D in `art/dressing/waterworks-3d-v1`:

| Piece | Mount | Model |
|---|---|---|
| `dripping-channel` | wall centre at 1.23 m, back on the wall face, +Z out | 1.6 m dark stone conduit: back plate, two ribs with an open wet groove between, capital, mid band, three iron straps, foot and a lipped spout. 324 triangles. The drip under the spout is the existing ambient drip effect, paused in still mode (`set_motion`, Settings `flashes`). |
| `silted-lamp` | floor, against a wall | a low silt mound (378 triangles) with the existing 3D mine lantern (`mine-refined-v2/lantern-standing`, unlit) tipped on its side and sunk into it |

- Authored in Blender by `tools/galleries_props_3d/build.py` (plain shapes after the paintings;
  masters in `build/local-galleries-props-v1/masters`); shared worked-props-v2 Stone/Iron
  materials over vertex colour (`waterworks.gd`). No shadows, lights or colliders.
- `scripts/galleries.gd` preloads the new scenes; placement and odds are unchanged.
- The flat originals stay in `art/dressing/waterworks-v1` (not used live any more).
- Check: `tools/galleries_props_3d/check.gd` (23 checks; native captures in
  `build/local-galleries-props-v1/captures`). symbols, descent_finish and area_network pass.
- Still flat in the waterworks: the Reservoir's painted water-edge insets (a view of the water
  beyond, not an object; left for the owner to decide).
