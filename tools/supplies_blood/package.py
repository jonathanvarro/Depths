"""Immutable imagegen intake, existing icon export contract and icon-only wiring."""
import argparse, hashlib, html, json, re, shutil, sys
from pathlib import Path
sys.dont_write_bytecode = True
from PIL import Image
import numpy as np
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools/art'))
from build_field_kit_art import fitted
from build_regional_equipment_icons import validate_icon
SOURCE = ROOT / 'art/source/supplies-blood-v1'
ICONS = ROOT / 'art/items/supplies-v2'
TEXTURES = ROOT / 'art/textures/execution-blood-v1'
REVIEW = ROOT / 'art/concepts/supplies-blood-v1'
parser = argparse.ArgumentParser()
parser.add_argument('--ingest', action='store_true')
parser.add_argument('--wire', action='store_true')
args = parser.parse_args()
manifest = SOURCE / 'generation.json'
data = json.loads(manifest.read_text(encoding='utf-8'))
checks = 0
def check(ok, label):
    global checks
    checks += 1
    assert ok, label
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def nonvisual(text):
    return re.sub(r'(\[ext_resource type="Texture2D" path=")[^"]+(" id="icon"\])', r'\1<ICON>\2', text)
def save_json(path, value):
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
for folder in [SOURCE,ICONS,ICONS/'compact64',TEXTURES,REVIEW]: folder.mkdir(parents=True, exist_ok=True)
(SOURCE/'.gdignore').touch(); (REVIEW/'.gdignore').touch()
cards=[];surfaces=[];catalog=[]
check(len(data['assets']) == 5, 'three items plus two surfaces')
for asset in data['assets']:
    path = ROOT / asset['source']
    if args.ingest:
        generated=Path(asset['generated_path'])
        if path.exists(): check(sha(path)==sha(generated),'refuse master overwrite')
        else: shutil.copyfile(generated,path)
        asset['sha256']=sha(path)
        if asset.get('reference'): asset['reference_sha256']=sha(ROOT/asset['reference'])
    check(sha(path)==asset['sha256'],'immutable '+asset['id'])
    if asset.get('reference'): check(sha(ROOT/asset['reference'])==asset['reference_sha256'],'original source retained')
    raw=Image.open(path); raw.load()
    check(min(raw.size)>=1024,'master resolution')
    asset['image_size']=list(raw.size)
    if asset['kind']=='item':
        check(raw.mode=='RGBA','item alpha')
        alpha=raw.getchannel('A');box=alpha.point(lambda a:255 if a>8 else 0).getbbox()
        check(alpha.getextrema()[0]==0 and alpha.getextrema()[1]>=250,'real alpha')
        check(box[0]>0 and box[1]>0 and box[2]<raw.width and box[3]<raw.height,'whole object')
        transforms={}
        for size in [128,64]:
            icon,transform=fitted(raw,size,64); validate_icon(icon,size)
            output=ICONS/(asset['id']+'.png') if size==128 else ICONS/'compact64'/(asset['id']+'.png')
            icon.save(output);transforms[str(size)]=transform
            check(icon.size==(size,size),'fitted icon '+str(size))
        resource=ROOT/asset['resource'];text=resource.read_text(encoding='utf-8')
        baseline=hashlib.sha256(nonvisual(text).encode()).hexdigest()
        if args.ingest:
            asset.setdefault('nonvisual_sha256',baseline)
            asset.setdefault('previous_icon',re.search(r'\[ext_resource type="Texture2D" path="([^"]+)" id="icon"\]',text)[1])
        check(baseline==asset['nonvisual_sha256'],'all resource fields preserved')
        uri='res://'+(ICONS/(asset['id']+'.png')).relative_to(ROOT).as_posix()
        if args.wire:
            text,count=re.subn(r'(\[ext_resource type="Texture2D" path=")[^"]+(" id="icon"\])',lambda m:m[1]+uri+m[2],text)
            check(count==1,'one icon field only')
            check(hashlib.sha256(nonvisual(text).encode()).hexdigest()==asset['nonvisual_sha256'],'icon-only mutation')
            resource.write_text(text,encoding='utf-8',newline='\n')
        row={**asset,'icon':uri,'compact_icon':'res://'+(ICONS/'compact64'/(asset['id']+'.png')).relative_to(ROOT).as_posix(),'transforms':transforms}
        catalog.append(row)
        images=''.join('<figure><img width="'+str(s)+'" height="'+str(s)+'" src="../../items/supplies-v2/'+('compact64/' if s<=64 else '')+asset['id']+'.png" alt="'+html.escape(asset['name'])+'"><figcaption>'+str(s)+'px</figcaption></figure>' for s in [128,64,32])
        cards.append('<article><h2>'+asset['name']+'</h2><div class="icons">'+images+'</div><details><summary>Master painting and exact prompt</summary><img class="master" src="../../source/supplies-blood-v1/'+path.name+'"><p>'+html.escape(asset['prompt'])+'</p></details></article>')
    else:
        check(raw.mode in ['RGB','RGBA'] and raw.width==raw.height,'square surface')
        if raw.mode=='RGBA': check(raw.getchannel('A').getextrema()==(255,255),'opaque surface')
        # Conventional resolution export only; artwork/seam repair is not painted here.
        tex=raw.convert('RGB').resize((512,512),Image.Resampling.LANCZOS)
        tex.save(TEXTURES/(asset['id']+'.png'))
        pixels=np.asarray(tex).astype(float)
        asset['raw_edge_mae_512']={'left_right':float(np.abs(pixels[:,0]-pixels[:,-1]).mean()),'top_bottom':float(np.abs(pixels[0]-pixels[-1]).mean())}
        surfaces.append('<article><h2>'+asset['name']+'</h2><p>Raw painting: boundary mismatch remains. Use the supplied periodic material, not plain repeat.</p><div class="repeat" style="background-image:url(../../textures/execution-blood-v1/'+asset['id']+'.png)"></div><p>Native periodic-material capture:</p><img class="material" src="'+asset['id']+'-repeat.png" alt="Native repeat check (run native harness to produce)"><details><summary>Exact edit prompt</summary><p>'+html.escape(asset['prompt'])+'</p></details></article>')
save_json(manifest,data);save_json(ICONS/'catalog.json',{'items':catalog,'contract':'128 and direct64, 64 colours maximum, hard alpha, 8/4px padding. Nonvisual resources byte-normalized hash retained.'})
style='''*{box-sizing:border-box}body{max-width:1400px;margin:auto;padding:22px;background:#171d18;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;font-weight:400;color:#d2b37a}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,350px),1fr));gap:18px}article{min-width:0;padding:18px;border:1px solid #746a4c;background:#242c24}.icons{display:flex;gap:12px;align-items:center;min-height:160px}figure{margin:0}figcaption{font-size:14px}.icons img{image-rendering:pixelated}.master{width:100%;height:330px;object-fit:contain}.paper article{background:#b4a78c}.repeat{width:100%;height:380px;background-size:33.333% 33.333%}.material{width:100%;height:auto}summary,button{min-height:44px;font:inherit;cursor:pointer}button{padding:10px;background:#344034;color:inherit;border:1px solid #94865c}details p{overflow-wrap:anywhere}a{color:#dbc18e}'''
page='<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · supplies and blood surfaces</title><style>'+style+'</style><h1>Three playable supplies</h1><p>Dedicated images only; item rules unchanged. New paintings await owner visual review.</p><button id="backdrop">Dark / parchment</button><main>'+''.join(cards)+'</main><h1>Execution Halls blood surfaces</h1><p>Earlier approved masters retained. New edits plus an opaque periodic material, separate from the held arena composition. Four filtered samples per fragment; no runtime binding.</p><main>'+''.join(surfaces)+'</main><h1>Actual phone UI</h1><main>'+''.join('<article><h2>'+name+'</h2><img class="material" src="'+file+'" alt="'+name+'"></article>' for name,file in [('Pack','pack-climbing_spike-844.png'),('Merchant','merchant-bottled_echo-844.png'),('Loot','loot-gravewax-844.png')])+'<article><h2>Lit material corner</h2><img class="material" src="lit-material-corner.png" alt="Native Mobile material preview"></article></main><p><a href="../../../docs/supplies-and-execution-blood-art.md">Handoff and checks</a> · <a href="../../source/supplies-blood-v1/generation.json">Built-in imagegen prompts, hashes and lineage</a></p><script>document.querySelector("#backdrop").onclick=()=>document.body.classList.toggle("paper");</script></html>'
(REVIEW/'inspector.html').write_text(page,encoding='utf-8')
print('SUPPLIES_BLOOD',checks,'checks passed')
