"""Creature pipeline check (#356): is the model true to its paintings?

    blender -b --factory-startup -P tools/creatures_v2/compare.py -- SPEC

For every painted atlas region, renders the finished model at rest from that painting's view,
pixel for pixel over the painting's fitted box, once as a silhouette and once in its own colours.
Reports how well the silhouettes overlap (intersection over union) and writes a side-by-side
review page, WORK/review/index.html: painting | model | overlap (white both, red painting only,
blue model only) | the rig drawn over the painting (its left cyan, right magenta, middle yellow), to
check every joint sits where the painted body bends; correct one with spec rig.set. Aim for 85% or more (brief, #356);
a region may set its own "min_overlap" (with a "min_overlap_why") when its painting leaves something out. Prints COMPARE ... failures=N.
"""
import bpy, bmesh, json, sys, subprocess, html
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, work_dir, out_dir, rel, box_bounds, blender_args, project, props_of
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
# Props painted on their own canvas are not in the body paintings: judge the body without them.
mounted = [p['name'] for p in props_of(spec) if 'mount' in p]
if mounted:
    gi = {mesh.vertex_groups[n].index for n in mounted if n in mesh.vertex_groups}
    bm = bmesh.new(); bm.from_mesh(mesh.data); dl = bm.verts.layers.deform.active
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if any(v[dl].get(g, 0) > .5 for g in gi)], context='VERTS')
    bm.to_mesh(mesh.data); bm.free()
only_visible([mesh])
jobs = []
for r in mapping['regions']:
    if not r.get('painting'): continue
    fx, fy, fw, fh = r['fit']
    b = box_bounds(box, r['camera'])
    for mode in ('silhouette', 'texture'):
        render_ortho(r["camera"], b, fh / (b[3] - b[2]), review / f"{r['name']}-{mode}.png", mode=mode, offset=shift)
    # The rig over the painting: every deforming bone at rest, as fractions of the fitted box.
    su, sv = project(tuple(shift), r['camera']); bones = []
    for bn in rig.data.bones:
        if not bn.use_deform: continue
        ends = []
        for pt in (rig.matrix_world @ bn.head_local, rig.matrix_world @ bn.tail_local):
            u, v = project(tuple(pt), r['camera'])
            ends.append([(u - su - b[0]) / (b[1] - b[0]), (b[3] + sv - v) / (b[3] - b[2])])
        side = 'L' if bn.name.endswith('.L') else 'R' if bn.name.endswith('.R') else ''
        bones.append({'name': bn.name, 'side': side, 'ends': ends})
    jobs.append({'name': r['name'], 'camera': r['camera'], 'painting': str(rel(r['painting'])), 'fit': r['fit'],
                 'fit_overlap': r.get('fit_overlap'), 'bones': bones,
                 'min_overlap': next((s.get('min_overlap') for s in spec['atlas']['regions'] if s['name'] == r['name']), None)})   # a region's own floor, e.g. a painting that leaves out a prop
(review / 'jobs.json').write_text(json.dumps(jobs))
# The pixel work runs in the OpenCV Python (Blender's has no OpenCV).
py = spec.get('python', r'C:/AI/ComfyUI_windows_portable/python_embeded/python.exe')
res = subprocess.run([py, '-I', str(Path(__file__).with_name('compare_images.py')), str(review), spec['name'],
                      str(spec.get('min_overlap', 0.85))], capture_output=True, text=True)
print(res.stdout, res.stderr, flush=True)
