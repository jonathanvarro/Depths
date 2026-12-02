"""Copy/check #341's immutable source PNGs and build an offline review. No painting or models."""
import argparse, hashlib, html, json, shutil
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'art/source/story-props-3d-v1'
OUT=ROOT/'art/concepts/story-props-3d-v1'
manifest=SOURCE/'generation.json'
parser=argparse.ArgumentParser()
parser.add_argument('--ingest',action='store_true')
ingest=parser.parse_args().ingest
data=json.loads(manifest.read_text(encoding='utf-8'))
checks=0
def check(ok,msg):
    global checks
    checks+=1
    assert ok,msg
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def retain(p,q):
    q.parent.mkdir(parents=True,exist_ok=True)
    if q.exists():check(sha(p)==sha(q),'Refuse to overwrite master '+str(q))
    else:shutil.copyfile(p,q)
check(len(data['assets'])==2,'Exactly two source paintings')
cards=[]
for r in data['assets']:
    path=ROOT/r['source']
    if ingest:
        r['stage']='source_ready_for_conversion'
        if r.get('initial_generation'):
            initial=r['initial_generation']
            q=SOURCE/'iterations/wounded-keeper-seated-initial.png'
            retain(Path(initial['generated_path']),q)
            initial['source']=q.relative_to(ROOT).as_posix()
            initial['sha256']=sha(q)
            initial['reference_hashes']={p:sha(ROOT/p) for p in initial['references']}
        if r.get('framing_generation'):
            frame=r['framing_generation']
            retain(Path(frame['generated_path']),ROOT/frame['source'])
            frame['sha256']=sha(ROOT/frame['source'])
            frame['reference_hashes']={p:sha(ROOT/p) for p in frame['references']}
        retain(Path(r['generated_path']),path)
        r['sha256']=sha(path)
        r['reference_hashes']={p:sha(ROOT/p) for p in r['references']}
        if r.get('reference_images'):
            r['identity_reference_hashes']={p:sha(ROOT/p) for p in r['reference_images']}
    check(path.is_file() and sha(path)==r['sha256'],'Immutable original '+r['id'])
    im=Image.open(path)
    check(im.format=='PNG' and im.mode=='RGBA','RGBA PNG '+r['id'])
    check(min(im.size)>=1024,'1024px+ source '+r['id'])
    alpha=im.getchannel('A')
    box=alpha.point(lambda a:255 if a>8 else 0).getbbox()
    if ingest:r.update(image_size=list(im.size),alpha_bbox_gt8=list(box))
    check(r['image_size']==list(im.size),'Recorded dimensions '+r['id'])
    check(alpha.getextrema()[0]==0 and alpha.getextrema()[1]>=250,'True alpha and solid subject '+r['id'])
    check(r['alpha_bbox_gt8']==list(box) and box[0]>0 and box[1]>0 and box[2]<im.width and box[3]<im.height,'Uncropped alpha bounds '+r['id'])
    check(all(alpha.getpixel(p)<=3 for p in [(0,0),(im.width-1,0),(0,im.height-1),(im.width-1,im.height-1)]),'Clear corners '+r['id'])
    check(r['prompt'] and r['stage']=='source_ready_for_conversion','Exact prompt and source stage '+r['id'])
    for p,h in r['reference_hashes'].items():check(sha(ROOT/p)==h,'Reference unchanged '+p)
    if r.get('initial_generation'):
        initial=r['initial_generation']
        check(sha(ROOT/initial['source'])==initial['sha256'],'Initial generation unchanged')
        for p,h in initial['reference_hashes'].items():check(sha(ROOT/p)==h,'Initial reference unchanged '+p)
    for p,h in r.get('identity_reference_hashes',{}).items():check(sha(ROOT/p)==h,'Identity reference unchanged '+p)
    if r.get('framing_generation'):
        frame=r['framing_generation']
        check(sha(ROOT/frame['source'])==frame['sha256'],'Framing input unchanged '+r['id'])
        for p,h in frame['reference_hashes'].items():check(sha(ROOT/p)==h,'Framing reference unchanged '+p)
    image='../../source/story-props-3d-v1/'+path.name
    reference=''
    if r['id']=='wounded-keeper-seated':
        reference='<details><summary>Approved portrait identity reference</summary><img src="../../portraits/wounded-keeper-v1/map-reading/resting.png" alt="Approved keeper portrait" class="portrait"></details>'
    cards.append(f'<article><h2>{html.escape(r["title"])}</h2><a href="{image}"><img class="source" src="{image}" alt="{html.escape(r["title"])} — whole three-quarter 3D source"></a><p>3D-generation source only · conversion and model review next</p>{reference}<details><summary>Exact prompt and source hash</summary><p>{html.escape(r["prompt"])}</p><code>{r["sha256"]}</code></details></article>')
if ingest:manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
OUT.mkdir(parents=True,exist_ok=True)
(OUT/'.gdignore').touch()
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · story prop sources #341</title><style>
*{box-sizing:border-box}body{max-width:1300px;margin:auto;padding:24px;background:#151c17;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;color:#d2b37a;font-weight:400}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr));gap:18px}article{min-width:0;background:#222c24;border:1px solid #746a4c;padding:18px}img.source{width:100%;height:400px;object-fit:contain;background:#343d35}img.portrait{width:192px;height:192px;object-fit:contain;background:#343d35}body.light img{background:#ccc5b7}button,summary{min-height:44px;font:inherit;cursor:pointer}button{background:#303b32;color:inherit;border:1px solid #847654;padding:8px}a{color:#dbc18e}details p,code{font-size:14px;white-space:pre-wrap;overflow-wrap:anywhere}</style><header><h1>Story props · two 3D-generation sources</h1><p>Ancient floor water gate and seated wounded dark-elf keeper. One whole subject, three-quarter view and genuine transparent alpha per source. New paintings await owner visual review; Claude converts and binds.</p><p><a href="../../../docs/story-prop-sources.md">Conversion handoff</a> · <a href="../../source/story-props-3d-v1/generation.json">Prompts and provenance</a></p><button id="backdrop">Switch preview background</button></header><main>'''+''.join(cards)+'''</main><script>document.querySelector('#backdrop').onclick=()=>document.body.classList.toggle('light');</script></html>'''
(OUT/'inspector.html').write_text(page,encoding='utf-8',newline='\n')
print(f'STORY_PROP_SOURCES {checks} checks passed; {OUT/"inspector.html"}')
