# Rats, spiders and goblins: painting first, then the model (owner, 2026-12-02, #356)

The owner wants the 3D creatures made **consistently and truthfully**, and asked that the rough
rats, spiders and goblins come first. In practice that means every creature follows the route
that produced the Executioner (`docs/executioner-3d.md`):

> **approved painting → 3D shape from that painting → colours from that painting → rig and clips**

The finished model is checked against its painting. Nothing is borrowed from another creature's
base mesh, and no colour is invented apart from filling hidden spots.

## Why the current ones look rough

None of them was made from a painting of that creature.

| Family | Live models now | Made from |
|---|---|---|
| Spiders (spider, venom spider, webspinner) | `field-creatures-3d-v1` | one 270-triangle CC0 spider base, recoloured from a 32-colour palette |
| Goblins (goblin, guard, archer, drummer, trapper, brute, gate captain, King) | `fortress-goblins-3d-v1`, `combat-roster-3d-v1`, `goblin-elites-3d-v1` | one shared CC0 goblin body (2,275 triangles), with a role kit on top and palette colours |
| Rats (rat, great rat, Old Whisker) | `creatures-predatory-v3` | a rounded CC0 rat base with authored fur |
| Tutorial starved rat, small spider | flat sprites only | — |

## The roster, in order

Each wave starts only when the one before it plays well. The rats go first because they are
the simplest bodies and prove the format before the larger families.

| Wave | Creature | Height (current) | Paintings needed | Clips to match (same names, so the fight needs no rule change) |
|---|---|---|---|---|
| 1 Rats | rat | 0.41 m | body side, body other side or top* | idle, walk, run, attack, hurt, fall |
| | great rat | 0.54 m | same | same |
| | starved rat (tutorial) | ~0.35 m | same | same (replaces its sprite) |
| | Old Whisker (named leader) | ~0.6 m, "big as a dog", grey as ash | same | same |
| 2 Goblins | goblin | 1.26 m | body front, body back, body side, knife, buckler | idle, attack, hurt, fall |
| | goblin guard | 1.43 m (helm) | front, back, side, helm on, round shield, weapon | + brace |
| | goblin archer | 1.33 m | front, back, side, crooked bow | + draw |
| | goblin drummer | 1.26 m | front, back, side, war drum, beater | + drum |
| | goblin trapper | 1.26 m | front, back, side, snare, weapon | + snare |
| | goblin brute | 1.41 m | front, back, side, weapon | + heavy, wind-up, recover |
| | gate captain | 1.40 m | front, back, side, horn, weapon | + heavy, wind-up, horn, rally |
| | Goblin King | 1.97 m | front, back, side, horned-skull staff | + plant |
| | Skarn (named leader, a brute) | ~1.45 m | front, back, side, weapon | brute's |
| 3 Spiders | small spider (tutorial) | small | body from above-front, body from below or behind*, side profile | idle, walk, attack, hurt, fall |
| | spider | | same | + web, venom |
| | venom spider | | same | same |
| | webspinner | | same | same |
| | Broodmother | 0.95 m | same | + call |
| | The Pale Spinner (named leader) | | same | spider's |

\* The second view is a separate painting of the same creature in the same pose. It colours
the side the first painting can't see.

Existing direction to keep:
- The goblin lineup notes in `art/concepts/fortress-goblins-v1/README.md`, owner 2026-11-11:
  the guard's narrow iron helm and round shield, the archer's low moss hood and crooked bow,
  and the King's broad hunch, broken circlet and horned-skull staff.
- The "upper mine" stage of `docs/enemy-art-direction.md`: recognisable, worn, hungry, and
  physically plausible.

**New paintings must be original.** Use the written descriptions only. Never use a
third-party picture as an image input. At the owner's request, the signed November references
and the 2026-11-11 lineup sheet made from them were deleted on 2026-12-02; they were only ever
meant as broad inspiration.

## What each painting must be

This adds to the general contract in `docs/local-3d-generation.md`. The Executioner taught
these:

1. **One creature, whole, holding nothing.** Weapons, shields, drums, bows, staffs and snares
   are each painted on their own as a single object.
   - The Executioner's axe was fused into his body and was the hardest part to remove.
   - A separate painting becomes its own rigid part that can swing.
   - Hands stay open or loosely curled, a hand-width from the body.
2. **Painted from the side that shows the most of it**, because the painting is projected onto
   the model as its colours. A steep three-quarter view leaves half the creature uncoloured.
   - Goblins: straight on from the front (turned 15° at most), straight behind, and
     a clean left-facing side profile. Owner added the side view as standard on
     2026-12-03 after side-profile weaknesses in the converted models. Match
     anatomy, stance and clothing across all three. Use the side for shape depth
     and colour projection, then compare the model from all three directions.
   - Rats: a clean side profile, facing left. Rats are symmetric, so it colours both flanks. A
     second painting from above.
   - Spiders: a high view from above and in front, legs spread so none crosses another. A
     second painting from below or behind, plus a clean side profile for body height
     and leg-joint depth (owner side-view standard carried forward 2026-12-03).
     Far-side legs may naturally overlap in the true side view; primary and underside
     views must show the complete eight-leg anatomy.

   (The owner is fine with this in place of the general "three-quarter view" rule,
   2026-12-02: use whichever works more easily. The shape generator handled the
   Executioner's front view well.)
3. **A calm, neutral standing pose**, the same in every painting of that creature.
   - Feet flat and apart.
   - Arms clear of the torso.
   - Rats: four feet down.
   - Spiders: legs evenly spread, body level.

   The animation comes from the rig; the painting supplies shape and colour.
4. **Thin parts drawn solid.** Spider legs, rat tails, whiskers, bowstrings and ear tufts
   shatter in the shape generator.
   - Paint legs and tails as clear, unbroken shapes. They are rebuilt by hand in Blender to the
     painted proportions and coloured from the painting.
   - Leave out whiskers and the bowstring. The string is added as geometry.
5. **One family look.** Use the same wording, light and finish across a family, so they read as
   one world. Match the sharp, gritty painting style of the approved Executioner
   (`art/source/jail-execution-sharp-v3/06-executioner-undead-study.png`): worn leather, rust,
   grime, sickly skin. Goblins share one body build, and roles differ by gear, hood or helm and
   bearing. Rats share one anatomy, as do spiders.
6. **Transparent alpha**, with exact prompts and unmodified outputs kept in
   `art/source/creature-remake-v1/<id>/`, plus a `generation.json`. Shape paintings follow the
   names used here: `body-front.png`, `body-back.png`, `body-side.png`, `body-top.png`, and one
   `<prop>.png` per object.

### Prompt (fill in the brackets)

```text
Paint exactly one [CREATURE + ROLE DETAILS] for the dark, gritty dungeon crawler
Depths, as a source painting for a 3D model. Show it whole and uncropped, centred
with clear transparent margins, seen [straight from the front | straight from
behind | in clean side profile facing left | from directly above | from above and
in front], in a calm neutral standing pose: [POSE NOTES: feet flat and apart, arms
clear of the body, hands open and empty | four feet down | legs evenly spread].
It holds nothing. Sharp, gritty painted finish matching the approved Executioner:
worn, muted, grimy materials and clear, even lighting that explains the solid forms.
Genuine transparent alpha background.

No background, scenery, ground plane, plinth or cast shadow. No other creatures,
scale figures, labels, measurements, borders or extra views. No weapons, shields,
tools or carried objects (they are painted separately). No flames, glow, smoke,
mist or water. Draw legs and tails as solid unbroken shapes; leave out whiskers
and loose strands.
```

For a carried object, use the general prompt in `docs/local-3d-generation.md`, painted
straight on and flat-side to the viewer.

## How each painting becomes a model (Claude)

This is the Executioner's route, generalised. It is now built and proven:
`tools/creatures_v2` (one JSON spec per creature, family rigs and clips in `families/`). Read
`docs/creatures-v2-pipeline.md`.

1. **Shape:** TripoSG from the body painting, three seeds; keep the closest. Scale it to the
   height above, feet on the floor, facing +Z. Rat tails are rebuilt from the side painting's
   outline (`rebuild.py`); spider legs still by hand.
2. **Colours:** the paintings are projected onto the faces each one sees, into one atlas per
   creature: 1024² for the rank and file, 2048 × 1024 for leaders and bosses. Mipmapped and
   opaque. Hidden spots are filled from the nearest painted colour.
3. **Props:** each carried object is built from its own painting as a rigid part on the hand,
   in the same mesh and draw.
4. **One rig per family**: one biped for all goblins, one quadruped for the rats, one eight-leg
   rig for the spiders. Each family's clips are authored once and fitted to each member, so a
   family moves alike. Clip names and the play/sample/set_motion API stay as they are now, so
   the live game swaps models without rule changes.
5. **Budgets:**

   | Kind | Triangles | Draws |
   |---|---|---|
   | Rank and file | 3,000–4,500 (several share the screen) | 1 |
   | Leaders and bosses | up to 9,000 | 1 |

6. **Truthfulness check:** each family's `check.gd` renders the model from its painting's
   viewpoint, puts it beside the painting on a review page, and reports how well the
   silhouettes overlap. The Executioner's overlap was 85%; aim for 85% or more.
7. **Live and native checks:** the existing fight, elite and tutorial checks, plus captures on
   the hidden desktop at phone size.

The current models stay in the repo as fallbacks (`docs/art-library.md`) until the owner has
seen each new one in play.

## Who does what

| Step | Who |
|---|---|
| The paintings | ChatGPT (built-in image generation) |
| Approving each painting | the owner. **Nothing is modelled before that.** |
| Shape, colours, rig, clips, hookup and checks | Claude |

Start with wave 1: the four rats, two paintings each.
