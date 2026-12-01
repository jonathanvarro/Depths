"""Hand-fix step for the generated-prop cleanup (docs/local-3d-generation.md): delete thin detail
(e.g. a creature's feathery gills) inside a box, keeping the thick body around it.

Run on the .blend from strip.py (source units, before clean.py scales it). For every face whose
centre is inside the box, casts a ray inward; if the opposite surface is closer than THICK the face
is part of something thin and is deleted. Then keeps only the largest connected piece (dropping
loose remains), closes the holes left in the box, relaxes the vertices around the closed holes, and
saves. Map where the thin faces are first (see the doc's newt example) so the box avoids thin parts
you want to keep, like toes or teeth.

    blender -b STRIPPED.blend -P tools/triposg/blender/remove_thin.py -- OUT.blend THICK x0,x1,y0,y1,z0,z1
    e.g. Pale Newt gills: -- newt-nogills.blend 0.02 -1,1,-0.71,-0.38,0.03,0.4
"""
import bpy, bmesh, sys, mathutils
from mathutils.bvhtree import BVHTree
a=sys.argv[sys.argv.index('--')+1:]
out=a[0]; THICK=float(a[1]); box=[float(x) for x in a[2].split(',')]
def inside(c): return box[0]<=c.x<=box[1] and box[2]<=c.y<=box[3] and box[4]<=c.z<=box[5]
o=[o for o in bpy.context.scene.objects if o.type=='MESH'][0]
bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update(); tree=BVHTree.FromBMesh(bm)
dead=[]
for f in bm.faces:
    c=f.calc_center_median()
    if not inside(c): continue
    hit=tree.ray_cast(c-f.normal*1e-4,-f.normal,THICK)
    if hit[0] is not None: dead.append(f)
bmesh.ops.delete(bm,geom=dead,context='FACES')
bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
# keep only the largest connected piece
bm.verts.ensure_lookup_table(); seen=set(); best=[]
for v in bm.verts:
    if v in seen: continue
    comp=[]; st=[v]; seen.add(v)
    while st:
        x=st.pop(); comp.append(x)
        for e in x.link_edges:
            y=e.other_vert(x)
            if y not in seen: seen.add(y); st.append(y)
    if len(comp)>len(best): best=comp
keep=set(best)
bmesh.ops.delete(bm,geom=[v for v in bm.verts if v not in keep],context='VERTS')
# untangle the seams: a vertex where hole edges meet more than twice (or a dangling face) would make
# the hole filler give up, so remove such spots until every hole is a simple ring
for _ in range(10):
    bad=[v for v in bm.verts if sum(1 for e in v.link_edges if e.is_boundary)>2
         or any(not e.is_manifold and not e.is_boundary for e in v.link_edges)]
    bad+=[v for v in bm.verts if v.link_faces and all(sum(1 for e in f.edges if e.is_boundary)>=2 for f in v.link_faces)]
    if not bad: break
    bmesh.ops.delete(bm,geom=list(set(bad)),context='VERTS')
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
# close the holes, then relax the ring around them
loops=[]; seen=set()
for e in bm.edges:
    if not e.is_boundary or e in seen: continue
    loop=[]; st=[e]; seen.add(e)
    while st:
        x=st.pop(); loop.append(x)
        for v in x.verts:
            for y in v.link_edges:
                if y.is_boundary and y not in seen: seen.add(y); st.append(y)
    loops.append(loop)  # TripoSG meshes are closed, so every hole now is one this script made
ring=set(v for loop in loops for e in loop for v in e.verts)
for loop in loops: bmesh.ops.holes_fill(bm,edges=loop,sides=0)
bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
print('open edges left:',sum(1 for e in bm.edges if e.is_boundary))
for _ in range(2):  # grow the ring to its neighbours so the patch blends in
    ring|=set(e.other_vert(v) for v in list(ring) for e in v.link_edges)
for _ in range(15):
    new={v:sum((e.other_vert(v).co for e in v.link_edges),mathutils.Vector())/len(v.link_edges) for v in ring if v.link_edges}
    for v,p in new.items(): v.co=v.co.lerp(p,0.5)
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
bm.to_mesh(o.data); bm.free()
print('removed',len(dead),'thin faces; closed',len(loops),'holes; relaxed',len(ring),'vertices')
bpy.ops.wm.save_as_mainfile(filepath=out)
