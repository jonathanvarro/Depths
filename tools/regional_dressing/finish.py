"""#336: clean retained local shape foundations, one region at a time.
Blender --background --factory-startup --python finish.py -- REGION RAW_DIR MASTERS
"""
import bpy,bmesh,json,sys,hashlib,math
from pathlib import Path
from mathutils import Matrix,Vector
import numpy as np
ROOT=Path(__file__).resolve().parents[2]
region,raw_dir,masters=sys.argv[sys.argv.index('--')+1:]
raw_dir=Path(raw_dir);masters=Path(masters);masters.mkdir(parents=True,exist_ok=True)
ART=ROOT/'art/dressing/regional-production-v1';ART.mkdir(parents=True,exist_ok=True)
specs=json.loads((ROOT/'art/source/regional-dressing-v1/generation.json').read_text())['assets']
existing=json.loads((ART/'catalog.json').read_text())['assets'] if (ART/'catalog.json').exists() else []
rows={r['id']:r for r in existing}
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def mix(a,b,t):return tuple(x*(1-t)+y*t for x,y in zip(a,b))
for spec in specs:
    ident=spec['id']
    if not ident.startswith(region+'-'):continue
    raw=raw_dir/(ident+'-master_regional336_raw.glb')
    assert digest(ROOT/spec['source'])==spec['sha256']
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=str(raw))
    objects=[o for o in bpy.context.scene.objects if o.type=='MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in objects:o.select_set(True)
    bpy.context.view_layer.objects.active=objects[0];bpy.ops.object.join();obj=bpy.context.object
    transform=obj.matrix_world.copy();obj.parent=None;obj.data.transform(transform);obj.matrix_world=Matrix.Identity(4)
    raw_count=sum(len(f.vertices)-2 for f in obj.data.polygons)
    bm=bmesh.new();bm.from_mesh(obj.data);seen=set();parts=[]
    for v in bm.verts:
        if v in seen:continue
        part=[];todo=[v];seen.add(v)
        while todo:
            at=todo.pop();part.append(at)
            for e in at.link_edges:
                other=e.other_vert(at)
                if other not in seen:seen.add(other);todo.append(other)
        parts.append(part)
    largest=max(map(len,parts));crumbs=[v for part in parts if len(part)<max(40,largest*.01) for v in part]
    bmesh.ops.delete(bm,geom=crumbs,context='VERTS');bm.to_mesh(obj.data);bm.free()
    points=np.array([tuple(v.co) for v in obj.data.vertices]);lo=points.min(0);hi=points.max(0)
    envelope=spec['size_m'];factor=min(envelope[0]/(hi[0]-lo[0]),envelope[2]/(hi[1]-lo[1]),envelope[1]/(hi[2]-lo[2]))
    obj.data.transform(Matrix.Scale(factor,4)@Matrix.Translation(Vector((-(lo[0]+hi[0])/2,-(lo[1]+hi[1])/2,-lo[2]))))
    # Reconstruct a coherent solid before decimation: raw TripoSG pinholes and
    # folded internal triangles otherwise survive as visible missing wedges.
    voxel=max(envelope)*.004
    obj.data.remesh_voxel_size=voxel
    bpy.ops.object.voxel_remesh()
    # Only close the new mounting cut. Original cup/pipe/trap mouths stay open.
    points=np.array([tuple(v.co) for v in obj.data.vertices]);height=float(points[:,2].max());ceiling=spec['mount']=='ceiling'
    cut=height*.003;plane=height-cut if ceiling else cut
    bm=bmesh.new();bm.from_mesh(obj.data)
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=(0,0,plane),plane_no=(0,0,1),clear_outer=ceiling,clear_inner=not ceiling)
    for v in bm.verts:v.co.z-=plane
    border=[e for e in bm.edges if e.is_boundary and all(abs(v.co.z)<1e-5 for v in e.verts)]
    if border:bmesh.ops.holes_fill(bm,edges=border,sides=0)
    bmesh.ops.triangulate(bm,faces=bm.faces[:]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);bm.to_mesh(obj.data);bm.free()
    smooth=obj.modifiers.new('Surface noise cleanup','SMOOTH');smooth.factor=.18;smooth.iterations=2;bpy.ops.object.modifier_apply(modifier=smooth.name)
    dec=obj.modifiers.new('Mobile budget','DECIMATE');dec.ratio=min(1,(spec['budget']-4)/len(obj.data.polygons));dec.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier=dec.name)
    bm=bmesh.new();bm.from_mesh(obj.data);bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);bm.to_mesh(obj.data);bm.free()
    boundary=max(v.co.z for v in obj.data.vertices) if ceiling else min(v.co.z for v in obj.data.vertices)
    for v in obj.data.vertices:v.co.z-=boundary
    mesh=obj.data;mesh.update()
    if mesh.has_custom_normals:bpy.ops.mesh.customdata_custom_splitnormals_clear()
    for edge in mesh.edges:edge.use_edge_sharp=False
    topology=bmesh.new();topology.from_mesh(mesh)
    boundary_edges=sum(e.is_boundary for e in topology.edges)
    topology.free()
    assert boundary_edges==0,(ident,'unclosed surface edges',boundary_edges)
    for p in mesh.polygons:p.use_smooth=True
    for layer in list(mesh.uv_layers):mesh.uv_layers.remove(layer)
    uv=mesh.uv_layers.new(name='Physical_metres');uv2=mesh.uv_layers.new(name='Surface_parameters')
    for attr in list(mesh.color_attributes):mesh.color_attributes.remove(attr)
    color=mesh.color_attributes.new(name='Color',type='FLOAT_COLOR',domain='CORNER');mesh.color_attributes.active_color=color
    kinds=['Fungus'] if region=='hollows' else ['Iron'] if ident.endswith('bowl') else ['Cloth'] if ident.endswith('blanket') else ['Ceramic'] if ident.endswith('elbow') else ['Wicker'] if ident.endswith('trap') else ['Wood','Iron'] if ident.endswith('post') else ['Wood']
    mesh.materials.clear()
    for kind in kinds:
        material=bpy.data.materials.new(kind);material.use_nodes=True
        shader=material.node_tree.nodes.get('Principled BSDF');shader.inputs['Roughness'].default_value=.95
        paint=material.node_tree.nodes.new('ShaderNodeVertexColor');paint.layer_name='Color';material.node_tree.links.new(paint.outputs['Color'],shader.inputs['Base Color']);mesh.materials.append(material)
    points=np.array([tuple(v.co) for v in mesh.vertices]);low=points.min(0);high=points.max(0);size=high-low
    for face in mesh.polygons:
        frac=(face.center.z-low[2])/max(.001,size[2]);kind=kinds[0]
        if ident.endswith('post') and .68<frac<.84:kind='Iron'
        face.material_index=kinds.index(kind)
        for index in face.loop_indices:
            vertex=mesh.vertices[mesh.loops[index].vertex_index];co=vertex.co;h=(co.z-low[2])/max(.001,size[2])
            if region=='hollows':
                base=(.25,.24,.18)
                if ident.endswith('cup-fungus'):
                    inside=max(0,min(1,(vertex.normal.z-.05)*2))*max(0,min(1,(h-.25)*4))
                    base=mix((.38,.34,.25),(.27,.15,.19),inside*.85)
                elif ident.endswith('split-bole'):
                    core=max(0,1-abs(co.x)/max(.001,size[0]*.27))*max(0,min(1,-vertex.normal.y*2))
                    base=mix((.15,.16,.11),(.35,.31,.23),core)
                else:base=mix((.29,.18,.21),(.24,.27,.19),h)
            elif kind=='Iron':base=(.18,.16,.14)
            elif kind=='Cloth':base=(.27,.24,.19)
            elif kind=='Ceramic':base=mix((.10,.13,.09),(.31,.17,.10),min(1,h*1.8))
            elif kind=='Wicker':
                base=mix((.10,.13,.085),(.20,.13,.075),min(1,h*1.7))
                radius=math.sqrt((co.x/max(.001,size[0]*.5))**2+((co.z-(low[2]+high[2])*.5)/max(.001,size[2]*.5))**2)
                recess=max(0,1-radius/.65)*max(0,min(1,-vertex.normal.y*2))
                base=mix(base,(.025,.023,.018),recess)
            else:base=mix((.08,.10,.065),(.17,.115,.07),min(1,h*1.8))
            tone=.95+.07*math.sin(co.x*15+co.y*17+co.z*11)
            color.data[index].color=(*[c*tone for c in base],1)
            dominant=max(range(3),key=lambda a:abs(face.normal[a]));axes=[a for a in range(3) if a!=dominant]
            coords=(co[axes[0]],co[axes[1]])
            if kind=='Wood':coords=(co.x+co.y,co.z)
            if kind=='Wicker':coords=(math.atan2(co.z-(low[2]+high[2])*.5,co.x)*max(size[0],size[2])*.5,co.y)
            uv.data[index].uv=coords;uv2.data[index].uv=(h,.09*specs.index(spec))
    mesh.update();obj.name='Regional_'+ident.replace('-','_');mesh.name=obj.name
    bpy.context.preferences.filepaths.file_preview_type='NONE'
    bpy.ops.wm.save_as_mainfile(filepath=str(masters/(ident+'.blend')))
    target=ART/(ident+'.glb');bpy.ops.export_scene.gltf(filepath=str(target),export_format='GLB',use_selection=True,export_apply=True,export_yup=True)
    rows[ident]={'id':ident,'scene':'res://art/dressing/regional-production-v1/'+ident+'.tscn','model':'res://art/dressing/regional-production-v1/'+ident+'.glb','source':spec['source'],'source_sha256':spec['sha256'],'raw_file':raw.name,'raw_sha256':digest(raw),'raw_triangles':raw_count,'triangles':sum(len(p.vertices)-2 for p in mesh.polygons),'budget':spec['budget'],'draws':len(kinds),'surfaces':kinds,'mount':spec['mount'],'envelope':envelope,'min':[float(low[0]),float(low[2]),float(-high[1])],'max':[float(high[0]),float(high[2]),float(-low[1])],'sha256':digest(target),'cleanup':{'raw_components':len(parts),'removed_crumb_vertices':len(crumbs),'uniform_scale':factor,'mount_cut':cut,'smoothing_iterations':2,'decimator':'Blender collapse','uvs':'physical metres; UV2 height and phase','alpha':'opaque vertex colours; no alpha surfaces'}}
    rows[ident]['cleanup'].update(voxel_metres=voxel,closed_boundary_edges=boundary_edges,custom_split_normals_cleared=True)
    print('FINISHED',ident,rows[ident]['triangles'],rows[ident]['min'],rows[ident]['max'],flush=True)
(ART/'catalog.json').write_text(json.dumps({'issue':336,'assets':[rows[s['id']] for s in specs if s['id'] in rows]},indent=2)+'\n',newline='\n')
