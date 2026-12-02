"""#341/#343: finish the floor water gate, the seated wounded keeper and both goblin-stash states
from local TripoSG shapes.

    blender -b --factory-startup -P tools/story_props_3d/finish_meshes.py -- RAW_DIR LOCAL_MASTER_DIR

Same recipe as the Execution Halls props (tools/execution_props/finish_meshes.py): keep the solid
object, drop crumbs, fit the size, flat floor contact at y=0, no smoothing, decimate to the budget,
physical-metre UVs and opaque vertex colour projected from each painting's fitted viewpoint.
Notes:
- the gate is a mid-room floor fixture (its cell becomes the stair when opened, so one look);
- the keeper is a static living figure, not a rigged character; her back faces -Z (the alcove wall);
- the stash's closed/searched paintings are not registered to each other, so each is finished on
  its own at the same footprint and the scene swaps whole models by state.
Raw GLBs and editable .blend masters stay in ignored build folders; source PNGs are never modified.
"""
import bpy, bmesh, json, math, random, sys, hashlib
from pathlib import Path
from mathutils import Matrix, Vector
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
raw_dir, master_dir = map(Path, sys.argv[sys.argv.index('--') + 1:])
master_dir.mkdir(parents=True, exist_ok=True)
OUT = ROOT / 'art/props/story-props-3d-v1'
OUT.mkdir(parents=True, exist_ok=True)
SOURCES = {'lower-water-gate': 'art/source/story-props-3d-v1', 'wounded-keeper-seated': 'art/source/story-props-3d-v1',
           'goblin-stash-closed': 'art/source/stash-city-v1', 'goblin-stash-empty': 'art/source/stash-city-v1'}
manifest = {}
for folder in set(SOURCES.values()):
    for a in json.loads((ROOT / folder / 'generation.json').read_text(encoding='utf-8'))['assets']:
        manifest[Path(a.get('source') or a.get('path') or a['file']).stem] = a
# id, source id, envelope W x H x D metres (a ceiling, not a target), budget, surface.
specs = [
    {'id': 'lower-water-gate', 'source': 'lower-water-gate', 'size_m': [1.6, 0.62, 1.6], 'budget': 3000, 'kind': 'Stone', 'authored': True},
    {'id': 'wounded-keeper-seated', 'source': 'wounded-keeper-seated', 'size_m': [1.5, 1.05, 1.0], 'budget': 6000, 'kind': 'Plain'},
    {'id': 'goblin-stash-closed', 'source': 'goblin-stash-closed', 'size_m': [0.95, 0.75, 0.85], 'budget': 3000, 'kind': 'Stone'},
    {'id': 'goblin-stash-empty', 'source': 'goblin-stash-empty', 'size_m': [0.95, 0.75, 0.85], 'budget': 3000, 'kind': 'Stone'},
]
def painting_colours(obj, spec):
    soft, box, alpha = load_painting(spec['src_dir'] / (spec['source'] + '.png'))
    pts = np.array([tuple(v.co) for v in obj.data.vertices])
    G = 96
    crop = alpha[box[1]:box[3], box[0]:box[2]] > .5
    target = crop[np.linspace(0, crop.shape[0] - 1, G).astype(int)][:, np.linspace(0, crop.shape[1] - 1, G).astype(int)]

    def project(az, el):
        a = math.radians(az); e = math.radians(el)
        x = pts[:, 0] * math.cos(a) - pts[:, 1] * math.sin(a); y = pts[:, 0] * math.sin(a) + pts[:, 1] * math.cos(a)
        # Camera on -Y looking +Y, raised by `el`: farther points and higher points appear higher.
        return x, y * math.sin(e) + pts[:, 2] * math.cos(e)

    def score(az, el):
        u, v = project(az, el)
        gu = ((u - u.min()) / max(1e-6, np.ptp(u)) * (G - 1)).astype(int); gv = ((v.max() - v) / max(1e-6, np.ptp(v)) * (G - 1)).astype(int)
        occ = np.zeros((G, G), bool); occ[gv, gu] = True
        occ[1:] |= occ[:-1]; occ[:, 1:] |= occ[:, :-1]  # close gaps between samples on thin parts
        return (occ & target).sum() / max(1, (occ | target).sum())
    view = max(((az, el) for az in range(-70, 71, 5) for el in range(0, 61, 5)), key=lambda p: score(*p))
    view_score = score(*view)
    pu, pv = project(*view); u0, u1, v0, v1 = pu.min(), pu.max(), pv.min(), pv.max()
    lo = pts.min(0); hi = pts.max(0)

    def paint_at(i):
        u = (pu[i] - u0) / max(1e-6, u1 - u0); w = (v1 - pv[i]) / max(1e-6, v1 - v0)
        x = int(round(box[0] + u * (box[2] - box[0] - 1))); y = int(round(box[1] + w * (box[3] - box[1] - 1)))
        return soft[min(max(y, 0), soft.shape[0] - 1), min(max(x, 0), soft.shape[1] - 1)]
    obj.data.attributes.new('paint', 'FLOAT_COLOR', 'POINT')
    for v in obj.data.vertices:
        c = paint_at(v.index); obj.data.attributes['paint'].data[v.index].color = (float(c[0]), float(c[1]), float(c[2]), 1.0)
    return view, view_score


# Measured from the gate painting's opaque pixels (sRGB): stone median, rust iron, the darker ring,
# and the black of the pit seen between the bars.
GATE_STONE = (102, 86, 75); GATE_IRON = (124, 82, 64); GATE_RING = (96, 62, 46); GATE_PIT = (14, 10, 9)


def authored_colours(obj):
    """The authored gate has few, large faces, so a painting projection has nothing to land on.
    Each separate piece gets its painted colour instead: stones (each a little lighter or darker),
    iron, the ring and the pit floor."""
    me = obj.data; n = len(me.vertices); root = list(range(n))
    def find(a):
        while root[a] != a: root[a] = root[root[a]]; a = root[a]
        return a
    for e in me.edges: root[find(e.vertices[0])] = find(e.vertices[1])
    groups = {}
    for v in me.vertices: groups.setdefault(find(v.index), []).append(v.index)
    rng = random.Random(341)
    lin = lambda c: tuple(((x / 255) / 12.92) if x / 255 <= .04045 else (((x / 255) + .055) / 1.055) ** 2.4 for x in c)
    paint = me.attributes.new('paint', 'FLOAT_COLOR', 'POINT')
    for ids in groups.values():
        co = np.array([tuple(me.vertices[i].co) for i in ids]); lo = co.min(0); hi = co.max(0)
        if hi[2] < .07: c = GATE_PIT
        elif lo[2] > .3 and max(abs(lo[0]), abs(hi[0]), abs(lo[1]), abs(hi[1])) < .56:
            c = GATE_RING if len(ids) > 60 and hi[2] - lo[2] > .1 else GATE_IRON
        else:
            k = rng.uniform(.86, 1.14); c = tuple(min(255, x * k) for x in GATE_STONE)
        c = lin(c)
        for i in ids: paint.data[i].color = (c[0], c[1], c[2], 1.0)


for spec in specs:
    spec['mount'] = 'floor'; spec['sha256'] = manifest[spec['source']]['sha256']
    spec['src_dir'] = ROOT / SOURCES[spec['source']]
KIND = {s['id']: s['kind'] for s in specs}
catalog = []


def digest(path): return hashlib.sha256(path.read_bytes()).hexdigest()


def load_painting(path):
    """Softened painting (vertex colours carry broad colour, not pixel detail) and its object box.
    Blender's Python has no Pillow, so the PNG is read through bpy and softened with numpy."""
    img = bpy.data.images.load(str(path))
    w, h = img.size
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1]  # top row first
    bpy.data.images.remove(img)
    alpha = px[:, :, 3]
    ys, xs = np.nonzero(alpha > .5)
    box = (xs.min(), ys.min(), xs.max() + 1, ys.max() + 1)
    # Soften: average over a disc ~1.5% of the object width, only over opaque pixels.
    r = max(2, int((box[2] - box[0]) * .015))
    rgb = px[:, :, :3] * alpha[:, :, None]
    def blur(a):
        out = a.copy()
        for axis in (0, 1):
            c = np.cumsum(np.pad(out, [(r + 1, r) if i == axis else (0, 0) for i in range(out.ndim)], mode='edge'), axis=axis)
            out = (np.take(c, range(2 * r + 1, c.shape[axis]), axis=axis) - np.take(c, range(0, c.shape[axis] - 2 * r - 1), axis=axis)) / (2 * r + 1)
        return out
    num = blur(rgb); den = blur(alpha[:, :, None])
    soft = num / np.maximum(den, 1e-4)
    # Vertices just outside the painted silhouette (edges, backs) take the colour of the nearest
    # painted area: a much wider blur, then the object's average where even that is empty.
    r_wide = r
    r = max(4, int((box[2] - box[0]) * .12))
    wide = blur(rgb) / np.maximum(blur(alpha[:, :, None]), 1e-4); wide_den = blur(alpha[:, :, None])
    r = r_wide
    mean = rgb.reshape(-1, 3).sum(0) / max(1e-4, alpha.sum())
    soft = np.where(den > .5, soft, np.where(wide_den > .02, wide, mean))
    # Blender returns the PNG's stored sRGB values; vertex colours are linear.
    soft = np.clip(soft, 0, 1)
    soft = np.where(soft <= .04045, soft / 12.92, ((soft + .055) / 1.055) ** 2.4)
    return soft, box, alpha


for spec in specs:
    ident = spec['id']
    raw = raw_dir / (spec['source'] + '_story_raw.glb')
    if not raw.exists(): raise FileNotFoundError(raw)
    W, H, D = spec['size_m']
    ceiling = spec['mount'] == 'ceiling'
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(raw))
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in meshes: o.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1: bpy.ops.object.join()
    obj = bpy.context.object
    world = obj.matrix_world.copy(); obj.parent = None; obj.data.transform(world); obj.matrix_world = Matrix.Identity(4)
    source_triangles = sum(len(p.vertices) - 2 for p in obj.data.polygons)
    # Keep the solid object; drop detached reconstruction crumbs.
    bm = bmesh.new(); bm.from_mesh(obj.data); seen = set(); parts = []
    for v in bm.verts:
        if v in seen: continue
        part = []; stack = [v]; seen.add(v)
        while stack:
            at = stack.pop(); part.append(at)
            for e in at.link_edges:
                o2 = e.other_vert(at)
                if o2 not in seen: seen.add(o2); stack.append(o2)
        parts.append(part)
    largest = max(map(len, parts)); removed = []
    for part in parts:
        if not spec.get('authored') and len(part) < max(30, largest * .005): removed.extend(part)
    bmesh.ops.delete(bm, geom=removed, context='VERTS'); bm.to_mesh(obj.data); bm.free()
    # Painting colours are sampled before any turn or scaling. The paintings are three-quarter views
    # from somewhat above, so a flat front projection drags the top (e.g. the gutter's red channel)
    # over the sides. Find the view instead: the turn and elevation whose projected outline best
    # matches the painted alpha, then sample from that view.
    if spec.get('authored'):
        authored_colours(obj); view = None; view_score = 0.0
    else:
        view, view_score = painting_colours(obj, spec)
    pts = np.array([tuple(v.co) for v in obj.data.vertices]); lo = pts.min(0); hi = pts.max(0)
    # Long props lie across the view in the envelope; turn them if TripoSG laid them along depth.
    if (W > D) != (hi[0] - lo[0] > hi[1] - lo[1]):
        obj.data.transform(Matrix.Rotation(math.pi / 2, 4, 'Z'))
    pts = np.array([tuple(v.co) for v in obj.data.vertices]); lo = pts.min(0); hi = pts.max(0)
    scale = min(W / (hi[0] - lo[0]), D / (hi[1] - lo[1]), H / (hi[2] - lo[2]))
    if spec.get('stretch_up'):  # stretch before fitting, so the envelope still holds
        obj.data.transform(Matrix.Diagonal((1, 1, spec['stretch_up'], 1)))
        pts = np.array([tuple(v.co) for v in obj.data.vertices]); lo = pts.min(0); hi = pts.max(0)
        scale = min(W / (hi[0] - lo[0]), D / (hi[1] - lo[1]), H / (hi[2] - lo[2]))
    if spec.get('modular_length'):
        scale = W * 1.03 / (hi[0] - lo[0])  # a little long, then both ends are cut flat at exactly W
    anchor = Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, hi[2] if ceiling else lo[2]))
    obj.data.transform(Matrix.Scale(scale, 4) @ Matrix.Translation(-anchor))
    if spec.get('remesh_m'):
        # The gate's raw surface is overlapping thin shells along its carved sides, which decimation
        # shreds. Rebuild one closed surface first, then carry the painted colour across.
        src = obj.copy(); src.data = obj.data.copy(); bpy.context.scene.collection.objects.link(src)
        bpy.context.view_layer.objects.active = obj
        rm = obj.modifiers.new('One closed surface', 'REMESH'); rm.mode = 'VOXEL'; rm.voxel_size = spec['remesh_m']
        bpy.ops.object.modifier_apply(modifier=rm.name)
        from mathutils.kdtree import KDTree
        tree = KDTree(len(src.data.vertices))
        for v in src.data.vertices: tree.insert(v.co, v.index)
        tree.balance()
        before = src.data.attributes['paint'].data
        if 'paint' not in obj.data.attributes: obj.data.attributes.new('paint', 'FLOAT_COLOR', 'POINT')
        after = obj.data.attributes['paint'].data
        for v in obj.data.vertices: after[v.index].color = before[tree.find(v.co)[1]].color
        bpy.data.objects.remove(src)
    if spec.get('modular_length'):
        bm = bmesh.new(); bm.from_mesh(obj.data)
        for sign in (-1, 1):
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(sign * W / 2, 0, 0),
                                   plane_no=(sign, 0, 0), clear_outer=True)
            ends = [e for e in bm.edges if e.is_boundary and all(abs(v.co.x - sign * W / 2) < 1e-5 for v in e.verts)]
            if ends: bmesh.ops.holes_fill(bm, edges=ends, sides=0)
        bm.to_mesh(obj.data); bm.free()
    # Small flat contact: floor props stand on y=0; the lobe's pad meets the ceiling at y=0.
    cut = W * .006
    bm = bmesh.new(); bm.from_mesh(obj.data)
    plane_z = -cut if ceiling else cut
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, plane_z),
                           plane_no=(0, 0, 1), clear_inner=not ceiling, clear_outer=ceiling)
    for v in bm.verts: v.co.z = min(0, v.co.z + cut) if ceiling else max(0, v.co.z - cut)
    edges = [e for e in bm.edges if e.is_boundary and all(abs(v.co.z) < 1e-5 for v in e.verts)]
    if edges: bmesh.ops.holes_fill(bm, edges=edges, sides=0)
    bmesh.ops.triangulate(bm, faces=bm.faces[:]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.to_mesh(obj.data); bm.free()
    bpy.context.view_layer.objects.active = obj
    # No smoothing pass: these are hard-edged timber/iron/stone pieces and TripoSG's edges are clean.
    dec = obj.modifiers.new('Phone triangle budget', 'DECIMATE'); dec.ratio = min(1, spec['budget'] / len(obj.data.polygons)); dec.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier=dec.name)
    for _ in range(4):  # a tangled surface can stop one collapse pass early; repeat until in budget
        tris_now = sum(len(p.vertices) - 2 for p in obj.data.polygons)
        if tris_now <= spec['budget']: break
        dec = obj.modifiers.new('Budget again', 'DECIMATE'); dec.ratio = spec['budget'] / tris_now * .98; dec.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=dec.name)
    for v in obj.data.vertices: v.co.z = min(0, v.co.z) if ceiling else max(0, v.co.z)
    for p in obj.data.polygons: p.use_smooth = True
    mesh = obj.data
    kind = KIND[ident]
    for layer in list(mesh.uv_layers): mesh.uv_layers.remove(layer)
    uv = mesh.uv_layers.new(name='Physical_metres'); detail = mesh.uv_layers.new(name='Surface_parameters')
    paint = mesh.attributes['paint']
    colors = mesh.color_attributes.new(name='Color', type='FLOAT_COLOR', domain='CORNER'); mesh.color_attributes.active_color = colors
    mat = bpy.data.materials.new(kind); mat.use_nodes = True
    sh = mat.node_tree.nodes.get('Principled BSDF'); sh.inputs['Roughness'].default_value = .95
    vc = mat.node_tree.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Color'; mat.node_tree.links.new(vc.outputs['Color'], sh.inputs['Base Color'])
    mesh.materials.clear(); mesh.materials.append(mat)
    pts = np.array([tuple(v.co) for v in mesh.vertices]); low = pts.min(0); high = pts.max(0)
    long_axis = int(np.argmax(high - low))
    phase = .07 * [s['id'] for s in specs].index(ident)
    for poly in mesh.polygons:
        n = poly.normal
        for li in poly.loop_indices:
            vi = mesh.loops[li].vertex_index; co = mesh.vertices[vi].co
            c = paint.data[vi].color
            colors.data[li].color = (c[0] * .92, c[1] * .92, c[2] * .92, 1.0)  # shaders brighten ~8% on average
            if kind == 'Wood':
                # Wood grain runs along UV.y: follow the piece's long axis.
                across = [i for i in range(3) if i != long_axis]
                a = across[0] if abs(n[across[0]]) < abs(n[across[1]]) else across[1]
                uv.data[li].uv = (co[a], co[long_axis])
            else:
                dominant = max(range(3), key=lambda i: abs(n[i])); axes = [i for i in range(3) if i != dominant]
                uv.data[li].uv = (co[axes[0]], co[axes[1]])
            detail.data[li].uv = (0.0, phase)
    mesh.attributes.remove(mesh.attributes['paint'])
    mesh.update(); obj.name = 'Story_' + ident.replace('-', '_'); mesh.name = obj.name
    master = master_dir / (ident + '.blend'); bpy.ops.wm.save_as_mainfile(filepath=str(master))
    target = OUT / (ident + '.glb')
    bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=False, export_apply=True, export_yup=True)
    tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
    catalog.append({'id': ident, 'mount': spec['mount'],
                    'model': 'res://art/props/story-props-3d-v1/' + ident + '.glb',
                    'source': SOURCES[spec['source']] + '/' + spec['source'] + '.png', 'source_sha256': spec['sha256'],
                    'shape': 'authored in Blender (tools/story_props_3d/build_gate.py)' if spec.get('authored') else 'local TripoSG, shape only',
                    'raw_file': raw.name, 'raw_sha256': digest(raw), 'raw_triangles': source_triangles,
                    'triangles': tris, 'budget': spec['budget'], 'surfaces': [kind], 'draws': 1,
                    'envelope': [W, H, D],
                    # Godot axes: x, y up, z toward the viewer (Blender -Y).
                    'min': [float(low[0]), float(low[2]), float(-high[1])], 'max': [float(high[0]), float(high[2]), float(-low[1])],
                    'sha256': digest(target),
                    'modular_length_m': W if spec.get('modular_length') else None, 'stretch_up': spec.get('stretch_up', 1),
                    'cleanup': {'components': len(parts), 'removed_vertices': len(removed), 'contact_cut_metres': cut,
                                'smooth_iterations': 0, 'voxel_remesh_m': spec.get('remesh_m'), 'decimation': 'Blender collapse',
                                'colour': 'per-piece colours measured from the painting (stone, iron, ring, pit)' if spec.get('authored') else 'softened source painting projected from the fitted painting view into opaque vertex colour', 'painting_view': {'turn_degrees': view[0], 'elevation_degrees': view[1], 'outline_iou': round(float(view_score), 3)} if view else None,
                                'uv': 'physical metres (wood follows the long axis) + UV2 phase'}})
    print('VIEW', ident, view, round(float(view_score), 3), flush=True)
    print('FINISHED', ident, tris, catalog[-1]['min'], catalog[-1]['max'], flush=True)
(OUT / 'catalog.json').write_text(json.dumps({'issues': [341, 343], 'assets': catalog,
    'source': 'Built-in ImageGen paintings (#341, #343) -> local TripoSG shape-only -> Blender cleanup. No AI texturer.',
    'runtime': 'Opaque shared micro-texture materials over painting-sampled vertex colour; metric floor/ceiling origin; no lights/colliders/gameplay.'}, indent=2) + '\n')
