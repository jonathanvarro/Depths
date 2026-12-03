"""The Executioner in 3D, step 3: axe, colours, rig and fight clips (owner, 2026-12-02).

SUPERSEDED: the live model is now built by tools/creatures_v2 (specs/executioner.json,
roles/executioner.py), which carries the fixed fall. Running this script restores the old fall,
in which the axe sinks through the floor.

    python -I tools/executioner_3d/textures.py
    blender -b --factory-startup -P tools/executioner_3d/shape.py -- RAW.glb build/local-executioner-v1/shape.blend
    blender -b --factory-startup -P tools/executioner_3d/rig.py -- build/local-executioner-v1

- The axe is rebuilt from the painting as its own rigid part: a blade plate cut to the painted
  outline (build/local-executioner-v1/axe.json), a haft and pommel, wearing the painted blade and
  the unrolled haft from the atlas.
- Colours: every body face takes the painting straight on (FRONT) or the darker blurred copy
  (BACK) by which way it faces, through the painting-to-body fit shared with textures.py.
- Rig: a plain 19-bone humanoid fitted to this body, plus the axe bone. Weights come from the
  distance to each bone (normalised by a per-bone reach, blended near joints), so the apron never
  follows the fists that rest on it.
- Clips are posed by placing the axe; both hands hold it through IK (they slide along the haft
  where a real swing would), then everything is baked to plain bone keys and the IK removed.
Writes art/enemies/executioner-v1/executioner.glb (+Z front, feet at y=0) and the editable
master (with the IK still live) to the given folder.
"""
import bpy, bmesh, json, math, sys, hashlib
from pathlib import Path
from mathutils import Vector, Matrix, Euler, Quaternion

ROOT = Path(__file__).resolve().parents[2]
work = Path(sys.argv[sys.argv.index('--') + 1])
OUT = ROOT / 'art/enemies/executioner-v1'
FPS = 24
SHIFT = Vector((0.13, 0, 0))            # centre his feet on the origin (the cut axe skewed the box)

# Painting <-> body (textures.py): painting box (x, y, w, h) spanning the body's box.
FIT = (-6, 59, 1020, 1427); HEIGHT = 2.15
ATLAS_W, ATLAS_H = 2048, 1024
FRONT_W = 732; BACK_X = 732
HAFT = {'x0': 12, 'x1': 840, 'y0': 831, 'slope': 0.137}
HAFT_AT = (1900, 0); BLADE_AT = (1464, 0); BLADE_CROP0 = (600, 740)
K = 620.0                                  # painting px per metre for the axe
GRIP_PX = 745                              # his left fist on the haft (painting X)
HAFT_DEPTH = -0.215                        # haft centre, metres in front of his middle

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.open_mainfile(filepath=str(work / 'shape.blend'))
body = bpy.data.objects['Body']; me = body.data
BOX_W = float(body['box_width'])


def paint_xy(x, z):
    return FIT[0] + (x / BOX_W + .5) * FIT[2], FIT[1] + (1 - z / HEIGHT) * FIT[3]


# ---- Body colours: front or back projection per face. ----
bm = bmesh.new(); bm.from_mesh(me)
uv = bm.loops.layers.uv.verify()
for f in bm.faces:
    back = f.normal.y > 0.0
    for loop in f.loops:
        X, Y = paint_xy(loop.vert.co.x, loop.vert.co.z)
        ax = (X - FIT[0]) / FIT[2] * FRONT_W + (BACK_X if back else 0)
        ay = (Y - FIT[1]) / FIT[3] * ATLAS_H
        loop[uv].uv = (ax / ATLAS_W, 1 - ay / ATLAS_H)


# ---- The axe, in the same (pre-shift) frame, placed where his fists hold it. ----
def haft_y(X):
    return HAFT['y0'] + HAFT['slope'] * X


GRIP_Y = haft_y(GRIP_PX)
LEFT_FIST = Vector((0.31, HAFT_DEPTH, 0.78))  # where the mesh's left fist grips


def axe_world(X, Y, depth=0.0):
    return Vector((LEFT_FIST.x + (X - GRIP_PX) / K, HAFT_DEPTH + depth, LEFT_FIST.z - (Y - GRIP_Y) / K))


def atlas_uv(ax, ay):
    return (ax / ATLAS_W, 1 - ay / ATLAS_H)


axe_faces = []
outline = json.loads((work / 'axe.json').read_text())['blade_outline']
T = 0.013                                   # half the blade's thickness
front_vs = [bm.verts.new(axe_world(X, Y, -T)) for X, Y in outline]
back_vs = [bm.verts.new(axe_world(X, Y, T)) for X, Y in outline]
px_of = {v: (X, Y) for (X, Y), v in zip(outline, front_vs)} | {v: (X, Y) for (X, Y), v in zip(outline, back_vs)}
f_front = bm.faces.new(front_vs); f_back = bm.faces.new(list(reversed(back_vs)))
sides = [bm.faces.new([front_vs[i], front_vs[i - 1], back_vs[i - 1], back_vs[i]]) for i in range(len(outline))]
tri = bmesh.ops.triangulate(bm, faces=[f_front, f_back], quad_method='BEAUTY', ngon_method='BEAUTY')
blade_faces = tri['faces'] + sides
for f in blade_faces:
    for loop in f.loops:
        X, Y = px_of[loop.vert]
        loop[uv].uv = atlas_uv(BLADE_AT[0] + X - BLADE_CROP0[0], BLADE_AT[1] + Y - BLADE_CROP0[1])
axe_faces += blade_faces
# Haft (8 sides) and a thicker pommel, unrolled strip across, painting X along.
h0 = (axe_world(HAFT['x1'], haft_y(HAFT['x1'])) - axe_world(HAFT['x0'], haft_y(HAFT['x0']))).normalized()
up0 = Vector((0, 0, 1)); up0 = (up0 - h0 * up0.dot(h0)).normalized(); side0 = h0.cross(up0)
rings = []
for X, r in [(HAFT['x0'], .03), (HAFT['x0'] + 4, .044), (110, .044), (116, .031), (HAFT['x1'], .031)]:
    c = axe_world(X, haft_y(X)); ring = []
    for i in range(9):
        a = 2 * math.pi * i / 8
        ring.append((bm.verts.new(c + r * (math.cos(a) * up0 + math.sin(a) * side0)), X, a))
    rings.append(ring)
for ra, rb in zip(rings, rings[1:]):
    for i in range(8):
        f = bm.faces.new([ra[i][0], ra[i + 1][0], rb[i + 1][0], rb[i][0]])
        for loop in f.loops:
            (v, X, a) = next(t for t in ra + rb if t[0] == loop.vert)
            col = 32 - 30 * math.cos(a)
            loop[uv].uv = atlas_uv(HAFT_AT[0] + col, HAFT_AT[1] + X - HAFT['x0'])
        axe_faces.append(f)
cap = bm.faces.new([t[0] for t in reversed(rings[0][:8])])
for loop in cap.loops: loop[uv].uv = atlas_uv(HAFT_AT[0] + 32, HAFT_AT[1] + 2)
axe_faces.append(cap)
bmesh.ops.recalc_face_normals(bm, faces=blade_faces)
bmesh.ops.recalc_face_normals(bm, faces=[f for f in axe_faces if f not in set(blade_faces)])
for v in bm.verts: v.co += SHIFT
bm.normal_update()
bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
mat = bpy.data.materials.new('Executioner'); mat.use_nodes = True
tex = mat.node_tree.nodes.new('ShaderNodeTexImage'); tex.image = bpy.data.images.load(str(OUT / 'executioner.png'))
mat.node_tree.links.new(tex.outputs['Color'], mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
me.materials.clear(); me.materials.append(mat)

# ---- Skeleton (post-shift metres; +X his left, -Y front, +Z up). ----
L0 = LEFT_FIST + SHIFT
R0 = axe_world(GRIP_PX - (0.84 * K), haft_y(GRIP_PX - 0.84 * K)) + SHIFT     # his right fist
J = {
    'root': ((0, 0, 0), (0, 0, .3), None),
    'hips': ((.03, .03, .98), (.03, .03, 1.18), 'root'),
    'spine': ((.03, .03, 1.18), (.03, .04, 1.40), 'hips'),
    'chest': ((.03, .04, 1.40), (0, 0, 1.62), 'spine'),
    'neck': ((0, 0, 1.62), (-.02, -.03, 1.72), 'chest'),
    'head': ((-.02, -.03, 1.72), (-.05, -.08, 2.10), 'neck'),
    'upper_arm.R': ((-.31, .03, 1.45), (-.43, .02, 1.18), 'chest'),
    'forearm.R': ((-.43, .02, 1.18), (-.41, -.12, .94), 'upper_arm.R'),
    'hand.R': ((-.41, -.12, .94), tuple(R0), 'forearm.R'),
    'upper_arm.L': ((.39, .03, 1.45), (.53, .02, 1.18), 'chest'),
    'forearm.L': ((.53, .02, 1.18), (.47, -.12, .92), 'upper_arm.L'),
    'hand.L': ((.47, -.12, .92), tuple(L0), 'forearm.L'),
    'thigh.R': ((-.17, .03, .92), (-.25, -.02, .48), 'hips'),
    'shin.R': ((-.25, -.02, .48), (-.34, 0, .13), 'thigh.R'),
    'foot.R': ((-.34, 0, .13), (-.37, -.2, .04), 'shin.R'),
    'thigh.L': ((.23, .03, .92), (.30, -.02, .48), 'hips'),
    'shin.L': ((.30, -.02, .48), (.35, 0, .13), 'thigh.L'),
    'foot.L': ((.35, 0, .13), (.37, -.2, .04), 'shin.L'),
}
H0 = (axe_world(HAFT['x1'], haft_y(HAFT['x1'])) - axe_world(HAFT['x0'], haft_y(HAFT['x0']))).normalized()
N0 = Vector((0, 1, 0))
REACH = {'hips': .45, 'spine': .45, 'chest': .45, 'neck': .25, 'head': .35, 'upper_arm.R': .16, 'upper_arm.L': .16,
         'forearm.R': .17, 'forearm.L': .17, 'hand.R': .11, 'hand.L': .11, 'thigh.R': .25, 'thigh.L': .25,
         'shin.R': .2, 'shin.L': .2, 'foot.R': .17, 'foot.L': .17}

arm_data = bpy.data.armatures.new('Executioner'); rig = bpy.data.objects.new('Executioner', arm_data)
bpy.context.scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig; rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
eb = arm_data.edit_bones
for name, (h, t, parent) in J.items():
    b = eb.new(name); b.head = Vector(h); b.tail = Vector(t); b.roll = 0
    if parent: b.parent = eb[parent]; b.use_connect = False
    b.use_deform = name != 'root'
axe = eb.new('axe'); axe.head = L0; axe.tail = L0 + H0 * .3; axe.roll = 0; axe.use_deform = True
for side, at in (('L', L0), ('R', R0)):
    hand = eb['hand.' + side]
    g = eb.new('grip.' + side); g.head = at; g.tail = at + (hand.tail - hand.head); g.roll = hand.roll
    g.parent = axe; g.use_deform = False
bpy.ops.object.mode_set(mode='OBJECT')

# ---- Weights. ----
axe_verts = set()
# The axe's vertices are the ones inside the haft/blade volume we just built: find them by
# connectivity from the blade/haft faces (they are separate islands from the body).
adj = {}
for e in me.edges:
    a, b = e.vertices; adj.setdefault(a, []).append(b); adj.setdefault(b, []).append(a)
seen = set(); parts = []
for v in range(len(me.vertices)):
    if v in seen: continue
    stack = [v]; part = []; seen.add(v)
    while stack:
        u = stack.pop(); part.append(u)
        for w in adj.get(u, []):
            if w not in seen: seen.add(w); stack.append(w)
    parts.append(part)
parts.sort(key=len, reverse=True)
for p in parts[1:]: axe_verts.update(p)
groups = {n: body.vertex_groups.new(name=n) for n in list(REACH) + ['axe']}


def seg_dist(p, a, b):
    ab = b - a; t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (a + ab * t - p).length


segs = {n: (Vector(J[n][0]), Vector(J[n][1])) for n in REACH}
for v in me.vertices:
    if v.index in axe_verts:
        groups['axe'].add([v.index], 1.0, 'REPLACE'); continue
    nd = {n: seg_dist(v.co, a, b) / REACH[n] for n, (a, b) in segs.items()}
    best = min(nd.values()); BLEND = .3
    ws = {n: (best + BLEND - d) / BLEND for n, d in nd.items() if d < best + BLEND}
    total = sum(ws.values())
    for n, w in ws.items():
        groups[n].add([v.index], w / total, 'REPLACE')
body.parent = rig
mod = body.modifiers.new('Armature', 'ARMATURE'); mod.object = rig

# ---- IK: both hands hold the axe. ----
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='POSE')
for pb in rig.pose.bones: pb.rotation_mode = 'QUATERNION'
for side in 'LR':
    ik = rig.pose.bones['hand.' + side].constraints.new('IK')
    ik.name = 'IK'; ik.target = rig; ik.subtarget = 'grip.' + side; ik.chain_count = 3; ik.use_rotation = True
bpy.ops.object.mode_set(mode='OBJECT')
REST = {pb.name: pb.bone.matrix_local.to_3x3() for pb in rig.pose.bones}
HEAD = {pb.name: pb.bone.head_local.copy() for pb in rig.pose.bones}


def frame_of(h, n):
    h = Vector(h).normalized(); n = Vector(n); n = (n - h * n.dot(h)).normalized()
    return Matrix((h, n, h.cross(n))).transposed()


B0 = frame_of(H0, N0)
SPAN = (R0 - L0).length                     # rest distance between the fists along the haft


def local_rot(name, D):
    R = REST[name]
    return (R.inverted() @ D @ R).to_quaternion()


def euler(deg):
    return Euler([math.radians(a) for a in deg], 'XYZ').to_matrix()


def apply(p):
    """Pose dict -> pose bones. Keys: bone -> euler degrees (armature axes); 'hips_loc',
    'root_loc'; 'axe': ('hands', right_fist, left_fist, blade_normal) or
    (right_fist, haft_dir, blade_normal, fists_apart); 'ik'."""
    for pb in rig.pose.bones:
        pb.location = (0, 0, 0); pb.rotation_quaternion = (1, 0, 0, 0)
    for name, val in p.items():
        if name in rig.pose.bones and name != 'axe':
            rig.pose.bones[name].rotation_quaternion = local_rot(name, euler(val))
    for name in ('hips', 'root'):
        if name + '_loc' in p:
            rig.pose.bones[name].location = REST[name].inverted() @ Vector(p[name + '_loc'])
    spec = p.get('axe', (R0, H0, N0, SPAN))
    if spec[0] == 'hands':                         # the haft runs from his right fist to his left
        _, rf, lf, n = spec; rf = Vector(rf); h = Vector(lf) - rf; apart = h.length
    else:
        rf, h, n, apart = spec
    h = Vector(h).normalized(); D = frame_of(h, n) @ B0.inverted()
    origin = Vector(rf) + h * SPAN                 # the axe bone sits at the rest left-fist point
    ab = rig.pose.bones['axe']
    ab.rotation_quaternion = local_rot('axe', D)
    ab.location = REST['axe'].inverted() @ (origin - HEAD['axe'])
    gl = rig.pose.bones['grip.L']
    gl.location = REST['grip.L'].inverted() @ (B0 @ Vector((apart - SPAN, 0, 0)))   # slide toward the right fist
    for side in 'LR':
        rig.pose.bones['hand.' + side].constraints['IK'].influence = p.get('ik', 1.0)


def key(f):
    for pb in rig.pose.bones:
        pb.keyframe_insert('location', frame=f); pb.keyframe_insert('rotation_quaternion', frame=f)
    for side in 'LR':
        rig.pose.bones['hand.' + side].constraints['IK'].keyframe_insert('influence', frame=f)


def N(*v):
    return Vector(v).normalized()


def mirror(p):
    """His other side: x flips, yaw and roll flip."""
    q = {}
    for k, v in p.items():
        k2 = k.replace('.L', '.X').replace('.R', '.L').replace('.X', '.R')
        if k == 'axe' and v[0] == 'hands':
            q[k] = ('hands', Vector((-v[1][0] + .06, v[1][1], v[1][2])), Vector((-v[2][0] + .06, v[2][1], v[2][2])), Vector((v[3][0], -v[3][1], -v[3][2])))
        elif k == 'axe':
            rf, h, n, apart = v
            q[k] = (Vector((-rf[0] + .06, rf[1], rf[2])), Vector((-h[0], h[1], h[2])), Vector((n[0], -n[1], -n[2])), apart)
        elif k.endswith('_loc'):
            q[k] = (-v[0], v[1], v[2])
        elif k == 'ik':
            q[k] = v
        else:
            q[k2] = (v[0], -v[1], -v[2])
    return q


def plus(base, **extra):
    p = dict(base); p.update(extra); return p


REST_AXE = (R0, H0, N0, SPAN)
STAND = {}
# Wind-ups (combat_state.gd WINDUPS): one held pose each, breathing.
def hands(r, l, n):
    return ('hands', Vector(r), Vector(l), Vector(n))


FLAT = (0, -.6, .8)    # a sweep's blade, tilted toward the party so it reads from in front
# Hands are placed within reach of the (posed) shoulders, about 0.65 m at most; the axe follows.
WIND_R = {'axe': hands((-.20, -.20, 1.10), (-.30, .05, 1.25), FLAT),
          'chest': (-5, 0, -40), 'spine': (0, 0, -10), 'head': (0, 0, 25), 'thigh.R': (-8, 0, 0)}
WIND_L = mirror(WIND_R)
CROUCH = {'hips_loc': (0, 0, -.12), 'thigh.R': (-30, 0, 0), 'thigh.L': (-30, 0, 0), 'shin.R': (40, 0, 0), 'shin.L': (40, 0, 0)}
WIND_BACK = plus(CROUCH, axe=hands((-.10, -.35, .95), (-.30, -.05, 1.0), (0, 0, 1)),
                 chest=(20, 0, -40), spine=(5, 0, -10), head=(-20, 0, 35))
WIND_BRACE = {'axe': (Vector((-.20, -.38, 1.15)), N(1, 0, -.1), Vector((0, 1, 0)), .55), 'hips_loc': (0, -.05, -.04),
              'chest': (25, 0, 10), 'spine': (10, 0, 0), 'head': (-25, 0, -5), 'thigh.R': (-20, 0, 0), 'shin.R': (15, 0, 0),
              'thigh.L': (10, 0, 0)}
ATTACK_UP = {'axe': hands((-.15, -.20, 1.20), (-.22, .06, 1.42), (-1, 0, 0)), 'chest': (-8, 0, -10), 'head': (5, 0, 8)}
ATTACK_HIT = {'axe': hands((0, -.25, 1.08), (.12, -.52, 1.0), (1, 0, 0)), 'chest': (25, 0, 5), 'spine': (10, 0, 0), 'head': (-15, 0, 0)}
ATTACK_DOWN = {'axe': hands((.05, -.25, 1.0), (.15, -.48, .92), (1, 0, 0)), 'chest': (28, 0, 5), 'spine': (10, 0, 0),
               'head': (-18, 0, 0), 'hips_loc': (0, 0, -.04)}
SWEEP = [(4, {'axe': hands((0, -.30, 1.12), (-.20, -.45, 1.15), FLAT), 'chest': (5, 0, -25), 'head': (0, 0, 20)}),
         (7, {'axe': hands((.02, -.22, 1.12), (.08, -.50, 1.10), FLAT), 'chest': (8, 0, -10), 'spine': (0, 0, 0)}),
         (11, {'axe': hands((.15, -.25, 1.05), (.42, -.25, 1.05), FLAT), 'chest': (5, 0, 25), 'spine': (0, 0, 10), 'head': (0, 0, -15)})]
SWEEP_R = [(0, WIND_R)] + SWEEP + [(18, STAND)]


def lowered(p, dz):
    q = plus(CROUCH, **{k: v for k, v in p.items()})
    _, r, l, n = q['axe']; q['axe'] = hands(r + Vector((0, 0, dz)), l + Vector((0, 0, dz)), n)
    q['chest'] = (q.get('chest', (0, 0, 0))[0] + 15, q.get('chest', (0, 0, 0))[1], q.get('chest', (0, 0, 0))[2])
    q['head'] = (-20, 0, -q['chest'][2] * .8)
    return q


SWEEP_BACK = [(0, WIND_BACK)] + [(f, lowered(p, -.2)) for f, p in SWEEP] + [(18, STAND)]
CHARGE = [(0, WIND_BRACE),
          (5, plus(WIND_BRACE, root_loc=(0, -.25, 0), chest=(30, 0, 10))),
          (7, plus(WIND_BRACE, root_loc=(0, -.40, 0), chest=(32, 0, 5), axe=(Vector((-.20, -.45, 1.15)), N(1, 0, -.1), Vector((0, 1, 0)), .55))),
          (12, plus(WIND_BRACE, root_loc=(0, -.15, 0))),
          (18, STAND)]
RECOVER = {'axe': (Vector((.05, -.35, 1.32)), N(.05, -.25, -1), Vector((-1, 0, 0)), .12), 'chest': (15, 0, 0), 'spine': (8, 0, 0), 'head': (-10, 0, 0)}
PINNED = {'hips': (-8, 0, 0), 'chest': (-10, 0, 0), 'head': (-20, 0, 0),
          'axe': (R0 + Vector((0, 0, .08)), H0, N0, SPAN)}


def breathing(pose, amount=2.0, frames=24):
    heave = plus(pose, chest=tuple(a + b for a, b in zip(pose.get('chest', (0, 0, 0)), (-amount, 0, 0))))
    return [(0, pose), (frames // 2, heave), (frames, pose)]


def jitter(pose):
    out = []
    for i, (yaw, roll, dz) in enumerate([(0, 0, 0), (6, 8, .03), (-4, -6, -.02), (5, 4, .02), (0, 0, 0)]):
        q = dict(pose)
        q['chest'] = (pose['chest'][0], roll * .5, yaw); q['head'] = (pose['head'][0], roll, -yaw)
        rf, h, n, apart = pose['axe']; q['axe'] = (rf + Vector((0, 0, dz)), h, n, apart)
        out.append((i * 6, q))
    return out


WALK = []
for f, sign, lift in [(0, 1, 0), (6, 0, 1), (12, -1, 0), (18, 0, -1), (24, 1, 0)]:
    p = {'thigh.L': (-20 * sign, 0, 0), 'thigh.R': (20 * sign, 0, 0), 'hips_loc': (0, 0, -.02 if sign else .02),
         'chest': (3, 0, 4 * sign)}
    if lift > 0: p['shin.R'] = (35, 0, 0); p['thigh.R'] = (-10, 0, 0)
    if lift < 0: p['shin.L'] = (35, 0, 0); p['thigh.L'] = (-10, 0, 0)
    if sign > 0: p['shin.R'] = (15, 0, 0)
    if sign < 0: p['shin.L'] = (15, 0, 0)
    WALK.append((f, p))

FALL = [(0, {}),
        (3, {'ik': 1.0, 'hips_loc': (0, 0, -.06), 'chest': (5, 0, 0)}),
        (6, {'ik': 0.0, 'hips_loc': (0, 0, -.14), 'thigh.R': (-20, 0, 0), 'thigh.L': (-20, 0, 0), 'shin.R': (35, 0, 0), 'shin.L': (35, 0, 0),
             'chest': (10, 0, 0), 'upper_arm.R': (0, -30, 0), 'upper_arm.L': (0, 30, 0),
             'axe': (R0 + Vector((.1, -.15, -.15)), N(1, -.3, -.4), N0, SPAN)}),
        (12, {'ik': 0.0, 'root': (-45, 0, 0), 'hips_loc': (0, 0, -.10), 'thigh.R': (-15, 0, 0), 'thigh.L': (-15, 0, 0), 'shin.R': (25, 0, 0),
              'shin.L': (25, 0, 0), 'chest': (-10, 0, 0), 'head': (-15, 0, 0), 'upper_arm.R': (0, -60, 0), 'upper_arm.L': (0, 60, 0),
              'axe': (Vector((-.05, -.65, .35)), N(1, -.3, -.6), N0, SPAN)}),
        (17, {'ik': 0.0, 'root': (-88, 0, 0), 'root_loc': (0, 0, .2), 'chest': (-5, 0, 0), 'head': (-25, 0, 10),
              'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0), 'thigh.R': (-10, 0, 0), 'shin.R': (10, 0, 0),
              'axe': (Vector((-.05, -.70, .04)), N(1, -.4, 0), Vector((0, 0, 1)), SPAN)}),
        (20, {'ik': 0.0, 'root': (-84, 0, 0), 'root_loc': (0, 0, .22), 'chest': (-5, 0, 0), 'head': (-20, 0, 10),
              'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0), 'thigh.R': (-10, 0, 0), 'shin.R': (10, 0, 0),
              'axe': (Vector((-.05, -.70, .07)), N(1, -.4, 0), Vector((0, 0, 1)), SPAN)}),
        (26, {'ik': 0.0, 'root': (-88, 0, 0), 'root_loc': (0, 0, .2), 'chest': (-5, 0, 0), 'head': (-25, 0, 15),
              'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0), 'thigh.R': (-10, 0, 0), 'shin.R': (10, 0, 0),
              'axe': (Vector((-.05, -.70, .04)), N(1, -.4, 0), Vector((0, 0, 1)), SPAN)})]

CLIPS = {
    'idle': breathing(STAND, 2.0, 48),
    'walk': WALK,
    'attack': [(0, STAND), (4, ATTACK_UP), (7, ATTACK_HIT), (11, ATTACK_DOWN), (18, STAND)],
    'heavy': SWEEP_R,
    'heavy-right': SWEEP_R,
    'heavy-left': [(f, mirror(p)) for f, p in SWEEP_R],
    'heavy-back': SWEEP_BACK,
    'heavy-brace': CHARGE,
    'wind-up': breathing(WIND_R, 3.0),
    'wind-up-right': breathing(WIND_R, 3.0),
    'wind-up-left': breathing(WIND_L, 3.0),
    'wind-up-back': breathing(WIND_BACK, 3.0),
    'wind-up-brace': breathing(WIND_BRACE, 3.0),
    'hurt': [(0, STAND), (3, {'chest': (-12, 0, 0), 'head': (-15, 0, 0), 'spine': (-5, 0, 0), 'hips_loc': (0, .04, 0),
                              'axe': (R0 + Vector((0, .05, .04)), H0, N0, SPAN)}), (12, STAND)],
    'recover': breathing(RECOVER, 4.0),
    'pinned': jitter(PINNED),
    'fall': FALL,
}

def to_hands(spec):
    if spec[0] == 'hands':
        return Vector(spec[1]), Vector(spec[2]), Vector(spec[3])
    rf, h, n, apart = spec
    return Vector(rf), Vector(rf) + Vector(h).normalized() * apart, Vector(n)


def blend(a, b, t):
    """Pose between two keys: angles and offsets straight across, the axe by its two fists (so
    both stay within reach on the way, instead of the axe swinging through a shortcut)."""
    out = {}
    for k in set(a) | set(b):
        if k == 'axe':
            ra, la, na = to_hands(a.get('axe', REST_AXE)); rb, lb, nb = to_hands(b.get('axe', REST_AXE))
            n = na.normalized().lerp(nb.normalized(), t)
            out[k] = ('hands', ra.lerp(rb, t), la.lerp(lb, t), n if n.length > .2 else nb)
        elif k == 'ik':
            out[k] = a.get(k, 1.0) * (1 - t) + b.get(k, 1.0) * t
        else:
            va, vb = a.get(k, (0, 0, 0)), b.get(k, (0, 0, 0))
            out[k] = tuple(x * (1 - t) + y * t for x, y in zip(va, vb))
    return out


def frames(keys):
    """Every frame of a clip, eased between its keys."""
    for (fa, a), (fb, b) in zip(keys, keys[1:]):
        for f in range(fa, fb):
            t = (f - fa) / (fb - fa); yield f, blend(a, b, t * t * (3 - 2 * t))
    yield keys[-1]


rig.animation_data_create()
actions = {}
bpy.context.view_layer.objects.active = rig
for name, keys in CLIPS.items():
    act = bpy.data.actions.new(name); act.use_fake_user = True
    rig.animation_data.action = act
    for f, p in frames(keys):
        apply(p); key(f)
    actions[name] = (act, keys[-1][0])
# Master keeps the live IK; the export bakes it into bone keys.
bpy.ops.wm.save_as_mainfile(filepath=str(work / 'executioner-master.blend'))
bpy.ops.object.mode_set(mode='POSE')
bpy.ops.pose.select_all(action='SELECT')
for name, (act, end) in actions.items():
    rig.animation_data.action = act
    bpy.ops.nla.bake(frame_start=0, frame_end=end, only_selected=False, visual_keying=True, clear_constraints=False,
                     use_current_action=True, bake_types={'POSE'})
bpy.ops.object.mode_set(mode='OBJECT')
for side in 'LR':
    pb = rig.pose.bones['hand.' + side]; pb.constraints.remove(pb.constraints['IK'])
for act, _ in actions.values():
    for fc in [fc for fc in act.fcurves if 'constraints' in fc.data_path] if hasattr(act, 'fcurves') else []:
        act.fcurves.remove(fc)
rig.animation_data.action = actions['idle'][0]
bpy.context.scene.render.fps = FPS
for o in bpy.context.scene.objects: o.select_set(o in (rig, body))
bpy.context.view_layer.objects.active = rig
target = OUT / 'executioner.glb'
bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=True, export_yup=True,
                          export_image_format='NONE', export_animations=True, export_animation_mode='ACTIONS',
                          export_force_sampling=True, export_skins=True)
bpy.ops.wm.save_as_mainfile(filepath=str(work / 'executioner-baked.blend'))
tris = sum(len(p.vertices) - 2 for p in me.polygons)
(OUT / 'catalog.json').write_text(json.dumps({
    'source': 'Owner-approved painting art/source/jail-execution-sharp-v3/06-executioner-undead-study.png -> TripoSG '
              '(local ComfyUI, seed 7, shape only) -> tools/executioner_3d/shape.py (axe cut away, cleaned) -> '
              'textures.py (colours from the painting, axe painted out) -> rig.py (axe rebuilt from the painting, '
              'rig, weights, clips). No AI texturer.',
    'runtime': 'One skinned mesh, one opaque material (executioner.tres, 2048x1024 painted atlas); +Z front, feet at y=0.',
    'model': 'res://art/enemies/executioner-v1/executioner.glb', 'triangles': tris, 'bones': len(arm_data.bones),
    'height_m': HEIGHT, 'fps': FPS,
    'clips': {n: round(e / FPS, 3) for n, (a, e) in actions.items()},
    'sha256': hashlib.sha256(target.read_bytes()).hexdigest()}, indent=2) + '\n')
print('RIGGED', tris, 'tris', len(arm_data.bones), 'bones', len(actions), 'clips', flush=True)
