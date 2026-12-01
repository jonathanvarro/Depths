"""Step 2 of the generated-prop cleanup (docs/local-3d-generation.md, "Cleaning up a generated prop").

Opens the .blend from strip.py and: scales to SIZE m across, centres it, floor at z=0 (glTF y=0);
voxel-remeshes (melts thin noisy layers into solid; voxel=0 skips it); cuts away everything below
CUT metres (noisy ground layers and the bottoms of stones, which then look bedded in); removes
leftover crumbs; decimates to TRIS triangles in total; smooth shading at 60 degrees; optionally adds
a 320-triangle ash mound (5 cm high, 0.94 of SIZE wide); Smart UV projects; saves the master and
exports the GLB.

    blender -b STRIPPED.blend -P tools/triposg/blender/clean.py -- OUT.blend OUT.glb CUT TRIS [key=value ...]

Options (defaults suit the firepit):
    size=1.0        width of the longer floor side, metres
    voxel=0.008     remesh voxel size, metres (0 = no remesh)
    mound=1         add the ash mound (0 = none)
    piece=0.05      remove loose pieces narrower than this (metres) or rising < 3 cm above the cut
    name=firepit    prefix for object/material names
    main=stones_logs  name of the main object after the prefix
    split=x0,x1,y0,y1,z0,z1  move faces whose centre is inside this box (final metres, after the
                    cut) into their own object, fill the holes on both sides, and give it its own budget
    split_tris=1000 triangles for the split part (taken from TRIS)
    split_name=part name of the split part after the prefix

    firepit:      ... -- firepit-unlit.blend firepit-unlit.glb 0.06 2900
    goblin stash: ... -- goblin-stash.blend goblin-stash.glb 0.005 2900 voxel=0 mound=0 piece=0.03 name=goblin_stash main=pile
    idol niche:   ... -- idol-niche.blend idol-niche.glb 0.005 2900 size=1.2 voxel=0 mound=0 name=idol_niche main=niche
                      split=-0.26,0.28,-0.27,0.23,0.235,0.9 split_tris=1000 split_name=idol
"""
import bpy, bmesh, sys, math, mathutils, random
argv=sys.argv[sys.argv.index('--')+1:]
out_blend,out_glb=argv[0],argv[1]
CUT=float(argv[2]); TRIS=int(argv[3])
opt=dict(size='1.0',voxel='0.008',mound='1',piece='0.05',name='firepit',main='stones_logs',
         split='',split_tris='1000',split_name='part')
for a in argv[4:]:
    k,v=a.split('=',1)
    if k not in opt: sys.exit(f'unknown option {k}')
    opt[k]=v
SIZE=float(opt['size']); VOXEL=float(opt['voxel']); MOUND=opt['mound']=='1'; PIECE=float(opt['piece'])
NAME=opt['name']; MAIN=f"{NAME}_{opt['main']}"
o=[o for o in bpy.context.scene.objects if o.type=='MESH'][0]
o.name=MAIN; o.data.name=MAIN
bpy.context.view_layer.objects.active=o; o.select_set(True)
vs=[o.matrix_world@v.co for v in o.data.vertices]
lo=mathutils.Vector([min(v[i] for v in vs) for i in range(3)]); hi=mathutils.Vector([max(v[i] for v in vs) for i in range(3)])
s=SIZE/max(hi.x-lo.x,hi.y-lo.y)
c=mathutils.Vector(((lo.x+hi.x)/2,(lo.y+hi.y)/2,lo.z))
o.data.transform(mathutils.Matrix.Scale(s,4)@mathutils.Matrix.Translation(-c)); o.matrix_world=mathutils.Matrix()
if VOXEL>0:
    o.data.remesh_voxel_size=VOXEL; o.data.remesh_voxel_adaptivity=0.0
    bpy.ops.object.voxel_remesh()
# cut away noisy ground layers and stone bottoms below CUT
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
    if max(zs)<0.03 or big<PIECE or len(zs)<150: bpy.data.objects.remove(p)
    else: kept.append(p)
print('parts kept',len(kept),'of',len(parts))
bpy.ops.object.select_all(action='DESELECT')
for p in kept: p.select_set(True)
kept.sort(key=lambda p:-len(p.data.vertices))
bpy.context.view_layer.objects.active=kept[0]; bpy.ops.object.join(); o=bpy.context.view_layer.objects.active
o.name=MAIN; o.data.name=MAIN
def material(name,col,rough):
    m=bpy.data.materials.new(name); m.use_nodes=True
    b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=col; b.inputs['Roughness'].default_value=rough; return m
def fill_holes_in(ob,box):
    """Close open boundary loops whose centre lies inside box (the seam left by a split)."""
    bm=bmesh.new(); bm.from_mesh(ob.data)
    edges=[e for e in bm.edges if e.is_boundary]
    seen=set(); filled=0
    for e in edges:
        if e in seen: continue
        loop=[]; st=[e]; seen.add(e)
        while st:
            x=st.pop(); loop.append(x)
            for v in x.verts:
                for y in v.link_edges:
                    if y.is_boundary and y not in seen: seen.add(y); st.append(y)
        c=sum((v.co for x in loop for v in x.verts),mathutils.Vector())/(2*len(loop))
        if inside(c,box):
            bmesh.ops.holes_fill(bm,edges=loop,sides=0); filled+=1
    bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.to_mesh(ob.data); bm.free(); return filled
def inside(c,b): return b[0]<=c.x<=b[1] and b[2]<=c.y<=b[3] and b[4]<=c.z<=b[5]
def decimate(ob,tris):
    before=sum(len(p.vertices)-2 for p in ob.data.polygons)
    d=ob.modifiers.new('dec','DECIMATE'); d.decimate_type='COLLAPSE'; d.ratio=min(1.0,tris/before); d.use_collapse_triangulate=True
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
    bpy.ops.object.modifier_apply(modifier=d.name)
    for v in ob.data.vertices: v.co.z=max(v.co.z,0.0)
    bpy.ops.object.shade_auto_smooth(angle=math.radians(60))
    for md in list(ob.modifiers): bpy.ops.object.modifier_apply(modifier=md.name)
ASH_TRIS=320 if MOUND else 0
part=None
if opt['split']:
    box=[float(x) for x in opt['split'].split(',')]
    PART=f"{NAME}_{opt['split_name']}"
    bm=bmesh.new(); bm.from_mesh(o.data)
    inbox=set(f for f in bm.faces if inside(f.calc_center_median(),box))
    # keep only the largest connected chunk inside the box; stray slivers of walls stay in the main object
    sel=[]; seen=set()
    for f in inbox:
        if f in seen: continue
        comp=[]; st=[f]; seen.add(f)
        while st:
            x=st.pop(); comp.append(x)
            for e in x.edges:
                for y in e.link_faces:
                    if y in inbox and y not in seen: seen.add(y); st.append(y)
        if len(comp)>len(sel): sel=comp
    print('split box held',len(inbox),'faces; largest chunk',len(sel))
    pm=bpy.data.meshes.new(PART); pbm=bmesh.new(); vmap={}
    for f in sel:
        vs=[]
        for v in f.verts:
            if v not in vmap: vmap[v]=pbm.verts.new(v.co)
            vs.append(vmap[v])
        pbm.faces.new(vs)
    pbm.to_mesh(pm); pbm.free()
    bmesh.ops.delete(bm,geom=sel,context='FACES'); bm.to_mesh(o.data); bm.free()
    part=bpy.data.objects.new(PART,pm); bpy.context.scene.collection.objects.link(part)
    print('split',len(sel),'faces into',PART,'; holes filled: main',fill_holes_in(o,box),'part',fill_holes_in(part,box))
    decimate(part,int(opt['split_tris']))
    part.data.materials.append(material(f'{NAME}_{opt["split_name"]}',(0.62,0.60,0.56,1),0.85))
decimate(o,TRIS-ASH_TRIS-(int(opt['split_tris']) if part else 0))
o.data.materials.clear(); o.data.materials.append(material(f'{NAME}_stone',(0.42,0.40,0.37,1),0.9))
objs=[o]+([part] if part else [])
if MOUND:
    # ash mound: low polar disc, one-sided top surface
    rng=random.Random(7); R=0.47*SIZE; RINGS=9; SEG=20; H=0.05
    bm=bmesh.new(); centre=bm.verts.new((0,0,H)); rings=[]
    for i in range(1,RINGS+1):
        r=R*i/RINGS; ring=[]
        for j in range(SEG):
            a=2*math.pi*j/SEG+(i%2)*math.pi/SEG
            rr=r*(1+rng.uniform(-0.05,0.05)) if i<RINGS else r
            h=H*(1-(rr/R)**2)**1.4+ (rng.uniform(-0.004,0.004) if i<RINGS else 0)
            ring.append(bm.verts.new((rr*math.cos(a),rr*math.sin(a),max(h,0.0))))
        rings.append(ring)
    for j in range(SEG): bm.faces.new((centre,rings[0][j],rings[0][(j+1)%SEG]))
    for i in range(RINGS-1):
        a,b=rings[i],rings[i+1]
        for j in range(SEG): bm.faces.new((a[j],b[j],b[(j+1)%SEG],a[(j+1)%SEG]))
    bmesh.ops.triangulate(bm,faces=bm.faces[:])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    me=bpy.data.meshes.new(f'{NAME}_ash'); bm.to_mesh(me); bm.free()
    ash=bpy.data.objects.new(f'{NAME}_ash',me); bpy.context.scene.collection.objects.link(ash)
    for p in me.polygons: p.use_smooth=True
    ash.data.materials.append(material(f'{NAME}_ash',(0.10,0.09,0.085,1),1.0))
    objs.append(ash)
for ob in objs:
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True); bpy.context.view_layer.objects.active=ob
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=0.01); bpy.ops.object.mode_set(mode='OBJECT')
root=bpy.data.objects.new(f'{NAME}_unlit',None); bpy.context.scene.collection.objects.link(root)
for ob in objs: ob.parent=root
tris=sum(len(p.vertices)-2 for ob in objs for p in ob.data.polygons)
vs=[v.co for ob in objs for v in ob.data.vertices]
print('RESULT tris',tris,f'({MAIN}',sum(len(p.vertices)-2 for p in o.data.polygons),') size',[round(max(v[i] for v in vs)-min(v[i] for v in vs),3) for i in range(3)],'zmin',round(min(v.z for v in vs),4))
bpy.ops.wm.save_as_mainfile(filepath=out_blend)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out_glb,export_format='GLB',use_selection=True,export_apply=True)
