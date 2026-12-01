"""Create wrappers and portable source/native review links for #332."""
import json,hashlib,html
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art/dressing/static-variety-v1'
def text_hash(path):
    # Git normalises tracked text to LF; provenance survives Windows checkouts.
    return hashlib.sha256(path.read_bytes().replace(b'\r\n',b'\n')).hexdigest()
data=json.loads((ART/'catalog.json').read_text())
for row in data['assets']:
    ident=row['id'];assert hashlib.sha256((ROOT/row['source']).read_bytes()).hexdigest()==row['source_sha256']
    assert hashlib.sha256((ART/(ident+'.glb')).read_bytes()).hexdigest()==row['sha256']
    text='\n'.join(['[gd_scene load_steps=3 format=3]',
        '[ext_resource type="Script" path="res://art/dressing/static-variety-v1/presentation.gd" id="script"]',
        f'[ext_resource type="PackedScene" path="res://art/dressing/static-variety-v1/{ident}.glb" id="model"]',
        f'[node name="{ident.replace("-","_")}" type="Node3D"]','script=ExtResource("script")',
        f'metadata/asset_id="{ident}"',f'metadata/family="{row["family"]}"','metadata/floor_origin=true',
        '[node name="Model" parent="." instance=ExtResource("model")]',''])
    (ART/(ident+'.tscn')).write_text(text)
receipt={'issue':332,'text_hash_normalization':'LF','source_manifest_sha256':text_hash(ROOT/'art/source/static-dressing-v1/generation.json'),
         'tools':{'image':'Built-in image_gen, one original transparent source per prop','shape':'TripoSG / ComfyUI 0.46.0, local shape-only workflow','cleanup':'Blender 5.2.3 LTS','runtime':'Godot 4.7.2 Mobile'},
         'shape_recipe':{'seed':42,'steps':25,'guidance':7.0,'octree_depth':8,'precision':'fp16','mask':'LoadImage background mask -> InvertMask -> explicit object alpha','texturing':'No AI texturer used'},
         'recipe_hashes':{p:text_hash(ROOT/p) for p in ['tools/triposg/generate.py','tools/static_variety/finish_meshes.py','art/dressing/static-variety-v1/bark.gdshader','art/dressing/static-variety-v1/barrel.gdshader']},
         'local_raw':'build/local-static-dressing-v1/raw-explicit-alpha','retained_initial_trials':'build/local-static-dressing-v1/raw','editable_masters':'build/local-static-dressing-v1/masters',
         'materials':'Shared worked-props-v2 Wood/Stone/Iron plus shared Bark and Barrel shaders; physical UVs, opaque vertex colours, no texture atlases.',
         'assets':[{k:r[k] for k in ['id','source_sha256','raw_file','raw_sha256','sha256']} for r in data['assets']]}
(ART/'provenance.json').write_text(json.dumps(receipt,indent=2)+'\n')
review=ROOT/'art/concepts/static-dressing-v1';review.mkdir(parents=True,exist_ok=True);(review/'.gdignore').touch()
cards=[]
for row in data['assets']:
    image='../../source/static-dressing-v1/'+row['id']+'-master.png'
    cards.append(f'<article><h2>{html.escape(row["id"].replace("-"," ").title())}</h2><img src="{image}" alt="Single-object source concept"><p>{row["triangles"]} triangles · {row["draws"]} shared surfaces</p><a href="../../../docs/static-dressing-variety.md">Production contract</a></article>')
(review/'inspector.html').write_text('''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Static dressing sources</title><style>body{margin:auto;max-width:1400px;background:#151c17;color:#e4dac3;font:17px/1.5 system-ui;padding:24px}h1,h2{font-family:Georgia;font-weight:400;color:#d7ba80}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,330px),1fr));gap:20px}article{padding:16px;border:1px solid #776c4e;background:#263026}img{width:100%;height:260px;object-fit:contain}a{color:#d7ba80}</style><h1>Nine static dressing props</h1><p>One-object source paintings and finished mesh budgets. Actual native turnarounds and placement captures are in build/local-static-dressing-v1/inspector.html. Source masters are immutable; raw meshes and editable Blender masters stay local.</p><main>'''+''.join(cards)+'</main></html>',encoding='utf-8')
print('Prepared nine registered scenes and source gallery.')
