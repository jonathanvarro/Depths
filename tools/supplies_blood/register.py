"""Catalogue material review candidates without assigning arena or scene bindings."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[2]
path=root/'tools/art_library/registry.json'
registry=json.loads(path.read_text(encoding='utf-8'))
for ident,title in [('blood-wall','Execution blood wall material'),('blood-floor','Execution blood floor material')]:
    record={'id':'execution.material.'+ident,'name':title,'category':'textures',
        'regions':['Execution Halls'],'status':'review','format':'Opaque periodic ShaderMaterial',
        'scene':None,'models':[],'aliases':[],
        'source':'art/source/supplies-blood-v1/'+ident+'.png',
        'thumbnail':'art/textures/execution-blood-v1/'+ident+'.png',
        'thumbnail_role':'Raw paint reference; use periodic material for seamless repetition',
        'review':'art/concepts/supplies-blood-v1/inspector.html',
        'manifest':'art/source/supplies-blood-v1/generation.json',
        'approval':'Owner requested blood surface seam work; new paint/material review remains.',
        'action':'keep_2d','priority':45,
        'notes':'Material: art/textures/execution-blood-v1/'+ident+'.tres. Four filtered samples, shared periodic include, opaque. Raw PNG alone is not seamless. Native Mobile checked; physical iPhone remains. Unbound while arena composition is held. Original #339 masters retained. See docs/supplies-and-execution-blood-art.md.'}
    existing=next((r for r in registry['objects'] if r['id']==record['id']),None)
    if existing is None:registry['objects'].append(record)
    else:existing.update(record)
path.write_text(json.dumps(registry,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print('Registered two unbound material review candidates')
