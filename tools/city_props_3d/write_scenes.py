"""Writes the Godot scenes for art/props/buried-city-v1 from its catalog.json (after finish_meshes.py).
    python tools/city_props_3d/write_scenes.py
Floor props keep their centre origin; wall-foot props move so their back face is at z=0 (the wall),
front toward +Z. The doorway puts the leaf on the frame's measured hinge line."""
import json
from pathlib import Path
LIB = 'art/props/buried-city-v1'
root = Path(__file__).resolve().parents[2] / LIB
cat = {a['id']: a for a in json.loads((root / 'catalog.json').read_text(encoding='utf-8'))['assets']}
HEAD = '[gd_scene load_steps={n} format=3]\n[ext_resource type="Script" path="res://{lib}/{script}" id="script"]\n'

def prop(ident, name):
    a = cat[ident]; back = a['mount'] == 'wall foot'
    z = -a['min'][2] if back else 0.0
    s = HEAD.format(n=3, lib=LIB, script='presentation.gd')
    s += f'[ext_resource type="PackedScene" path="{a["model"]}" id="model"]\n'
    s += f'[node name="{name}" type="Node3D"]\nscript=ExtResource("script")\nmetadata/asset_id="{ident}"\n'
    s += f'metadata/mount="{a["mount"]}"\nmetadata/forward="+Z front' + (', back face on the wall at z=0' if back else '') + '"\n'
    s += f'[node name="Model" parent="." instance=ExtResource("model")]\ntransform=Transform3D(1,0,0,0,1,0,0,0,1,0,0,{z:.4f})\n'
    (root / (ident + '.tscn')).write_text(s, encoding='utf-8', newline='
')

for ident, name in [('city-fallen-masonry', 'FallenMasonry'), ('city-doorstep', 'Doorstep'), ('city-dry-fountain', 'DryFountain'),
                    ('city-boundary-stone', 'BoundaryStone'), ('city-collapsed-roof', 'CollapsedRoof'),
                    ('waterworks-valve', 'Valve'), ('waterworks-silt-culvert', 'SiltCulvert')]:
    prop(ident, name)
ap = cat['city-doorway-frame']['aperture']; leaf = cat['city-door-leaf']
hx, _, hz = ap['hinge']; hx -= 0.04  # the leaf runs 4 cm into the hinge jamb
half = (leaf['max'][0] - leaf['min'][0]) / 2
s = HEAD.format(n=4, lib=LIB, script='doorway.gd')
s += f'[ext_resource type="PackedScene" path="{cat["city-doorway-frame"]["model"]}" id="frame"]\n'
s += f'[ext_resource type="PackedScene" path="{leaf["model"]}" id="leaf"]\n'
s += '[node name="CityDoorway" type="Node3D"]\nscript=ExtResource("script")\nstate="closed"\nmetadata/asset_id="city-doorway"\n'
s += 'metadata/forward="passage along Z; frame spans the 2 m cell"\n'
s += '[node name="Frame" parent="." instance=ExtResource("frame")]\n'
s += f'[node name="Hinge" type="Node3D" parent="."]\ntransform=Transform3D(1,0,0,0,1,0,0,0,1,{hx:.4f},0,{hz:.4f})\n'
s += f'[node name="Leaf" parent="Hinge" instance=ExtResource("leaf")]\ntransform=Transform3D(1,0,0,0,1,0,0,0,1,{half:.4f},0,0)\n'
(root / 'city-doorway.tscn').write_text(s, encoding='utf-8', newline='
')
(root / 'city-doorway-open.tscn').write_text(
    f'[gd_scene load_steps=2 format=3]\n[ext_resource type="PackedScene" path="res://{LIB}/city-doorway.tscn" id="door"]\n'
    '[node name="CityDoorwayOpen" instance=ExtResource("door")]\nstate="open"\n', encoding='utf-8', newline='
')
print('scenes written')
