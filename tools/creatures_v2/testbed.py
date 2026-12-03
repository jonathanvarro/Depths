"""Creature pipeline testbeds (#356): run a whole family through the pipeline before any real
painting exists, without guessing at that art.

    blender -b --factory-startup -P tools/creatures_v2/testbed.py -- FAMILY

Builds a plain stand-in body from the family's own template skeleton (spheres along each bone,
voxel-remeshed into one closed mesh, coloured by body part with stripes so a wrong projection
shows), saves it as the "raw" shape, and renders stand-in "paintings" from the family's painting
views (off-centre, with margins, so the automatic painting fit has to find them). Bipeds also get a
separately painted club for the one-hand prop path, and the goblin kits (testbed_props.py: one
spec per role, each with its own stand-in props). Writes everything, including the testbed's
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
VARIANT = blender_args()[1:]          # biped: "sides" adds left and right paintings, "mirror" the left only (shared), "occlusion" skips blocked views
SUFFIX = ''.join('-' + v for v in VARIANT)
fam = importlib.import_module('families.' + FAMILY)
BOX = {'biped': (0.80, 0.42, 1.26), 'quadruped': (0.34, 1.0, 0.41), 'octopod': (1.4, 1.3, 0.5)}[FAMILY]   # W, D, H
ROLE = {'biped': 'all', 'quadruped': 'rat', 'octopod': 'all'}[FAMILY]
W, D, H = BOX
spec = {'id': 'testbed-' + FAMILY + SUFFIX, 'name': 'testbed-' + FAMILY + SUFFIX, 'title': 'Testbed ' + FAMILY + SUFFIX, 'family': FAMILY, 'role': ROLE,
        'work': f'build/local-creatures-v2/testbed-{FAMILY}{SUFFIX}', 'out': f'build/local-creatures-v2/testbed-{FAMILY}{SUFFIX}/out',
        'testbed_colours': True, 'prop_reserve': 40,
        'height': H, 'budget': 4000, 'source': f'Testbed stand-in for the {FAMILY} family (#356); not game art.'}
work = work_dir(spec)
spec['raw'] = str((work / 'raw.glb').relative_to(ROOT).as_posix())

bpy.ops.wm.read_factory_settings(use_empty=True)


def fit(pt):
    return Vector((pt[0] * W, pt[1] * D, pt[2] * H))


# A rat's tail (quadruped): long and thin, on the floor behind it, curling sideways. The stand-in
# paintings get it true; the "raw" mesh gets it the way TripoSG makes tails (lumpy, too thick), so
# the rebuild step has something to put right. Control points as box fractions, radius as H.
TAIL = [(0, .30, .50), (0, .38, .32), (0, .45, .12), (.02, .54, 0), (.07, .66, 0), (.06, .80, 0), (-.01, .92, 0), (-.06, 1.02, 0)]
TAIL_R = (.028, .006)
tail_line, tail_r = [], []
if FAMILY == 'quadruped':
    from mathutils.geometry import interpolate_bezier
    ctrl = [Vector((x * W, y * D, z * H)) for x, y, z in TAIL]
    dense = []
    for i in range(len(ctrl) - 1):            # smooth: Catmull-Rom through the points
        p0, p1, p2, p3 = ctrl[max(i - 1, 0)], ctrl[i], ctrl[i + 1], ctrl[min(i + 2, len(ctrl) - 1)]
        for k in range(8):
            t = k / 8
            dense.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    dense.append(ctrl[-1])
    n = len(dense)
    for i, q in enumerate(dense):
        r = (TAIL_R[0] + (TAIL_R[1] - TAIL_R[0]) * i / (n - 1)) * H
        tail_line.append(Vector((q.x, q.y, max(q.z, r)))); tail_r.append(r)


def body_spheres(with_lumpy_tail):
    bm = bmesh.new()
    for name, (h, t, parent) in fam.BONES.items():
        if name not in fam.THICK or (tail_line and name.startswith('tail')): continue
        a, b = fit(h), fit(t); r = fam.THICK[name] * H
        n = max(2, math.ceil((b - a).length / (r * 0.5)) + 1)
        for i in range(n):
            p = a.lerp(b, i / (n - 1))
            m = bmesh.ops.create_uvsphere(bm, u_segments=12, v_segments=8, radius=r * (1 - 0.15 * i / (n - 1)))
            bmesh.ops.translate(bm, verts=m['verts'], vec=p)
    if with_lumpy_tail:
        for i, (q, r) in enumerate(zip(tail_line, tail_r)):
            if i % 2 or 20 < i < 26: continue                 # beads, with a break
            rr = max(2.2 * r, .02 * H) * (1.25 if i % 6 == 0 else 1)
            m = bmesh.ops.create_uvsphere(bm, u_segments=10, v_segments=6, radius=rr)
            bmesh.ops.translate(bm, verts=m['verts'], vec=Vector((q.x, q.y, max(q.z, rr))))
    me = bpy.data.meshes.new('Raw'); bm.to_mesh(me); bm.free()
    obj = bpy.data.objects.new('Raw', me); bpy.context.scene.collection.objects.link(obj)
    for o in bpy.context.scene.objects: o.select_set(o is obj)
    bpy.context.view_layer.objects.active = obj
    rem = obj.modifiers.new('Remesh', 'REMESH'); rem.mode = 'VOXEL'; rem.voxel_size = H / 110
    bpy.ops.object.modifier_apply(modifier=rem.name)
    sm = obj.modifiers.new('Smooth', 'SMOOTH'); sm.iterations = 4
    bpy.ops.object.modifier_apply(modifier=sm.name)
    return obj


if tail_line:
    painted = body_spheres(False); painted.name = 'Painted'
    bm = bmesh.new()                          # the true tail: a smooth tapered tube
    rings = []
    for i, (q, r) in enumerate(zip(tail_line, tail_r)):
        t = (tail_line[min(i + 1, len(tail_line) - 1)] - tail_line[max(i - 1, 0)]).normalized()
        a = t.cross(Vector((0, 0, 1))).normalized() if abs(t.z) < .95 else Vector((1, 0, 0)); b = t.cross(a)
        rings.append([bm.verts.new(q + (a * math.cos(k * math.pi / 5) + b * math.sin(k * math.pi / 5)) * r) for k in range(10)])
    for r0, r1 in zip(rings, rings[1:]):
        for k in range(10): bm.faces.new((r0[k], r0[(k + 1) % 10], r1[(k + 1) % 10], r1[k]))
    pm = painted.data; bm2 = bmesh.new(); bm2.from_mesh(pm)
    tmp = bpy.data.meshes.new('t'); bm.to_mesh(tmp); bm.free(); bm2.from_mesh(tmp); bm2.to_mesh(pm); bm2.free()
    bpy.data.meshes.remove(tmp)
obj = body_spheres(bool(tail_line)); me = obj.data
xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]; zs = [v.co.z for v in me.vertices]
s = H / (max(zs) - min(zs)); cx, cy, z0 = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)
for v in me.vertices:
    v.co = Vector(((v.co.x - cx) * s, (v.co.y - cy) * s, (v.co.z - z0) * s))
painted = bpy.data.objects.get('Painted')
if painted:                                    # the same normalisation, so the paintings line up
    for v in painted.data.vertices:
        v.co = Vector(((v.co.x - cx) * s, (v.co.y - cy) * s, (v.co.z - z0) * s))
    tail_line = [Vector(((q.x - cx) * s, (q.y - cy) * s, (q.z - z0) * s)) for q in tail_line]; tail_r = [r * s for r in tail_r]
xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]
box = [[min(xs), min(ys), 0.0], [max(xs), max(ys), H]]

# Colours: one hue per body part, shifting front to back, stripes across height, darker on the creature's right.
segs = [(n, fit(h) - Vector((cx, cy, z0)), fit(t) - Vector((cx, cy, z0))) for n, (h, t, _) in fam.BONES.items() if n in fam.THICK]
for i, (n, a, b) in enumerate(segs):
    segs[i] = (n, (a * s), (b * s))
if tail_line:
    segs += [('tail', a, b) for a, b in zip(tail_line, tail_line[1:])]


def seg_dist(p, a, b):
    ab = b - a; t = max(0.0, min(1.0, (p - a).dot(ab) / max(ab.length_squared, 1e-9)))
    return (a + ab * t - p).length


for m_ in [me] + ([painted.data] if painted else []):
    col = m_.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for v in m_.vertices:
        n = min(segs, key=lambda sg: seg_dist(v.co, sg[1], sg[2]))[0]
        hue = (hash(n.split('.')[0]) % 997) / 997.0
        hue = (hue + 0.12 * math.sin(v.co.y / H * 30)) % 1.0     # changes front to back too, as a real body's sides do
        stripe = 0.78 + 0.22 * math.sin(v.co.z / H * 40)
        side = 0.75 if v.co.x < 0 else 1.0
        r, g, b = colorsys.hsv_to_rgb(hue, 0.55, 0.85 * stripe * side)
        col.data[v.index].color = (r, g, b, 1)
    m_.color_attributes.active_color = col

for o in bpy.context.scene.objects: o.select_set(o is obj)
bpy.ops.export_scene.gltf(filepath=str(work / 'raw.glb'), export_format='GLB', use_selection=True, export_yup=True)

def project_px(q, cam, covered, px):
    from common import project
    u, v = project(tuple(q), cam); ppm = px[0] / (covered[1] - covered[0])
    return (u - covered[0]) * ppm, (covered[3] - v) * ppm


# ---- Stand-in paintings: off-centre, margins, the family's views. ----
regions = []
truth = {}
PAINTINGS = dict(fam.PAINTINGS)
if 'sides' in VARIANT: PAINTINGS.update({'left': 'body-left.png', 'right': 'body-right.png'})
if 'mirror' in VARIANT: PAINTINGS['left'] = 'body-left.png'      # the goblin template's way: one flank, shared
for cam, fname in PAINTINGS.items():
    u0, u1, v0, v1 = box_bounds(box, cam)
    du, dv = u1 - u0, v1 - v0
    size = (1024, 1536) if dv > du else (1536, 1024)
    scale = 0.8 * min(size[0] / du, size[1] / dv)            # creature fills 80% of the canvas
    cw, ch = size[0] / scale, size[1] / scale
    cu = (u0 + u1) / 2 - 0.04 * cw; cv = (v0 + v1) / 2 + 0.03 * ch   # nudged off-centre
    bounds = [cu - cw / 2, cu + cw / 2, cv - ch / 2, cv + ch / 2]
    only_visible([painted or obj])
    # Flat-lit, so a painted colour is the true colour and build.py's colour score measures only the projection.
    covered, px = render_ortho(cam, bounds, None, work / fname, mode='vertex_flat', size=size)
    if cam == 'left' and tail_line:          # the tail as someone would trace it: a few rough points
        rough = [tail_line[i] for i in (0, 6, 14, 22, 30, 40, 50, len(tail_line) - 1)]
        jit = [(1.5, -2), (-2, 1), (2, 2), (-1, -2), (2, 1), (-2, 2), (1, -1), (0, 0)]
        spec['rebuild'] = [{'name': 'tail', 'view': 'left', 'bones': ['tail1', 'tail2', 'tail3'],
                            'path': [[round(project_px(q, cam, covered, px)[0] + j[0], 1),
                                      round(project_px(q, cam, covered, px)[1] + j[1], 1)] for q, j in zip(rough, jit)]}]
        spec['testbed_tail'] = {'line': [[round(c, 4) for c in q] for q in tail_line], 'radii': [round(r, 4) for r in tail_r]}
    ppm = px[0] / (covered[1] - covered[0])
    truth[cam] = [round((u0 - covered[0]) * ppm, 2), round((covered[3] - v1) * ppm, 2), round(du * ppm, 2), round(dv * ppm, 2)]
    regions.append({'name': cam, 'painting': str((work / fname).relative_to(ROOT).as_posix()), 'camera': cam})

# The derived sides each family needs, as a real creature's spec would list them.
if FAMILY == 'quadruped':
    regions.append({'name': 'right', 'from': 'left', 'camera': 'right', 'mirror': True})
    regions.append({'name': 'bottom', 'from': 'top', 'camera': 'bottom', 'project': 'top', 'blur': 4, 'dark': 0.6})
if 'mirror' in VARIANT:          # as templates/goblin.json: the right flank reads the left's pixels, projected from the left
    for r in regions:
        if r['name'] == 'left': r['rect'] = [800, 0, 224, 1024]
    regions.append({'name': 'right', 'from': 'left', 'camera': 'right', 'project': 'left', 'rect': [800, 0, 224, 1024]})
spec['atlas'] = {'size': [1024, 1024], 'regions': regions, 'occlusion': 'occlusion' in VARIANT}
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
    # The goblin kits: every prop kind, each on its own stand-in painting (testbed_props.py).
    from testbed_props import build_kits
    if not VARIANT: spec['kits'] = build_kits(spec, work)

(work / 'spec.json').write_text(json.dumps(spec, indent=1))
print('TESTBED', FAMILY, 'box', [[round(a, 3) for a in c] for c in box], 'faces', len(me.polygons), 'true fits', truth, flush=True)
