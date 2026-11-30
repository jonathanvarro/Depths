"""Validate isolated runtime evidence and package the Hollows playtest."""
from pathlib import Path
import argparse
import hashlib
import html
import json
import re

parser = argparse.ArgumentParser()
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
out = args.output.resolve()
native = json.loads((out/'native/validation.json').read_text())
logic = json.loads((out/'logic/logic-validation.json').read_text())
for report in (native, logic):
    assert report['complete'] and not report['failures'], report
for label in ('native-launch', 'export-launch'):
    launch = json.loads((out/label/'launch.json').read_text())
    assert launch['exit_code'] == 0 and not launch['timed_out'] and not launch['test_was_foreground'], launch
    assert not (out/label/'stderr.log').read_text(encoding='utf-8').strip()
    assert 'ERROR:' not in (out/label/'stdout.log').read_text(encoding='utf-8')
runtime = next(line.removeprefix('HOLLOWS_CHECK ') for line in
               (out/'export-launch/stdout.log').read_text().splitlines() if line.startswith('HOLLOWS_CHECK '))
runtime = json.loads(runtime)
assert runtime['area'] == 'hollows' and runtime['glowing'] and runtime['lit']
assert runtime['pockets'] >= 2 and runtime['sickness'][0] == 30 and runtime['health_hidden'][0]
regressions = {}
for name in ('hollows_check', 'challenges_check', 'formations_check', 'systems_save_check', 'encounter_save_check', 'save_check'):
    log = (out/(name+'.log')).read_text(encoding='utf-8')
    assert 'fails=0' in log and not re.search(r'^FAIL|SCRIPT ERROR', log, re.M), name
    errors = re.findall(r'^ERROR:.*$', log, re.M)
    assert all(re.match(r'ERROR: \d+ resources still in use at exit', e) for e in errors), (name, errors)
    regressions[name] = {'passes': len(re.findall(r'^PASS ', log, re.M)),
                         'teardown_resource_warnings': errors}
exe = root/'build/windows/Depths.exe'
assert exe.is_file()
summary = {'native': native, 'logic': logic, 'regressions': regressions,
           'exported_runtime': runtime, 'exe_sha256': hashlib.sha256(exe.read_bytes()).hexdigest()}
(out/'validation.json').write_text(json.dumps(summary, indent=2)+'\n', encoding='utf-8')
cards = []
for filename in native['captures']:
    assert (out/'native'/filename).is_file()
    label = html.escape(filename.removesuffix('.png').replace('-', ' '))
    cards.append(f'<figure><a href="native/{filename}"><img loading="lazy" src="native/{filename}" alt="{label}"></a><figcaption>{label}</figcaption></figure>')
(out/'inspector.html').write_text('''<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Hollows — Glow and toll</title>
<style>body{background:#111810;color:#e9e1ca;font:18px/1.5 Georgia,serif;margin:0}main{max-width:1500px;margin:auto;padding:24px}h1,a{color:#d5b575}p{max-width:85ch}.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(320px,1fr));gap:20px}figure{margin:0;border:1px solid #665d43}img{display:block;width:100%}figcaption{padding:8px}</style>
<main><h1>Fungal Hollows — Glow and toll</h1>
<p>The selected rules remain: about a third of rooms glow and save fuel; calmer air;
party-wide 30 relief from calming caps; slow nonlethal sickness, with health hidden.
Antidote, rest or Mend clears it. An Acolyte halves sickness duration.</p>
<p><b>START_HOLLOWS.cmd</b> starts a fresh private fixture one step before an unspent calming bed.
Step forward to choose, or explore the light boundary. <b>START_SICK.cmd</b> starts inside the glow
with a sick hero and antidotes in the Pack. Try Status, medicine and movement. Esc opens the menu.</p>
<p>These use the actual Windows executable with isolated copies of a generated-map review save.
One accessible calming encounter is explicitly set up in the fixture; generation and campaign rules
are unchanged. Owner saves/settings are untouched. The earlier 20-relief/4-damage proposal is superseded.</p>
<p>Useful light now agrees across movement, maps, combat and the Pack. Finite prayers still expire;
combat antidotes handle spore sickness; saved consumed caps cannot be used twice.</p>
<p>''' + f'{native["checks"]} native checks / {len(native["captures"])} captures; {logic["checks"]} logic/file-save checks; six existing regression groups pass.' + '''
Native and executable checks ran on an undisplayed private desktop with clean logs.
Some older headless fixtures report resource-cleanup warnings on exit; those are retained in the report.
Physical iPhone performance and feel remain for device review.</p>
<p><a href="validation.json">Validation and runtime assertions</a></p><div class="grid">'''
    + ''.join(cards) + '</div></main></html>', encoding='utf-8')
profile = out/'play-profile'
for name, fixture in (('HOLLOWS', 'fresh-save.dat'), ('SICK', 'export-save.dat')):
    source = out/'native'/fixture
    assert source.is_file()
    saved = profile/(name.lower()+'-review.dat')
    (out/('START_'+name+'.cmd')).write_text(
        '@echo off\n' + f'set "APPDATA={profile}/roaming"\nset "LOCALAPPDATA={profile}/local"\n'
        + f'if not exist "{profile}/roaming" mkdir "{profile}/roaming"\n'
        + f'if not exist "{profile}/local" mkdir "{profile}/local"\n'
        + f'if not exist "{saved}" copy /b "{source}" "{saved}" >nul\n'
        + f'start "" "{exe}" --resolution 1278x590 -- --save="{saved}" --continue\n', encoding='utf-8')
print(json.dumps({'gallery': str(out/'inspector.html'), 'checks': native['checks']+logic['checks'], 'regressions': regressions}))
