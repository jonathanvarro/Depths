"""City wall carvings in 3D, step 2: shallow stone from the height maps (Blender).

    python -I tools/city_carvings_3d/textures.py
    blender -b --factory-startup -P tools/city_carvings_3d/build.py -- MASTER_DIR

Each carving is a height field over its painting's silhouette: the front follows the height map,
the outline drops straight back to the wall, the back is open (it sits on the wall). The painting
is projected straight on as the texture. Collapse-decimated to the phone budget, smoothed by angle.
Writes art/dressing/city-carvings-v1/<id>.glb (origin at the wall face, centred; Godot +Z out of
the wall), editable masters to MASTER_DIR and catalog.json.
"""
import bpy, bmesh, json, math, sys, hashlib
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
master_dir = Path(sys.argv[sys.argv.index('--') + 1]); master_dir.mkdir(parents=True, exist_ok=True)
OUT = ROOT / 'art/dressing/city-carvings-v1'
WORK = ROOT / 'build/local-city-carvings-v1'
# id: width (m), relief depth (m), grid step (m), triangle budget
SPECS = {
    'relief-fragment': (1.0, 0.07, 0.009, 2600),
    'empty-lamp-niche': (0.40, 0.10, 0.007, 2200),
    'inscription-band': (0.95, 0.03, 0.006, 2400),
}
catalog = []


def grey(path):
    img = bpy.data.images.load(str(path)); w, h = img.size
    px = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)[::-1, :, 0]  # top row first
    bpy.data.images.remove(img)
    return px


for ident, (width, depth, step, budget) in SPECS.items():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    height = grey(WORK / f'{ident}-height.png'); mask = grey(WORK / f'{ident}-mask.png') > .5
    ph, pw = height.shape
    tall = width * ph / pw
    nx, nz = int(round(width / step)), int(round(tall / step))

    def sample(arr, u, v):
        x = min(pw - 1, max(0, int(u * (pw - 1) + .5))); y = min(ph - 1, max(0, int(v * (ph - 1) + .5)))
        return arr[y, x]

    bm = bmesh.new(); uv = bm.loops.layers.uv.new('UVMap')
    grid = {}
    for j in range(nz + 1):
        for i in range(nx + 1):
            u, v = i / nx, j / nz
            if not any(sample(mask, min(1, max(0, u + du / nx)), min(1, max(0, v + dv / nz))) for du in (-.5, .5) for dv in (-.5, .5)):
                continue
            h = sample(height, u, v)
            grid[(i, j)] = bm.verts.new(((u - .5) * width, -max(0.004, depth * h), (.5 - v) * tall))
    for j in range(nz):
        for i in range(nx):
            corners = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]  # outward toward -Y
            if all(c in grid for c in corners) and sample(mask, (i + .5) / nx, (j + .5) / nz):
                bm.faces.new([grid[c] for c in corners])
    # Keep the largest connected piece (no stray specks), then drop the outline back to the wall.
    bm.verts.ensure_lookup_table()
    seen, best = set(), []
    for f in bm.faces:
        if f in seen: continue
        stack, part = [f], []
        seen.add(f)
        while stack:
            g = stack.pop(); part.append(g)
            for e in g.edges:
                for n in e.link_faces:
                    if n not in seen: seen.add(n); stack.append(n)
        if len(part) > len(best): best = part
    keep = set(best)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f not in keep], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    boundary = [e for e in bm.edges if e.is_boundary]
    ext = bmesh.ops.extrude_edge_only(bm, edges=boundary)
    for v in [g for g in ext['geom'] if isinstance(g, bmesh.types.BMVert)]:
        v.co.y = 0.0
    # Orient every face by hand (an open shell confuses recalc): fronts toward the viewer (-Y),
    # each outline wall away from the front face it hangs from.
    ext_faces = {g for g in ext['geom'] if isinstance(g, bmesh.types.BMFace)}
    for f in bm.faces:
        f.normal_update()
        if f not in ext_faces and f.normal.y > 0: f.normal_flip()
    for f in ext_faces:
        f.normal_update()
        fronts = [n for e in f.edges for n in e.link_faces if n not in ext_faces]
        if fronts:
            away = f.calc_center_median() - fronts[0].calc_center_median(); away.y = 0
            if f.normal.dot(away) < 0: f.normal_flip()
    mesh = bpy.data.meshes.new(ident); bm.to_mesh(mesh); bm.free()
    obj = bpy.data.objects.new('City_' + ident.replace('-', '_'), mesh)
    bpy.context.scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj; obj.select_set(True)
    source_tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
    dec = obj.modifiers.new('Phone triangle budget', 'DECIMATE'); dec.ratio = min(1, budget / source_tris); dec.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier=dec.name)
    for v in mesh.vertices: v.co.y = min(0.0, v.co.y)
    # Texture straight on (the painting's own view), recomputed after decimation.
    layer = mesh.uv_layers[0] if mesh.uv_layers else mesh.uv_layers.new(name='UVMap')
    for loop in mesh.loops:
        co = mesh.vertices[loop.vertex_index].co
        layer.data[loop.index].uv = (co.x / width + .5, co.z / tall + .5)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))
    mat = bpy.data.materials.new('Carving'); mat.use_nodes = True
    tex = mat.node_tree.nodes.new('ShaderNodeTexImage'); tex.image = bpy.data.images.load(str(OUT / f'{ident}.png'))
    mat.node_tree.links.new(tex.outputs['Color'], mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
    mesh.materials.append(mat)
    bpy.ops.wm.save_as_mainfile(filepath=str(master_dir / f'{ident}.blend'))
    target = OUT / f'{ident}.glb'
    bpy.ops.export_scene.gltf(filepath=str(target), export_format='GLB', use_selection=True, export_yup=True,
                              export_image_format='NONE')
    tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
    ys = [v.co.y for v in mesh.vertices]
    catalog.append({'id': ident, 'mount': 'wall face, centred, +Z out of the wall', 'width_m': width,
                    'height_m': round(tall, 3), 'proud_m': round(-min(ys), 3), 'triangles': tris, 'budget': budget,
                    'model': f'res://art/dressing/city-carvings-v1/{ident}.glb',
                    'texture': f'res://art/dressing/city-carvings-v1/{ident}.png',
                    'sha256': hashlib.sha256(target.read_bytes()).hexdigest()})
    print('FINISHED', ident, tris, width, round(tall, 3), round(-min(ys), 3), flush=True)

(OUT / 'catalog.json').write_text(json.dumps({
    'source': 'Owner-approved #139 paintings (art/source/cave-dressing-v2 relief-fragment and empty-lamp-niche '
              'masters, native inscription-band.svg) -> tools/city_carvings_3d/textures.py height maps -> '
              'tools/city_carvings_3d/build.py height-field stone. No AI 3D or texturer.',
    'runtime': 'Opaque, painting projected straight on (512 px, mipmapped), shared painted grain; static, no shadows.',
    'assets': catalog}, indent=2) + '\n')
