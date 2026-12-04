# Goblin Trapper source paintings (#356)

[Review five paintings](../art/concepts/goblin-trapper-remake-v1/inspector.html).
Exact built-in image_gen prompts, unchanged output hashes and reference lineage:
`art/source/creature-remake-v1/goblin-trapper/generation.json`.

All five source paintings were owner-approved on 2026-12-03. No model, live binding, rig,
encounter, save or gameplay changes are supplied.

- `body-front.png`: wiry olive-grey goblin, low moss neck scarf, bare head,
  sleeveless leather vest, work-apron panels and two closed fitted hip pouches.
- `body-back.png`: actual rear seams, scarf back folds, belt loops and heels.
- `body-side.png`: left-facing profile for skull, muzzle, torso and pouch depth.
- `snare.png`: one bundled coil of stout cord with a short peg nested at edge.
  Transport-ready prop, not a deployed mechanism or a game-rule change.
- `weapon.png`: separate short hooked utility knife with plain wrapped grip.

Front references only our approved original base goblin. Rear/side reference
the new original front; props use written descriptions only. No third-party
visual inputs. Sources are copied unchanged with original alpha, not repainted
or padded by scripts. Existing approved art remains intact.

## Claude conversion after source approval

Use creatures_v2 biped trapper role with existing timing and rules. Brief height
1.26 m and new_spec's 4,000-triangle budget are later model targets, not image
measurements. Existing spec slots are snare on hand.R and weapon-left on hand.L;
the latter should reference `weapon.png`. Fit to actual hand centres and inspect
snare/attack/transition clearance. Keep props separate and runtime bodies opaque.

The coil's central opening must stay open: new_spec's placeholder alpha plate
fills holes, so author ring/cord geometry or an explicit hole-aware mesh instead.
Preserve its solid readable turns without modelling every tiny fibre. Peg is
part of the same bundle; no long cord should fuse into the actor. Complete
unseen prop surfaces using the painted material palette. No deployed-snare
appearance or mechanics is implied by this source set.

Fit all three body views together; compare actual side geometry as well as
projected colours. Generated drawings are not calibrated metric turnarounds.
Check pouch placement, scarf depth, vest seams, hem, hands and feet in all views.
Front/rear both show pouch flaps while side places the pouch laterally: choose
one coherent lateral pouch construction and do not duplicate pouches per view.
Use explicit reconstruction masks to exclude low-alpha edge haze while retaining
the original PNG alpha. Source-copy, RGBA, corner-alpha and complete-core checks
are recorded in gallery validation.json; model/native/play tests remain later.
Sources and review gallery have `.gdignore`.
