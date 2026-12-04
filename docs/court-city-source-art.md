# Court’s Undercroft and City quest source paintings (#352 A2–A5)

[Offline review gallery](../art/concepts/court-city-v1/inspector.html) ·
[Exact built-in imagegen prompts, output paths and immutable hashes](../art/source/court-city-v1/generation.json).

Living-city architectural follow-up: [three elven-foundation alternatives](living-city-elf-views.md); C selected as architectural direction; original view and A/B retained.

Owner requested Undercroft first, then three finds, district surfaces and the
sealed archway/living-city view. **31 original paintings** delivered in that order:

| Set | Sources |
| --- | --- |
| Undercroft surfaces | wall, floor, ceiling |
| Traps | razor wire ready/slack; bleeding floor ready/jammed/sprung; iron/bronze spike panels |
| Six dressing props | feeding chair, donor cot, bronze basin, collapsed banquet table, sealed preservation niche, Court storage urn |
| Three quest finds | preservation ledgers, boundary controls, routing records |
| District surfaces | wall/floor/ceiling each for Keepers’ Watch, Public Infirmary and Temple Precinct |
| Portal | closed/open archway sources and a separate living-city view |

Source proposals, not owner-approved models or live replacements. Existing art,
themes, events, quests, numerical rules, placement and saves remain authoritative.
No 3D conversion, animations, sounds, gameplay or live binding is supplied.
The living-city map and City equipment icons are outside this commission.

## Sources and surface candidates

All original PNGs are copied unchanged. Twelve square 1254px surface masters live
under `art/textures/court-city-v1`; eighteen transparent whole-object/state sources
and the opaque living-city view live under `art/source/court-city-v1`. Dimensions
vary with object shape and remain generator-native. Nothing was bitmap resized,
repainted or alpha-edited. The manifest retains state-base hashes and exact prompts.
Generated source alpha is not certification of reconstruction masks or runtime
opacity; apply #333’s explicit mask correction before local shape generation.

Surface imports: lossless, 512px size limit, mipmaps. StandardMaterial3D candidates
are opaque, repeating, linear-with-mipmaps, roughness 0.88/specular 0.18, no emission,
normal maps or time terms. Whole-face wall mapping: 2m × 2.4m (256×213px/m);
floor/ceiling: 2m square (256px/m). No themes or UV authority changed.

Raw repeats and edge mean-absolute-RGB diagnostics are in the gallery/manifest.
**Not certified seamless.** Claude repairs derived runtime siblings using the
established minimum-error-cut workflow, retaining masters, then repeat-tests and
checks real lantern lighting. Highest differences: Keepers wall vertical 27.98,
Infirmary floor vertical 27.61, Temple mosaic horizontal/vertical 26.64/25.66.
Mosaic bands, wall course cadence and bronze strips need visual junction review;
matching edge pixels alone cannot certify a coherent repeated motif.

## Shared construction and state handoff

Reconstruct one master per state group, then model its other states by moving
or replacing parts. Independent image reconstructions will not match. Edited
paintings have small texture/shape drift despite the shared image lineage.

- **Razor wire:** ready/slack must keep the same anchor sockets and registration.
  The slack study retains the near pin in its support while releasing tension;
  refine this mechanical relationship rather than treating the image as an
  engineered mechanism. Use a simple authored wire curve after reconstruction.
- **Bleeding floor:** retain one slab, five slots and gutters; model retracted,
  wedged and raised blade states. Sprung painting shows modest blade ridges:
  sharpen/raise the silhouette for clear hazard readability in 3D. Fit the slab
  into caller floor rather than adding an unintended raised obstacle. Restore
  ready/jammed/sprung immediately; still mode must not creep.
- **Spike panels:** the bronze view is a material sibling of the iron master.
  Author the maximum **0.35m projection from the actual wall face**, measured
  in 3D, including backing/brackets. Picture perspective cannot prove depth.
- **Archway:** closed/open show the same frame, feet and marker positions, but
  open-source surface detail drifts. Reuse the closed frame and author the seal
  leaves; do not reconstruct the two full frames independently. Open aperture
  must be genuine empty geometry. Proposed outer fit under 2m width/2.4m roof;
  establish measured aperture and passage clearance with the live caller before
  binding. Higher lair ceilings do not permit exceeding the ordinary-room fit.

All new props need y=0 registration and the existing +Z-facing convention after
conversion. State setters, set_motion, exact still mode, saved interaction flags
and existing effect/light authority remain the caller’s contracts. These sources
are appearance guidance, not new world IDs, prompts or mechanical rewards.

## Finds, dressing and composition

The three finds have distinct silhouettes/functions. Their intended shared
bar/three-notch mark appears differently across paintings (including E-like forms
on the arch); choose one original canonical mark and apply it consistently in
modelling. Generated marks are proposals, not new lore or a written language.
Do not rely on tiny label plaques to communicate quest function.

The niche is sealed furniture with a human relief; it supplies no named corpse
or living actor. Reuse existing Execution blood gutters where needed rather than
reconstructing duplicate gutters. Basins contain no water; all magical effects,
flames, blood motion and occupants remain separate production work. Room
composition is not decided by these single-object views. The bronze urn is the
sixth static furnishing proposal, not a newly introduced gameplay container.

The separate portal view is a calm pre-burial plaza with a running fountain,
public sanctuary, colonnade and ordinary residents. The gallery’s CSS overlay is
only a crop study. Precise geography must be reconciled against the approved
ruined plaza; central sanctuary alignment does not prove matching landmarks.
The fountain and boundary stone are partly cropped within a narrow aperture.
Human attire is a broad concept choice, not resolution of the owner’s open
past-era costume decision. The painting is not a city-map replacement or a 3D
asset. Keep it outside the arch’s mesh/texture and assign it only after review.

## Retained inspiration and verification

All eight owner-supplied imperfect-restoration samples are saved unchanged with
SHA-256 provenance and a local index at
`E:/GitHub/Depths/build/art-references/imperfect-restoration/index.html`.
The black high-collared sample remains in `build/art-references/court-attire`.
These are local references, not redistributed public production art.

Source intake passed 129 checks (160 with retained-hash verification); isolated
headless Godot 4.7.2 material checks: 72; native Mobile materials: 96 checks/24
neutral-warm captures; native phone-size source review: 93 checks/62 dark-light
captures; Edge gallery: 17 checks. Private desktops never foreground, clean
native stderr. Physical iPhone, individual owner art review and live review remain.
Catalogue regression tests: 10 pass after registration. Local evidence: `build/local-court-city-v1`.

Rebuild with `tools/court_city_art/package.py`; `prepare.py` creates the ignored
minimal project, then import it before running `materials.gd`. Use the private
desktop launcher for `materials.gd` and `sources.gd`; source review takes absolute
repo and output paths after `--`. Gallery check: `check_gallery.cjs`. Register
sources with `register.py`, then rebuild the art catalogue. Never import the
whole checkout just to review these surface candidates.
