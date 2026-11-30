# Fungal Hollows playable slice (#304)

Owner confirmed on 2026-11-29: **keep Claude's Glow and toll rules**, including
hidden health while spore sick. This supersedes the alternative 20-relief /
4-damage proposal in draft PR #321. Do not merge that proposal as current
balance. The existing prototype on main (`ea8befb8`) is the production base.

## Preserved rules

- About a third of the Hollows/Grove rooms glow, at least two where rooms fit;
  saved `glow_pockets` cells provide real borrowed light and save carried fuel.
  Links remain dark; other luminous decor stays mood-only. The original Bright
  borrowed-light/strain relief behavior is retained, not replaced by Steady.
- Hollows strain gains use 0.85; Grove uses 0.9. The former spore penalty is gone.
- Calming caps ease **30 strain for every living companion** and apply **60
  time of spore sickness**. Puffballs apply 50 to the lead. An Acolyte halves
  these durations. Existing deliberate relief ends panic.
- Sickness takes **1 health every 10 time, never below 1**. Antidote, rest or
  Mend clears it. Health is shown as **?** with a murky bar while sick, in the
  party cards, Pack, thresholds and camp. Changes in health may still animate;
  the actual remaining health stays hidden. Owner-approved health-hiding work
  from the shared working copy is preserved in this isolated delivery.
- Existing event allocation, finite consumed-event flags, torch costs,
  puffball choice odds, species/encounters, drops, art and legacy map topology
  remain. No new hazard families or special reward items are introduced here.

## Completion fixes

`PartyState.effective_light_band/fraction` now provides the environment-aware
light result to combat accuracy, maps/tactical sight, trap spotting, patrol
visibility, ambience, light warnings and the first-person view. Carried
Supplies bands still describe actual oil/torch reserves; lamp-eaters and
flares consume those real reserves. The Pack visibly says **Glow · no burn**
and its light tooltip retains reserve details. Continued-floor messages use
the actual area name, so the Hollows do not appear as "Fungal caverns".

Spatial light updates before a real step's time cost and on movement in field
combat, including departure from a pocket. The previous implementation used
the old cell for the step and could keep free fuel after a combat move.
Time advances unit by unit: fuel, hunger, strain, healing and sickness are
interleaved consistently, so a bulk action and the same number of steps do
not produce different toxin/healing outcomes. Borrowed light saves fuel but
does not freeze Holy light's finite duration. No fake darkness warning is
shown when carried reserves fail inside useful environmental light.

Combat's medicine chooser now recognises spore sickness even without spider
venom. One antidote clears both kinds on its patient; no patient consumes
nothing, and other heroes are not mass-cured. Outside-combat explicit
recipient behavior, rest and Mend remain the existing authorities. Ordinary
two-turn spider venom retains its cadence.

The executable check also exposed #322: `Save.set_path` on a preloaded Script
collided with Godot's native `Resource.set_path`, leaving the intended fixture
absent while the isolated default test save was written. The helper is now
`set_save_path`, with all repository callers updated. Explicit target/path,
on-disk existence and unchanged Script-path assertions prevent a false pass.
The public `--save=` flag and save format are unchanged.

## Review and evidence

`tools/hollows_slice_check.gd`: isolated logic and actual file reload checks
for prayer expiry, resumed fuel, toxin/healing time batching, fungal-only and
mixed combat cures, one-item spending, next-tick phase and legacy defaults.

`tools/hollows_live_slice_check.gd`: actual Main movement/light, field movement,
combat accuracy, map agreement, full save/restore, paired Damp Caves return,
cached legacy floors, cancelling/eating/consuming/reloading calming caps,
selected antidotes and hidden health. Actual 1278x590, 844x390 and 667x375
captures cover exploration, Pack and wrapped Status text. The fixture starts
from a generated map and explicitly places an accessible calming encounter;
this is a private test setup, not a change to content generation.

Private review reports, captures and launchers:
`build/local-hollows-playable-v1/inspector.html`, `START_HOLLOWS.cmd` (fresh
choice) and `START_SICK.cmd` (sick hero with medicine). They launch the real
Windows Desktop export with separate review-save copies, APPDATA and
LOCALAPPDATA. The owner decides when to open them; automated GPU checks use
the undisplayed private desktop. `--verify-hollows` is read-only runtime
metadata for the real executable check.

The package script validates complete success reports, clean native/export
logs, genuine exported saved state and PNG presence. Older headless regression
fixtures still emit resource-cleanup warnings; those are
recorded separately from their passing assertions. Native/executable logs
are required to be clean. Physical iPhone performance and comfort remain
unverified. Production creature models and encounter/reward tuning remain
separate work under #320 / the open remainder of #304.

Final evidence: **39 native Main checks / 10 captures**, **24 isolated
logic/file checks**, and **122 passing assertions** across six existing
regression groups. The real Windows executable restores area `hollows`,
four saved pockets, Bright borrowed light and 30 sickness with hidden health.
