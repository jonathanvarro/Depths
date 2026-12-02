"""#350 immutable painting intake and material setup; never bitmap-edit sources."""
import argparse,hashlib,html,json,shutil
from pathlib import Path
from PIL import Image
import numpy as np
ROOT=Path(__file__).resolve().parents[2]
META=ROOT/'art/source/painted-batch2-v1';REVIEW=ROOT/'art/concepts/painted-batch2-v1'
parser=argparse.ArgumentParser();parser.add_argument('--ingest',action='store_true');args=parser.parse_args()
manifest=META/'generation.json';data=json.loads(manifest.read_text(encoding='utf-8'));checks=0
def check(ok,label):
 global checks
 checks+=1
 assert ok,label
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
check(len(data['assets'])==15,'fifteen paintings');cards=[]
for a in data['assets']:
 p=ROOT/a['source'];p.parent.mkdir(parents=True,exist_ok=True)
 if args.ingest:
  if p.exists():check(sha(p)==sha(Path(a['generated_path'])),'refuse overwrite')
  else:shutil.copyfile(a['generated_path'],p)
  a['sha256']=sha(p);a['reference_sha256']=sha(ROOT/a['reference'])
  if a.get('base_reference'):a['base_reference_sha256']=sha(ROOT/a['base_reference'])
  if a.get('initial_path'):
   retained=META/(a['id']+'-portrait-trial.png')
   if not retained.exists():shutil.copyfile(a['initial_path'],retained)
   a['retained_trial']=retained.relative_to(ROOT).as_posix();a['trial_sha256']=sha(retained)
 check(sha(p)==a['sha256'],'immutable '+a['id']);check(sha(ROOT/a['reference'])==a['reference_sha256'],'old reference retained')
 im=Image.open(p);check(im.width==im.height and im.width>=1024,'square resolution '+a['id']);check(im.mode=='RGB' or im.getchannel('A').getextrema()==(255,255),'opaque '+a['id'])
 if a.get('base_reference'):check(sha(ROOT/a['base_reference'])==a['base_reference_sha256'],'base lineage')
 if a.get('retained_trial'):check(sha(ROOT/a['retained_trial'])==a['trial_sha256'],'trial preserved')
 x=np.asarray(im.convert('RGB')).astype(float)
 a['size']=list(im.size);a['seams']={'left_right_mae':float(abs(x[:,0]-x[:,-1]).mean()),'top_bottom_mae':float(abs(x[0]-x[-1]).mean()),'status':'Claude minimum-error-cut repair/repeat approval pending'}
 if a.get('base_reference'):
  b=np.asarray(Image.open(ROOT/a['base_reference']).convert('RGB')).astype(float)
  a['base_edge_mae']=float(np.concatenate([(x[0]-b[0]).ravel(),(x[-1]-b[-1]).ravel(),(x[:,0]-b[:,0]).ravel(),(x[:,-1]-b[:,-1]).ravel()]).__abs__().mean())
 a['mapping_metres']=[2,2.4] if a['role'] in ['wall','variant'] else [2,2]
 material=p.with_suffix('.tres');uri='res://'+p.relative_to(ROOT).as_posix()
 material.write_text('[gd_resource type="StandardMaterial3D" load_steps=2 format=3]\n[ext_resource type="Texture2D" path="'+uri+'" id="albedo"]\n[resource]\nresource_name = "Painted Batch 2 - '+a['id']+'"\ntexture_filter = 3\ntexture_repeat = true\nalbedo_texture = ExtResource("albedo")\nroughness = '+str(a['roughness'])+'\nmetallic_specular = '+str(a['specular'])+'\n',encoding='utf-8')
 src='../../../'+p.relative_to(ROOT).as_posix()
 if a['role']=='water':
  original=ROOT/'art/textures/drowned-water-v1/water.gdshader'
  a['water_shader_sha256']=sha(original)
  p.with_suffix('.water.tres').write_text('[gd_resource type="ShaderMaterial" load_steps=3 format=3]\n[ext_resource type="Shader" path="res://art/textures/drowned-water-v1/water.gdshader" id="shader"]\n[ext_resource type="Texture2D" path="'+uri+'" id="texture"]\n[resource]\nshader = ExtResource("shader")\nshader_parameter/surface_texture = ExtResource("texture")\nshader_parameter/motion_enabled = true\nshader_parameter/tile_meters = 2.0\n',encoding='utf-8')
 cards.append('<article data-area="'+a['area']+'"><h2>'+a['id']+'</h2><a href="'+src+'"><img src="'+src+'" alt="'+a['id']+'"></a><div class="repeat" style="background-image:url('+src+')"></div><p>Raw 2×2 repeat · seam repair pending</p><details><summary>Prompt / edge measurements</summary><p>'+html.escape(a['prompt'])+'</p><pre>'+html.escape(json.dumps(a['seams'],indent=2))+'</pre></details></article>')
META.mkdir(exist_ok=True);(META/'.gdignore').touch();REVIEW.mkdir(parents=True,exist_ok=True);(REVIEW/'.gdignore').touch()
manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · painted surfaces Batch 2</title><style>*{box-sizing:border-box}body{max-width:1450px;margin:auto;padding:24px;background:#171d18;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;color:#d2b37a}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,320px),1fr));gap:18px}article{min-width:0;padding:16px;background:#242c24;border:1px solid #746a4c}img{width:100%;aspect-ratio:1;object-fit:contain}.repeat{aspect-ratio:1;background-size:50% 50%;margin-top:12px}details p,pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:14px}button,summary{font:inherit;min-height:44px;cursor:pointer}button{padding:10px;background:#344034;color:inherit;border:1px solid #94865c}a{color:#dbc18e}</style><h1>Painted surfaces · Batch 2 / #350</h1><p>15 unmodified paintings, imported at 512px with opaque smooth-mipmapped repeating StandardMaterial3D candidates. Water also includes candidates referencing the unchanged existing shader and motion defaults (nearest sampling retained). Old textures retained. Claude repairs remaining seams and base/variant junctions before theme integration; raw repeats below are not certified seamless.</p><p><a href="../../../docs/painted-surfaces-batch2.md">Handoff</a> · <a href="../../source/painted-batch2-v1/generation.json">Prompts and provenance</a></p><p><button data-filter="all">All</button> <button data-filter="hollows">Hollows</button> <button data-filter="galleries">Galleries</button> <button data-filter="reservoir">Reservoir</button> <button data-filter="city">City</button> <button data-filter="water">Water</button></p><main>'''+''.join(cards)+'''</main><script>document.querySelectorAll('button').forEach(b=>b.onclick=()=>document.querySelectorAll('article').forEach(a=>a.hidden=b.dataset.filter!=='all'&&a.dataset.area!==b.dataset.filter));</script></html>'''
(REVIEW/'inspector.html').write_text(page,encoding='utf-8')
print('PAINTED_BATCH2',checks,'checks passed')
