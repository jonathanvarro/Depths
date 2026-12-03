"""Creature pipeline check (#356): is the model true to its paintings?

    blender -b --factory-startup -P tools/creatures_v2/compare.py -- SPEC

For every painted atlas region, renders the finished model at rest from that painting's view,
pixel for pixel over the painting's fitted box, once as a silhouette and once in its own colours.
Reports how well the silhouettes overlap (intersection over union) and writes a side-by-side
review page, WORK/review/index.html: painting | model | overlap (white both, red painting only,
blue model only). Aim for 85% or more (brief, #356). Prints COMPARE ... failures=N.
"""
import bpy, json, sys, subprocess, html
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, work_dir, out_dir, rel, box_bounds, blender_args
from blendlib import render_ortho, only_visible

spec = load_spec(blender_args()[0]); work = work_dir(spec); OUT = out_dir(spec)
review = work / 'review'; review.mkdir(exist_ok=True)
mapping = json.loads((work / 'atlas.json').read_text())
box = json.loads((work / 'shape.json').read_text())['box']
shift = spec.get('shift', (0, 0, 0))
bpy.ops.wm.open_mainfile(filepath=str(work / f"{spec['name']}-baked.blend"))
rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
mesh = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
rig.data.pose_position = 'REST'
only_visible([mesh])
jobs = []
for r in mapping['regions']:
    if not r.get('painting'): continue
    fx, fy, fw, fh = r['fit']
    b = box_bounds(box, r['camera'])
    for mode in ('silhouette', 'texture'):
        render_ortho(r["camera"], b, fh / (b[3] - b[2]), review / f"{r['name']}-{mode}.png", mode=mode, offset=shift)
    jobs.append({'name': r['name'], 'camera': r['camera'], 'painting': str(rel(r['painting'])), 'fit': r['fit'],
                 'fit_overlap': r.get('fit_overlap')})
(review / 'jobs.json').write_text(json.dumps(jobs))
# The pixel work runs in the OpenCV Python (Blender's has no OpenCV).
py = spec.get('python', r'C:/AI/ComfyUI_windows_portable/python_embeded/python.exe')
res = subprocess.run([py, '-I', str(Path(__file__).with_name('compare_images.py')), str(review), spec['name'],
                      str(spec.get('min_overlap', 0.85))], capture_output=True, text=True)
print(res.stdout, res.stderr, flush=True)
