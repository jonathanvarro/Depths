"""#317 Jail fittings on the retained physical-UV mesh/export helpers."""
import argparse, hashlib, importlib.util, json, math, sys
from pathlib import Path
import bpy
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[2];sys.dont_write_bytecode=True
spec=importlib.util.spec_from_file_location('jail_worked',ROOT/'tools/mine_polish/build_models.py')
P=importlib.util.module_from_spec(spec);spec.loader.exec_module(P);G=P.G
parser=argparse.ArgumentParser();parser.add_argument('--workspace',type=Path,required=True)
args=parser.parse_args(sys.argv[sys.argv.index('--')+1:])
ART=ROOT/'art/props/jail-production-v1';ART.mkdir(parents=True,exist_ok=True)
WORK=args.workspace/'build/local-jail-production-v1';WORK.mkdir(parents=True,exist_ok=True);(WORK/'.gdignore').write_text('')
P.MASTERS=WORK/'masters';P.MASTERS.mkdir(exist_ok=True)
for key,colour in {'cloth_straw':'7b7053','cloth_dirty':'686552','cloth_paper':'9b9279','cloth_ink':'333c37',
                   'cloth_rag':'555c58','iron_jail':'3b4546','iron_worn':'697170'}.items():
    G.COLOURS[key]=colour;mat=bpy.data.materials.new(key)
    mat.diffuse_color=(*(int(colour[i:i+2],16)/255 for i in (0,2,4)),1);G.MATERIALS[key]=mat

def box(name,at,size,mat='iron_jail'):return P.box(name,at,size,mat)
def beam(name,a,b,w=.04,d=.04,mat='iron_jail',seed=0):return P.beam(name,a,b,w,d,mat,seed)
def rod(name,pts,r=.012,mat='iron_jail',sides=6):return P.rod(name,pts,r,mat,sides)

def ring(name,at,rx,rz,thick=.009,plane='XZ',arc=math.tau):
    vertices=[];sides=12
    rows=sides if arc==math.tau else sides+1
    for i in range(rows):
        a=i*arc/sides
        for j in range(4):
            b=j*math.tau/4;u=(rx+thick*math.cos(b))*math.cos(a);v=(rz+thick*math.cos(b))*math.sin(a);depth=thick*math.sin(b)
            vertices.append(Vector(at)+Vector((u,depth,v) if plane=='XZ' else (depth,u,v)))
    faces=[]
    for i in range(sides):
        for j in range(4):faces.append((i*4+j,((i+1)%rows)*4+j,((i+1)%rows)*4+(j+1)%4,i*4+(j+1)%4))
    if rows>sides:faces += [(3,2,1,0),tuple(range(sides*4,sides*4+4))]
    return G.mesh_object(name,vertices,[tuple(reversed(f)) for f in faces],'iron_worn')

def chain(x,y,bottom,top):
    count=max(2,round((top-bottom)/.085))
    for i in range(count+1):ring('Interlocked chain',(x,y,bottom+(top-bottom)*i/count),.025,.047,.008,'XZ' if i%2 else 'YZ')

def door(state):
    for s in [-1,1]:
        box('Recessed iron jamb',(s*.92,0,1.12),(.14,.18,2.24))
        for z in [.17,.93,1.85]:P.lump('Hammered jamb rivet',(s*.92,-.104,z),(.018,.01,.018),'iron_worn',3)
    box('Iron lintel',(0,0,2.19),(1.98,.19,.17))
    before=set(bpy.context.scene.objects)
    for i in range(10):
        x=-.78+i*.168
        if state=='broken' and -.62<x<.62:continue
        beam('Cell grille vertical',(x,0,.05),(x,0,2.10),.036,.042,'iron_jail',i)
    for z in [.22,1.06,1.93]:
        if state=='broken':
            for s in [-1,1]:rod('Bent severed crossbar',[(s*.83,0,z),(s*.72,-.035,z),(s*.67,-.15,z-.12)],.022)
        else:box('Cell grille horizontal',(0,0,z),(1.64,.055,.055))
    if state!='broken':
        box('Lock escutcheon',(.61,-.055,1.04),(.19,.075,.26))
        box('Keyhole recess',(.61,-.096,1.05),(.018,.004,.053),'soot')
        rod('Latch handle',[(.55,-.11,.97),(.68,-.11,.97)],.013,'iron_worn')
    if state=='open':
        angle=math.pi*.49;pivot=Vector((-.84,0,0))
        for obj in set(bpy.context.scene.objects)-before:
            for v in obj.data.vertices:
                at=obj.matrix_world@v.co;delta=at-pivot
                at=pivot+Vector((delta.x*math.cos(angle)-delta.y*math.sin(angle),delta.x*math.sin(angle)+delta.y*math.cos(angle),delta.z))
                v.co=obj.matrix_world.inverted()@at

def shackles(opened=False):
    for s in [-1,1]:
        x=s*.23;box('Wall anchor plate',(x,.045,1.45),(.12,.025,.17))
        for z in [1.40,1.50]:P.lump('Driven anchor stud',(x,.022,z),(.015,.009,.015),'iron_worn',3)
        chain(x,0,.78,1.41)
        ring('Wrist cuff',(x,-.014,.73),.074,.07,.014,arc=math.pi*1.25 if opened else math.tau)

def ledger(at=(0,0,.75)):
    x,y,z=at
    box('Ledger leather cover',(x,y,z),(.37,.28,.035),'leather')
    for side in [-1,1]:
        pts=[(x+side*.012,y-.115,z+.026),(x+side*.17,y-.12,z+.016),
             (x+side*.17,y+.115,z+.017),(x+side*.012,y+.11,z+.028)]
        G.mesh_object('Thick ledger leaves',pts,[(0,1,2,3),(3,2,1,0)],'cloth_paper')
        for row in range(5):rod('Untranslated ledger rule',[(x+side*.035,y-.075+row*.035,z+.030),(x+side*.14,y-.075+row*.035,z+.022)],.002,'cloth_ink',4)

def desk(with_keys):
    for x in [-.45,.45]:
        for y in [-.18,.18]:beam('Warden desk leg',(x,y,0),(x,y,.66),.065,.065,'wood_grey',4)
    for i in range(4):beam('Warden desk top',(-.53,-.18+i*.12,.69),(.53,-.18+i*.12,.69),.11,.05,'wood_grey',i)
    ledger((-.17,0,.72))
    box('Ink pot',(.34,.07,.76),(.07,.07,.09),'soot')
    beam('Charcoal pencil',(.20,.10,.73),(.26,-.09,.73),.008,.008,'wood_dark',2)
    if with_keys:
        # Ring lies horizontally on the desk. Its removal follows the live key puzzle.
        before=set(bpy.context.scene.objects)
        key_ring=ring('Jailer key ring',(.28,-.085,0),.070,.070,.012)
        key_ring.data.materials[0]=G.MATERIALS['silver_edge']
        for i in range(3):
            x=.20+i*.065;rod('Key bow',[(x,-.08,0),(x,-.08,.08),(x+.025,-.08,.105),(x+.045,-.08,.08),(x+.045,-.08,0)],.011,'silver_edge')
            box('Key bit',(x+.02,-.075,-.012),(.060,.020,.030),'silver_edge')
        # Rotate the complete ring/key set flat, preserving all metal detail.
        for obj in set(bpy.context.scene.objects)-before:
            for v in obj.data.vertices:
                world=obj.matrix_world@v.co
                v.co=obj.matrix_world.inverted()@Vector((world.x,world.z-.08,.752-world.y*.15))

def straw():
    box('Soiled pallet backing',(0,0,.025),(.90,.40,.045),'cloth_dirty')
    for i in range(48):
        x=-.42+(i%12)*.075;y=-.17+(i//12)*.11
        beam('Bent dry straw',(x,y,.054),(x+.10*math.sin(i*2.3),y+.13*math.cos(i*1.7),.060),.007,.005,'cloth_straw',i)
    box('Frayed sleeping rag',(-.24,0,.072),(.32,.34,.035),'cloth_rag')

def belongings():
    P.lump('Abandoned tied bundle',(-.17,0,.13),(.27,.18,.13),'cloth_rag',4)
    for x in [-.29,-.10]:rod('Bundle cord',[(x,-.17,.08),(x,-.13,.24),(x,.12,.23),(x,.17,.08)],.008,'cloth_straw')
    for x in [.13,.27]:
        box('Worn empty shoe',(x,-.045,.04),(.10,.27,.07),'leather')
        box('Collapsed boot shaft',(x,.03,.12),(.10,.12,.13),'leather')
    box('Unmarked wooden token',(.04,.14,.014),(.07,.08,.022),'wood')

def store():
    for x in [-.48,.48]:beam('Storage upright',(x,0,0),(x,0,1.30),.055,.055,'wood_dark',3)
    for z in [.20,.65,1.12]:
        box('Confiscated storage shelf',(0,0,z),(1.0,.35,.045),'wood_grey')
        for i in range(3):box('Wrapped confiscated parcel',(-.33+i*.31,0,z+.11),(.26,.27,.16),'cloth_dirty' if i%2 else 'leather')
    chain(.40,-.20,.20,1.27)

def jammed():
    door('broken')
    for i in range(9):
        P.lump('Fallen cell masonry',(-.54+(i%3)*.52,.12+(i//3)*.12,.13+(i//3)*.28),(.34,.25,.21),'stone',i)
    beam('Dislodged iron bar',(-.60,-.12,.06),(.61,-.03,.85),.045,.04,'rust',3)

builds=[('cell-closed',lambda:door('closed')),('cell-open',lambda:door('open')),('cell-broken',lambda:door('broken')),
        ('shackles-closed',lambda:shackles(False)),('shackles-open',lambda:shackles(True)),
        ('warden-desk-keys',lambda:desk(True)),('warden-desk-empty',lambda:desk(False)),
        ('straw-pallet',straw),('belongings',belongings),('confiscated-store',store),('cell-jammed',jammed)]
assets=[]
for ident,build in builds:
    row=P.export(ident,build,ART);lo,hi=row.pop('min'),row.pop('max')
    row['min']=[lo[0],lo[2],-hi[1]];row['max']=[hi[0],hi[2],-lo[1]];assets.append(row)
    assert row['triangles']<6000,(ident,row['triangles'])
(ART/'catalog.json').write_text(json.dumps({'issue':317,'assets':assets,'source':'Original static geometry using retained physical-UV worked-prop helpers; existing CC0 bones/stairs are referenced separately.',
    'masters':'build/local-jail-production-v1/masters','builder_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()},indent=2)+'\n')
print('JAIL_MODELS',[(a['id'],a['triangles']) for a in assets])
