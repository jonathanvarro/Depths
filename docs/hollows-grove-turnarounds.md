# Hollows and Grove turnaround review (#320)

2026-11-29. Six proportion candidates are in
`art/concepts/hollows-grove-turnarounds-v1/inspector.html`, each with front,
side, back and three-quarter views and a generic adult comparison. Open a
sheet at full size; expand its approved concept to compare the identity.
The selected Flower Knight is the accepted **masculine v2**.

These are the first stage of `docs/hollows-grove-models-brief.md`, not model
delivery. Its instruction is: "The owner checks these quickly; they are not
a new design round." Owner approval of the new turnarounds is **pending**.
The earlier concept approval remains recorded separately and unchanged.

## Proposed proportions

The diagram `proposed-scale.svg` uses a single metric scale and a 1.70 m
generic adult. Sizes are proposals for the owner check, not gameplay numbers.
Height includes growth/bloom in the shown stance and excludes weapons.

| Creature | Proposed height | Construction to retain |
| --- | --- | --- |
| H1 Shelfbound | 1.95 m | Tall exposed ribs, right-shoulder shelves, left-hand broken staff |
| H2 Fallen Explorer | 1.65 m, hunched | Hood/coat, right-hand short sword, rooted left foot |
| H3 Root Brute | 1.55 m, low stance | Broad body (about 1.8 m proposed width), massive right striking forelimb |
| H4 Hollow Sentinel | 2.05 m to fungi | Empty helmet, corroded plate, right-hand poleaxe, heavier left shelves |
| H5 Flower Knight | 2.25 m including bloom | Masculine duelist, intact flower, right spear, left leaf shield |
| H6 Fairy Light | 0.30 m husk / 0.50 m with threads | One pearl in an asymmetric open fungal husk; ambient |

Painted figures and guides remain approximate even after a targeted scale
revision. In particular, the Brute and Knight paintings still make the
adult smaller than the metric proposal. Use the separate diagram and this
table for proposed size; do not derive mesh metres from painted labels.
The Fairy's four large views are detail enlargements, not its world size.

All views were visually inspected for identity, full silhouettes, weapon
handedness, asymmetric growth, empty Sentinel helmet, the masculine Knight
and the Fairy's ambient role. The images are painted studies, not exact
orthographic blueprints: some front/side views retain perspective and fine
fungal/cloth attachments differ between rotations. Resolve these against
the approved plate during a coherent 3D blockout. Do not reproduce every
tiny painted strand as geometry; silhouettes, joint clearance and opaque
materials must survive the phone budget. Proposed width and weapon reach
still need verification against the brief's 2 m cell / declared boss arena.

## Provenance and validation

All six sheets use built-in imagegen from the existing approved project
PNGs. H1-H5 received a targeted scale-marker edit; those exact prompts and
initial candidate hashes remain in `generation.json`. H6 uses its initial
sheet. The six selected PNGs are copied byte-for-byte, not processed by a
Python image editor. The scale diagram is a separate code-native SVG.
No user reference originals, private bodies, third-party meshes or external
motion are introduced.

With Pillow installed, `python tools/package_hollows_turnarounds.py` records PNG dimensions and
SHA-256 hashes, checks the six reference hashes against the existing approved
manifest, parses the scale SVG and checks gallery resource links. Concept art
has `.gdignore`; no Godot scenes, animation clips, import settings, encounter
bindings, saves, rules or sounds change. Runtime and physical phone checks
belong to production models, not this raster review.

## Next after the proportion check

Build H1-H6 with the existing wrapper API and named clips in the brief,
then the three static rooted remains. Follow the agreed opacity, metric
registration, animation-envelope and draw budgets. Supply map silhouettes,
bestiary thumbnails, optional original/CC0 cries and native private-desktop
desktop/phone captures. Claude owns later live EnemyType, encounter, ambient
and dressing assignment. The selected #304 Glow and toll rules are already
built; creature glow remains mood-only and does not add gameplay lights.

Work is isolated on `codex/hollows-grove-turnarounds-320`; the shared main
checkout's quartermaster merge found at task start was left to its owner. #320 stays open
until the entire production checklist, including owner check, is fulfilled.
