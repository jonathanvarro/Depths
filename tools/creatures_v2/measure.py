"""Creature pipeline check (#356): how the built model moves, and (optionally) whether it matches
another build of the same creature.

    blender -b --factory-startup -P tools/creatures_v2/measure.py -- SPEC [--against OTHER.glb]

Opens WORK/<name>-baked.blend (exactly what was exported) and, for every clip, every frame:
- floor: the lowest point may not sink below the floor (fall may lie on it);
- ceiling: the highest point stays under spec["ceiling"] (the room's roof), when given;
- loops: idle/walk/run and the held poses end where they start, so they cycle without a jump;
- hands: with a two-hand prop, each fist stays near its grip (not in spec["lets_go"] clips,
  default fall, where the prop is dropped).
With --against, the same clips/frames of another glb (imported as the game sees it) are compared point for point (largest
distance from each vertex to the nearest vertex of the other), e.g. a rebuild of a live model.
Writes WORK/measure.json; prints MEASURE ... failures=N.
"""
import bpy, json, sys
from pathlib import Path
from mathutils import Vector
from mathutils.kdtree import KDTree
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, work_dir, out_dir, blender_args

args = blender_args()
spec = load_spec(args[0]); work = work_dir(spec); OUT = out_dir(spec)
against = args[args.index('--against') + 1] if '--against' in args else None
cat = json.loads((OUT / 'catalog.json').read_text())
HELD = set(cat.get('held', [])); LOOPS = {'idle', 'walk', 'run'} | HELD
H = spec['height']; FLOOR_TOL = spec.get('floor_tolerance', 0.03 * H)
failures = []


def load(path):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
    mesh = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
    return rig, mesh


def points(rig, mesh, act, f):
    rig.animation_data.action = act
    bpy.context.scene.frame_set(int(f))
    dg = bpy.context.evaluated_depsgraph_get(); ev = mesh.evaluated_get(dg)
    m = ev.to_mesh(); M = mesh.matrix_world
    pts = [M @ v.co for v in m.vertices]; ev.to_mesh_clear()
    bones = {b.name: (rig.matrix_world @ b.head, rig.matrix_world @ b.tail) for b in rig.pose.bones}
    return pts, bones


def frames_of(act):
    a, b = act.frame_range
    return list(range(int(a), int(b) + 1))


# The baked master is exactly what was exported, with true bone ends for the grip check.
bpy.ops.wm.open_mainfile(filepath=str(work / f"{spec['name']}-baked.blend"))
rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
mesh = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
if rig.animation_data is None: rig.animation_data_create()
acts = {a.name: a for a in bpy.data.actions}
ranges = {n: frames_of(a) for n, a in acts.items()}
report = {}
samples = {}
for name in sorted(acts):
    act = acts[name]; fr = frames_of(act)
    lo = hi = None; gaps = 0.0; first = last = None; low_at = None
    for f in fr:
        pts, bones = points(rig, mesh, act, f)
        zs = [p.z for p in pts]
        k = min(range(len(zs)), key=zs.__getitem__)
        if lo is None or zs[k] < lo:
            g = max(mesh.data.vertices[k].groups, key=lambda g: g.weight, default=None)
            low_at = (f, mesh.vertex_groups[g.group].name if g else '?')
        lo = min(zs) if lo is None else min(lo, min(zs)); hi = max(zs) if hi is None else max(hi, max(zs))
        if 'grip.L' in bones or 'grip.R' in bones:
            for s in 'LR':
                if 'grip.' + s in bones:
                    gaps = max(gaps, (bones['hand.' + s][1] - bones['grip.' + s][0]).length)
        if f == fr[0]: first = pts
        last = pts
        if f in (fr[0], fr[len(fr) // 2], fr[-1]): samples[(name, f)] = pts
    close = max((a - b).length for a, b in zip(first, last))
    r = {'frames': len(fr), 'lowest': round(lo, 3), 'highest': round(hi, 3), 'loop_jump': round(close, 4)}
    if gaps: r['hand_gap'] = round(gaps, 3)
    report[name] = r
    tol = FLOOR_TOL * (2 if name == 'fall' else 1)
    r['lowest_at'] = '%s, frame %d' % (low_at[1], low_at[0])
    if lo < -tol: failures.append(f'{name}: sinks {-lo:.3f} m through the floor ({low_at[1]}, frame {low_at[0]})')
    if 'ceiling' in spec and hi > spec['ceiling']: failures.append(f'{name}: reaches {hi:.2f} m, above the {spec["ceiling"]} m roof')
    if name in LOOPS and close > 0.002: failures.append(f'{name}: does not loop (jumps {close:.3f} m)')
    if name not in spec.get('lets_go', ['fall']) and gaps > spec.get('hand_gap', 0.3): failures.append(f'{name}: a fist leaves its grip by {gaps:.2f} m')
idle0 = report.get('idle', {})
if idle0 and abs(idle0['lowest']) > FLOOR_TOL: failures.append('idle: not standing on the floor (lowest %.3f)' % idle0['lowest'])

if against:
    # Both sides as the game sees them: this build's glb against the other glb.
    rig1, mesh1 = load(OUT / f"{spec['name']}.glb")
    if rig1.animation_data is None: rig1.animation_data_create()
    acts1 = {a.name: a for a in bpy.data.actions}
    samples = {(n, f): points(rig1, mesh1, acts1[n], f)[0] for (n, f) in samples}
    rig2, mesh2 = load(against)
    if rig2.animation_data is None: rig2.animation_data_create()
    acts2 = {a.name: a for a in bpy.data.actions}
    same = {}
    missing = sorted(set(ranges) ^ set(acts2))
    if missing: failures.append('clip sets differ: %s' % missing)
    for (name, f), pts in samples.items():
        if name not in acts2: continue
        if frames_of(acts2[name]) != ranges[name] and f == ranges[name][0]:
            failures.append(f'{name}: lengths differ')
        other, _ = points(rig2, mesh2, acts2[name], f)
        kd = KDTree(len(other))
        for i, p in enumerate(other): kd.insert(p, i)
        kd.balance()
        d = max(kd.find(p)[2] for p in pts)
        same[f'{name}@{f}'] = round(d, 4)
    report['_against'] = {'file': str(against), 'max_distance': same}
    worst = max(same.values()) if same else 0
    if worst > spec.get('against_tolerance', 0.01):
        failures.append(f'differs from {Path(against).name} by up to {worst:.3f} m')
report['_failures'] = failures
(work / 'measure.json').write_text(json.dumps(report, indent=1))
for k, v in report.items():
    if not k.startswith('_'): print('  ', k, v)
if against: print('   against', max(report['_against']['max_distance'].values()))
for f in failures: print('FAIL', f)
print('MEASURE', spec['name'], len([k for k in report if not k.startswith('_')]), 'clips failures=%d' % len(failures), flush=True)
