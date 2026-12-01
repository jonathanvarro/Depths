"""Hand-fix step for the generated-prop cleanup (docs/local-3d-generation.md): smooth away a small
bump, spike or jagged patch (e.g. a painting highlight that TripoSG turned into geometry, or the
ragged seam left by remove_thin.py).

Moves only the vertices of OBJECT within RADIUS metres of CENTRE (x,y,z in the saved file's metres),
relaxing them toward their neighbours. Vertices outside the patch do not move. Then saves the .blend
and exports every object to the GLB. Find CENTRE by rendering (render.py) and reading vertex
positions in Blender; check the result with renders.

    blender -b MODEL.blend -P tools/triposg/blender/smooth_patch.py -- OBJECT X,Y,Z RADIUS OUT.blend OUT.glb [key=value ...]

Options:
    facing=front  only vertices facing the front (-Y in Blender); facing=all for any direction
    iters=20      relax passes (each moves 60% toward the neighbours' average); fewer = gentler,
                  since many passes also shrink rounded surfaces a little

    idol chest: -- idol_niche_idol 0.035,-0.042,0.53 0.03 idol-niche.blend idol-niche.glb
    newt neck:  -- pale_newt_body X,Y,Z 0.08 newt.blend newt.glb facing=all iters=6   (once per side)
"""
import bpy, bmesh, sys, mathutils
a=sys.argv[sys.argv.index('--')+1:]
name=a[0]; centre=mathutils.Vector([float(x) for x in a[1].split(',')]); R=float(a[2]); out_blend,out_glb=a[3],a[4]
opt=dict(facing='front',iters='20')
for kv in a[5:]:
    k,v=kv.split('=',1)
    if k not in opt: sys.exit(f'unknown option {k}')
    opt[k]=v
o=bpy.data.objects[name]; mw=o.matrix_world
bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
patch=[v for v in bm.verts if ((mw@v.co)-centre).length<R and (opt['facing']=='all' or v.normal.y<0)]
if not patch: sys.exit('no matching vertices within the radius')
for it in range(int(opt['iters'])):
    new={v:sum((e.other_vert(v).co for e in v.link_edges),mathutils.Vector())/len(v.link_edges) for v in patch}
    for v,p in new.items(): v.co=v.co.lerp(p,0.6)
bm.to_mesh(o.data); bm.free()
print('smoothed',len(patch),'vertices on',name)
bpy.ops.wm.save_as_mainfile(filepath=out_blend)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out_glb,export_format='GLB',use_selection=True,export_apply=True)
