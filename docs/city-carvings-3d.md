# City wall carvings in 3D

Owner request (2026-12-02, "Yes, City carvings"). The Buried City, the Public Infirmary and the
past city lined their walls with three flat pictures (about 30 relief fragments, 12–19 lamp
niches and 12–18 inscription bands a floor). They are now shallow carved stone in
`art/dressing/city-carvings-v1`:

| Carving | Size (m) | Proud of the wall | Triangles | Made from |
|---|---|---|---|---|
| `relief-fragment` | 1.00 × 0.53 | 5.6 cm | 2,599 | `art/source/cave-dressing-v2/relief-fragment-master.png` |
| `empty-lamp-niche` | 0.40 × 0.62 | 9.8 cm (recess back to 1 cm) | 2,199 | `empty-lamp-niche-master.png` |
| `inscription-band` | 0.95 × 0.28 | 3 cm, marks cut in | 2,399 | `native/inscription-band.svg` strokes on plain dressed stone |

How they're made (no AI 3D tool; the paintings are flat-on, so a height field is exact):

1. `tools/city_carvings_3d/textures.py` crops each painting to its object and writes a 512 px
   texture (silhouette edge filled outward so mipmaps don't darken the rim) plus a height map:
   the relief's light stone proud and cut lines sunk with tapered broken edges; the niche's
   surround proud and its recess back; the band's SVG marks cut into grained stone.
2. `tools/city_carvings_3d/build.py` (Blender) builds the front from the height map over the
   painting's silhouette, drops the outline straight back to the wall, decimates to the phone
   budget and projects the painting straight on. Editable masters:
   `build/local-city-carvings-v1/masters`.

- Origin at the wall face, centred, +Z out of the wall (`carving.gd`, one opaque material each
  with the shared painted grain; static, no shadows).
- `scripts/city_dressing.gd` loads them from the new folder and sets them on the wall face
  (3 mm off instead of the flat pictures' 1 cm). Placement, odds and heights are unchanged.
- The flat originals stay in `art/dressing/cave-v2` (not used live any more).
- Check: `tools/city_carvings_3d/check.gd` (36 checks: scenes, budget, wall origin, mipmapped
  painting, none flat in City/Infirmary/past city, every back on its wall face; native captures
  in `build/local-city-carvings-v1/captures`). `city_check`, `city_temple_check`,
  `past_city_check` and `city_props_3d/check` pass.
