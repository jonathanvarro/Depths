# Art cleanup evidence (#328)

Generated from the tracked checkout. Runtime paths and all visual files remain unchanged.

## Completed cleanup

Removed 9 generated texture-import sidecars (8,994 bytes) from an already Godot-ignored source folder. Each passed source-file, ignored-parent, path/name consumer and UID-consumer checks. Original masters remain.

| Removed metadata | Retained source |
| --- | --- |
| `art/source/events-trinkets-v1/bloodstone-master.png.import` | [bloodstone-master.png](../../art/source/events-trinkets-v1/bloodstone-master.png) |
| `art/source/events-trinkets-v1/buried-cache-master.png.import` | [buried-cache-master.png](../../art/source/events-trinkets-v1/buried-cache-master.png) |
| `art/source/events-trinkets-v1/buried-cache-used-master.png.import` | [buried-cache-used-master.png](../../art/source/events-trinkets-v1/buried-cache-used-master.png) |
| `art/source/events-trinkets-v1/defiled-shrine-master.png.import` | [defiled-shrine-master.png](../../art/source/events-trinkets-v1/defiled-shrine-master.png) |
| `art/source/events-trinkets-v1/defiled-shrine-used-master.png.import` | [defiled-shrine-used-master.png](../../art/source/events-trinkets-v1/defiled-shrine-used-master.png) |
| `art/source/events-trinkets-v1/fouled-well-master.png.import` | [fouled-well-master.png](../../art/source/events-trinkets-v1/fouled-well-master.png) |
| `art/source/events-trinkets-v1/fouled-well-used-master.png.import` | [fouled-well-used-master.png](../../art/source/events-trinkets-v1/fouled-well-used-master.png) |
| `art/source/events-trinkets-v1/moth-wing-brooch-master.png.import` | [moth-wing-brooch-master.png](../../art/source/events-trinkets-v1/moth-wing-brooch-master.png) |
| `art/source/events-trinkets-v1/slingers-thumb-ring-master.png.import` | [slingers-thumb-ring-master.png](../../art/source/events-trinkets-v1/slingers-thumb-ring-master.png) |

Hashes and exact checks are retained in [cleanup.json](cleanup.json) and `tools/art_library/removed-metadata.json`.

## Visual duplication shortlist

119 groups have byte-identical visuals. None is a confirmed visual deletion candidate: a source, runtime export, build input or linked comparison can legitimately share pixels. The table shows up to twenty groups with the largest duplicated byte count; inspect their recorded consumers before reconciling them.

| Same-content copies | Duplicated bytes | Evidence / decision |
| --- | ---: | --- |
| [art/concepts/descent-horror-v1/unfolding.png](../../art/concepts/descent-horror-v1/unfolding.png)<br>[art/source/descent-horror-v1/unfolding-master.png](../../art/source/descent-horror-v1/unfolding-master.png) | 3,005,525 | 9 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/marrow-shepherd.png](../../art/concepts/descent-horror-v1/marrow-shepherd.png)<br>[art/source/descent-horror-v1/marrow-shepherd-master.png](../../art/source/descent-horror-v1/marrow-shepherd-master.png) | 2,984,944 | 11 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/borrowed-pack.png](../../art/concepts/descent-horror-v1/borrowed-pack.png)<br>[art/source/descent-horror-v1/borrowed-pack-master.png](../../art/source/descent-horror-v1/borrowed-pack-master.png) | 2,945,422 | 10 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/choir-of-one.png](../../art/concepts/descent-horror-v1/choir-of-one.png)<br>[art/source/descent-horror-v1/choir-of-one-master.png](../../art/source/descent-horror-v1/choir-of-one-master.png) | 2,921,536 | 9 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/underhound.png](../../art/concepts/descent-horror-v1/underhound.png)<br>[art/source/descent-horror-v1/underhound-master.png](../../art/source/descent-horror-v1/underhound-master.png) | 2,917,238 | 20 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/reference-creatures-v1/thorn-regent.png](../../art/concepts/reference-creatures-v1/thorn-regent.png)<br>[art/source/reference-creatures-v1/thorn-regent-master.png](../../art/source/reference-creatures-v1/thorn-regent-master.png) | 2,902,380 | 8 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/reference-creatures-v1/ribbound-wraith.png](../../art/concepts/reference-creatures-v1/ribbound-wraith.png)<br>[art/source/reference-creatures-v1/ribbound-wraith-master.png](../../art/source/reference-creatures-v1/ribbound-wraith-master.png) | 2,888,709 | 8 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/sleeper-beyond-revised.png](../../art/concepts/descent-horror-v1/sleeper-beyond-revised.png)<br>[art/source/descent-horror-v1/sleeper-beyond-revised-master.png](../../art/source/descent-horror-v1/sleeper-beyond-revised-master.png) | 2,862,649 | 9 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/open-door.png](../../art/concepts/descent-horror-v1/open-door.png)<br>[art/source/descent-horror-v1/open-door-master.png](../../art/source/descent-horror-v1/open-door-master.png) | 2,824,170 | 9 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/weight.png](../../art/concepts/descent-horror-v1/weight.png)<br>[art/source/descent-horror-v1/weight-master.png](../../art/source/descent-horror-v1/weight-master.png) | 2,803,093 | 9 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/sleeper-beyond-first.png](../../art/concepts/descent-horror-v1/sleeper-beyond-first.png)<br>[art/source/descent-horror-v1/sleeper-beyond-first-master.png](../../art/source/descent-horror-v1/sleeper-beyond-first-master.png) | 2,789,375 | 10 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/reference-creatures-v1/cinder-eye.png](../../art/concepts/reference-creatures-v1/cinder-eye.png)<br>[art/source/reference-creatures-v1/cinder-eye-master.png](../../art/source/reference-creatures-v1/cinder-eye-master.png) | 2,697,714 | 8 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/drowned-bell.png](../../art/concepts/descent-horror-v1/drowned-bell.png)<br>[art/source/descent-horror-v1/drowned-bell-master.png](../../art/source/descent-horror-v1/drowned-bell-master.png) | 2,695,941 | 10 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/sleeper-beyond.png](../../art/concepts/descent-horror-v1/sleeper-beyond.png)<br>[art/source/descent-horror-v1/sleeper-beyond-master.png](../../art/source/descent-horror-v1/sleeper-beyond-master.png) | 2,626,744 | 10 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/drowned-bell-revised.png](../../art/concepts/descent-horror-v1/drowned-bell-revised.png)<br>[art/source/descent-horror-v1/drowned-bell-revised-master.png](../../art/source/descent-horror-v1/drowned-bell-revised-master.png) | 2,585,465 | 9 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/reference-creatures-v1/veiled-sovereign.png](../../art/concepts/reference-creatures-v1/veiled-sovereign.png)<br>[art/source/reference-creatures-v1/veiled-sovereign-master.png](../../art/source/reference-creatures-v1/veiled-sovereign-master.png) | 2,565,876 | 8 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/features/web-silk-v2/silk.png](../../art/features/web-silk-v2/silk.png)<br>[art/source/expedition-v1/web-intact.png](../../art/source/expedition-v1/web-intact.png) | 2,480,209 | 11 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/descent-horror-v1/hollow-interval.png](../../art/concepts/descent-horror-v1/hollow-interval.png)<br>[art/source/descent-horror-v1/hollow-interval-master.png](../../art/source/descent-horror-v1/hollow-interval-master.png) | 2,473,832 | 9 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/concepts/reference-creatures-v1/pale-hollow.png](../../art/concepts/reference-creatures-v1/pale-hollow.png)<br>[art/source/reference-creatures-v1/pale-hollow-master.png](../../art/source/reference-creatures-v1/pale-hollow-master.png) | 2,212,545 | 8 exact consumer references; 0 production directory references. Retain until purpose/link review. |
| [art/source/jail-execution-sharp-v2/15-dragged-stain.png](../../art/source/jail-execution-sharp-v2/15-dragged-stain.png)<br>[art/source/jail-execution-sharp-v2/iterations/15-dragged-stain-c4590f426617.png](../../art/source/jail-execution-sharp-v2/iterations/15-dragged-stain-c4590f426617.png) | 789,535 | 1 exact consumer references; 0 production directory references. Retain until purpose/link review. |

## Next reconciliation pass

- Use the conversion queue to finish the canonical object before retiring its older variants.
- Keep enemy sprite fallbacks while `enemy_models` remains an option.
- Update known aliases and the callers, review galleries and build recipes together before removing a visual file.
- Keep approved source paintings, editable masters, licences, generation prompts and provenance.
- PRs #324/#327 are merged and live; retain their source concepts and enemy sprite fallbacks rather than commissioning duplicates.
- No other art deletion is justified by this static audit alone.
