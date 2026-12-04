"""Biped family (#356): every goblin, from one skeleton and one set of clips.

Template joints are fractions of the raw shape's box (x of its width, y of its depth, z of its
height) for a creature standing as the brief asks: feet flat and apart, arms clear of the body,
hands a hand-width out. A creature's spec may replace any joint with ones measured on its own
mesh ("joints", metres after the shift) and any reach ("reach", metres).
Clip names are the live fight's (combat_screen.gd, actor.gd STATIC_TIME), so a new model swaps
in without rule changes. Blow frames match STATIC_TIME: attack/heavy land at frame 7.
"""
from posing import plus, breathing, cycle, wave

BONES = {   # name: (head, tail, parent)
    'root': ((0, 0, 0), (0, 0, .14), None),
    'hips': ((0, 0, .46), (0, 0, .55), 'root'),
    'spine': ((0, 0, .55), (0, 0, .65), 'hips'),
    'chest': ((0, 0, .65), (0, 0, .76), 'spine'),
    'neck': ((0, 0, .76), (0, -.05, .80), 'chest'),
    'head': ((0, -.05, .80), (0, -.10, .98), 'neck'),
    'upper_arm.R': ((-.20, 0, .73), (-.28, 0, .57), 'chest'),
    'forearm.R': ((-.28, 0, .57), (-.32, -.12, .44), 'upper_arm.R'),
    'hand.R': ((-.32, -.12, .44), (-.34, -.18, .38), 'forearm.R'),
    'upper_arm.L': ((.20, 0, .73), (.28, 0, .57), 'chest'),
    'forearm.L': ((.28, 0, .57), (.32, -.12, .44), 'upper_arm.L'),
    'hand.L': ((.32, -.12, .44), (.34, -.18, .38), 'forearm.L'),
    'thigh.R': ((-.09, 0, .45), (-.11, -.03, .25), 'hips'),
    'shin.R': ((-.11, -.03, .25), (-.12, 0, .05), 'thigh.R'),
    'foot.R': ((-.12, 0, .05), (-.12, -.35, .01), 'shin.R'),
    'thigh.L': ((.09, 0, .45), (.11, -.03, .25), 'hips'),
    'shin.L': ((.11, -.03, .25), (.12, 0, .05), 'thigh.L'),
    'foot.L': ((.12, 0, .05), (.12, -.35, .01), 'shin.L'),
}
REACH = {'hips': .2, 'spine': .2, 'chest': .2, 'neck': .12, 'head': .16, 'upper_arm.R': .075, 'upper_arm.L': .075,
         'forearm.R': .08, 'forearm.L': .08, 'hand.R': .05, 'hand.L': .05, 'thigh.R': .12, 'thigh.L': .12,
         'shin.R': .1, 'shin.L': .1, 'foot.R': .08, 'foot.L': .08}          # fractions of height
THICK = {'hips': .10, 'spine': .10, 'chest': .11, 'neck': .05, 'head': .09, 'upper_arm.R': .04, 'upper_arm.L': .04,
         'forearm.R': .035, 'forearm.L': .035, 'hand.R': .03, 'hand.L': .03, 'thigh.R': .055, 'thigh.L': .055,
         'shin.R': .045, 'shin.L': .045, 'foot.R': .035, 'foot.L': .035}    # testbed body radius, fractions of height
PAINTINGS = {'front': 'body-front.png', 'back': 'body-back.png'}
HAND = 'hand.R'          # where a one-hand weapon is held; an off-hand shield or bow goes on hand.L
ROLES = {                # extra clips per goblin role (brief, #356)
    'goblin': [], 'guard': ['brace'], 'archer': ['draw'], 'drummer': ['drum'], 'trapper': ['snare'],
    'brute': ['heavy', 'wind-up', 'recover'], 'captain': ['heavy', 'wind-up', 'recover', 'horn', 'rally'],
    'king': ['plant'],
}
HELD = ['wind-up', 'recover', 'rally']   # rest poses held between actions (combat_screen _rest_pose)
PLANT = {'plant.L': ('foot.L', 3), 'plant.R': ('foot.R', 3)}    # feet stay put and flat; knees bend to suit
BASE = ['idle', 'walk', 'attack', 'hurt', 'fall']


def clips(ctx, role):
    H = ctx.height
    STAND = {}
    CROUCH = {'hips_loc': (0, 0, -.06 * H)}          # planted feet: the knees bend by themselves
    STRIDE, LIFT = .09 * H, .06 * H

    def walk(ph):                # feet slide back while down, lift and swing forward
        s = wave(ph)
        return {'plant.L_loc': (0, -STRIDE * s, LIFT * max(0.0, wave(ph, .25))),
                'plant.R_loc': (0, STRIDE * s, LIFT * max(0.0, -wave(ph, .25))),
                'upper_arm.L': (18 * s, 0, 0), 'upper_arm.R': (-18 * s, 0, 0),
                'hips_loc': (0, 0, -.015 * H * abs(wave(ph, .25))), 'chest': (4, 0, 5 * s)}
    UP = {'upper_arm.R': (-150, 0, 0), 'forearm.R': (-35, 0, 0), 'chest': (-8, 0, -15), 'head': (-5, 0, 10)}
    HIT = {'upper_arm.R': (-60, 0, 0), 'forearm.R': (-5, 0, 0), 'chest': (20, 0, 10), 'spine': (6, 0, 0), 'head': (-12, 0, 0),
           'hips_loc': (0, -.02 * H, -.02 * H)}
    DOWN = plus(HIT, **{'upper_arm.R': (-30, 0, 0), 'chest': (24, 0, 12)})
    out = {
        'idle': breathing(STAND, 2.5, 48),
        'walk': cycle(24, walk),
        'attack': [(0, STAND), (4, UP), (7, HIT), (11, DOWN), (18, STAND)],
        'hurt': [(0, STAND), (3, {'chest': (-14, 0, 0), 'head': (-18, 0, 0), 'spine': (-5, 0, 0), 'hips_loc': (0, .03 * H, 0),
                                  'upper_arm.R': (0, -25, 0), 'upper_arm.L': (0, 25, 0)}), (12, STAND)],
        'fall': [(0, STAND),
                 (5, plus(CROUCH, chest=(10, 0, 0), head=(10, 0, 0), **{'thigh.R': (-25, 0, 0), 'thigh.L': (-25, 0, 0),
                                                                         'shin.R': (35, 0, 0), 'shin.L': (35, 0, 0)})),
                 (12, {'feet': 0.0, 'root': (-50, 0, 0), 'hips_loc': (0, 0, -.06 * H), 'thigh.R': (-30, 0, 0), 'thigh.L': (-20, 0, 0),
                       'shin.R': (40, 0, 0), 'shin.L': (30, 0, 0), 'chest': (-10, 0, 0), 'upper_arm.R': (0, -50, 0), 'upper_arm.L': (0, 50, 0)}),
                 (18, {'feet': 0.0, 'root': (-88, 0, 0), 'root_loc': (0, 0, .09 * H), 'head': (-25, 0, 10), 'thigh.R': (-10, 0, 0),
                       'shin.R': (10, 0, 0), 'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0)}),
                 (21, {'feet': 0.0, 'root': (-85, 0, 0), 'root_loc': (0, 0, .1 * H), 'head': (-20, 0, 10), 'thigh.R': (-10, 0, 0),
                       'shin.R': (10, 0, 0), 'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0)}),
                 (26, {'feet': 0.0, 'root': (-88, 0, 0), 'root_loc': (0, 0, .09 * H), 'head': (-25, 0, 15), 'thigh.R': (-10, 0, 0),
                       'shin.R': (10, 0, 0), 'upper_arm.R': (0, -75, 0), 'upper_arm.L': (0, 70, 0)})],
    }
    extra = set(sum(ROLES.values(), [])) if role == 'all' else set(ROLES.get(role, []))
    if 'brace' in extra:        # shield up in front (the wrist turns it back to face forward), weapon cocked, low
        B = plus(CROUCH, **{'upper_arm.L': (-75, 0, -15), 'forearm.L': (-40, 0, 0), 'hand.L': (95, 0, 0), 'upper_arm.R': (-110, 0, 0),
                            'forearm.R': (-45, 0, 0), 'chest': (12, 0, 5), 'head': (-10, 0, 0)})
        out['brace'] = [(0, STAND), (6, B), (16, plus(B, chest=(10, 0, 5))), (24, STAND)]
    if 'draw' in extra:         # bow arm out, string hand back to the cheek
        NOCK = {'upper_arm.L': (-85, 0, -10), 'forearm.L': (-5, 0, 0), 'upper_arm.R': (-80, 0, 20), 'forearm.R': (-60, 0, 0), 'chest': (0, 0, -20)}
        FULL = plus(NOCK, **{'upper_arm.R': (-85, 0, 55), 'forearm.R': (-130, 0, 0), 'head': (5, 0, 15)})
        out['draw'] = [(0, STAND), (8, NOCK), (16, FULL), (19, plus(FULL, **{'forearm.R': (-90, 0, 0)})), (24, STAND)]
    if 'drum' in extra:         # both beaters, right then left (frame 11 shows a beat)
        # The hands work at the height of the drum's top skin (raised, then down onto it).
        UPR = {'upper_arm.R': (-80, 0, 0), 'forearm.R': (-80, 0, 0), 'upper_arm.L': (-50, 0, 0), 'forearm.L': (-55, 0, 0), 'chest': (5, 0, 0)}
        UPL = {'upper_arm.L': (-80, 0, 0), 'forearm.L': (-80, 0, 0), 'upper_arm.R': (-50, 0, 0), 'forearm.R': (-55, 0, 0), 'chest': (5, 0, 0)}
        HITR = plus(UPR, **{'upper_arm.R': (-50, 0, 0), 'forearm.R': (-55, 0, 0)})
        HITL = plus(UPL, **{'upper_arm.L': (-50, 0, 0), 'forearm.L': (-55, 0, 0)})
        # Wrists rolled so the beaters (held like knives, pointing out of the fist) point inward and
        # strike the skin between the hands instead of standing upright.
        WR = {'hand.R': (0, 0, 90), 'hand.L': (0, 0, -90)}     # about the hanging hand's own length
        UPR, UPL, HITR, HITL = (plus(P_, **WR) for P_ in (UPR, UPL, HITR, HITL))
        out['drum'] = [(0, STAND), (5, UPR), (8, HITR), (11, HITL), (14, UPR), (17, HITR), (24, STAND)]
    if 'snare' in extra:        # low throw of the snare (frame 9)
        BACK_ = plus(CROUCH, **{'upper_arm.R': (40, 0, 0), 'forearm.R': (-20, 0, 0), 'chest': (20, 0, -20)})
        THROW = plus(CROUCH, **{'upper_arm.R': (-80, 0, 0), 'forearm.R': (0, 0, 0), 'chest': (25, 0, 15)})
        out['snare'] = [(0, STAND), (6, BACK_), (9, THROW), (18, STAND)]
    if 'heavy' in extra:        # two-handed overhead slam, lands at frame 7
        RAISE = {'upper_arm.R': (-165, 0, 10), 'upper_arm.L': (-165, 0, -10), 'forearm.R': (-30, 0, 0), 'forearm.L': (-30, 0, 0),
                 'chest': (-12, 0, 0), 'spine': (-5, 0, 0)}
        SLAM = plus(CROUCH, **{'upper_arm.R': (-55, 0, 10), 'upper_arm.L': (-55, 0, -10), 'forearm.R': (-5, 0, 0),
                               'forearm.L': (-5, 0, 0), 'chest': (30, 0, 0), 'spine': (10, 0, 0), 'head': (-20, 0, 0)})
        out['heavy'] = [(0, STAND), (4, RAISE), (7, SLAM), (11, plus(SLAM, chest=(34, 0, 0))), (18, STAND)]
    if 'wind-up' in extra:      # held while the big blow gathers
        W = {'upper_arm.R': (-150, 0, 15), 'upper_arm.L': (-150, 0, -15), 'forearm.R': (-45, 0, 0), 'forearm.L': (-45, 0, 0),
             'chest': (-12, 0, -10), 'spine': (-5, 0, 0), 'plant.R_loc': (0, .08 * H, 0), 'plant.L_loc': (0, -.05 * H, 0),
             'hips_loc': (0, 0, -.02 * H)}
        out['wind-up'] = breathing(W, 3.0)
    if 'recover' in extra:      # bent over, hands on knees, catching breath (held)
        R = plus(CROUCH, **{'chest': (30, 0, 0), 'spine': (12, 0, 0), 'head': (-25, 0, 0), 'upper_arm.R': (-35, 0, 0),
                            'upper_arm.L': (-35, 0, 0), 'forearm.R': (-10, 0, 0), 'forearm.L': (-10, 0, 0)})
        out['recover'] = breathing(R, 4.0)
    if 'horn' in extra:         # horn to the mouth, head back (frame 6)
        HORN = {'upper_arm.L': (-95, 0, 35), 'forearm.L': (-115, 0, 0), 'head': (-20, 0, 0), 'chest': (-8, 0, 0)}
        out['horn'] = [(0, STAND), (6, HORN), (18, plus(HORN, head=(-24, 0, 0))), (24, STAND)]
    if 'rally' in extra:        # weapon raised high, held while the captain rallies (a rest pose, like wind-up)
        RALLY = {'upper_arm.R': (-170, 0, 0), 'forearm.R': (-10, 0, 0), 'chest': (-10, 0, 0), 'head': (-15, 0, 0)}
        out['rally'] = breathing(RALLY, 3.0)
    if 'plant' in extra:        # staff raised and planted (frame 7)
        LIFT = {'upper_arm.R': (-65, 0, 0), 'forearm.R': (-30, 0, 0), 'chest': (-5, 0, 0)}
        PLANT = plus(CROUCH, **{'upper_arm.R': (-25, 0, 0), 'forearm.R': (-10, 0, 0), 'chest': (15, 0, 0), 'head': (-10, 0, 0)})
        out['plant'] = [(0, STAND), (4, LIFT), (7, PLANT), (18, STAND)]
    return out
