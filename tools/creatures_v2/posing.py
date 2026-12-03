"""Pose language shared by every family and role (#356). Runs inside Blender.

A pose is a dict:
  "<bone>": (x, y, z)     rotation in degrees about the ARMATURE axes, applied at that bone's head
                          (+X tips a hanging limb backward and a standing spine forward; +Z turns
                          the front toward the creature's left);
  "<bone>_loc": (x, y, z) offset in metres (armature axes), e.g. "hips_loc", "root_loc";
  "<prop>": for a two-hand prop, ("hands", lead_fist, anchor_fist, blade_normal) or
            (lead_fist, haft_dir, blade_normal, fists_apart); a one-hand prop is just a bone;
  "ik":     0..1, how firmly both hands hold a two-hand prop;
  "plant.<foot>_loc": where a planted foot goes (metres from where it stands at rest);
  "feet":   0..1, how firmly the feet stay planted (0 lets the legs follow their own angles, as
            in a fall). While planted, leg angles in the pose are ignored: the legs reach for
            the plants, so the body can crouch, rear and lunge without feet sinking or floating.
A clip is a list of (frame, pose) keys at 24 fps; every frame between keys is eased and keyed.
"""
import math
from mathutils import Vector, Matrix, Euler

FPS = 24


def frame_of(h, n):
    h = Vector(h).normalized(); n = Vector(n); n = (n - h * n.dot(h)).normalized()
    return Matrix((h, n, h.cross(n))).transposed()


def euler(deg):
    return Euler([math.radians(a) for a in deg], 'XYZ').to_matrix()


def N(*v):
    return Vector(v).normalized()


def plus(base, **extra):
    p = dict(base); p.update(extra); return p


def hands(r, l, n):
    return ('hands', Vector(r), Vector(l), Vector(n))


class Poser:
    """Applies poses to one rig. `held` is the two-hand prop, if any:
    {'name', 'lead': 'R', 'anchor': 'L', 'R0', 'L0', 'H0', 'N0'} (post-shift metres)."""

    def __init__(self, rig, held=None, mirror_x=0.0, plants=()):
        self.rig = rig; self.held = held; self.mirror_x = mirror_x
        self.plants = list(plants)           # [(plant bone, IK bone)]
        self.REST = {pb.name: pb.bone.matrix_local.to_3x3() for pb in rig.pose.bones}
        self.HEAD = {pb.name: pb.bone.head_local.copy() for pb in rig.pose.bones}
        if held:
            self.B0 = frame_of(held['H0'], held['N0'])
            self.SPAN = (held['R0'] - held['L0']).length
            self.REST_PROP = (held['R0'], held['H0'], held['N0'], self.SPAN)

    def local_rot(self, name, D):
        R = self.REST[name]
        return (R.inverted() @ D @ R).to_quaternion()

    def apply(self, p):
        rig = self.rig; prop = self.held['name'] if self.held else None
        for pb in rig.pose.bones:
            pb.location = (0, 0, 0); pb.rotation_quaternion = (1, 0, 0, 0)
        for plant, leg in self.plants:
            rig.pose.bones[leg].constraints['IK'].influence = p.get('feet', 1.0)
        for name, val in p.items():
            if name in rig.pose.bones and name != prop:
                rig.pose.bones[name].rotation_quaternion = self.local_rot(name, euler(val))
        for key, val in p.items():
            if key.endswith('_loc') and key[:-4] in rig.pose.bones:
                name = key[:-4]
                rig.pose.bones[name].location = self.REST[name].inverted() @ Vector(val)
        if not prop:
            return
        h_ = self.held; lead, anchor = h_['lead'], h_['anchor']
        spec = p.get(prop, self.REST_PROP)
        if spec[0] == 'hands':                     # the haft runs from the lead fist to the anchor fist
            _, rf, lf, n = spec; rf = Vector(rf); h = Vector(lf) - rf; apart = h.length
        else:
            rf, h, n, apart = spec
        h = Vector(h).normalized(); D = frame_of(h, n) @ self.B0.inverted()
        origin = Vector(rf) + h * self.SPAN        # the prop bone sits at the rest anchor-fist point
        ab = rig.pose.bones[prop]
        ab.rotation_quaternion = self.local_rot(prop, D)
        ab.location = self.REST[prop].inverted() @ (origin - self.HEAD[prop])
        g = rig.pose.bones['grip.' + anchor]
        g.location = self.REST['grip.' + anchor].inverted() @ (self.B0 @ Vector((apart - self.SPAN, 0, 0)))
        for side in (lead, anchor):
            rig.pose.bones['hand.' + side].constraints['IK'].influence = p.get('ik', 1.0)

    def key(self, f):
        for pb in self.rig.pose.bones:
            pb.keyframe_insert('location', frame=f); pb.keyframe_insert('rotation_quaternion', frame=f)
        if self.held:
            for side in (self.held['lead'], self.held['anchor']):
                self.rig.pose.bones['hand.' + side].constraints['IK'].keyframe_insert('influence', frame=f)
        for plant, leg in self.plants:
            self.rig.pose.bones[leg].constraints['IK'].keyframe_insert('influence', frame=f)

    # ---- between keys ----
    def to_hands(self, spec):
        if spec[0] == 'hands':
            return Vector(spec[1]), Vector(spec[2]), Vector(spec[3])
        rf, h, n, apart = spec
        return Vector(rf), Vector(rf) + Vector(h).normalized() * apart, Vector(n)

    def blend(self, a, b, t):
        """Angles and offsets straight across; a held prop by its two fists, so both stay within
        reach on the way instead of the prop swinging through a shortcut."""
        out = {}; prop = self.held['name'] if self.held else None
        for k in set(a) | set(b):
            if k == prop:
                ra, la, na = self.to_hands(a.get(k, self.REST_PROP)); rb, lb, nb = self.to_hands(b.get(k, self.REST_PROP))
                n = na.normalized().lerp(nb.normalized(), t)
                out[k] = ('hands', ra.lerp(rb, t), la.lerp(lb, t), n if n.length > .2 else nb)
            elif k in ('ik', 'feet'):
                out[k] = a.get(k, 1.0) * (1 - t) + b.get(k, 1.0) * t
            else:
                va, vb = a.get(k, (0, 0, 0)), b.get(k, (0, 0, 0))
                out[k] = tuple(x * (1 - t) + y * t for x, y in zip(va, vb))
        return out

    def frames(self, keys):
        """Every frame of a clip, eased (smoothstep) between its keys."""
        for (fa, a), (fb, b) in zip(keys, keys[1:]):
            for f in range(fa, fb):
                t = (f - fa) / (fb - fa); yield f, self.blend(a, b, t * t * (3 - 2 * t))
        yield keys[-1]

    def mirror(self, p):
        """The other side: x flips about mirror_x, yaw and roll flip, .L <-> .R."""
        c2 = 2 * self.mirror_x; q = {}; prop = self.held['name'] if self.held else None
        for k, v in p.items():
            k2 = k.replace('.L', '.X').replace('.R', '.L').replace('.X', '.R')
            if k == prop and v[0] == 'hands':
                q[k] = ('hands', Vector((-v[1][0] + c2, v[1][1], v[1][2])), Vector((-v[2][0] + c2, v[2][1], v[2][2])),
                        Vector((v[3][0], -v[3][1], -v[3][2])))
            elif k == prop:
                rf, h, n, apart = v
                q[k] = (Vector((-rf[0] + c2, rf[1], rf[2])), Vector((-h[0], h[1], h[2])), Vector((n[0], -n[1], -n[2])), apart)
            elif k.endswith('_loc'):
                q[k2] = (-v[0], v[1], v[2])
            elif k in ('ik', 'feet'):
                q[k] = v
            else:
                q[k2] = (v[0], -v[1], -v[2])
        return q


def breathing(pose, amount=2.0, frames=24, bone='chest'):
    heave = plus(pose, **{bone: tuple(a + b for a, b in zip(pose.get(bone, (0, 0, 0)), (-amount, 0, 0)))})
    return [(0, pose), (frames // 2, heave), (frames, pose)]


def cycle(frames, fn, steps=8):
    """A looping clip: fn(phase 0..1) -> pose, keyed `steps` times plus the closing key."""
    return [(round(frames * i / steps), fn(i / steps)) for i in range(steps)] + [(frames, fn(0.0))]


def wave(phase, offset=0.0):
    return math.sin(2 * math.pi * (phase + offset))
