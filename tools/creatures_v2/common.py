"""Shared by every step of the creature pipeline (#356): spec loading, paths and view cameras.

Plain Python, so both Blender scripts and the OpenCV atlas step can import it.

A creature is described by one JSON spec (tools/creatures_v2/specs/<id>.json, or a testbed's
generated spec). Every path in a spec is relative to the repository root. Steps write into the
spec's "work" folder; only the final step writes into "out".

Axes (Blender, metres): the creature faces -Y, +X is its left, +Z is up, feet on z=0. The glTF
export turns that into Godot's +Z front, y up.
"""
import json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOOLS = Path(__file__).resolve().parent
if str(TOOLS) not in sys.path:
    sys.path.insert(0, str(TOOLS))


def props_of(spec):
    """Carried things ready to build: a prop still waiting for its approved painting says "todo": true."""
    return [p for p in spec.get('props', []) if not p.get('todo')]


def load_spec(path):
    path = Path(path)
    if not path.is_absolute():
        path = (ROOT / path) if (ROOT / path).exists() else (TOOLS / 'specs' / (str(path) + '.json'))
    spec = json.loads(path.read_text())
    spec['_path'] = str(path)
    return spec


def rel(p):
    """A spec path (relative to the repository root) as an absolute Path."""
    p = Path(p)
    return p if p.is_absolute() else ROOT / p


def work_dir(spec):
    d = rel(spec['work']); d.mkdir(parents=True, exist_ok=True)
    parts = d.relative_to(ROOT).parts if d.is_relative_to(ROOT) else ()
    if len(parts) >= 2 and parts[0] == 'build':
        gd = ROOT / 'build' / parts[1]                 # Godot must never import working files
        if not (gd / '.gdignore').exists():
            (gd / '.gdignore').write_text('')
    return d


def out_dir(spec):
    d = rel(spec['out']); d.mkdir(parents=True, exist_ok=True); return d


# ---- Views. A view is where the painter stood: `facing` points from the creature toward the
# viewer, `up` is the painting's up. Painting x grows along right = up x facing, y grows down.
CAMERAS = {
    'front':  {'facing': (0, -1, 0), 'up': (0, 0, 1)},      # straight on (goblins)
    'back':   {'facing': (0, 1, 0), 'up': (0, 0, 1)},       # straight from behind
    'left':   {'facing': (1, 0, 0), 'up': (0, 0, 1)},       # its left flank: head on the painting's left
    'right':  {'facing': (-1, 0, 0), 'up': (0, 0, 1)},      # its right flank: head on the painting's right
    'top':    {'facing': (0, 0, 1), 'up': (0, -1, 0)},      # from directly above, head at the top
    'bottom': {'facing': (0, 0, -1), 'up': (0, -1, 0)},     # from below, head at the top
    'high_front': {'facing': (0, -0.6, 0.8), 'up': (0, 0.8, 0.6)},   # spiders: above and in front
    'low_back':   {'facing': (0, 0.6, -0.8), 'up': (0, 0.8, 0.6)},   # spiders: below and behind
}


def _norm(v):
    l = math.sqrt(sum(a * a for a in v)); return tuple(a / l for a in v)


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _dot(a, b):
    return sum(x * y for x, y in zip(a, b))


def camera(spec_or_name):
    """(facing, up, right) unit vectors for a camera name or {'facing', 'up'} dict."""
    c = CAMERAS[spec_or_name] if isinstance(spec_or_name, str) else spec_or_name
    f = _norm(c['facing']); up = _norm(c['up'])
    up = _norm(tuple(u - f_ * _dot(up, f) for u, f_ in zip(up, f)))
    return f, up, _cross(up, f)


def project(p, cam):
    """A point -> (u, v) on that view's picture plane (metres; v up)."""
    f, up, right = camera(cam)
    return _dot(p, right), _dot(p, up)


def box_bounds(box, cam):
    """Bounds (u0, u1, v0, v1) of a box's eight corners seen from a view. `box` is
    ((x0, y0, z0), (x1, y1, z1)): the raw shape's normalised box, which the painting spans."""
    (x0, y0, z0), (x1, y1, z1) = box
    pts = [project((x, y, z), cam) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
    us = [p[0] for p in pts]; vs = [p[1] for p in pts]
    return min(us), max(us), min(vs), max(vs)


def in_poly(x, y, poly):
    inside = False
    for i in range(len(poly)):
        (x1, y1), (x2, y2) = poly[i], poly[i - 1]
        if (y1 > y) != (y2 > y) and x < (x2 - x1) * (y - y1) / (y2 - y1) + x1:
            inside = not inside
    return inside


def blender_args():
    return sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
