"""The Executioner in 3D, step 1: clean body shape from the TripoSG trial (owner, 2026-12-02).

    blender -b --factory-startup -P tools/executioner_3d/shape.py -- RAW.glb OUT.blend

RAW.glb is TripoSG's mesh from art/source/jail-execution-sharp-v3/06-executioner-undead-study.png
(seed 7, own alpha; see docs/executioner-3d.md). This step:
- scales him to HEIGHT metres, feet on the floor (z=0), centred, front toward -Y;
- removes the fused axe (its head, and the haft in front of the apron and beyond his left hand),
  measured on a metre-gridded front render of the scaled mesh: the blade and the haft's end are
  cut away, the haft between his fists (fused to the apron) is pressed flat into it. The axe is
  rebuilt as its own part in rig.py;
- fills the cut holes (fists, apron), keeps the largest piece and decimates to BUDGET.
"""
import bpy, bmesh, sys, math
from mathutils import Vector

raw, out = sys.argv[sys.argv.index('--') + 1:][:2]
HEIGHT = 2.15
BUDGET = 9000          # before the final per-surface budgets in rig.py

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=raw)
obj = [o for o in bpy.context.scene.objects if o.type == 'MESH'][0]
bpy.context.view_layer.objects.active = obj; obj.select_set(True)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
me = obj.data
xs = [v.co.x for v in me.vertices]; ys = [v.co.y for v in me.vertices]; zs = [v.co.z for v in me.vertices]
MX0, MX1, MZ0, MZ1 = min(xs), max(xs), min(zs), max(zs)
s = HEIGHT / (MZ1 - MZ0)
cy = (min(ys) + max(ys)) / 2
for v in me.vertices:
    v.co = Vector(((v.co.x - (MX0 + MX1) / 2) * s, (v.co.y - cy) * s, (v.co.z - MZ0) * s))
W = (MX1 - MX0) * s


def in_poly(x, z, poly):
    inside = False
    for i in range(len(poly)):
        (x1, z1), (x2, z2) = poly[i], poly[i - 1]
        if (z1 > z) != (z2 > z) and x < (x2 - x1) * (z - z1) / (z2 - z1) + x1:
            inside = not inside
    return inside


# The axe, measured on a metre-gridded front render of the scaled seed-7 mesh (TripoSG follows
# the painting closely but not exactly, so outlines are taken from the mesh itself).
def haft_z(x):
    return 0.81 - 0.10 * x                       # haft centre line, sloping down to his right hand
BLADE = [(0.36, 0.90), (0.44, 0.90), (0.79, 1.15), (0.81, 0.29), (0.68, 0.29), (0.11, 0.52), (0.30, 0.64), (0.36, 0.70)]
LEFT_FIST, RIGHT_FIST = -0.63, 0.36             # outer edges of the fists on the haft
GAP = (-0.52, 0.27)                              # the haft between the fists, over the apron

from mathutils.bvhtree import BVHTree
bm = bmesh.new(); bm.from_mesh(me); bm.faces.ensure_lookup_table()
tree = BVHTree.FromBMesh(bm)


def front(x, z):
    hit = tree.ray_cast(Vector((x, -2, z)), Vector((0, 1, 0)))
    return hit[0].y if hit[0] else 0.0


# 1. Between the fists the haft is fused to the apron: press it back flat into the apron,
# whose depth is read just above and below the haft.
pressed = 0
for v in bm.verts:
    x, y, z = v.co
    if GAP[0] < x < GAP[1] and abs(z - haft_z(x)) < 0.045:
        hi, lo = haft_z(x) + 0.055, haft_z(x) - 0.055
        t = (hi - z) / (hi - lo)
        ref = front(x, hi) * (1 - t) + front(x, lo) * t
        if y < ref:
            v.co.y = ref; pressed += 1
# 2. The blade (all of it beyond his right fist; in front of the leg only where it crosses it) and
# the haft's end beyond his left fist.
remove = []
for f in bm.faces:
    c = f.calc_center_median()
    if in_poly(c.x, c.z, BLADE) and (c.x > RIGHT_FIST or c.y < -0.225):
        remove.append(f)
    elif c.x < LEFT_FIST and abs(c.z - haft_z(c.x)) < 0.07:
        remove.append(f)
bmesh.ops.delete(bm, geom=remove, context='FACES')
bm.to_mesh(me); bm.free()
print('REMOVED axe faces', len(remove), 'pressed', pressed, flush=True)

# Close the cuts (fists, apron) and keep only the body.
bm = bmesh.new(); bm.from_mesh(me)
bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
bmesh.ops.holes_fill(bm, edges=bm.edges, sides=400)
# A fill that spans the axe head's outline is not body: take it off, close the small stump left.
bm.faces.ensure_lookup_table()
stray = [f for f in bm.faces if (lambda c: in_poly(c.x, c.z, BLADE) and c.x > RIGHT_FIST + .03 or c.x < LEFT_FIST - .03 and abs(c.z - haft_z(c.x)) < .07)(f.calc_center_median())]
bmesh.ops.delete(bm, geom=stray, context="FACES")
bmesh.ops.holes_fill(bm, edges=bm.edges, sides=80)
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
bm.to_mesh(me); bm.free()
dec = obj.modifiers.new('Budget', 'DECIMATE'); dec.ratio = min(1, BUDGET / len(me.polygons)); dec.use_collapse_triangulate = True
bpy.ops.object.modifier_apply(modifier=dec.name)
for p in me.polygons: p.use_smooth = True
obj.name = 'Body'; me.name = 'Body'
obj['box_width'] = W     # the painting fit in textures.py spans this width
zs = [v.co.z for v in me.vertices]
print('SHAPE', len(me.polygons), 'faces, pieces dropped', len(parts) - 1, 'height', round(max(zs) - min(zs), 3),
      'width', round(W, 3), flush=True)
bpy.ops.wm.save_as_mainfile(filepath=out)
