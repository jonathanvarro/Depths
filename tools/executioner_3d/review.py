"""Contact sheet of the Executioner's clips (review only).

    blender -b build/local-executioner-v1/executioner-baked.blend -P tools/executioner_3d/review.py -- OUT_DIR [clip[:frame] ...]

Renders each clip (or the named frames) front three-quarter, lit like a torch from the side.
"""
import bpy, sys, math
from mathutils import Vector
args = sys.argv[sys.argv.index('--') + 1:]
out = args[0]; only = args[1:]
sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'
sc.render.resolution_x = 400; sc.render.resolution_y = 480
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True
w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.03, 0.03, 0.035, 1)
sun = bpy.data.objects.new('sun', bpy.data.lights.new('sun', 'SUN')); sun.data.energy = 3.5
sun.rotation_euler = (0.9, 0.0, -0.6); sc.collection.objects.link(sun)
cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (1.7, -3.6, 1.5); cam.rotation_euler = (Vector((0, 0, 1.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
cam.data.lens = 32
rig = bpy.data.objects['Executioner']
want = {}
for a in only:
    name, _, f = a.partition(':'); want.setdefault(name, []).append(int(f) if f else None)
for act in bpy.data.actions:
    if only and act.name not in want: continue
    rig.animation_data.action = act
    end = int(act.frame_range[1])
    picked = [f for f in want.get(act.name, [None]) if f is not None]
    for f in picked or sorted({0, end // 4, end // 2, (3 * end) // 4, end}):
        sc.frame_set(f)
        sc.render.filepath = f'{out}/{act.name}_{f:02d}.png'; bpy.ops.render.render(write_still=True)
