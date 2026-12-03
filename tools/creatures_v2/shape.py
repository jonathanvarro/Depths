"""Creature pipeline step 1 (#356): a clean body shape from the TripoSG trial.

    blender -b --factory-startup -P tools/creatures_v2/shape.py -- SPEC

Reads spec["raw"] (TripoSG's mesh of the approved body painting), then:
- scales it to spec["height"] metres, feet on z=0, centred on x and y, facing -Y
  (spec["raw_facing"] turns a raw mesh that faces elsewhere);
- runs spec["shape"]["ops"] in order (all coordinates in those normalised metres, measured on
  a metre-gridded render of the mesh: TripoSG follows the painting closely but not exactly);
- decimates to spec["budget"] triangles (less what rebuild.py's tubes will add).

Writes WORK/shape.blend (objects "Body" and the untouched normalised "Raw", hidden) and
WORK/shape.json (the normalised raw box the paintings span, face counts).

Ops (each a dict with "op"):
  press   {"line": {"z0", "slope"}, "x": [x0, x1], "half", "probe"}: something fused across the
          front (a haft over an apron) is pressed back to the surface read just above and below it.
  remove  faces whose centre meets every condition: "poly" [[x, z]...] (front view outline),
          "line"+"half" (within half of z = z0 + slope x), "x_min"/"x_max"/"y_min"/"y_max"/
          "z_min"/"z_max", and "any": [conditions...] (at least one holds).
  merge   {"dist"}: weld the cut edges (after writing the mesh back, as a fresh start).
  fill    {"sides"}: close holes up to that many edges.
  keep_largest: drop every loose piece but the biggest.
"""
import bpy, bmesh, json, sys
from pathlib import Path
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, rel, work_dir, in_poly, blender_args

spec = load_spec(blender_args()[0])
work = work_dir(spec)
HEIGHT = spec['height']; BUDGET = spec.get('budget', 4000)
# Rebuilt thin parts (rebuild.py) are added after this step: leave their triangles, plus a little
# for the holes filled where the old part is cut away, out of the body's share.
TUBES = sum((r.get('rings', 16) - 1) * r.get('sides', 8) * 2 + r.get('sides', 8) for r in spec.get('rebuild', []) if r.get('path'))
if TUBES: BUDGET = int(BUDGET - TUBES - 0.02 * BUDGET)
# Carried things are built later too, from their own paintings: "prop_reserve" (triangles; build.py
# prints what they really took) comes out of the body's share as well.
BUDGET -= spec.get('prop_reserve', 0)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(rel(spec['raw'])))
obj = [o for o in bpy.context.scene.objects if o.type == 'MESH'][0]
for o in list(bpy.context.scene.objects):
    if o is not obj: bpy.data.objects.remove(o)
bpy.context.view_layer.objects.active = obj; obj.select_set(True)
obj.parent = None
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
me = obj.data
if len(me.vertices) > 1.2 * len(me.polygons):
    # Flat-shaded exports arrive as separate triangles; weld them or decimation tears them apart.
    # (TripoSG's smooth meshes are already joined and are left exactly as they come.)
    wb = bmesh.new(); wb.from_mesh(me); bmesh.ops.remove_doubles(wb, verts=wb.verts, dist=1e-6); wb.to_mesh(me); wb.free()
turn ={'-Y': 0, '+X': 90, '+Y': 180, '-X': -90}[spec.get('raw_facing', '-Y')]
if turn:
    me.transform(Matrix.Rotation(__import__('math').radians(-turn), 4, 'Z'))
xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]; zs = [v.co.z for v in me.vertices]
MX0, MX1, MZ0, MZ1 = min(xs), max(xs), min(zs), max(zs)
s = HEIGHT / (MZ1 - MZ0)
cy = (min(ys) + max(ys)) / 2
for v in me.vertices:
    v.co = Vector(((v.co.x - (MX0 + MX1) / 2) * s, (v.co.y - cy) * s, (v.co.z - MZ0) * s))
W = (MX1 - MX0) * s; D = (max(ys) - min(ys)) * s
box = [[-W / 2, -D / 2, 0.0], [W / 2, D / 2, HEIGHT]]
obj.name = 'Body'; me.name = 'Body'
raw = obj.copy(); raw.data = me.copy(); raw.name = 'Raw'; raw.data.name = 'Raw'
bpy.context.scene.collection.objects.link(raw); raw.hide_render = True; raw.hide_set(True)


def line_z(line, x):
    return line['z0'] + line['slope'] * x


def meets(c, cond):
    if 'poly' in cond and not in_poly(c.x, c.z, cond['poly']): return False
    if 'line' in cond and not abs(c.z - line_z(cond['line'], c.x)) < cond['half']: return False
    for k, axis, lo in (('x_min', 0, True), ('x_max', 0, False), ('y_min', 1, True), ('y_max', 1, False),
                        ('z_min', 2, True), ('z_max', 2, False)):
        if k in cond and not (c[axis] > cond[k] if lo else c[axis] < cond[k]): return False
    if 'any' in cond and not any(meets(c, a) for a in cond['any']): return False
    return True


log = []
bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
for op in spec.get('shape', {}).get('ops', []):
    kind = op['op']
    if kind == 'press':
        tree = BVHTree.FromBMesh(bm)

        def front(x, z):
            hit = tree.ray_cast(Vector((x, -2, z)), Vector((0, 1, 0)))
            return hit[0].y if hit[0] else 0.0
        n = 0
        for v in bm.verts:
            x, y, z = v.co
            zc = line_z(op['line'], x)
            if op['x'][0] < x < op['x'][1] and abs(z - zc) < op['half']:
                hi, lo = zc + op['probe'], zc - op['probe']
                t = (hi - z) / (hi - lo)
                ref = front(x, hi) * (1 - t) + front(x, lo) * t
                if y < ref:
                    v.co.y = ref; n += 1
        log.append(('press', n))
    elif kind == 'remove':
        gone = [f for f in bm.faces if meets(f.calc_center_median(), op)]
        bmesh.ops.delete(bm, geom=gone, context='FACES'); bm.faces.ensure_lookup_table()
        log.append(('remove', len(gone)))
    elif kind == 'merge':
        bm.to_mesh(me); bm.free(); bm = bmesh.new(); bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=op.get('dist', 1e-5))
    elif kind == 'fill':
        bmesh.ops.holes_fill(bm, edges=bm.edges, sides=op.get('sides', 80)); bm.faces.ensure_lookup_table()
    elif kind == 'keep_largest':
        parts = []; seen = set()
        for v in bm.verts:
            if v in seen: continue
            stack = [v]; part = []; seen.add(v)
            while stack:
                u = stack.pop(); part.append(u)
                for e in u.link_edges:
                    w = e.other_vert(u)
                    if w not in seen: seen.add(w); stack.append(w)
            parts.append(part)
        parts.sort(key=len, reverse=True)
        bmesh.ops.delete(bm, geom=[v for p in parts[1:] for v in p], context='VERTS')
        log.append(('pieces dropped', len(parts) - 1))
    else:
        raise ValueError('unknown shape op ' + kind)
bm.to_mesh(me); bm.free()
bpy.context.view_layer.objects.active = obj
dec = obj.modifiers.new('Budget', 'DECIMATE'); dec.ratio = min(1, BUDGET / len(me.polygons)); dec.use_collapse_triangulate = True
bpy.ops.object.modifier_apply(modifier=dec.name)
for p in me.polygons: p.use_smooth = True
obj.name = 'Body'; me.name = 'Body'
zs = [v.co.z for v in me.vertices]
info = {'box': box, 'faces': len(me.polygons), 'height': round(max(zs) - min(zs), 4), 'ops': log}
(work / 'shape.json').write_text(json.dumps(info, indent=1))
print('SHAPE', info, flush=True)
bpy.ops.wm.save_as_mainfile(filepath=str(work / 'shape.blend'))
