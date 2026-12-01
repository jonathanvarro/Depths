"""Step 1 of the generated-prop cleanup (docs/local-3d-generation.md, "Cleaning up a generated prop").

Splits a TripoSG GLB into its connected pieces and keeps only the wanted ones:
- no MIN_VERTS: only the largest piece (firepit: the stones and logs; drops the flame spike and
  ember crumbs);
- MIN_VERTS given: every piece with at least that many vertices (goblin stash: the pile plus its loose
  rocks and the hanging charm; drops tiny crumbs).
Run tools/triposg/blender/render.py on the result: anything wanted that was dropped must be kept by
hand in the saved .blend.

    blender -b --factory-startup -P tools/triposg/blender/strip.py -- IN.glb OUT.blend [MIN_VERTS]
"""
import bpy, sys
argv=sys.argv[sys.argv.index('--')+1:]
src,out=argv[0],argv[1]
MIN=int(argv[2]) if len(argv)>2 else None
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
o=[o for o in bpy.context.scene.objects if o.type=='MESH'][0]
bpy.context.view_layer.objects.active=o; o.select_set(True)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.separate(type='LOOSE'); bpy.ops.object.mode_set(mode='OBJECT')
parts=sorted([p for p in bpy.context.scene.objects if p.type=='MESH'],key=lambda p:-len(p.data.vertices))
keep=[parts[0]] if MIN is None else [p for p in parts if len(p.data.vertices)>=MIN]
for p in parts:
    if p not in keep: bpy.data.objects.remove(p)
bpy.ops.object.select_all(action='DESELECT')
for p in keep: p.select_set(True)
bpy.context.view_layer.objects.active=keep[0]
if len(keep)>1: bpy.ops.object.join()
main=bpy.context.view_layer.objects.active
print('kept',len(keep),'of',len(parts),'pieces,',len(main.data.vertices),'verts')
bpy.ops.wm.save_as_mainfile(filepath=out)
