# Five regional equipment pictures (#325)

The five new regional bases now have distinct painted inventory pictures,
following the existing muted equipment art and its upper-left lighting.

| Base ID | Picture |
| --- | --- |
| `rootwood_maul` | Heavy root knot, cut striking faces, pale silk bindings and restrained fungal growth. |
| `spore_veil` | Empty fine-silk mouth band and shoulder wrap; reads as a light back-slot garment. |
| `jailers_cudgel` | Iron-shod oak baton with a worn grip and wrist loop. |
| `sluice_hammer` | Heavy flat-faced iron crosshead, blunt pin peen and water-stained haft. |
| `headsmans_axe` | Broad bearded blade with notches, dark old staining and a long curved haft. |

The four weapons have different head shapes. The veil is shown without a
wearer. There are no new heraldic symbols, rarity frames or magical effects.
This is inventory art, not a new set of 3D wielded models.

## Files and export contract

- Runtime: `art/items/area-equipment-v1/<id>.png` (128px), with direct-from-source
  64px alternatives in `compact64/`.
- Immutable generated drawings and exact prompts/provenance:
  `art/source/area-equipment-v1/`.
- Export hashes, source bounds, fitted scales and offsets: runtime `catalog.json`.
- Portable review: `art/concepts/area-equipment-v1/inspector.html`.
- Native review package: `build/local-area-equipment-v1/inspector.html` (local,
  ignored; contains the actual Pack/loot captures, snapshot and test reports).

`tools/art/build_area_equipment.py` uses the existing fitted icon pipeline:
alpha >=128 content bounds, no more than 64 visible colours, alpha 0/255,
zero RGB under transparent pixels and at least 8px/4px padding. Both sizes
are exported directly from the retained master. The recorded masters and
references suffice to rebuild; the original image service paths are provenance.
The axe source's soft background is excluded by the normal hard-alpha export.

## Integration

Claude committed the five bases in `52e6370b` during art delivery. This branch
syncs that committed change and binds exactly five `icon` fields in
`data/equipment/bases.json`. The shared working copy remains untouched.
No runtime override system or duplicated gear definitions were introduced.

`bindings.json` records the five-ID mapping. To reproduce the icon-only change:

```text
python tools/art/build_area_equipment.py --wire data/equipment/bases.json
```

Use a Python environment with Pillow/numpy (as the existing art pipeline does).
The explicit binding step refuses missing IDs, is idempotent, and asserts that
every non-icon field across the JSON document is unchanged. Review and commit
the resulting five `icon` fields. Keep existing
templates, rolls, quality, materials, effects, prices and drop rules authoritative.
PR #327 contains the direct bindings; merging into main is separate. Refs
#193; this does not close its wider equipment work.

## Validation

`tools/art/prepare_area_equipment_review.py --workspace <art checkout>
--output <local review directory>` copies scripts/data into an ignored private
project and checks the five icon bindings there. The snapshot records source
hashes and proves source `bases.json` remained unchanged. Art/scenes/tools use
the isolated art checkout. Final validation uses the committed #193 gear,
following initial checks against a private copy while it was pending.

`tools/art/check_area_equipment.gd` verifies every quality with identical RNG
seeds before/after the icon change, unchanged serialized nonvisual fields and
RNG state, old serialized instance icon recovery, texture sizes, Pack selection
and loot inspection, and unchanged time/gear while inspecting. It uses private
save/settings paths. It does not exercise area generation or rebalance gear.

- Headless: **91 checks**, zero failures.
- Native Godot 4.7.2 Mobile: **113 checks / 22 captures**, zero failures and clean
  stdout/stderr. Actual Pack and loot inspection at 1278x590 and 844x390,
  plus dark/parchment 128/64/32px slot boards.
- Private desktop launcher: exit 0, no timeout, game never foreground,
  foreground window unchanged. Owner saves/settings were not accessed.
- Visual review: complete silhouettes, fitted margins, readable garment and
  distinct weapon heads; the exported axe has no soft halo on either background.

Physical iPhone performance and owner style review remain unverified.
