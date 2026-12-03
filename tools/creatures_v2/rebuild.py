"""Creature pipeline step 3b (#356): rebuild thin parts (a rat's tail) from the painting.

    blender -b --factory-startup -P tools/creatures_v2/rebuild.py -- SPEC

TripoSG cannot make long thin things: a tail comes out fused to a leg, broken into beads or as
thick as a sausage. Each spec["rebuild"] entry replaces one such part with a clean tapered tube
whose path and thickness are read from the approved painting:

  {"name": "tail", "view": "left",            the painted view the path is drawn on
   "path": [[px, py], ...],                    a rough centreline in that painting's pixels, root
                                               (where it leaves the body) first, tip last
   "rings": 16, "sides": 8,                    tube resolution (16 x 8 = 240 triangles)
   "keep_root": 0.08,                          leave the body alone for this first share of the path
   "cut": 1.6, "cut_extra": 0.03 x height,     remove the old part's faces within cut x radius + cut_extra
                                               of the new path (and loose crumbs of it near the path)
   "depth": null,                              metres across the view; null reads it from the raw mesh
   "min_radius": 0.003, "bones": ["tail1", "tail2", "tail3"],  bones re-fitted along it (build)
   "floor": true}                              it may lie on the floor: build bends its bones up
                                               off the floor instead of lifting the whole creature

The painting's own outline sets the thickness: at each ring the painting's alpha is walked
outward on both sides of the path, and the ring is centred between the two edges it finds. Pixels
become metres through the fit atlas.py found for that view. The depth (the one coordinate a single
view cannot give) comes from TripoSG's mesh along the same line of sight, so the tail keeps the
curl the raw shape had; where the raw mesh has nothing, it is carried from the neighbours.

Runs between atlas and build, after the paintings are fitted. Reads WORK/shape.blend and writes
WORK/body.blend (shape.blend is left as it was, so this step can be rerun) and WORK/rebuild.json (centrelines and radii in metres,
for the rig). With no rebuild entries it only records that nothing was rebuilt.
"""
import bpy, bmesh, json, math, sys
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, rel, work_dir, blender_args, box_bounds, camera

spec = load_spec(blender_args()[0])
work = work_dir(spec)
parts = []
for part in spec.get('rebuild', []):
    if part.get('path'): parts.append(part)
    else: print('REBUILD', part['name'], 'skipped: no painted path yet (TODO in the spec)', flush=True)
bpy.ops.wm.open_mainfile(filepath=str(work / 'shape.blend'))
if not parts:
    bpy.ops.wm.save_as_mainfile(filepath=str(work / 'body.blend'))
    (work / 'rebuild.json').write_text(json.dumps({'parts': []}))
    print('REBUILT nothing', flush=True); sys.exit(0)
body = bpy.data.objects['Body']; raw = bpy.data.objects['Raw']
box = json.loads((work / 'shape.json').read_text())['box']
regions = {r['camera']: r for r in json.loads((work / 'atlas.json').read_text())['regions'] if r.get('painting')}


def alpha_of(path):
    img = bpy.data.images.load(str(rel(path)))
    w, h = img.size; px = list(img.pixels)
    a = [px[i * 4 + 3] for i in range(w * h)]
    if min(a) > 0.99:              # no transparency: treat near-black as background
        a = [1.0 if max(px[i * 4:i * 4 + 3]) > 0.04 else 0.0 for i in range(w * h)]
    bpy.data.images.remove(img)
    return w, h, a                 # rows bottom-up, as Blender stores them


def resample(pts, n):
    d = [0.0]
    for a, b in zip(pts, pts[1:]): d.append(d[-1] + math.dist(a, b))
    out = []
    for i in range(n):
        t = d[-1] * i / (n - 1); j = max(k for k in range(len(d)) if d[k] <= t + 1e-9); j = min(j, len(pts) - 2)
        f = (t - d[j]) / max(d[j + 1] - d[j], 1e-9)
        out.append((pts[j][0] + (pts[j + 1][0] - pts[j][0]) * f, pts[j][1] + (pts[j + 1][1] - pts[j][1]) * f))
    return out, d[-1]


raw_tree = BVHTree.FromObject(raw, bpy.context.evaluated_depsgraph_get())
views = json.loads((work / 'views.json').read_text())


def traced_raw_part(view, us, f, up, right):
    """TripoSG's own thin part, traced in the raw shape's silhouette from this view (views.py's
    <view>-raw.png): from its far end back to the painted root, column by column, keeping to the
    thin run nearest the last one. It may lie well away from the painted path (a starved rat's
    tail hangs lower), so cutting only near the painted path would leave it behind. Returns
    points (metres) with their depth from the raw mesh, or None."""
    img = bpy.data.images.load(str(work / 'views' / f'{view}-raw.png'))
    w, h = img.size; px = list(img.pixels); bpy.data.images.remove(img)
    a = lambda x, y: px[((h - 1 - y) * w + x) * 4 + 3] >= 0.5
    U0, U1, V0, V1 = views[view]['bounds']
    to_x = lambda u: int(round((u - U0) / (U1 - U0) * (w - 1)))
    root, tip = to_x(us[0]), to_x(us[-1]); step = 1 if tip > root else -1
    start = next((x for x in range(w - 1 if step > 0 else 0, root, -step) if any(a(x, y) for y in range(h))), None)
    if start is None: return None
    pts = []; prev = None
    for x in range(start, root - step, -step):
        col = [y for y in range(h) if a(x, y)]
        if not col: continue
        runs = []; cur = [col[0]]
        for y in col[1:]:
            if y == cur[-1] + 1: cur.append(y)
            else: runs.append(cur); cur = [y]
        runs.append(cur)
        run = min(runs, key=lambda r: abs(sum(r) / len(r) - prev)) if prev is not None else min(runs, key=len)
        prev = sum(run) / len(run)
        u = U0 + x / (w - 1) * (U1 - U0); v = V1 - prev / (h - 1) * (V1 - V0)
        pts.append(right * u + up * v)
    out = []
    for p in pts[::max(1, len(pts) // 24)]:
        hits = []; o = p + f * 5
        while True:
            hh = raw_tree.ray_cast(o, -f, 10)
            if hh[0] is None: break
            hits.append(hh[0].dot(f)); o = hh[0] - f * 1e-4
        if hits: out.append(p + f * ((max(hits) + min(hits)) / 2))
    print('REBUILD old part traced in', view, len(out), 'points', flush=True)
    return out[::-1] if len(out) > 1 else None
bm = bmesh.new(); bm.from_mesh(body.data)
report = []; tubes = []
for part in parts:
    view = part['view']; reg = regions[view]
    fx, fy, fw, fh = reg['fit']
    u0, u1, v0, v1 = box_bounds(box, view)
    ppm = fw / (u1 - u0); ppv = fh / (v1 - v0)                  # painting pixels per metre, across and up
    W, Hh, A = alpha_of(reg['painting'])

    def inside(x, y):
        xi, yi = int(round(x)), int(round(y))
        return 0 <= xi < W and 0 <= yi < Hh and A[(Hh - 1 - yi) * W + xi] > 0.5

    rings = part.get('rings', 16); sides = part.get('sides', 8)
    pts, length_px = resample([tuple(p) for p in part['path']], rings)
    centres, radii = [], []
    reach = max(6, int(length_px / 4))
    for i, (x, y) in enumerate(pts):
        a, b = pts[max(i - 1, 0)], pts[min(i + 1, rings - 1)]
        tx, ty = b[0] - a[0], b[1] - a[1]; l = math.hypot(tx, ty) or 1; nx, ny = -ty / l, tx / l
        edges = []
        for s in (1, -1):
            k = 0
            while k < reach and inside(x + s * nx * (k + 1), y + s * ny * (k + 1)): k += 1
            edges.append(k if inside(x, y) else 0)
        shift = (edges[0] - edges[1]) / 2                     # centre between the painted edges
        centres.append((x + nx * shift, y + ny * shift)); radii.append((edges[0] + edges[1] + 1) / 2 * math.hypot(nx / ppm, ny / ppv))   # pixels across the path, as metres
    rmin = part.get('min_radius', 0.003)
    sm = [sorted(radii[max(i - 1, 0):i + 2])[len(radii[max(i - 1, 0):i + 2]) // 2] for i in range(rings)]
    radii = [max(rmin, r) for r in sm]
    radii[-1] = max(rmin, min(radii[-1], radii[-2] * .6))     # a tip, not a stump
    k0 = max(1, int(round(part.get('keep_root', 0.08) * (rings - 1))))
    for i in range(k0, -1, -1):          # where it leaves the body the painting shows the body's width
        radii[i] = min(radii[i], radii[i + 1] * 1.15)
    f, up, right = (Vector(c) for c in camera(view))
    line = []
    for x, y in centres:
        u = u0 + (x - fx) / ppm; v = v1 - (y - fy) / ppv
        line.append(right * u + up * v)
    # Depth along the line of sight, from the raw mesh (or fixed by the spec). The raw depth is
    # always found: it is where TripoSG's own tail is, and that is what has to be cut away.
    depth = []
    for p in line:
        hits = []; o = p + f * 5
        while True:
            h = raw_tree.ray_cast(o, -f, 10)
            if h[0] is None: break
            hits.append(h[0].dot(f)); o = h[0] - f * 1e-4
        depth.append((max(hits) + min(hits)) / 2 if hits else None)
    known = [i for i, d in enumerate(depth) if d is not None]
    if not known: depth = [0.0] * rings
    else:
        for i in range(rings):
            if depth[i] is None:
                lo = max([k for k in known if k < i], default=None); hi = min([k for k in known if k > i], default=None)
                depth[i] = depth[lo if hi is None else hi] if lo is None or hi is None else depth[lo] + (depth[hi] - depth[lo]) * (i - lo) / (hi - lo)
    raw_line = [p + f * d for p, d in zip(line, depth)]
    line = raw_line if part.get('depth') is None else [p + f * part['depth'] for p in line]
    old_tail = traced_raw_part(view, [right.dot(p) for p in line], f, up, right)   # TripoSG's own, wherever it is

    # Remove the old part: body faces near the path beyond the root.
    cut = part.get('cut', 1.6)
    extra = part.get('cut_extra', 0.03 * spec['height'])   # TripoSG's tail is often far thicker than the painted one

    def near(c, grow=1.0):
        for ln in [line] + ([] if line is raw_line else [raw_line]) + ([old_tail] if old_tail else []):  # new path, old tail
            n = len(ln); sc = (rings - 1) / (n - 1)          # this path's points as tail rings
            for i in range(int(round(k0 / sc)), n - 1):
                a, b = ln[i], ln[i + 1]; ab = b - a
                t = max(0.0, min(1.0, (c - a).dot(ab) / max(ab.length_squared, 1e-12)))
                f_ = min((i + t) * sc, rings - 1.001); j = int(f_)
                r = radii[j] + (radii[j + 1] - radii[j]) * (f_ - j)
                if (a + ab * t - c).length < (r * cut + extra) * grow: return True
            if (c - ln[-1]).length < (radii[-1] * cut + extra) * grow: return True
        return False
    bm.faces.ensure_lookup_table()
    gone = [fc for fc in bm.faces if near(fc.calc_center_median())]
    bmesh.ops.delete(bm, geom=gone, context='FACES')
    loose = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=loose, context='VERTS')
    # Crumbs the cut set adrift (beads of the old tail): small loose pieces near the path go too.
    pieces = []; seen = set()
    for v in bm.verts:
        if v in seen: continue
        stack = [v]; piece = []; seen.add(v)
        while stack:
            u = stack.pop(); piece.append(u)
            for e in u.link_edges:
                w_ = e.other_vert(u)
                if w_ not in seen: seen.add(w_); stack.append(w_)
        pieces.append(piece)
    biggest = max(len(pc) for pc in pieces)
    crumbs = [pc for pc in pieces if len(pc) < 0.05 * biggest and near(sum((v.co for v in pc), Vector()) / len(pc), 3.0)]
    bmesh.ops.delete(bm, geom=[v for pc in crumbs for v in pc], context='VERTS')
    filled = bmesh.ops.holes_fill(bm, edges=bm.edges, sides=60)['faces']

    # The new tube, rings by parallel transport, its root sunk half a radius into the body.
    tangents = [(line[min(i + 1, rings - 1)] - line[max(i - 1, 0)]).normalized() for i in range(rings)]
    root = line[0] - tangents[0] * radii[0] * .8
    line[0] = root
    nrm = tangents[0].cross(Vector((0, 0, 1)) if abs(tangents[0].z) < .9 else Vector((1, 0, 0))).normalized()
    ring_verts = []
    for i in range(rings):
        t = tangents[i]
        nrm = (nrm - t * nrm.dot(t)).normalized(); bi = t.cross(nrm)
        r = radii[i] if i < rings - 1 else radii[i] * .5
        ring_verts.append([bm.verts.new(line[i] + (nrm * math.cos(2 * math.pi * k / sides) + bi * math.sin(2 * math.pi * k / sides)) * r)
                           for k in range(sides)])
    for i in range(rings - 1):
        for k in range(sides):
            a, b = ring_verts[i][k], ring_verts[i][(k + 1) % sides]
            c, d = ring_verts[i + 1][(k + 1) % sides], ring_verts[i + 1][k]
            bm.faces.new((a, b, c, d))
    tip = bm.verts.new(line[-1] + tangents[-1] * radii[-1] * .6)
    for k in range(sides):
        bm.faces.new((ring_verts[-1][k], ring_verts[-1][(k + 1) % sides], tip))
    bmesh.ops.triangulate(bm, faces=[fc for fc in bm.faces if len(fc.verts) > 3])
    tubes.extend([v for ring in ring_verts for v in ring] + [tip])
    report.append({'tube_verts': rings * sides + 1, 'rings': rings, 'sides': sides, 'floor': part.get('floor', True), 'name': part['name'], 'view': view, 'bones': part.get('bones', []),
                   'line': [[round(c, 4) for c in p] for p in line], 'radii': [round(r, 4) for r in radii],
                   'removed_faces': len(gone), 'crumbs': len(crumbs), 'filled': len(filled), 'length_m': round(sum((b - a).length for a, b in zip(line, line[1:])), 4)})
    print('REBUILD', part['name'], 'from', view, 'length %.3f m' % report[-1]['length_m'],
          'radius %.4f..%.4f m' % (radii[0], radii[-1]), 'removed', len(gone), 'faces', flush=True)

# Tubes last, so build can tell the body from them (and fit the trunk without the tail).
in_tube = set(tubes)
order = [v for v in bm.verts if v not in in_tube] + tubes
for i, v in enumerate(order): v.index = i
bm.verts.sort()
bm.to_mesh(body.data); bm.free()
for p in body.data.polygons: p.use_smooth = True
(work / 'rebuild.json').write_text(json.dumps({'parts': report}, indent=1))
bpy.ops.wm.save_as_mainfile(filepath=str(work / 'body.blend'))
print('REBUILT', [p['name'] for p in report], 'faces now', len(body.data.polygons), flush=True)
