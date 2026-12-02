"""#350: the shared 512 px grain multiplied over the flat-colour (palette swatch) props.

    python_with_numpy_and_pillow tools/art/build_painted_grain.py

The older 3D libraries colour each part from a palette swatch and multiply a world-space grain
over it (StandardMaterial3D detail layer, world triplanar, one repeat per 2 m). That grain was a
64 px KayKit texture: about 32 px per metre, nearest-filtered, the old pixel tier. This writes a
seamless 512 px replacement (256 px/m at the same 2 m repeat) with the same average brightness,
so nothing gets lighter or darker: fine mineral grain, small pits and soft broad mottling that
breaks up each flat swatch. Band-limited noise made in the frequency domain is periodic, so the
tile wraps exactly. Deterministic (seed 350).
"""
from pathlib import Path
import numpy as np
from PIL import Image

N = 512
OUT = Path(__file__).resolve().parents[2] / 'art/materials/painted-grain-v1/grain.png'
rng = np.random.default_rng(350)
f = np.sqrt(np.fft.fftfreq(N)[:, None] ** 2 + np.fft.fftfreq(N)[None, :] ** 2) * N  # cycles per tile


def band(lo, hi, power=1.0):
    spec = np.fft.fft2(rng.standard_normal((N, N)))
    mask = np.clip((f - lo) / max(1, lo * .5), 0, 1) * np.clip((hi - f) / max(1, hi * .3), 0, 1)
    out = np.real(np.fft.ifft2(spec * mask * np.maximum(f, 1) ** -power))
    return (out - out.mean()) / out.std()


mottling = band(2, 10, .5)          # broad colour drift across a part (0.2-1 m)
grain = band(40, 200, .2)           # fine mineral grain (1-5 cm)
speckle = band(90, 256, 0)          # very fine speckle
pits = np.clip(band(30, 90, .3) - 1.9, 0, None)  # occasional small pits
g = .05 * mottling + .042 * grain + .022 * speckle - .2 * pits
OLD_MEAN, OLD_LOW = .846, .52        # the old KayKit grain's mean and minimum
g = OLD_MEAN + g - g.mean()
g = np.clip(g, OLD_LOW, 1.0); g += OLD_MEAN - g.mean()
Image.fromarray(np.clip(g * 255 + .5, 0, 255).astype(np.uint8), 'L').save(OUT, optimize=True)
print('grain', OUT, 'mean %.3f std %.3f min %.3f' % (g.mean(), g.std(), g.min()))
