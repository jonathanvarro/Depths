"""#325: five source-faithful icon exports and an explicit icon-only binding step."""
import argparse
import hashlib
import html
import json
from pathlib import Path
import shutil
import sys
sys.dont_write_bytecode=True
from PIL import Image
from build_field_kit_art import fitted
from build_regional_equipment_icons import validate_icon

ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'art/source/area-equipment-v1'
OUT=ROOT/'art/items/area-equipment-v1'
REVIEW=ROOT/'art/concepts/area-equipment-v1'


def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()


def bind(path,mapping):
    """Refuse missing bases instead of inventing/copying another author's gear."""
    data=json.loads(path.read_text(encoding='utf-8-sig'))
    rows={b['id']:b for b in data['bases']}
    missing=set(mapping)-rows.keys()
    if missing:raise ValueError('Gear definitions not committed/present here: '+', '.join(sorted(missing)))
    before=json.loads(json.dumps(data))
    for ident,uri in mapping.items():rows[ident]['icon']=uri
    for a,b in zip(before['bases'],data['bases']):
        if a['id'] in mapping:
            assert {k:v for k,v in a.items() if k!='icon'}=={k:v for k,v in b.items() if k!='icon'}
        else:assert a==b
    assert {k:v for k,v in before.items() if k!='bases'}=={k:v for k,v in data.items() if k!='bases'}
    # Surgical insertion preserves unrelated source formatting (writes canonical LF).
    text=path.read_text(encoding='utf-8-sig');original=text
    import re
    for ident,uri in mapping.items():
        pattern=r'("id"\s*:\s*"'+re.escape(ident)+r'"\s*,)(.*?)(?=\n\s*\{\s*\n\s*"id"|\Z)'
        hit=re.search(pattern,text,re.S)
        assert hit,ident
        start=hit.end(1)
        # These five new bases initially have no icon. Existing same icon is idempotent.
        row=next(b for b in before['bases'] if b['id']==ident)
        if row.get('icon')==uri:continue
        if 'icon' in row:
            segment=text[hit.start():hit.end()]
            segment=re.sub(r'("icon"\s*:\s*")[^"]+("\s*)',lambda m:m[1]+uri+m[2],segment,count=1)
            text=text[:hit.start()]+segment+text[hit.end():]
        else:
            text=text[:start]+'\n   "icon": "'+uri+'",'+text[start:]
    assert json.loads(text)==data
    if text!=original:path.write_text(text,encoding='utf-8',newline='\n')
    return {'path':str(path),'count':len(mapping),'nonvisual_fields_unchanged':True,'before_sha256':hashlib.sha256(original.encode()).hexdigest(),'after_sha256':sha(path)}


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--wire',type=Path);args=parser.parse_args()
    for p in [SOURCE,OUT,OUT/'compact64',REVIEW]:p.mkdir(parents=True,exist_ok=True)
    (SOURCE/'.gdignore').touch();(REVIEW/'.gdignore').touch()
    data=json.loads((SOURCE/'generation.json').read_text(encoding='utf-8-sig'))
    rows=[];cards=[]
    for asset in data['assets']:
        ident=asset['id'];path=SOURCE/asset['file']
        if not path.exists():shutil.copy2(asset['generated_source'],path)
        # Retained masters are sufficient for a clean checkout; original service
        # paths are provenance only once their immutable hashes are recorded.
        digest=sha(path)
        assert digest==asset.get('sha256',digest),ident+' source changed'
        asset['sha256']=digest
        reference_digest=sha(ROOT/asset['ref'])
        assert reference_digest==asset.get('reference_sha256',reference_digest),ident+' reference changed'
        asset['reference_sha256']=reference_digest
        if asset.get('initial_source') and Path(asset['initial_source']).exists():
            initial_digest=sha(Path(asset['initial_source']))
            assert initial_digest==asset.get('initial_sha256',initial_digest)
            asset['initial_sha256']=initial_digest
        raw=Image.open(path).convert('RGBA');raw.load()
        assert raw.getchannel('A').getextrema()[0]==0
        asset['width'],asset['height']=raw.size
        transforms={}
        for size in [128,64]:
            icon,transform=fitted(raw,size,64);validate_icon(icon,size)
            target=OUT/(ident+'.png') if size==128 else OUT/'compact64'/(ident+'.png')
            icon.save(target);transforms[str(size)]=transform
        row={'id':ident,'name':asset['name'],'icon':'res://'+(OUT/(ident+'.png')).relative_to(ROOT).as_posix(),'compact_icon':'res://'+(OUT/'compact64'/(ident+'.png')).relative_to(ROOT).as_posix(),'source':path.relative_to(ROOT).as_posix(),'source_sha256':asset['sha256'],'icon_sha256':sha(OUT/(ident+'.png')),'compact_sha256':sha(OUT/'compact64'/(ident+'.png')),'transform':transforms}
        rows.append(row)
        pictures=''.join(f'<figure><img width="{size}" height="{size}" src="../../../art/items/area-equipment-v1/'+('compact64/' if size==64 else '')+ident+f'.png" alt="{html.escape(asset["name"])}"><figcaption>{size}px</figcaption></figure>' for size in [128,64,32])
        cards.append(f'<article><h2>{html.escape(asset["name"])}</h2><div class="icons">'+pictures+f'</div><details><summary>Full source drawing</summary><img class="master" src="../../source/area-equipment-v1/{asset["file"]}" alt="Preserved source"></details></article>')
    mapping={r['id']:r['icon'] for r in rows}
    catalog={'issue':325,'items':rows,'pipeline':'Immutable built-in imagegen master -> alpha>=128 bounds -> fitted source reduction (not upscaling compact output) -> 128/64 hard alpha, <=64 colours, 8/4px padding; transparent RGB zero.','bindings':'Explicit icon fields only via tools/art/build_area_equipment.py --wire <bases.json>; refuses missing bases. No gameplay changes.','binding_map':mapping}
    for path,value in [(SOURCE/'generation.json',data),(OUT/'catalog.json',catalog),(OUT/'bindings.json',mapping)]:path.write_text(json.dumps(value,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    if args.wire:print('ICON_ONLY_BINDINGS',json.dumps(bind(args.wire.resolve(),mapping)))
    page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Five area equipment icons</title>
<style>:root{color-scheme:dark}*{box-sizing:border-box}body{background:#141a17;color:#e2d9c1;font:17px/1.5 system-ui,sans-serif;max-width:1200px;margin:auto;padding:22px}h1,h2{font-family:Georgia,serif;font-weight:400;color:#d4b77b}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,350px),1fr));gap:20px}article{background:var(--panel,#252b23);border:1px solid #826f47;padding:18px}.icons{display:flex;gap:15px;align-items:center;min-height:160px}figure{margin:0}figcaption{font-size:14px}img{object-fit:contain;image-rendering:pixelated}.master{max-width:100%;height:auto;image-rendering:auto}button{padding:12px 16px;background:#292d23;color:#e2d9c1;border:1px solid #a08b5f;cursor:pointer;margin:4px}body.paper{--panel:#c9b992}body.grey img{filter:grayscale(1)}body.silhouette img{filter:brightness(0) invert(.85)}summary{padding:12px 0;cursor:pointer}a{color:#d4b77b}</style>
<h1>Five regional equipment pieces</h1><p>Production icons from original transparent drawings. Native 128px, direct 64px and 32px display comparison. Existing templates and unrelated art remain unchanged.</p><p><button onclick="document.body.classList.toggle('paper')">Dark / parchment</button><button onclick="document.body.classList.toggle('grey')">Colour / greyscale</button><button onclick="document.body.classList.toggle('silhouette')">Silhouette</button></p><main>'''+''.join(cards)+'''</main><p><a href="../../../docs/area-equipment-art.md">Contracts and integration handoff</a> · <a href="../../source/area-equipment-v1/generation.json">Built-in imagegen prompts and hashes</a></p></html>'''
    (REVIEW/'inspector.html').write_text(page,encoding='utf-8')
    print('AREA EQUIPMENT: five masters preserved, ten fitted exports validated; no existing data changed unless --wire was explicit.')


if __name__=='__main__':main()
