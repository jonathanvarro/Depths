"""Owner playtest, 2026-12-02: the goblin areas' last flat pieces as solid 3D.

    blender -b --factory-startup -P tools/goblin_props_3d/build.py -- MASTER_DIR

Authored here from simple shapes (no painting -> TripoSG pass): the trophy string is thin sticks
and cords, which the image-to-3D tool shatters, and the litter and marked stone are a handful of
plain pieces. KayKit's CC0 bones and skull (art/dressing/bone-decor-v1) are added as instances in
the Godot scenes, so the bones match the rest of the game's.

Writes art/dressing/goblin-camp-v1/{hanging-trophies,goblin-litter,goblin-mark}.glb (metres,
Blender Z up and -Y toward the viewer -> Godot +Z front), editable .blend masters to MASTER_DIR,
and catalog.json. Surfaces are named Wood/Stone/Cloth (shared worked-props-v2 materials over
vertex colour) and Daub (the old goblin-daubs painting, projected onto the stone's front).
"""
import bpy, bmesh, json, math, random, sys, hashlib
from pathlib import Path
from mathutils import Vector, Matrix, noise

ROOT = Path(__file__).resolve().parents[2]
master_dir = Path(sys.argv[sys.argv.index('--') + 1]); master_dir.mkdir(parents=True, exist_ok=True)
OUT = ROOT / 'art/dressing/goblin-camp-v1'; OUT.mkdir(parents=True, exist_ok=True)
catalog = []


def srgb(c):  # colours below are picked as sRGB; vertex colours are linear
    return tuple(((v + .055) / 1.055) ** 2.4 if v > .04045 else v / 12.92 for v in c)


def material(name):
    mat = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    return mat


class Builder:
    """Collects parts into one bmesh; each face carries a material slot, a colour and a UV axis."""
    SLOTS = ['Wood', 'Stone', 'Cloth', 'Daub']

    def __init__(self, seed):
        self.bm = bmesh.new(); self.rng = random.Random(seed)
        self.col = self.bm.loops.layers.float_color.new('Color')
        self.uv = self.bm.loops.layers.uv.new('Physical_metres')
        self.uv2 = self.bm.loops.layers.uv.new('Surface_parameters')

    def add(self, verts, faces, slot, colour, long_axis=None, jitter=.06, uv_fn=None):
        vs = [self.bm.verts.new(v) for v in verts]
        base = srgb(colour)
        phase = self.rng.random()
        for f in faces:
            face = self.bm.faces.new([vs[i] for i in f])
            face.material_index = self.SLOTS.index(slot)
            face.normal_update()
            n = face.normal
            shade = 1 + self.rng.uniform(-jitter, jitter)
            for loop in face.loops:
                co = loop.vert.co
                loop[self.col] = (base[0] * shade, base[1] * shade, base[2] * shade, 1.0)
                if uv_fn:
                    loop[self.uv].uv = uv_fn(co)
                elif long_axis is not None:
                    across = [i for i in range(3) if i != long_axis]
                    a = across[0] if abs(n[across[0]]) < abs(n[across[1]]) else across[1]
                    loop[self.uv].uv = (co[a], co[long_axis])
                else:
                    d = max(range(3), key=lambda i: abs(n[i])); ax = [i for i in range(3) if i != d]
                    loop[self.uv].uv = (co[ax[0]], co[ax[1]])
                loop[self.uv2].uv = (0.0, phase)

    def tube(self, points, radius, sides, slot, colour, taper=1.0, cap=True):
        """A bent cylinder through `points` (a stick or a cord)."""
        pts = [Vector(p) for p in points]
        rings = []
        for i, p in enumerate(pts):
            t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            side = t.cross(Vector((0, 0, 1)) if abs(t.z) < .9 else Vector((1, 0, 0))).normalized()
            up = side.cross(t).normalized()
            r = radius * (1 + (taper - 1) * i / max(1, len(pts) - 1)) * self.rng.uniform(.9, 1.1)
            rings.append([p + (side * math.cos(a) + up * math.sin(a)) * r
                          for a in (2 * math.pi * k / sides for k in range(sides))])
        verts = [v for ring in rings for v in ring]
        faces = []
        for i in range(len(rings) - 1):
            for k in range(sides):
                a, b = i * sides + k, i * sides + (k + 1) % sides
                faces.append((a, b, b + sides, a + sides))
        if cap:
            faces.append(tuple(range(sides))[::-1]); faces.append(tuple(range((len(rings) - 1) * sides, len(rings) * sides)))
        span = pts[-1] - pts[0]
        long_axis = max(range(3), key=lambda i: abs(span[i]))
        self.add(verts, faces, slot, colour, long_axis=long_axis)

    def rock(self, centre, size, slot, colour, subdiv=2, rough=.22, flat_base=True, seed=0):
        tmp = bmesh.new(); bmesh.ops.create_icosphere(tmp, subdivisions=subdiv, radius=1.0)
        verts, faces = [], []
        off = Vector((seed * 3.1, seed * 1.7, seed * 2.3))
        for v in tmp.verts:
            d = v.co.normalized()
            r = 1 + rough * noise.noise(d * 1.6 + off) + rough * .45 * noise.noise(d * 4.0 + off)
            p = Vector((d.x * size[0], d.y * size[1], d.z * size[2])) * r + Vector(centre)
            if flat_base: p.z = max(p.z, 0.0)
            verts.append(p)
        index = {v: i for i, v in enumerate(tmp.verts)}
        faces = [tuple(index[v] for v in f.verts) for f in tmp.faces]
        tmp.free()
        self.add(verts, faces, slot, colour, jitter=.1)

    def finish(self, ident, region='Goblin tunnels'):
        mesh = bpy.data.meshes.new(ident)
        bmesh.ops.remove_doubles(self.bm, verts=self.bm.verts, dist=1e-5)
        # Only the surfaces this piece uses, in slot order.
        used = sorted({f.material_index for f in self.bm.faces})
        for f in self.bm.faces: f.material_index = used.index(f.material_index)
        self.bm.to_mesh(mesh); self.bm.free()
        for i in used:
            slot = self.SLOTS[i]; m = material(slot); m.use_nodes = True
            sh = m.node_tree.nodes.get('Principled BSDF'); sh.inputs['Roughness'].default_value = .95
            if slot != 'Daub' and not any(n.type == 'VERTEX_COLOR' for n in m.node_tree.nodes):
                # Vertex colour drives Base Colour (so the exporter keeps it, and previews match).
                vc = m.node_tree.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Color'
                m.node_tree.links.new(vc.outputs['Color'], sh.inputs['Base Color'])
            mesh.materials.append(m)
        for p in mesh.polygons: p.use_smooth = False
        obj = bpy.data.objects.new('Goblin_' + ident.replace('-', '_'), mesh)
        bpy.context.scene.collection.objects.link(obj)
        mesh.color_attributes.active_color = mesh.color_attributes['Color']
        mesh.color_attributes.render_color_index = mesh.color_attributes.active_color_index
        bpy.ops.wm.save_as_mainfile(filepath=str(master_dir / (ident + '.blend')))
        target = OUT / (ident + '.glb')
        for o in list(bpy.context.scene.objects): o.select_set(o == obj)
        bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=True, export_yup=True)
        pts = [v.co for v in mesh.vertices]
        low = [min(p[i] for p in pts) for i in range(3)]; high = [max(p[i] for p in pts) for i in range(3)]
        tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
        catalog.append({'id': ident, 'region': region, 'model': 'res://art/dressing/goblin-camp-v1/%s.glb' % ident,
                        'scene': 'res://art/dressing/goblin-camp-v1/%s.tscn' % ident, 'triangles': tris,
                        'surfaces': [m.name for m in mesh.materials],
                        'min': [low[0], low[2], -high[1]], 'max': [high[0], high[2], -low[1]],
                        'sha256': hashlib.sha256(target.read_bytes()).hexdigest()})
        print('FINISHED', ident, tris, catalog[-1]['min'], catalog[-1]['max'], flush=True)
        bpy.data.objects.remove(obj); bpy.data.meshes.remove(mesh)


bpy.ops.wm.read_factory_settings(use_empty=True)
BARK = (.30, .22, .15); SINEW = (.46, .37, .26); CLAY = (.55, .29, .18); RAG = (.24, .19, .14)
ROCK = (.34, .32, .30)

# 1. Hanging trophies: origin at the roof, a crooked stick slung on two cords, short drops below
# (the Godot scene hangs KayKit bones and a skull on the drop ends, listed in catalog.json).
b = Builder(4)
stick = [(-0.40, 0.0, -0.215), (-0.2, 0.02, -0.225), (0.0, -0.015, -0.218), (0.18, 0.01, -0.23), (0.39, -0.01, -0.222)]
b.tube(stick, 0.022, 7, 'Wood', BARK, taper=.7)
b.tube([(-0.12, 0.01, -0.22), (-0.04, 0.03, -0.16), (0.0, 0.035, -0.135)], 0.009, 5, 'Wood', BARK, taper=.5)  # a twig
for end, top in [((-0.32, 0.0, -0.205), (-0.18, 0.0, 0.0)), ((0.32, 0.0, -0.21), (0.16, 0.0, 0.0))]:
    b.tube([top, end], 0.006, 4, 'Cloth', SINEW)
DROPS = [(-0.26, 0.12), (-0.07, 0.07), (0.12, 0.16), (0.29, 0.09)]  # (x along the stick, cord length)
for x, length in DROPS:
    b.tube([(x, 0.0, -0.225), (x + .005, 0.0, -0.225 - length)], 0.005, 4, 'Cloth', SINEW)
    b.tube([(x - .03, 0.0, -0.215), (x, -0.024, -0.218), (x + .03, 0.0, -0.215)], 0.006, 4, 'Cloth', SINEW, cap=True)  # wrap
b.finish('hanging-trophies')

# 2. Goblin litter: broken pots, a filthy rag and grit around a floor point (bones are KayKit).
b = Builder(5)
for i, (cx, cy, rot, arc, h) in enumerate([(-0.22, 0.12, 20, 70, .09), (0.16, -0.16, 140, 55, .07),
                                           (0.27, 0.18, 250, 80, .1), (-0.05, -0.28, 300, 45, .06)]):
    r, t = 0.12, 0.009
    steps = 5
    verts = []
    for k in range(steps + 1):
        a = math.radians(-90 - arc / 2 + arc * k / steps)  # a shallow dish, lying open side up
        for rr in (r, r - t):
            for z in (0.0, h):
                # The shard lies on its side: the pot's axis is horizontal (along local X).
                verts.append(Vector((z - h / 2, math.cos(a) * rr, math.sin(a) * rr)))
    m = Matrix.Rotation(math.radians(rot), 4, 'Z')
    lowest = min((m @ v).z for v in verts)
    verts = [m @ v + Vector((cx, cy, -lowest)) for v in verts]
    faces = []
    for k in range(steps):
        o, n = 4 * k, 4 * (k + 1)
        faces += [(o, o + 1, n + 1, n), (o + 2, n + 2, n + 3, o + 3), (o, n, n + 2, o + 2), (o + 1, o + 3, n + 3, n + 1)]
    faces += [(0, 2, 3, 1), (4 * steps, 4 * steps + 1, 4 * steps + 3, 4 * steps + 2)]
    b.add(verts, faces, 'Stone', (CLAY[0] * (1 - .08 * i), CLAY[1], CLAY[2]), jitter=.05)
# The rag: a crumpled, torn-edged sheet.
cols, rows = 7, 5
verts = []
for j in range(rows + 1):
    for i in range(cols + 1):
        x = -0.17 + 0.34 * i / cols + b.rng.uniform(-.015, .015); y = -0.12 + 0.24 * j / rows + b.rng.uniform(-.015, .015)
        edge = i in (0, cols) or j in (0, rows)
        if edge: x *= b.rng.uniform(.75, 1.0); y *= b.rng.uniform(.7, 1.0)
        verts.append(Vector((x + .02, y + .02, .004 + (0 if edge else b.rng.uniform(0, .025)))))
faces = [(j * (cols + 1) + i, j * (cols + 1) + i + 1, (j + 1) * (cols + 1) + i + 1, (j + 1) * (cols + 1) + i)
         for j in range(rows) for i in range(cols) if b.rng.random() > .06]
b.add(verts, faces, 'Cloth', RAG, jitter=.12)
for i in range(6):
    a = b.rng.uniform(0, math.tau); d = b.rng.uniform(.12, .38); s = b.rng.uniform(.018, .035)
    b.rock((math.cos(a) * d, math.sin(a) * d, 0.0), (s, s * 1.2, s * .7), 'Stone', ROCK, subdiv=1, rough=.3, seed=i + 10)
b.finish('goblin-litter')

# 3. The goblin mark: a heaped stone, the clan's red hand and claw daubed on its face.
b = Builder(6)
b.rock((0.0, 0.0, 0.0), (0.30, 0.24, 0.62), 'Stone', ROCK, subdiv=3, rough=.16, seed=1)
for i, (x, y, s) in enumerate([(-0.27, -0.1, .13), (0.25, 0.06, .15), (0.08, 0.24, .12), (-0.12, -0.2, .08)]):
    b.rock((x, y, 0.0), (s, s * .9, s * .8), 'Stone', (ROCK[0] * .9, ROCK[1] * .9, ROCK[2] * .88), subdiv=2, rough=.25, seed=i + 2)
# The daub: the stone's front faces copied 4 mm out, the painting projected straight on.
bm = b.bm; bm.faces.ensure_lookup_table()
DAUB_W, DAUB_X, DAUB_Z = 0.36, 0.0, 0.34  # painting square: width (m), centre x, centre height
front = [f for f in bm.faces if f.material_index == 1 and f.normal.y < -0.35
         and all(abs(v.co.x - DAUB_X) < DAUB_W * .55 and abs(v.co.z - DAUB_Z) < DAUB_W * .55 for v in f.verts)]
bm.normal_update()  # vertex normals for the 4 mm offset
copies = {}
for f in front:
    for v in f.verts:
        if v not in copies:
            copies[v] = bm.verts.new(v.co + v.normal * 0.004)
for f in front:
    nf = bm.faces.new([copies[v] for v in f.verts]); nf.material_index = 3
    for loop in nf.loops:
        co = loop.vert.co
        loop[b.uv].uv = ((co.x - DAUB_X) / DAUB_W + .5, (co.z - DAUB_Z) / DAUB_W + .5)
        loop[b.col] = (1, 1, 1, 1); loop[b.uv2].uv = (0, 0)
b.finish('goblin-mark')

(OUT / 'catalog.json').write_text(json.dumps({
    'source': 'Authored in Blender by tools/goblin_props_3d/build.py (owner playtest, 2026-12-02); '
              'KayKit CC0 bones/skull instanced in the scenes; Daub uses art/dressing/cave-v1/goblin-daubs.png.',
    'runtime': 'Opaque shared worked-props-v2 materials over vertex colour, alpha-scissor daub; static, no lights/colliders.',
    'assets': catalog}, indent=2) + '\n')
