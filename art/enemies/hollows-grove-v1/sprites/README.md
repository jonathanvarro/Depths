# Hollows/Grove sprite fallbacks (#320)

Claude, 2026-11-30. Still poses for the five Hollows creatures, shown where
the game uses a foe's `scene` instead of its 3D `model` (the old dark fight
stage, or with 3D enemies turned off). Rendered from ChatGPT's original
models in this folder, so there is no other source or licence.

- Scale like the painted families: 70 px per metre (`pixel_size` 1/70), feet
  8 px above the bottom edge, hard alpha, one 32-colour palette per creature.
- Poses: idle, attack, hurt, defeated for all; the Shelfbound's fall (lying
  down before it rises), the Root Brute's wind-up and recover, the Sentinel's
  brace and the Knight's guard (rest poses in `combat_screen._rest_pose`).
- Rebuild: render on the hidden desktop with
  `tools/art/render_hollows_fallbacks.gd -- <out>` through
  `tools/testing/background_godot.py`, then
  `python tools/art/build_hollows_fallbacks.py <out>`.
