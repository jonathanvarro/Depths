import json
from pathlib import Path
root=Path(__file__).resolve().parents[2];manifest='art/source/painted-batch2-v1/generation.json'
assets=json.loads((root/manifest).read_text(encoding='utf-8'))['assets']
p=root/'tools/art_library/registry.json';data=json.loads(p.read_text(encoding='utf-8'));data.setdefault('concepts',[])
ids={'painted.batch2.'+a['id'] for a in assets};data['objects']=[r for r in data['objects'] if r['id'] not in ids]
for a in assets:
 r={'id':'painted.batch2.'+a['id'],'name':a['id'],'category':'textures','regions':[a['area']],
 'status':'source','format':('Painted albedo / static and existing-water-shader candidates' if a['role']=='water' else 'Painted albedo / StandardMaterial3D candidate'),'scene':None,'models':[],'aliases':[],
 'source':a['source'],'thumbnail':a['source'],'thumbnail_role':'Unmodified paint, seams not certified',
 'manifest':manifest,'review':'art/concepts/painted-batch2-v1/inspector.html',
 'approval':'Batch commissioned; individual art and live integration review remain.',
 'action':'keep_2d','priority':40,'notes':'#350 Batch 2. 512px mipmapped import. Claude jointly repairs seams/base-variant borders and assigns full-face UVs; no live binding. See docs/painted-surfaces-batch2.md.'}
 old=next((x for x in data['concepts'] if x['id']==r['id']),None)
 if old is None:data['concepts'].append(r)
 else:old.update(r)
p.write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
