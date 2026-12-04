"""#348: retain original PNG bytes, validate source framing and build offline review."""
import argparse,hashlib,html,json,shutil
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'art/source/surveyors-builders-v1'
GALLERY=ROOT/'art/concepts/surveyors-builders-v1'
parser=argparse.ArgumentParser();parser.add_argument('--ingest',action='store_true');args=parser.parse_args()
manifest=SOURCE/'generation.json';data=json.loads(manifest.read_text(encoding='utf-8'))
checks=0
def check(ok,label):
    global checks
    checks+=1
    assert ok,label
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
check(len(data['assets'])==4,'four paintings')
check(len({a['id'] for a in data['assets']})==4,'unique IDs')
cards={'prop':[],'character':[]}
for a in data['assets']:
    path=ROOT/a['source']
    if args.ingest:
        generated=Path(a['generated_path'])
        if path.exists():check(sha(path)==sha(generated),'refuse overwrite '+a['id'])
        else:shutil.copyfile(generated,path)
        a['sha256']=sha(path)
        if a.get('reference'):a['reference_sha256']=sha(ROOT/a['reference'])
    check(sha(path)==a['sha256'],'immutable '+a['id'])
    im=Image.open(path)
    check(im.mode=='RGBA' and im.format=='PNG','RGBA PNG '+a['id'])
    check(min(im.size)>=1024,'full source resolution '+a['id'])
    alpha=im.getchannel('A');box=alpha.point(lambda x:255 if x>8 else 0).getbbox()
    check(alpha.getextrema()[0]==0 and alpha.getextrema()[1]>=250,'true alpha '+a['id'])
    check(box and box[0]>0 and box[1]>0 and box[2]<im.width and box[3]<im.height,'whole silhouette '+a['id'])
    check(all(alpha.getpixel(p)<=3 for p in [(0,0),(im.width-1,0),(0,im.height-1),(im.width-1,im.height-1)]),'transparent corners '+a['id'])
    if args.ingest:a.update(image_size=list(im.size),alpha_bbox_gt8=list(box))
    check(a['image_size']==list(im.size) and a['alpha_bbox_gt8']==list(box),'recorded bounds '+a['id'])
    check(bool(a['prompt']) and bool(a['handoff']),'prompt and handoff '+a['id'])
    if a.get('reference'):check(sha(ROOT/a['reference'])==a['reference_sha256'],'unchanged edit reference')
    src='../../source/surveyors-builders-v1/'+path.name
    cards[a['kind']].append('<article><h2>'+html.escape(a['name'])+'</h2><a href="'+src+'"><img src="'+src+'" alt="'+html.escape(a['name'])+'"></a><p>'+html.escape(a['handoff'])+'</p><details><summary>Exact prompt and provenance</summary><p>'+html.escape(a['prompt'])+'</p><code>'+a['sha256']+'</code></details></article>')
if args.ingest:manifest.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
GALLERY.mkdir(parents=True,exist_ok=True);(GALLERY/'.gdignore').touch();(SOURCE/'.gdignore').touch()
style='''*{box-sizing:border-box}body{max-width:1200px;margin:auto;padding:24px;background:#171d18;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;font-weight:400;color:#d2b37a}main{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:18px}article{min-width:0;padding:18px;background:#242c24;border:1px solid #746a4c}img{width:100%;height:500px;object-fit:contain;background:#323b32}.light img{background:#ded7c7}a{color:#dbc18e}button,summary{font:inherit;min-height:44px;cursor:pointer}button{padding:10px;background:#344034;color:inherit;border:1px solid #94865c}details p,code{font-size:14px;overflow-wrap:anywhere} @media(max-width:650px){main{grid-template-columns:1fr}img{height:430px}}'''
page='<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Surveyors’ climb, Hob and Wenna</title><style>'+style+'</style><header><h1>Surveyors’ climb · Hob and Wenna</h1><p>Four original source paintings, one whole three-quarter subject per transparent image. New appearances await owner review. No models, rigging, gate/escort rules or live bindings changed.</p><p><a href="../../../docs/surveyors-climb-and-builders.md">Conversion handoff</a> · <a href="../../source/surveyors-builders-v1/generation.json">Prompts and hashes</a></p><button id="backdrop">Dark / light preview</button></header><h1>Surveyors’ climb</h1><p>One shared rock-and-peg foundation, with the rope authored separately for the secured state. These perspective paintings are appearance references, not registered meshes.</p><main>'+''.join(cards['prop'])+'</main><h1>Hob and Wenna · builder appearance proposals</h1><p>Practical workers for the existing Rest Area escort. Clothing, ages and builds are visual proposals, not new backstory, class, equipment or personality definitions.</p><main>'+''.join(cards['character'])+'</main><script>document.querySelector("#backdrop").onclick=()=>document.body.classList.toggle("light");</script></html>'
(GALLERY/'inspector.html').write_text(page,encoding='utf-8')
print('SURVEYORS_BUILDERS',checks,'source checks passed')
