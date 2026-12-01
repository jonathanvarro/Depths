"""#332: finish local TripoSG foundations; never modifies source pictures.

blender -b --factory-startup -P tools/static_variety/finish_meshes.py -- RAW_DIR LOCAL_MASTER_DIR
Raw GLBs and editable .blend masters remain in ignored build folders.
"""
import bpy,bmesh,json,math,sys,hashlib
from pathlib import Path
from mathutils import Matrix,Vector
import numpy as np

ROOT=Path(__file__).resolve().parents[2]
raw_dir,master_dir=map(Path,sys.argv[sys.argv.index('--')+1:])
master_dir.mkdir(parents=True,exist_ok=True)
out=ROOT/'art/dressing/static-variety-v1';out.mkdir(parents=True,exist_ok=True)
specs=json.loads((ROOT/'art/source/static-dressing-v1/generation.json').read_text())['assets']
catalog=[]


def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()


for spec in specs:
    ident=spec['id'];raw=raw_dir/(ident+'-master_static332_raw.glb')
    if not raw.exists():raise FileNotFoundError(raw)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(raw))
    meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in meshes:o.select_set(True)
    bpy.context.view_layer.objects.active=meshes[0];bpy.ops.object.join();obj=bpy.context.object
    world=obj.matrix_world.copy();obj.parent=None;obj.data.transform(world);obj.matrix_world=Matrix.Identity(4)
    source_triangles=sum(len(p.vertices)-2 for p in obj.data.polygons)
    # Keep coherent significant components; detached tiny reconstruction crumbs
    # are not part of the commissioned single solid object.
    bm=bmesh.new();bm.from_mesh(obj.data);seen=set();parts=[]
    for v in bm.verts:
        if v in seen:continue
        part=[];stack=[v];seen.add(v)
        while stack:
            at=stack.pop();part.append(at)
            for edge in at.link_edges:
                other=edge.other_vert(at)
                if other not in seen:seen.add(other);stack.append(other)
        parts.append(part)
    largest=max(map(len,parts));removed=[]
    for part in parts:
        if len(part)<max(30,largest*.005):removed.extend(part)
    bmesh.ops.delete(bm,geom=removed,context='VERTS');bm.to_mesh(obj.data);bm.free()
    points=np.array([tuple(v.co) for v in obj.data.vertices])
    if ident=='barrel-split':
        # A damaged barrel can be shorter than its diameter: position PCA then
        # mistakes its radial span for the axis. Side-wall normals determine
        # the cylinder axis even when the end is open.
        normals=np.array([tuple(p.normal) for p in obj.data.polygons]);areas=np.array([p.area for p in obj.data.polygons])
        covariance=np.einsum('i,ij,ik->jk',areas,normals,normals)/max(.0001,areas.sum())
        values,vectors=np.linalg.eigh(covariance);direction=Vector(vectors[:,np.argmin(values)])
        obj.data.transform(direction.rotation_difference(Vector((1,0,0))).to_matrix().to_4x4())
    elif ident in ['fallen-log-long','fallen-log-knotted']:
        cov=np.cov(points[:,:2].T);values,vectors=np.linalg.eigh(cov);axis=vectors[:,np.argmax(values)]
        obj.data.transform(Matrix.Rotation(-math.atan2(axis[1],axis[0]),4,'Z'))
    points=np.array([tuple(v.co) for v in obj.data.vertices]);lo=points.min(0);hi=points.max(0)
    scale=spec['width']/max(hi[0]-lo[0],hi[1]-lo[1]);centre=Vector(((lo[0]+hi[0])/2,(lo[1]+hi[1])/2,lo[2]))
    obj.data.transform(Matrix.Scale(scale,4)@Matrix.Translation(-centre))
    # A small bedded cut provides real floor contact; fill only this bottom cut.
    cut=spec['width']*.006
    bm=bmesh.new();bm.from_mesh(obj.data)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,cut),plane_no=(0,0,1),clear_inner=True)
    for v in bm.verts:v.co.z=max(0,v.co.z-cut)
    edges=[e for e in bm.edges if e.is_boundary and all(v.co.z<.00001 for v in e.verts)]
    if edges:bmesh.ops.holes_fill(bm,edges=edges,sides=0)
    bmesh.ops.triangulate(bm,faces=bm.faces[:]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);bm.to_mesh(obj.data);bm.free()
    bpy.context.view_layer.objects.active=obj
    smooth=obj.modifiers.new('Remove reconstruction noise','SMOOTH');smooth.factor=.3;smooth.iterations=2;bpy.ops.object.modifier_apply(modifier=smooth.name)
    before=len(obj.data.polygons);dec=obj.modifiers.new('Phone triangle budget','DECIMATE');dec.ratio=min(1,spec['budget']/before);dec.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier=dec.name)
    for v in obj.data.vertices:v.co.z=max(0,v.co.z)
    minimum=min(v.co.z for v in obj.data.vertices)
    for v in obj.data.vertices:v.co.z-=minimum
    for p in obj.data.polygons:p.use_smooth=True
    mesh=obj.data
    for layer in list(mesh.uv_layers):mesh.uv_layers.remove(layer)
    uv=mesh.uv_layers.new(name='Physical_metres');detail=mesh.uv_layers.new(name='Surface_parameters')
    for attr in list(mesh.color_attributes):mesh.color_attributes.remove(attr)
    colors=mesh.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='CORNER');mesh.color_attributes.active_color=colors
    kinds=['Stone'] if spec['family']=='rock' else ['Iron'] if ident=='ore-bucket-dented' else ['Barrel'] if ident=='barrel-split' else ['Bark','Wood'] if spec['family']=='timber' else ['Wood']
    mesh.materials.clear()
    for kind in kinds:
        mat=bpy.data.materials.new(kind);mat.use_nodes=True
        shader=mat.node_tree.nodes.get('Principled BSDF');shader.inputs['Base Color'].default_value=(1,1,1,1);shader.inputs['Roughness'].default_value=.95
        paint=mat.node_tree.nodes.new('ShaderNodeVertexColor');paint.layer_name='Color';mat.node_tree.links.new(paint.outputs['Color'],shader.inputs['Base Color'])
        mesh.materials.append(mat)
    pts=np.array([tuple(v.co) for v in mesh.vertices]);low=pts.min(0);high=pts.max(0)
    axial=2 if ident in ['sawn-stump','crate-collapsed','ore-bucket-dented'] else 0
    radial=[i for i in range(3) if i!=axial];radius=max(high[radial[0]]-low[radial[0]],high[radial[1]]-low[radial[1]])*.5
    for poly in mesh.polygons:
        center=poly.center;normal=poly.normal
        along=(center[axial]-low[axial])/max(.001,high[axial]-low[axial])
        cap=ident in ['fallen-log-long','fallen-log-knotted','sawn-stump'] and abs(normal[axial])>.68 and (along<.12 or along>.88)
        iron=ident=='ore-bucket-dented'
        poly.material_index=kinds.index('Iron' if iron else 'Wood' if cap else kinds[0])
        if spec['family']=='rock':base=(.29,.30,.28)
        elif iron:base=(.17,.17,.16)
        elif cap:base=(.32,.22,.12)
        elif spec['family']=='timber':base=(.10,.08,.06)
        else:base=(.19,.12,.07)
        for index in poly.loop_indices:
            co=mesh.vertices[mesh.loops[index].vertex_index].co
            tone=.94+.045*math.sin(co.x*7.3+co.y*11.7+co.z*5.2)
            colors.data[index].color=(*[x*tone for x in base],1)
            if spec['family']=='rock' or iron:
                dominant=max(range(3),key=lambda i:abs(normal[i]));axes=[i for i in range(3) if i!=dominant];coords=(co[axes[0]],co[axes[1]])
            elif cap:coords=(co[radial[0]]-(low[radial[0]]+high[radial[0]])*.5,co[radial[1]]-(low[radial[1]]+high[radial[1]])*.5)
            elif ident=='crate-collapsed':
                vertical=abs(co.x)>max(abs(low[0]),abs(high[0]))*.76 and abs(co.y)>max(abs(low[1]),abs(high[1]))*.76
                coords=(co.x+co.y,co.z) if vertical else (co.z,co.y if abs(normal.x)>abs(normal.y) else co.x)
            else:
                angle=math.atan2(co[radial[1]]-(low[radial[1]]+high[radial[1]])*.5,co[radial[0]]-(low[radial[0]]+high[radial[0]])*.5)
                ref=math.atan2(center[radial[1]]-(low[radial[1]]+high[radial[1]])*.5,center[radial[0]]-(low[radial[0]]+high[radial[0]])*.5)
                while angle-ref>math.pi:angle-=math.tau
                while angle-ref<-math.pi:angle+=math.tau
                coords=(angle*radius,co[axial])
            param=(co[axial]-low[axial])/max(.001,high[axial]-low[axial]) if ident=='barrel-split' else 1 if cap else 0
            uv.data[index].uv=coords;detail.data[index].uv=(param,.07*specs.index(spec))
    mesh.update();obj.name='Static_'+ident.replace('-','_');mesh.name=obj.name
    # Native presentation replaces these named surfaces with shared opaque
    # physical-grain materials; no baked alpha or light is exported.
    master=master_dir/(ident+'.blend');bpy.ops.wm.save_as_mainfile(filepath=str(master))
    target=out/(ident+'.glb');bpy.ops.export_scene.gltf(filepath=str(target),export_format='GLB',use_selection=True,export_apply=True,export_yup=True)
    catalog.append({'id':ident,'family':spec['family'],'scene':'res://art/dressing/static-variety-v1/'+ident+'.tscn','model':'res://art/dressing/static-variety-v1/'+ident+'.glb',
                    'source':'art/source/static-dressing-v1/'+spec['file'],'source_sha256':spec['sha256'],'raw_file':raw.name,'raw_sha256':digest(raw),'raw_triangles':source_triangles,
                    'triangles':sum(len(p.vertices)-2 for p in mesh.polygons),'budget':spec['budget'],'surfaces':kinds,'draws':len(kinds),
                    'min':[float(low[0]),0,float(-high[1])],'max':[float(high[0]),float(high[2]),float(-low[1])],
                    'sha256':digest(target),'cleanup':{'components':len(parts),'removed_vertices':len(removed),'floor_cut_metres':cut,'smooth_iterations':2,'decimation':'Blender collapse','uv':'physical metres + explicit endgrain/phase UV2','normals':'smooth opaque closed mass'}})
    print('FINISHED',ident,catalog[-1]['triangles'],catalog[-1]['min'],catalog[-1]['max'],flush=True)
(out/'catalog.json').write_text(json.dumps({'issue':332,'assets':catalog,'source':'Original built-in ImageGen paintings -> local TripoSG shape-only -> Blender cleanup. No restricted texturing workflow.','runtime':'Opaque shared worked-props-v2 physical UV materials; metric floor origin; no lights/colliders/gameplay.'},indent=2)+'\n')
