"""Clay turntable renders for checking a mesh (docs/local-3d-generation.md).

Renders four views (front, side, back, high) of the open .blend to OUT_0..3.png with Eevee.
Objects without a material get a clay one.

    blender -b MODEL.blend -P tools/triposg/blender/render.py -- OUT
"""
import bpy, sys, math, mathutils
argv=sys.argv[sys.argv.index('--')+1:]
out=argv[0]; views=argv[1] if len(argv)>1 else 'std'
objs=[o for o in bpy.context.scene.objects if o.type=='MESH']
mat=bpy.data.materials.new('clay'); mat.use_nodes=True
mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(0.6,0.55,0.5,1)
pts=[]
for o in objs:
    if not o.data.materials: o.data.materials.append(mat)
    pts+=[o.matrix_world@v.co for v in o.data.vertices]
lo=mathutils.Vector([min(p[i] for p in pts) for i in range(3)]); hi=mathutils.Vector([max(p[i] for p in pts) for i in range(3)])
c=(lo+hi)/2; r=(hi-lo).length
sc=bpy.context.scene; sc.render.engine='BLENDER_EEVEE'
sc.render.resolution_x=640; sc.render.resolution_y=480
w=bpy.data.worlds.new('w'); sc.world=w; w.color=(0.15,0.15,0.17)
cam=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera=cam
L=bpy.data.objects.new('sun',bpy.data.lights.new('sun','SUN')); L.data.energy=3; L.rotation_euler=(0.8,0.2,0.6); sc.collection.objects.link(L)
angs=[(0,0.45),(90,0.45),(180,0.45),(0,1.6)] if views=='std' else [(0,0.45),(120,0.6),(240,0.6),(0,3.0)]
for i,(ang,el) in enumerate(angs):
    a=math.radians(ang); d=r*1.2
    cam.location=c+mathutils.Vector((math.sin(a)*d,-math.cos(a)*d,r*el))
    cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=f"{out}_{i}.png"; bpy.ops.render.render(write_still=True)
