"""#343/#345: finish the ruined Buried City structures and two waterworks pieces from local
TripoSG shapes.

    blender -b --factory-startup -P tools/city_props_3d/finish_meshes.py -- RAW_DIR LOCAL_MASTER_DIR

Same recipe as tools/story_props_3d/finish_meshes.py (keep the solid object, drop crumbs, fit the
size, flat floor contact at y=0, decimate to the budget, physical-metre UVs, opaque vertex colour
projected from each painting's fitted viewpoint), plus:
- every shape is squared up first: the paintings are three-quarter views, so TripoSG returns the
  object turned ~30-40 degrees; the turn whose footprint box is smallest puts its faces on the axes,
  and the nearest such turn keeps the painted front toward the viewer (+Z in Godot);
- the doorway is fitted exactly to a passage cell (2.0 m wide, 2.4 m wall height). Its open
  aperture is then measured with rays, and the door leaf is fitted to that aperture (with a little
  overlap hidden in the jambs), so frame and leaf share one measured opening and hinge line.
Raw GLBs and editable .blend masters stay in ignored build folders; source PNGs are never modified.
"""
import bpy, bmesh, json, math, sys, hashlib
from pathlib import Path
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
raw_dir, master_dir = map(Path, sys.argv[sys.argv.index('--') + 1:])
master_dir.mkdir(parents=True, exist_ok=True)
LIB = 'art/props/buried-city-v1'
OUT = ROOT / LIB
OUT.mkdir(parents=True, exist_ok=True)
RUINED = 'art/source/city-ruined-v2'; ARCH = 'art/source/regional-architecture-v1'
SOURCES = {'city-doorway-frame': RUINED, 'city-door-leaf': RUINED, 'city-doorstep': RUINED,
           'city-fallen-masonry': RUINED, 'city-dry-fountain': RUINED, 'city-boundary-stone': RUINED,
           'city-collapsed-roof': ARCH, 'waterworks-valve': ARCH, 'waterworks-silt-culvert': ARCH}
manifest = {}
for folder in set(SOURCES.values()):
    for a in json.loads((ROOT / folder / 'generation.json').read_text(encoding='utf-8'))['assets']:
        p = a.get('source') or a.get('path') or a.get('file') or a.get('selected_file') or ''
        if p.startswith(folder): manifest[Path(p).stem] = a
CELL, WALL_H = 2.0, 2.4
# id, envelope W x H x D metres (a ceiling unless `exact`), budget, surface, mount.
specs = [
    {'id': 'city-doorway-frame', 'size_m': [CELL, WALL_H, 0.6], 'budget': 3600, 'kind': 'Stone', 'mount': 'passage', 'exact': True},
    {'id': 'city-door-leaf', 'size_m': None, 'budget': 2400, 'kind': 'Wood', 'mount': 'passage hinge', 'exact': True},
    {'id': 'city-fallen-masonry', 'size_m': [CELL, 1.6, 1.8], 'budget': 3600, 'kind': 'Stone', 'mount': 'passage', 'stretch_up': 1.2},
    {'id': 'city-doorstep', 'size_m': [1.3, 0.45, 0.8], 'budget': 2000, 'kind': 'Stone', 'mount': 'wall foot', 'turn_extra': 0},
    {'id': 'city-dry-fountain', 'size_m': [1.8, 1.0, 1.8], 'budget': 3600, 'kind': 'Stone', 'mount': 'floor'},
    {'id': 'city-boundary-stone', 'size_m': [0.65, 1.2, 0.5], 'budget': 1800, 'kind': 'Stone', 'mount': 'floor'},
    {'id': 'city-collapsed-roof', 'size_m': [1.8, 0.9, 1.4], 'budget': 3000, 'kind': 'Stone', 'mount': 'wall foot'},
    {'id': 'waterworks-valve', 'size_m': [0.9, 0.85, 0.5], 'budget': 2400, 'kind': 'Iron', 'mount': 'wall foot'},
    {'id': 'waterworks-silt-culvert', 'size_m': [1.6, 1.4, 1.0], 'budget': 3000, 'kind': 'Stone', 'mount': 'wall foot'},
]
for spec in specs:
    spec['source'] = spec['id']; spec['sha256'] = manifest[spec['id']]['sha256']
    spec['src_dir'] = ROOT / SOURCES[spec['id']]
KIND = {s['id']: s['kind'] for s in specs}
catalog = []
aperture = {}


def digest(path): return hashlib.sha256(path.read_bytes()).hexdigest()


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




def square_up(obj):
    """Turn about the vertical so the footprint box is smallest (faces on the axes); of the turns
    that do this, the nearest keeps the painted front toward the viewer (-Y)."""
    pts = np.array([tuple(v.co) for v in obj.data.vertices])[:, :2]
    best = None
    for d in np.arange(-45, 45.01, 0.5):
        a = math.radians(d); x = pts[:, 0] * math.cos(a) - pts[:, 1] * math.sin(a); y = pts[:, 0] * math.sin(a) + pts[:, 1] * math.cos(a)
        area = np.ptp(x) * np.ptp(y)
        if best is None or area < best[0] - 1e-9 or (abs(area - best[0]) < 1e-9 and abs(d) < abs(best[1])): best = (area, d)
    obj.data.transform(Matrix.Rotation(math.radians(best[1]), 4, 'Z'))
    return float(best[1])


def measure_aperture(obj):
    """Rays front to back through the fitted doorway: the open run around the centre line."""
    bm = bmesh.new(); bm.from_mesh(obj.data); tree = BVHTree.FromBMesh(bm); bm.free()
    def open_at(x, z): return tree.ray_cast(Vector((x, -5, z)), Vector((0, 1, 0)), 10)[0] is None
    xs = np.arange(-CELL / 2, CELL / 2 + 1e-6, 0.01); runs = []
    for z in np.arange(0.5, 1.61, 0.1):
        row = [open_at(x, z) for x in xs]
        c = len(xs) // 2
        if not row[c]: continue
        l = c
        while l > 0 and row[l - 1]: l -= 1
        r = c
        while r < len(xs) - 1 and row[r + 1]: r += 1
        runs.append((xs[l], xs[r]))
    x0 = float(np.median([a for a, b in runs])); x1 = float(np.median([b for a, b in runs]))
    xc = (x0 + x1) / 2; top = 1.0
    while top < WALL_H and all(open_at(x, top + 0.01) for x in (xc - .2, xc, xc + .2)): top += 0.01
    pts = np.array([tuple(v.co) for v in obj.data.vertices])
    near = pts[(np.abs(pts[:, 0] - x0) < .12) & (pts[:, 2] > .4) & (pts[:, 2] < 1.6)]
    yc = float((near[:, 1].min() + near[:, 1].max()) / 2) if len(near) else 0.0
    return {'x0': x0, 'x1': x1, 'top': float(top), 'depth_centre_blender_y': yc, 'rows': len(runs)}


for spec in specs:
    ident = spec['id']
    raw = raw_dir / (spec['source'] + '_raw.glb')
    if not raw.exists(): raise FileNotFoundError(raw)
    if ident == 'city-door-leaf':
        ap = aperture['city-doorway-frame']
        # 4 cm into each jamb and the lintel, so no light shows round the leaf.
        spec['size_m'] = [ap['x1'] - ap['x0'] + .08, ap['top'] + .04, 0.09]
    W, H, D = spec['size_m']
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
        if len(part) < max(30, largest * .005): removed.extend(part)
    bmesh.ops.delete(bm, geom=removed, context='VERTS'); bm.to_mesh(obj.data); bm.free()
    view, view_score = painting_colours(obj, spec)
    turn = square_up(obj)
    pts = np.array([tuple(v.co) for v in obj.data.vertices]); lo = pts.min(0); hi = pts.max(0)
    if 'turn_extra' in spec:  # a near-square footprint: the stepped face, not the box, sets the front
        obj.data.transform(Matrix.Rotation(math.radians(spec['turn_extra']), 4, 'Z')); turn += spec['turn_extra']
    elif (W > D) != (hi[0] - lo[0] > hi[1] - lo[1]):
        obj.data.transform(Matrix.Rotation(math.pi / 2, 4, 'Z')); turn += 90
    if spec.get('stretch_up'):
        obj.data.transform(Matrix.Diagonal((1, 1, spec['stretch_up'], 1)))
    pts = np.array([tuple(v.co) for v in obj.data.vertices]); lo = pts.min(0); hi = pts.max(0)
    anchor = Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]))
    if spec.get('exact'):
        fit = Matrix.Diagonal((W / (hi[0] - lo[0]), D / (hi[1] - lo[1]), H / (hi[2] - lo[2]), 1))
    else:
        fit = Matrix.Scale(min(W / (hi[0] - lo[0]), D / (hi[1] - lo[1]), H / (hi[2] - lo[2])), 4)
    obj.data.transform(fit @ Matrix.Translation(-anchor))
    cut = W * .006
    bm = bmesh.new(); bm.from_mesh(obj.data)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, cut), plane_no=(0, 0, 1), clear_inner=True)
    for v in bm.verts: v.co.z = max(0, v.co.z - cut)
    edges = [e for e in bm.edges if e.is_boundary and all(abs(v.co.z) < 1e-5 for v in e.verts)]
    if edges: bmesh.ops.holes_fill(bm, edges=edges, sides=0)
    bmesh.ops.triangulate(bm, faces=bm.faces[:]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    bm.to_mesh(obj.data); bm.free()
    bpy.context.view_layer.objects.active = obj
    dec = obj.modifiers.new('Phone triangle budget', 'DECIMATE'); dec.ratio = min(1, spec['budget'] / len(obj.data.polygons)); dec.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier=dec.name)
    for _ in range(4):
        tris_now = sum(len(p.vertices) - 2 for p in obj.data.polygons)
        if tris_now <= spec['budget']: break
        dec = obj.modifiers.new('Budget again', 'DECIMATE'); dec.ratio = spec['budget'] / tris_now * .98; dec.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=dec.name)
    for v in obj.data.vertices: v.co.z = max(0, v.co.z)
    if ident == 'city-doorway-frame':
        aperture[ident] = measure_aperture(obj)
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
    long_axis = 2 if ident == 'city-door-leaf' else int(np.argmax(high - low))  # door planks run upright
    phase = .07 * [s['id'] for s in specs].index(ident)
    for poly in mesh.polygons:
        n = poly.normal
        for li in poly.loop_indices:
            vi = mesh.loops[li].vertex_index; co = mesh.vertices[vi].co
            c = paint.data[vi].color
            colors.data[li].color = (c[0] * .92, c[1] * .92, c[2] * .92, 1.0)
            if kind == 'Wood':
                across = [i for i in range(3) if i != long_axis]
                a = across[0] if abs(n[across[0]]) < abs(n[across[1]]) else across[1]
                uv.data[li].uv = (co[a], co[long_axis])
            else:
                dominant = max(range(3), key=lambda i: abs(n[i])); axes = [i for i in range(3) if i != dominant]
                uv.data[li].uv = (co[axes[0]], co[axes[1]])
            detail.data[li].uv = (0.0, phase)
    mesh.attributes.remove(mesh.attributes['paint'])
    mesh.update(); obj.name = 'City_' + ident.replace('-', '_'); mesh.name = obj.name
    bpy.ops.wm.save_as_mainfile(filepath=str(master_dir / (ident + '.blend')))
    target = OUT / (ident + '.glb')
    bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=False, export_apply=True, export_yup=True)
    tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
    entry = {'id': ident, 'mount': spec['mount'], 'model': 'res://' + LIB + '/' + ident + '.glb',
             'source': SOURCES[ident] + '/' + ident + '.png', 'source_sha256': spec['sha256'],
             'shape': 'local TripoSG, shape only', 'raw_file': raw.name, 'raw_sha256': digest(raw), 'raw_triangles': source_triangles,
             'triangles': tris, 'budget': spec['budget'], 'surfaces': [kind], 'draws': 1,
             'envelope': [round(W, 4), round(H, 4), round(D, 4)], 'fit': 'exact per axis' if spec.get('exact') else 'uniform within envelope',
             'min': [float(low[0]), float(low[2]), float(-high[1])], 'max': [float(high[0]), float(high[2]), float(-low[1])],
             'sha256': digest(target), 'stretch_up': spec.get('stretch_up', 1),
             'cleanup': {'components': len(parts), 'removed_vertices': len(removed), 'contact_cut_metres': cut,
                         'squared_turn_degrees': turn, 'decimation': 'Blender collapse',
                         'colour': 'softened source painting projected from the fitted painting view into opaque vertex colour',
                         'painting_view': {'turn_degrees': view[0], 'elevation_degrees': view[1], 'outline_iou': round(float(view_score), 3)},
                         'uv': 'physical metres (door planks run upright) + UV2 phase'}}
    if ident in aperture:
        ap = aperture[ident]
        # Godot axes: x across, y up, z toward the viewer (Blender -Y).
        entry['aperture'] = {'x0': round(ap['x0'], 3), 'x1': round(ap['x1'], 3), 'top': round(ap['top'], 3),
                             'hinge': [round(ap['x0'], 3), 0.0, round(-ap['depth_centre_blender_y'], 3)], 'rows_measured': ap['rows']}
    catalog.append(entry)
    print('FINISHED', ident, tris, 'turn', turn, 'view', view, round(float(view_score), 3), entry['min'], entry['max'], entry.get('aperture', ''), flush=True)
(OUT / 'catalog.json').write_text(json.dumps({'issues': [343, 345], 'assets': catalog,
    'source': 'Built-in ImageGen paintings (#343 ruined City, #345 architecture) -> local TripoSG shape-only -> Blender cleanup. No AI texturer.',
    'runtime': 'Opaque shared micro-texture materials over painting-sampled vertex colour; metric floor origin, front +Z; no lights/colliders/gameplay.'}, indent=2) + '\n')
