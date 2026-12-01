"""Package actual native captures, source links and provenance without artwork edits."""
import hashlib,html,json,os
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
OUT=Path('E:/GitHub/Depths/build/local-static-dressing-v1')
native=OUT/'native';report=json.loads((native/'validation.json').read_text())
launch=json.loads((native/'launch.json').read_text())
assert not report['failures'] and launch['exit_code']==0 and not launch['timed_out'] and not launch['test_was_foreground']
catalogue=json.loads((ROOT/'art/dressing/static-variety-v1/catalog.json').read_text())
def link(path):return Path(os.path.relpath(path,OUT)).as_posix()
cards=[]
for row in catalogue['assets']:
    ident=row['id'];source=ROOT/row['source']
    assert hashlib.sha256(source.read_bytes()).hexdigest()==row['source_sha256']
    choices=[('Three-quarter',f'native/{ident}-view-0.png'),('Rear',f'native/{ident}-view-1.png'),('Side',f'native/{ident}-view-2.png'),('Phone',f'native/{ident}-phone.png'),('Source',link(source))]
    buttons=''.join('<button data-image="'+html.escape(p,quote=True)+'">'+name+'</button>' for name,p in choices)
    cards.append(f'<article><h2>{html.escape(ident.replace("-"," ").title())}</h2><img src="native/{ident}-view-0.png" alt="Native model"><p>{row["triangles"]} triangles · {row["draws"]} shared surfaces</p><div>{buttons}</div></article>')
live=''.join(f'<a href="native/{file}"><img loading="lazy" src="native/{file}" alt="{html.escape(file)}"></a>' for file in report['captures'] if file.startswith('live-'))
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Static dressing production</title><style>body{margin:auto;max-width:1450px;padding:24px;background:#121a15;color:#e4dbc5;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;font-weight:400;color:#d7b77e}main,.live{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,380px),1fr));gap:20px}article{padding:16px;border:1px solid #716947;background:#212b23}img{width:100%;height:auto}button{padding:10px;min-height:44px;border:1px solid #8c7953;background:#343a2b;color:#e4dbc5;font:inherit;cursor:pointer}a{color:#d7b77e}</style><h1>Static dressing · nine production props</h1><p>Original one-object source paintings, local TripoSG foundations, fitted opaque meshes and sparse seeded live placement. Source masters and both raw mask trials are retained; editable Blender masters are in masters/.</p><p>'''+str(report['checks'])+' native checks / '+str(len(report['captures']))+''' captures, zero failures. Physical iPhone review remains. <a href="native/validation.json">Validation</a> · <a href="native/launch.json">Private desktop</a> · <a href="'''+link(ROOT/'docs/static-dressing-variety.md')+'''">Production notes</a></p><img src="native/overview.png" alt="Nine native models"><main>'''+''.join(cards)+'''</main><h2>Actual game placement</h2><div class="live">'''+live+'''</div><script>document.addEventListener('click',e=>{if(e.target.dataset.image)e.target.closest('article').querySelector('img').src=e.target.dataset.image});</script></html>'''
(OUT/'inspector.html').write_text(page,encoding='utf-8')
for p in report['captures']:assert (native/p).is_file(),p
print('Packaged native gallery:',OUT/'inspector.html')
