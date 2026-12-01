# Rooted remains — #320

Three original anonymous solid dressing pieces derived from approved plate
05: seated-husk (628 triangles), cloak-helmet-mound (292), buried-ribs (508).
Each has one opaque draw, no skeleton/animation, Light3D, collision, search,
loot or companion identity. +Z front, y=0 floor, metric bounds in catalog.json.
Place at a room edge / against actual rock, keeping the walking centre free.
The seated husk is a ground prop against a wall, not a sprite-centre mount.

The wrapper supplies the same physical-UV age/grain shader as the creatures;
`set_motion` is a no-op because these poses are static. Normal material never
writes alpha. No external skeleton/body or private character was used.
Editable masters are separate in build/local-hollows-grove-v1/masters.
Rebuild with tools/hollows_grove/build.py and prepare.py; native captures and
validation share the creature inspector. Claude owns later floor placement.
