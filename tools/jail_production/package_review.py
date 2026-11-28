"""Assert actual review/export evidence and package private-save Jail play."""
import argparse, hashlib, html, json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
parser=argparse.ArgumentParser();parser.add_argument('--workspace',type=Path,required=True);args=parser.parse_args()
OUT=args.workspace/'build/local-jail-production-v1'
native=json.loads((OUT/'native/validation.json').read_text());placements=json.loads((OUT/'placement-validation.json').read_text())
assert not native['failures'] and not placements['failures']
for folder in ['native-launch','export-launch']:
    launch=json.loads((OUT/folder/'launch.json').read_text())
    assert launch['exit_code']==0 and not launch['timed_out'] and not launch['test_was_foreground']
    for log in ['stdout.log','stderr.log']:
        assert 'ERROR:' not in (OUT/folder/log).read_text(errors='replace')
data=json.loads(next(line.removeprefix('JAIL_CHECK ') for line in (OUT/'export-launch/stdout.log').read_text().splitlines() if line.startswith('JAIL_CHECK ')))
assert data['area']=='jail' and data['theme']=='res://themes/jail.tres' and data['cells']
assert all(c['held'] and c['open'] and c['door']=='open' and c['desk']=='empty' for c in data['cells'])
exe=ROOT/'build/windows/Depths.exe'
(OUT/'export-validation.json').write_text(json.dumps({'runtime':data,'exe_sha256':hashlib.sha256(exe.read_bytes()).hexdigest()},indent=2)+'\n')
profile=OUT/'play-profile';save=profile/'jail-review.dat';fixture=OUT/'native/export-save.dat'
(OUT/'START_JAIL.cmd').write_text('\n'.join(['@echo off',f'set "APPDATA={profile}"',f'set "LOCALAPPDATA={profile/"local"}"',
    f'if not exist "{profile}" mkdir "{profile}"',f'if not exist "{save}" copy /b "{fixture}" "{save}" >nul',
    f'start "" "{exe}" --resolution 1278x590 -- --save="{save}" --continue'])+'\n')
cards=[]
for name in native['captures']:
    assert (OUT/'native'/name).is_file()
    label=html.escape(name.removesuffix('.png').replace('-',' '))
    cards.append(f'<figure><a href="native/{name}"><img src="native/{name}" loading="lazy" alt="{label}"></a><figcaption>{label}</figcaption></figure>')
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Jail</title><style>body{margin:0;background:#141b1b;color:#ded9c8;font:17px/1.5 Georgia,serif}main{max-width:1400px;margin:auto;padding:24px}h1,a{color:#d7b777}nav{display:flex;gap:14px;flex-wrap:wrap}nav a{padding:12px;border:1px solid #93805b}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,410px),1fr));gap:18px}figure{margin:0;background:#192121;border:1px solid #58615a}img{width:100%;display:block}figcaption{padding:10px}</style><main><h1>The Jail</h1><p>Cold stone, iron cells and abandoned belongings. Taking the jailer's keys leaves the desk and ledger; opened cells keep their saved state.</p><nav><a href="START_JAIL.cmd">Play the Jail</a><a href="masters/">Editable masters</a><a href="native/validation.json">Native checks</a><a href="placement-validation.json">Seeded placements</a><a href="export-validation.json">Windows export</a></nav><p>The launcher plays a copy of a private review save. Captures are unchanged; click for full size. Physical iPhone review remains.</p><section>'''+''.join(cards)+'''</section></main></html>'''
(OUT/'inspector.html').write_text(page,encoding='utf-8')
print(json.dumps({'gallery':str(OUT/'inspector.html'),'native_checks':native['checks'],'captures':len(native['captures']),'placement_checks':placements['checks'],'export':data}))
