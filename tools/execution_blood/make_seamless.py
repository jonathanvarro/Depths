"""#339: seamless runtime tiles from the two blood-stained albedo candidates.

    python_with_numpy_and_pillow tools/execution_blood/make_seamless.py [OUT_DIR] [REVIEW_DIR]

The source paintings (art/source/jail-execution-sharp-v2/12-stained-masonry.png,
13-stained-flagstones.png) are never modified. Each tile is made by wrapping the painting onto
itself with an overlap, one axis at a time, and joining the two edges along the
minimum-difference path through the overlap (image quilting's minimum-error boundary cut).
The path must close on itself across the other axis, so the tile still wraps there. It tends to
follow mortar joints, where the two edges already agree, so blocks stay whole instead of being
blurred. The overlap width is searched for the cheapest cut (for masonry that matches the
course spacing). A 3 px feather softens the cut line, and a 24 px fade evens out
the brightness left at the wrap edges. The result is resized to 1024 px square.
Writes <name>.png plus a 3x3 repeat preview and seam measurements (seams.json).
"""
import json, sys, hashlib
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'art/source/jail-execution-sharp-v2'
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'art/textures/execution-blood-v1'
REVIEW = Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / 'build/local-execution-blood-v1'
TILES = {'stained-masonry': '12-stained-masonry.png', 'stained-flagstones': '13-stained-flagstones.png'}
SIZE = 1024


def lum(a): return a @ np.array([.299, .587, .114])


def cyclic_cut(err):
    """Cheapest path down the columns of err (rows = overlap positions, cols = along the seam)
    that starts and ends on the same row, moving at most one row per column. Returns rows, cost."""
    o, n = err.shape
    starts = np.arange(1, o - 1, 2)
    cost = np.full((len(starts), o), np.inf); cost[np.arange(len(starts)), starts] = err[starts, 0]
    back = np.zeros((n, len(starts), o), np.int8)
    for j in range(1, n):
        up = np.concatenate([np.full((len(starts), 1), np.inf), cost[:, :-1]], 1)
        down = np.concatenate([cost[:, 1:], np.full((len(starts), 1), np.inf)], 1)
        stack = np.stack([up, cost, down]); k = stack.argmin(0)
        cost = stack.min(0) + err[None, :, j]; back[j] = (k - 1).astype(np.int8)
    final = cost[np.arange(len(starts)), starts]; best = int(final.argmin())
    rows = np.zeros(n, int); r = int(starts[best])
    for j in range(n - 1, -1, -1):
        rows[j] = r; r += int(back[j, best, r]) if j else 0
    return rows, float(final[best] / n)


def wrap_rows(img, overlap):
    """Make img tile vertically: its bottom `overlap` rows are laid over its top rows, joined
    along a cut. Returns an image `overlap` rows shorter, plus the cut's mean error."""
    h = img.shape[0]
    top = img[:overlap]; bottom = img[h - overlap:]
    d = top - bottom
    err = (d ** 2).sum(2) + 4 * (np.abs(np.gradient(lum(top), axis=0)) - np.abs(np.gradient(lum(bottom), axis=0))) ** 2
    rows, cost = cyclic_cut(err)
    y = np.arange(overlap)[:, None]
    w = np.clip((y - rows[None, :]) / 3.0 + .5, 0, 1)[:, :, None]  # 0 above the cut (bottom's content), 1 below (top's)
    out = img[:h - overlap].copy()
    out[:overlap] = bottom * (1 - w) + top * w
    return out, cost


def best_wrap(img, lo, hi, step=6):
    scores = []
    for o in range(lo, hi + 1, step):
        scores.append((wrap_rows(img, o)[1], o))
    cost, o = min(scores)
    out, cost = wrap_rows(img, o)
    return out, o, cost


def match_edges(t, reach=24, smooth=6):
    """After the cuts the wrap edges still differ by a little brightness. Spread half of each
    edge's (along-edge smoothed) difference into the pixels beside it, fading to nothing over
    `reach` pixels, so the two edges meet without blurring any detail."""
    t = t.copy()
    k = np.exp(-0.5 * (np.arange(-3 * smooth, 3 * smooth + 1) / smooth) ** 2); k /= k.sum()
    def sm(v):  # smooth along the edge, wrapping
        pad = np.concatenate([v[-3 * smooth:], v, v[:3 * smooth]])
        return np.stack([np.convolve(pad[:, c], k, 'valid') for c in range(3)], 1)
    for axis in (1, 0):
        a = t.take(0, axis); b = t.take(-1, axis)
        d = sm((b - a) / 2)
        fade = (1 - np.arange(reach) / reach)
        for i in range(reach):
            if axis == 1: t[:, i] += d * fade[i]; t[:, -1 - i] -= d * fade[i]
            else: t[i] += d * fade[i]; t[-1 - i] -= d * fade[i]
    return np.clip(t, 0, 1)


def seam_ratio(t):
    """Colour step across the wrap edge divided by the typical step between neighbouring
    rows/columns inside the tile. About 1 means the wrap edge looks like any other line."""
    inner_x = np.abs(np.diff(t, axis=1)).mean(); inner_y = np.abs(np.diff(t, axis=0)).mean()
    edge_x = np.abs(t[:, 0] - t[:, -1]).mean(); edge_y = np.abs(t[0] - t[-1]).mean()
    return round(float(edge_x / inner_x), 3), round(float(edge_y / inner_y), 3)


OUT.mkdir(parents=True, exist_ok=True); REVIEW.mkdir(parents=True, exist_ok=True)
report = {}
for name, file in TILES.items():
    path = SRC / file
    src = np.asarray(Image.open(path).convert('RGB'), np.float64) / 255
    n = src.shape[0]
    before = seam_ratio(src)
    a, oy, cy = best_wrap(src, n // 8, n // 3)                      # vertical wrap first (courses)
    b, ox, cx = best_wrap(a.transpose(1, 0, 2), n // 8, n // 3)     # then horizontal
    tile = match_edges(b.transpose(1, 0, 2))
    img = Image.fromarray(np.clip(tile * 255 + .5, 0, 255).astype(np.uint8)).resize((SIZE, SIZE), Image.LANCZOS)
    img.save(OUT / (name + '.png'), optimize=True)
    final = np.asarray(img, np.float64) / 255
    after = seam_ratio(final)
    prev = Image.new('RGB', (SIZE // 2 * 3, SIZE // 2 * 3)); small = img.resize((SIZE // 2, SIZE // 2), Image.LANCZOS)
    for i in range(3):
        for j in range(3): prev.paste(small, (i * SIZE // 2, j * SIZE // 2))
    prev.save(REVIEW / (name + '-3x3.png'))
    report[name] = {'source': path.relative_to(ROOT).as_posix(), 'source_sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
                    'overlap_px': {'vertical': oy, 'horizontal': ox}, 'cut_mean_error': {'vertical': round(cy, 5), 'horizontal': round(cx, 5)},
                    'tile_before_resize_px': [int(tile.shape[1]), int(tile.shape[0])], 'size_px': SIZE,
                    'seam_ratio_before_xy': before, 'seam_ratio_after_xy': after,
                    'sha256': hashlib.sha256((OUT / (name + '.png')).read_bytes()).hexdigest()}
    print(name, report[name], flush=True)
(OUT / 'seams.json').write_text(json.dumps({'issue': 339, 'method': __doc__.strip().splitlines()[0], 'tiles': report}, indent=2) + '\n', encoding='utf-8', newline='\n')
