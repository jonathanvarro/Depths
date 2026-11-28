"""Registered Jail wrappers. No changes to the retained Fortress library."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[2];ART=ROOT/'art/props/jail-production-v1';DIR='res://art/props/jail-production-v1/'
def scene(ident,states,models,default=None,kind='static'):
    refs=[f'[ext_resource type="Script" path="{DIR}presentation.gd" id="script"]']
    refs += [f'[ext_resource type="PackedScene" path="{DIR}{model}.glb" id="m{i}"]' for i,model in enumerate(models)]
    text=[f'[gd_scene load_steps={len(refs)+1} format=3]',*refs,'[node name="JailAsset" type="Node3D"]',
          'script=ExtResource("script")',f'kind="{kind}"','states=PackedStringArray('+','.join(json.dumps(s) for s in states)+')',
          f'state="{default or states[0]}"',f'metadata/asset_id="{ident}"']
    for i,state in enumerate(states):text += [f'[node name="{state}" type="Node3D" parent="."]',f'metadata/appearance_state="{state}"',
        'visible='+str(state==(default or states[0])).lower(),f'[node name="Model" parent="{state}" instance=ExtResource("m{i}")]']
    (ART/(ident+'.tscn')).write_text('\n'.join(text)+'\n',encoding='utf-8')
for state in ['closed','open','broken']:scene('cell-'+state,['closed','open','broken'],['cell-closed','cell-open','cell-broken'],state,'cell')
scene('warden-desk',['keys','empty'],['warden-desk-keys','warden-desk-empty'],kind='desk')
scene('shackles',['closed','open'],['shackles-closed','shackles-open'])
for id in ['straw-pallet','belongings','confiscated-store','cell-jammed']:scene(id,['static'],[id])
(ART/'remains.tscn').write_text('''[gd_scene load_steps=2 format=3]
[ext_resource type="PackedScene" path="res://art/dressing/bone-decor-v1/small-remains.tscn" id="bones"]
[node name="AnonymousRemains" type="Node3D"]
metadata/asset_id="jail-anonymous-remains"
[node name="Bones" parent="." instance=ExtResource("bones")]
scale=Vector3(0.45,0.45,0.45)
''')
# Deliberate re-use of the existing cold stone paintings, with a muted tint.
for ident,source,tint in [('wall','stone-v1/wall_plain.png','0.72, 0.82, 0.83, 1'),
                         ('wall-worn','stone-v1/wall_worn.png','0.66, 0.76, 0.77, 1'),
                         ('floor','stone-v1/floor.png','0.64, 0.67, 0.61, 1'),
                         ('ceiling','stone-v1/ceiling.png','0.63, 0.71, 0.72, 1')]:
    (ART/(ident+'.tres')).write_text(f'''[gd_resource type="StandardMaterial3D" load_steps=2 format=3]
[ext_resource type="Texture2D" path="res://art/textures/{source}" id="texture"]
[resource]
resource_name="Jail cold {ident}"
texture_filter=0
albedo_color=Color({tint})
albedo_texture=ExtResource("texture")
roughness=1.0
''')
theme=(ROOT/'themes/stone.tres').read_text()
for old,new in [('art/textures/stone-v1/wall_plain.tres',DIR.removeprefix('res://')+'wall.tres'),
                ('art/textures/stone-v1/wall_worn.tres',DIR.removeprefix('res://')+'wall-worn.tres'),
                ('art/textures/stone-v1/floor.tres',DIR.removeprefix('res://')+'floor.tres'),
                ('art/textures/stone-v1/ceiling.tres',DIR.removeprefix('res://')+'ceiling.tres')]:theme=theme.replace(old,new)
refs=f'''[ext_resource type="PackedScene" path="{DIR}cell-closed.tscn" id="cell_closed"]
[ext_resource type="PackedScene" path="{DIR}cell-open.tscn" id="cell_open"]
[ext_resource type="PackedScene" path="{DIR}cell-jammed.tscn" id="cell_jammed"]
[ext_resource type="Script" path="res://scripts/jail_dressing.gd" id="dresser"]
'''
theme=theme.replace('[resource]',refs+'\n[resource]').replace('display_name = "Stone dungeon"','display_name = "Jail"\ndressing_script=ExtResource("dresser")')
theme=theme.replace('closed_name = "Wooden door"','closed_name = "Cell grille"').replace('The door creaks open.','The iron grille scrapes open.')
theme=theme.replace('blocked_name = "Barred door"','blocked_name = "Collapsed cell"').replace("It's barred from the other side.","Fallen masonry and bent bars block the way.")
theme += '\nclosed_scene=ExtResource("cell_closed")\nopened_scene=ExtResource("cell_open")\nblocked_scene=ExtResource("cell_jammed")\n'
(ROOT/'themes/jail.tres').write_text(theme)
print('JAIL_SCENES',10)
