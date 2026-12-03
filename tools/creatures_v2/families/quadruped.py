"""Quadruped family (#356): every rat, from one skeleton and one set of clips.

Template joints are fractions of the raw shape's box (x of width, y of length front to back,
z of height); the head is toward -Y. Paint the body in side profile facing left (camera "left")
and from above ("top"). A rat's long thin tail is rebuilt from the painting (rebuild.py, spec
"rebuild" with bones tail1-3); the rest of the skeleton is then fitted to the body without it,
whose front-to-back span is TRUNK in the template's own fractions (nose tip to rump).
"""
from posing import plus, breathing, cycle, wave

LEGS = {  # side x, then (upper head, knee, ankle, toe) as (y, z)
    'front': [(-.20, .52), (-.22, .28), (-.23, .06), (-.30, .01)],
    'hind': [(.20, .55), (.14, .30), (.24, .08), (.16, .01)],
}
BONES = {
    'root': ((0, 0, 0), (0, 0, .2), None),
    'pelvis': ((0, .26, .58), (0, .08, .62), 'root'),
    'spine': ((0, .08, .62), (0, -.10, .64), 'pelvis'),
    'chest': ((0, -.10, .64), (0, -.24, .60), 'spine'),
    'neck': ((0, -.24, .60), (0, -.32, .64), 'chest'),
    'head': ((0, -.32, .64), (0, -.50, .45), 'neck'),
    'tail1': ((0, .28, .52), (0, .35, .40), 'pelvis'),
    'tail2': ((0, .35, .40), (0, .43, .22), 'tail1'),
    'tail3': ((0, .43, .22), (0, .50, .06), 'tail2'),
}
for kind, pts in LEGS.items():
    parent = 'chest' if kind == 'front' else 'pelvis'
    for side, sx in (('L', .28), ('R', -.28)):
        names = [f'{kind}_upper.{side}', f'{kind}_lower.{side}', f'{kind}_foot.{side}']
        for i, n in enumerate(names):
            (y0, z0), (y1, z1) = pts[i], pts[i + 1]
            BONES[n] = ((sx, y0, z0), (sx, y1, z1), parent if i == 0 else names[i - 1])
REACH = {'pelvis': .32, 'spine': .32, 'chest': .32, 'neck': .22, 'head': .26, 'tail1': .10, 'tail2': .08, 'tail3': .06}
THICK = {'pelvis': .26, 'spine': .26, 'chest': .24, 'neck': .17, 'head': .15, 'tail1': .06, 'tail2': .045, 'tail3': .03}
for n in list(BONES):
    if '_upper' in n: REACH[n], THICK[n] = .12, .08
    if '_lower' in n: REACH[n], THICK[n] = .09, .055
    if '_foot' in n: REACH[n], THICK[n] = .07, .045
TRUNK = (-.5, .37)
PAINTINGS = {'left': 'body-side.png', 'top': 'body-top.png'}
ROLES = {'rat': []}
HELD = []
BASE = ['idle', 'walk', 'run', 'attack', 'hurt', 'fall']


PLANT = {f'plant.{k}.{s}': (f'{k}_foot.{s}', 3) for k in ('front', 'hind') for s in 'LR'}   # paws stay put


def _legs(swing, lift):
    """Leg angles for when the paws are not planted (a fall): swing and fold, degrees."""
    p = {}
    for leg, s in swing.items():
        kind, side = leg.split('.')
        l = lift.get(leg, 0.0)
        p[f'{kind}_upper.{side}'] = (s, 0, 0)
        p[f'{kind}_lower.{side}'] = ((25 if kind == 'front' else -25) * l, 0, 0)
        p[f'{kind}_foot.{side}'] = ((-20 if kind == 'front' else 20) * l, 0, 0)
    return p


def _paws(offsets):
    """offsets: 'front.L' -> (forward, up) metres; forward is toward the head."""
    return {f'plant.{k}_loc': (0, -f, u) for k, (f, u) in offsets.items()}


def clips(ctx, role):
    H, D = ctx.height, ctx.length
    STAND = {}
    LEGS = ['front.L', 'front.R', 'hind.L', 'hind.R']

    def gait(ph, off, stride, lift):
        return _paws({k: (stride * wave(ph, o), lift * max(0.0, wave(ph, o + .25))) for k, o in off.items()})

    def walk(ph):                # diagonal pairs: front left with hind right
        off = {'front.L': 0, 'hind.R': 0, 'front.R': .5, 'hind.L': .5}
        return plus(gait(ph, off, .07 * D, .09 * H), tail1=(0, 0, 8 * wave(ph)), tail2=(0, 0, 8 * wave(ph, -.1)),
                    head=(0, 0, 3 * wave(ph)), root_loc=(0, 0, -.015 * H * abs(wave(ph, .25))))

    def run(ph):                 # bound: front pair, then hind pair; the back flexes
        off = {'front.L': 0, 'front.R': .08, 'hind.L': .5, 'hind.R': .58}
        return plus(gait(ph, off, .12 * D, .14 * H), spine=(8 * wave(ph), 0, 0), chest=(-6 * wave(ph), 0, 0),
                    tail1=(-10 * wave(ph), 0, 0), root_loc=(0, 0, -.03 * H * abs(wave(ph, .25))))
    CROUCH = {'root_loc': (0, .05 * D, -.12 * H), 'chest': (6, 0, 0), 'head': (-10, 0, 0)}
    BITE = plus(_paws({'front.L': (.07 * D, 0), 'front.R': (.05 * D, 0)}),
                root_loc=(0, -.10 * D, -.04 * H), neck=(-10, 0, 0), head=(25, 0, 0))
    FALLEN = {'feet': 0.0, 'root': (0, 88, 0), 'root_loc': (-.55 * H, 0, ctx.width * .42), 'head': (12, 0, 0),
              **_legs({'front.L': -40, 'front.R': -50, 'hind.L': 40, 'hind.R': 50}, {k: 1 for k in LEGS})}
    out = {
        'idle': [(0, STAND), (12, {'chest': (-2, 0, 0), 'head': (4, 0, 8), 'tail1': (0, 0, 6)}), (24, {'chest': (0, 0, 0), 'head': (0, 0, -4)}),
                 (36, {'chest': (-2, 0, 0), 'head': (2, 0, -8), 'tail1': (0, 0, -6)}), (48, STAND)],
        'walk': cycle(24, walk),
        'run': cycle(16, run),
        'attack': [(0, STAND), (5, CROUCH), (7, BITE), (11, plus(BITE, head=(18, 0, 0))), (18, STAND)],
        'hurt': [(0, STAND), (3, {'root_loc': (0, .05 * D, .03 * H), 'head': (-20, 0, 0), 'chest': (-8, 0, 0), 'tail1': (-8, 0, 0)}), (12, STAND)],
        'fall': [(0, STAND),
                 (5, plus(CROUCH, head=(15, 0, 0))),
                 (12, {'feet': 0.0, 'root': (0, 50, 0), 'root_loc': (-.15 * H, 0, .12 * H),
                       **_legs({'front.L': -30, 'front.R': -20, 'hind.L': 30, 'hind.R': 20}, {k: 1 for k in LEGS})}),
                 (18, FALLEN),
                 (24, plus(FALLEN, root=(0, 86, 0), head=(14, 0, 0)))],
    }
    return out
