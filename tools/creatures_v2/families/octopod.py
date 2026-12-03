"""Eight-leg family (#356): every spider, from one skeleton and one set of clips.

Template joints are fractions of the raw shape's box (x of width, y of length, z of height),
head toward -Y. Paint the body from above and in front ("high_front") and from below and behind
("low_back"). Legs are rebuilt by hand to the painted proportions; each has three segments.
"""
from posing import plus, cycle, wave

TIPS = [(.30, -.48), (.48, -.18), (.48, .14), (.32, .44)]     # leg tips (x, y), left side; z 0
ROOTS = [(.05, -.16), (.06, -.10), (.06, -.04), (.05, .02)]   # where they leave the body, z .5
BONES = {
    'root': ((0, 0, 0), (0, 0, .2), None),
    'body': ((0, .02, .52), (0, -.20, .52), 'root'),
    'abdomen': ((0, .02, .54), (0, .46, .58), 'body'),
    'fangs': ((0, -.20, .46), (0, -.26, .30), 'body'),
}
for i, ((tx, ty), (rx, ry)) in enumerate(zip(TIPS, ROOTS), 1):
    for side, s in (('L', 1), ('R', -1)):
        a = (s * rx, ry, .50)
        k = (s * (rx + .40 * (tx - rx)), ry + .40 * (ty - ry), .80)
        an = (s * (rx + .80 * (tx - rx)), ry + .80 * (ty - ry), .32)
        t = (s * tx, ty, .0)
        BONES[f'leg{i}_a.{side}'] = (a, k, 'body')
        BONES[f'leg{i}_b.{side}'] = (k, an, f'leg{i}_a.{side}')
        BONES[f'leg{i}_c.{side}'] = (an, t, f'leg{i}_b.{side}')
REACH = {'body': .34, 'abdomen': .48, 'fangs': .10}
THICK = {'body': .20, 'abdomen': .30, 'fangs': .05}
for n in list(BONES):
    if '_a.' in n: REACH[n], THICK[n] = .10, .05
    if '_b.' in n: REACH[n], THICK[n] = .09, .04
    if '_c.' in n: REACH[n], THICK[n] = .08, .028
PAINTINGS = {'high_front': 'body-top.png', 'low_back': 'body-under.png'}
ROLES = {'small': [], 'spider': ['web', 'venom'], 'broodmother': ['web', 'venom', 'call']}
HELD = []
BASE = ['idle', 'walk', 'attack', 'hurt', 'fall']
GROUP_A = ['1.L', '2.R', '3.L', '4.R']
PLANT = {f'plant.{i}.{s}': (f'leg{i}_c.{s}', 3) for i in range(1, 5) for s in 'LR'}   # leg tips stay put
LEGS = [f'{i}.{s}' for i in range(1, 5) for s in 'LR']


def _legs(lift=None, curl=None):
    """Leg angles for when the tips are not planted (a fall): lift raises a leg, curl folds it
    (negative folds it up and in over the body), degrees; mirrored for the right side."""
    p = {}
    for i in range(1, 5):
        for side, s in (('L', 1), ('R', -1)):
            k = f'{i}.{side}'
            l = (lift or {}).get(k, 0.0); c = (curl or {}).get(k, 0.0)
            if l: p[f'leg{i}_a.{side}'] = (0, -s * l, 0)
            if c:
                p[f'leg{i}_b.{side}'] = (0, s * c, 0); p[f'leg{i}_c.{side}'] = (0, s * c * 1.2, 0)
    return p


def _tips(offsets):
    """offsets: '1.L' -> (forward, out, up) metres; forward is toward the head, out away from the body."""
    p = {}
    for k, (f, o, u) in offsets.items():
        p[f'plant.{k}_loc'] = (o if k.endswith('L') else -o, -f, u)
    return p


def clips(ctx, role):
    H, D = ctx.height, ctx.length
    STAND = {}

    def walk(ph):                # alternating tetrapod: four legs down while four swing
        off = {k: (0 if k in GROUP_A else .5) for k in LEGS}
        tips = _tips({k: (.06 * D * wave(ph, o), 0, .14 * H * max(0.0, wave(ph, o + .25))) for k, o in off.items()})
        return plus(tips, root_loc=(0, 0, .02 * H * abs(wave(ph, .25))), abdomen=(3 * wave(ph), 0, 0))
    REAR = plus(_tips({'1.L': (.05 * D, 0, .55 * H), '1.R': (.05 * D, 0, .55 * H), '2.L': (0, 0, .15 * H), '2.R': (0, 0, .15 * H)}),
                body=(-16, 0, 0), root_loc=(0, .04 * D, .14 * H))
    STRIKE = plus(_tips({'1.L': (.14 * D, 0, .10 * H), '1.R': (.14 * D, 0, .10 * H)}),
                  body=(10, 0, 0), fangs=(25, 0, 0), root_loc=(0, -.08 * D, -.03 * H))
    DEAD = plus(_legs(lift={k: 35 for k in LEGS}, curl={k: -65 for k in LEGS}), feet=0.0, root_loc=(0, 0, -.28 * H), abdomen=(-8, 0, 0))
    out = {
        'idle': [(0, STAND), (24, {'abdomen': (4, 0, 0), 'root_loc': (0, 0, -.025 * H)}), (48, STAND)],
        'walk': cycle(24, walk),
        'attack': [(0, STAND), (4, REAR), (7, STRIKE), (11, plus(STRIKE, fangs=(10, 0, 0))), (18, STAND)],
        'hurt': [(0, STAND), (3, plus(_tips({k: (0, -.03 * D, .04 * H) for k in LEGS}), body=(-10, 0, 0), root_loc=(0, .05 * D, .05 * H))),
                 (12, STAND)],
        'fall': [(0, STAND), (5, plus(REAR, root_loc=(0, .02 * D, .08 * H))), (12, DEAD), (24, plus(DEAD, abdomen=(-12, 0, 0)))],
    }
    extra = set(sum(ROLES.values(), [])) if role == 'all' else set(ROLES.get(role, []))
    if 'web' in extra:           # spinnerets up, hind legs draw the silk (frame 6)
        SPIN = plus(_tips({'4.L': (-.08 * D, 0, .2 * H), '4.R': (-.08 * D, 0, .2 * H)}), abdomen=(30, 0, 0), body=(6, 0, 0),
                    root_loc=(0, 0, -.04 * H))
        out['web'] = [(0, STAND), (6, SPIN), (12, plus(SPIN, abdomen=(22, 0, 0))), (18, STAND)]
    if 'venom' in extra:         # fangs drive in at frame 7
        out['venom'] = [(0, STAND), (4, plus(REAR, fangs=(-15, 0, 0))), (7, plus(STRIKE, fangs=(35, 0, 0))), (12, STRIKE), (18, STAND)]
    if 'call' in extra:          # rears up high, front legs raised (frame 9)
        CALL = plus(_tips({'1.L': (.08 * D, .05 * D, .8 * H), '1.R': (.08 * D, .05 * D, .8 * H), '2.L': (.03 * D, 0, .4 * H),
                           '2.R': (.03 * D, 0, .4 * H)}), body=(-28, 0, 0), abdomen=(30, 0, 0), root_loc=(0, .06 * D, .2 * H))
        out['call'] = [(0, STAND), (9, CALL), (18, plus(CALL, abdomen=(24, 0, 0))), (24, STAND)]
    return out
