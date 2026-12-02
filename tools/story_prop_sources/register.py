"""Register #341's source handoff; preserve every existing runtime binding."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[2]
p=root/'tools/art_library/registry.json'
d=json.loads(p.read_text(encoding='utf-8'))
s='art/source/story-props-3d-v1/'
gate=next(r for r in d['objects'] if r['id']=='prop.lower-water-gate')
gate.update(source=s+'lower-water-gate.png',thumbnail=s+'lower-water-gate.png',
            thumbnail_role='New three-quarter source painting, not a model render',
            action='model_from_source',
            notes='#341 floor-grate source delivered; Claude converts/cleans/binds. Still the existing painted billboard at runtime. Closed/open/stair replacement remains caller-owned. Do not substitute the wall flow-gate. See docs/story-prop-sources.md.')
keeper={
 'id':'story.source.wounded-keeper-seated','name':'Wounded keeper · seated 3D source',
 'category':'props','regions':['Drowned Galleries'],'status':'source','format':'Source painting',
 'scene':None,'models':[],'aliases':[],'source':s+'wounded-keeper-seated.png',
 'thumbnail':s+'wounded-keeper-seated.png','thumbnail_role':'New whole seated source painting; not a model render',
 'review':'art/concepts/story-props-3d-v1/inspector.html','manifest':s+'generation.json',
 'approval':'Requested portrait-matched source; new whole-body art awaits visual review.',
 'action':'model_from_source','priority':8,
 'notes':'#341: living wounded dark elf woman; not the anonymous fallen traveller. Claude converts and binds quest_keeper. Standalone source record avoids aliasing her to the currently borrowed dead-body scene. See docs/story-prop-sources.md.'
}
d['concepts']=[r for r in d['concepts'] if r['id']!=keeper['id']]+[keeper]
p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print('Registered gate source and distinct living keeper source; runtime paths untouched.')
