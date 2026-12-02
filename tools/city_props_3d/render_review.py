"""Workbench review renders of the finished City props (vertex colour, two views each).
    blender -b --factory-startup -P tools/city_props_3d/render_review.py -- OUT_DIR [ids...]"""
import bpy, math, sys
from pathlib import Path
from mathutils import Vector
ROOT = Path(__file__).resolve().parents[2]
args = sys.argv[sys.argv.index('--') + 1:]
out = Path(args[0]); out.mkdir(parents=True, exist_ok=True)
ids = args[1:] or sorted(p.stem for p in (ROOT / 'art/props/buried-city-v1').glob('*.glb'))
for ident in ids:
    for view, az in (('front', -35), ('back', 145)):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(ROOT / 'art/props/buried-city-v1' / (ident + '.glb')))
        objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
        lo = Vector((min(min((o.matrix_world @ Vector(c))[i] for c in o.bound_box) for o in objs) for i in range(3)))
        hi = Vector((max(max((o.matrix_world @ Vector(c))[i] for c in o.bound_box) for o in objs) for i in range(3)))
        centre = (lo + hi) / 2; r = (hi - lo).length / 2
        sc = bpy.context.scene
        sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'VERTEX'
        sc.display.shading.show_cavity = True
        sc.render.resolution_x = sc.render.resolution_y = 420; sc.render.film_transparent = False
        sc.world = bpy.data.worlds.new('w'); sc.world.color = (0.18, 0.18, 0.2)
        cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera = cam
        a = math.radians(az); e = math.radians(20); d = r * 3.0
        cam.location = centre + Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e))) * d
        cam.rotation_euler = (centre - cam.location).to_track_quat('-Z', 'Y').to_euler()
        cam.data.lens = 50
        sc.render.filepath = str(out / f'{ident}_{view}.png')
        bpy.ops.render.render(write_still=True)
