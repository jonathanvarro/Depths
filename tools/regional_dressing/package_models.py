"""Package native evidence; never edits source paintings or model captures."""
import json,html,os
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
OUT=Path('E:/GitHub/Depths/build/local-regional-production-v1')
model=json.loads((OUT/'native/validation.json').read_text());live=json.loads((OUT/'live/validation.json').read_text())
for folder,report in [('native',model),('live',live)]:
 launch=json.loads((OUT/folder/'launch.json').read_text())
 assert not report['failures'] and launch['exit_code']==0 and not launch['test_was_foreground'] and not launch['timed_out']
 for name in report['captures']:assert (OUT/folder/name).is_file()
rows=json.loads((ROOT/'art/dressing/regional-production-v1/catalog.json').read_text())['assets']
cards=[]
for r in rows:
 ident=r['id'];buttons=''.join(f'<button data-image="native/{ident}-{suffix}.png">{label}</button>' for label,suffix in [('Front','view-0'),('Rear','view-1'),('Side','view-2'),('Overhead','top'),('Phone','phone')])
 source=Path(os.path.relpath(ROOT/r['source'],OUT)).as_posix()
 cards.append(f'<article><h2>{html.escape(ident.replace("-"," ").title())}</h2><img src="native/{ident}-view-0.png" alt="Native model"><p>{r["triangles"]} triangles · {r["draws"]} opaque surfaces · {r["mount"]} mount</p><div>{buttons}<button data-image="{source}">Source</button></div></article>')
shots=''.join(f'<a href="live/{name}"><img loading="lazy" src="live/{name}" alt="{name}"></a>' for name in live['captures'])
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Regional 3D dressing</title><style>body{max-width:1450px;margin:auto;padding:24px;background:#151c17;color:#e4dac3;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;font-weight:400;color:#d7ba80}main,.live{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,380px),1fr));gap:20px}article{padding:18px;border:1px solid #766c4c;background:#232d24}img{width:100%;height:auto}button{min-height:44px;padding:9px;color:inherit;background:#374031;border:1px solid #83734f;cursor:pointer;font:inherit}a{color:#d7ba80}</style><h1>Regional dressing · Hollows, Jail, waterworks</h1><p>Nine original source paintings → local shape foundations → cleaned opaque 3D props and sparse seeded live dressing. Source masters, raw outputs and editable Blender masters retained. Physical iPhone performance and owner style/play review remain.</p><p>'''+str(model['checks'])+' native model checks / '+str(len(model['captures']))+' captures; '+str(live['checks'])+' live/placement/save checks / '+str(len(live['captures']))+''' captures; zero failures. <a href="native/validation.json">Model report</a> · <a href="live/validation.json">Live report</a></p><main>'''+''.join(cards)+'''</main><h2>Actual regional placement</h2><div class="live">'''+shots+'''</div><script>document.addEventListener('click',e=>{if(e.target.dataset.image)e.target.closest('article').querySelector('img').src=e.target.dataset.image});</script></html>'''
(OUT/'inspector.html').write_text(page,encoding='utf-8',newline='\n')
table=['# Regional 3D dressing (#336)','', 'Original single-object paintings → local TripoSG shape → cleaned opaque static models.','', '| Model | Mount | Triangles | Surfaces |','| --- | --- | ---: | ---: |']
for r in rows:table.append(f'| {r["id"]} | {r["mount"]} | {r["triangles"]} | {r["draws"]} |')
table+=['','Catalog/provenance record actual bounds and source/raw/final hashes. Floor y=0; ceiling lobe top attachment y=0, body negative y. +Z front. Physical UVs/opaque vertex colours and shared materials; no lights, collision, animation or idle processing.','', 'Read `docs/regional-dressing-production.md`. Local raw outputs, Blender masters and actual native review: `build/local-regional-production-v1/inspector.html`. Physical iPhone and owner review remain.','']
(ROOT/'art/dressing/regional-production-v1/README.md').write_text('\n'.join(table),encoding='utf-8',newline='\n')
print('Packaged nine regional models and native/live evidence.')
