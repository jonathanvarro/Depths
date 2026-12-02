"""#341: author the lower water gate's shape in Blender, in place of a TripoSG reconstruction.

TripoSG rebuilt this painting as ~160-300 separate closed shells (every kerb stone and bar on its
own). Decimating that to the phone budget shredded it, and a voxel remesh lost the kerb. The object
is plain geometry - a square stone kerb in two courses, a pit, and an iron grate with a cross strap,
hasp and pull ring - so it is built here from bevelled boxes in the painting's proportions. The
finisher then treats it like any raw shape: fitted painting view, painted vertex colour, floor cut.

    blender -b --factory-startup -P tools/story_props_3d/build_gate.py -- RAW_DIR
writes RAW_DIR/lower-water-gate_story_raw.glb (metres, Blender Z up, -Y toward the viewer).
"""
import math
import random
import sys
from pathlib import Path

import bpy

out_dir = Path(sys.argv[sys.argv.index('--') + 1])
bpy.ops.wm.read_factory_settings(use_empty=True)
rng = random.Random(341)
parts = []


def box(x0, x1, y0, y1, z0, z1, bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
    o = bpy.context.object
    o.scale = (x1 - x0, y1 - y0, z1 - z0)
    bpy.ops.object.transform_apply(scale=True)
    if bevel:
        b = o.modifiers.new('Worn edge', 'BEVEL'); b.width = bevel; b.segments = 1
        bpy.ops.object.modifier_apply(modifier=b.name)
    parts.append(o)
    return o


HALF = 0.80          # outer kerb half-width (1.6 m square)
WALL = 0.26          # kerb thickness
PLINTH = 0.14        # lower course height
TOP = 0.44           # upper course top
GAP = 0.008          # mortar gap between stones


def course(z0, z1, outer, inset_len, corner_rise=0.0):
    """One ring of stones: square corner blocks, then runs of roughly 0.36 m stones between them."""
    inner = outer - WALL
    for sx in (-1, 1):
        for sy in (-1, 1):
            box(*sorted((sx * outer, sx * (inner - 0.02))), *sorted((sy * outer, sy * (inner - 0.02))),
                z0, z1 + corner_rise, bevel=0.02)
    span0, span1 = -(inner - 0.02) + GAP, (inner - 0.02) - GAP
    for side in range(4):
        at = span0
        while at < span1 - 0.05:
            ln = min(span1 - at, rng.uniform(inset_len * 0.8, inset_len * 1.2))
            if span1 - (at + ln) < 0.12: ln = span1 - at
            a, b = at, at + ln - GAP
            h = z1 - rng.uniform(0, 0.015)
            if side == 0: box(a, b, -outer, -inner, z0, h, bevel=0.018)
            elif side == 1: box(a, b, inner, outer, z0, h, bevel=0.018)
            elif side == 2: box(-outer, -inner, a, b, z0, h, bevel=0.018)
            else: box(inner, outer, a, b, z0, h, bevel=0.018)
            at += ln


course(0.0, PLINTH, HALF, 0.42)
course(PLINTH + GAP, TOP, HALF - 0.02, 0.36, corner_rise=0.035)

inner = HALF - 0.02 - WALL
box(-inner, inner, -inner, inner, 0.0, 0.05)                       # dark pit floor seen through the bars

# Iron grate: frame on a ledge just inside the kerb, six slats, cross strap, hasp and pull ring.
F0, F1 = 0.355, 0.40
fo = inner + 0.02
fw = 0.075
box(-fo, fo, -fo, -fo + fw, F0, F1, bevel=0.008)
box(-fo, fo, fo - fw, fo, F0, F1, bevel=0.008)
box(-fo, -fo + fw, -fo + fw, fo - fw, F0, F1, bevel=0.008)
box(fo - fw, fo, -fo + fw, fo - fw, F0, F1, bevel=0.008)
slat = 0.088
for i in range(6):
    cx = -fo + fw + (2 * fo - 2 * fw) * (i + 0.5) / 6
    box(cx - slat / 2, cx + slat / 2, -fo + fw - 0.01, fo - fw + 0.01, F0 + 0.005, F1 - 0.005, bevel=0.006)
box(-fo - 0.01, fo + 0.01, -0.055, 0.055, F1 - 0.004, F1 + 0.028, bevel=0.007)       # cross strap
box(-0.11, 0.11, -0.065, 0.065, F1 + 0.02, F1 + 0.04, bevel=0.006)                  # hasp plate
box(-0.035, 0.035, -0.04, 0.03, F1 + 0.035, F1 + 0.10, bevel=0.01)                  # hasp loop
bpy.ops.mesh.primitive_torus_add(major_radius=0.1, minor_radius=0.026, major_segments=14, minor_segments=6,
                                 location=(0, -0.11, F1 + 0.075), rotation=(math.radians(62), 0, 0))
parts.append(bpy.context.object)
rivets = [(sx * (fo - fw / 2), sy * (fo - fw / 2)) for sx in (-1, 1) for sy in (-1, 1)]
rivets += [(sx * (fo - 0.04), 0) for sx in (-1, 1)] + [(sx * 0.08, 0) for sx in (-1, 1)]
for x, y in rivets:
    top = F1 + (0.028 if y == 0 else 0)
    if abs(x) < 0.1: top = F1 + 0.04
    bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=0.018, depth=0.016, location=(x, y, top + 0.006))
    parts.append(bpy.context.object)

bpy.ops.object.select_all(action='DESELECT')
for o in parts: o.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.join()
gate = bpy.context.object; gate.name = 'Lower_water_gate_authored'
out_dir.mkdir(parents=True, exist_ok=True)
bpy.ops.export_scene.gltf(filepath=str(out_dir / 'lower-water-gate_story_raw.glb'), export_format='GLB',
                          use_selection=False, export_yup=True)
print('BUILT gate', len(gate.data.polygons), 'faces', flush=True)
