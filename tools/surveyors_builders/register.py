"""#348 source-only catalogue rows, with no runtime aliases or named cast bindings."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[2]
manifest='art/source/surveyors-builders-v1/generation.json'
data=json.loads((root/manifest).read_text(encoding='utf-8'))
path=root/'tools/art_library/registry.json';registry=json.loads(path.read_text(encoding='utf-8'))
for a in data['assets']:
    record={'id':'surveyors-builders.source.'+a['id'],'name':a['name'],
        'category':'props' if a['kind']=='prop' else 'characters',
        'regions':['Cavern'] if a['kind']=='prop' else ['Camp','Rest Area'],
        'status':'source','format':'Source painting','scene':None,'models':[],'aliases':[],
        'source':a['source'],'thumbnail':a['source'],'thumbnail_role':'Source appearance proposal, not a model render',
        'review':'art/concepts/surveyors-builders-v1/inspector.html','manifest':manifest,
        'approval':'Owner requested source concepts; individual artwork/model review remains.',
        'action':'review','priority':46,
        'notes':'#348. '+a['handoff']+' Source approval before coordinated conversion; no new rules or live assignment. See docs/surveyors-climb-and-builders.md.'}
    old=next((r for r in registry['objects'] if r['id']==record['id']),None)
    if old is None:registry['objects'].append(record)
    else:old.update(record)
path.write_text(json.dumps(registry,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print('Registered four source concepts; no runtime bindings changed')
