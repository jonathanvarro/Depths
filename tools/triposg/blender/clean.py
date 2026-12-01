"""Step 2 of the generated-prop cleanup (docs/local-3d-generation.md, "Cleaning up a generated prop").

Opens the .blend from strip.py and: scales to 1.0 m across, centres it, floor at z=0 (glTF y=0);
voxel-remeshes at 8 mm (melts thin noisy layers into solid); cuts away everything below CUT metres
(noisy ground layers and the bottoms of stones, which then look bedded in); removes leftover crumbs;
decimates to TRIS triangles in total; smooth shading at 60 degrees; adds a 320-triangle ash mound
(5 cm high, 0.94 m wide); Smart UV projects both; saves the master and exports the GLB.

The ash mound and 1.0 m size suit a firepit; change them for other props.

    blender -b STRIPPED.blend -P tools/triposg/blender/clean.py -- OUT.blend OUT.glb CUT TRIS
    e.g. firepit: CUT 0.06, TRIS 2900
"""
import bpy, bmesh, sys, math, mathutils, random
argv=sys.argv[sys.argv.index('--')+1:]
out_blend,out_glb=argv[0],argv[1]
CUT=float(argv[2]); TRIS=int(argv[3]); VOXEL=0.008
o=[o for o in bpy.context.scene.objects if o.type=='MESH'][0]
o.name='firepit_stones_logs'; o.data.name='firepit_stones_logs'
bpy.context.view_layer.objects.active=o; o.select_set(True)
vs=[o.matrix_world@v.co for v in o.data.vertices]
lo=mathutils.Vector([min(v[i] for v in vs) for i in range(3)]); hi=mathutils.Vector([max(v[i] for v in vs) for i in range(3)])
s=1.0/max(hi.x-lo.x,hi.y-lo.y)
c=mathutils.Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
o.data.transform(mathutils.Matrix.Scale(s,4)@mathutils.Matrix.Translation(-c)); o.matrix_world=mathutils.Matrix()
o.data.remesh_voxel_size=VOXEL; o.data.remesh_voxel_adaptivity=0.0
bpy.ops.object.voxel_remesh()
# cut away the ember carpet and stone bottoms below CUT
bm=bmesh.new(); bm.from_mesh(o.data)
geom=bm.verts[:]+bm.edges[:]+bm.faces[:]
bmesh.ops.bisect_plane(bm,geom=geom,plane_co=(0,0,CUT),plane_no=(0,0,1),clear_inner=True)
for v in bm.verts: v.co.z-=CUT
bm.to_mesh(o.data); bm.free()
# drop leftover crumbs: loose parts that are small or barely rise above the cut
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.mesh.separate(type='LOOSE'); bpy.ops.object.mode_set(mode='OBJECT')
parts=[p for p in bpy.context.scene.objects if p.type=='MESH']
kept=[]
for p in parts:
    zs=[v.co.z for v in p.data.vertices]; xs=[v.co.x for v in p.data.vertices]; ys=[v.co.y for v in p.data.vertices]
    big=max(max(xs)-min(xs),max(ys)-min(ys))
    if max(zs)<0.03 or big<0.05 or len(zs)<150: bpy.data.objects.remove(p)
    else: kept.append(p)
print('parts kept',len(kept),'of',len(parts))
bpy.ops.object.select_all(action='DESELECT')
for p in kept: p.select_set(True)
bpy.context.view_layer.objects.active=kept[0]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active; o.name='firepit_stones_logs'
before=sum(len(p.vertices)-2 for p in o.data.polygons)
ASH_TRIS=320
d=o.modifiers.new('dec','DECIMATE'); d.decimate_type='COLLAPSE'; d.ratio=(TRIS-ASH_TRIS)/before; d.use_collapse_triangulate=True
bpy.ops.object.modifier_apply(modifier=d.name)
for v in o.data.vertices: v.co.z=max(v.co.z,0.0)
bpy.ops.object.shade_auto_smooth(angle=math.radians(60))
for md in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=md.name)
# ash mound: low polar disc, one-sided top surface
rng=random.Random(7); R=0.47; RINGS=9; SEG=20
bm=bmesh.new(); centre=bm.verts.new((0,0,0.05)); rings=[]
for i in range(1,RINGS+1):
    r=R*i/RINGS; ring=[]
    for j in range(SEG):
        a=2*math.pi*j/SEG+(i%2)*math.pi/SEG
        rr=r*(1+rng.uniform(-0.05,0.05)) if i<RINGS else r
        h=0.05*(1-(rr/R)**2)**1.4+ (rng.uniform(-0.004,0.004) if i<RINGS else 0)
        ring.append(bm.verts.new((rr*math.cos(a),rr*math.sin(a),max(h,0.0))))
    rings.append(ring)
for j in range(SEG): bm.faces.new((centre,rings[0][j],rings[0][(j+1)%SEG]))
for i in range(RINGS-1):
    a,b=rings[i],rings[i+1]
    for j in range(SEG): bm.faces.new((a[j],b[j],b[(j+1)%SEG],a[(j+1)%SEG]))
bmesh.ops.triangulate(bm,faces=bm.faces[:])
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
me=bpy.data.meshes.new('firepit_ash'); bm.to_mesh(me); bm.free()
ash=bpy.data.objects.new('firepit_ash',me); bpy.context.scene.collection.objects.link(ash)
for p in me.polygons: p.use_smooth=True
def material(name,col,rough):
    m=bpy.data.materials.new(name); m.use_nodes=True
    b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=col; b.inputs['Roughness'].default_value=rough; return m
o.data.materials.clear(); o.data.materials.append(material('firepit_stone',(0.42,0.40,0.37,1),0.9))
ash.data.materials.append(material('firepit_ash',(0.10,0.09,0.085,1),1.0))
for ob in (o,ash):
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=0.01); bpy.ops.object.mode_set(mode='OBJECT')
root=bpy.data.objects.new('firepit_unlit',None); bpy.context.scene.collection.objects.link(root)
o.parent=root; ash.parent=root
tris=sum(len(p.vertices)-2 for ob in (o,ash) for p in ob.data.polygons)
vs=[v.co for ob in (o,ash) for v in ob.data.vertices]
print('RESULT tris',tris,'(stones/logs',sum(len(p.vertices)-2 for p in o.data.polygons),') size',[round(max(v[i] for v in vs)-min(v[i] for v in vs),3) for i in range(3)],'zmin',round(min(v.z for v in vs),4))
bpy.ops.wm.save_as_mainfile(filepath=out_blend)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out_glb,export_format='GLB',use_selection=True,export_apply=True)
