from pathlib import Path
import json
root=Path(__file__).resolve().parents[2];manifest='art/source/court-city-v1/generation.json'
data=json.loads((root/manifest).read_text(encoding='utf-8'));p=root/'tools/art_library/registry.json';reg=json.loads(p.read_text(encoding='utf-8'))
for a in data['assets']:
 row={'id':'court.city.sources.'+a['id'],'name':a['id'],'category':'textures' if a['kind']=='surface' else 'props','regions':[a['area']],'status':'source','format':'Original painted source / '+a['kind'],'source':a['source'],'thumbnail':a['source'],'thumbnail_role':'Source proposal, not a model','manifest':manifest,'review':'art/concepts/court-city-v1/inspector.html','approval':a['approval'],'action':'keep_2d' if a['kind'] in ['surface','scene'] else 'review','priority':30,'notes':'#352 A2–A5. No live binding. Claude cleans/converts; shared state master, measured dimensions, canonical mark and seam repair required. docs/court-city-source-art.md.'}
 old=next((r for r in reg.setdefault('concepts',[]) if r['id']==row['id']),None)
 if old is None:reg['concepts'].append(row)
 else:old.update(row)
p.write_text(json.dumps(reg,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
