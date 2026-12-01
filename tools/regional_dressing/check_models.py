"""Validate #336 source/raw/export provenance and static opaque GLB contracts."""
import hashlib,json,struct,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
ART=ROOT/'art/dressing/regional-production-v1'
raw_dir=Path(sys.argv[1]) if len(sys.argv)>1 else None
catalogue=json.loads((ART/'catalog.json').read_text())
sources={r['id']:r for r in json.loads((ROOT/'art/source/regional-dressing-v1/generation.json').read_text())['assets']}
checks=0
def check(ok,message):
 global checks
 checks+=1
 assert ok,message
check(len(catalogue['assets'])==9,'Nine finished props')
for r in catalogue['assets']:
 check(hashlib.sha256((ROOT/r['source']).read_bytes()).hexdigest()==r['source_sha256']==sources[r['id']]['sha256'],'Unchanged source '+r['id'])
 if raw_dir:check(hashlib.sha256((raw_dir/r['raw_file']).read_bytes()).hexdigest()==r['raw_sha256'],'Retained raw '+r['id'])
 data=(ROOT/r['model'].removeprefix('res://')).read_bytes()
 check(hashlib.sha256(data).hexdigest()==r['sha256'],'Final model hash '+r['id'])
 length,kind=struct.unpack_from('<II',data,12);gltf=json.loads(data[20:20+length])
 check(not gltf.get('skins') and not gltf.get('animations'),'Static mesh '+r['id'])
 check(all(m.get('alphaMode','OPAQUE')=='OPAQUE' for m in gltf.get('materials',[])),'Opaque surfaces '+r['id'])
 primitives=[p for m in gltf['meshes'] for p in m['primitives']]
 check(len(primitives)==r['draws'] and len(primitives)<=2,'Surface budget '+r['id'])
 check(r['triangles']<=r['budget'] and r['triangles']>0,'Triangle budget '+r['id'])
 for primitive in primitives:check({'COLOR_0','TEXCOORD_0','TEXCOORD_1'}<=primitive['attributes'].keys(),'Physical UV/UV2/paint '+r['id'])
 check(abs(r['max'][1] if r['mount']=='ceiling' else r['min'][1])<.002,'Metric mount '+r['id'])
receipt=json.loads((ART/'provenance.json').read_text())
for path,digest in receipt['recipe_hashes_lf'].items():check(hashlib.sha256((ROOT/path).read_bytes().replace(b'\r\n',b'\n')).hexdigest()==digest,'Portable recipe '+path)
print('REGIONAL_PIPELINE',checks,'checks passed')
