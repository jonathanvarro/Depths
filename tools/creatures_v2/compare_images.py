"""Pixel half of compare.py (#356): painting vs rendered model, overlap score and review page.

    python -I tools/creatures_v2/compare_images.py REVIEW_DIR NAME MIN_OVERLAP
"""
import json, sys, html
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

review = Path(sys.argv[1]); name = sys.argv[2]; need = float(sys.argv[3])
jobs = json.loads((review / 'jobs.json').read_text())
rows = []; failures = []; scores = {}
for j in jobs:
    src = np.array(Image.open(j['painting']).convert('RGBA'))
    fx, fy, fw, fh = (int(round(v)) for v in j['fit'])
    pad = max(fw, fh)
    big = np.zeros((src.shape[0] + 2 * pad, src.shape[1] + 2 * pad, 4), np.uint8); big[pad:-pad, pad:-pad] = src
    crop = big[fy + pad:fy + pad + fh, fx + pad:fx + pad + fw]
    # The renders span the raw box's bounds, as the fitted box does: stretch them onto it.
    sil = np.array(Image.open(review / f"{j['name']}-silhouette.png").convert('RGBA').resize((fw, fh), Image.BILINEAR))[:, :, 3] >= 128
    h = min(sil.shape[0], crop.shape[0]); w = min(sil.shape[1], crop.shape[1])
    sil, crop = sil[:h, :w], crop[:h, :w]
    paint = crop[:, :, 3] >= 128
    i = np.logical_and(sil, paint).sum(); u = np.logical_or(sil, paint).sum()
    score = float(i / u) if u else 0.0; scores[j['name']] = round(score, 4)
    over = np.zeros((h, w, 3), np.uint8)
    over[np.logical_and(sil, paint)] = (235, 235, 235)
    over[np.logical_and(paint, ~sil)] = (220, 50, 40)
    over[np.logical_and(sil, ~paint)] = (60, 110, 230)
    bg = np.full((h, w, 3), 24, np.uint8)
    a = crop[:, :, 3:4] / 255.0
    Image.fromarray((crop[:, :, :3] * a + bg * (1 - a)).astype(np.uint8)).save(review / f"{j['name']}-painting.png")
    tex = np.array(Image.open(review / f"{j['name']}-texture.png").convert('RGBA').resize((fw, fh), Image.BILINEAR))[:h, :w]
    a = tex[:, :, 3:4] / 255.0
    Image.fromarray((tex[:, :, :3] * a + bg * (1 - a)).astype(np.uint8)).save(review / f"{j['name']}-model.png")
    Image.fromarray(over).save(review / f"{j['name']}-overlap.png")
    rigimg = Image.fromarray((crop[:, :, :3] * (crop[:, :, 3:4] / 255.0) * .55 + bg * (1 - crop[:, :, 3:4] / 255.0)).astype(np.uint8))
    d = ImageDraw.Draw(rigimg); lw = max(2, int(max(w, h) / 300)); colours = {'L': (60, 220, 230), 'R': (230, 70, 200), '': (240, 210, 60)}
    for b in sorted(j.get('bones', []), key=lambda b: b['side'] == 'L'):     # the far side first
        (x0, y0), (x1, y1) = [(e[0] * w, e[1] * h) for e in b['ends']]
        d.line([(x0, y0), (x1, y1)], fill=colours[b['side']], width=lw)
        d.ellipse([x0 - 2 * lw, y0 - 2 * lw, x0 + 2 * lw, y0 + 2 * lw], outline=colours[b['side']], width=max(1, lw // 2))
    rigimg.save(review / f"{j['name']}-rig.png")
    least = j.get('min_overlap') or need
    if score < least: failures.append(f"{j['name']}: silhouettes overlap {score:.0%} (< {least:.0%})")
    rows.append(f"""<section><h2>{html.escape(j['name'])} view ({html.escape(j['camera'])}): overlap {score:.1%}</h2>
<div class=row><figure><img src="{j['name']}-painting.png"><figcaption>painting</figcaption></figure>
<figure><img src="{j['name']}-model.png"><figcaption>model, its own colours, at rest</figcaption></figure>
<figure><img src="{j['name']}-overlap.png"><figcaption>white both &middot; red painting only &middot; blue model only</figcaption></figure>
<figure><img src="{j['name']}-rig.png"><figcaption>rig at rest: its left cyan &middot; right magenta &middot; middle yellow; rings at joints</figcaption></figure></div></section>""")
(review / 'index.html').write_text(f"""<!doctype html><meta charset=utf-8><title>{html.escape(name)}: model vs painting</title>
<style>body{{background:#181818;color:#ddd;font:15px system-ui;margin:24px}}.row{{display:flex;gap:12px;flex-wrap:wrap}}
figure{{margin:0}}img{{max-height:70vh;max-width:24vw;background:#111}}figcaption{{font-size:13px;color:#aaa}}</style>
<h1>{html.escape(name)}: model against its paintings</h1>
<p>Rendered straight through each painting's view, pixel for pixel over the fitted box. Aim: 85% overlap or more (#356).</p>
{''.join(rows)}""", encoding='utf-8')
(review / 'scores.json').write_text(json.dumps({'overlap': scores, 'failures': failures}, indent=1))
for f in failures: print('FAIL', f)
print('COMPARE', name, scores, 'failures=%d' % len(failures))
