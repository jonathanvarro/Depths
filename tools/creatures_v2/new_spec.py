"""Make a creature's spec from its family template (#356).

    python -I tools/creatures_v2/new_spec.py rat|great-rat|starved-rat|old-whisker [--to PATH]

Fills tools/creatures_v2/templates/<template>.json with the creature's id, title, height, triangle
budget, atlas size and tag height, and writes tools/creatures_v2/specs/<id>.json (never over an
existing spec). The TODOs left in it (TripoSG's mesh, the tail path in painting pixels, cleanup
cuts) can only be filled once the owner has approved the paintings.
"""
import json, sys
from pathlib import Path
HERE = Path(__file__).resolve().parent

# Heights are the live models' (docs/creature-remake-brief.md). Budgets leave room for the rebuilt
# tail (16 rings x 8 sides, about 240 triangles) inside the rank-and-file 3,000-4,500.
CREATURES = {
    'rat':         {'template': 'rat', 'title': 'Rat', 'height': 0.41, 'budget': 3600, 'atlas': [1024, 1024], 'tag': 0.12},
    'great-rat':   {'template': 'rat', 'title': 'Great rat', 'height': 0.54, 'budget': 4000, 'atlas': [1024, 1024], 'tag': 0.14},
    'starved-rat': {'template': 'rat', 'title': 'Starved rat', 'height': 0.35, 'budget': 3200, 'atlas': [1024, 1024], 'tag': 0.12},
    'old-whisker': {'template': 'rat', 'title': 'Old Whisker', 'height': 0.60, 'budget': 4200, 'atlas': [2048, 1024], 'tag': 0.16},
}

cid = sys.argv[1]
c = CREATURES[cid]
text = (HERE / 'templates' / (c['template'] + '.json')).read_text(encoding='utf-8')
for key, value in {'{ID}': cid, '{TITLE}': c['title'], '{HEIGHT}': c['height'], '{BUDGET}': c['budget'],
                   '{ATLAS_W}': c['atlas'][0], '{ATLAS_H}': c['atlas'][1], '{TAG}': c['tag']}.items():
    text = text.replace(key, str(value))
spec = json.loads(text)                      # the filled template must be valid JSON
target = Path(sys.argv[sys.argv.index('--to') + 1]) if '--to' in sys.argv else HERE / 'specs' / f'{cid}.json'
if target.exists():
    sys.exit(f'{target} exists; not overwriting it')
target.write_text(json.dumps(spec, indent=1) + '\n', encoding='utf-8', newline='\n')
print('SPEC', target)
