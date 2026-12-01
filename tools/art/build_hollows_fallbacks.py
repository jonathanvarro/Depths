"""Hollows/Grove sprite fallbacks (#320): reduces the model renders from
tools/art/render_hollows_fallbacks.gd to the painted families' scale
(70 px per metre, hard alpha, a shared 32-colour palette per creature) and
writes each creature's frames.tres and scene.tscn under
art/enemies/hollows-grove-v1/sprites/<id>/.

    python tools/art/build_hollows_fallbacks.py build/local-hollows-fallbacks-v1/raw

Original art: rendered from ChatGPT's original #320 models; no other source.
"""

import json
import os
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "art", "enemies", "hollows-grove-v1", "sprites")
SUPER = 4
PX_PER_M = 70.0
COLOURS = 32
LOOPING = {"idle", "fall", "wind-up", "recover", "brace", "guard", "defeated"}


def reduce(image):
    """4x box reduction; hard alpha at half cover."""
    small = image.resize((image.width // SUPER, image.height // SUPER), Image.BOX)
    pixels = small.load()
    for y in range(small.height):
        for x in range(small.width):
            r, g, b, a = pixels[x, y]
            pixels[x, y] = (r, g, b, 255) if a >= 128 else (0, 0, 0, 0)
    return small


def shared_palette(images):
    """One 32-colour palette over all of a creature's poses."""
    strip = Image.new("RGB", (sum(i.width for i in images), max(i.height for i in images)))
    x = 0
    for i in images:
        strip.paste(i.convert("RGB"), (x, 0), i)
        x += i.width
    return strip.quantize(COLOURS, method=Image.Quantize.MEDIANCUT)


def apply(image, palette):
    rgb = image.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGBA")
    alpha = image.getchannel("A")
    rgb.putalpha(alpha)
    return rgb


def top_row(image):
    box = image.getchannel("A").getbbox()
    return box[1] if box else 8


def main(raw):
    layout = json.load(open(os.path.join(raw, "layout.json"), encoding="utf-8"))
    for creature, size in layout.items():
        poses = sorted(f[len(creature) + 1:-4] for f in os.listdir(raw) if f.startswith(creature + "-") and f.endswith(".png"))
        images = {p: reduce(Image.open(os.path.join(raw, "%s-%s.png" % (creature, p))).convert("RGBA")) for p in poses}
        palette = shared_palette(list(images.values()))
        folder = os.path.join(OUT, creature)
        os.makedirs(folder, exist_ok=True)
        tops = {}
        for pose, image in images.items():
            final = apply(image, palette)
            final.save(os.path.join(folder, pose + ".png"))
            tops[pose] = [top_row(final)]
        res = "res://art/enemies/hollows-grove-v1/sprites/%s/" % creature
        lines = ['[gd_resource type="SpriteFrames" load_steps=%d format=3]' % (len(poses) + 1)]
        for pose in poses:
            lines.append('[ext_resource type="Texture2D" path="%s%s.png" id="%s"]' % (res, pose, pose))
        lines.append("")
        lines.append("[resource]")
        anims = ['{"frames":[{"duration":1.0,"texture":ExtResource("%s")}],"loop":%s,"name":&"%s","speed":8.0}'
                 % (p, "true" if p in LOOPING else "false", p) for p in poses]
        lines.append("animations = [" + ",\n".join(anims) + "]")
        open(os.path.join(folder, "frames.tres"), "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
        width, height, feet = size["width"], size["height"], size["feet_row"]
        centre_y = (feet - height / 2.0) / PX_PER_M
        visual = (feet - min(t[0] for t in tops.values())) / PX_PER_M
        scene = [
            '[gd_scene load_steps=3 format=3]',
            '[ext_resource type="SpriteFrames" path="%sframes.tres" id="frames"]' % res,
            '[ext_resource type="Script" path="res://art/enemies/monsters-v1/pose_bounds.gd" id="mount"]',
            '',
            '[node name="%s" type="Node3D"]' % creature,
            'script = ExtResource("mount")',
            'pose_tops = %s' % json.dumps(tops, separators=(", ", ": ")),
            'metadata/visual_height = %s' % repr(round(visual, 4)),
            'metadata/pivot = Vector2(%d, %d)' % (width // 2, feet),
            'metadata/hover_metres = 0.0',
            '',
            '[node name="Sprite" type="AnimatedSprite3D" parent="."]',
            'position = Vector3(0, %s, 0)' % repr(round(centre_y, 4)),
            'pixel_size = %s' % repr(1.0 / PX_PER_M),
            'billboard = 1',
            'shaded = true',
            'texture_filter = 0',
            'alpha_cut = 1',
            'alpha_scissor_threshold = 0.5',
            'cast_shadow = 0',
            'sprite_frames = ExtResource("frames")',
            'animation = &"idle"',
        ]
        open(os.path.join(folder, "scene.tscn"), "w", encoding="utf-8", newline="\n").write("\n".join(scene) + "\n")
        print(creature, poses, size)


if __name__ == "__main__":
    main(sys.argv[1])
