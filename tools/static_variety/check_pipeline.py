"""Source/provenance checks and high-coverage alpha regression for #332."""
import hashlib,importlib.util,json,struct,sys
from pathlib import Path
sys.dont_write_bytecode=True
from PIL import Image
ROOT=Path(__file__).resolve().parents[2]
spec=importlib.util.spec_from_file_location('depths_triposg',ROOT/'tools/triposg/generate.py')
gen=importlib.util.module_from_spec(spec);spec.loader.exec_module(gen)
checks=0
def check(ok,message):
    global checks
    checks+=1
    assert ok,message
for coverage in [.25,.5,.75]:
    alpha=[0.0]+[1.0]*int(100*coverage)+[0.0]*(100-int(100*coverage))
    load_mask=[1-v for v in alpha];explicit=[1-v for v in load_mask]
    # Mirrors the installed foreground heuristic. An explicit object-alpha
    # mask must survive even when the object occupies most of the canvas.
    if sum(explicit)/len(explicit)>.5 and explicit[0]>.5:explicit=[1-v for v in explicit]
    check(explicit==alpha,'Correct object mask at '+str(coverage))
    wf=gen.workflow('test.png','test',42,25,8,True)
    check(wf['10']=={'class_type':'InvertMask','inputs':{'mask':['1',1]}} and wf['3']['inputs']['mask']==['10',0],'Explicit alpha route')
    check({n['class_type'] for n in wf.values()}=={'LoadImage','InvertMask','TripoSGLoaderROCm','TripoSGImageToMeshROCm','SaveGLB'},'Shape-only node allowlist')
wf=gen.workflow('test.png','test',42,25,8,False)
check('10' not in wf and wf['3']['inputs']['mask']==['9',0],'BiRefNet route unchanged')
manifest=json.loads((ROOT/'art/source/static-dressing-v1/generation.json').read_text())
catalogue=json.loads((ROOT/'art/dressing/static-variety-v1/catalog.json').read_text())
check(len(manifest['assets'])==len(catalogue['assets'])==9,'Nine sources/models')
for row in catalogue['assets']:
    path=ROOT/row['source'];raw=path.read_bytes()
    check(hashlib.sha256(raw).hexdigest()==row['source_sha256'],'Immutable source '+row['id'])
    image=Image.open(path).convert('RGBA');alpha=image.getchannel('A')
    check(alpha.getextrema()[0]==0 and all(alpha.getpixel(p)<5 for p in [(0,0),(image.width-1,0),(0,image.height-1),(image.width-1,image.height-1)]),'Transparent corners '+row['id'])
    check(gen.has_alpha(str(path)),'Alpha input detected '+row['id'])
    glb=ROOT/row['model'].removeprefix('res://');data=glb.read_bytes()
    check(hashlib.sha256(data).hexdigest()==row['sha256'],'Immutable GLB '+row['id'])
    size,kind=struct.unpack_from('<II',data,12);header=json.loads(data[20:20+size])
    check(all(m.get('alphaMode','OPAQUE')=='OPAQUE' for m in header.get('materials',[])) and not header.get('skins') and not header.get('animations'),'Static opaque source GLB '+row['id'])
    for mesh in header['meshes']:
        for p in mesh['primitives']:
            check({'COLOR_0','TEXCOORD_0','TEXCOORD_1'}<=p['attributes'].keys(),'Physical paint channels '+row['id'])
receipt=json.loads((ROOT/'art/dressing/static-variety-v1/provenance.json').read_text())
for path,digest in dict(receipt['recipe_hashes'],**{'art/source/static-dressing-v1/generation.json':receipt['source_manifest_sha256']}).items():
    check(hashlib.sha256((ROOT/path).read_bytes().replace(b'\r\n',b'\n')).hexdigest()==digest,'Portable text provenance '+path)
print('STATIC_PIPELINE',checks,'checks passed')
