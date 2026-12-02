"""Retain unmodified imagegen outputs and build the source review. No bitmap edits."""
from pathlib import Path
import hashlib, html, json, shutil
from PIL import Image
ROOT = Path(__file__).resolve().parents[2]
META = ROOT/'art/source/court-vampires-v2'
REVIEW = ROOT/'art/concepts/court-vampires-v2'
manifest = META/'generation.json'
data = json.loads(manifest.read_text(encoding='utf-8-sig'))
checks = 0
def check(ok, label):
 global checks
 checks += 1
 assert ok, label
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
check(len(data['assets']) == 3, 'three concepts')
cards=[]
for a in data['assets']:
 for path_key, source_key, hash_key in [('generated_path','source','sha256'),('prior_generated_path','prior_source','prior_sha256')]:
  src=Path(a[path_key]);dst=ROOT/a[source_key];dst.parent.mkdir(parents=True,exist_ok=True)
  if not dst.exists(): shutil.copyfile(src,dst)
  check(sha(src)==sha(dst), 'unchanged output '+a['id'])
  if hash_key in a: check(a[hash_key]==sha(dst), 'recorded hash '+a['id'])
  a[hash_key]=sha(dst)
 im=Image.open(ROOT/a['source']);check(im.mode=='RGBA', 'RGBA '+a['id'])
 check(min(im.size)>=1024, 'full resolution '+a['id'])
 alpha=im.getchannel('A');check(alpha.getextrema()[0]==0, 'transparent pixels '+a['id'])
 check(all(alpha.getpixel(x)==0 for x in [(0,0),(im.width-1,0),(0,im.height-1),(im.width-1,im.height-1)]), 'clear corners '+a['id'])
 bounds=alpha.point(lambda x:255 if x>128 else 0).getbbox()
 check(bounds and bounds[0]>0 and bounds[1]>0 and bounds[2]<im.width and bounds[3]<im.height, 'uncropped silhouette '+a['id'])
 a['size']=list(im.size);a['alpha_range']=list(alpha.getextrema());a['body_bounds_alpha_gt128']=bounds
 a.setdefault('approval','Awaiting owner concept review; no turnaround, model or gameplay approval')
 url='../../../'+a['source']
 cards.append('<article><h2>'+html.escape(a['name'])+'</h2><p>'+html.escape(a['role'])+'</p><p>'+html.escape(a['approval'])+'</p><a href="'+url+'"><img src="'+url+'" alt="'+html.escape(a['name'])+'"></a><p>'+html.escape(a['anchors'])+'</p><details><summary>Prompt / earlier concept</summary><p>'+html.escape('Design revision: centuries of decay and imperfect renewal. Prior exact prompts remain in the v1 manifest.')+'</p><p>'+html.escape(a['prompt'])+'</p><a href="../../../'+a['prior_source']+'">Earlier concept</a></details></article>')
manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
(META/'.gdignore').touch();REVIEW.mkdir(parents=True,exist_ok=True);(REVIEW/'.gdignore').touch()
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Court vampires · Depths</title><style>*{box-sizing:border-box}body{margin:0;padding:24px;background:#141b17;color:#e6dcc7;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;color:#d2b37a}main{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:16px}article{min-width:0;border:1px solid #766444;padding:16px}img{width:100%;height:560px;object-fit:contain;background:var(--preview,#1e2822);padding:16px}body.light{--preview:#e4ded1}body.checker{--preview:repeating-conic-gradient(#ddd 0 25%,#aaa 0 50%) 0/24px 24px}a{color:#d5b582}details p{overflow-wrap:anywhere}button,summary{min-height:44px;cursor:pointer;font:inherit}button{padding:10px;background:#2e392e;color:inherit;border:1px solid #b49c69}small{color:#b9b09d}@media(max-width:700px){main{grid-template-columns:1fr}img{height:420px}}.small img{height:180px}</style><h1>The Court · imperfect renewal revision</h1><p>Three revised whole three-quarter paintings: bodily decay and failed renewal after centuries. Thrall and Noble concepts approved; Warden direction on hold. Turnarounds and models are not approved.</p><p><a href="../../../docs/court-vampires-imperfect-renewal.md">Handoff</a> · <a href="../../source/court-vampires-v2/generation.json">Exact prompts and hashes</a></p><p><button data-bg="dark">Dark</button> <button data-bg="light">Light</button> <button data-bg="checker">Alpha checker</button> <button id="size">Toggle 180px view</button></p><main>'''+''.join(cards)+'''</main><p><small>Earlier paintings retained unchanged; reference attachments are mood only, not reproduced in the public repo. Separate images are independently framed, not a metric scale lineup. Transparent sources are preserved unchanged; body alpha peaks at 254, so these are not runtime-opacity materials or certified reconstruction masks.</small></p><script>document.querySelectorAll('[data-bg]').forEach(b=>b.onclick=()=>{document.body.classList.remove('light','checker');if(b.dataset.bg!=='dark')document.body.classList.add(b.dataset.bg)});document.querySelector('#size').onclick=()=>document.body.classList.toggle('small');</script></html>'''
(REVIEW/'inspector.html').write_text(page,encoding='utf-8')
print('COURT_SOURCES',checks,'checks passed')
