"""The Executioner in 3D, step 2: his colour sheet from the approved painting (owner, 2026-12-02).

    python -I tools/executioner_3d/textures.py        (needs Pillow, numpy and OpenCV)

Reads art/source/jail-execution-sharp-v3/06-executioner-undead-study.png and writes
art/enemies/executioner-v1/executioner.png, a 2048 x 1024 atlas:
- FRONT (left): the painting as seen straight on, axe painted out (OpenCV inpainting) so the
  separate axe can swing away from it; the background is filled from the edges so nothing dark
  bleeds in at the silhouette;
- BACK (middle): the same, blurred and darker, for every face turned away from the painter;
- AXE (right): the blade as painted, and the haft unrolled from the painting along its line
  (the fists that hide it are patched from clear haft).
Also writes build/local-executioner-v1/axe.json: the blade outline in painting pixels for rig.py.
The painting -> body mapping comes from fitting the painting's silhouette to TripoSG's front
silhouette (best overlap: painting x -6..1014, y 59..1486 spans the body's box).
"""
import json
from pathlib import Path
import numpy as np
import cv2
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'art/source/jail-execution-sharp-v3/06-executioner-undead-study.png'
OUT = ROOT / 'art/enemies/executioner-v1'; OUT.mkdir(parents=True, exist_ok=True)
WORK = ROOT / 'build/local-executioner-v1'; WORK.mkdir(parents=True, exist_ok=True)

# Shared with rig.py.
FIT = (-6, 59, 1020, 1427)            # painting box (x, y, w, h) that spans the body's box
ATLAS = (2048, 1024)
FRONT = (0, 0, 732, 1024)              # atlas regions (x, y, w, h)
BACK = (732, 0, 732, 1024)
BLADE_CROP = (600, 740, 420, 550)      # painting pixels -> atlas at (1464, 0), 1:1
HAFT = {'x0': 12, 'x1': 840, 'y0': 831, 'slope': 0.137, 'half': 42}   # haft centre line Y = y0 + slope X
HAFT_AT = (1900, 0)                    # unrolled haft strip (64 wide, along X down the atlas)
FISTS = [(110, 250), (680, 812)]       # haft hidden by the fists (painting X)
BLADE = [(1015, 750), (1015, 1275), (990, 1270), (615, 1160), (700, 1075), (800, 1005), (805, 915), (855, 895)]

src = np.array(Image.open(SOURCE).convert('RGBA'))
rgb = np.ascontiguousarray(src[:, :, :3]); alpha = src[:, :, 3]
H, W = alpha.shape

# The axe's own masks.
blade_poly = np.zeros((H, W), np.uint8); cv2.fillPoly(blade_poly, [np.array(BLADE, np.int32)], 255)
blade_wide = cv2.dilate(blade_poly, np.ones((25, 25), np.uint8))   # its bloody edge too
haft_band = np.zeros((H, W), np.uint8)
for x in range(0, HAFT['x1']):
    if any(a <= x <= b for a, b in FISTS): continue
    yc = HAFT['y0'] + HAFT['slope'] * x
    haft_band[int(yc - HAFT['half']):int(yc + HAFT['half']) + 1, x] = 255

# FRONT: axe and background inpainted (background from a quarter-size pass, then refined).
fill = ((alpha < 128).astype(np.uint8) * 255) | blade_wide | haft_band
small = cv2.resize(rgb, (W // 4, H // 4), interpolation=cv2.INTER_AREA)
small_mask = cv2.resize(fill, (W // 4, H // 4), interpolation=cv2.INTER_NEAREST)
small = cv2.inpaint(small, small_mask, 6, cv2.INPAINT_TELEA)
coarse = cv2.resize(small, (W, H), interpolation=cv2.INTER_LINEAR)
front = rgb.copy(); front[fill > 0] = coarse[fill > 0]
near = cv2.dilate(blade_wide | haft_band, np.ones((5, 5), np.uint8)) & ((alpha >= 128).astype(np.uint8) * 255)
front = cv2.inpaint(front, near, 9, cv2.INPAINT_TELEA)   # the axe over the body, finer

fx, fy, fw, fh = FIT
pad = 64
padded = cv2.copyMakeBorder(front, pad, pad, pad, pad, cv2.BORDER_REPLICATE)
box = padded[fy + pad:fy + fh + pad, fx + pad:fx + fw + pad]
front_atlas = cv2.resize(box, FRONT[2:], interpolation=cv2.INTER_AREA)
back_atlas = (cv2.GaussianBlur(front_atlas, (0, 0), 7).astype(np.float32) * 0.72).astype(np.uint8)

atlas = np.zeros((ATLAS[1], ATLAS[0], 3), np.uint8)
atlas[:, FRONT[0]:FRONT[0] + FRONT[2]] = front_atlas
atlas[:, BACK[0]:BACK[0] + BACK[2]] = back_atlas
# AXE: the blade as painted (its own ground filled from its edge so mipmaps stay clean).
bx, by, bw, bh = BLADE_CROP
blade_mask = (blade_poly & ((alpha >= 128).astype(np.uint8) * 255))
crop = rgb[by:by + bh, bx:bx + bw].copy(); cmask = blade_mask[by:by + bh, bx:bx + bw]
crop = cv2.inpaint(crop, 255 - cmask, 5, cv2.INPAINT_TELEA)
atlas[0:bh, 1464:1464 + bw] = crop
# The haft, unrolled: row = painting X, column = across the haft.
xs = np.arange(HAFT['x0'], HAFT['x1'], dtype=np.float32)
clear = [x for x in range(300, 440)]
strip = np.zeros((len(xs), 64, 3), np.uint8)
for i, x in enumerate(xs):
    sx = x
    if any(a <= x <= b for a, b in FISTS):
        sx = clear[int(x) % len(clear)]       # under a fist: borrow clear haft
    yc = HAFT['y0'] + HAFT['slope'] * sx
    for j in range(64):
        strip[i, j] = rgb[int(yc - 32 + j), int(sx)]
hx, hy = HAFT_AT
atlas[hy:hy + strip.shape[0], hx:hx + strip.shape[1]] = strip
Image.fromarray(atlas).save(OUT / 'executioner.png', optimize=True)

# Blade outline (painting pixels) for the 3D blade plate.
cs, _ = cv2.findContours(blade_mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
c = max(cs, key=cv2.contourArea)
outline = cv2.approxPolyDP(c, 2.5, True)[:, 0, :].tolist()
(WORK / 'axe.json').write_text(json.dumps({'blade_outline': outline}, indent=1))
Image.fromarray(front).save(WORK / 'front-inpainted.png')
print('ATLAS', ATLAS, 'blade outline points', len(outline))
