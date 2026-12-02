"""Preserve cleaner sources; package #343's six ruined siblings without editing PNGs."""
import argparse,hashlib,html,json,shutil
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'art/source/city-ruined-v2'
OUT=ROOT/'art/concepts/city-ruined-v2'
manifest=SOURCE/'generation.json'
parser=argparse.ArgumentParser();parser.add_argument('--ingest',action='store_true')
ingest=parser.parse_args().ingest
data=json.loads(manifest.read_text(encoding='utf-8'))
earlier=json.loads((ROOT/'art/source/stash-city-v1/generation.json').read_text(encoding='utf-8'))
checks=0
def check(ok,msg):
    global checks
    checks+=1
    assert ok,msg
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
check(len(data['assets'])==6,'Six ruined siblings')
check(len({r['id'] for r in data['assets']})==6,'Unique source IDs')
for old in earlier['assets']:
    check(sha(ROOT/old['source'])==old['sha256'],'Cleaner original unchanged '+old['id'])
cards=[]
for r in data['assets']:
    path=ROOT/r['source']
    if ingest:
        path.parent.mkdir(parents=True,exist_ok=True)
        if path.exists():check(sha(path)==sha(Path(r['generated_path'])),'No master overwrite '+r['id'])
        else:shutil.copyfile(r['generated_path'],path)
        r['sha256']=sha(path)
        r['reference_hashes']={p:sha(ROOT/p) for p in r['references']}
        r['stage']='source_ready_for_review_and_conversion'
    check(sha(path)==r['sha256'],'Immutable ruined PNG '+r['id'])
    im=Image.open(path)
    check(im.format=='PNG' and im.mode=='RGBA','RGBA PNG '+r['id'])
    check(min(im.size)>=1024,'Source resolution '+r['id'])
    alpha=im.getchannel('A')
    box=alpha.point(lambda a:255 if a>8 else 0).getbbox()
    if ingest:r.update(image_size=list(im.size),alpha_bbox_gt8=list(box))
    check(r['image_size']==list(im.size),'Recorded dimensions '+r['id'])
    check(alpha.getextrema()[0]==0 and alpha.getextrema()[1]>=250,'True alpha '+r['id'])
    check(r['alpha_bbox_gt8']==list(box) and box[0]>0 and box[1]>0 and box[2]<im.width and box[3]<im.height,'Uncropped silhouette '+r['id'])
    check(all(alpha.getpixel(p)<=3 for p in [(0,0),(im.width-1,0),(0,im.height-1),(im.width-1,im.height-1)]),'Clear corners '+r['id'])
    check(r['prompt'] and r['stage']=='source_ready_for_review_and_conversion','Exact prompt/source stage '+r['id'])
    for p,h in r['reference_hashes'].items():check(sha(ROOT/p)==h,'Cleaner edit reference unchanged '+p)
    if r['original_id']=='city-doorway-frame':check(alpha.getpixel((im.width//2,im.height//2))<=3,'Open doorway alpha')
    new='../../source/city-ruined-v2/'+path.name
    old='../../source/stash-city-v1/'+Path(r['references'][0]).name
    cards.append(f'<article><h2>{html.escape(r["name"])}</h2><figure><a href="{new}"><img class="ruined" src="{new}" alt="{html.escape(r["name"])} — ruined source"></a><figcaption>Ruined / partly buried · new source proposal</figcaption></figure><figure class="original"><a href="{old}"><img src="{old}" alt="Retained cleaner {html.escape(r["original_id"])}"></a><figcaption>Cleaner original · retained unchanged for possible later reuse</figcaption></figure><details><summary>Exact prompt and provenance</summary><p>{html.escape(r["prompt"])}</p><code>{r["sha256"]}</code></details></article>')
if ingest:manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
OUT.mkdir(parents=True,exist_ok=True);(OUT/'.gdignore').touch()
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · ruined Buried City siblings</title><style>
*{box-sizing:border-box}body{max-width:1450px;margin:auto;padding:24px;background:#171d18;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;font-weight:400;color:#d2b37a}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr));gap:18px}article{min-width:0;background:#232b24;border:1px solid #746a4c;padding:18px}figure{margin:0 0 16px}img{width:100%;height:330px;object-fit:contain;background:#343d35}body.light img{background:#cdc6b8}figcaption{font-size:14px}.original{display:none}.compare .original{display:block}a{color:#dbc18e}button,summary{font:inherit;min-height:44px;cursor:pointer}button{padding:8px;color:inherit;background:#303b32;border:1px solid #847654}details p,code{font-size:14px;white-space:pre-wrap;overflow-wrap:anywhere}</style><header><h1>Buried City · ruined and partly buried</h1><p>Six damaged siblings: missing mass, collapse, rot, worn carving and compacted sediment. All six cleaner originals and both stash paintings remain unchanged. Cleaner variants are retained for possible later-story reuse; no specific story placement is assigned.</p><p><a href="../../../docs/city-ruined-variants.md">Conversion handoff</a> · <a href="../../source/city-ruined-v2/generation.json">Prompts and hashes</a> · <a href="../stash-city-v1/inspector.html">Original eight-painting gallery</a></p><button id="compare">Compare cleaner originals</button> <button id="backdrop">Switch preview background</button></header><main>'''+''.join(cards)+'''</main><script>document.querySelector('#compare').onclick=()=>document.body.classList.toggle('compare');document.querySelector('#backdrop').onclick=()=>document.body.classList.toggle('light');</script></html>'''
(OUT/'inspector.html').write_text(page,encoding='utf-8',newline='\n')
print(f'CITY_RUINED_SOURCES {checks} checks passed; {OUT/"inspector.html"}')
