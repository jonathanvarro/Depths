"""Register #343 sources without changing any current scene/gameplay binding."""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
path=ROOT/'tools/art_library/registry.json'
d=json.loads(path.read_text(encoding='utf-8'))
source='art/source/stash-city-v1/'
stash=next(r for r in d['objects'] if r['id']=='prop.goblin-stash')
stash.update(source=source+'goblin-stash-closed.png',thumbnail=source+'goblin-stash-closed.png',
             thumbnail_role='Repainted source proposal, not a model render',action='model_from_source',
             notes='#343 supplies simplified closed and searched references. Reuse one cairn/post/cache foundation and author bag states; paintings are not registered geometry. Current scene and existing raw TripoSG trial remain unchanged. See docs/stash-city-source-art.md.')
prefix='city.structure.source.'
d['concepts']=[r for r in d['concepts'] if not r['id'].startswith(prefix)]
for r in json.loads((ROOT/source/'generation.json').read_text(encoding='utf-8'))['assets']:
    if r['category']!='city':continue
    d['concepts'].append({
      'id':prefix+r['id'],'name':r['name'],'category':'props','regions':['Buried City'],
      'status':'source','format':'Source painting','scene':None,'models':[],'aliases':[],
      'source':r['source'],'thumbnail':r['source'],'thumbnail_role':'New three-quarter source proposal, not a model render',
      'review':'art/concepts/stash-city-v1/inspector.html','manifest':source+'generation.json',
      'approval':'Source requested; new artwork/model review remains. Proposed dimensions are not measured.',
      'action':'model_from_source','priority':44,
      'notes':'#343 source only. Claude coordinates conversion/fitting; frame/leaf/step must share a production aperture. No live binding or game rule. See docs/stash-city-source-art.md.'
    })
path.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print('Registered stash repaint and six City sources. Runtime scene bindings untouched.')
