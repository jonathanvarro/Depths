"""Registered wrappers over the #315 solid models, retaining prior stair sources."""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art/props/fortress-production-v1'
DIR='res://art/props/fortress-production-v1/'

def scene(ident,states,models,default=None,stairs=None):
    refs=['[ext_resource type="Script" path="'+DIR+'presentation.gd" id="script"]']
    for i,model in enumerate(models):refs.append(f'[ext_resource type="PackedScene" path="{DIR}{model}.glb" id="m{i}"]')
    if stairs:refs.append(f'[ext_resource type="PackedScene" path="res://art/features/transitions-3d-v1/stone-{stairs}.tscn" id="stairs"]')
    parts=[f'[gd_scene load_steps={len(refs)+1} format=3]',*refs,
        '[node name="FortressAsset" type="Node3D"]','script=ExtResource("script")',
        'states=PackedStringArray('+','.join(json.dumps(s) for s in states)+')',f'state="{default or states[0]}"',
        f'metadata/asset_id="{ident}"','metadata/forward="-Z passage / +Z wall front"']
    for i,(state,model) in enumerate(zip(states,models)):
        parts += [f'[node name="{state}" type="Node3D" parent="."]',f'metadata/appearance_state="{state}"',
            'visible='+str(state==(default or states[0])).lower(),
            f'[node name="Model" parent="{state}" instance=ExtResource("m{i}")]']
    if stairs:parts += ['[node name="Stairs" parent="." instance=ExtResource("stairs")]']
    (ART/(ident+'.tscn')).write_text('\n'.join(parts)+'\n',encoding='utf-8')

for ident,states,models,default in [
    ('hall-closed',['closed','open'],['hall-closed','hall-open'],'closed'),
    ('hall-open',['closed','open'],['hall-closed','hall-open'],'open'),
    ('gate-barred',['closed','broken'],['gate-barred','gate-broken'],'closed'),
    ('gate-broken',['closed','broken'],['gate-barred','gate-broken'],'broken'),
    ('banner',['fresh','torn'],['banner','banner-torn'],'fresh'),
    ('brazier',['lit','cold'],['brazier-lit','brazier-cold'],'lit')]:
    scene(ident,states,models,default)
for ident in ['bunk','weapon-rack','drum-stand','mess-table','latrine']:
    scene(ident,['static'],[ident])
for route in ['jail','galleries']:
    for direction,stairs in [('onward','down'),('return','up')]:
        scene(f'{route}-{direction}',['static'],[f'{route}-frame'],stairs=stairs)
print('FORTRESS_SCENES',15)
