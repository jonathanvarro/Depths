"""Creature pipeline testbeds (#356): run a whole family through the pipeline before any real
painting exists, without guessing at that art.

    blender -b --factory-startup -P tools/creatures_v2/testbed.py -- FAMILY

Builds a plain stand-in body from the family's own template skeleton (spheres along each bone,
voxel-remeshed into one closed mesh, coloured by body part with stripes so a wrong projection
shows), saves it as the "raw" shape, and renders stand-in "paintings" from the family's painting
views (off-centre, with margins, so the automatic painting fit has to find them). Bipeds also get a
separately painted club for the one-hand prop path. Writes everything, including the testbed's
spec (spec.json, with the true fits for comparison), to build/local-creatures-v2/testbed-FAMILY.
Nothing here goes into art/ or the game.
"""
import bpy, bmesh, json, math, sys, importlib, colorsys
from pathlib import Path
from mathutils import Vector
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import ROOT, blender_args, box_bounds, work_dir
from blendlib import render_ortho, only_visible

FAMILY = blender_args()[0]
fam = importlib.import_module('families.' + FAMILY)
BOX = {'biped': (0.80, 0.42, 1.26), 'quadruped': (0.34, 1.0, 0.41), 'octopod': (1.4, 1.3, 0.5)}[FAMILY]   # W, D, H
ROLE = {'biped': 'all', 'quadruped': 'rat', 'octopod': 'all'}[FAMILY]
W, D, H = BOX
spec = {'id': 'testbed-' + FAMILY, 'name': 'testbed-' + FAMILY, 'title': 'Testbed ' + FAMILY, 'family': FAMILY, 'role': ROLE,
        'work': f'build/local-creatures-v2/testbed-{FAMILY}', 'out': f'build/local-creatures-v2/testbed-{FAMILY}/out',
        'height': H, 'budget': 4000, 'source': f'Testbed stand-in for the {FAMILY} family (#356); not game art.'}
work = work_dir(spec)
spec['raw'] = str((work / 'raw.glb').relative_to(ROOT).as_posix())

bpy.ops.wm.read_factory_settings(use_empty=True)


def fit(pt):
    return Vector((pt[0] * W, pt[1] * D, pt[2] * H))


# ---- Body: spheres along each bone, remeshed into one closed surface. ----
bm = bmesh.new()
for name, (h, t, parent) in fam.BONES.items():
    if name not in fam.THICK: continue
    a, b = fit(h), fit(t); r = fam.THICK[name] * H
    n = max(2, math.ceil((b - a).length / (r * 0.5)) + 1)
    for i in range(n):
        p = a.lerp(b, i / (n - 1))
        m = bmesh.ops.create_uvsphere(bm, u_segments=12, v_segments=8, radius=r * (1 - 0.15 * i / (n - 1)))
        bmesh.ops.translate(bm, verts=m['verts'], vec=p)
me = bpy.data.meshes.new('Raw'); bm.to_mesh(me); bm.free()
obj = bpy.data.objects.new('Raw', me); bpy.context.scene.collection.objects.link(obj)
bpy.context.view_layer.objects.active = obj; obj.select_set(True)
rem = obj.modifiers.new('Remesh', 'REMESH'); rem.mode = 'VOXEL'; rem.voxel_size = H / 110
bpy.ops.object.modifier_apply(modifier=rem.name)
sm = obj.modifiers.new('Smooth', 'SMOOTH'); sm.iterations = 4
bpy.ops.object.modifier_apply(modifier=sm.name)
xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]; zs = [v.co.z for v in me.vertices]
s = H / (max(zs) - min(zs)); cx, cy, z0 = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)
for v in me.vertices:
    v.co = Vector(((v.co.x - cx) * s, (v.co.y - cy) * s, (v.co.z - z0) * s))
xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]
box = [[min(xs), min(ys), 0.0], [max(xs), max(ys), H]]

# Colours: one hue per body part, stripes across height, darker on the creature's right.
segs = [(n, fit(h) - Vector((cx, cy, z0)), fit(t) - Vector((cx, cy, z0))) for n, (h, t, _) in fam.BONES.items() if n in fam.THICK]
for i, (n, a, b) in enumerate(segs):
    segs[i] = (n, (a * s), (b * s))
col = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')


def seg_dist(p, a, b):
    ab = b - a; t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
    return (a + ab * t - p).length


for v in me.vertices:
    n = min(segs, key=lambda sg: seg_dist(v.co, sg[1], sg[2]))[0]
    hue = (hash(n.split('.')[0]) % 997) / 997.0
    stripe = 0.78 + 0.22 * math.sin(v.co.z / H * 40)
    side = 0.75 if v.co.x < 0 else 1.0
    r, g, b = colorsys.hsv_to_rgb(hue, 0.55, 0.85 * stripe * side)
    col.data[v.index].color = (r, g, b, 1)
me.color_attributes.active_color = col

bpy.ops.export_scene.gltf(filepath=str(work / 'raw.glb'), export_format='GLB', use_selection=True, export_yup=True)

# ---- Stand-in paintings: off-centre, margins, the family's views. ----
regions = []
truth = {}
for cam, fname in fam.PAINTINGS.items():
    u0, u1, v0, v1 = box_bounds(box, cam)
    du, dv = u1 - u0, v1 - v0
    size = (1024, 1536) if dv > du else (1536, 1024)
    scale = 0.8 * min(size[0] / du, size[1] / dv)            # creature fills 80% of the canvas
    cw, ch = size[0] / scale, size[1] / scale
    cu = (u0 + u1) / 2 - 0.04 * cw; cv = (v0 + v1) / 2 + 0.03 * ch   # nudged off-centre
    bounds = [cu - cw / 2, cu + cw / 2, cv - ch / 2, cv + ch / 2]
    only_visible([obj])
    covered, px = render_ortho(cam, bounds, None, work / fname, mode='vertex', size=size)
    ppm = px[0] / (covered[1] - covered[0])
    truth[cam] = [round((u0 - covered[0]) * ppm, 2), round((covered[3] - v1) * ppm, 2), round(du * ppm, 2), round(dv * ppm, 2)]
    regions.append({'name': cam, 'painting': str((work / fname).relative_to(ROOT).as_posix()), 'camera': cam})

# The derived sides each family needs, as a real creature's spec would list them.
if FAMILY == 'quadruped':
    regions.append({'name': 'right', 'from': 'left', 'camera': 'right', 'mirror': True})
    regions.append({'name': 'bottom', 'from': 'top', 'camera': 'bottom', 'project': 'top', 'blur': 4, 'dark': 0.6})
spec['atlas'] = {'size': [1024, 1024], 'regions': regions}
spec['testbed_true_fit'] = truth

# ---- A separately painted carried thing: a club for the biped's right hand. ----
if FAMILY == 'biped':
    grip = fit(fam.BONES['hand.R'][1]) - Vector((cx, cy, z0)); grip *= s
    bm = bmesh.new()
    handle = bmesh.ops.create_cone(bm, segments=10, radius1=0.018, radius2=0.022, depth=0.42, cap_ends=True)
    bmesh.ops.translate(bm, verts=handle['verts'], vec=grip + Vector((0, 0, 0.12)))
    head = bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, verts=head['verts'], vec=(0.09, 0.07, 0.13))
    bmesh.ops.translate(bm, verts=head['verts'], vec=grip + Vector((0, 0, 0.36)))
    cm = bpy.data.meshes.new('Club'); bm.to_mesh(cm); bm.free()
    club = bpy.data.objects.new('Club', cm); bpy.context.scene.collection.objects.link(club)
    cc = cm.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for v in cm.vertices:
        cc.data[v.index].color = (0.45, 0.3, 0.18, 1) if v.co.z < grip.z + 0.29 else (0.5, 0.5, 0.55, 1)
    cm.color_attributes.active_color = cc
    only_visible([club])
    cb = [min(v.co.x for v in cm.vertices) - .05, max(v.co.x for v in cm.vertices) + .05,
          min(v.co.z for v in cm.vertices) - .05, max(v.co.z for v in cm.vertices) + .05]
    covered, px = render_ortho('front', cb, 1200, work / 'club.png', mode='vertex')
    ppm = px[0] / (covered[1] - covered[0])
    anchor_px = [round((grip.x - covered[0]) * ppm, 2), round((covered[3] - grip.z) * ppm, 2)]
    spec['props'] = [{'name': 'club', 'painting': str((work / 'club.png').relative_to(ROOT).as_posix()),
                      'px_per_m': round(ppm, 3), 'anchor_px': anchor_px, 'anchor': [round(grip.x, 4), round(grip.y, 4), round(grip.z, 4)],
                      'parts': [{'kind': 'plate', 'poly': 'alpha', 'thickness': 0.05}],
                      'hold': {'kind': 'hand', 'hand': 'hand.R'}}]
    bpy.data.objects.remove(club)

(work / 'spec.json').write_text(json.dumps(spec, indent=1))
print('TESTBED', FAMILY, 'box', [[round(a, 3) for a in c] for c in box], 'faces', len(me.polygons), 'true fits', truth, flush=True)
