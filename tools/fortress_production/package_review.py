"""Package actual native captures and asserted export evidence; never opens UI."""
import argparse
import hashlib
import html
import json
from pathlib import Path

ROOT=Path(__file__).resolve().parents[2]
parser=argparse.ArgumentParser();parser.add_argument('--workspace',type=Path,required=True)
args=parser.parse_args();OUT=args.workspace/'build/local-fortress-production-v1'
report=json.loads((OUT/'native/validation.json').read_text())
layouts=json.loads((OUT/'layout-validation.json').read_text())
assert not report['failures'] and not layouts['failures']
exports={}
for kind in ['barred','victory']:
    folder=OUT/f'export-{kind}-launch'
    launch=json.loads((folder/'launch.json').read_text())
    assert launch['exit_code']==0 and not launch['timed_out'] and not launch['test_was_foreground']
    stdout=(folder/'stdout.log').read_text(errors='replace')
    stderr=(folder/'stderr.log').read_text(errors='replace')
    assert 'ERROR:' not in stdout+stderr and 'SCRIPT ERROR' not in stdout+stderr
    data=json.loads(next(s.removeprefix('FORTRESS_CHECK ') for s in stdout.splitlines() if s.startswith('FORTRESS_CHECK ')))
    assert data['area']=='fortress' and data['gates'] and data['hall']
    assert data['gate_broken']==(kind=='victory') and data['king_defeated']==(kind=='victory')
    assert all(s['state']==('broken' if kind=='victory' else 'closed') for s in data['gates'])
    assert all(s['state'] in (['torn','cold'] if kind=='victory' else ['fresh','lit']) for s in data['hall'])
    assert any('jail-onward' in path for path in data['routes']) and any('galleries-onward' in path for path in data['routes'])
    exports[kind]=data
exe=ROOT/'build/windows/Depths.exe'
(OUT/'export-validation.json').write_text(json.dumps({'states':exports,'exe_sha256':hashlib.sha256(exe.read_bytes()).hexdigest()},indent=2)+'\n')
native_launch=json.loads((OUT/'native-launch/launch.json').read_text())
assert native_launch['exit_code']==0 and not native_launch['test_was_foreground']
for logfile in ['stdout.log','stderr.log']:
    assert 'ERROR:' not in (OUT/'native-launch'/logfile).read_text(errors='replace')
for kind in ['barred','victory']:
    profile=OUT/'play-profile';save=profile/f'fortress-{kind}.dat';fixture=OUT/f'native/export-{kind}.dat'
    lines=['@echo off',f'set "APPDATA={profile}"',f'set "LOCALAPPDATA={profile/"local"}"',f'if not exist "{profile}" mkdir "{profile}"',
        f'if not exist "{save}" copy /b "{fixture}" "{save}" >nul',
        f'start "" "{exe}" --resolution 1278x590 -- --save="{save}" --continue']
    (OUT/f'START_{kind.upper()}.cmd').write_text('\n'.join(lines)+'\n')
cards=[]
for name in report['captures']:
    assert (OUT/'native'/name).is_file()
    label=html.escape(name.removesuffix('.png').replace('-',' '))
    cards.append(f'<figure><a href="native/{name}"><img loading="lazy" src="native/{name}" alt="{label}"></a><figcaption>{label}</figcaption></figure>')
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Depths · Fortress production</title>
<style>body{margin:0;background:#111812;color:#dfd7bd;font:17px/1.5 Georgia,serif}main{max-width:1400px;margin:auto;padding:24px}h1{color:#cfa65d;font-weight:normal}a{color:#e6bd70}nav{display:flex;gap:14px;flex-wrap:wrap}nav a{padding:12px 18px;border:1px solid #a88950}section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,420px),1fr));gap:18px}figure{margin:0;border:1px solid #66583b;background:#171e19}img{width:100%;display:block}figcaption{padding:10px}input{padding:12px;background:#20271e;color:#e8dcc3;border:1px solid #a88950;width:min(90%,450px);margin:22px 0}figure[hidden]{display:none}</style><main><h1>The Goblin Fortress</h1>
<p>Solid gates and doors, distinct routes into the Jail and Galleries, occupied rooms, and the King's hall after victory.</p>
<nav><a href="START_BARRED.cmd">Play: gates still barred</a><a href="START_VICTORY.cmd">Play: after the King</a><a href="masters/">Editable masters</a><a href="native/validation.json">Native checks</a><a href="layout-validation.json">Twenty seeded maps</a><a href="export-validation.json">Windows export checks</a></nav>
<p>Play launchers use copies of review saves. Native captures below are unchanged; click to inspect at full size. Physical iPhone review remains.</p>
<input type="search" placeholder="Filter captures" aria-label="Filter captures"><section>'''+''.join(cards)+'''</section></main><script>document.querySelector('input').addEventListener('input',e=>{const q=e.target.value.toLowerCase();document.querySelectorAll('figure').forEach(f=>f.hidden=!f.textContent.toLowerCase().includes(q))});</script></html>'''
(OUT/'inspector.html').write_text(page,encoding='utf-8')
print(json.dumps({'gallery':str(OUT/'inspector.html'),'native_checks':report['checks'],'captures':len(report['captures']),'layout_checks':layouts['checks'],'exports':list(exports)}))
