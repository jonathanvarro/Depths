"""Step 3 of the generated-prop cleanup (docs/local-3d-generation.md, "Cleaning up a generated prop").

Gives faces within RADIUS metres of the centre a second material (firepit_wood) so the logs can be
textured apart from the stones, then saves the .blend and re-exports the GLB. Check the renders:
the split works when the parts are separated by distance from the centre, as in a firepit.

    blender -b CLEANED.blend -P tools/triposg/blender/wood.py -- RADIUS OUT.glb
    e.g. firepit: RADIUS 0.27
"""
import bpy, bmesh, sys, math
argv=sys.argv[sys.argv.index('--')+1:]
R=float(argv[0]); out_glb=argv[1]
o=bpy.data.objects['firepit_stones_logs']
wood=bpy.data.materials.new('firepit_wood'); wood.use_nodes=True
b=wood.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(0.20,0.13,0.08,1); b.inputs['Roughness'].default_value=0.85
o.data.materials.append(wood)
bm=bmesh.new(); bm.from_mesh(o.data)
# seed: faces near the centre; grow across smooth (non-sharp) edges but stay inside the radius
seed=[f for f in bm.faces if math.hypot(*f.calc_center_median().xy)<R]
for f in seed: f.material_index=1
bm.to_mesh(o.data); bm.free()
print('WOOD faces',len(seed),'of',len(o.data.polygons))
bpy.ops.wm.save_mainfile()
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=out_glb,export_format='GLB',use_selection=True,export_apply=True)
