"""Run the creature pipeline (#356) for one spec, step by step, stopping at the first failure.

    python -I tools/creatures_v2/run.py SPEC [--from STEP] [--against LIVE.glb]
    python -I tools/creatures_v2/run.py --testbed biped|quadruped|octopod

SPEC is a name in tools/creatures_v2/specs or a path. Steps: shape, views, atlas, rebuild, build, measure,
compare. Run this with the OpenCV Python (C:/AI/ComfyUI_windows_portable/python_embeded); it
calls Blender for the Blender steps. Prints a summary and exits non-zero on a failed check.
"""
import json, subprocess, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import ROOT, load_spec, work_dir

BLENDER = r'C:/Program Files/Blender Foundation/Blender 5.2/blender.exe'
HERE = Path(__file__).resolve().parent
STEPS = ['shape', 'views', 'atlas', 'rebuild', 'build', 'measure', 'compare']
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
marks = {'shape': 'SHAPE', 'views': 'VIEWS', 'atlas': 'ATLAS', 'rebuild': 'REBUILT', 'build': 'BUILT', 'measure': 'MEASURE', 'compare': 'COMPARE'}
failed = False
for step in STEPS[start:]:
    if step == 'atlas':
        code, log = python('atlas.py', spec_arg)
    else:
        code, log = blender(step + '.py', spec_arg, *(against if step == 'measure' else []))
    keep = [l for l in log.splitlines() if l.startswith((marks[step], 'REBUILD ', 'FAIL', 'FLOOR GUARD', '   against', 'Traceback', '  File')) or 'Error:' in l]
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
if 'testbed_tail' in spec and start <= STEPS.index('rebuild'):
    # The rebuilt tail against the true one the stand-in paintings were made from.
    import math
    true = spec['testbed_tail']; got = json.loads((work_dir(spec) / 'rebuild.json').read_text())['parts'][0]
    tl = true['line']

    def nearest(p):
        best = (1e9, 0)
        for i, (a, b) in enumerate(zip(tl, tl[1:])):
            ab = [b[k] - a[k] for k in range(3)]; l2 = sum(c * c for c in ab) or 1e-12
            t = max(0, min(1, sum((p[k] - a[k]) * ab[k] for k in range(3)) / l2))
            d = math.dist(p, [a[k] + ab[k] * t for k in range(3)])
            if d < best[0]: best = (d, i)
        return best
    off = []; ratio = []
    for p, r in list(zip(got['line'], got['radii']))[1:-1]:        # the root is sunk into the body
        d, i = nearest(p); off.append(d); ratio.append(r / true['radii'][i])
    ratio.sort()
    print(f'tail: centreline off by up to {max(off) * 1000:.1f} mm, radius x{ratio[len(ratio) // 2]:.2f} of true '
          f'(range x{ratio[0]:.2f}-x{ratio[-1]:.2f}), length {got["length_m"]:.3f} m')
    if max(off) > 0.012 or not 0.7 < ratio[len(ratio) // 2] < 1.4:
        print('FAIL the rebuilt tail does not follow the painted one'); failed = True
print('RUN', spec['name'], 'FAILED' if failed else 'ok')
sys.exit(1 if failed else 0)
