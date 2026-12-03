"""Creature pipeline step 2 (#356): the shape seen from each painting's view.

    blender -b --factory-startup -P tools/creatures_v2/views.py -- SPEC

For every camera the atlas regions use, renders the untouched normalised raw shape ("Raw",
which TripoSG made from the painting, so it matches the painting's outline) and the cleaned body
as white-on-transparent silhouettes spanning the raw box's bounds in that view. atlas.py fits
each painting to the raw silhouette. Writes WORK/views/<camera>-raw.png, -body.png and
WORK/views.json (bounds per camera).
"""
import bpy, json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, work_dir, blender_args
from blendlib import render_ortho, only_visible, bounds_for

spec = load_spec(blender_args()[0])
work = work_dir(spec); (work / 'views').mkdir(exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(work / 'shape.blend'))
box = json.loads((work / 'shape.json').read_text())['box']
raw = bpy.data.objects['Raw']; body = bpy.data.objects['Body']
raw.hide_set(False)
cams = []
for r in spec['atlas']['regions']:
    for c in (r.get('camera'), r.get('project')):
        if c and c not in cams: cams.append(c)
PPM = spec.get('views_ppm', 600 / spec['height'])
info = {}
for c in cams:
    b = bounds_for(box, c)
    for name, obj in (('raw', raw), ('body', body)):
        only_visible([obj])
        covered, size = render_ortho(c, b, PPM, work / 'views' / f'{c}-{name}.png')
    info[c] = {'bounds': covered, 'size': size}
(work / 'views.json').write_text(json.dumps(info, indent=1))
print('VIEWS', info, flush=True)
