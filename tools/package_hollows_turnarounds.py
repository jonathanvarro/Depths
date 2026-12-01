"""Package #320's selected built-in imagegen sheets without modifying pixels."""
from pathlib import Path
import hashlib
import html
import json
import shutil
import xml.etree.ElementTree as ET
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art/concepts/hollows-grove-turnarounds-v1"
REF = ROOT / "art/concepts/fungal-hollows-grove-v1"
MANIFEST = OUT / "generation.json"
SCALES = [1.95, 1.65, 1.55, 2.05, 2.25, 0.5]
ANCHORS = [
    "Exposed ribs and skull; right-shoulder shelves; plain staff in left hand.",
    "Hood and travel coat; right-hand short sword; rooted left foot.",
    "Low, wide root body; heavy right striking arm; thinner left brace.",
    "Empty helmet and worn plate; right-hand poleaxe; heavier left-shoulder fungi.",
    "Accepted masculine v2; intact purple bloom; right spear and left leaf shield.",
    "Small ambient husk, one pale pearl; enlarged detail views and separate size panel.",
]


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def scale_svg(assets):
    # A code-native metric diagram, separate from the untouched raster paintings.
    floor, ppm = 320, 110
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 405" role="img" aria-labelledby="title desc">',
           '<title id="title">Proposed modelling heights</title>',
           '<desc id="desc">Shared metric scale beside a 1.7 metre adult. These are proposals, not approved dimensions or measured mesh bounds.</desc>',
           '<rect width="1140" height="405" fill="#171a18"/>',
           '<g font-family="system-ui,sans-serif" fill="#e7dfcc" font-size="15">',
           '<text x="25" y="27">Proposed modelling heights — same scale in every column</text>']
    for metres in (0.5, 1, 1.5, 2, 2.5):
        y = floor - metres * ppm
        svg.append(f'<path d="M55 {y} H1120" stroke="#40453d"/><text x="8" y="{y+5}">{metres:g}m</text>')
    svg.append(f'<path d="M55 {floor} H1120" stroke="#bba77b"/>')
    # Plain adult figure, exactly 187 px = 1.7 metres, head-to-sole.
    svg.append('<g transform="translate(110 133)" fill="#92968d"><circle cx="0" cy="14" r="14"/>'
               '<path d="M-19 35 L19 35 L32 94 L21 99 L12 66 L15 112 L14 187 L2 187 L0 122 L-2 187 L-14 187 L-15 112 L-12 66 L-21 99 L-32 94 Z"/></g>')
    svg.append('<text x="110" y="350" text-anchor="middle">Adult</text><text x="110" y="375" text-anchor="middle">1.70 m</text>')
    for i, (asset, height) in enumerate(zip(assets, SCALES)):
        x, h = 260 + 155 * i, height * ppm
        # Fairy diagram shows total length hovering 0.9 m above the floor.
        y = floor - h - (0.9 * ppm if i == 5 else 0)
        fill = "#9fbec0" if i == 5 else "#b4a079"
        svg.append(f'<rect x="{x-25}" y="{y}" width="50" height="{h}" rx="3" fill="{fill}"/>')
        name = asset["name"].replace("Male Flower Knight", "Flower Knight")
        svg.append(f'<text x="{x}" y="350" text-anchor="middle">{html.escape(name)}</text>')
        label = "0.50 m total" if i == 5 else f"{height:.2f} m"
        svg.append(f'<text x="{x}" y="375" text-anchor="middle">{label}</text>')
    svg.append('</g></svg>')
    return "\n".join(svg)


def main():
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    assert len(data["assets"]) == 6
    references = json.loads((REF / "generation.json").read_text(encoding="utf-8"))
    approved_hashes = {a["file"]: a["sha256"] for a in references["assets"]}
    sections = []
    for i, asset in enumerate(data["assets"]):
        target, reference = OUT / asset["file"], REF / asset["reference_file"]
        if not target.exists():
            shutil.copy2(asset["generated_source"], target)
        with Image.open(target) as im:
            im.verify()
        with Image.open(target) as im:
            im.load()
            asset["width"], asset["height"] = im.size
            asset["mode"] = im.mode
        assert asset["width"] > asset["height"], asset["id"]
        asset["sha256"] = sha(target)
        source = Path(asset["generated_source"])
        if source.is_file():
            assert asset["sha256"] == sha(source), asset["id"]
        asset["reference_sha256"] = sha(reference)
        assert asset["reference_sha256"] == approved_hashes[asset["reference_file"]]
        asset["reference_path"] = reference.relative_to(ROOT).as_posix()
        asset["proposed_height_m"] = SCALES[i]
        asset["height_definition"] = "Including trailing threads, husk about 0.3 m" if i == 5 else "Top in shown stance, including growth or bloom, excluding weapon"
        asset["visual_anchor"] = ANCHORS[i]
        initial = asset.get("initial_generated_source")
        if initial and Path(initial).is_file():
            asset["initial_sha256"] = sha(Path(initial))
        # Keep exact prompts and hashes; no private reference originals are copied.
        title = html.escape(asset["name"])
        sections.append(f'''<section id="{asset['id']}"><h2>H{i+1} · {title}</h2>
<p>{html.escape(ANCHORS[i])}</p>
<a class="sheet" href="{asset['file']}"><img loading="lazy" src="{asset['file']}" alt="{title}: front, side, back and three-quarter turnaround candidate"></a>
<details><summary>Compare approved concept</summary><a href="../fungal-hollows-grove-v1/{asset['reference_file']}"><img class="plate" loading="lazy" src="../fungal-hollows-grove-v1/{asset['reference_file']}" alt="Approved {title} concept"></a></details>
</section>''')
    data["metric_scale_file"] = "proposed-scale.svg"
    data["validation"] = {"pngs_decoded": 6, "approved_reference_hashes_match": 6,
        "visual_review": "All six inspected; scale-marker revision inspected for H1-H5. Painted scale and rotations remain approximate; metric diagram is the proposed height reference.",
        "runtime_tests": "Not applicable: concept art is excluded from Godot import; no models or runtime edits.",
        "owner_review": "approved proportions in chat 2026-11-29" if data.get("owner_approval") else "pending"}
    MANIFEST.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    (OUT / "proposed-scale.svg").write_text(scale_svg(data["assets"]), encoding="utf-8")
    ET.parse(OUT / "proposed-scale.svg")
    nav = " ".join(f'<a href="#{a["id"]}">H{i+1} {html.escape(a["name"])}</a>' for i, a in enumerate(data["assets"]))
    gallery = '''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Depths · Hollows / Grove turnarounds · #320</title>
<style>:root{color-scheme:dark}*{box-sizing:border-box}body{margin:0;background:#111610;color:#e7dfcc;font:17px/1.55 system-ui,sans-serif}main{max-width:1600px;margin:auto;padding:28px}h1,h2{font-family:Georgia,serif;font-weight:400;color:#d7bd89}h1{font-size:2.2rem}a{color:#d7bd89}nav{display:flex;gap:10px;flex-wrap:wrap}nav a,summary{padding:10px 14px;border:1px solid #6d6146;border-radius:3px}section{padding:24px 0;border-top:1px solid #554c38;margin-top:28px;scroll-margin-top:15px}img{max-width:100%;height:auto;display:block}.sheet{display:block;margin:18px 0}.plate{max-height:850px;margin:20px auto}summary{cursor:pointer;width:fit-content}small,.note{color:#b8b4a4}figure{margin:25px 0}.scale{width:100%}@media(max-width:700px){main{padding:16px}h1{font-size:1.7rem}nav a{width:100%}body{font-size:16px}}</style>
<main><h1>Fungal Hollows &amp; Grove — turnarounds</h1>
<p>Six candidates for the proportion check in #320. The original paintings remain the approved design references. The sheets add unseen construction for review; owner approval of these turnarounds is pending.</p>
<p class="note">Painted figures, perspective and labels are approximate. Use the separate metric diagram for proposed heights; 3D construction must resolve view discrepancies and verify animation clearance. Brute stays low and wide; Flower Knight uses accepted masculine v2. Fairy Light is small and ambient.</p>
<nav>''' + nav + '''</nav><figure><img class="scale" src="proposed-scale.svg" alt="Shared proposed metric scale beside a 1.7 metre adult"><figcaption class="note">Height includes growth/bloom, excludes weapons. Fairy: about 0.3 m husk / 0.5 m with threads. Sizes are proposals for review, not measured mesh bounds or gameplay changes.</figcaption></figure>
''' + "\n".join(sections) + '''<section><h2>Production handoff</h2><p>Next after the owner proportion check: rigged opaque models, requested clips, rooted remains, map and bestiary art, native phone/desktop validation. No runtime assets or encounter assignments are changed by these sheets.</p>
<p><a href="generation.json">Exact built-in imagegen prompts, references and hashes</a> · <a href="../../../docs/hollows-grove-turnarounds.md">Handoff and review notes</a></p></section></main></html>'''
    if data.get("owner_approval"):
        gallery=gallery.replace("owner approval of these turnarounds is pending", "the owner approved these proportions for modelling on 2026-11-29")
        gallery=gallery.replace("Next after the owner proportion check:", "The proportion check is approved. Production scope:")
    (OUT / "inspector.html").write_text(gallery, encoding="utf-8")
    (OUT / ".gdignore").write_text("", encoding="utf-8")
    # Check gallery resource links without opening a foreground browser.
    from html.parser import HTMLParser
    class Links(HTMLParser):
        def handle_starttag(self, tag, attrs):
            for key, value in attrs:
                if key in ("href", "src") and value and not value.startswith("#"):
                    assert (OUT / value).exists(), value
    Links().feed(gallery)
    print("PASS: six PNGs decoded; six approved reference hashes unchanged; metric SVG parsed; gallery links resolve.")


if __name__ == "__main__":
    main()
