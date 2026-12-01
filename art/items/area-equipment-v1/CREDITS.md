# Five regional equipment pictures

Five original built-in ImageGen drawings for Depths, 2026-11-30 (Refs #325,
#193), guided by the project's existing inventory art. No new third-party
source images were used. Exact prompts, input roles, reference hashes and
selected output hashes are in `art/source/area-equipment-v1/generation.json`;
the five generated masters are retained byte-for-byte alongside it.

The Rootwood maul, Spore veil, Jailer's cudgel, Sluice hammer and The Headsman's
axe follow the existing pending gear descriptions. Their pictures introduce
no new statistics, effects, prices, drops, faction emblems or rarity frames.

Both 128px and 64px exports come directly from each retained master using
the established fitted hard-alpha, padding and 64-colour pipeline. The
Headsman's source background cleanup is recorded in the manifest; its final
hard-alpha export has no surrounding soft halo. Sources are excluded from
runtime imports and Windows exports by the existing source-directory rule.

Rebuild: `tools/art/build_area_equipment.py`. `bindings.json` maps exactly five
base IDs to the new icons. Explicit `--wire <bases.json>` applies only those
icon fields and refuses missing IDs. See `docs/area-equipment-art.md` for the
pending integration boundary and native review evidence.
