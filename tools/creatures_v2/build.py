"""Creature pipeline step 4 (#356): colours, carried things, family rig, clips and export.

    blender -b --factory-startup -P tools/creatures_v2/build.py -- SPEC

Needs WORK/body.blend (shape.py, then rebuild.py) and WORK/atlas.json + OUT/<name>.png (atlas.py).
- Colours: each body face takes the atlas region whose view it faces most, projected straight
  through that view (no painting is stretched round a corner it doesn't show).
- Carried things (spec["props"]) are rebuilt from their own paintings as rigid parts in the same
  mesh and draw: "plate" parts are cut to the painted outline with a thickness, "tube" parts are
  hafts/handles with their painted surface unrolled onto them. Painting pixels become metres
  through "px_per_m", "anchor_px" (painting) and "anchor" (metres, before the shift).
  "hold": {"kind": "hand", "hand": "hand.R"} rides on one hand; {"kind": "two_hands", "lead": "R",
  "anchor": "L", "lead_px": X, "normal": [x, y, z]} is held in both fists through IK (the anchor
  fist sits at "anchor", the lead fist on the tube's line at painting X "lead_px").
  A prop painted on its own canvas (a goblin's knife, shield, helm, bow, drum, staff) gives
  "mount": {"bone", "grip_px": [x, y], "along": 0.6, "turn": [rx, ry, rz] degrees, "offset": [x, y, z]}
  instead of anchor/anchor_px: laid out as painted (seen from the front), turned about its grip
  pixel, then set on that point of the fitted bone and carried by it.
  More part kinds: plate "bulge" (metres; a domed front, for shields), "rod" (a round part along
  a painted line, its thickness from the painting's outline or fixed: hafts, beaters, a bow string)
  and "lathe" (turned round the painting's vertical axis from its outline: helms, drums).
- Rig: the family skeleton (families/<family>.py), fitted to the raw box, unless the spec gives
  measured "rig": {"joints", "reach"}. "@grip.R" in a joint means the lead grip point.
- Weights: distance to each bone, scaled by how far that bone reaches, blended near joints;
  carried parts follow only their own bone.
- Clips: roles/<role>.py if it exists, else the family's clips for that role. Every frame is
  keyed; two-hand IK and planted feet (family PLANT, unless spec "plant_feet" is false) are
  baked to plain bone keys and removed. A floor guard lifts any frame where the body would dip
  under the floor (spec "floor_guard", default on).
Writes OUT/<name>.glb (+Z front, feet at y=0), catalog.json, and with spec["godot"] the .tres
material and .tscn scene; WORK/<name>-master.blend (IK live) and <name>-baked.blend.
"""
import bpy, bmesh, json, math, sys, hashlib, importlib
from pathlib import Path
from types import SimpleNamespace
from mathutils import Vector, Matrix, Euler
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, rel, work_dir, out_dir, camera, box_bounds, blender_args, TOOLS, ROOT, props_of
from posing import Poser, FPS

spec = load_spec(blender_args()[0])
work = work_dir(spec); OUT = out_dir(spec); NAME = spec['name']
mapping = json.loads((work / 'atlas.json').read_text())
box = json.loads((work / 'shape.json').read_text())['box']
family = importlib.import_module('families.' + spec['family'])
role_mod = importlib.import_module('roles.' + spec['role']) if (TOOLS / 'roles' / (spec.get('role', '') + '.py')).exists() else None
(x0, y0, z0), (x1, y1, z1) = box
W, D, H = x1 - x0, y1 - y0, z1 - z0
SHIFT = Vector(spec.get('shift', (0, 0, 0)))
AW, AH = mapping['size']

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.open_mainfile(filepath=str(work / 'body.blend'))
if 'Raw' in bpy.data.objects:
    bpy.data.objects.remove(bpy.data.objects['Raw'])
body = bpy.data.objects['Body']; me = body.data
rebuilt = json.loads((work / 'rebuild.json').read_text())['parts'] if (work / 'rebuild.json').exists() else []
TUBE = sum(p.get('tube_verts', 0) for p in rebuilt)     # rebuild.py appends its tubes last
TRUNK_Y = [v.co.y for v in me.vertices[:len(me.vertices) - TUBE]] if TUBE else None
FLOOR_PARTS = []                 # (bones, [vertex indices from each bone's first ring to the tip])
_at = len(me.vertices) - TUBE
for part in rebuilt:
    n = part['tube_verts']
    if part.get('floor', True) and part['bones']:
        nb = len(part['bones'])
        FLOOR_PARTS.append((part['bones'], [list(range(_at + (part['rings'] * i // nb) * part['sides'], _at + n)) for i in range(nb)]))
    _at += n


def atlas_uv(ax, ay):
    return (ax / AW, 1 - ay / AH)


# ---- Body colours: one view per face. ----
regions = []
for r in mapping['regions']:
    facing = Vector(camera(r['camera'])[0]); f, up, right = (Vector(a) for a in camera(r['project']))
    regions.append((facing, up, right, box_bounds(box, r['project']), r['rect']))
bm = bmesh.new(); bm.from_mesh(me)
uv = bm.loops.layers.uv.verify()
OCCLUSION = spec['atlas'].get('occlusion', False)
if OCCLUSION:
    # A face takes the view it faces most that can see it: with side paintings, the arm hides the
    # flank behind it, which would otherwise get the arm's colours. A face no view sees keeps the
    # one it faces most.
    from mathutils.bvhtree import BVHTree
    bm.faces.ensure_lookup_table(); tree = BVHTree.FromBMesh(bm); eps = 0.002 * spec['height']
seen_by = {'blocked': 0}
# "prefer" {camera: bonus}: a face turns to a less favoured painting only once it faces that one by
# more than the bonus. The front painting holds the face; a side painting's profile eye and mouth
# landing on the cheeks make a second, partial face.
PREFER = [spec['atlas'].get('prefer', {}).get(r['camera'], 0.0) for r in mapping['regions']]
# "occlusion_below" (fraction of height): occlusion is for arms hiding the body. Above it (the head)
# a face's own nose would "hide" its cheek from the front and hand it the side painting's profile.
OCC_TOP = spec['atlas'].get('occlusion_below', 99) * spec['height']
# "normal_radius" (fraction of height): choose by the surface's direction averaged over that radius,
# not each triangle's own. TripoSG's lumpy surfaces otherwise flip triangle by triangle between paintings.
NR = spec['atlas'].get('normal_radius', 0) * spec['height']
facing_of = {}
bm.faces.ensure_lookup_table()
for fc in bm.faces:
    if not NR: facing_of[fc] = fc.normal; continue
    c0 = fc.calc_center_median(); acc = fc.normal * fc.calc_area(); seen = {fc}; ring = [fc]
    while ring:
        nxt = []
        for f in ring:
            for e in f.edges:
                for g in e.link_faces:
                    if g not in seen and g.normal.dot(fc.normal) > 0 and (g.calc_center_median() - c0).length < NR:
                        seen.add(g); nxt.append(g); acc += g.normal * g.calc_area()
        ring = nxt
    facing_of[fc] = acc.normalized() if acc.length > 1e-12 else fc.normal
# "face" {"below": fraction of height, "depth": fraction of the head's depth, "prefer": {camera: bonus}}:
# the front of the head (above "below", within "depth" of its front) favours these paintings more.
# A side painting's profile eye and the front painting's eye both show around 45 degrees as a second,
# partial face; with a stronger front preference the side painting colours only the parts of the
# face turned well to the side, where it shows cheek and temple.
FACE = spec['atlas'].get('face')
if FACE:
    FACE_TOP = FACE['below'] * spec['height']
    _hy = [v.co.y for v in bm.verts if v.co.z >= FACE_TOP]
    FACE_Y = min(_hy) + FACE.get('depth', 0.4) * (max(_hy) - min(_hy))
    FACE_PREFER = [FACE.get('prefer', {}).get(r['camera'], 0.0) for r in mapping['regions']]
in_face = lambda c: bool(FACE) and c.z >= FACE_TOP and c.y < FACE_Y
choice = {}; allowed = {}
for fc in bm.faces:
    fn = facing_of[fc]
    bonus = [PREFER[i] + (FACE_PREFER[i] if in_face(fc.calc_center_median()) else 0.0) for i in range(len(regions))]
    order = sorted(range(len(regions)), key=lambda i: (-(fn.dot(regions[i][0]) + bonus[i]), i))
    best = order[0]
    if OCCLUSION and fc.calc_center_median().z < OCC_TOP:
        c = fc.calc_center_median(); ok = []
        for i in order:
            if fn.dot(regions[i][0]) < 0.05: continue
            if tree.ray_cast(c + fc.normal * eps, regions[i][0])[0] is None: ok.append(i)
        if ok:
            if ok[0] != best: seen_by['blocked'] += 1
            best = ok[0]
        allowed[fc] = set(ok) or {best}
    choice[fc] = best
SMOOTH = spec['atlas'].get('smooth', 0)
for _ in range(SMOOTH):
    # Patches, not a patchwork: a face takes the painting most of its neighbours (by area) use, if
    # that painting can see it, so the seams between paintings run in lines.
    new_ = {}
    for fc in bm.faces:
        votes = {}
        for e in fc.edges:
            for g in e.link_faces:
                if g is not fc: votes[choice[g]] = votes.get(choice[g], 0) + g.calc_area()
        top = max(votes, key=votes.get) if votes else choice[fc]
        ok = allowed.get(fc, {i for i in range(len(regions)) if facing_of[fc].dot(regions[i][0]) >= 0.05} or {choice[fc]})
        new_[fc] = top if top in ok and votes[top] > 0.5 * sum(votes.values()) else choice[fc]
    choice = new_
for fc in bm.faces:
    _, up, right, (u0, u1, v0, v1), (rx, ry, rw, rh) = regions[choice[fc]]
    for loop in fc.loops:
        u = loop.vert.co.dot(right); v = loop.vert.co.dot(up)
        loop[uv].uv = atlas_uv(rx + (u - u0) / (u1 - u0) * rw, ry + (v1 - v) / (v1 - v0) * rh)


if OCCLUSION: print('OCCLUSION', seen_by['blocked'], 'of', len(bm.faces), 'faces take a view that sees them, not the one they face most', flush=True)
if spec.get('testbed_colours'):
    # Testbed only: the raw shape carries the true colours. Each face's painted colour (the atlas at
    # its UV centre) against the true colour there, by area; "between" are faces no painting faces
    # squarely (at most 0.8 of the way), where a missing view shows.
    import numpy as np
    from mathutils.kdtree import KDTree
    bpy.ops.import_scene.gltf(filepath=str(ROOT / spec['raw']))
    truth = next(o for o in bpy.context.selected_objects if o.type == 'MESH')
    ca = truth.data.color_attributes[0]; tm = truth.matrix_world
    tcol = [None] * len(truth.data.vertices)           # per vertex, whichever domain the import used
    if ca.domain == 'CORNER':
        for l in truth.data.loops: tcol[l.vertex_index] = ca.data[l.index].color[:3]
    else:
        for v in truth.data.vertices: tcol[v.index] = ca.data[v.index].color[:3]
    kd = KDTree(len(truth.data.vertices))
    for v in truth.data.vertices: kd.insert(tm @ v.co, v.index)
    kd.balance()
    ti = bpy.data.images.load(str(OUT / mapping['image']))
    px = np.array(ti.pixels[:]).reshape(ti.size[1], ti.size[0], 4)
    lin = lambda c: [x / 12.92 if x <= 0.04045 else ((x + .055) / 1.055) ** 2.4 for x in c]   # image is sRGB, colour attribute linear
    err_all = err_between = area_all = area_between = far = err_sq = area_sq = 0.0; halves = [[0.0, 0.0], [0.0, 0.0]]
    for fc in bm.faces:
        u = sum(l[uv].uv.x for l in fc.loops) / len(fc.loops); v = sum(l[uv].uv.y for l in fc.loops) / len(fc.loops)
        got = lin(px[min(ti.size[1] - 1, max(0, int(v * ti.size[1]))), min(ti.size[0] - 1, max(0, int(u * ti.size[0])))][:3])
        hit = kd.find(fc.calc_center_median()); want = tcol[hit[1]]; far = max(far, hit[2])
        e = sum((a - b) ** 2 for a, b in zip(got, want)) ** .5; a_ = fc.calc_area()
        err_all += e * a_; area_all += a_
        h_ = halves[fc.calc_center_median().x < 0]; h_[0] += e * a_; h_[1] += a_   # its left (+X), its right
        if max(fc.normal.dot(r[0]) for r in regions) < 0.8: err_between += e * a_; area_between += a_
        else:
            err_sq += e * a_; area_sq += a_
    print('COLOURS error %.4f overall, %.4f square-on, %.4f between views (%.0f%% of the surface), its left half %.4f, right half %.4f; truth up to %.3f m away'
          % (err_all / area_all, err_sq / max(area_sq, 1e-9), err_between / max(area_between, 1e-9), 100 * area_between / area_all,
             halves[0][0] / halves[0][1], halves[1][0] / halves[1][1], far), flush=True)
    bpy.data.objects.remove(truth)

# ---- Carried things, in the shape's frame (before the shift). ----
props = []          # (spec, set of BMVerts, info)
held = None
for p, pm in zip(props_of(spec), mapping['props']):
    K = p['px_per_m']; mount = p.get('mount')
    if mount: (ax, ay), A = mount['grip_px'], Vector()      # placed on its bone once the rig is fitted
    else: (ax, ay), A = p['anchor_px'], Vector(p['anchor'])
    plane = p.get('plane', 'front')
    ex, en = {'front': (Vector((1, 0, 0)), Vector((0, 1, 0))), 'side': (Vector((0, -1, 0)), Vector((1, 0, 0)))}[plane]

    def world(X, Y, depth=0.0, A=A, ax=ax, ay=ay, K=K, ex=ex, en=en):
        return A + ex * ((X - ax) / K) + en * depth + Vector((0, 0, -(Y - ay) / K))
    verts = set(); line = None; info = {}
    for part, got in zip(p['parts'], pm['parts']):
        if part['kind'] == 'plate' and part.get('bulge'):
            # A domed front: the outline drawn in towards its middle in rings, pushed forward.
            outline = got['outline']; T = part.get('thickness', 0.02) / 2; B = part['bulge']; R = part.get('bulge_rings', 4)
            cx_ = sum(o[0] for o in outline) / len(outline); cy_ = sum(o[1] for o in outline) / len(outline)
            px_of = {}; rings_ = []
            for m in range(R):
                s = 1 - m / R; ring = []
                for X, Y in outline:
                    X2, Y2 = cx_ + (X - cx_) * s, cy_ + (Y - cy_) * s
                    v = bm.verts.new(world(X2, Y2, -T - B * (1 - s * s))); px_of[v] = (X2, Y2); ring.append(v)
                rings_.append(ring)
            mid = bm.verts.new(world(cx_, cy_, -T - B)); px_of[mid] = (cx_, cy_)
            bv = [bm.verts.new(world(X, Y, T)) for X, Y in outline]
            for v, (X, Y) in zip(bv, outline): px_of[v] = (X, Y)
            n_ = len(outline); faces = []
            for ra, rb in zip(rings_, rings_[1:]):
                faces += [bm.faces.new([ra[i], ra[i - 1], rb[i - 1], rb[i]]) for i in range(n_)]
            faces += [bm.faces.new([rings_[-1][i], rings_[-1][i - 1], mid]) for i in range(n_)]
            faces += [bm.faces.new([rings_[0][i - 1], rings_[0][i], bv[i], bv[i - 1]]) for i in range(n_)]
            back = bm.faces.new(list(reversed(bv)))
            faces += bmesh.ops.triangulate(bm, faces=[back], quad_method='BEAUTY', ngon_method='BEAUTY')['faces']
            (pax, pay), k, (c0x, c0y) = got['at'], got['k'], got['crop0']
            for fc in faces:
                for loop in fc.loops:
                    X, Y = px_of[loop.vert]
                    loop[uv].uv = atlas_uv(pax + (X - c0x) * k, pay + (Y - c0y) * k)
            bmesh.ops.recalc_face_normals(bm, faces=faces)
            verts.update(px_of)
        elif part['kind'] == 'rod':
            (fx_, fy_), (tx_, ty_) = part['from'], part['to']; n = part.get('sides', 8); S = part.get('strip', 32)
            rp = got.get('radii_px'); nr = len(rp) if rp else 2
            a3, b3 = world(fx_, fy_), world(tx_, ty_); h0 = (b3 - a3).normalized()
            up0 = ex.cross(h0) if abs(h0.dot(ex)) < .9 else en.cross(h0); up0.normalize(); side0 = h0.cross(up0)
            (pax, pay), k = got['at'], got['k']; Lpx = math.dist(part['from'], part['to'])
            rings = []; rod_faces = []
            for r_i in range(nr):
                f_ = r_i / (nr - 1); c = a3.lerp(b3, f_)
                rad = max(part.get('min_radius', .002), rp[r_i] / K if rp else part['radius'])
                rings.append([(bm.verts.new(c + rad * (math.cos(2 * math.pi * i / n) * up0 + math.sin(2 * math.pi * i / n) * side0)), f_, i) for i in range(n + 1)])
            for ra, rb in zip(rings, rings[1:]):
                for i in range(n):
                    fc = bm.faces.new([ra[i][0], ra[i + 1][0], rb[i + 1][0], rb[i][0]])
                    for loop in fc.loops:
                        (v, f_, j) = next(t_ for t_ in ra + rb if t_[0] == loop.vert)
                        col = S / 2 - (S / 2 - 1) * math.cos(2 * math.pi * j / n)
                        loop[uv].uv = atlas_uv(pax + col, pay + f_ * Lpx * k)
                    rod_faces.append(fc)
            for ring, f_ in ((rings[0], 0.0), (rings[-1], 1.0)):
                vs = [t_[0] for t_ in ring[:n]]
                cap = bm.faces.new(list(reversed(vs)) if f_ == 0 else vs)
                for loop in cap.loops: loop[uv].uv = atlas_uv(pax + S / 2, pay + max(1, min(Lpx * k - 1, f_ * Lpx * k)))
                rod_faces.append(cap)
            bmesh.ops.recalc_face_normals(bm, faces=rod_faces)
            verts.update(t_[0] for r_ in rings for t_ in r_)
        elif part['kind'] == 'lathe':
            # Turned round the painting's vertical axis: front half as painted, back half mirrored.
            n = part.get('sides', 12); axp = got['axis_px']; (pax, pay), k, (c0x, c0y) = got['at'], got['k'], got['crop0']
            rings = []; lf = []
            # "tilt_px": painted from above at an angle, each ring shows as an ellipse that half-height
            # deep: the wall facing the viewer is read that much lower in the painting, the top cap from
            # the painted top. The lathe stays upright (a tilted painting, not a tilted drum).
            e_ = part.get('tilt_px', 0)
            for Y, hw in got['profile']:
                c = world(axp, Y); r = max(hw / K, .001)
                rings.append([(bm.verts.new(c + r * (math.sin(2 * math.pi * i / n) * ex - math.cos(2 * math.pi * i / n) * en)),
                               axp + hw * math.sin(2 * math.pi * i / n), Y + e_ * abs(math.cos(2 * math.pi * i / n)), Y, i) for i in range(n + 1)])
            for ra, rb in zip(rings, rings[1:]):
                for i in range(n):
                    fc = bm.faces.new([ra[i][0], rb[i][0], rb[i + 1][0], ra[i + 1][0]])
                    for loop in fc.loops:
                        (v, X, Y) = next(t_ for t_ in ra + rb if t_[0] == loop.vert)[:3]
                        loop[uv].uv = atlas_uv(pax + (X - c0x) * k, pay + (Y - c0y) * k)
                    lf.append(fc)
            for ring in (rings[0], rings[-1]):
                Y = ring[0][3]; ctr = bm.verts.new(world(axp, Y))
                for i in range(n):
                    fc = bm.faces.new([ring[i][0], ring[i + 1][0], ctr])
                    for loop in fc.loops:
                        if loop.vert == ctr: X, Yc = axp, Y
                        else:
                            t_ = next(t_ for t_ in ring if t_[0] == loop.vert)
                            X, Yc = t_[1], Y + e_ * math.cos(2 * math.pi * t_[4] / n)     # the painted top ellipse
                        loop[uv].uv = atlas_uv(pax + (X - c0x) * k, pay + (Yc - c0y) * k)
                    lf.append(fc)
                verts.add(ctr)
            bmesh.ops.recalc_face_normals(bm, faces=lf)
            verts.update(t_[0] for r_ in rings for t_ in r_)
        elif part['kind'] == 'plate':
            outline = got['outline']; T = part.get('thickness', 0.02) / 2
            fv = [bm.verts.new(world(X, Y, -T)) for X, Y in outline]
            bv = [bm.verts.new(world(X, Y, T)) for X, Y in outline]
            px_of = {v: (X, Y) for (X, Y), v in zip(outline, fv)} | {v: (X, Y) for (X, Y), v in zip(outline, bv)}
            f_front = bm.faces.new(fv); f_back = bm.faces.new(list(reversed(bv)))
            sides = [bm.faces.new([fv[i], fv[i - 1], bv[i - 1], bv[i]]) for i in range(len(outline))]
            tri = bmesh.ops.triangulate(bm, faces=[f_front, f_back], quad_method='BEAUTY', ngon_method='BEAUTY')
            faces = tri['faces'] + sides
            (pax, pay), k, (c0x, c0y) = got['at'], got['k'], got['crop0']
            for fc in faces:
                for loop in fc.loops:
                    X, Y = px_of[loop.vert]
                    loop[uv].uv = atlas_uv(pax + (X - c0x) * k, pay + (Y - c0y) * k)
            bmesh.ops.recalc_face_normals(bm, faces=faces)
            verts.update(fv + bv)
        elif part['kind'] == 'tube':
            L = part['line']; line = L; S = part.get('strip', 64); n = part.get('sides', 8)
            ly = lambda X: L['y0'] + L['slope'] * X
            h0 = (world(L['x1'], ly(L['x1'])) - world(L['x0'], ly(L['x0']))).normalized()
            up0 = Vector((0, 0, 1)); up0 = (up0 - h0 * up0.dot(h0)).normalized(); side0 = h0.cross(up0)
            (pax, pay), k = got['at'], got['k']
            rings = []; tube_faces = []
            for X, rad in part['rings']:
                c = world(X, ly(X)); ring = []
                for i in range(n + 1):
                    a = 2 * math.pi * i / n
                    ring.append((bm.verts.new(c + rad * (math.cos(a) * up0 + math.sin(a) * side0)), X, a))
                rings.append(ring)
            for ra, rb in zip(rings, rings[1:]):
                for i in range(n):
                    fc = bm.faces.new([ra[i][0], ra[i + 1][0], rb[i + 1][0], rb[i][0]])
                    for loop in fc.loops:
                        (v, X, a) = next(t for t in ra + rb if t[0] == loop.vert)
                        col = S / 2 - (S / 2 - 2) * math.cos(a)
                        loop[uv].uv = atlas_uv(pax + col, pay + (X - L['x0']) * k)
                    tube_faces.append(fc)
            for end in part.get('caps', ['start']):
                ring = rings[0] if end == 'start' else rings[-1]
                ring_vs = [t[0] for t in ring[:n]]
                cap = bm.faces.new(list(reversed(ring_vs)) if end == 'start' else ring_vs)
                for loop in cap.loops: loop[uv].uv = atlas_uv(pax + S / 2, pay + (2 if end == 'start' else (L['x1'] - L['x0']) * k - 2))
                tube_faces.append(cap)
            bmesh.ops.recalc_face_normals(bm, faces=tube_faces)
            verts.update(t[0] for r_ in rings for t in r_)
            info['h0'] = h0
    hold = p.get('hold', {'kind': 'hand', 'hand': mount['bone'] if mount else family.HAND if hasattr(family, 'HAND') else 'root'})
    if hold['kind'] == 'two_hands':
        X = hold['lead_px']; ly = lambda X: line['y0'] + line['slope'] * X
        held = {'name': p['name'], 'lead': hold['lead'], 'anchor': hold['anchor'],
                'L0': A + SHIFT, 'R0': world(X, ly(X)) + SHIFT, 'H0': info['h0'], 'N0': Vector(hold.get('normal', (0, 1, 0)))}
    props.append((p, verts, hold, A + SHIFT))
for v in bm.verts: v.co += SHIFT
bm.normal_update()
prop_index = {}
bm.verts.index_update()
for p, verts, hold, _ in props:
    for v in verts: prop_index[v.index] = p['name']
bm.to_mesh(me); bm.free()
for poly in me.polygons: poly.use_smooth = True
mat = bpy.data.materials.new(spec.get('title', NAME.title())); mat.use_nodes = True
tex = mat.node_tree.nodes.new('ShaderNodeTexImage'); tex.image = bpy.data.images.load(str(OUT / mapping['image']))
mat.node_tree.links.new(tex.outputs['Color'], mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
me.materials.clear(); me.materials.append(mat)

# ---- Skeleton (metres after the shift). ----
rig_spec = spec.get('rig', {})
if 'joints' in rig_spec:
    J = {n: (v[0], v[1], v[2]) for n, v in rig_spec['joints'].items()}
else:
    # A long rebuilt tail stretches the box; then the family's TRUNK (the template's own front-to-back
    # span without it) is fitted to the body's measured length instead of the whole box.
    trunk = getattr(family, 'TRUNK', None) if TRUNK_Y else None
    if trunk:
        ty0, ty1 = min(TRUNK_Y), max(TRUNK_Y)

    def fit(pt):
        y = ty0 + (pt[1] - trunk[0]) / (trunk[1] - trunk[0]) * (ty1 - ty0) if trunk else pt[1] * D
        return (pt[0] * W + SHIFT.x, y + SHIFT.y, pt[2] * H + z0 + SHIFT.z)
    J = {n: (fit(h), fit(t), par) for n, (h, t, par) in family.BONES.items()}
# Rebuilt thin parts (rebuild.py) carry their bones: spread evenly along the painted centreline.
for part in rebuilt:
    names = [n for n in part['bones'] if n in J]
    if not names: continue
    line = [Vector(p) + SHIFT for p in part['line']]
    lens = [0.0] + [(b - a).length for a, b in zip(line, line[1:])]
    acc = [sum(lens[:i + 1]) for i in range(len(lens))]

    def along(t):
        d = acc[-1] * t; i = max(k for k in range(len(acc)) if acc[k] <= d + 1e-9); i = min(i, len(line) - 2)
        return tuple(line[i].lerp(line[i + 1], (d - acc[i]) / max(acc[i + 1] - acc[i], 1e-9)))
    for i, n in enumerate(names):
        J[n] = (along(i / len(names)), along((i + 1) / len(names)), J[n][2])
# Hand corrections after looking at the rig overlay (compare's review page): {bone: [head, tail]}.
for n, (h, t) in rig_spec.get('set', {}).items():
    J[n] = (tuple(h), tuple(t), J[n][2])
# Props painted on their own canvas go on their bones now that the bones are placed.
for k_, (p, verts_, hold, anchor) in enumerate(props):
    m = p.get('mount')
    if not m: continue
    hb, tb = Vector(J[m['bone']][0]), Vector(J[m['bone']][1])
    P = hb.lerp(tb, m.get('along', .6)) + Vector(m.get('offset', (0, 0, 0)))
    Rm = Euler([math.radians(a) for a in m.get('turn', (0, 0, 0))], 'XYZ').to_matrix()
    idx = [i for i, nm in prop_index.items() if nm == p['name']]
    loc = [me.vertices[i].co - SHIFT for i in idx]          # as painted, the grip at the origin
    print('PROP', p['name'], 'x %.4f %.4f' % (min(c.x for c in loc), max(c.x for c in loc)),
          'z %.4f %.4f' % (min(c.z for c in loc), max(c.z for c in loc)), flush=True)
    for i, c in zip(idx, loc):
        me.vertices[i].co = P + Rm @ c
    props[k_] = (p, verts_, hold, P)
    print('MOUNTED', p['name'], 'on', m['bone'], 'at', [round(c, 3) for c in P], flush=True)
REACH = rig_spec.get('reach') or {n: r * H for n, r in family.REACH.items()}
for part in rebuilt:                      # a thin part's bones reach just past its own radius
    for n in part['bones']:
        if n in REACH: REACH[n] = min(REACH[n], max(part['radii']) * 3)
grips = {}
if held:
    grips = {'@grip.' + held['anchor']: held['L0'], '@grip.' + held['lead']: held['R0']}


def point(p_):
    return grips[p_] if isinstance(p_, str) else Vector(p_)


arm_data = bpy.data.armatures.new(spec.get('title', NAME.title())); rig = bpy.data.objects.new(spec.get('title', NAME.title()), arm_data)
bpy.context.scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig; rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
eb = arm_data.edit_bones
for name, (h, t, parent) in J.items():
    b = eb.new(name); b.head = point(h); b.tail = point(t); b.roll = 0
    if parent: b.parent = eb[parent]; b.use_connect = False
    b.use_deform = name != 'root'
for p, verts, hold, anchor in props:
    if held and p['name'] == held['name']:
        L0, R0, H0 = held['L0'], held['R0'], held['H0']
        pb_ = eb.new(p['name']); pb_.head = L0; pb_.tail = L0 + H0 * .3; pb_.roll = 0; pb_.use_deform = True
        for side, at in ((held['anchor'], L0), (held['lead'], R0)):
            hand = eb['hand.' + side]
            g = eb.new('grip.' + side); g.head = at; g.tail = at + (hand.tail - hand.head); g.roll = hand.roll
            g.parent = pb_; g.use_deform = False
    else:
        hand = eb[hold.get('hand', 'root')]
        pb_ = eb.new(p['name']); pb_.head = anchor; pb_.tail = anchor + (hand.tail - hand.head).normalized() * .1
        pb_.roll = 0; pb_.parent = hand; pb_.use_deform = True
# Planted feet: a free bone at each foot's tip (not under the root, so the body can move while the
# feet stay put); the leg reaches for it through IK, baked away on export.
PLANTS = []
if spec.get('plant_feet', True) and hasattr(family, 'PLANT'):
    for plant, (leg, chain) in family.PLANT.items():
        if leg not in eb: continue
        lb = eb[leg]                        # same direction and roll as the foot: it is held level
        b = eb.new(plant); b.head = lb.tail.copy(); b.tail = lb.tail + (lb.tail - lb.head); b.roll = lb.roll
        b.use_deform = False
        PLANTS.append((plant, leg, chain))
bpy.ops.object.mode_set(mode='OBJECT')

# ---- Weights. ----
groups = {n: body.vertex_groups.new(name=n) for n in list(REACH) + [p['name'] for p, *_ in props]}


def seg_dist(p_, a, b):
    ab = b - a; t = max(0.0, min(1.0, (p_ - a).dot(ab) / ab.length_squared))
    return (a + ab * t - p_).length


segs = {n: (point(J[n][0]), point(J[n][1])) for n in REACH}
SURFACE = spec.get('weights') == 'surface'
if SURFACE:
    # Distance along the surface instead of straight through the air: a bone first claims only the
    # points it can see from inside its own limb (a straight line from the bone to the point crosses
    # no other surface), then distance spreads along the mesh's edges. The vest beside a hanging arm
    # is close to the arm bone through the air, but only reachable through the shoulder, so raising
    # the arm no longer drags the vest (or a swinging hand the skirt). Off by default (earlier builds).
    import heapq
    from mathutils.bvhtree import BVHTree
    body_v = [v.index for v in me.vertices if v.index not in prop_index]
    keep = set(body_v)
    sb = bmesh.new(); sb.from_mesh(me)
    bmesh.ops.delete(sb, geom=[v for v in sb.verts if v.index not in keep], context='VERTS')
    tree_w = BVHTree.FromBMesh(sb); sb.free()
    nbrs = {i: [] for i in body_v}
    for e in me.edges:
        a_, b_ = e.vertices
        if a_ in keep and b_ in keep:
            l_ = (me.vertices[a_].co - me.vertices[b_].co).length
            nbrs[a_].append((b_, l_)); nbrs[b_].append((a_, l_))

    def nearest_on(p_, a, b):
        ab = b - a; t = max(0.0, min(1.0, (p_ - a).dot(ab) / ab.length_squared))
        return a + ab * t
    geo = {}
    for n, (a, b) in segs.items():
        dist = {}; heap = []
        for i in body_v:
            co = me.vertices[i].co; q = nearest_on(co, a, b); d = (co - q).length
            if d < 1e-6: dist[i] = 0.0; heap.append((0.0, i)); continue
            hit = tree_w.ray_cast(q, (co - q).normalized(), d + 1e-4)
            if hit[0] is None or hit[3] >= d - max(0.004 * H, 1e-4):   # the first surface met is this point's own
                dist[i] = d; heap.append((d, i))
        heapq.heapify(heap)
        while heap:
            d, i = heapq.heappop(heap)
            if d > dist.get(i, 1e9): continue
            for j, l_ in nbrs[i]:
                if d + l_ < dist.get(j, 1e9): dist[j] = d + l_; heapq.heappush(heap, (d + l_, j))
        geo[n] = dist
    print('WEIGHTS along the surface', flush=True)
    NEAR = {n: {n} for n in segs}                # each bone with its parent, children and siblings
    for n in segs:
        par = J[n][2]
        if par in NEAR: NEAR[n].add(par); NEAR[par].add(n)
    for n in segs:
        par = J[n][2]
        NEAR[n] |= {m for m in segs if J[m][2] == par and par}
for v in me.vertices:
    if v.index in prop_index:
        groups[prop_index[v.index]].add([v.index], 1.0, 'REPLACE'); continue
    nd = {n: seg_dist(v.co, a, b) / REACH[n] for n, (a, b) in segs.items()}
    if SURFACE and any(v.index in geo[n] for n in segs):
        nd = {n: (geo[n][v.index] / REACH[n] if v.index in geo[n] else 1e9) for n in segs}
    best = min(nd.values()); BLEND = .3
    ws = {n: (best + BLEND - d) / BLEND for n, d in nd.items() if d < best + BLEND}
    if SURFACE:
        # Blend only along the skeleton: a hand painted resting on the coat must not share points
        # with the thigh, or raising the arm pulls strips of coat up with it.
        top = min(nd, key=nd.get)
        ws = {n: w_ for n, w_ in ws.items() if n in NEAR[top]}
    total = sum(ws.values())
    for n, w in ws.items():
        groups[n].add([v.index], w / total, 'REPLACE')
if SURFACE and spec.get('part_limbs', True):
    # Hands painted resting on the coat come out of TripoSG fused to it. Where faces that belong to
    # bones three or more joints apart meet (a hand and a thigh, a forearm and the hips), the mesh is
    # parted and each side's small hole closed, so raising the arm leaves the coat where it was.
    hops = {}
    for n in segs:
        d_ = {n: 0}; todo = [n]
        while todo:
            m = todo.pop(0)
            for k in NEAR[m]:
                if k not in d_: d_[k] = d_[m] + 1; todo.append(k)
        hops[n] = d_
    pb2 = bmesh.new(); pb2.from_mesh(me); dl = pb2.verts.layers.deform.verify(); uvl = pb2.loops.layers.uv.active
    gname = {g.index: g.name for g in body.vertex_groups}
    pb2.verts.ensure_lookup_table()
    cls = {}
    for f in pb2.faces:
        if any(v.index in prop_index for v in f.verts): continue
        s_ = {}
        for v in f.verts:
            for g, w_ in v[dl].items(): s_[g] = s_.get(g, 0) + w_
        cls[f] = gname[max(s_, key=s_.get)]
    far = lambda a, b: hops[a].get(b, 99) >= 3
    cut = [e for e in pb2.edges if len(e.link_faces) == 2 and all(f in cls for f in e.link_faces)
           and far(cls[e.link_faces[0]], cls[e.link_faces[1]])]
    if cut:
        seam = {v for e in bmesh.ops.split_edges(pb2, edges=cut)['edges'] for v in e.verts}
        gid = {v: k for k, v in gname.items()}
        for v in pb2.verts:                    # each copy keeps only the bones of its own side
            fs = [cls[f] for f in v.link_faces if f in cls]
            if not fs: continue
            own = max(sorted(set(fs)), key=fs.count)       # sorted: ties break the same way every run
            wv = {gname[g]: w_ for g, w_ in v[dl].items() if gname[g] in segs}
            if v not in seam and (not wv or not far(own, max(wv, key=wv.get))): continue
            keep_ = {g: w_ for g, w_ in v[dl].items() if gname[g] in segs and hops[own].get(gname[g], 99) <= 1}
            if not keep_: keep_ = {gid[own]: 1.0}
            t_ = sum(keep_.values())
            v[dl].clear()
            for g, w_ in keep_.items(): v[dl][g] = w_ / t_
        seen_ = set(); crumbs = []           # scraps a few faces big that parting cut loose
        for f0 in pb2.faces:
            if f0 in seen_ or f0 not in cls: continue
            part_ = []; stack_ = [f0]; seen_.add(f0)
            while stack_:
                f = stack_.pop(); part_.append(f)
                for e in f.edges:
                    for g in e.link_faces:
                        if g not in seen_: seen_.add(g); stack_.append(g)
            if len(part_) < 16: crumbs += part_
        if crumbs: bmesh.ops.delete(pb2, geom=crumbs, context='FACES_ONLY')   # (vertices kept: indices stay put)
        rim = [e for e in pb2.edges if e.is_boundary and not any(v.index in prop_index for v in e.verts)]
        caps = bmesh.ops.holes_fill(pb2, edges=rim, sides=48)['faces']
        for f in caps:
            f.smooth = True
            for l_ in f.loops:
                other = [m for m in l_.vert.link_loops if m.face is not f and m.face not in caps]
                if other: l_[uvl].uv = other[0][uvl].uv; f.material_index = other[0].face.material_index
        pb2.to_mesh(me); me.update()
        print('PARTED %d fused edges between limbs and body, %d holes closed, %d scrap faces dropped' % (len(cut), len(caps), len(crumbs)), flush=True)
    pb2.free()
body.parent = rig
mod = body.modifiers.new('Armature', 'ARMATURE'); mod.object = rig

# ---- IK for a two-hand hold. ----
bpy.context.view_layer.objects.active = rig
bpy.ops.object.mode_set(mode='POSE')
for pb in rig.pose.bones: pb.rotation_mode = 'QUATERNION'
if held:
    for side in (held['lead'], held['anchor']):
        ik = rig.pose.bones['hand.' + side].constraints.new('IK')
        ik.name = 'IK'; ik.target = rig; ik.subtarget = 'grip.' + side; ik.chain_count = 3; ik.use_rotation = True
for plant, leg, chain in PLANTS:
    ik = rig.pose.bones[leg].constraints.new('IK')
    ik.name = 'IK'; ik.target = rig; ik.subtarget = plant; ik.chain_count = chain; ik.use_rotation = True
bpy.ops.object.mode_set(mode='OBJECT')
poser = Poser(rig, held, rig_spec.get('mirror_x', 0.0), [(pl, leg) for pl, leg, _ in PLANTS])
ctx = SimpleNamespace(poser=poser, height=H, width=W, length=D, J=J, held=held,
                      R0=held['R0'] if held else None, H0=held['H0'] if held else None, N0=held['N0'] if held else None)
CLIPS = role_mod.clips(ctx) if role_mod else family.clips(ctx, spec.get('role', ''))
HELD = [c for c in (getattr(role_mod, 'HELD', None) if role_mod else family.HELD) or [] if c in CLIPS]

rig.animation_data_create()
actions = {}
# Floor guard: on any frame where the body (not a dropped prop) would dip under the floor, the whole
# creature is lifted just enough. Off for a reproduction that must match an earlier build exactly.
GUARD = spec.get('floor_guard', True)
floor_tube = {i for _, idx in FLOOR_PARTS for i in idx[0]}
body_idx = [v.index for v in me.vertices if v.index not in prop_index and v.index not in floor_tube]


def lowest_body_z(idx=None):
    bpy.context.view_layer.update()
    ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get()); m = ev.to_mesh()
    M = body.matrix_world; z = min((M @ m.vertices[i].co).z for i in (idx or body_idx)); ev.to_mesh_clear()
    return z


def off_the_floor(p):
    """A tail lying on the floor bends up, bone by bone from the root, where a pose would push it in."""
    for bones, idx in FLOOR_PARTS:
        for bone, verts in zip(bones, idx):
            bent = 0
            while bent < 60 and lowest_body_z(verts) < -0.002:
                # Turn the bone up about the level axis across it, worked out as posed (it may be
                # lying on its side), then written back as this bone's own pose angles.
                pb = rig.pose.bones[bone]; dvec = (pb.tail - pb.head).normalized()
                axis = dvec.cross(Vector((0, 0, 1)))
                if axis.length < 1e-4: break
                Pp = (pb.parent.matrix.to_3x3() @ pb.parent.bone.matrix_local.to_3x3().inverted()) if pb.parent else Matrix.Identity(3)
                turn = Pp.inverted() @ Matrix.Rotation(math.radians(4), 3, axis.normalized()) @ Pp
                D = turn @ Euler([math.radians(a) for a in p.get(bone, (0, 0, 0))], 'XYZ').to_matrix()
                p = dict(p, **{bone: tuple(math.degrees(a) for a in D.to_euler('XYZ'))}); bent += 4
                poser.apply(p)
            if bent: bends[name] = max(bends.get(name, 0), bent)
    return p


PROP_FLOOR = [(p['name'], [i for i, nm in prop_index.items() if nm == p['name']]) for p, *_ in props
              if p.get('mount') and not (held and p['name'] == held['name'])]


def props_on_the_floor(p):
    """A carried thing a pose pushes into the floor (a bow in a fallen hand) pivots up about its
    grip until it rests on the floor, as tails bend up; the body is not lifted for it."""
    for bone, verts in PROP_FLOOR:
        turned = 0
        while turned < 120:
            bpy.context.view_layer.update()
            ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get()); m = ev.to_mesh(); M = body.matrix_world
            low = min((M @ m.vertices[i].co for i in verts), key=lambda c: c.z); ev.to_mesh_clear()
            if low.z >= -0.002: break
            pb = rig.pose.bones[bone]; head = rig.matrix_world @ pb.head
            axis = (low - head).cross(Vector((0, 0, 1)))
            if axis.length < 1e-4: break
            Pp = (pb.parent.matrix.to_3x3() @ pb.parent.bone.matrix_local.to_3x3().inverted()) if pb.parent else Matrix.Identity(3)
            turn = Pp.inverted() @ Matrix.Rotation(math.radians(4), 3, axis.normalized()) @ Pp
            D = turn @ Euler([math.radians(a) for a in p.get(bone, (0, 0, 0))], 'XYZ').to_matrix()
            p = dict(p, **{bone: tuple(math.degrees(a) for a in D.to_euler('XYZ'))}); turned += 4
            poser.apply(p)
        if turned: rested[name] = max(rested.get(name, 0), turned)
    return p


lifted = {}; bends = {}; rested = {}
for name, keys in CLIPS.items():
    act = bpy.data.actions.new(name); act.use_fake_user = True
    rig.animation_data.action = act
    for f, p in poser.frames(keys):
        poser.apply(p)
        if GUARD:
            low = lowest_body_z()
            if low < -0.001:
                rl = p.get('root_loc', (0, 0, 0)); p = dict(p, root_loc=(rl[0], rl[1], rl[2] - low))
                for plant, _, _ in PLANTS:          # planted feet rise with it
                    pl = p.get(plant + '_loc', (0, 0, 0)); p[plant + '_loc'] = (pl[0], pl[1], pl[2] - low)
                poser.apply(p)
                lifted[name] = max(lifted.get(name, 0), round(-low, 3))
        if FLOOR_PARTS: p = off_the_floor(p)
        if PROP_FLOOR and spec.get('props_rest_on_floor', True): p = props_on_the_floor(p)
        poser.key(f)
    actions[name] = (act, keys[-1][0])
if lifted: print('FLOOR GUARD lifted (m):', lifted, flush=True)
if bends: print('FLOOR GUARD bent tails up (degrees, per bone at most):', bends, flush=True)
if rested: print('FLOOR GUARD turned props up to rest on the floor (degrees at most):', rested, flush=True)
bpy.ops.wm.save_as_mainfile(filepath=str(work / f'{NAME}-master.blend'))
bpy.ops.object.mode_set(mode='POSE')
bpy.ops.pose.select_all(action='SELECT')
for name, (act, end) in actions.items():
    rig.animation_data.action = act
    bpy.ops.nla.bake(frame_start=0, frame_end=end, only_selected=False, visual_keying=True, clear_constraints=False,
                     use_current_action=True, bake_types={'POSE'})
bpy.ops.object.mode_set(mode='OBJECT')
for pb in rig.pose.bones:
    for c in list(pb.constraints):
        pb.constraints.remove(c)
for act, _ in actions.values():
    for fc in [fc for fc in act.fcurves if 'constraints' in fc.data_path] if hasattr(act, 'fcurves') else []:
        act.fcurves.remove(fc)
# Per-pose envelopes in Godot axes (x, z up -> y, -y -> z), sampled every other frame, for framing.
pose_bounds = {}
for name, (act, end) in actions.items():
    rig.animation_data.action = act; lo = [1e9] * 3; hi = [-1e9] * 3
    for f in sorted(set(list(range(0, end + 1, 2)) + [end])):
        bpy.context.scene.frame_set(f)
        ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get()); m = ev.to_mesh(); M = body.matrix_world
        for v in m.vertices:
            w = M @ v.co; gv = (w.x, w.z, -w.y)
            for i in range(3): lo[i] = min(lo[i], gv[i]); hi[i] = max(hi[i], gv[i])
        ev.to_mesh_clear()
    pose_bounds[name] = [round(x, 4) for x in lo] + [round(hi[i] - lo[i], 4) for i in range(3)]
bpy.context.scene.frame_set(0)
rig.animation_data.action = actions['idle'][0]
bpy.context.scene.render.fps = FPS
for o in bpy.context.scene.objects: o.select_set(o in (rig, body))
bpy.context.view_layer.objects.active = rig
target = OUT / f'{NAME}.glb'
bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=True, export_yup=True,
                          export_image_format='NONE', export_animations=True, export_animation_mode='ACTIONS',
                          export_force_sampling=True, export_skins=True)
bpy.ops.wm.save_as_mainfile(filepath=str(work / f'{NAME}-baked.blend'))
tris = sum(len(p.vertices) - 2 for p in me.polygons)
prop_tris = sum(len(p.vertices) - 2 for p in me.polygons if p.vertices[0] in prop_index)
if prop_tris: print('PROPS TRIS', prop_tris, 'body', tris - prop_tris, flush=True)
if 'budget' in spec and tris > spec.get('max_tris', spec['budget']):
    # shape.py sets aside "prop_reserve" (and rebuilt tails) from the body's share: raise it to at
    # least the props' count printed above.
    print('FAIL %d triangles is over the budget of %d (props %d, prop_reserve %d)'
          % (tris, spec.get('max_tris', spec['budget']), prop_tris, spec.get('prop_reserve', 0)), flush=True)
catalog = {
    'source': spec.get('source', 'Approved paintings -> TripoSG shape -> tools/creatures_v2 (#356).'),
    'pipeline': 'tools/creatures_v2 (spec %s)' % Path(spec['_path']).relative_to(ROOT).as_posix() if Path(spec['_path']).is_relative_to(ROOT) else spec['_path'],
    'runtime': 'One skinned mesh, one opaque material (%s.tres, %dx%d painted atlas); +Z front, feet at y=0.' % (NAME, AW, AH),
    'model': (spec['godot']['res_dir'] + f'/{NAME}.glb') if 'godot' in spec else str(target),
    'family': spec['family'], 'role': spec.get('role'),
    'triangles': tris, 'bones': len(arm_data.bones), 'height_m': spec['height'], 'fps': FPS,
    'held': HELD,
    'clips': {n: round(e / FPS, 3) for n, (a, e) in actions.items()},
    'sha256': hashlib.sha256(target.read_bytes()).hexdigest()}
CREATURE = spec.get('godot', {}).get('actor', 'creature') == 'creature'   # 'roster': the plain shared actor
if CREATURE: catalog['pose_bounds'] = pose_bounds
LF = '\n'           # plain line ends, as Godot and git keep them
(OUT / 'catalog.json').write_text(json.dumps(catalog, indent=2) + '\n', newline=LF)
if 'godot' in spec:
    g = spec['godot']; res = g['res_dir']; title = spec.get('title', NAME.title()).replace(' ', '')
    (OUT / f'{NAME}.tres').write_text(newline=LF, data=
        '[gd_resource type="StandardMaterial3D" load_steps=2 format=3]\n\n'
        f'[ext_resource type="Texture2D" path="{res}/{mapping["image"]}" id="1"]\n\n'
        f'[resource]\nresource_name = "{title}"\nalbedo_texture = ExtResource("1")\nroughness = 0.85\ntexture_filter = 3\n')
    actor_path = 'res://art/enemies/creatures-v2/actor.gd' if CREATURE else 'res://art/enemies/combat-roster-3d-v1/actor.gd'
    bounds_line = ('pose_bounds = {%s}\n' % ', '.join('"%s": AABB(%s)' % (n, ', '.join('%.4f' % x for x in b))
                                                   for n, b in sorted(pose_bounds.items()))) if CREATURE else ''
    gap_line = ('tag_gap = %s\n' % g.get('tag_gap', 0.12)) if CREATURE else ''
    held_line = ('held_poses = PackedStringArray(%s)\n' % ', '.join('"%s"' % c for c in HELD)) if HELD else ''
    (OUT / f'{NAME}.tscn').write_text(newline=LF, data=
        '[gd_scene load_steps=4 format=3]\n\n'
        f'[ext_resource type="Script" path="{actor_path}" id="1"]\n'
        f'[ext_resource type="Material" path="{res}/{NAME}.tres" id="2"]\n'
        f'[ext_resource type="PackedScene" path="{res}/{NAME}.glb" id="3"]\n\n'
        f'[node name="{title}" type="Node3D"]\nscript = ExtResource("1")\npalette_material = ExtResource("2")\n'
        f'{held_line}{bounds_line}{gap_line}metadata/visual_height = {spec["height"]}\nmetadata/board_tag_clearance = {g.get("tag_clearance", 0.4)}\n\n'
        '[node name="Model" parent="." instance=ExtResource("3")]\n')
    imp = OUT / (mapping['image'] + '.import')
    if not imp.exists():
        imp.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\nmipmaps/generate=true\n', newline=LF)
print('BUILT', NAME, tris, 'tris', len(arm_data.bones), 'bones', len(actions), 'clips', 'held', HELD, flush=True)
