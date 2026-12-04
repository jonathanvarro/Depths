"""Immutable source intake, surface material candidates and offline review (#352)."""
from pathlib import Path
import hashlib,html,json,shutil
from PIL import Image
import numpy as np
ROOT=Path(__file__).resolve().parents[2];META=ROOT/'art/source/court-city-v1';REVIEW=ROOT/'art/concepts/court-city-v1'
p=META/'generation.json';data=json.loads(p.read_text(encoding='utf-8'));checks=0;cards=[]
def check(ok,label):
 global checks
 checks+=1
 assert ok,label
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
check(len(data['assets'])==31,'31 paintings')
for a in data['assets']:
 dst=ROOT/a['source'];dst.parent.mkdir(parents=True,exist_ok=True);src=Path(a['generated_path'])
 if not dst.exists():shutil.copyfile(src,dst)
 check(sha(src)==sha(dst),'unchanged output '+a['id'])
 if 'sha256' in a:check(a['sha256']==sha(dst),'retained hash '+a['id'])
 a['sha256']=sha(dst);im=Image.open(dst);a['size']=list(im.size)
 check(max(im.size)>=1024 and min(im.size)>=512,'original resolution '+a['id'])
 if a['kind']=='surface':
  check(im.width==im.height,'square '+a['id']);check(im.mode=='RGB' or im.getchannel('A').getextrema()==(255,255),'opaque surface '+a['id'])
  x=np.asarray(im.convert('RGB')).astype(float);a['raw_edge_mae']={'left_right':float(abs(x[:,0]-x[:,-1]).mean()),'top_bottom':float(abs(x[0]-x[-1]).mean())};a['seam_status']='not certified; Claude repairs derived siblings and repeat-tests'
  a['mapping_metres']=[2,2.4] if a['id'].endswith('-wall') else [2,2]
  uri='res://'+a['source'];dst.with_suffix('.tres').write_text('[gd_resource type="StandardMaterial3D" load_steps=2 format=3]\n[ext_resource type="Texture2D" path="'+uri+'" id="albedo"]\n[resource]\ntexture_filter = 3\ntexture_repeat = true\nalbedo_texture = ExtResource("albedo")\nroughness = 0.88\nmetallic_specular = 0.18\n',encoding='utf-8')
 elif a['kind']=='prop':
  check(im.mode=='RGBA','alpha format '+a['id']);alpha=im.getchannel('A');check(alpha.getextrema()[0]==0,'transparent area '+a['id']);a['alpha_range']=list(alpha.getextrema());a['body_bounds_alpha_gt128']=alpha.point(lambda v:255 if v>128 else 0).getbbox()
  if a['id']=='sealed-archway-open':check(alpha.getpixel((im.width//2,im.height//2))==0,'open aperture alpha')
 if a.get('base'):
  base=next(x for x in data['assets'] if x['id']==a['base']);a['base_source']=base['source'];a['base_sha256']=sha(ROOT/base['source']);check(a['base_sha256']==base['sha256'],'state lineage '+a['id'])
 url='../../../'+a['source'];repeat='<div class="repeat" style="background-image:url('+url+')"></div><p>Raw 2×2 repeat; seam repair pending</p>' if a['kind']=='surface' else ''
 cards.append('<article data-area="'+a['area']+'"><h2>'+a['id']+'</h2><a href="'+url+'"><img src="'+url+'" alt="'+a['id']+'"></a>'+repeat+'<p>'+html.escape(a['approval'])+'</p><details><summary>Prompt / provenance</summary><p>'+html.escape(a['prompt'])+'</p><pre>'+html.escape(json.dumps({k:a[k] for k in ['sha256','size','base_source','raw_edge_mae','alpha_range'] if k in a},indent=2))+'</pre></details></article>')
(META/'.gdignore').touch();REVIEW.mkdir(parents=True,exist_ok=True);(REVIEW/'.gdignore').touch();p.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
areas=list(dict.fromkeys(a['area'] for a in data['assets']));buttons=' '.join('<button data-area="'+a+'">'+a+'</button>' for a in ['all']+areas)
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Court and City source art · Depths</title><style>*{box-sizing:border-box}body{margin:auto;max-width:1500px;padding:24px;background:#171e19;color:#e5dac3;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;color:#d5b783}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,320px),1fr));gap:18px}article{min-width:0;padding:16px;border:1px solid #766b4a}img{width:100%;height:340px;object-fit:contain;background:var(--preview,#242d25);padding:12px}.light{--preview:#e4ded1}.checker{--preview:repeating-conic-gradient(#ddd 0 25%,#aaa 0 50%) 0/24px 24px}.repeat{aspect-ratio:1;background-size:50% 50%}button,summary{font:inherit;min-height:44px;cursor:pointer}button{padding:10px;background:#303a2e;color:inherit;border:1px solid #a48e62;margin:3px}a{color:#d5b783}details p,pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:14px}.portal{max-width:580px;position:relative;margin:20px auto}.portal img{height:auto;background:none;padding:0;display:block}.portal .view{position:absolute;left:25%;top:13%;width:52%;height:82%;object-fit:cover}.portal .frame{position:relative;width:100%;height:auto}</style><h1>Court’s Undercroft and City quest sources</h1><p>31 original paintings: 12 surfaces, 18 object/state sources and one separate living-city view. Owner review pending. No models or live bindings. State paintings guide one shared construction; image similarity does not certify alignment, scale or state geometry.</p><p><a href="../../../docs/court-city-source-art.md">Handoff</a> · <a href="../../source/court-city-v1/generation.json">Exact prompts and hashes</a></p><p>Background: <button data-bg="dark">Dark</button><button data-bg="light">Light</button><button data-bg="checker">Alpha checker</button></p><nav>'''+buttons+'''</nav><main>'''+''.join(cards)+'''</main><h2>Portal composition study</h2><p>CSS-only aperture crop study; not registered model geometry or final geography.</p><div class="portal"><img class="view" src="../../source/court-city-v1/portal-view/living-city-view.png" alt="Living plaza crop"><img class="frame" src="../../source/court-city-v1/archway/sealed-archway-open.png" alt="Open frame overlay"></div><script>document.querySelectorAll('nav button').forEach(b=>b.onclick=()=>document.querySelectorAll('article').forEach(a=>a.hidden=b.dataset.area!=='all'&&a.dataset.area!==b.dataset.area));document.querySelectorAll('[data-bg]').forEach(b=>b.onclick=()=>{document.body.classList.remove('light','checker');if(b.dataset.bg!=='dark')document.body.classList.add(b.dataset.bg)});</script></html>'''
(REVIEW/'inspector.html').write_text(page,encoding='utf-8');print('COURT_CITY_SOURCES',checks,'checks passed')
