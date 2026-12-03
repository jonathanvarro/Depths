"""Make a creature's spec from its family template (#356).

    python -I tools/creatures_v2/new_spec.py ID [--to PATH]
    ID: rat great-rat starved-rat old-whisker
        goblin goblin-guard goblin-archer goblin-drummer goblin-trapper goblin-brute gate-captain goblin-king skarn

Fills tools/creatures_v2/templates/<template>.json with the creature's id, title, height, triangle
budget, atlas size, tag height and (goblins) role and props, and writes
tools/creatures_v2/specs/<id>.json (never over an existing spec). The TODOs left in it (TripoSG's
mesh, the tail path or the props' pixels in their paintings, cleanup cuts) can only be filled once
the owner has approved the paintings. Each goblin prop starts with "todo": true, so the spec runs
without it until its own painting is approved and its numbers are in.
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
    # Goblins: one biped body, roles by gear (docs/creature-remake-brief.md). Heights and name-tag
    # clearances are the live models'; budgets include the props (rank and file 3,000-4,500).
    'goblin':         {'template': 'goblin', 'title': 'Goblin', 'role': 'goblin', 'height': 1.26, 'budget': 3800, 'tag': 0.4,
                       'props': ['knife', 'buckler']},
    'goblin-guard':   {'template': 'goblin', 'title': 'Goblin guard', 'role': 'guard', 'height': 1.43, 'budget': 4300, 'tag': 0.4,
                       'props': ['helm', 'round-shield', 'weapon']},
    'goblin-archer':  {'template': 'goblin', 'title': 'Goblin archer', 'role': 'archer', 'height': 1.33, 'budget': 4000, 'tag': 0.4,
                       'props': ['bow']},
    'goblin-drummer': {'template': 'goblin', 'title': 'Goblin drummer', 'role': 'drummer', 'height': 1.26, 'budget': 4300, 'tag': 0.4,
                       'props': ['drum', 'beater', 'beater-2']},
    'goblin-trapper': {'template': 'goblin', 'title': 'Goblin trapper', 'role': 'trapper', 'height': 1.26, 'budget': 4000, 'tag': 0.4,
                       'props': ['snare', 'weapon-left']},
    'goblin-brute':   {'template': 'goblin', 'title': 'Goblin brute', 'role': 'brute', 'height': 1.41, 'budget': 4300, 'tag': 0.68,
                       'props': ['weapon']},
    'gate-captain':   {'template': 'goblin', 'title': 'Gate captain', 'role': 'captain', 'height': 1.40, 'budget': 4500, 'tag': 0.4,
                       'props': ['horn', 'weapon']},
    'goblin-king':    {'template': 'goblin', 'title': 'Goblin King', 'role': 'king', 'height': 1.97, 'budget': 6000, 'tag': 0.4,
                       'props': ['staff']},
    'skarn':          {'template': 'goblin', 'title': 'Skarn', 'role': 'brute', 'height': 1.45, 'budget': 5000, 'tag': 0.68,
                       'props': ['weapon']},
}

# Each goblin prop's route, as proved on the biped testbed's stand-ins (testbed_props.py). Pixels
# are in the prop's own painting; "grip_px" is the point that sits in the fist (or on the head, or
# against the belly), "px_per_m" the painting's scale (from a known length: a knife grip ~0.10 m).
T = 'TODO'
PROPS = {
    'knife':        {'bone': 'hand.R', 'parts': [{'kind': 'rod', 'from': T, 'to': T, 'radius': 'alpha', 'rings': 6, 'strip': 24, '_': 'the grip, butt to guard'},
                                                 {'kind': 'plate', 'poly': T, 'thickness': 0.008, '_': 'the blade: an outline round it in pixels'}]},
    'buckler':      {'bone': 'hand.L', 'parts': [{'kind': 'plate', 'poly': 'alpha', 'thickness': 0.012, 'bulge': 0.03}]},
    'round-shield': {'bone': 'hand.L', 'parts': [{'kind': 'plate', 'poly': 'alpha', 'thickness': 0.014, 'bulge': 0.045}]},
    'helm':         {'bone': 'head', 'along': 0.25, 'parts': [{'kind': 'lathe', 'rows': 14, 'sides': 14, '_': 'painted straight from the front; a narrow helm is fine, a crest or nasal would need a plate part too'}]},
    'bow':          {'bone': 'hand.L', 'turn': [0, 0, -90], 'parts': [{'kind': 'plate', 'poly': T, 'thickness': 0.026, '_': 'the limbs only: an outline along the arc, not round the string'},
                                                                      {'kind': 'rod', 'from': T, 'to': T, 'radius': 0.003, 'rings': 2, 'strip': 4, '_': 'the string, tip to tip'}]},
    'drum':         {'bone': 'spine', 'along': 0.5, 'offset': [0, -0.2, 0], 'parts': [{'kind': 'lathe', 'rows': 10, 'sides': 16, '_': 'painted upright, heads top and bottom'}]},
    'beater':       {'bone': 'hand.R', 'parts': [{'kind': 'rod', 'from': T, 'to': T, 'radius': 'alpha', 'rings': 10, 'strip': 24}]},
    'beater-2':     {'bone': 'hand.L', 'painting': 'beater', 'parts': [{'kind': 'rod', 'from': T, 'to': T, 'radius': 'alpha', 'rings': 10, 'strip': 24}]},
    'snare':        {'bone': 'hand.R', 'parts': [{'kind': 'plate', 'poly': 'alpha', 'thickness': 0.05, '_': 'a coil or bundle: a plate fills any hole in the outline'}]},
    'horn':         {'bone': 'hand.L', 'turn': [60, 0, 0], 'parts': [{'kind': 'rod', 'from': T, 'to': T, 'radius': 'alpha', 'rings': 8, 'strip': 24, '_': 'mouthpiece to bell; a strongly curved horn needs a plate instead'}]},
    'staff':        {'bone': 'hand.R', 'parts': [{'kind': 'rod', 'from': T, 'to': T, 'radius': 'alpha', 'rings': 12, 'strip': 24, '_': 'the shaft, foot to the skull'},
                                                 {'kind': 'plate', 'poly': T, 'thickness': 0.1, '_': 'the horned skull: an outline round it'}]},
    'weapon':       {'bone': 'hand.R', 'parts': [{'kind': T, '_': 'from the approved painting: rod (haft) + plate (head), as the knife and staff'}]},
    'weapon-left':  {'bone': 'hand.L', 'painting': 'weapon', 'parts': [{'kind': T, '_': 'from the approved painting'}]},
}


def goblin_props(cid, names):
    out = []
    for name in names:
        d = PROPS[name]
        mount = {'bone': d['bone'], 'grip_px': T}
        mount.update({k: d[k] for k in ('along', 'turn', 'offset') if k in d})
        out.append({'name': name, 'todo': True,
                    '_todo': 'Waiting for the approved painting. Fill px_per_m, grip_px and the parts\' pixels, check the turn, then delete "todo".',
                    'painting': f'art/source/creature-remake-v1/{cid}/{d.get("painting", name)}.png', 'px_per_m': T,
                    'mount': mount, 'parts': d['parts']})
    return out


cid = sys.argv[1]
c = CREATURES[cid]
text = (HERE / 'templates' / (c['template'] + '.json')).read_text(encoding='utf-8')
fields = {'{ID}': cid, '{TITLE}': c['title'], '{HEIGHT}': c['height'], '{BUDGET}': c['budget'], '{TAG}': c['tag']}
if 'atlas' in c: fields.update({'{ATLAS_W}': c['atlas'][0], '{ATLAS_H}': c['atlas'][1]})
if 'role' in c: fields.update({'{ROLE}': c['role'], '{PROPS}': json.dumps(goblin_props(cid, c['props']))})
for key, value in fields.items():
    text = text.replace(key, str(value))
spec = json.loads(text)                      # the filled template must be valid JSON
target = Path(sys.argv[sys.argv.index('--to') + 1]) if '--to' in sys.argv else HERE / 'specs' / f'{cid}.json'
if target.exists():
    sys.exit(f'{target} exists; not overwriting it')
target.write_text(json.dumps(spec, indent=1) + '\n', encoding='utf-8', newline='\n')
print('SPEC', target)
