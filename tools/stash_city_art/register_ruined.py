"""Select ruined source siblings; retain linked cleaner alternatives without rebinding scenes."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[2]
p=root/'tools/art_library/registry.json'
d=json.loads(p.read_text(encoding='utf-8'))
m='art/source/city-ruined-v2/generation.json'
for r in json.loads((root/m).read_text(encoding='utf-8'))['assets']:
    row=next(x for x in d['concepts'] if x['id']=='city.structure.source.'+r['original_id'])
    row.update(name=r['name'],source=r['source'],thumbnail=r['source'],
      thumbnail_role='Damaged/buried source proposal, not a model render',
      review='art/concepts/city-ruined-v2/inspector.html',manifest=m,
      approval='Owner requested ruined/buried siblings and retention of cleaner art; new painting/model review remains.',
      notes='#343 current ruined-City source direction. Cleaner source retained unchanged at '+r['references'][0]+'. Compare both in the linked gallery; possible later-story reuse is unassigned. No runtime binding. See docs/city-ruined-variants.md.')
p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print('Selected six ruined siblings; cleaner art and all scene bindings retained.')
