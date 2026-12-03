"""Creature pipeline review (#356): contact sheets of every clip, to judge the motion by eye.

    blender -b --factory-startup -P tools/creatures_v2/sheet.py -- SPEC [CLIP ...]

Renders each clip (or those named) at five moments from a raised three-quarter view in the
model's own colours, with the floor marked, into WORK/sheets/<clip>.png, then one strip per clip
in WORK/sheets/all.png (needs Pillow in the OpenCV Python; else the single frames remain).
"""
import bpy, json, math, sys, subprocess
from pathlib import Path
from mathutils import Vector, Matrix
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, work_dir, blender_args
from blendlib import setup_scene

args = blender_args(); spec = load_spec(args[0]); work = work_dir(spec)
only = args[1:]
d = work / 'sheets'; d.mkdir(exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(work / f"{spec['name']}-baked.blend"))
rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
mesh = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
sc = setup_scene('texture'); sc.display.shading.light = 'STUDIO'; sc.render.film_transparent = False
sc.world = sc.world or bpy.data.worlds.new('W')
xs = [v.co.x for v in mesh.data.vertices]; ys = [v.co.y for v in mesh.data.vertices]; zs = [v.co.z for v in mesh.data.vertices]
size = max(max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs))
centre = Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, (max(zs)) * .45))
# Floor: a thin grey plate with a 0.1 m grid of lines, so dips show.
bpy.ops.mesh.primitive_grid_add(x_subdivisions=int(size * 30) + 2, y_subdivisions=int(size * 30) + 2, size=size * 3)
floor = bpy.context.object
fm = bpy.data.materials.new('Floor'); floor.data.materials.append(fm); floor.color = (0.25, 0.25, 0.27, 1)
wire = floor.modifiers.new('W', 'WIREFRAME'); wire.thickness = 0.004 * size; wire.use_replace = False
cam_data = bpy.data.cameras.new('C'); cam_data.type = 'ORTHO'; cam_data.ortho_scale = size * 1.05
cam = bpy.data.objects.new('C', cam_data); sc.collection.objects.link(cam); sc.camera = cam
eye = centre + Vector((size * 1.4, -size * 2.0, size * 0.9))
direction = (centre - eye).normalized()
cam.matrix_world = Matrix.Translation(eye) @ direction.to_track_quat('-Z', 'Y').to_matrix().to_4x4()
sc.render.resolution_x = 360; sc.render.resolution_y = 360
sc.display.shading.color_type = 'TEXTURE'
made = []
for act in sorted(bpy.data.actions, key=lambda a: a.name):
    if only and act.name not in only: continue
    rig.animation_data.action = act
    a, b = (int(v) for v in act.frame_range)
    for i, f in enumerate(sorted({a, a + (b - a) // 4, a + (b - a) // 2, a + 3 * (b - a) // 4, b})):
        sc.frame_set(f)
        sc.render.filepath = str(d / f'{act.name}-{i}.png')
        bpy.ops.render.render(write_still=True)
    made.append(act.name)
(d / 'clips.json').write_text(json.dumps(made))
py = spec.get('python', r'C:/AI/ComfyUI_windows_portable/python_embeded/python.exe')
subprocess.run([py, '-I', '-c', '''
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw
d = Path(sys.argv[1]); clips = json.loads((d / "clips.json").read_text())
rows = []
for c in clips:
    ims = [Image.open(p) for p in sorted(d.glob(c + "-[0-9].png"))]
    row = Image.new("RGB", (360 * len(ims) + 120, 360), (30, 30, 30))
    ImageDraw.Draw(row).text((6, 6), c, fill=(230, 230, 230))
    for i, im in enumerate(ims): row.paste(im.convert("RGB"), (120 + 360 * i, 0))
    rows.append(row)
sheet = Image.new("RGB", (max(r.width for r in rows), 360 * len(rows)), (30, 30, 30))
for i, r in enumerate(rows): sheet.paste(r, (0, 360 * i))
sheet.save(d / "all.png")
''', str(d)])
print('SHEET', spec['name'], made, flush=True)
