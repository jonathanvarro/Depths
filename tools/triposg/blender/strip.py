"""Step 1 of the generated-prop cleanup (docs/local-3d-generation.md, "Cleaning up a generated prop").

Keeps only the largest connected piece of a TripoSG GLB (for the firepit: the stones and logs) and
drops every other loose piece (the flame spike, ember crumbs). Check the result: if a wanted part
was a separate piece, keep it by hand in the saved .blend.

    blender -b --factory-startup -P tools/triposg/blender/strip.py -- IN.glb OUT.blend
"""
import bpy, bmesh, sys, math, mathutils
argv=sys.argv[sys.argv.index('--')+1:]
src,out=argv[0],argv[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
o=[o for o in bpy.context.scene.objects if o.type=='MESH'][0]
bpy.context.view_layer.objects.active=o; o.select_set(True)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.separate(type='LOOSE'); bpy.ops.object.mode_set(mode='OBJECT')
parts=sorted([p for p in bpy.context.scene.objects if p.type=='MESH'],key=lambda p:-len(p.data.vertices))
main=parts[0]
for p in parts[1:]: bpy.data.objects.remove(p)
print('kept',len(main.data.vertices),'verts')
bpy.ops.wm.save_as_mainfile(filepath=out)
