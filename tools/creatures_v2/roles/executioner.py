"""The Executioner's clips (owner, 2026-12-02), moved here unchanged from tools/executioner_3d/rig.py
so the shared pipeline reproduces him. Hands-mode axe poses: ('hands', right_fist, left_fist,
blade_normal), post-shift metres; the hands hold the axe through IK and are baked on export."""
from mathutils import Vector
from posing import plus, hands, breathing, N

HELD = ['wind-up', 'wind-up-left', 'wind-up-right', 'wind-up-back', 'wind-up-brace', 'recover', 'pinned']


def clips(ctx):
    P = ctx.poser; R0, H0, N0, SPAN = ctx.R0, ctx.H0, ctx.N0, P.SPAN
    mirror = P.mirror
    STAND = {}
    FLAT = (0, -.6, .8)    # a sweep's blade, tilted toward the party so it reads from in front
    WIND_R = {'axe': hands((-.20, -.20, 1.10), (-.30, .05, 1.25), FLAT),
              'chest': (-5, 0, -40), 'spine': (0, 0, -10), 'head': (0, 0, 25), 'thigh.R': (-8, 0, 0)}
    WIND_L = mirror(WIND_R)
    CROUCH = {'hips_loc': (0, 0, -.12), 'thigh.R': (-30, 0, 0), 'thigh.L': (-30, 0, 0), 'shin.R': (40, 0, 0), 'shin.L': (40, 0, 0)}
    WIND_BACK = plus(CROUCH, axe=hands((-.10, -.35, .95), (-.30, -.05, 1.0), (0, 0, 1)),
                     chest=(20, 0, -40), spine=(5, 0, -10), head=(-20, 0, 35))
    WIND_BRACE = {'axe': (Vector((-.20, -.38, 1.15)), N(1, 0, -.1), Vector((0, 1, 0)), .55), 'hips_loc': (0, -.05, -.04),
                  'chest': (25, 0, 10), 'spine': (10, 0, 0), 'head': (-25, 0, -5), 'thigh.R': (-20, 0, 0), 'shin.R': (15, 0, 0),
                  'thigh.L': (10, 0, 0)}
    ATTACK_UP = {'axe': hands((-.15, -.20, 1.20), (-.22, .06, 1.42), (-1, 0, 0)), 'chest': (-8, 0, -10), 'head': (5, 0, 8)}
    ATTACK_HIT = {'axe': hands((0, -.25, 1.08), (.12, -.52, 1.0), (1, 0, 0)), 'chest': (25, 0, 5), 'spine': (10, 0, 0), 'head': (-15, 0, 0)}
    ATTACK_DOWN = {'axe': hands((.05, -.25, 1.0), (.15, -.48, .92), (1, 0, 0)), 'chest': (28, 0, 5), 'spine': (10, 0, 0),
                   'head': (-18, 0, 0), 'hips_loc': (0, 0, -.04)}
    SWEEP = [(4, {'axe': hands((0, -.30, 1.12), (-.20, -.45, 1.15), FLAT), 'chest': (5, 0, -25), 'head': (0, 0, 20)}),
             (7, {'axe': hands((.02, -.22, 1.12), (.08, -.50, 1.10), FLAT), 'chest': (8, 0, -10), 'spine': (0, 0, 0)}),
             (11, {'axe': hands((.15, -.25, 1.05), (.42, -.25, 1.05), FLAT), 'chest': (5, 0, 25), 'spine': (0, 0, 10), 'head': (0, 0, -15)})]
    SWEEP_R = [(0, WIND_R)] + SWEEP + [(18, STAND)]

    def lowered(p, dz):
        q = plus(CROUCH, **{k: v for k, v in p.items()})
        _, r, l, n = q['axe']; q['axe'] = hands(r + Vector((0, 0, dz)), l + Vector((0, 0, dz)), n)
        q['chest'] = (q.get('chest', (0, 0, 0))[0] + 15, q.get('chest', (0, 0, 0))[1], q.get('chest', (0, 0, 0))[2])
        q['head'] = (-20, 0, -q['chest'][2] * .8)
        return q

    SWEEP_BACK = [(0, WIND_BACK)] + [(f, lowered(p, -.2)) for f, p in SWEEP] + [(18, STAND)]
    CHARGE = [(0, WIND_BRACE),
              (5, plus(WIND_BRACE, root_loc=(0, -.25, 0), chest=(30, 0, 10))),
              (7, plus(WIND_BRACE, root_loc=(0, -.40, 0), chest=(32, 0, 5), axe=(Vector((-.20, -.45, 1.15)), N(1, 0, -.1), Vector((0, 1, 0)), .55))),
              (12, plus(WIND_BRACE, root_loc=(0, -.15, 0))),
              (18, STAND)]
    RECOVER = {'axe': (Vector((.05, -.35, 1.32)), N(.05, -.25, -1), Vector((-1, 0, 0)), .12), 'chest': (15, 0, 0), 'spine': (8, 0, 0), 'head': (-10, 0, 0)}
    PINNED = {'hips': (-8, 0, 0), 'chest': (-10, 0, 0), 'head': (-20, 0, 0),
              'axe': (R0 + Vector((0, 0, .08)), H0, N0, SPAN)}

    def jitter(pose):
        out = []
        for i, (yaw, roll, dz) in enumerate([(0, 0, 0), (6, 8, .03), (-4, -6, -.02), (5, 4, .02), (0, 0, 0)]):
            q = dict(pose)
            q['chest'] = (pose['chest'][0], roll * .5, yaw); q['head'] = (pose['head'][0], roll, -yaw)
            rf, h, n, apart = pose['axe']; q['axe'] = (rf + Vector((0, 0, dz)), h, n, apart)
            out.append((i * 6, q))
        return out

    WALK = []
    for f, sign, lift in [(0, 1, 0), (6, 0, 1), (12, -1, 0), (18, 0, -1), (24, 1, 0)]:
        p = {'thigh.L': (-20 * sign, 0, 0), 'thigh.R': (20 * sign, 0, 0), 'hips_loc': (0, 0, -.02 if sign else .02),
             'chest': (3, 0, 4 * sign)}
        if lift > 0: p['shin.R'] = (35, 0, 0); p['thigh.R'] = (-10, 0, 0)
        if lift < 0: p['shin.L'] = (35, 0, 0); p['thigh.L'] = (-10, 0, 0)
        if sign > 0: p['shin.R'] = (15, 0, 0)
        if sign < 0: p['shin.L'] = (15, 0, 0)
        WALK.append((f, p))

    FALL6 = (6, {'ik': 0.0, 'hips_loc': (0, 0, -.12), 'thigh.R': (-35, 0, 0), 'thigh.L': (-35, 0, 0), 'shin.R': (60, 0, 0), 'shin.L': (60, 0, 0),
                 'chest': (10, 0, 0), 'upper_arm.R': (0, -30, 0), 'upper_arm.L': (0, 30, 0),
                 'axe': (R0 + Vector((.1, -.15, -.06)), N(1, -.3, -.05), N0, SPAN)})
    FALL12 = (12, {'ik': 0.0, 'root': (-45, 0, 0), 'hips_loc': (0, 0, -.10), 'thigh.R': (-25, 0, 0), 'thigh.L': (-25, 0, 0), 'shin.R': (40, 0, 0),
                   'shin.L': (40, 0, 0), 'chest': (-10, 0, 0), 'head': (-15, 0, 0), 'upper_arm.R': (0, -60, 0), 'upper_arm.L': (0, 60, 0),
                   'axe': (Vector((-.05, -.65, .14)), N(1, -.35, 0), N(0, .15, 1), SPAN)})
    FALL = [(0, {}),
            # The knees bend as the hips drop, so his feet stay on the floor (2026-12-02 fix).
            (3, {'ik': 1.0, 'hips_loc': (0, 0, -.05), 'chest': (5, 0, 0), 'thigh.R': (-15, 0, 0), 'thigh.L': (-15, 0, 0),
                 'shin.R': (28, 0, 0), 'shin.L': (28, 0, 0)}),
            FALL6,
            # The axe tips over in an arc and lands flat beside him, never through the floor (2026-12-02 fix).
            (9, plus(P.blend(FALL6[1], FALL12[1], .5), axe=(Vector((0, -.55, .45)), N(1, -.3, -.05), N(0, 1, 1), SPAN))),
            FALL12,
            (17, {'ik': 0.0, 'root': (-88, 0, 0), 'root_loc': (0, 0, .2), 'chest': (-5, 0, 0), 'head': (-25, 0, 10),
                  'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0), 'thigh.R': (-10, 0, 0), 'shin.R': (10, 0, 0),
                  'axe': (Vector((-.05, -.70, .04)), N(1, -.4, 0), Vector((0, 0, 1)), SPAN)}),
            (20, {'ik': 0.0, 'root': (-84, 0, 0), 'root_loc': (0, 0, .22), 'chest': (-5, 0, 0), 'head': (-20, 0, 10),
                  'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0), 'thigh.R': (-10, 0, 0), 'shin.R': (10, 0, 0),
                  'axe': (Vector((-.05, -.70, .07)), N(1, -.4, 0), Vector((0, 0, 1)), SPAN)}),
            (26, {'ik': 0.0, 'root': (-88, 0, 0), 'root_loc': (0, 0, .2), 'chest': (-5, 0, 0), 'head': (-25, 0, 15),
                  'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0), 'thigh.R': (-10, 0, 0), 'shin.R': (10, 0, 0),
                  'axe': (Vector((-.05, -.70, .04)), N(1, -.4, 0), Vector((0, 0, 1)), SPAN)})]

    return {
        'idle': breathing(STAND, 2.0, 48),
        'walk': WALK,
        'attack': [(0, STAND), (4, ATTACK_UP), (7, ATTACK_HIT), (11, ATTACK_DOWN), (18, STAND)],
        'heavy': SWEEP_R,
        'heavy-right': SWEEP_R,
        'heavy-left': [(f, mirror(p)) for f, p in SWEEP_R],
        'heavy-back': SWEEP_BACK,
        'heavy-brace': CHARGE,
        'wind-up': breathing(WIND_R, 3.0),
        'wind-up-right': breathing(WIND_R, 3.0),
        'wind-up-left': breathing(WIND_L, 3.0),
        'wind-up-back': breathing(WIND_BACK, 3.0),
        'wind-up-brace': breathing(WIND_BRACE, 3.0),
        'hurt': [(0, STAND), (3, {'chest': (-12, 0, 0), 'head': (-15, 0, 0), 'spine': (-5, 0, 0), 'hips_loc': (0, .04, 0),
                                  'axe': (R0 + Vector((0, .05, .04)), H0, N0, SPAN)}), (12, STAND)],
        'recover': breathing(RECOVER, 4.0),
        'pinned': jitter(PINNED),
        'fall': FALL,
    }
