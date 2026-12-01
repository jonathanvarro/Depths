"""#334: finish the nine regional dressing props from local TripoSG shapes.

    blender -b --factory-startup -P tools/regional_dressing/finish_meshes.py -- RAW_DIR LOCAL_MASTER_DIR

Follows #332's recipe (tools/static_variety/finish_meshes.py): keep the solid object and drop
reconstruction crumbs, fit the proposed envelope with one uniform scale, cut a small flat contact
(floor) or pad (ceiling), light smoothing, decimate to the budget, physical-metre UVs and opaque
vertex colours for the shared micro-texture shaders. Differences:
- vertex colours are sampled from a softened copy of the source painting, projected from the
  front (the paintings carry the colour; shaders only add grain/pores/weave);
- the hanging lobe is ceiling-mounted: y=0 is its pad and the body hangs below.
Raw GLBs and editable .blend masters stay in ignored build folders; source PNGs are never modified.
"""
import bpy, bmesh, json, math, sys, hashlib
from pathlib import Path
from mathutils import Matrix, Vector
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
raw_dir, master_dir = map(Path, sys.argv[sys.argv.index('--') + 1:])
master_dir.mkdir(parents=True, exist_ok=True)
SRC = ROOT / 'art/source/regional-dressing-v1'
OUT = ROOT / 'art/dressing/regional-variety-v1'
OUT.mkdir(parents=True, exist_ok=True)
specs = json.loads((SRC / 'generation.json').read_text(encoding='utf-8'))['assets']
# Shared micro-texture per prop (surface names are swapped for shared materials at runtime).
KIND = {'hollows-cup-fungus': 'Fungus', 'hollows-split-bole': 'Fungus', 'hollows-hanging-lobe': 'Fungus',
        'jail-ration-bowl': 'Iron', 'jail-wooden-headrest': 'Wood', 'jail-folded-blanket': 'Cloth',
        'waterworks-drain-elbow': 'Clay', 'waterworks-fish-trap': 'Wicker', 'waterworks-mooring-post': 'Wood'}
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
    return soft, box


for spec in specs:
    ident = spec['id']
    raw = raw_dir / (ident + '-master_raw.glb')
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
        if len(part) < max(30, largest * .005): removed.extend(part)
    bmesh.ops.delete(bm, geom=removed, context='VERTS'); bm.to_mesh(obj.data); bm.free()
    # Painting colours are sampled before any turn or scaling, while x/z still match the picture.
    soft, box = load_painting(SRC / (ident + '-master.png'))
    pts = np.array([tuple(v.co) for v in obj.data.vertices]); lo = pts.min(0); hi = pts.max(0)

    def paint_at(co):
        u = (co[0] - lo[0]) / max(1e-6, hi[0] - lo[0]); w = (hi[2] - co[2]) / max(1e-6, hi[2] - lo[2])
        x = int(round(box[0] + u * (box[2] - box[0] - 1))); y = int(round(box[1] + w * (box[3] - box[1] - 1)))
        return soft[min(max(y, 0), soft.shape[0] - 1), min(max(x, 0), soft.shape[1] - 1)]
    obj.data.attributes.new('paint', 'FLOAT_COLOR', 'POINT')
    for v in obj.data.vertices:
        c = paint_at(v.co); obj.data.attributes['paint'].data[v.index].color = (float(c[0]), float(c[1]), float(c[2]), 1.0)
    # Long props lie across the view in the envelope; turn them if TripoSG laid them along depth.
    if (W > D) != (hi[0] - lo[0] > hi[1] - lo[1]):
        obj.data.transform(Matrix.Rotation(math.pi / 2, 4, 'Z'))
    pts = np.array([tuple(v.co) for v in obj.data.vertices]); lo = pts.min(0); hi = pts.max(0)
    scale = min(W / (hi[0] - lo[0]), D / (hi[1] - lo[1]), H / (hi[2] - lo[2]))
    anchor = Vector(((lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, hi[2] if ceiling else lo[2]))
    obj.data.transform(Matrix.Scale(scale, 4) @ Matrix.Translation(-anchor))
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
    sm = obj.modifiers.new('Remove reconstruction noise', 'SMOOTH'); sm.factor = .3; sm.iterations = 2
    bpy.ops.object.modifier_apply(modifier=sm.name)
    dec = obj.modifiers.new('Phone triangle budget', 'DECIMATE'); dec.ratio = min(1, spec['budget'] / len(obj.data.polygons)); dec.use_collapse_triangulate = True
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
    mesh.update(); obj.name = 'Regional_' + ident.replace('-', '_'); mesh.name = obj.name
    master = master_dir / (ident + '.blend'); bpy.ops.wm.save_as_mainfile(filepath=str(master))
    target = OUT / (ident + '.glb')
    bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=False, export_apply=True, export_yup=True)
    tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
    catalog.append({'id': ident, 'region': spec['region'], 'mount': spec['mount'],
                    'scene': 'res://art/dressing/regional-variety-v1/' + ident + '.tscn',
                    'model': 'res://art/dressing/regional-variety-v1/' + ident + '.glb',
                    'source': 'art/source/regional-dressing-v1/' + ident + '-master.png', 'source_sha256': spec['sha256'],
                    'raw_file': raw.name, 'raw_sha256': digest(raw), 'raw_triangles': source_triangles,
                    'triangles': tris, 'budget': spec['budget'], 'surfaces': [kind], 'draws': 1,
                    'envelope': [W, H, D],
                    # Godot axes: x, y up, z toward the viewer (Blender -Y).
                    'min': [float(low[0]), float(low[2]), float(-high[1])], 'max': [float(high[0]), float(high[2]), float(-low[1])],
                    'sha256': digest(target),
                    'cleanup': {'components': len(parts), 'removed_vertices': len(removed), 'contact_cut_metres': cut,
                                'smooth_iterations': 2, 'decimation': 'Blender collapse',
                                'colour': 'softened source painting projected from the front into opaque vertex colour',
                                'uv': 'physical metres (wood follows the long axis) + UV2 phase'}})
    print('FINISHED', ident, tris, catalog[-1]['min'], catalog[-1]['max'], flush=True)
(OUT / 'catalog.json').write_text(json.dumps({'issue': 334, 'assets': catalog,
    'source': 'Original built-in ImageGen paintings (#334) -> local TripoSG shape-only -> Blender cleanup. No AI texturer.',
    'runtime': 'Opaque shared micro-texture materials over painting-sampled vertex colour; metric floor/ceiling origin; no lights/colliders/gameplay.'}, indent=2) + '\n')
