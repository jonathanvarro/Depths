"""Project a front-view painting onto the front faces of a cleaned TripoSG slab.

The painting's crop must match the mesh's front silhouette (TripoSG fits the mesh to the image's
mask bounding box, so crop the painting to that box). Front-facing faces get UVs straight from
their x/z position; back/edge faces get a plain stone material.

    blender -b CLEANED.blend -P project_front.py -- OBJECT TEXTURE.png R,G,B OUT.blend OUT.glb
"""
import bpy, bmesh, sys, math
a=sys.argv[sys.argv.index('--')+1:]
name,tex,rgb,out_blend,out_glb=a[0],a[1],[float(x) for x in a[2].split(',')],a[3],a[4]
o=bpy.data.objects[name]
vs=[v.co for v in o.data.vertices]
x0,x1=min(v.x for v in vs),max(v.x for v in vs); z0,z1=min(v.z for v in vs),max(v.z for v in vs)
face=bpy.data.materials.new(name+'_face'); face.use_nodes=True
nt=face.node_tree; b=nt.nodes['Principled BSDF']; b.inputs['Roughness'].default_value=0.9
img=nt.nodes.new('ShaderNodeTexImage'); img.image=bpy.data.images.load(tex); img.interpolation='Linear'
nt.links.new(img.outputs['Color'],b.inputs['Base Color'])
plain=bpy.data.materials.new(name+'_stone'); plain.use_nodes=True
pb=plain.node_tree.nodes['Principled BSDF']; pb.inputs['Base Color'].default_value=(*rgb,1); pb.inputs['Roughness'].default_value=0.9
o.data.materials.clear(); o.data.materials.append(face); o.data.materials.append(plain)
bm=bmesh.new(); bm.from_mesh(o.data); bm.normal_update()
uv=bm.loops.layers.uv.active or bm.loops.layers.uv.new()
y0,y1=min(v.y for v in vs),max(v.y for v in vs)
front=rim=0
for f in bm.faces:
    if f.normal.y < -0.35:   # facing the viewer: the painting, projected straight on
        f.material_index=0; front+=1
        for l in f.loops: l[uv].uv=((l.vert.co.x-x0)/(x1-x0),(l.vert.co.z-z0)/(z1-z0))
    elif f.normal.y < 0.5:   # the rim: a strip of the painting's rocky left border, mapped by depth
        f.material_index=0; rim+=1    # (stops the front projection smearing into streaks)
        for l in f.loops: l[uv].uv=(0.03+0.09*(l.vert.co.y-y0)/(y1-y0),(l.vert.co.z-z0)/(z1-z0))
    else:                    # the back, against the wall: plain stone
        f.material_index=1
        for l in f.loops: l[uv].uv=((l.vert.co.x-x0)/(x1-x0),(l.vert.co.z-z0)/(z1-z0))
bm.to_mesh(o.data); bm.free()
print('PROJECTED',front,'front +',rim,'rim faces of',len(o.data.polygons))
bpy.ops.wm.save_as_mainfile(filepath=out_blend)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out_glb,export_format='GLB',use_selection=True,export_apply=True)
