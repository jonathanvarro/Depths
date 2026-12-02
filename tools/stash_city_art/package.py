"""Preserve/check #343 PNG masters and build an offline source gallery. No image editing."""
import argparse,hashlib,html,json,shutil
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'art/source/stash-city-v1'
OUT=ROOT/'art/concepts/stash-city-v1'
manifest=SOURCE/'generation.json'
parser=argparse.ArgumentParser();parser.add_argument('--ingest',action='store_true')
ingest=parser.parse_args().ingest
data=json.loads(manifest.read_text(encoding='utf-8'))
checks=0
def check(ok,message):
    global checks
    checks+=1
    assert ok,message
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
check(len(data['assets'])==8,'Two stash states and six City structures')
check(len({r['id'] for r in data['assets']})==8,'Unique source IDs')
cards=[]
for r in data['assets']:
    path=ROOT/r['source']
    if ingest:
        path.parent.mkdir(parents=True,exist_ok=True)
        original=Path(r['generated_path'])
        if path.exists():check(sha(path)==sha(original),'Refuse overwrite '+r['id'])
        else:shutil.copyfile(original,path)
        r['sha256']=sha(path)
        r['reference_hashes']={p:sha(ROOT/p) for p in r['references']}
        r['stage']='source_ready_for_review_and_conversion'
    check(path.is_file() and sha(path)==r['sha256'],'Immutable source '+r['id'])
    im=Image.open(path)
    check(im.format=='PNG' and im.mode=='RGBA','RGBA PNG '+r['id'])
    check(min(im.size)>=1024,'Source resolution '+r['id'])
    alpha=im.getchannel('A')
    box=alpha.point(lambda a:255 if a>8 else 0).getbbox()
    if ingest:r.update(image_size=list(im.size),alpha_bbox_gt8=list(box))
    check(r['image_size']==list(im.size),'Recorded dimensions '+r['id'])
    check(alpha.getextrema()[0]==0 and alpha.getextrema()[1]>=250,'True alpha and solid object '+r['id'])
    check(r['alpha_bbox_gt8']==list(box) and box[0]>0 and box[1]>0 and box[2]<im.width and box[3]<im.height,'Whole object inside canvas '+r['id'])
    check(all(alpha.getpixel(p)<=3 for p in [(0,0),(im.width-1,0),(0,im.height-1),(im.width-1,im.height-1)]),'Clear corners '+r['id'])
    check(r['prompt'] and r['stage']=='source_ready_for_review_and_conversion','Prompt and source-only stage '+r['id'])
    for p,h in r['reference_hashes'].items():check(sha(ROOT/p)==h,'Reference unchanged '+p)
    if r['id']=='city-doorway-frame':
        check(alpha.getpixel((im.width//2,im.height//2))<=3,'Doorway aperture is genuine transparency')
    image='../../source/stash-city-v1/'+path.name
    size=''
    if r.get('size_guidance_m'):
        size='<p>Proposed fit only: '+html.escape(' × '.join(map(str,r['size_guidance_m'])))+' m. Resolve during modelling.</p>'
    cards.append(f'<article data-category="{r["category"]}"><h2>{html.escape(r["name"])}</h2><a href="{image}"><img src="{image}" alt="{html.escape(r["name"])} — original three-quarter source"></a><p>Source proposal · owner/model review remains</p>{size}<details><summary>Exact prompt and provenance</summary><p>{html.escape(r["prompt"])}</p><code>{r["sha256"]}</code></details></article>')
if ingest:manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
OUT.mkdir(parents=True,exist_ok=True);(OUT/'.gdignore').touch()
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · stash and Buried City sources</title><style>
*{box-sizing:border-box}body{max-width:1450px;margin:auto;padding:24px;background:#161c18;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;font-weight:400;color:#d2b37a}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr));gap:18px}article{min-width:0;padding:18px;background:#232b24;border:1px solid #746a4c}img{width:100%;height:340px;object-fit:contain;background:#343d35}body.light img{background:#cdc6b8}a{color:#dbc18e}button,select,summary{font:inherit;min-height:44px}button,select{background:#303b32;color:inherit;border:1px solid #847654;padding:8px}summary{cursor:pointer}details p,code{font-size:14px;white-space:pre-wrap;overflow-wrap:anywhere}[hidden]{display:none}</style><header><h1>Goblin stash → Buried City structures</h1><p>Two stash appearance references and six modular City sources. Every painting is one whole object in a three-quarter view on transparency. These are 2D source proposals; model conversion, fitting and runtime integration follow.</p><p>Equipment icons are explicitly waiting for a specific City item list. No gear was invented or bound.</p><p><a href="../../../docs/stash-city-source-art.md">Source and conversion handoff</a> · <a href="../../source/stash-city-v1/generation.json">Prompts and hashes</a></p><label>Show <select id="category"><option value="">All eight paintings</option><option value="stash">Stash · 2 states</option><option value="city">City structures · 6</option></select></label> <button id="backdrop">Switch preview background</button></header><main>'''+''.join(cards)+'''</main><script>document.querySelector('#category').onchange=e=>document.querySelectorAll('article').forEach(a=>a.hidden=!!e.target.value&&a.dataset.category!==e.target.value);document.querySelector('#backdrop').onclick=()=>document.body.classList.toggle('light');</script></html>'''
(OUT/'inspector.html').write_text(page,encoding='utf-8',newline='\n')
print(f'STASH_CITY_SOURCES {checks} checks passed; {OUT/"inspector.html"}')
