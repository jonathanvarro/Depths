"""Retain scenic alternatives unchanged and build their comparison review."""
from pathlib import Path
import hashlib,html,json,shutil
from PIL import Image
root=Path(__file__).resolve().parents[2];meta=root/'art/source/living-city-elf-v2';review=root/'art/concepts/living-city-elf-v2';p=meta/'generation.json';d=json.loads(p.read_text(encoding='utf-8'));checks=0;cards=[]
def check(ok,msg):
 global checks
 checks+=1
 assert ok,msg
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
check(len(d['assets'])==3,'three alternatives')
for a in d['assets']:
 src=Path(a['generated_path']);dst=root/a['source']
 if not dst.exists():shutil.copyfile(src,dst)
 if src.exists():check(sha(src)==sha(dst),'unchanged output')
 else:check(bool(a.get('sha256')),'retained output hash required without local generator file')
 if a.get('sha256'):check(sha(dst)==a['sha256'],'retained hash')
 a['sha256']=sha(dst);ref=root/a['reference']
 if a.get('reference_sha256'):check(sha(ref)==a['reference_sha256'],'original reference retained')
 a['reference_sha256']=sha(ref);im=Image.open(dst);a['size']=list(im.size)
 check(im.width>im.height and im.height>=1024,'landscape full-resolution')
 check(im.mode=='RGB' or im.getchannel('A').getextrema()==(255,255),'opaque scene')
 cards.append('<article><h2>'+html.escape(a['name'])+'</h2><p>'+html.escape(a['direction'])+'</p><p>'+html.escape(a['approval'])+'</p><a href="../../../'+a['source']+'"><img src="../../../'+a['source']+'" alt="'+html.escape(a['name'])+'"></a><details><summary>Exact prompt</summary><p>'+html.escape(a['prompt'])+'</p></details></article>')
p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8');(meta/'.gdignore').touch();review.mkdir(parents=True,exist_ok=True);(review/'.gdignore').touch()
(review/'inspector.html').write_text('''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Living City · elven foundations</title><style>*{box-sizing:border-box}body{max-width:1500px;margin:auto;padding:24px;background:#192019;color:#e7ddc7;font:18px/1.5 system-ui}h1,h2{font-family:Georgia;color:#d9bc85}article{margin:24px 0;padding:20px;border:1px solid #78694a}img{display:block;width:100%;height:auto}a{color:#d9bc85}summary{min-height:44px;cursor:pointer}details p{white-space:pre-wrap;overflow-wrap:anywhere;font-size:15px}</style><h1>Living City · dark-elf foundations, human occupation</h1><p>Three alternative scene concepts. Preserve sunshine, warm stone, fountains and flowers; make older elven craft visible beneath later human construction. Owner selected C · The occupied civic heart as the architectural direction (2026-12-02). A, B and the earlier view are retained alternatives; no live change. Past costume and precise geography remain open.</p><p><a href="../../../docs/living-city-elf-views.md">Direction and handoff</a> · <a href="../../source/living-city-elf-v2/generation.json">Prompts / hashes</a></p>'''+''.join(cards)+'''<article><h2>Earlier Roman-influenced view · retained comparison</h2><img src="../../source/court-city-v1/portal-view/living-city-view.png" alt="Retained earlier view"></article></html>''',encoding='utf-8')
print('ELF_CITY_SOURCES',checks,'checks passed')
