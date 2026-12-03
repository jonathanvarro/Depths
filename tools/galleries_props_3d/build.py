"""Galleries waterworks in 3D (owner, 2026-12-02): the dripping channel and the silted lamp's silt.

    blender -b --factory-startup -P tools/galleries_props_3d/build.py -- MASTER_DIR

Plain shapes, authored here after the #166 paintings (art/dressing/waterworks-v1): the channel is
a tall dark stone conduit on the wall, an open groove down its face, a capital, a mid band and
three iron straps, ending in a lipped spout (the drip itself stays the animated effect). The silt
is a low mound the old mine lantern (art/dressing/mine-refined-v2) lies tipped in.
Writes art/dressing/waterworks-3d-v1/{dripping-channel,silt-mound}.glb (Godot +Z out of the wall /
toward the viewer), masters to MASTER_DIR and catalog.json. Surfaces: Stone / Iron (shared
worked-props-v2 materials over vertex colour).
"""
import bpy, bmesh, json, math, random, sys, hashlib
from pathlib import Path
from mathutils import Vector, noise

ROOT = Path(__file__).resolve().parents[2]
master_dir = Path(sys.argv[sys.argv.index('--') + 1]); master_dir.mkdir(parents=True, exist_ok=True)
OUT = ROOT / 'art/dressing/waterworks-3d-v1'; OUT.mkdir(parents=True, exist_ok=True)
SLOTS = ['Stone', 'Iron']
catalog = []


def srgb(c):
    return tuple(((v + .055) / 1.055) ** 2.4 if v > .04045 else v / 12.92 for v in c)


class Piece:
    def __init__(self, seed):
        self.bm = bmesh.new(); self.rng = random.Random(seed)
        self.col = self.bm.loops.layers.float_color.new('Color')
        self.uv = self.bm.loops.layers.uv.new('Physical_metres')
        self.uv2 = self.bm.loops.layers.uv.new('Surface_parameters')

    def paint(self, faces, slot, colour, wet=None):
        """Colour + physical-metre UVs; `wet(co)` returns 0..1 darkening (water streaks)."""
        base = srgb(colour); phase = self.rng.random()
        for f in faces:
            f.material_index = SLOTS.index(slot); f.normal_update()
            n = f.normal; d = max(range(3), key=lambda i: abs(n[i])); ax = [i for i in range(3) if i != d]
            shade = 1 + self.rng.uniform(-.05, .05)
            for loop in f.loops:
                co = loop.vert.co
                k = shade * (1 - .45 * (wet(co) if wet else 0))
                loop[self.col] = (base[0] * k, base[1] * k, base[2] * k, 1)
                loop[self.uv].uv = (co[ax[0]], co[ax[1]]); loop[self.uv2].uv = (0, phase)

    def box(self, x0, x1, y0, y1, z0, z1, slot, colour, wet=None, bevel=0.0):
        before = set(self.bm.faces)
        r = bmesh.ops.create_cube(self.bm, size=1.0)
        vs = r['verts']
        for v in vs:
            v.co = Vector((x0 if v.co.x < 0 else x1, y0 if v.co.y < 0 else y1, z0 if v.co.z < 0 else z1))
        if bevel:
            edges = list({e for v in vs for e in v.link_edges})
            bmesh.ops.bevel(self.bm, geom=edges, offset=bevel, segments=1, affect='EDGES')
        # Every face this box made (bevelling replaces the cube's own faces).
        self.paint([f for f in self.bm.faces if f not in before], slot, colour, wet)

    def finish(self, ident):
        mesh = bpy.data.meshes.new(ident)
        used = sorted({f.material_index for f in self.bm.faces})
        for f in self.bm.faces: f.material_index = used.index(f.material_index)
        self.bm.to_mesh(mesh); self.bm.free()
        for i in used:
            m = bpy.data.materials.get(SLOTS[i]) or bpy.data.materials.new(SLOTS[i]); m.use_nodes = True
            sh = m.node_tree.nodes['Principled BSDF']; sh.inputs['Roughness'].default_value = .95
            if not any(n.type == 'VERTEX_COLOR' for n in m.node_tree.nodes):
                vc = m.node_tree.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Color'
                m.node_tree.links.new(vc.outputs['Color'], sh.inputs['Base Color'])
            mesh.materials.append(m)
        obj = bpy.data.objects.new('Waterworks_' + ident.replace('-', '_'), mesh)
        bpy.context.scene.collection.objects.link(obj)
        mesh.color_attributes.active_color = mesh.color_attributes['Color']
        mesh.color_attributes.render_color_index = mesh.color_attributes.active_color_index
        for o in bpy.context.scene.objects: o.select_set(o == obj)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(40))
        bpy.ops.wm.save_as_mainfile(filepath=str(master_dir / (ident + '.blend')))
        target = OUT / (ident + '.glb')
        bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=True, export_yup=True)
        pts = [v.co for v in mesh.vertices]
        low = [min(p[i] for p in pts) for i in range(3)]; high = [max(p[i] for p in pts) for i in range(3)]
        tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
        catalog.append({'id': ident, 'model': f'res://art/dressing/waterworks-3d-v1/{ident}.glb', 'triangles': tris,
                        'surfaces': [m.name for m in mesh.materials],
                        'min': [low[0], low[2], -high[1]], 'max': [high[0], high[2], -low[1]],
                        'sha256': hashlib.sha256(target.read_bytes()).hexdigest()})
        print('FINISHED', ident, tris, catalog[-1]['min'], catalog[-1]['max'], flush=True)
        bpy.data.objects.remove(obj); bpy.data.meshes.remove(mesh)


bpy.ops.wm.read_factory_settings(use_empty=True)
STONE = (.21, .23, .23); IRON = (.17, .17, .16); SILT = (.40, .36, .28)

# 1. Dripping channel: origin at its centre on the wall face (mounted at 1.23 m); -Y toward the
# viewer. 1.6 m tall, 0.34 m wide, 0.15 m deep; the groove runs down the middle of its face.
p = Piece(166)
TOP, BOT, W, D = 0.80, -0.78, 0.17, 0.15
streak = lambda co: max(0.0, min(1.0, .9 - abs(co.x) * 9)) * (.5 + .5 * (TOP - co.z) / (TOP - BOT))  # wet down the groove
p.box(-W, W, -0.035, 0.0, BOT, TOP, 'Stone', STONE, wet=streak)                    # back plate
for sx in (-1, 1):                                                                  # the two ribs either side of the groove
    p.box(sx * W - (0.07 if sx > 0 else 0), sx * W + (0.07 if sx < 0 else 0), -D, -0.035, BOT + .06, TOP - .1, 'Stone', STONE, bevel=.012)
p.box(-W, W, -0.07, -0.035, BOT + .06, TOP - .1, 'Stone', (STONE[0] * .8, STONE[1] * .8, STONE[2] * .8), wet=streak)  # groove floor
p.box(-W - .03, W + .03, -D - .03, 0.0, TOP - .1, TOP, 'Stone', STONE, bevel=.015)  # capital
p.box(-W - .015, W + .015, -D - .015, 0.0, -0.02, 0.06, 'Stone', STONE, bevel=.01)   # mid band
for z in (0.45, -0.35, -0.62):                                                      # iron straps
    p.box(-W - .012, W + .012, -D - .012, -0.02, z, z + .035, 'Iron', IRON)
p.box(-W - .02, W + .02, -D - .02, 0.0, BOT, BOT + .06, 'Stone', STONE, bevel=.012)  # foot
p.box(-0.05, 0.05, -D - 0.11, -D + 0.01, BOT + .02, BOT + .06, 'Stone', STONE, wet=lambda co: .7, bevel=.008)  # spout lip
p.finish('dripping-channel')

# 2. Silt mound: a low lumpy heap the tipped lantern lies in (floor origin, ~0.5 x 0.4 m).
p = Piece(167)
tmp = bmesh.new(); bmesh.ops.create_grid(tmp, x_segments=16, y_segments=14, size=0.5)
verts = []
for v in tmp.verts:
    x, y = v.co.x * .62, v.co.y * .52
    r = math.hypot(x / .30, y / .25)
    h = max(0.0, 1 - r) ** 1.2 * .13 + .012 * noise.noise(Vector((x * 9, y * 9, 1)))
    v.co = Vector((x, y, max(0.0, h) if r < 1 else 0.0))
mesh_tmp = bpy.data.meshes.new('t'); tmp.to_mesh(mesh_tmp); tmp.free()
p.bm.from_mesh(mesh_tmp); bpy.data.meshes.remove(mesh_tmp)
p.col = p.bm.loops.layers.float_color.get('Color') or p.bm.loops.layers.float_color.new('Color')
p.uv = p.bm.loops.layers.uv.get('Physical_metres') or p.bm.loops.layers.uv.new('Physical_metres')
p.uv2 = p.bm.loops.layers.uv.get('Surface_parameters') or p.bm.loops.layers.uv.new('Surface_parameters')
flat = [f for f in p.bm.faces if all(v.co.z <= 1e-6 for v in f.verts)]
bmesh.ops.delete(p.bm, geom=flat, context='FACES')
bmesh.ops.delete(p.bm, geom=[v for v in p.bm.verts if not v.link_faces], context='VERTS')
p.paint(list(p.bm.faces), 'Stone', SILT, wet=lambda co: max(0.0, .5 - co.z * 5))
p.finish('silt-mound')

(OUT / 'catalog.json').write_text(json.dumps({
    'source': 'Authored in Blender by tools/galleries_props_3d/build.py after the #166 waterworks paintings '
              '(art/dressing/waterworks-v1); the silted lamp reuses art/dressing/mine-refined-v2/lantern-standing.',
    'runtime': 'Opaque shared worked-props-v2 materials over vertex colour; drip is the existing ambient effect; static.',
    'assets': catalog}, indent=2) + '\n')
