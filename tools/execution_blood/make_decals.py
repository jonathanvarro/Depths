"""#339/#350: runtime copies of the three approved blood decals for the Execution Halls.

Crops each source to its painted area (plus a margin), scales it to 1024 px on the long side,
and fills fully transparent pixels with nearby blood colour so mipmaps don't grow dark fringes.
Source PNGs in art/source/jail-execution-sharp-v2 are read only.

    python -I tools/execution_blood/make_decals.py
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'art/source/jail-execution-sharp-v2'
OUT = ROOT / 'art/textures/execution-blood-v1'
DECALS = {'decal-pool': '14-pooled-blood.png', 'decal-drag': '15-dragged-stain-matte.png',
          'decal-smear': '16-wall-smear.png'}
LONG = 1024
record = {}
for name, src in DECALS.items():
    im = Image.open(SRC / src).convert('RGBA')
    a = np.array(im)[..., 3]
    ys, xs = np.nonzero(a > 8)
    m = 12
    box = (max(xs.min() - m, 0), max(ys.min() - m, 0), min(xs.max() + m + 1, im.width), min(ys.max() + m + 1, im.height))
    im = im.crop(box)
    s = LONG / max(im.size)
    im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
    rgba = np.array(im).astype(np.float32)
    alpha = rgba[..., 3:4] / 255
    # Colour bleed: blur premultiplied colour, divide by blurred alpha, use it where alpha is 0.
    pre = Image.fromarray(np.clip(np.concatenate([rgba[..., :3] * alpha, alpha * 255], -1), 0, 255).astype(np.uint8))
    for _ in range(4):
        pre = pre.filter(ImageFilter.GaussianBlur(24))
    b = np.array(pre).astype(np.float32)
    fill = b[..., :3] / np.maximum(b[..., 3:4] / 255, 1e-3)
    mean = (rgba[..., :3] * alpha).sum((0, 1)) / max(alpha.sum(), 1)
    fill = np.where(b[..., 3:4] > 2, fill, mean)
    rgb = np.where(alpha > 0.02, rgba[..., :3], fill)
    out = np.concatenate([np.clip(rgb, 0, 255), rgba[..., 3:4]], -1).astype(np.uint8)
    Image.fromarray(out, 'RGBA').save(OUT / f'{name}.png', optimize=True)
    record[name] = {'source': f'art/source/jail-execution-sharp-v2/{src}', 'crop': [int(v) for v in box],
                    'size': list(im.size), 'aspect': round(im.width / im.height, 4)}
(OUT / 'decals.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8', newline='\n')
print(json.dumps(record, indent=2))
