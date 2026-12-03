"""Run the creature pipeline (#356) for one spec, step by step, stopping at the first failure.

    python -I tools/creatures_v2/run.py SPEC [--from STEP] [--against LIVE.glb]
    python -I tools/creatures_v2/run.py --testbed biped|quadruped|octopod

SPEC is a name in tools/creatures_v2/specs or a path. Steps: shape, views, atlas, build, measure,
compare. Run this with the OpenCV Python (C:/AI/ComfyUI_windows_portable/python_embeded); it
calls Blender for the Blender steps. Prints a summary and exits non-zero on a failed check.
"""
import json, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import ROOT, load_spec, work_dir

BLENDER = r'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
HERE = Path(__file__).resolve().parent
STEPS = ['shape', 'views', 'atlas', 'build', 'measure', 'compare']
args = sys.argv[1:]


def blender(script, *a):
    r = subprocess.run([BLENDER, '-b', '--factory-startup', '-P', str(HERE / script), '--', *a],
                       capture_output=True, text=True, cwd=ROOT)
    return r.returncode, r.stdout + r.stderr


def python(script, *a):
    r = subprocess.run([sys.executable, '-I', str(HERE / script), *a], capture_output=True, text=True, cwd=ROOT)
    return r.returncode, r.stdout + r.stderr


if args[0] == '--testbed':
    code, log = blender('testbed.py', args[1])
    print('\n'.join(l for l in log.splitlines() if l.startswith(('TESTBED', 'Traceback', '  File', 'Error')) or 'Error' in l))
    if code or 'TESTBED' not in log: sys.exit('testbed failed')
    spec_arg = str(ROOT / f'build/local-creatures-v2/testbed-{args[1]}/spec.json')
else:
    spec_arg = args[0]
spec = load_spec(spec_arg); work_dir(spec)
start = STEPS.index(args[args.index('--from') + 1]) if '--from' in args else 0
against = ['--against', args[args.index('--against') + 1]] if '--against' in args else []
marks = {'shape': 'SHAPE', 'views': 'VIEWS', 'atlas': 'ATLAS', 'build': 'BUILT', 'measure': 'MEASURE', 'compare': 'COMPARE'}
failed = False
for step in STEPS[start:]:
    if step == 'atlas':
        code, log = python('atlas.py', spec_arg)
    else:
        code, log = blender(step + '.py', spec_arg, *(against if step == 'measure' else []))
    keep = [l for l in log.splitlines() if l.startswith((marks[step], 'FAIL', 'FLOOR GUARD', '   against', 'Traceback', '  File')) or 'Error:' in l]
    print(f'--- {step}'); print('\n'.join(keep))
    if code or not any(l.startswith(marks[step]) for l in keep):
        print(f'{step} did not finish'); sys.exit(1)
    if any(l.startswith('FAIL') for l in keep): failed = True
if 'testbed_true_fit' in spec:
    got = {r['camera']: r['fit'] for r in json.loads((work_dir(spec) / 'atlas.json').read_text())['regions'] if r.get('painting')}
    for cam, true in spec['testbed_true_fit'].items():
        err = max(abs(a - b) for a, b in zip(got[cam], true))
        print(f'fit {cam}: found {got[cam]} true {true} (off by {err:.1f} px)')
        if err > 0.03 * max(true[2:]): print(f'FAIL fit {cam} is off by {err:.1f} px'); failed = True
print('RUN', spec['name'], 'FAILED' if failed else 'ok')
sys.exit(1 if failed else 0)
