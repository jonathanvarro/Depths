"""Stand-in goblin props for the biped testbed (#356): every prop kind the goblins need, painted
on its own canvas, before ChatGPT paints the real ones.

Called by testbed.py for the biped. Each stand-in is a plain shape made here (knife, buckler,
round shield, helm, bow with its string, war drum, beaters, snare, horn, horned-skull staff),
coloured in bands so a wrong projection shows, and rendered straight from the front like a prop
painting. Its true size is known, so run.py can check that what the pipeline rebuilds from the
"painting" is the same size. The props are grouped into kits, one per goblin role; each kit is a
spec of its own (spec-<kit>.json) that shares the testbed body. Nothing here goes into art/.
"""
import bpy, bmesh, json, math, copy
from mathutils import Vector, Matrix
from common import ROOT
from blendlib import render_ortho, only_visible

PPM = 1000          # stand-in painting pixels per metre (1 px = 1 mm)


def _mesh(name, build, colour):
    """build(bm) adds geometry around the grip (the origin); colour(co) gives each vertex's colour."""
    bm = bmesh.new(); build(bm)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    cc = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
    for v in me.vertices: cc.data[v.index].color = (*colour(v.co), 1)
    me.color_attributes.active_color = cc
    return ob


def cyl(bm, r1, r2, depth, at=(0, 0, 0), axis='Z', segs=24):
    g = bmesh.ops.create_cone(bm, segments=segs, radius1=r1, radius2=r2, depth=depth, cap_ends=True)
    if axis == 'Y': bmesh.ops.rotate(bm, verts=g['verts'], matrix=Matrix.Rotation(math.pi / 2, 3, 'X'))
    bmesh.ops.translate(bm, verts=g['verts'], vec=Vector(at))


def box(bm, size, at):
    g = bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, verts=g['verts'], vec=size); bmesh.ops.translate(bm, verts=g['verts'], vec=Vector(at))


def band(z, a, b, w=0.04):        # stripes every w metres so a stretched or wrong projection shows
    return a if int(math.floor(z / w)) % 2 == 0 else b


WOOD, DARK, IRON, HIDE, BONE = (0.42, 0.27, 0.14), (0.22, 0.14, 0.08), (0.48, 0.5, 0.52), (0.55, 0.4, 0.25), (0.85, 0.8, 0.66)


def _bow(bm):
    R = 0.45
    pts = [Vector((R * math.cos(math.radians(a)) - R, 0, R * math.sin(math.radians(a)))) for a in range(-50, 51, 5)]
    _bow.ends = [Vector((R * math.cos(math.radians(a)) - R, 0, R * math.sin(math.radians(a)))) for a in (-52.5, 52.5)]
    for a, b in zip(pts, pts[1:]):
        mid = (a + b) / 2; d = b - a
        g = bmesh.ops.create_cone(bm, segments=10, radius1=0.013, radius2=0.013, depth=d.length * 1.08, cap_ends=True)
        bmesh.ops.rotate(bm, verts=g['verts'], matrix=Vector((0, 0, 1)).rotation_difference(d).to_matrix())
        bmesh.ops.translate(bm, verts=g['verts'], vec=mid)
    tip = pts[0]
    cyl(bm, 0.003, 0.003, abs(2 * tip.z), at=(tip.x, 0, 0), segs=8)
    return pts


def make(name, work):
    """One stand-in: (object, parts for the spec, mount defaults). Parts use painting pixels, so they
    are written once the picture's bounds are known (see _px)."""
    if name == 'knife':
        ob = _mesh(name, lambda bm: (cyl(bm, .014, .014, .10), box(bm, (.045, .008, .20), (0, 0, .15))),
                   lambda co: WOOD if co.z < .05 else band(co.z, IRON, (0.3, 0.31, 0.33)))
        parts = [('rod', (0, -.05), (0, .05), {'radius': 'alpha', 'rings': 6, 'strip': 24}),
                 ('plate', [(-.03, .05), (.03, .05), (.03, .26), (-.03, .26)], {'thickness': .008})]
    elif name in ('buckler', 'round-shield'):
        r = .13 if name == 'buckler' else .21
        ob = _mesh(name, lambda bm: (cyl(bm, r, r, .012, axis='Y', segs=40), cyl(bm, .035, .035, .03, at=(0, -.015, 0), axis='Y')),
                   lambda co: IRON if math.hypot(co.x, co.z) < .04 else band(math.hypot(co.x, co.z), HIDE, DARK, .03))
        parts = [('plate', 'alpha', {'thickness': .012, 'bulge': .03 if r < .2 else .045})]
    elif name == 'helm':
        ob = _mesh(name, lambda bm: (cyl(bm, .105, .105, .06, at=(0, 0, .03)), cyl(bm, .105, .02, .16, at=(0, 0, .14))),
                   lambda co: band(co.z, IRON, (0.3, 0.3, 0.32), .03))
        parts = [('lathe', None, None, {'rows': 14, 'sides': 14})]
    elif name == 'bow':
        pts = []
        ob = _mesh(name, lambda bm: pts.extend(_bow(bm)), lambda co: (0.8, 0.78, 0.7) if co.x < -.15 else band(co.z, WOOD, DARK, .06))
        tip = pts[0]
        # The limbs as a plate cut along the arc (not the string: a plate would fill the gap).
        arc = [_bow.ends[0]] + pts + [_bow.ends[1]]                  # past the tips, round their ends
        out = [(p.x + .022, p.z) for p in arc]; inn = [(p.x - .022, p.z) for p in reversed(arc)]
        parts = [('plate', out + inn, {'thickness': .026}),
                 ('rod', (tip.x, tip.z), (tip.x, -tip.z), {'radius': .003, 'rings': 2, 'strip': 4})]
    elif name == 'drum':
        ob = _mesh(name, lambda bm: cyl(bm, .14, .14, .18, segs=32), lambda co: band(co.z, HIDE, WOOD, .03) if abs(co.z) < .08 else DARK)
        parts = [('lathe', None, None, {'rows': 10, 'sides': 16})]
    elif name == 'beater':
        ob = _mesh(name, lambda bm: (cyl(bm, .012, .012, .30, at=(0, 0, .05)), cyl(bm, .03, .03, .05, at=(0, 0, .22))),
                   lambda co: HIDE if co.z > .19 else band(co.z, WOOD, DARK))
        parts = [('rod', (0, -.10), (0, .245), {'radius': 'alpha', 'rings': 10, 'strip': 24})]
    elif name == 'snare':
        ob = _mesh(name, lambda bm: (cyl(bm, .07, .07, .05, axis='Y', segs=32), box(bm, (.02, .02, .16), (0, 0, -.12))),
                   lambda co: WOOD if co.z < -.07 else band(math.hypot(co.x, co.z), HIDE, DARK, .02))
        parts = [('plate', 'alpha', {'thickness': .05})]
    elif name == 'horn':
        ob = _mesh(name, lambda bm: cyl(bm, .045, .012, .26, at=(0, 0, .10)), lambda co: band(co.z, BONE, (0.6, 0.55, 0.42), .05))
        parts = [('rod', (0, -.03), (0, .23), {'radius': 'alpha', 'rings': 8, 'strip': 24})]
    elif name == 'staff':
        def build(bm):
            cyl(bm, .02, .02, 1.4, at=(0, 0, .25)); box(bm, (.12, .10, .12), (0, 0, 1.01))
            for s in (-1, 1):
                g = bmesh.ops.create_cone(bm, segments=10, radius1=.025, radius2=.004, depth=.16, cap_ends=True)
                bmesh.ops.rotate(bm, verts=g['verts'], matrix=Matrix.Rotation(s * math.radians(55), 3, "Y"))
                bmesh.ops.translate(bm, verts=g['verts'], vec=Vector((s * .1, 0, 1.06)))   # rooted in the skull
        ob = _mesh(name, build, lambda co: (BONE if co.z > .94 else band(co.z, WOOD, DARK, .08)))
        parts = [('rod', (0, -.45), (0, .93), {'radius': 'alpha', 'rings': 12, 'strip': 24}),
                 ('plate', [(-.24, .95), (.24, .95), (.24, 1.22), (-.24, 1.22)], {'thickness': .10})]
    return ob, parts


# The goblin kits: which stand-ins each role carries, where, and the role whose clips it shows.
KITS = {
    'goblin':  ('goblin',  [('knife', 'hand.R', {}), ('buckler', 'hand.L', {'turn': [0, 0, 0]})]),
    'guard':   ('guard',   [('helm', 'head', {'along': .25}), ('round-shield', 'hand.L', {}), ('knife', 'hand.R', {})]),
    'archer':  ('archer',  [('bow', 'hand.L', {'turn': [0, 0, -90]})]),
    'drummer': ('drummer', [('drum', 'spine', {'along': .5, 'offset': [0, -.2, 0]}), ('beater', 'hand.R', {}),
                            ('beater', 'hand.L', {})]),
    'trapper': ('trapper', [('snare', 'hand.R', {})]),
    'captain': ('captain', [('horn', 'hand.L', {'turn': [60, 0, 0]}), ('knife', 'hand.R', {})]),
    'king':    ('king',    [('staff', 'hand.R', {})]),
}


def build_kits(base, work):
    """Renders each stand-in once and writes spec-<kit>.json for every kit. Returns the kit names."""
    painted = {}
    for name in sorted({p for _, props in KITS.values() for p, *_ in props}):
        ob, parts = make(name, work)
        only_visible([ob])
        xs = [v.co.x for v in ob.data.vertices]; zs = [v.co.z for v in ob.data.vertices]; ys = [v.co.y for v in ob.data.vertices]
        bounds = [min(xs) - .04, max(xs) + .04, min(zs) - .04, max(zs) + .04]
        path = work / f'prop-{name}.png'
        covered, px = render_ortho('front', bounds, PPM, path, mode='vertex')
        ppm = px[0] / (covered[1] - covered[0])
        to_px = lambda x, z: [round((x - covered[0]) * ppm, 1), round((covered[3] - z) * ppm, 1)]
        spec_parts = []
        for kind, a, b, extra in ((pt[0], pt[1], pt[2] if len(pt) > 3 else None, pt[-1]) for pt in parts):
            if kind == 'rod': spec_parts.append({'kind': 'rod', 'from': to_px(*a), 'to': to_px(*b), **extra})
            elif kind == 'plate': spec_parts.append({'kind': 'plate', 'poly': a if a == 'alpha' else [to_px(*q) for q in a], **extra})
            else: spec_parts.append({'kind': 'lathe', **extra})
        painted[name] = {'painting': str(path.relative_to(ROOT).as_posix()), 'px_per_m': round(ppm, 3), 'grip_px': to_px(0, 0),
                         'parts': spec_parts, 'true': {'x': [round(min(xs), 4), round(max(xs), 4)], 'z': [round(min(zs), 4), round(max(zs), 4)]}}
        bpy.data.objects.remove(ob)
    names = []
    for kit, (role, props) in KITS.items():
        spec = copy.deepcopy(base)
        spec.update(id=f'testbed-biped-{kit}', name=f'testbed-biped-{kit}', title=f'Testbed biped ({kit} kit)', role=role,
                    work=f'build/local-creatures-v2/testbed-biped-{kit}', out=f'build/local-creatures-v2/testbed-biped-{kit}/out',
                    shared_shape=base['work'],
                    max_tris=base['budget'] + 1000)   # props on the shared body cut for one club: kits test the prop route, not the budget
        spec['props'] = []; spec['testbed_props'] = {}
        seen = {}
        for name, bone, mount in props:
            seen[name] = seen.get(name, 0) + 1
            pid = name if seen[name] == 1 else f'{name}-{seen[name]}'
            p = painted[name]
            spec['props'].append({'name': pid, 'painting': p['painting'], 'px_per_m': p['px_per_m'],
                                  'mount': {'bone': bone, 'grip_px': p['grip_px'], **mount}, 'parts': p['parts']})
            spec['testbed_props'][pid] = p['true']
        (work / f'spec-{kit}.json').write_text(json.dumps(spec, indent=1))
        names.append(kit)
    return names
