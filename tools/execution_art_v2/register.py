"""Register this source-only delivery without changing existing object bindings."""
import json
from pathlib import Path
root = Path(__file__).resolve().parents[2]
source = 'art/source/jail-execution-sharp-v2/'
data = json.loads((root/source/'generation.json').read_text(encoding='utf-8'))
path = root/'tools/art_library/registry.json'
registry = json.loads(path.read_text(encoding='utf-8'))
prefix = 'jail.execution.sharp-v2.'
registry['concepts'] = [r for r in registry['concepts'] if not r['id'].startswith(prefix)]
for r in data['assets']:
    object_source = r['category'] in {'character','prop'}
    registry['concepts'].append({
        'id':prefix+r['id'], 'name':r['title']+' · source',
        'category':'enemies' if r['category']=='character' else 'props' if object_source else 'textures',
        'regions':['Jail','Execution Halls'] if r['category']=='character' else ['Execution Halls'],
        'status':'concept' if r['status']=='source_art_approved' else 'source', 'format':'Source painting' if object_source else 'Albedo candidate' if r['category']=='surface' else 'Alpha decal master',
        'scene':None, 'models':[], 'aliases':[], 'thumbnail':r['source'],
        'thumbnail_role':'2D source proposal; not a model render', 'source':r['source'],
        'review':'art/concepts/jail-execution-sharp-v2/inspector.html',
        'manifest':source+'generation.json',
        'approval':r.get('review_note', 'Owner requested sharper metal/blood-heavy direction; this new source awaits visual review.'),
        'action':'model_from_source' if object_source else 'keep_2d', 'priority':42,
        'notes':'#339 source-only artwork. '+('Coordinate one conversion/rigging pass with Claude using the approved source art.' if object_source else 'Texture/material review pending; wall/floor candidates are not certified seamless. No 3D reconstruction required.')+' See docs/jail-execution-sharp-art.md.'
    })
path.write_text(json.dumps(registry,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print('Registered 16 source records; existing bindings unchanged.')
