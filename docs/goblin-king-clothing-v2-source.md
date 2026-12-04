# Goblin King clothing revision (#356)

[Review revised body views and unchanged staff](../art/concepts/goblin-king-remake-v2/inspector.html).

Owner feedback: original King clothing read too much like the Brute in dim
light. This revision changes garment silhouette while retaining face, circlet,
body build and separate staff. Owner authorised the proposed mantle/tabard/clasp
revision; the resulting set was visually approved on 2026-12-03.

Three revised body sources are saved under
`art/source/creature-remake-v1/goblin-king-v2`. Exact built-in image_gen prompts,
unchanged output hashes and reference lineage are in generation.json.

- Broad worn oxblood mantle across both shoulders, ending above elbows,
  revealing heavy forearms. Solid simple hem, no fine fringe.
- Long central hide tabard toward mid-shins, shorter side panels.
- Wide belt with one large battered iron clasp in place of the brass buckle.
- Same meagre broken circlet, face, goblin features, low broad hunch and physique.

Front references original King front; back/side reference revised front, all
our original art. No third-party inputs. `staff.png` remains at its original
`art/source/creature-remake-v1/goblin-king/staff.png` location, referenced directly
by the new manifest/gallery. Its bytes/prompt are unchanged; no second staff
painting or duplicate model is commissioned. Original body paintings remain
intact as earlier variants and are not the proposed clothing selection.

## Claude handoff after visual approval

Use revised body views together. Keep mantle as actual silhouette geometry,
not just a red texture on the Brute's shape. Fit left/right mantle overlap,
clasp, tabard front/rear length and arm gaps consistently. Allow leg movement
and keep tabard/mantle clear through staff-plant and other existing clips.
Check silhouette under actual dim gameplay light, at phone size and from side
and rear; no claim of live low-light validation is made by this painting task.
The underlying King biped role, proposed 1.97 m height and existing animation/
gameplay contracts remain authoritative. Model/play approval is separate.

Original alpha and generator PNGs are unmodified. Use explicit object masks
to exclude low-alpha edge haze. Generated views require alignment, not assumed
calibrated orthographic projection. Source copy/RGBA/corner/core-framing checks
are in gallery validation.json; no 3D/runtime changes supplied. Source/review
folders have `.gdignore`.

16 source checks pass: 12 for the new body views and four for the unchanged
staff reference. Front hands/feet are complete but have tight margins. Side
dimensions differ and torso turns slightly; align silhouette/pose explicitly.
Rear circlet drawing also shows a gap: preserve the original front break and
reconcile one coherent circlet model rather than duplicating breaks per view.
