"""Validate and package immutable #334 source paintings; never rewrite images."""
import hashlib
import html
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'art/source/regional-dressing-v1'
OUT = ROOT / 'art/concepts/regional-dressing-v1'
data = json.loads((SOURCE / 'generation.json').read_text(encoding='utf-8'))
checks = 0
def check(ok, message):
    global checks
    checks += 1
    assert ok, message

check(len(data['assets']) == 9, 'Nine regional source paintings')
check(len({r['id'] for r in data['assets']}) == 9, 'Unique object IDs')
cards = []
for r in data['assets']:
    path = ROOT / r['source']
    check(hashlib.sha256(path.read_bytes()).hexdigest() == r['sha256'], 'Immutable source: ' + r['id'])
    im = Image.open(path)
    check(im.format == 'PNG' and im.mode == 'RGBA', 'RGBA PNG: ' + r['id'])
    check(list(im.size) == r['image_size'] and min(im.size) >= 1024, 'Source resolution: ' + r['id'])
    alpha = im.getchannel('A')
    check(alpha.getextrema()[0] == 0 and alpha.getextrema()[1] >= 250, 'True transparency and solid body: ' + r['id'])
    box = alpha.point(lambda a: 255 if a > 8 else 0).getbbox()
    check(list(box) == r['alpha_bbox_gt8'] and box[0] > 0 and box[1] > 0 and box[2] < im.width and box[3] < im.height, 'Uncropped silhouette: ' + r['id'])
    # Generated alpha has occasional 1/255 quantisation noise outside the
    # silhouette. Preserve the master; require effectively clear corners.
    check(all(alpha.getpixel(p) <= 3 for p in [(0,0),(im.width-1,0),(0,im.height-1),(im.width-1,im.height-1)]), 'Clear alpha corners: ' + r['id'])
    check(r['prompt'] and r['status'] == 'source_ready_for_conversion', 'Prompt and truthful stage: ' + r['id'])
    image = '../../source/regional-dressing-v1/' + path.name
    cards.append(f'''<article data-region="{html.escape(r['region'])}"><h2>{html.escape(r['name'])}</h2><p>{html.escape(r['region'])}</p><a href="{image}"><img src="{image}" alt="{html.escape(r['name'])} — original three-quarter source painting"></a><p>{html.escape(r['mount'])} mount · proposed envelope {r['size_m'][0]} × {r['size_m'][1]} × {r['size_m'][2]} m · proposed ceiling {r['budget']} triangles</p><p>Source ready · conversion and model review pending</p><details><summary>Exact generation prompt</summary><p>{html.escape(r['prompt'])}</p></details></article>''')
OUT.mkdir(parents=True, exist_ok=True)
(OUT / '.gdignore').touch()
page = '''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Regional dressing sources</title><style>body{max-width:1450px;margin:auto;padding:24px;background:#151c17;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font-family:Georgia;font-weight:400;color:#d2b37a}h2{margin:0}header{margin-bottom:24px}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr));gap:18px}article{background:#222c24;padding:18px;border:1px solid #746a4c}img{width:100%;height:300px;object-fit:contain;background:#303b32}a{color:#dbc18e}button,select{min-height:44px;padding:8px;font:inherit;color:inherit;background:#303b32;border:1px solid #847654}summary{cursor:pointer;min-height:44px}details p{font-size:14px;white-space:pre-wrap}body.light img{background:#c2bdad}[hidden]{display:none}</style><header><h1>Regional dressing · nine source paintings</h1><p>Hollows growth, Jail daily life and waterworks debris. Each source is one whole object in one three-quarter view with genuine transparency. These are source proposals for local 3D conversion; no model or live placement is delivered here.</p><p><a href="../../../docs/regional-dressing-sources.md">Conversion brief and library audit</a> · <a href="../../source/regional-dressing-v1/generation.json">Prompts, hashes and proposed sizes</a></p><label>Region <select id="region"><option value="">All regions</option><option>Fungal Hollows</option><option>Jail</option><option>Drowned Galleries / Black Reservoir</option></select></label> <button id="backdrop">Switch preview background</button></header><main>'''+''.join(cards)+'''</main><script>document.querySelector('#region').onchange=e=>document.querySelectorAll('article').forEach(a=>a.hidden=!!e.target.value&&a.dataset.region!==e.target.value);document.querySelector('#backdrop').onclick=()=>document.body.classList.toggle('light');</script></html>'''
(OUT / 'inspector.html').write_text(page, encoding='utf-8', newline='\n')
print(f'REGIONAL_SOURCES {checks} checks passed; gallery: {OUT / "inspector.html"}')
