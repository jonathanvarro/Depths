"""City wall carvings in 3D, step 1: textures and height maps (owner request, 2026-12-02).

    python -I tools/city_carvings_3d/textures.py

Reads the approved #139 paintings (art/source/cave-dressing-v2: relief-fragment and
empty-lamp-niche masters; the inscription band's native SVG strokes) and writes, per carving,
into art/dressing/city-carvings-v1/:
  <id>.png        512 px albedo, the painting cropped to its object (front-projected texture)
and into build/local-city-carvings-v1/:
  <id>-height.png 16-bit-ish grey height (white = proud of the wall), <id>-mask.png (solid area)
which tools/city_carvings_3d/build.py turns into shallow stone in Blender. Sources are only read.
"""
import json, re, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageOps
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'art/source/cave-dressing-v2'
OUT = ROOT / 'art/dressing/city-carvings-v1'; OUT.mkdir(parents=True, exist_ok=True)
WORK = ROOT / 'build/local-city-carvings-v1'; WORK.mkdir(parents=True, exist_ok=True)
SIZE = 512
info = {}


def crop_object(img):
    box = img.split()[3].point(lambda a: 255 if a > 127 else 0).getbbox()
    pad = 6
    return img.crop((box[0] - pad, box[1] - pad, box[2] + pad, box[3] + pad))


def save(ident, rgba, height, aspect_note):
    """rgba: object crop; height: float array 0..1 same size (masked)."""
    w, h = rgba.size
    scale = SIZE / max(w, h)
    size = (max(1, round(w * scale)), max(1, round(h * scale)))
    albedo = rgba.resize(size, Image.LANCZOS)
    # Opaque albedo: fill transparent pixels with the nearest stone colour so mip levels don't
    # bleed black into the silhouette edge (the mesh outline does the cutting, not alpha).
    a = np.array(albedo).astype(np.float32)
    solid = a[:, :, 3] > 127
    rgb = a[:, :, :3]
    filled = rgb.copy(); known = solid.copy()
    for _ in range(24):
        if known.all(): break
        acc = np.zeros_like(rgb); cnt = np.zeros(known.shape, np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            k = np.roll(known, (dy, dx), (0, 1)); v = np.roll(filled, (dy, dx), (0, 1))
            acc += v * k[:, :, None]; cnt += k
        grow = (~known) & (cnt > 0)
        filled[grow] = acc[grow] / cnt[grow][:, None]; known |= grow
    Image.fromarray(np.clip(filled, 0, 255).astype(np.uint8), 'RGB').save(OUT / f'{ident}.png')
    Image.fromarray((np.clip(height, 0, 1) * 255).astype(np.uint8), 'L').resize(size, Image.LANCZOS).save(WORK / f'{ident}-height.png')
    rgba.split()[3].point(lambda v: 255 if v > 127 else 0).resize(size, Image.NEAREST).save(WORK / f'{ident}-mask.png')
    info[ident] = {'texture': f'art/dressing/city-carvings-v1/{ident}.png', 'pixels': list(size), 'note': aspect_note}


def lum(rgba):
    a = np.array(rgba.convert('RGB')).astype(np.float32) / 255
    return a @ np.array([.299, .587, .114], np.float32)


def blur(arr, radius):
    img = Image.fromarray((np.clip(arr, 0, 1) * 255).astype(np.uint8), 'L')
    return np.array(img.filter(ImageFilter.GaussianBlur(radius))).astype(np.float32) / 255


def edge_falloff(alpha, radius):
    """0 at the silhouette rising to 1 inside: broken edges are thinner than the middle."""
    return np.clip(blur(alpha, radius) * 2 - .6, 0, 1)


# Relief fragment: a broken carved slab. Light stone stands proud, the dark cut lines and the
# arch's grooves sink; broken edges taper.
img = crop_object(Image.open(SRC / 'relief-fragment-master.png').convert('RGBA'))
alpha = (np.array(img.split()[3]) > 127).astype(np.float32)
L = lum(img)
detail = (blur(L, 3) - blur(L, 40)) * 2.2 + .5      # carving relief, not overall shading
broad = blur(L, 40)
height = (.55 * np.clip(detail, 0, 1) + .45 * np.clip(broad * 1.6 - .3, 0, 1)) * edge_falloff(alpha, 18) * alpha
save('relief-fragment', img, height, 'broken slab; luminance relief, tapered broken edges')

# Empty lamp niche: the stone surround stands proud; the pointed recess sinks back to the wall.
img = crop_object(Image.open(SRC / 'empty-lamp-niche-master.png').convert('RGBA'))
alpha = (np.array(img.split()[3]) > 127).astype(np.float32)
L = lum(img)
frame = np.clip((blur(L, 22) - .44) * 6, 0, 1)           # the pale surround vs the dark recess
detail = np.clip((blur(L, 2) - blur(L, 14)) * 2.0 + .5, 0, 1)
height = (.12 + .8 * frame + .08 * detail) * alpha
save('empty-lamp-niche', img, height, 'surround proud, recess to the wall')

# Inscription band: a dressed stone band with the marks cut into it. The band's stone is a plain
# panel of the relief painting; the strokes come from the native SVG (13..113 x 49..76 of 128).
svg = (SRC / 'native/inscription-band.svg').read_text(encoding='utf-8')
path = re.search(r'<path d="([^"]+)"', svg).group(1)
W, H, S = 1160, 340, 10.0          # band canvas, SVG units -> pixels
X0, Y0 = 4, 46                     # SVG area the band covers
# Plain dressed stone: the relief's own stone colour, worn by the shared painted grain.
relief = np.array(Image.open(SRC / 'relief-fragment-master.png').convert('RGBA')).astype(np.float32)
stone = np.median(relief[relief[:, :, 3] > 127][:, :3], axis=0) * .9
grain = Image.open(ROOT / 'art/materials/painted-grain-v1/grain.png').convert('L').resize((W, H), Image.LANCZOS)
g = np.array(grain).astype(np.float32) / 255
g = .82 + .36 * (g - g.mean()) / max(1e-3, g.std() * 3)
panel = Image.fromarray(np.clip(stone[None, None, :] * g[:, :, None], 0, 255).astype(np.uint8), 'RGB')
band = Image.new('RGBA', (W, H), (0, 0, 0, 0)); band.paste(panel, (0, 0))
# A worn outline: the band's corners and edges chipped.
mask = Image.new('L', (W, H), 0); md = ImageDraw.Draw(mask)
rng = np.random.default_rng(139)
top = [(x, 14 + rng.integers(0, 14)) for x in range(0, W + 1, 80)]
bottom = [(x, H - 14 - rng.integers(0, 14)) for x in range(W, -1, -80)]
md.polygon([(8, 30)] + top[1:-1] + [(W - 8, 30), (W - 4, H - 30)] + bottom[1:-1] + [(4, H - 30)], fill=255)
band.putalpha(mask)
cut = Image.new('L', (W, H), 0); cd = ImageDraw.Draw(cut)
x = y = 0.0; strokes = []
for cmd, nums in re.findall(r'([Mml])([^Mml]*)', path):
    vals = [float(v) for v in re.findall(r'-?\d+(?:\.\d+)?', nums)]
    pairs = list(zip(vals[::2], vals[1::2]))
    for i, (dx, dy) in enumerate(pairs):
        if cmd == 'M' and i == 0: x, y = dx, dy; continue
        if cmd in 'mM' and i == 0: x, y = x + dx, y + dy; continue
        nx, ny = x + dx, y + dy
        strokes.append(((x, y), (nx, ny))); x, y = nx, ny
for (ax, ay), (bx, by) in strokes:
    p = [((ax - X0) * S, (ay - Y0) * S), ((bx - X0) * S, (by - Y0) * S)]
    cd.line(p, fill=255, width=34); [cd.ellipse((q[0] - 17, q[1] - 17, q[0] + 17, q[1] + 17), fill=255) for q in p]
cut_soft = cut.filter(ImageFilter.GaussianBlur(5))
dark = Image.new('RGB', (W, H), (48, 44, 37))
band_rgb = Image.composite(dark, band.convert('RGB'), cut_soft)
# A pale lip on the lower-right of each cut, as the SVG draws it.
lip = ImageOps.invert(cut).filter(ImageFilter.GaussianBlur(2))
lip = Image.fromarray(((np.array(cut.filter(ImageFilter.MaxFilter(9)).transform(cut.size, Image.AFFINE, (1, 0, -6, 0, 1, -6))) > 0) & (np.array(cut) == 0)).astype(np.uint8) * 255)
band_rgb = Image.composite(Image.new('RGB', (W, H), (175, 169, 142)), band_rgb, lip.filter(ImageFilter.GaussianBlur(2)).point(lambda v: int(v * .55)))
band = band_rgb.convert('RGBA'); band.putalpha(mask)
alpha = (np.array(mask) > 127).astype(np.float32)
height = (1 - .75 * np.array(cut_soft).astype(np.float32) / 255) * edge_falloff(alpha, 10) * alpha
save('inscription-band', band, height, 'dressed band, marks cut in (SVG strokes)')

(WORK / 'textures.json').write_text(json.dumps(info, indent=2) + '\n')
print('TEXTURES', json.dumps(info))
