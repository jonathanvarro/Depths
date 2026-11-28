"""#315: solid Fortress fittings and occupied-wall props. Blender background.

Reuses the original physical-UV worked-prop exporter; separate editable masters.
No new downloads, private anatomy or character animation.
"""
import argparse
import hashlib
import importlib.util
import json
import math
from pathlib import Path
import sys
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location('fortress_worked', ROOT/'tools/mine_polish/build_models.py')
P = importlib.util.module_from_spec(spec); spec.loader.exec_module(P); G = P.G
parser = argparse.ArgumentParser(); parser.add_argument('--workspace', type=Path, required=True)
args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
ART = ROOT/'art/props/fortress-production-v1'
WORK = args.workspace/'build/local-fortress-production-v1'
ART.mkdir(parents=True, exist_ok=True)
P.MASTERS = WORK/'masters'; P.MASTERS.mkdir(parents=True, exist_ok=True)
(WORK/'.gdignore').write_text('')
for key, colour in {'cloth_red':'653b32','cloth_faded':'856047','cloth_straw':'85795b',
                    'stone_hold':'5f6258','stone_wet':'3b4c48','stone_water':'243d3a',
                    'cloth_bone':'aaa084','cloth_soot':'25251f','ember':'c97731'}.items():
    G.COLOURS[key] = colour
    mat = bpy.data.materials.new(key)
    mat.diffuse_color = (*(int(colour[i:i+2],16)/255 for i in (0,2,4)),1)
    G.MATERIALS[key] = mat
old_group = P.group_for
P.group_for = lambda material: 'Ember' if material=='ember' else old_group(material)

def box(name,at,size,mat='wood_grey'): return P.box(name,at,size,mat)
def beam(name,a,b,w=.06,d=.06,mat='wood_grey',seed=0): return P.beam(name,a,b,w,d,mat,seed)
def rod(name,pts,r=.014,mat='iron',sides=7): return P.rod(name,pts,r,mat,sides)

def rivet(x,y,z):
    P.lump('Hand hammered rivet',(x,y,z),(.016,.010,.016),'iron_edge',int(x*100+z*77))

def frame(grand=False):
    for s in [-1,1]:
        beam('Hewn jamb',(s*.91,0,0),(s*.91,0,2.22),.16,.22,'wood_dark',s+8)
        for z in [.18,1.03,1.95]:
            box('Iron collar',(s*.91,-.004,z),(.177,.241,.07),'iron')
            rivet(s*.91,-.13,z)
    beam('Worn lintel',(-.99,0,2.22),(.99,0,2.22),.19,.24,'wood',27)
    if grand:
        box('King crest plate',(0,-.145,2.19),(.36,.026,.28),'iron')
        for x in [-.12,0,.12]:
            beam('Three tooth crown',(x,-.17,2.13),(x,-.17,2.30 if x==0 else 2.25),.025,.024,'gold_dark',30)
        for s in [-1,1]:
            # Ragged side pennants leave the whole walking aperture clear.
            G.mesh_object('Throne pennant',[(s*.78,.14,2.10),(s*.98,.14,2.10),(s*.98,.14,1.27),
                (s*.89,.14,1.36),(s*.78,.14,1.24)],[(0,1,2,3,4),(4,3,2,1,0)],'cloth_red')

def door(opened=False):
    frame()
    for s in [-1,1]:
        before=set(bpy.context.scene.objects)
        for i in range(5):
            x=s*(.08+i*.158)
            box('Uneven door plank',(x,-.025,1.05),(.153,.085,1.99),'wood' if i%2 else 'wood_grey')
        for z in [.35,1.00,1.76]:
            box('Riveted hinge strap',(s*.40,-.08,z),(.72,.028,.07),'iron')
            for x in [.13,.64]: rivet(s*x,-.10,z)
        rod('Door pull',[(s*.12,-.09,.90),(s*.12,-.15,.94),(s*.12,-.15,1.06),(s*.12,-.09,1.10)],.018)
        if opened:
            pivot=Vector((s*.80,0,0)); angle=-s*math.pi*.48
            for obj in set(bpy.context.scene.objects)-before:
                # Bake the hinge into each named piece for the editable master.
                for v in obj.data.vertices:
                    world=obj.matrix_world@v.co; delta=world-pivot
                    world=pivot+Vector((delta.x*math.cos(angle)-delta.y*math.sin(angle),
                        delta.x*math.sin(angle)+delta.y*math.cos(angle),delta.z))
                    v.co=obj.matrix_world.inverted()@world

def gate(broken=False):
    frame(True)
    for i in range(9):
        x=-.72+i*.18
        if broken and abs(x)<.55: continue
        beam('Iron gate upright',(x,-.025,.04),(x,-.025,2.08),.048,.055,'iron',i)
    if not broken:
        for z in [.31,1.02,1.80]:
            box('Iron cross member',(0,-.04,z),(1.57,.075,.075),'rust')
            for x in [-.70,0,.70]: rivet(x,-.09,z)
        box('King gate locking boss',(0,-.10,.96),(.18,.08,.24),'iron')
    else:
        for s in [-1,1]:
            rod('Bent torn cross member',[(s*.81,-.02,1.02),(s*.70,-.10,1.03),(s*.65,-.22,.76)],.035,'rust')
            beam('Fallen edge splinter',(s*.77,-.18,.04),(s*.68,-.53,.05),.06,.05,'iron',s+10)

def passage(jail):
    # Caller supplies the actual up/down stairs and floor apron. This frame
    # has no central floor or backdrop to cover the opening or incoming path.
    if jail:
        for s in [-1,1]:
            box('Grate guide',(s*.90,.10,1.06),(.13,.20,2.12),'iron')
            for i in range(5): rivet(s*.90,-.015,.20+i*.42)
            for x in [.76,.86]:
                beam('Raised edge grille',(s*x,.10,1.80),(s*x,.10,2.24),.035,.04,'rust',2)
        box('Raised iron grate lintel',(0,.10,2.17),(1.91,.18,.18),'iron')
        # An unmistakeable shackle motif, in real metal, above the route.
        for s in [-1,1]:
            points=[(s*.14+.065*math.cos(i*math.tau/12),-.03,2.14+.065*math.sin(i*math.tau/12)) for i in range(13)]
            rod('Paired shackle sign',points,.012,'iron_edge',6)
        rod('Shackle joining chain',[(-.07,-.035,2.14),(0,-.045,2.08),(.07,-.035,2.14)],.012)
    else:
        for s in [-1,1]:
            for i in range(4):
                box('Water worn culvert pier',(s*.90,.15,.22+i*.43),(.20,.30,.41),'stone_wet')
        # Solid wedge-shaped voussoirs, rather than a stair-step row of cubes.
        for i in range(9):
            a=math.pi*i/9+.007;b=math.pi*(i+1)/9-.007
            ring=[(.79*math.cos(a),1.76+.36*math.sin(a)),(.99*math.cos(a),1.76+.61*math.sin(a)),
                  (.99*math.cos(b),1.76+.61*math.sin(b)),(.79*math.cos(b),1.76+.36*math.sin(b))]
            verts=[(x,y,z) for y in [-.01,.31] for x,z in ring]
            obj=G.mesh_object('Worn radial culvert voussoir',verts,[(0,1,2,3),(7,6,5,4),
                (0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],'stone_hold')
            P.bevel(obj,.007)
        for s in [-1,1]:
            box('Recessed opaque side water',(s*.84,0,.018),(.10,1.70,.025),'stone_water')
            for i in range(3):box('Silt tide line',(s*.89,-.022,.16+i*.10),(.16,.018,.024),'stone_wet')

def banner(torn=False):
    beam('Wall pennant rod',(-.34,.02,1.68),(.34,.02,1.68),.045,.045,'wood_dark',7)
    # A solid folded strip; never an alpha-clipped plane.
    points=[(-.29,0,1.66),(.29,0,1.66),(.27,-.018,.64),(.12,-.04,.74),
            (-.02,-.02,.60),(-.11,-.01,.75),(-.26,0,.67)]
    if torn: points[2:]=[(.25,-.02,1.06),(.10,-.02,1.22),(-.02,-.01,1.03),(-.24,0,1.13)]
    count=len(points);verts=points+[(x,y+.012,z) for x,y,z in points]
    G.mesh_object('Heavy worn banner',verts,[tuple(reversed(range(count))),tuple(range(count,count*2))]+[
        (i,(i+1)%count,(i+1)%count+count,i+count) for i in range(count)],'cloth_faded' if torn else 'cloth_red')
    for x in [-.13,0,.13]: beam('Painted three tooth mark',(x,-.045,1.25),(x,-.045,1.46 if x==0 else 1.39),.033,.014,'cloth_bone',8)

def bunk():
    for x in [-.61,.61]:
        for y in [-.19,.19]:beam('Bunk post',(x,y,0),(x,y,1.18),.055,.055,'wood_dark',10)
    for z in [.20,.84]:
        for y in [-.20,.20]:beam('Bunk side rail',(-.65,y,z),(.65,y,z),.06,.08,'wood',11)
        for i in range(8):box('Bunk base slat',(-.57+i*.16,0,z),(.14,.39,.025),'wood_grey')
        box('Compressed straw mattress',(0,0,z+.047),(1.19,.36,.07),'cloth_straw')
        box('Dirty rolled blanket',(-.40,0,z+.11),(.24,.35,.07),'cloth_worn')
        for i in range(10):
            beam('Straw ends',(-.53+i*.115,-.20,z+.04),(-.51+i*.115,-.23,z+.09),.006,.005,'cloth_straw',i)

def rack():
    for s in [-1,1]:beam('Rack upright',(s*.53,0,0),(s*.53,0,1.27),.075,.075,'wood_dark',5)
    for z in [.25,1.05]:beam('Rack crossbar',(-.58,.015,z),(.58,.015,z),.07,.055,'wood',12)
    for i in range(4):
        x=-.38+i*.25
        beam('Blunt spear shaft',(x,-.055,.04),(x+.04,-.055,1.45),.025,.025,'wood',i)
        G.mesh_object('Forged spear head',[(x-.055,-.06,1.30),(x+.08,-.06,1.31),(x+.04,-.06,1.58),
            (x+.01,-.09,1.40)],[(0,1,3),(1,2,3),(2,0,3),(0,2,1)],'iron')

def drum():
    # Goblin-height barrel drum with visible hide, staves, real rope and stand.
    for i in range(14):
        a=i*math.tau/14; b=(i+1)*math.tau/14
        r=.23
        pts=[(r*math.cos(t),r*math.sin(t),z) for z in [.34,.80] for t in [a,b]]
        G.mesh_object('Drum staves',pts,[(0,1,3,2)],'wood' if i%2 else 'wood_grey')
        rod('Drum tension rope',[(r*math.cos(a),r*math.sin(a),.35),(r*math.cos(b),r*math.sin(b),.78)],.008,'cloth_straw',5)
    for z in [.33,.81]:
        pts=[(.24*math.cos(i*math.tau/20),.24*math.sin(i*math.tau/20),z) for i in range(21)]
        rod('Drum binding hoop',pts,.018,'iron')
    pts=[(.225*math.cos(i*math.tau/20),.225*math.sin(i*math.tau/20),.805) for i in range(20)]
    G.mesh_object('Stretched drum hide',pts,[tuple(range(20)),tuple(reversed(range(20)))],'cloth_straw')
    for s in [-1,1]:beam('Drum stand',(s*.23,0,0),(s*.18,0,.35),.05,.07,'wood_dark',1)
    for s in [-1,1]:beam('Resting drumstick',(s*.20,-.08,.84),(-s*.13,.09,.85),.018,.018,'wood',3)

def brazier(lit):
    for i in range(5):
        a=i*math.tau/5
        beam('Brazier splayed foot',(.26*math.cos(a),.26*math.sin(a),.02),(.16*math.cos(a),.16*math.sin(a),.40),.04,.04,'iron',i)
    for z,r in [(.35,.18),(.60,.28)]:
        rod('Brazier basket hoop',[(r*math.cos(i*math.tau/16),r*math.sin(i*math.tau/16),z) for i in range(17)],.02,'iron')
    for i in range(10):
        a=i*math.tau/10
        beam('Open basket stave',(.18*math.cos(a),.18*math.sin(a),.35),(.28*math.cos(a),.28*math.sin(a),.63),.026,.026,'iron',i)
    for i in range(5):P.lump('Banked charcoal',((i%3-1)*.10,(i//3-.5)*.11,.43),(.12,.08,.05),'soot',i)
    if lit:
        for i in range(4):
            x=(i%2-.5)*.14;y=(i//2-.5)*.14
            P.lump('Steady glowing ember',(x,y,.48),(.055,.045,.018),'ember',i)
        for i in range(3):
            x=(i-1)*.10
            G.mesh_object('Still flame tongue',[(x-.07,0,.48),(x+.07,.015,.48),(x+.035,-.02,.67),
                (x-.01,.01,.83-i*.06),(x-.04,.04,.65),(x,-.06,.59)],
                [(0,1,5),(1,2,5),(2,3,5),(3,4,5),(4,0,5),(0,4,3,2,1)],'ember')

def mess():
    for x in [-.53,.53]:beam('Mess trestle',(x,0,0),(x,0,.65),.065,.25,'wood_dark',2)
    for i in range(4):beam('Mess plank',(-.67,-.19+i*.125,.67),(.67,-.19+i*.125,.67),.12,.045,'wood',i)
    for x in [-.43,.10,.44]:
        rod('Empty wooden bowl rim',[(x+.08*math.cos(i*math.tau/12),.04+.08*math.sin(i*math.tau/12),.72) for i in range(13)],.015,'wood_dark',6)
        box('Bowl dark bottom',(x,.04,.694),(.11,.11,.018),'wood_dark')
    beam('Discarded eating knife',(-.11,-.13,.705),(.10,-.15,.705),.016,.012,'iron',2)

def latrine():
    box('Latrine pan',(0,0,.08),(.64,.31,.16),'wood_dark')
    for x in [-.23,.23]:box('Rough seat edge',(x,0,.28),(.16,.36,.08),'wood_grey')
    box('Sooted pan inset',(0,0,.17),(.24,.23,.015),'soot')
    for s in [-1,1]:beam('Privacy screen post',(s*.38,.16,0),(s*.38,.16,1.08),.04,.04,'wood',4)
    box('Low hide privacy screen',(0,.17,.74),(.75,.018,.55),'cloth_faded')

builds=[('hall-closed',lambda:door(False)),('hall-open',lambda:door(True)),
        ('gate-barred',lambda:gate(False)),('gate-broken',lambda:gate(True)),
        ('jail-frame',lambda:passage(True)),('galleries-frame',lambda:passage(False)),
        ('banner',lambda:banner(False)),('banner-torn',lambda:banner(True)),('bunk',bunk),
        ('weapon-rack',rack),('drum-stand',drum),('brazier-cold',lambda:brazier(False)),
        ('brazier-lit',lambda:brazier(True)),('mess-table',mess),('latrine',latrine)]
assets=[]
for name,build in builds:
    row=P.export(name,build,ART)
    lo,hi=row.pop('min'),row.pop('max')
    row['min']=[lo[0],lo[2],-hi[1]];row['max']=[hi[0],hi[2],-lo[1]]
    assert row['triangles']<6000,(name,row['triangles'])
    assets.append(row)
(ART/'catalog.json').write_text(json.dumps({'issue':315,'assets':assets,'front':'+Z','floor_y':0,
    'source':'Original static geometry extending the retained worked-prop helpers; no new third-party inputs.',
    'masters':'build/local-fortress-production-v1/masters','builder_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()},indent=2)+'\n')
print('FORTRESS_MODELS',[(a['id'],a['triangles']) for a in assets])
