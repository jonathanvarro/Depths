"""Write static wrappers/shared material resources and portable model provenance."""
import hashlib,json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2];ART=ROOT/'art/dressing/regional-production-v1'
data=json.loads((ART/'catalog.json').read_text())
for row in data['assets']:
 assert hashlib.sha256((ROOT/row['source']).read_bytes()).hexdigest()==row['source_sha256']
 text='\n'.join(['[gd_scene load_steps=3 format=3]','[ext_resource type="Script" path="res://art/dressing/regional-production-v1/presentation.gd" id="script"]',f'[ext_resource type="PackedScene" path="{row["model"]}" id="model"]',f'[node name="{row["id"].replace("-","_")}" type="Node3D"]','script=ExtResource("script")',f'metadata/asset_id="{row["id"]}"',f'metadata/mount="{row["mount"]}"','[node name="Model" parent="." instance=ExtResource("model")]',''])
 (ART/(row['id']+'.tscn')).write_text(text,newline='\n')
for i,key in enumerate(['fungus','ceramic','wicker']):
 (ART/(key+'.tres')).write_text(f'[gd_resource type="ShaderMaterial" load_steps=2 format=3]\n[ext_resource type="Shader" path="res://art/dressing/regional-production-v1/surface.gdshader" id="s"]\n[resource]\nshader=ExtResource("s")\nshader_parameter/surface_kind={i}\n',newline='\n')
paths=['tools/triposg/generate.py','tools/regional_dressing/finish.py','art/dressing/regional-production-v1/surface.gdshader']
receipt={'issue':336,'source_issue':334,'workflow':'Original immutable single-object paintings -> local TripoSG shape-only -> Blender cleanup -> shared physical-UV opaque materials','versions':{'ComfyUI':'0.46.0','Blender':'5.2.3 LTS','Godot':'4.7.2 Mobile'},'shape_recipe':{'seed':42,'steps':25,'guidance':7.0,'octree_depth':8,'precision':'fp16','mask':'LoadImage background mask -> InvertMask; source corner verified clear','texturer':'none'},'recipe_hashes_lf':{p:hashlib.sha256((ROOT/p).read_bytes().replace(b'\r\n',b'\n')).hexdigest() for p in paths},'local_raw':'build/local-regional-production-v1/raw','local_masters':'build/local-regional-production-v1/masters','assets':[{k:r[k] for k in ['id','source_sha256','raw_sha256','sha256']} for r in data['assets']]}
(ART/'provenance.json').write_text(json.dumps(receipt,indent=2)+'\n',newline='\n')
print('Prepared',len(data['assets']),'registered model scenes.')
