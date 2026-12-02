"""Retain built-in paintings unchanged, validate source alpha and build offline review."""
import argparse, hashlib, html, json, shutil
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'art/source/regional-architecture-v1'
GALLERY = ROOT / 'art/concepts/regional-architecture-v1'
parser = argparse.ArgumentParser()
parser.add_argument('--ingest', action='store_true')
args = parser.parse_args()
manifest = SOURCE / 'generation.json'
data = json.loads(manifest.read_text(encoding='utf-8-sig'))
checks = 0

def check(ok, label):
    global checks
    checks += 1
    assert ok, label

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

check(len(data['assets']) == 3, 'three distinct architectural sources')
check(len({a['id'] for a in data['assets']}) == 3, 'unique IDs')
cards = []
for asset in data['assets']:
    source = ROOT / asset['source']
    if args.ingest:
        generated = Path(asset['generated_path'])
        if source.exists():
            check(sha(source) == sha(generated), 'refuse overwrite ' + asset['id'])
        else:
            shutil.copyfile(generated, source)
        asset['sha256'] = sha(source)
        if asset.get('history'):
            for trial in asset['history']:
                trial['sha256'] = sha(Path(trial['generated_path']))
                retained = SOURCE / (asset['id'] + '-framing-trial.png')
                if not retained.exists():
                    shutil.copyfile(trial['generated_path'], retained)
                trial['retained_source'] = retained.relative_to(ROOT).as_posix()
    check(sha(source) == asset['sha256'], 'immutable master ' + asset['id'])
    image = Image.open(source)
    check(image.mode == 'RGBA' and image.format == 'PNG', 'RGBA PNG')
    check(min(image.size) >= 1024, 'full source resolution')
    alpha = image.getchannel('A')
    box = alpha.point(lambda a: 255 if a > 8 else 0).getbbox()
    check(alpha.getextrema()[0] == 0 and alpha.getextrema()[1] >= 250, 'transparent outside / opaque subject')
    check(box and box[0] > 20 and box[1] > 20 and box[2] < image.width - 20 and box[3] < image.height - 20, 'whole silhouette with margin')
    check(all(alpha.getpixel(p) <= 3 for p in [(0,0),(image.width-1,0),(0,image.height-1),(image.width-1,image.height-1)]), 'transparent corners')
    if args.ingest:
        asset.update(image_size=list(image.size), alpha_bbox_gt8=list(box))
    check(asset['image_size'] == list(image.size) and asset['alpha_bbox_gt8'] == list(box), 'recorded dimensions/bounds')
    check(bool(asset['prompt']) and bool(asset['handoff']), 'prompt and handoff')
    for trial in asset.get('history', []):
        check(sha(ROOT / trial['retained_source']) == trial['sha256'], 'retained framing trial unchanged')
    src = '../../source/regional-architecture-v1/' + source.name
    cards.append('<article><h2>' + html.escape(asset['name']) + '</h2><p>' + html.escape(asset['region']) + '</p><a href="' + src + '"><img src="' + src + '" alt="' + html.escape(asset['name']) + '"></a><p>' + html.escape(asset['handoff']) + '</p><details><summary>Exact prompt and SHA-256</summary><p>' + html.escape(asset['prompt']) + '</p><code>' + asset['sha256'] + '</code></details></article>')
if args.ingest:
    manifest.write_text(json.dumps(data, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
GALLERY.mkdir(parents=True, exist_ok=True)
(SOURCE / '.gdignore').touch()
(GALLERY / '.gdignore').touch()
page = '''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths — regional architectural sources</title><style>
*{box-sizing:border-box}body{max-width:1450px;margin:auto;padding:24px;background:#171d18;color:#e6dcc6;font:17px/1.5 system-ui}h1,h2{font:normal 30px Georgia;color:#d2b37a}h2{font-size:25px}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr));gap:18px}article{min-width:0;background:#232b24;border:1px solid #746a4c;padding:18px}img{width:100%;height:320px;object-fit:contain;background:#343d35}body.light img{background:#e4ddcd}a{color:#dbc18e}button,summary{font:inherit;min-height:44px;cursor:pointer}button{padding:8px;color:inherit;background:#303b32;border:1px solid #847654}details p,code{font-size:14px;white-space:pre-wrap;overflow-wrap:anywhere}</style><header><h1>Regional architectural sources</h1><p>Three original built-in imagegen paintings: ruined City roof, corroded waterworks valve and blocked culvert. All three selected 2D paintings approved by the owner on 2026-12-01. Coordinated Claude conversion remains; the unselected valve trial is not approved. No models, placements, gameplay or equipment definitions.</p><p><a href="../../../docs/regional-architecture-sources.md">Production handoff</a> · <a href="../../source/regional-architecture-v1/generation.json">Prompts and provenance</a></p><button id="backdrop">Switch preview background</button></header><main>'''
page += ''.join(cards) + '''</main><script>document.querySelector('#backdrop').onclick=()=>document.body.classList.toggle('light');</script></html>'''
(GALLERY / 'inspector.html').write_text(page, encoding='utf-8', newline='\n')
print(f'REGIONAL_ARCHITECTURE {checks} source checks passed')
