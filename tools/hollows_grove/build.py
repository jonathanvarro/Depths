"""#320 original concept-based geometry and authored 24fps clips; Blender 5.2.

No downloaded anatomy, private bodies or external motion. +Z Godot front.
"""
import argparse
import hashlib
import json
import math
from pathlib import Path
import sys
import bpy
from mathutils import Euler, Matrix, Vector

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools/combat_roster'))
from mesh_parts import Mesh
from build_roster import activate, points_for
sys.path.insert(0, str(ROOT / 'tools/creatures_3d'))
from build_early_creatures import armature

ART = ROOT / 'art/enemies/hollows-grove-v1'
DRESS = ROOT / 'art/dressing/hollows-remains-v1'
PALETTE = {
    'bone':'b4aa8c', 'bone_dark':'6e6552', 'void':'181c19',
    'root':'51483a', 'root_light':'81745a', 'cord':'a39979',
    'cap':'574051', 'cap_edge':'92745f', 'gill':'a99b7b',
    'cloth':'4d4238', 'cloth_edge':'6c5944', 'plum':'4f394a',
    'leather':'57402c', 'iron':'62635a', 'rust':'79604a',
    'green':'4c5940', 'green_edge':'83906b', 'petal':'725478',
    'petal_edge':'967aa0', 'pearl':'a8d3ce', 'membrane':'969c89',
}
KINDS = {'cap':1, 'cap_edge':1, 'gill':1, 'petal':1, 'petal_edge':1, 'cord':1,
         'cloth':2, 'cloth_edge':2, 'plum':2, 'leather':2, 'iron':2,
         'rust':2, 'green':2, 'green_edge':2}
MATS = {}


def clean():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)


def linear(c):
    return c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4


def finish(mesh, rig, name, static=False):
    obj = mesh.finish(name, rig, PALETTE)
    obj.data.materials.clear()
    kinds = [0] if static else sorted(set(KINDS.get(c, 0) for c in mesh.colours))
    for kind in kinds:
        obj.data.materials.append(MATS[kind])
    attr = obj.data.color_attributes.new(name='Col', type='FLOAT_COLOR', domain='CORNER')
    uv = obj.data.uv_layers.active
    for face, tag in zip(obj.data.polygons, mesh.colours):
        face.material_index = kinds.index(0 if static else KINDS.get(tag, 0))
        face.use_smooth = tag not in ['iron', 'green', 'green_edge', 'cloth', 'plum']
        rgb = [linear(int(PALETTE[tag][i:i+2], 16) / 255) for i in (0, 2, 4)]
        for loop in face.loop_indices:
            p = obj.data.vertices[obj.data.loops[loop].vertex_index].co
            uv.data[loop].uv = (p.x + p.y*.37, p.z)
            # Stable local physical grain and broad age variation; no palette-point UV.
            shade = .94 + .04*math.sin(p.x*49+p.y*31) + .025*math.sin(p.z*97)
            attr.data[loop].color = (*(c*shade for c in rgb), 1)
    obj.data.color_attributes.active_color = attr
    return obj


def tube(m, points, radii, bone, colour, sides=5):
    pts = [Vector(p) for p in points]
    verts = []
    for i, (p, r) in enumerate(zip(pts, radii)):
        axis = (pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)]).normalized()
        a = axis.cross(Vector((0,0,1)) if abs(axis.z)<.95 else Vector((0,1,0))).normalized()
        b = axis.cross(a)
        for j in range(sides):
            t = math.tau*j/sides
            verts.append(p+r*(a*math.cos(t)+b*math.sin(t)))
    faces = [tuple(reversed(range(sides)))]
    for i in range(len(pts)-1):
        faces.extend((i*sides+j,i*sides+(j+1)%sides,(i+1)*sides+(j+1)%sides,(i+1)*sides+j) for j in range(sides))
    faces.append(tuple(range(len(verts)-sides,len(verts))))
    m.add(verts, faces, colour, bone)


def leaf(m, centre, width, length, bone, colour='green', edge='green_edge', lean=0):
    """Closed pointed plate with a raised keel; front is -Y in Blender."""
    x,y,z = centre
    outline = [(0,-.5),(-.45,-.14),(-.5,.18),(-.28,.40),(0,.5),(.28,.40),(.5,.18),(.45,-.14)]
    vertices = [(x+a*width, y+lean*b, z+b*length) for a,b in outline]
    vertices += [(x+a*width*.87, y+lean*b-.012, z+b*length*.9) for a,b in outline]
    vertices += [(x+a*width, y+lean*b+.018, z+b*length) for a,b in outline]
    vertices += [(x,y-.032,z),(x,y+.018,z)]
    faces = [(24,8+j,8+(j+1)%8) for j in range(8)]
    faces += [(j,(j+1)%8,8+(j+1)%8,8+j) for j in range(8)]
    faces += [(j,16+j,16+(j+1)%8,(j+1)%8) for j in range(8)]
    faces += [(25,16+(j+1)%8,16+j) for j in range(8)]
    m.add(vertices,faces,[colour]*8+[edge]*16+[colour]*8,bone)


def shelf(m, p, width, depth, bone, seed=0):
    """Thick attached bracket cap, closed underside; no translucent planes."""
    x,y,z=p
    relief=min(1.2,width/.18)
    # Back attaches at the stem, fan projects forward/outward.
    vs=[(x,y+.015,z+.065*relief),(x,y+.015,z-.020*relief)]
    count=7
    for i in range(count):
        a=math.pi*(i/(count-1))
        irregular=1+.09*math.sin(i*1.7+seed)
        edge=(x+math.cos(a)*width*irregular,y-math.sin(a)*depth*irregular,z+.016*relief*math.sin(i*1.6+seed))
        vs.extend([edge,(edge[0],edge[1],edge[2]-.027*relief)])
    mid=len(vs)
    for i in range(count):
        a=math.pi*i/(count-1)
        vs.append((x+math.cos(a)*width*.58,y-math.sin(a)*depth*.55,z+(.075+.012*math.sin(a))*relief))
    faces=[];tags=[]
    for i in range(count-1):
        a=2+i*2;b=a+2
        faces.extend([(0,mid+i,mid+i+1),(mid+i,a,b,mid+i+1),(1,b+1,a+1),(a,a+1,b+1,b)])
        tags.extend(['cap','cap','gill','cap_edge'])
    faces.extend([(0,1,3,2),(0,2*count,2*count+1,1)])
    tags.extend(['cap_edge','cap_edge'])
    m.add(vs,faces,tags,bone)
    if width>.15:
        for a in [.7,1.7]:
            tube(m,[(x,y,z-.019),(x+math.cos(a)*width*.5,y-math.sin(a)*depth*.5,z-.020),(x+math.cos(a)*width*.92,y-math.sin(a)*depth*.92,z-.026)],[.004,.005,.002],bone,'gill',4)


def skull(m, p, bone, size=1):
    x,y,z=p
    m.loft([(-.09,.064,.055,0,.012),(-.03,.09,.069,0,0),(.075,.088,.071,0,.01),(.12,.054,.055,0,.016)],bone,'bone',sides=8,origin=p)
    for s in [-1,1]:
        # Angular recessed sockets and orbital brow, not round button eyes.
        m.panel([(x+s*.018,z+.036),(x+s*.071,z+.043),(x+s*.064,z-.001),(x+s*.026,z-.009)],y-.071,.008,bone,'void','bone_dark')
        tube(m,[(x+s*.015,y-.067,z+.047),(x+s*.047,y-.075,z+.056),(x+s*.076,y-.054,z+.030)],[.011,.013,.007],bone,'bone_dark',5)
        m.segment((x+s*.078,y-.047,z-.023),(x+s*.061,y-.065,z-.073),[(0,.013),(1,.009)],bone,'bone_dark',sides=4)
    m.panel([(x-.013,z-.008),(x+.013,z-.008),(x,z-.040)],y-.076,.009,bone,'void','bone_dark')
    tube(m,[(x-.055,y-.025,z-.063),(x-.052,y-.065,z-.11),(x,y-.078,z-.125),(x+.052,y-.065,z-.11),(x+.055,y-.025,z-.063)],[.013]*5,bone,'bone',5)
    # Short united tooth blocks rather than six disconnected floating needles.
    m.panel([(x-.037,z-.054),(x+.037,z-.054),(x+.032,z-.074),(x-.032,z-.074)],y-.075,.016,bone,'bone','bone_dark')


def humanoid(kind):
    knight=kind=='flower-knight'; sentinel=kind=='hollow-sentinel'; explorer=kind=='fallen-explorer'
    h=1.65 if explorer else (1.79 if knight else (1.85 if sentinel else 1.95))
    sc=h/1.95
    def P(p):return Vector((p[0]*sc,p[1]*sc,p[2]*sc))
    points={'root':Vector((0,0,0)), 'pelvis':P((0,.04,.91)), 'chest':P((0,-.025,1.29)), 'neck':P((0,-.07,1.63)), 'head':P((0,-.13,1.77))}
    parents={'root':None,'pelvis':'root','chest':'pelvis','neck':'chest','head':'neck'}
    for s,side in [(-1,'r'),(1,'l')]:
        for part,p,parent in [('upper',(s*.24,-.01,1.52),'chest'),('fore',(s*.34,-.055,1.21),'upper_'+side),('hand',(s*.36,-.17,1.02),'fore_'+side),('thigh',(s*.12,.035,.88),'pelvis'),('shin',(s*.15,-.015,.49),'thigh_'+side),('foot',(s*.16,-.015,.105),'shin_'+side)]:
            name=part+'_'+side;points[name]=P(p);parents[name]=parent
    if knight:
        points['bloom']=Vector((0,-.08,1.80));parents['bloom']='head'
        for i in range(5):points['petal'+str(i)]=points['bloom'];parents['petal'+str(i)]='bloom'
    rig=armature([(n,tuple(p),parents[n]) for n,p in points.items()])
    m=Mesh();weapons=[]
    if not knight and not sentinel:
        tube(m,[points['pelvis'],P((0,.025,1.14)),points['neck']],[.032,.026,.025],'chest','bone_dark',6)
        # Readable negative spaces between twelve curved ribs.
        for j in range(5):
            z=1.24+j*.065;w=.17+(j/4)*.027
            for s in [-1,1]:
                tube(m,[P((0,.025,z+.018)),P((s*w*.7,.015,z+.018)),P((s*w,-.045,z)),P((s*w*.72,-.13,z-.022)),P((s*.032,-.15,z-.025))],[.008,.011,.011,.010,.007],'chest','bone',5)
        for s in [-1,1]:
            tube(m,[P((s*.025,.04,.99)),P((s*.14,.025,.99)),P((s*.12,-.07,.88)),P((s*.04,-.10,.87))],[.022,.025,.019,.014],'pelvis','bone_dark',6)
        for j in range(4):
            x=-.12+j*.075
            tube(m,[P((x,.07,1.59)),P((x-.025,-.12,1.41)),P((x+.015,-.12,1.22))],[.006,.007,.003],'chest','cord',4)
        for j in range(5):m.stone(P((0,.048,1.18+j*.075)),(.024,.021,.017),'chest','bone_dark',sides=5)
        skull(m,points['head'],'head',sc)
    else:
        m.loft([(.92,.17,.105,0,.03),(1.14,.19,.12,0,.02),(1.49,.29,.15,0,0),(1.60,.20,.11,0,-.01)],'chest','green' if knight else 'iron','green_edge' if knight else 'rust',sides=8,origin=(0,0,0)) if knight else m.loft([(1.00,.17,.13,0,.03),(1.27,.27,.15,0,0),(1.58,.30,.15,0,-.01),(1.66,.18,.10,0,-.03)],'chest','iron','rust',sides=8)
        if knight:
            for j in range(4):
                for s in [-1,1]:leaf(m,(s*.09,-.137,1.15+j*.12),.20,.30,'chest')
            # Faceted closed leaf helm, no human face.
            leaf(m,(0,-.165,1.65),.20,.29,'head')
            leaf(m,(0,-.06,1.68),.15,.24,'head',lean=-.05)
            for s in [-1,1]:
                leaf(m,(s*.21,-.03,1.51),.27,.34,'upper_'+('r' if s<0 else 'l'))
                for j in range(2):leaf(m,(s*.14,-.01,1.0-j*.10),.18,.27,'pelvis')
        else:
            # Closed sides/back/top around a genuinely open visor recess.
            m.loft([(1.67,.095,.09,0,-.06),(1.79,.115,.105,0,-.04),(1.89,.09,.08,0,-.02)],'head','iron','rust',sides=8)
            m.panel([(-.075,1.69),(.075,1.69),(.09,1.81),(-.09,1.81)],-.151,.008,'head','void','void')
            for s in [-1,1]:leaf(m,(s*.086,-.16,1.76),.045,.20,'head','iron','rust')
            for j in range(3):leaf(m,(0,-.154,1.23+j*.10),.40-j*.04,.28,'chest','iron','rust')
            for s in [-1,1]:
                for j in range(3):m.stone((s*(.18-j*.02),-.145,1.22+j*.13),(.013,.011,.013),'chest','rust',sides=4)
            tube(m,[(0,.015,1.87),(0,-.01,2.02)],[.047,.03],'head','cord',6)
    for s,side in [(-1,'r'),(1,'l')]:
        upper,fore,hand=(points[k+'_'+side] for k in ['upper','fore','hand'])
        thigh,shin,foot=(points[k+'_'+side] for k in ['thigh','shin','foot'])
        colour='green' if knight else ('iron' if sentinel else 'bone')
        for start,end,bone,r in [(upper,fore,'upper_'+side,.052 if sentinel else .035),(fore,hand,'fore_'+side,.042 if sentinel else .027),(thigh,shin,'thigh_'+side,.062),(shin,foot,'shin_'+side,.045)]:
            m.segment(start,end,[(0,r),(.5,r*.88),(1,r*.7)],bone,colour,sides=6)
        m.stone(hand,(.032,.032,.045),'hand_'+side,colour,sides=6)
        for f in range(3):
            tube(m,[hand+Vector(((f-1)*.021,-.012,-.01)),hand+Vector(((f-1)*.023,-.033,-.06)),hand+Vector(((f-1)*.018,-.026,-.09))],[.009,.008,.004],'hand_'+side,colour,4)
        if explorer and side=='l':
            for i in range(3):tube(m,[shin,foot+Vector((.035*math.sin(i*2),-.03,.025)),foot+Vector((.09*math.sin(i*2),-.13,-.065))],[.020,.016,.006],'foot_'+side,'root_light',5)
        else:
            boot='green' if knight else ('iron' if sentinel else 'leather')
            m.stone(foot+Vector((0,-.055,-.045)),(.065*sc,.13*sc,.055*sc),'foot_'+side,boot,sides=7)
            m.segment(foot+Vector((0,0,-.015)),foot+Vector((0,0,.115)),[(0,.055),(.85,.050),(1,.06)],'foot_'+side,boot,sides=7)
        if knight or sentinel:
            for j in range(2):leaf(m,upper+Vector((s*.045,0,-j*.075)),.23,.21,'upper_'+side,colour,'green_edge' if knight else 'rust')
            leaf(m,shin+Vector((0,-.048,-.06)),.14,.34,'shin_'+side,colour,'green_edge' if knight else 'rust')
            leaf(m,fore+Vector((0,-.043,-.07)),.115,.28,'fore_'+side,colour,'green_edge' if knight else 'rust')
            leaf(m,thigh.lerp(shin,.45)+Vector((0,-.05,0)),.17,.31,'thigh_'+side,colour,'green_edge' if knight else 'rust')
        # Mycelium tracks limb load-bearing length and attaches at both ends.
        if not knight:
            tube(m,[upper+Vector((0,-.035,0)),upper.lerp(fore,.5)+Vector((s*.025,-.033,.025)),fore+Vector((0,-.025,0))],[.012,.009,.008],'upper_'+side,'cord',4)
            tube(m,[fore+Vector((0,-.025,0)),fore.lerp(hand,.5)+Vector((s*.015,-.03,0)),hand+Vector((0,-.025,0))],[.009,.008,.006],'fore_'+side,'cord',4)
    if explorer:
        m.loft([(.67*sc,.23*sc,.15*sc,0,0),(1.11*sc,.205*sc,.145*sc,0,.02),(1.48*sc,.26*sc,.16*sc,0,.01),(1.67*sc,.16*sc,.12*sc,0,-.015)],'chest','cloth','cloth_edge',sides=9,twist=.12)
        # Hood: solid back and framing pieces leave the existing skull visible.
        for s in [-1,1]:tube(m,[P((s*.11,-.06,1.65)),P((s*.12,-.10,1.87)),P((s*.075,-.17,1.96))],[.045,.038,.022],'head','cloth',5)
        m.panel([(-.075*sc,1.94*sc),(.075*sc,1.94*sc),(.115*sc,1.84*sc),(-.115*sc,1.84*sc)],-.07*sc,.08,'head','cloth','cloth_edge')
        m.stone(P((.18,-.13,1.08)),(.09,.045,.09),'pelvis','leather',sides=6)
        for j in range(6):shelf(m,(-.19-(j%2)*.045,.01,1.38-j*.075),.13,.15,'upper_r',j)
    elif not sentinel and not knight:
        tube(m,[(-.22,.025,1.46),(-.25,.03,1.70),(-.19,.02,1.86)],[.08,.095,.035],'chest','root',7)
        for j in range(4):shelf(m,(-.24-(j%2)*.045,.035+(j%2)*.04,1.67-j*.15),[.21,.15,.19,.12][j],[.22,.15,.18,.12][j],'upper_r',j+2)
        for j in range(2):shelf(m,(-.18,.015,1.84-j*.10),.23,.24,'chest',j)
        m.stone((.16,-.10,.99),(.09,.045,.10),'pelvis','leather',sides=6)
    elif sentinel:
        for j in range(4):shelf(m,(.24+j*.015,.015,1.65-j*.12),.17,.18,'upper_l',j)
        shelf(m,(0,-.01,1.98),.14,.14,'head');shelf(m,(.06,.02,2.02),.09,.10,'head',2)
    # Layered ragged travel tails / armoured skirt; intact pointed petal mantle for Knight.
    for i in range(6):
        a=math.tau*i/6; x,y=math.cos(a)*.16,math.sin(a)*.12+.03
        leaf(m,(x,y,.77 if knight else .74*sc),.15,.44 if knight else .32*sc,'pelvis',('plum' if y>0 else 'green') if knight else ('iron' if sentinel else 'cloth'),('petal' if y>0 else 'green_edge') if knight else ('rust' if sentinel else 'cloth_edge'),lean=.10)
    if not knight and not sentinel:
        for j in range(3):
            x=-.16+j*.13
            m.panel([(x-.045,.94*sc),(x+.045,.96*sc),(x+.06,(.57-j*.02)*sc),(x+.015,(.63-j*.025)*sc),(x-.035,(.55+j*.04)*sc)],-.09,.016,'pelvis','plum','cloth_edge')
    if knight:
        centre=Vector((0,-.08,1.80))
        # Five large continuous thick petals, not a ring of tiny mushrooms.
        for i in range(5):
            a=math.tau*i/5;bone='petal'+str(i)
            radial=Vector((math.cos(a),math.sin(a),0)); tangent=Vector((-math.sin(a),math.cos(a),0))
            vertices=[]
            rings=[(.018,.02,0),(.07,.06,.12),(.14,.14,.24),(.19,.23,.34),(.18,.32,.38),(.13,.36,.31)]
            cols=5;rows=len(rings);layer=rows*cols
            for side in [-1,1]:
                for w,r,z in rings:
                    for k in [-1,-.5,0,.5,1]:vertices.append(centre+radial*(r-.02*abs(k))+tangent*(k*w)+Vector((0,0,z+.035*(1-k*k)+side*.005)))
            faces=[]
            for offset in [0,layer]:
                for row in range(rows-1):
                    for col in range(cols-1):
                        j=offset+row*cols+col;faces.append((j,j+1,j+cols+1,j+cols) if not offset else (j+cols,j+cols+1,j+1,j))
            boundary=list(range(cols))+[r*cols+cols-1 for r in range(1,rows)]+list(range(layer-2,layer-cols-1,-1))+[r*cols for r in range(rows-2,0,-1)]
            for j,a0 in enumerate(boundary):
                b0=boundary[(j+1)%len(boundary)];faces.append((a0,b0,b0+layer,a0+layer))
            m.add(vertices,faces,['petal']*((rows-1)*(cols-1)*2)+['petal_edge']*len(boundary),bone)
            for k in [-.55,0,.55]:
                vein=[centre+radial*(r-.02*abs(k))+tangent*(k*w)+Vector((0,0,z+.035*(1-k*k)+.009)) for w,r,z in rings]
                tube(m,vein,[.002,.003,.004,.004,.003,.001],bone,'petal_edge',4)
        for i in range(5):
            x=.065*math.cos(i*math.tau/5);y=-.08+.065*math.sin(i*math.tau/5)
            m.segment((x,y,1.84),(x*1.2,y,2.24),[(0,.006),(1,.003)],'bloom','cord',sides=4)
            m.stone((x*1.2,y,2.24),(.012,.010,.014),'bloom','gill',sides=5)
    # Separate bone-bound equipment objects: later replacement remains possible.
    weapon=Mesh();side='r' if explorer or sentinel or knight else 'l';hp=points['hand_'+side]
    if explorer:
        x,y,z=hp;weapon.segment((x,y,z-.06),(x,y,z+.075),[(0,.015),(1,.015)],'hand_r','leather',sides=6)
        weapon.panel([(x-.035,z-.08),(x+.035,z-.08),(x+.023,z-.38),(x,z-.46)],y-.014,.026,'hand_r','iron','rust')
        weapon.segment((x-.065,y,z-.075),(x+.065,y,z-.075),[(0,.012),(1,.012)],'hand_r','iron',sides=5)
    else:
        x,y,z=hp;top=2.48 if knight else (2.2 if sentinel else 1.84);bottom=.03
        weapon.segment((x,y,bottom),(x,y,top-.18),[(0,.017),(.5,.021),(1,.013)],'hand_'+side,'root_light' if not knight else 'green',sides=6)
        if sentinel:
            weapon.panel([(x,top-.21),(x-.20,top-.16),(x-.27,top-.30),(x-.22,top-.49),(x,top-.38)],y-.015,.03,'hand_r','iron','rust')
            weapon.panel([(x,top),(x-.04,top-.18),(x+.04,top-.18)],y-.01,.022,'hand_r','iron','rust')
            weapon.panel([(x+.01,top-.22),(x+.16,top-.32),(x+.01,top-.31)],y-.01,.023,'hand_r','iron','rust')
        elif knight:leaf(weapon,(x,y,top-.15),.105,.30,'hand_r','green_edge','green')
        else:tube(weapon,[(x,y,1.62),(x+.035,y,1.80),(x+.017,y,1.88)],[.018,.012,.003],'hand_l','root',5)
    weapons.append(finish(weapon,rig,'Spear' if knight else ('Poleaxe' if sentinel else ('Sword' if explorer else 'Staff')),static=True))
    if knight:
        shield=Mesh();hp=points['hand_l'];leaf(shield,(hp.x+.08,hp.y-.13,hp.z+.03),.36,.94,'hand_l','green','green_edge')
        tube(shield,[(hp.x+.08,hp.y-.17,hp.z-.38),(hp.x+.08,hp.y-.19,hp.z),(hp.x+.08,hp.y-.17,hp.z+.45)],[.011,.015,.005],'hand_l','green_edge',5)
        for j in range(4):
            z=hp.z-.23+j*.15
            for s in [-1,1]:tube(shield,[(hp.x+.08,hp.y-.195,z),(hp.x+.08+s*.10,hp.y-.18,z+.09),(hp.x+.08+s*.145,hp.y-.16,z+.14)],[.003,.003,.001],'hand_l','green_edge',4)
        weapons.append(finish(shield,rig,'LeafShield',static=True))
    body=finish(m,rig,'Body')
    extra=['guard','thrust','bloom','stagger'] if knight else (['brace','sweep'] if sentinel else (['spore_puff'] if explorer else ['rise']))
    return rig,[body]+weapons,points,parents,extra


def brute():
    points={'root':(0,0,0),'pelvis':(0,.24,.61),'chest':(0,-.02,.90),'head':(0,-.28,1.12)}
    parents={'root':None,'pelvis':'root','chest':'pelvis','head':'chest'}
    for s,side in [(-1,'r'),(1,'l')]:
        for part,p,parent in [('upper',(s*.43,-.04,1.09),'chest'),('fore',(s*.67,-.15,.66),'upper_'+side),('hand',(s*.74,-.37,.18),'fore_'+side),('thigh',(s*.28,.30,.61),'pelvis'),('shin',(s*.38,.25,.33),'thigh_'+side),('foot',(s*.41,.13,.10),'shin_'+side)]:points[part+'_'+side]=p;parents[part+'_'+side]=parent
    points={n:Vector(p) for n,p in points.items()};rig=armature([(n,tuple(p),parents[n]) for n,p in points.items()]);m=Mesh()
    m.stone((0,.10,.84),(.46,.35,.35),'chest','root','root_light',sides=9)
    m.stone((0,-.26,1.08),(.23,.19,.23),'head','root',sides=8)
    m.panel([(-.14,1.07),(.14,1.07),(.09,.93),(-.07,.91)],-.452,.012,'head','void','root')
    for i in range(5):m.segment((-.11+i*.052,-.463,1.07),(-.10+i*.050,-.47,1.00),[(0,.014),(1,.001)],'head','cord',sides=4)
    for i in range(5):m.stone((-.12+i*.055,-.42,1.21+(i%2)*.035),(.027,.025,.027),'head','root_light',sides=5)
    # Interlocking bark masses and recessed split-wood brows break the boulder head.
    for s in [-1,1]:
        tube(m,[(s*.19,-.28,1.23),(s*.12,-.46,1.27),(s*.025,-.48,1.17)],[.065,.048,.012],'head','root',6)
        tube(m,[(s*.17,-.28,1.06),(s*.20,-.44,.94),(s*.05,-.46,.91)],[.055,.042,.010],'head','root_light',6)
        for i in range(3):
            tube(m,[(s*(.07+i*.12),.26,1.02),(s*(.12+i*.11),-.03,1.15-i*.035),(s*(.10+i*.10),-.28,.82-i*.05),(s*.10,-.22,.64)],[.055,.062,.045,.012],'chest','root' if i%2 else 'root_light',6)
    for s,side in [(-1,'r'),(1,'l')]:
        thick=1.35 if side=='r' else .74
        for a,b,bone,r in [('upper','fore','upper_',.16*thick),('fore','hand','fore_',.13*thick),('thigh','shin','thigh_',.15),('shin','foot','shin_',.11)]:
            p,q=points[a+'_'+side],points[b+'_'+side]
            m.segment(p,q,[(0,r),(.3,r*1.08),(1,r*.72)],bone+side,'root','root_light',sides=7)
            tube(m,[p+Vector((s*.03,-r*.8,0)),p.lerp(q,.5)+Vector((s*.05,-r,0)),q+Vector((0,-r*.8,0))],[.020,.018,.011],bone+side,'cord',5)
            for i in [-1,1]:
                tube(m,[p+Vector((i*r*.6,-r*.35,0)),p.lerp(q,.45)+Vector((i*r*.8,-r*.75,0)),q+Vector((i*r*.4,-r*.4,0))],[r*.26,r*.31,r*.13],bone+side,'root',5)
        m.stone(points['hand_'+side],(.16*thick,.16,.13),'hand_'+side,'root_light',sides=7)
        m.stone(points['foot_'+side],(.15,.18,.095),'foot_'+side,'root',sides=7)
        for j in range(3):
            p=points['hand_'+side]+Vector(((j-1)*.11,-.07,0))
            m.stone(p,(.055,.09,.065),'hand_'+side,'root' if side=='l' else 'iron',sides=5)
        tube(m,[(s*.23,.20,1.08),(s*.43,.20,1.47),(s*.28,-.02,1.52),(s*.11,-.12,1.40)],[.13,.11,.060,.008],'chest','root',7)
        for j in range(3):shelf(m,(s*.40,.01,1.12-j*.09),.14,.15,'upper_'+side,j)
    return rig,[finish(m,rig,'Body')],points,parents,['wind_up','slam','recover']


def fairy():
    points={'root':Vector((0,0,0)),'husk':Vector((0,0,.31)),'pearl':Vector((0,0,.27)),'mantle':Vector((-.05,0,.30)),'thread':Vector((0,0,.18))}
    parents={'root':None,'husk':'root','pearl':'husk','mantle':'husk','thread':'husk'}
    rig=armature([(n,tuple(p),parents[n]) for n,p in points.items()]);m=Mesh()
    for i in range(5):
        a=math.tau*i/5
        controls=[Vector((.035*math.cos(a),.035*math.sin(a),.17)),Vector(((.18+.025*math.sin(i))*math.cos(a),.13*math.sin(a),.27)),Vector((.055*math.cos(a),.04*math.sin(a),.43)),Vector((-.015,0,.48))]
        curve=[]
        for j in range(8):
            t=j/7;curve.append(controls[0]*(1-t)**3+controls[1]*3*t*(1-t)**2+controls[2]*3*t*t*(1-t)+controls[3]*t**3)
        tube(m,curve,[.0025,.003,.004,.004,.003,.003,.002,.0015],'husk','cord',4)
    m.stone((0,-.012,.29),(.048,.046,.052),'pearl','pearl',sides=10)
    for i in range(3):
        a=i*1.6
        tube(m,[(.025*math.cos(a),.02,.18),(.07*math.cos(a),-.015,.10),(.085*math.cos(a),-.01,.015)],[.003,.002,.0008],'thread','cord',4)
    # Ragged perforated membrane panels, each a closed thin patch. The lattice
    # provides a continuous support; real holes require no alpha or sorting.
    for j in range(2):
        rows,cols=7,5
        def P(r,c,offset=0):
            u,v=c/(cols-1),r/(rows-1)
            width=.085+.06*math.sin(v*math.pi)
            return Vector((-.155+u*width-j*.015+.008*math.sin(r*.9+c*1.3),-.055+math.sin(v*math.pi)*.025+j*.025+offset+.008*math.sin(r*.6+c*1.6),.19+v*.22-.05*u+.012*math.sin(r*1.7+c*.7)))
        for r in range(rows-1):
            for c in range(cols-1):
                if (r,c) in ([(1,1),(3,2),(4,0)] if j==0 else [(2,1),(4,2)]):continue
                p=[P(r,c),P(r,c+1),P(r+1,c+1),P(r+1,c)]
                vs=p+[v+Vector((0,.002,0)) for v in p]
                m.add(vs,[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],'membrane','mantle')
        for c in [0,2,4]:tube(m,[P(r,c,-.002) for r in range(rows)],[.0015]*rows,'mantle','cord',4)
    shelf(m,(-.015,0,.47),.04,.035,'husk');shelf(m,(-.10,0,.30),.025,.03,'husk',1)
    return rig,[finish(m,rig,'Body')],points,parents,[]


def motion(rig,kind,pose,t):
    hunch=12 if kind=='shelfbound' else (16 if kind=='fallen-explorer' else 0)
    for b in rig.pose.bones:
        b.matrix_basis=Matrix.Identity(4);b.rotation_mode='QUATERNION'
    def R(name,x=0,y=0,z=0):
        if name in rig.pose.bones:
            if name=='chest':x+=hunch
            if name=='head' and hunch:x-=8
            bone=rig.pose.bones[name];basis=bone.bone.matrix_local.to_3x3()
            world=Euler(tuple(math.radians(v) for v in (x,y,z)),'XYZ').to_matrix()
            bone.rotation_quaternion=(basis.inverted()@world@basis).to_quaternion()
    def L(name,x=0,y=0,z=0):
        bone=rig.pose.bones[name]
        bone.location=bone.bone.matrix_local.to_3x3().inverted()@Vector((x,y,z))
    wave=math.sin(t*math.tau); hit=math.sin(t*math.pi)**2
    if kind=='fairy-light':
        L('husk',.012*wave,0,.012*(1-math.cos(t*math.tau)))
        R('mantle',0,12*wave,8*wave);R('thread',8*wave,0,10*wave)
        if pose=='drift':R('husk',4*wave,0,12*wave)
        if pose=='flee':R('husk',0,0,-35*hit);L('husk',.08*hit,.06*hit,.09*hit)
        if pose=='vanish':rig.pose.bones['husk'].scale=(max(.002,1-t),)*3
        return
    isbrute=kind=='root-brute';knight=kind=='flower-knight'
    if kind in ['shelfbound','fallen-explorer']:
        R('chest');R('head')
    if pose in ['idle','brace','guard','wind_up']:
        R('chest',1.1*wave,0,.6*wave);R('head',-.7*wave,0,.7*wave)
        if pose=='brace':R('upper_r',-28,0,8);R('fore_r',-32);R('chest',8)
        if pose=='guard':R('upper_l',-35,0,-9);R('fore_l',-32);R('upper_r',-12)
        if pose=='wind_up':R('upper_r',50);R('fore_r',-30);R('chest',-5)
    elif pose in ['walk','run']:
        pace=18 if pose=='walk' else 30
        R('chest',3 if not isbrute else 5,0,2*wave)
        for s,side in [(-1,'r'),(1,'l')]:
            phase=wave*s;R('thigh_'+side,phase*pace);R('shin_'+side,-max(0,phase)*pace*.85)
            R('foot_'+side,-phase*pace*.2);R('upper_'+side,-phase*pace*.40);R('fore_'+side,-8)
    elif pose in ['fall','rise']:
        u=t if pose=='fall' else 1-t;u=u*u*(3-2*u)
        R('root',82*u,0,35*u if kind=='hollow-sentinel' else 0);L('root',0,.55*u,0)
        R('chest',14*u);R('head',-12*u)
        for side in ['r','l']:R('thigh_'+side,-22*u);R('shin_'+side,-32*u);R('upper_'+side,-16*u,0,(12 if side=='r' else -12)*u)
        if kind=='hollow-sentinel':R('hand_r',0,32*u,0)
    elif pose in ['hurt','stagger']:
        R('chest',-8*hit,0,5*hit);R('head',8*hit);R('upper_l',-12*hit)
    elif pose=='spore_puff':
        R('chest',-9*hit);R('head',13*hit);R('upper_r',-10*hit,0,8*hit)
    elif pose=='bloom':
        for i in range(5):R('petal'+str(i),7*hit*math.sin(math.tau*i/5),-7*hit*math.cos(math.tau*i/5),0)
        R('head',-5*hit);R('upper_l',-16*hit)
    elif pose=='thrust':
        R('upper_r',-52*hit);R('fore_r',-22*hit);R('chest',8*hit,0,5*hit);R('upper_l',-16)
    elif pose=='sweep':
        R('upper_r',-22*hit,0,35*math.sin(math.tau*t)*math.sin(math.pi*t));R('chest',0,0,18*math.sin(math.tau*t)*math.sin(math.pi*t))
    elif pose in ['slam','recover']:
        u=t if pose=='slam' else 1-t;u=u*u*(3-2*u)
        R('upper_r',50*(1-u)-24*u);R('fore_r',-30*(1-u));R('chest',-5+15*u)
    else: # attack: a readable wind-up/contact/return, no geometry translation.
        side='l' if kind=='shelfbound' else 'r'
        wind=math.sin(math.pi*min(t/.4,1)) if t<.4 else 0
        strike=math.sin(math.pi*(t-.4)/.6) if t>=.4 else 0
        R('upper_'+side,28*wind-(30 if isbrute else 38)*strike);R('fore_'+side,-15*strike);R('chest',6*strike,0,0 if isbrute else 5*wind)


def fit_and_bounds(rig,objects,kind):
    clips={}
    for action in list(bpy.data.actions):
        count=round(action.frame_range[1]);lows=[];highs=[];samples=[]
        for frame in range(count+1):
            activate(rig,action,frame)
            rig.location=(0,0,0)
            bpy.context.view_layer.update()
            pts=points_for(objects)
            lo=Vector(tuple(min(p[i] for p in pts) for i in range(3)));hi=Vector(tuple(max(p[i] for p in pts) for i in range(3)))
            shift=Vector((0,0,0 if kind=='fairy-light' else .008-lo.z))
            # Internal presentation registration keeps the outer actor floor fixed.
            # Fit reach to its declared tile, including weapons, never shrink a body.
            half=1.58 if kind=='flower-knight' else .98
            for axis in (0,1):
                if action.name in ['fall','rise']:
                    shift[axis]=-(lo[axis]+hi[axis])*.5
                elif lo[axis]<-half or hi[axis]>half:
                    lower,upper=-half-lo[axis],half-hi[axis]
                    shift[axis]=max(lower,min(upper,0)) if lower<=upper else (lower+upper)*.5
            rig.location=shift
            rig.keyframe_insert('location',frame=frame)
            lows.append(lo+shift);highs.append(hi+shift)
            if frame in [0,count//2,count]:samples.append({'frame':frame,'low':list(lo+shift),'high':list(hi+shift)})
        clips[action.name]={'frames':count,'fps':24,'low':[min(p[i] for p in lows) for i in range(3)],'high':[max(p[i] for p in highs) for i in range(3)],'samples':samples}
        rig.location=(0,0,0)
    return clips


def build_creature(ident,fn,work):
    clean();rig,objects,points,parents,extras=fn()
    # Honour the accepted metric body proportions, excluding held equipment.
    target={'shelfbound':1.95,'fallen-explorer':1.65,'root-brute':1.55,'hollow-sentinel':2.05,'flower-knight':2.25,'fairy-light':.50}[ident]
    body_points=[v.co for v in objects[0].data.vertices]
    factor=target/(max(p.z for p in body_points)-min(p.z for p in body_points))
    for obj in objects:
        for vertex in obj.data.vertices:vertex.co*=factor
        for item in obj.data.uv_layers.active.data:item.uv*=factor
    bpy.context.view_layer.objects.active=rig;bpy.ops.object.mode_set(mode='EDIT')
    for bone in rig.data.edit_bones:bone.head*=factor;bone.tail*=factor
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.scene.render.fps=24
    frames={'idle':48,'attack':18,'hurt':12,'fall':24,'walk':24,'run':16}
    if ident=='fairy-light':frames={'idle':48,'drift':48,'flee':24,'vanish':24}
    frames.update({p:(36 if p in ['brace','guard','wind_up'] else 24) for p in extras})
    for pose,count in frames.items():
        action=bpy.data.actions.new(pose);action.use_fake_user=True;rig.animation_data.action=action
        for frame in range(count+1):
            motion(rig,ident,pose,frame/count)
            for b in rig.pose.bones:
                for prop in ['location','rotation_quaternion','scale']:b.keyframe_insert(prop,frame=frame,group=b.name)
    bounds=fit_and_bounds(rig,objects,ident)
    for action in bpy.data.actions:
        for slot in action.slots:
            for layer in action.layers:
                for strip in layer.strips:
                    bag=strip.channelbag(slot)
                    if bag:
                        for curve in bag.fcurves:
                            for key in curve.keyframe_points:key.interpolation='LINEAR'
    activate(rig,bpy.data.actions['idle'],0)
    triangles=0;draws=0
    for obj in objects:
        obj.data.calc_loop_triangles();triangles+=len(obj.data.loop_triangles);draws+=len(obj.data.materials)
    limit=6000 if ident=='flower-knight' else (4000 if ident in ['root-brute','hollow-sentinel'] else 3000)
    assert triangles<=limit,(ident,triangles,limit)
    assert draws<=4,(ident,draws)
    assert len(rig.data.bones)<=40
    bpy.ops.wm.save_as_mainfile(filepath=str(work/'masters'/(ident+'.blend')))
    bpy.ops.object.select_all(action='DESELECT');rig.select_set(True)
    for obj in objects:obj.select_set(True)
    path=ART/(ident+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_materials='EXPORT',export_animations=True,export_animation_mode='ACTIONS',export_frame_range=False,export_anim_slide_to_zero=True,export_force_sampling=True,export_optimize_animation_size=False,export_rest_position_armature=True,export_vertex_color='ACTIVE',export_cameras=False,export_lights=False)
    poses={}
    for pose,b in bounds.items():
        lo,hi=b['low'],b['high'];poses[pose]=[lo[0],lo[2],-hi[1],hi[0]-lo[0],hi[2]-lo[2],hi[1]-lo[1]]
    return {'id':ident,'model':'res://art/enemies/hollows-grove-v1/'+ident+'.glb','triangles':triangles,'skinned_draws':draws,'bones':len(rig.data.bones),'clips':bounds,'pose_bounds':poses,'height':poses['idle'][1]+poses['idle'][4],'approved_body_height_m':target,'forward':'+Z','clip_fps':24,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'equipment':[o.name for o in objects[1:]],'skin_joins':[{'a':p,'b':n} for n,p in parents.items() if p and p!='root'],'budget_triangles':limit,'ambient':ident=='fairy-light','footprint_m':3.2 if ident=='flower-knight' else 2.0}


def remains(ident,work):
    clean();rig=armature([('root',(0,0,0),None)]);m=Mesh()
    if ident=='seated-husk':
        m.stone((0,.06,.30),(.17,.13,.20),'root','cloth',sides=8)
        skull(m,(0,-.02,.61),'root')
        for s in [-1,1]:
            tube(m,[(s*.10,0,.30),(s*.22,-.12,.17),(s*.23,-.38,.065)],[.055,.045,.025],'root','cloth',6)
            tube(m,[(s*.13,.02,.46),(s*.21,-.03,.29),(s*.15,-.17,.24)],[.035,.026,.020],'root','bone',5)
        for i in range(5):tube(m,[(-.20+i*.10,.11,.02),(-.16+i*.08,.07,.32),(-.11+i*.055,.05,.60)],[.025,.018,.004],'root','root',5)
        shelf(m,(.12,.05,.43),.12,.13,'root');shelf(m,(.08,.02,.56),.10,.09,'root')
    elif ident=='cloak-helmet-mound':
        m.stone((0,0,.10),(.33,.24,.10),'root','cloth','cloth_edge',sides=9)
        m.stone((.04,-.06,.23),(.12,.105,.13),'root','iron','rust',sides=8)
        m.panel([(-.045,.22),(.12,.22),(.11,.17),(-.025,.17)],-.162,.012,'root','void','iron')
        for i in range(3):tube(m,[(-.27+i*.10,-.16,.03),(-.16+i*.09,.08,.16),(.04+i*.08,.16,.015)],[.014,.02,.006],'root','root_light',5)
        shelf(m,(-.15,.02,.20),.10,.10,'root')
    else:
        tube(m,[(0,.20,.018),(0,0,.05),(0,-.23,.04)],[.025,.023,.018],'root','bone_dark',6)
        for j in range(5):
            y=-.15+j*.073
            for s in [-1,1]:tube(m,[(0,y,.045),(s*.12,y,.19),(s*.19,y-.02,.10),(s*.17,y-.04,.015)],[.010,.014,.012,.005],'root','bone',5)
        m.stone((0,.03,.022),(.26,.30,.021),'root','root',sides=8)
        shelf(m,(.16,.10,.055),.07,.08,'root')
    obj=finish(m,rig,'Remains',static=True)
    # Bake the anonymous static pose; no armature is shipped in dressing.
    bpy.context.view_layer.objects.active=obj
    bpy.ops.object.modifier_apply(modifier=obj.modifiers[0].name)
    obj.parent=None
    obj.data.calc_loop_triangles();tris=len(obj.data.loop_triangles)
    points=[v.co for v in obj.data.vertices];low=[min(v[i] for v in points) for i in range(3)];high=[max(v[i] for v in points) for i in range(3)]
    bpy.ops.wm.save_as_mainfile(filepath=str(work/'masters'/(ident+'.blend')))
    bpy.ops.object.select_all(action='DESELECT');obj.select_set(True)
    path=DRESS/(ident+'.glb');bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_materials='EXPORT',export_animations=False,export_vertex_color='ACTIVE',export_cameras=False,export_lights=False)
    return {'id':ident,'model':'res://art/dressing/hollows-remains-v1/'+ident+'.glb','triangles':tris,'draws':1,'bounds':[low[0],low[2],-high[1],high[0]-low[0],high[2]-low[2],high[1]-low[1]],'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'mount':'floor y=0, +Z front; room edge/wall','searchable':False}


def main():
    parser=argparse.ArgumentParser();parser.add_argument('--workspace',type=Path,default=ROOT)
    args=parser.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
    work=args.workspace/'build/local-hollows-grove-v1';(work/'masters').mkdir(parents=True,exist_ok=True)
    ART.mkdir(parents=True,exist_ok=True);DRESS.mkdir(parents=True,exist_ok=True);(work/'.gdignore').write_text('')
    bpy.context.preferences.filepaths.file_preview_type='NONE'
    for kind in range(3):
        mat=bpy.data.materials.new(['Organic','Fungus','Worn'][kind]);mat.use_nodes=True
        col=mat.node_tree.nodes.new('ShaderNodeVertexColor');col.layer_name='Col'
        mat.node_tree.links.new(col.outputs['Color'],mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color']);MATS[kind]=mat
    rows=[]
    for ident in ['shelfbound','fallen-explorer','root-brute','hollow-sentinel','flower-knight','fairy-light']:
        rows.append(build_creature(ident,brute if ident=='root-brute' else (fairy if ident=='fairy-light' else lambda:humanoid(ident)),work))
    props=[remains(ident,work) for ident in ['seated-husk','cloak-helmet-mound','buried-ribs']]
    base={'issue':320,'approved':'Owner approved six turnaround proportions in chat: Yes, these proportions are great (2026-11-29).','source':'Original authored geometry/clips from accepted #306 plates and #320 turnarounds; existing Mesh/armature/export helpers only. No private bodies, external anatomy, animation or third-party mesh.','masters':'build/local-hollows-grove-v1/masters','live_bindings_changed':False,'builder_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
    (ART/'catalog.json').write_text(json.dumps({**base,'assets':rows},indent=2)+'\n')
    (DRESS/'catalog.json').write_text(json.dumps({**base,'assets':props},indent=2)+'\n')
    print('HOLLOWS MODELS',[(a['id'],a['triangles'],a['skinned_draws']) for a in rows],[(a['id'],a['triangles']) for a in props])


if __name__=='__main__':main()
