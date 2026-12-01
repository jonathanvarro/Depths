# Art library and cleanup (#328)

[Open the catalogue](art-library/index.html). It is an offline browser over
the current repository, with search, region/category/status/next-step filters,
shareable filter URLs, pagination and an exportable conversion queue. Existing
runtime folders stay in place; `art/README.md` is the navigation entry point.
`docs/` and `tools/` are already excluded by both game export presets.

The first pass groups **489 world scenes into 427 object entries** through
known Dressing replacements, pure scene wrappers, enemy model/sprite bindings
and curated equivalents. Inventories, portraits, interface art, source and
review material are browsed as kits rather than hundreds of colour/frame
variants. Current means resolved production-reference evidence, not proof of
placement on every generated floor. This does not change the live game.

## Views and evidence

| View | Content |
| --- | --- |
| Current assets | Referenced 3D/2D world scenes and painted libraries. |
| Conversion queue | Next work, with source preparation/modelling separated from adaptation, hookup and review. |
| Model / art ready | Existing but unbound replacements and pending deliveries, explicitly distinguished from live bindings. |
| Concepts & sources | Selected concepts, source kits and concept libraries; approval is recorded only where known. |
| Archive & review | Explicitly superseded comparisons and unresolved library material, hidden from the default view. |
| All objects | The combined index. |

Each world-object record provides a stable ID, current/candidate scene, model
references, region (or Shared/review when uncertain), source and thumbnail
where known, next action, approval note, exact production callers and retained
variants. A thumbnail can be a **painting or texture reference**, not a model
render; it is labelled accordingly. No random texture atlas is used as a
model preview. The canonical scene is the authoritative entry point; a model
dependency list can also include shared actor resources.

The first seven curated tasks are:

| Object | Next work |
| --- | --- |
| Goblin stash | Simplify cords/fringes in a source painting or hand-clean the existing local TripoSG foundation; preserve closed/empty states. |
| Ancient stonework | Prepare a whole three-quarter structure without glow, then model the mass; retain the pulse separately. |
| Iron seam | Existing fresh/worked 3D model; review the older quest binding and worked save state. |
| Lower water gate | Existing 3D gate; review puzzle dispatch, opening states and stair replacement. |
| Lamp-eaters' lamp | Adapt a suitable existing lantern after checking floor registration and states. |
| Fallen traveller A/B | Main already uses the models; review older quest-context pictures and intended identity. |

The seven delivered Hollows/Grove object groups and five regional equipment
pictures are now merged and live (#324/#327); their obsolete pending-delivery
labels have been removed. Nine additional static timber/rock/debris props from
#332 link to their source paintings and native gallery. The queue also includes
automatically identified **review candidates**.
These thirty are not thirty approved modelling commissions: thin decals,
water surfaces and other painted effects may remain 2D. Use **Next step** to
show only the two confirmed source-preparation tasks or the four binding
reviews. The remaining ready replacement is the iron seam; its quest context
still needs review. Merged regional inventory pictures are current art outside
the 3D conversion queue.

The masculine Flower Knight v2 remains selected. Its v1 image is explicitly
archived as a retained linked comparison. No rejected unlockable character
has been added to the production set.

## Dependency audit and completed cleanup

`tools/art_library/build_catalogue.py` reads tracked project files without
executing game or art-builder code. Production roots include title/Main and
data/theme resources that can be selected or discovered by folder listing.
It follows resource paths, simple GDScript string constants/concatenations and
directory-plus-literal IDs. It applies Dressing's explicit model substitutions
and retains unknown directory references as **possible uses**, rather than
claiming an asset is unused. Art scripts, catalogues, documentation, galleries,
relative links and import metadata also contribute retention evidence.

Enemy `scene`/`model` pairs are reconciled: their sprites remain required for
the `enemy_models` setting. A model available beside an old quest binding is
marked ready or a hookup review, not automatically declared in use there.
Arbitrary runtime string construction, resource inheritance, procedural
placement and cached saves still need caller review before removing visuals.
Regions inferred from library names are navigation hints, not gameplay rules.

The completed deletion is deliberately narrow: **nine generated `.png.import`
sidecars, 8,994 bytes**, under the existing tracked
`art/source/events-trinkets-v1/.gdignore`. Each had its retained source file,
the correct importer/source declaration, and no tracked path/name/UID consumer.
Their hashes, ignored parent and retained source are recorded in
`tools/art_library/removed-metadata.json`. The cleanup routine validates every
target/hash first, writes a recoverable ledger, then removes only individual
sidecars within `art/source`. It never deletes an image or recurses directories.

**Every painting, mesh, editable master, licence and provenance file remains.**
The [cleanup report](art-library/cleanup-report.md) records the removals and
the largest duplicate groups. All **118 byte-identical visual groups** remain:
source/runtime copies and review comparisons can be intentional. The audit
does not claim that removing these nine sidecars materially reduces the
1.30 GiB art footprint. The main improvement is a clean navigation surface.

## Maintaining the library

Rebuild using Python 3 (standard library only):

```text
python tools/art_library/build_catalogue.py
python tools/art_library/test_catalogue.py
```

New tracked world scenes and kits are discovered automatically. Curated
object IDs, source selections, aliases, approval decisions, regions and next
steps live in `tools/art_library/registry.json`; generated catalogue files
must not be edited by hand. Add an exact replacement relationship only after
checking the caller. Do not group unrelated objects because their filenames
or version numbers look similar.

Pending PR records are an explicitly dated production snapshot: PR #324 head
`25b2207d`, PR #327 head `10c98e2c`, against main `3db56600`. When a delivery
merges, reconcile its curated pending record with the newly discovered scene
or kit before rebuilding; remove the pending claim and verify the actual game
binding. Until then its missing files are not evidence of unfinished modelling.

Future metadata cleanup is dry by default. To apply only candidates passing
the same guards, explicitly use `--apply-metadata-cleanup`. Visual deletion
requires reconciling its callers, fallback/state use, builder inputs and review
links first. Keep selected source pictures and provenance even after conversion.

For TripoSG sources, follow `docs/local-3d-generation.md` and AGENTS.md: one
whole uncropped object, three-quarter view, plain/transparent background, no
flames/glow/smoke/mist/water, simple cords/fringes/torn cloth. Generated shapes
still need Blender cleanup, scale/UV/material work, state wrappers and native
placement review. No new art, generated mesh or animation was commissioned here.

## Validation

- Ten regression scenarios cover comment-only paths, unresolved dynamic
  references, Dressing substitution, retained enemy fallbacks, unbound existing
  models, UID/tool consumers, changed metadata, exact-duplicate retention and
  narrow metadata removal without deleting source pictures.
- Headless browser checks cover default/current isolation, queue priorities,
  next-step and region/search filters, empty states, ready/archive/source views,
  URL persistence, pagination, references and JSON download. Desktop and
  landscape/portrait narrow layouts load without horizontal overflow or script
  errors. Private browser context only; no owner browser profile or visible UI.
- Generated records validate unique IDs, local targets and binding evidence.
  No game scene, resource, script, rule or export preset was changed. Local
  captures/results: `build/local-art-library-v1/`.
