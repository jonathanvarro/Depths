"""Creature pipeline step 3 (#356): one colour atlas from the approved paintings.

    python -I tools/creatures_v2/atlas.py SPEC            (Pillow, numpy, OpenCV)

Needs WORK/views.json and the raw silhouettes from views.py when a region has no "fit".

spec["atlas"]:
  "size": [w, h]          atlas size (1024x1024 rank and file, 2048x1024 leaders)
  "regions": list, each one either
     painted:  {"name", "painting", "camera", "fit": [x, y, w, h] (optional), "rect": [x, y, w, h]
                (optional), "paint_out": [masks]}
               `fit` is the painting box that spans the raw shape's box as seen from `camera`;
               without it the box is found by matching the painting's silhouette to the raw
               shape's (best overlap). `paint_out` masks are painted over (inpainted) so carried
               things that are rebuilt separately do not stay printed on the body:
                 {"poly": [[x, y]...], "dilate": px}  or
                 {"band": {"x0", "x1", "y0", "slope", "half", "skip": [[a, b]...]}} (a strip
                 along the line y = y0 + slope x, minus the skipped x ranges).
     derived:  {"name", "from", "camera", "project", "mirror", "blur", "dark", "rect"}
               a copy of another region's colours for a side no painting shows: flipped,
               blurred (sigma px) and darkened (multiplier). `project` is the view whose
               mapping its faces use (default its own camera; a mirrored copy of the left
               flank serves the right flank through the "right" camera).
  Faces take the region whose `camera` they face most.
spec["props"][*]["parts"]: carried objects cut from their own paintings (see build.py):
     plate {"poly": [[x, y]...] | "alpha", "crop": [x, y, w, h] (optional), "at": [x, y] (optional)}
     tube  {"line": {"x0", "x1", "y0", "slope"}, "strip": px, "skip": [[a, b]...], "borrow": [a, b],
            "at": [x, y] (optional)}
Items without a rect/at are shelf-packed at the largest common scale that fits.
Writes OUT/<name>.png and WORK/atlas.json (every region and part's rect and scale, the fits and
plate outlines) for build.py and compare.py.
"""
import json, sys
from pathlib import Path
import numpy as np
import cv2
from PIL import Image
sys.path.insert(0, str(Path(__file__).resolve().parent))
from common import load_spec, rel, work_dir, out_dir

spec = load_spec(sys.argv[1])
work = work_dir(spec); out = out_dir(spec)
A = spec['atlas']; AW, AH = A['size']
views = json.loads((work / 'views.json').read_text()) if (work / 'views.json').exists() else {}
_paintings = {}


def painting(path):
    if path not in _paintings:
        src = np.array(Image.open(rel(path)).convert('RGBA'))
        _paintings[path] = (np.ascontiguousarray(src[:, :, :3]), src[:, :, 3])
    return _paintings[path]


def iou(a, b):
    i = np.logical_and(a, b).sum(); u = np.logical_or(a, b).sum()
    return i / u if u else 0.0


def auto_fit(alpha, cam):
    """The painting box (x, y, w, h) whose contents best overlap the raw shape's silhouette as
    rendered by views.py over the raw box's bounds."""
    sil = np.array(Image.open(work / 'views' / (cam + '-raw.png')).convert('RGBA'))[:, :, 3] >= 128
    sh, sw = sil.shape
    pa = alpha >= 128
    H, W = pa.shape
    ys, xs = np.nonzero(sil); py, px = np.nonzero(pa)
    sx = (px.max() - px.min() + 1) / (xs.max() - xs.min() + 1); sy = (py.max() - py.min() + 1) / (ys.max() - ys.min() + 1)
    box = [px.min() - xs.min() * sx, py.min() - ys.min() * sy, sw * sx, sh * sy]
    q = 0.5                                   # score at half size
    small = cv2.resize(pa.astype(np.uint8), (int(W * q), int(H * q)), interpolation=cv2.INTER_NEAREST) > 0

    def score(b):
        x, y, w, h = [v * q for v in b]
        if w < 4 or h < 4: return 0.0
        s = cv2.resize(sil.astype(np.uint8), (max(1, int(round(w))), max(1, int(round(h)))), interpolation=cv2.INTER_NEAREST)
        canvas = np.zeros_like(small)
        x0, y0 = int(round(x)), int(round(y))
        cx0, cy0 = max(0, x0), max(0, y0); cx1 = min(canvas.shape[1], x0 + s.shape[1]); cy1 = min(canvas.shape[0], y0 + s.shape[0])
        if cx1 <= cx0 or cy1 <= cy0: return 0.0
        canvas[cy0:cy1, cx0:cx1] = s[cy0 - y0:cy1 - y0, cx0 - x0:cx1 - x0] > 0
        lost = s.sum() - canvas[cy0:cy1, cx0:cx1].sum()       # silhouette pushed off the canvas counts against
        i = np.logical_and(canvas, small).sum(); u = np.logical_or(canvas, small).sum() + lost
        return i / u if u else 0.0
    best = score(box)
    for step in (24, 12, 6, 3, 1.5, 0.75):
        improved = True
        while improved:
            improved = False
            for k in range(4):
                for d in (-step, step):
                    b = list(box); b[k] += d
                    s = score(b)
                    if s > best + 1e-6: best, box, improved = s, b, True
    return [round(v, 2) for v in box], round(float(best), 4)


def paint_out(rgb, alpha, masks):
    """Background and carried things filled from their surroundings (a quarter-size pass, then
    a finer pass where they crossed the body), as for the Executioner's axe."""
    H, W = alpha.shape
    things = np.zeros((H, W), np.uint8)
    for m in masks:
        if 'poly' in m:
            poly = np.zeros((H, W), np.uint8); cv2.fillPoly(poly, [np.array(m['poly'], np.int32)], 255)
            d = m.get('dilate', 0)
            things |= cv2.dilate(poly, np.ones((d, d), np.uint8)) if d else poly
        if 'band' in m:
            b = m['band']
            for x in range(int(b.get('x0', 0)), int(b['x1'])):
                if any(a <= x <= c for a, c in b.get('skip', [])): continue
                yc = b['y0'] + b['slope'] * x
                things[max(0, int(yc - b['half'])):int(yc + b['half']) + 1, x] = 255
    fill = ((alpha < 128).astype(np.uint8) * 255) | things
    small = cv2.resize(rgb, (W // 4, H // 4), interpolation=cv2.INTER_AREA)
    small_mask = cv2.resize(fill, (W // 4, H // 4), interpolation=cv2.INTER_NEAREST)
    small = cv2.inpaint(small, small_mask, 6, cv2.INPAINT_TELEA)
    coarse = cv2.resize(small, (W, H), interpolation=cv2.INTER_LINEAR)
    front = rgb.copy(); front[fill > 0] = coarse[fill > 0]
    if things.any():
        near = cv2.dilate(things, np.ones((5, 5), np.uint8)) & ((alpha >= 128).astype(np.uint8) * 255)
        front = cv2.inpaint(front, near, 9, cv2.INPAINT_TELEA)
    return front


# ---- Paintings: fit, paint out, crop to the fitted box. ----
regions = {r['name']: dict(r) for r in A['regions']}
crops = {}
for r in A['regions']:
    if 'painting' not in r: continue
    rgb, alpha = painting(r['painting'])
    fit = r.get('fit')
    if fit is None:
        fit, score = auto_fit(alpha, r['camera']); regions[r['name']]['fit_overlap'] = score
    regions[r['name']]['fit'] = fit
    clean = paint_out(rgb, alpha, r.get('paint_out', []))
    fx, fy, fw, fh = fit
    pad = int(max(64, -min(fx, fy, 0) + 8, fx + fw - clean.shape[1] + 8, fy + fh - clean.shape[0] + 8))
    padded = cv2.copyMakeBorder(clean, pad, pad, pad, pad, cv2.BORDER_REPLICATE)
    fx, fy, fw, fh = (int(round(v)) for v in fit)
    crops[r['name']] = padded[fy + pad:fy + fh + pad, fx + pad:fx + fw + pad]
    if r['name'] == A['regions'][0]['name']:
        Image.fromarray(clean).save(work / 'painted-out.png')

# ---- Carried-object parts. ----
props_out = []
items = []           # (kind, key, natural w, natural h) for packing
for r in A['regions']:
    src = r['name'] if 'painting' in r else r['from']
    h_, w_ = crops[src].shape[:2]
    items.append(('region', r['name'], w_, h_, r.get('rect')))
for p in spec.get('props', []):
    rgb, alpha = painting(p['painting'])
    parts = []
    for i, part in enumerate(p['parts']):
        if part['kind'] == 'plate':
            mask = np.zeros(alpha.shape, np.uint8)
            if part['poly'] == 'alpha':
                mask[alpha >= 128] = 255
            else:
                cv2.fillPoly(mask, [np.array(part['poly'], np.int32)], 255)
                mask &= ((alpha >= 128).astype(np.uint8) * 255)
            if 'crop' in part:
                crop = part['crop']
            else:
                ys, xs = np.nonzero(mask); crop = [int(xs.min()) - 4, int(ys.min()) - 4, int(xs.max() - xs.min()) + 9, int(ys.max() - ys.min()) + 9]
            cs, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
            c = max(cs, key=cv2.contourArea)
            outline = cv2.approxPolyDP(c, part.get('simplify', 2.5), True)[:, 0, :].tolist()
            parts.append({'kind': 'plate', 'crop': crop, 'outline': outline, 'mask': mask})
            items.append(('plate', (p['name'], i), crop[2], crop[3], [*part['at'], crop[2], crop[3]] if 'at' in part else None))
        elif part['kind'] == 'tube':
            L = part['line']; length = int(L['x1'] - L['x0'])
            parts.append({'kind': 'tube'})
            items.append(('tube', (p['name'], i), part.get('strip', 64), length, [*part['at'], part.get('strip', 64), length] if 'at' in part else None))
    props_out.append(parts)


# ---- Layout: explicit rects stay; the rest are shelf-packed at the largest common scale. ----
def pack(k, free_items, taken):
    placed = {}; x = y = shelf = 0
    occupied = [tuple(t) for t in taken]
    for kind, key, w, h, _ in sorted(free_items, key=lambda it: -it[3]):
        w2 = int(np.ceil(w * k)) if kind != 'tube' else w
        h2 = int(np.ceil(h * k))
        while True:
            if x + w2 > AW: x = 0; y += shelf; shelf = 0
            if y + h2 > AH: return None
            clash = next((o for o in occupied if x < o[0] + o[2] and o[0] < x + w2 and y < o[1] + o[3] and o[1] < y + h2), None)
            if clash is None: break
            x = clash[0] + clash[2]
        placed[(kind, key)] = [x, y, w2, h2]; occupied.append((x, y, w2, h2))
        x += w2; shelf = max(shelf, h2)
    return placed


fixed = [it for it in items if it[4] is not None]
free = [it for it in items if it[4] is None]
layout = {(it[0], it[1]): list(it[4]) for it in fixed}
scale = 1.0
if free:
    lo, hi = 0.05, 2.0
    for _ in range(30):
        mid = (lo + hi) / 2
        if pack(mid, free, [it[4] for it in fixed]) is not None: lo = mid
        else: hi = mid
    scale = lo; layout.update(pack(scale, free, [it[4] for it in fixed]))

atlas = np.zeros((AH, AW, 3), np.uint8)
mapping = {'size': [AW, AH], 'image': spec['name'] + '.png', 'regions': [], 'props': []}
for r in A['regions']:
    x, y, w, h = layout[('region', r['name'])]
    src = r['name'] if 'painting' in r else r['from']
    img = cv2.resize(crops[src], (w, h), interpolation=cv2.INTER_AREA)
    if 'painting' not in r:
        if r.get('mirror'): img = img[:, ::-1]
        if r.get('blur'): img = cv2.GaussianBlur(img, (0, 0), r['blur'])
        img = (img.astype(np.float32) * r.get('dark', 1.0)).clip(0, 255).astype(np.uint8)
    atlas[y:y + h, x:x + w] = img
    reg = regions[r['name']]
    mapping['regions'].append({'name': r['name'], 'camera': r['camera'], 'project': r.get('project', r['camera']),
                               'rect': [x, y, w, h], 'fit': reg.get('fit') or regions[src].get('fit'),
                               'fit_overlap': reg.get('fit_overlap'), 'painting': r.get('painting')})
for p, parts in zip(spec.get('props', []), props_out):
    rgb, alpha = painting(p['painting'])
    pm = []
    for i, (part, got) in enumerate(zip(p['parts'], parts)):
        x, y, w, h = layout[(got['kind'], (p['name'], i))]
        if got['kind'] == 'plate':
            cx, cy, cw, ch = got['crop']
            crop = rgb[cy:cy + ch, cx:cx + cw].copy(); cmask = got['mask'][cy:cy + ch, cx:cx + cw]
            crop = cv2.inpaint(crop, 255 - cmask, 5, cv2.INPAINT_TELEA)
            atlas[y:y + h, x:x + w] = crop if (w, h) == (cw, ch) else cv2.resize(crop, (w, h), interpolation=cv2.INTER_AREA)
            pm.append({'kind': 'plate', 'at': [x, y], 'k': w / cw, 'crop0': [cx, cy], 'outline': got['outline']})
        else:
            L = part['line']; S = part.get('strip', 64)
            xs = np.arange(L['x0'], L['x1'], dtype=np.float32)
            clear = list(range(*part['borrow'])) if 'borrow' in part else None
            strip = np.zeros((len(xs), S, 3), np.uint8)
            for j, X in enumerate(xs):
                sx = X
                if clear and any(a <= X <= b for a, b in part.get('skip', [])):
                    sx = clear[int(X) % len(clear)]          # under a fist: borrow clear haft
                yc = L['y0'] + L['slope'] * sx
                for c in range(S):
                    strip[j, c] = rgb[min(rgb.shape[0] - 1, max(0, int(yc - S // 2 + c))), int(sx)]
            if h != strip.shape[0]: strip = cv2.resize(strip, (S, h), interpolation=cv2.INTER_AREA)
            atlas[y:y + h, x:x + S] = strip
            pm.append({'kind': 'tube', 'at': [x, y], 'k': h / len(xs)})
    mapping['props'].append({'name': p['name'], 'parts': pm})
mapping['pack_scale'] = round(scale, 4)
Image.fromarray(atlas).save(out / mapping['image'], optimize=True)
(work / 'atlas.json').write_text(json.dumps(mapping, indent=1))
print('ATLAS', spec['name'], [AW, AH], {r['name']: (r['rect'], r['fit'], r['fit_overlap']) for r in mapping['regions']},
      'pack scale', mapping['pack_scale'])
