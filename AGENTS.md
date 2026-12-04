# Depths

Shared context for AI assistants working on this project (Claude Code reads
this via CLAUDE.md; ChatGPT Codex reads AGENTS.md directly). Keep it current.

## About the project

- **What it is:** A dark, first-person grid dungeon crawler about party strain and dangerous discoveries. The story stays at one cave and its campsite: the party descends deeper into the same cave toward a relic the king wants found (DESIGN.md "Story direction", #122). See `DESIGN.md` for current direction, proposals, and open decisions.
- **Language / engine / framework:** Godot 4.7, GDScript, Mobile renderer
  (chosen for iPhone performance). Don't upgrade the Godot version without
  the owner's OK.
- **Target platforms:** Windows and iPhone (iOS), landscape only. Design every screen for
  both mouse/keyboard and touch from the start; keep UI readable on a phone.
  iOS builds must be exported and signed on a Mac with Xcode.
- **How to run it:** Open `project.godot` in the Godot editor and press F5.
  The game starts on the title screen (`scenes/title.tscn`); to jump
  straight into the dungeon, open `scenes/main.tscn` and press F6. Mouse clicks emulate touch
  (`input_devices/pointing/emulate_touch_from_mouse`) so touch input can be
  tested on Windows.
- **How to test it:** No automated test suite yet. Press **F3** in-game for
  the debug overlay (seed, cell, contents) and a fully revealed minimap.
  On the Main node, `use_debug_layout` loads a small hand-drawn floor with
  known contents; `show_debug` starts with the overlay on;
  `simulate_phone_safe_area` reserves an iPhone's notch/home-bar margins.
  To preview phone shapes, run with e.g. `--resolution 1278x590` (iPhone 15)
  or `1334x750` (iPhone SE). HUD controls go inside `_safe_area` in main.gd
  so they stay clear of the notch on real phones.

- **Where the repo lives:** on the owner's PC the one working copy is
  `E:\GitHub\Depths`. An older copy under OneDrive is retired; don't use it.

## Building for Windows (#19)

The `Windows Desktop` preset in `export_presets.cfg` makes one self-contained
`build/windows/Depths.exe` (game data embedded; `build/` is git-ignored).
It needs Godot's 4.7.2 export templates (editor: Editor > Manage Export
Templates > Download and Install; already installed on the owner's PC).

- **In the editor:** Project > Export > Windows Desktop > Export Project.
- **From a terminal:** `Godot_v4.7.2-stable_win64_console.exe --headless
  --path . --export-release "Windows Desktop" build/windows/Depths.exe`
- **Share it:** send `Depths.exe` (zip it if needed). No Godot install is
  needed to play. It's unsigned, so Windows SmartScreen may warn on first
  launch ("More info" > "Run anyway").
- **Check a build:** `Depths.exe --quit-after 400 -- --begin` skips the
  title and runs the dungeon briefly; errors print to the console.
  `-- --save=<file> --continue` continues another save file (replay a COPY
  of the owner's save; never their real one). Exported builds can't run
  `--script` or `--path`. Quest-site trouble is logged to
  `%APPDATA%/Godot/app_userdata/Depths/quest_sites.log`.
- `project.godot` sets `editor/export/convert_text_resources_to_binary=false`
  (2026-11-24): Godot 4.7.2's export conversion emptied QuestPackage
  `rows`/flags, so exported games had no quest sites while the editor and
  every check were fine. Test exported data with a real export, e.g.
  `-- --save=<copy> --continue`.
- The preset leaves out `art/source/` and `tools/`. Everything else under
  `res://` is included (data/events is loaded by folder listing, so a
  "selected scenes only" export would drop it).

## Project structure

- #356 small tutorial spider proposals: high front/underside/left side in
  `art/source/creature-remake-v1/small-spider`. Eight legs, warm chestnut/umber
  shell, ochre joints, dark oval abdomen; no webs/props. Written-only primary,
  other views original-image lineage; initial side angle retained unselected.
  Exact built-in prompts/output/reference hashes kept; 12 source checks pass.
  Three selected sources owner-approved 2026-12-03; no model/runtime changes. Review
  `art/concepts/small-spider-remake-v1/inspector.html`; handoff
  `docs/small-spider-remake-source.md`. Spider brief now includes side alongside
  primary/underside coverage, carrying owner side standard forward. Skarn's
  four sources now owner-approved 2026-12-03.

- #356 Skarn source proposals: empty-handed front/back/left side and separate
  heavy cleaver in `art/source/creature-remake-v1/skarn`. Named Brute-family
  build with uneven anatomical-right shoulder plates/three bone spikes, red
  trophy cloth/three teeth and small belt ring follows retained written kit.
  Exact built-in prompts/output/reference hashes retained; 16 source checks
  pass. Four owner-approved 2026-12-03; no model/runtime changes. Review
  `art/concepts/skarn-remake-v1/inspector.html`; handoff
  `docs/skarn-remake-source.md`. King clothing v2 and retained staff now
  owner-approved 2026-12-03; original earlier King bodies remain variants.

- #356 King clothing v2 (owner requested stronger dim-light distinction from
  Brute): three revised body proposals in
  `art/source/creature-remake-v1/goblin-king-v2`, broad oxblood mantle above
  elbows, long central tabard and battered iron clasp. Original bodies retained
  as earlier variants; original staff referenced unchanged, no second painting.
  Revised sources owner-approved 2026-12-03; exact built-in prompts/hashes retained.
  12 new body checks + 4 unchanged-staff checks pass. Review
  `art/concepts/goblin-king-remake-v2/inspector.html`; handoff
  `docs/goblin-king-clothing-v2-source.md`. No model/runtime changes; actual
  dim-light silhouette review remains after conversion.

- #356 Goblin King source proposals: empty-handed front/back/left side and
  separate horned-skull staff in `art/source/creature-remake-v1/goblin-king`.
  Broad low hunch, heavy forearms, broken circlet and oxblood waist panels
  retain goblin family face/materials. Front uses approved original common
  goblin, other body views new front; staff written only. Exact built-in
  prompts/output/reference hashes retained; 16 source checks pass. Four await
  owner approval, no model/runtime changes. Review
  `art/concepts/goblin-king-remake-v1/inspector.html`; conversion/framing notes
  in `docs/goblin-king-remake-source.md`. Align differing source dimensions.

- #356 Gate Captain source proposals: empty-handed front/back/left side and
  separate signal horn/cleaver in `art/source/creature-remake-v1/gate-captain`.
  Forked helm crest, layered anatomical left shoulder plates and maroon waist
  tabard distinguish rank. Front references approved original Guard, other
  body views new front; props written only. Exact built-in prompts/hashes
  retained; 20 source checks pass. Five owner-approved 2026-12-03, no model/runtime
  changes. Review `art/concepts/gate-captain-remake-v1/inspector.html`; handoff
  `docs/gate-captain-remake-source.md`. Brute's four sources now owner-approved.

- #356 Goblin Brute source proposals: empty-handed front/back/left side and
  separate stone-headed maul in `art/source/creature-remake-v1/goblin-brute`.
  Broader low hunch/thicker limbs preserve family face/materials; one iron
  cap on anatomical right shoulder only. Exact built-in prompts/output/reference
  hashes retained; 16 source checks pass. Four owner-approved 2026-12-03; no model
  or runtime changes. Review `art/concepts/goblin-brute-remake-v1/inspector.html`;
  handoff `docs/goblin-brute-remake-source.md`. Trapper's five sources now
  owner-approved 2026-12-03; original PNGs unchanged.

- #356 Goblin Trapper source proposals: empty-handed front/back/left side,
  separate bundled cord snare and hooked utility knife in
  `art/source/creature-remake-v1/goblin-trapper`. Moss neck scarf, work apron
  and fitted hip pouches distinguish base-family anatomy. Front references
  approved original base, back/side reference new front; props written only.
  Exact built-in prompts/output/reference hashes retained; 20 source checks
  pass. Five owner-approved 2026-12-03, no model/runtime changes. Review
  `art/concepts/goblin-trapper-remake-v1/inspector.html`; handoff
  `docs/goblin-trapper-remake-source.md`. Preserve coil opening in authored
  geometry (placeholder alpha plate fills holes); fit pouches across views.

- #356 Guard additional `body-side.png` proposal supplied 2026-12-03 beside
  its approved front/back/props; additional side owner-approved 2026-12-03.
  Existing gallery/manifest/handoff updated, exact built-in prompt/reference
  hashes retained. Four added source checks pass; no model/runtime changes.
  Drummer's five selected sources now owner-approved (initial strap trial
  remains unselected). `docs/goblin-guard-remake-source.md`.

- #356 Goblin Drummer source proposals: empty-handed front/back/left side,
  separate drum and beater in `art/source/creature-remake-v1/goblin-drummer`.
  Ochre headband/right-shoulder-to-left-hip baldric distinguish his base-family
  build. Side strap correction selected; initial side retained unselected.
  Exact built-in prompts/output/reference hashes retained; 20 selected-source
  checks pass. Five selected paintings owner-approved 2026-12-03; no models/runtime changes.
  Review `art/concepts/goblin-drummer-remake-v1/inspector.html`; handoff
  `docs/goblin-drummer-remake-source.md`. One beater source can serve both
  hand instances; fit drum/strap to actual rig and verify all three model views.

- #356 side-view standard (owner 2026-12-03): future goblin body sources require
  front/back/left-facing side plus separate props. Original new base/Archer
  `body-side.png` proposals added beside their existing approved sources;
  exact prompts/hashes retained, 8 added source checks pass. Archer's original
  front/back/bow approved; new sides owner-approved 2026-12-03. Use profiles for shape and
  colour, compare side renders; no automatic model approval/runtime changes.
  `docs/creature-remake-brief.md` and `docs/goblin-side-sources.md` govern.

- #356 Goblin Archer source proposals: empty-handed front/back with low moss
  hood and separate stringless crooked bow in
  `art/source/creature-remake-v1/goblin-archer`. Front references approved
  original base, back references new front, bow uses written notes only.
  Original three paintings owner-approved 2026-12-03; 12 source checks pass. Exact built-in
  prompts/output/reference hashes kept. No model/runtime changes. Review
  `art/concepts/goblin-archer-remake-v1/inspector.html`; conversion/masking/rig
  notes in `docs/goblin-archer-remake-source.md`. Guard's four sources approved
  2026-12-03; approval recorded in its manifest, gallery and handoff.

- #356 Goblin Guard source proposals: helmeted empty-handed front/back and
  separate round shield/iron-capped cudgel in
  `art/source/creature-remake-v1/goblin-guard`. Front uses approved original
  base goblin, back uses new front, props use written descriptions only.
  Four paintings owner-approved 2026-12-03; no third-party inputs or model/runtime
  changes. 16 copy/alpha/core-framing checks pass. Crest margin is tight but
  complete; use an explicit reconstruction mask for transparent-edge haze.
  Review `art/concepts/goblin-guard-remake-v1/inspector.html`; handoff
  `docs/goblin-guard-remake-source.md`. Exact prompts/output/reference hashes kept.

- #356 base goblin source set: body-front/back plus separate knife/buckler in
  art/source/creature-remake-v1/goblin. Written-only original front/props, back
  references new front; no third-party inputs. All four owner-approved 2026-12-03.
  Review art/concepts/goblin-remake-v1/inspector.html; exact prompts/hashes kept.
  16 source copy/alpha/framing checks pass, no model/runtime changes. Owner
  authorised painting while Claude processes rats. Converted and live 2026-12-03.
  docs/goblin-remake-source.md.

- #356 Starved Rat and Old Whisker each have new side/top source proposals in
  art/source/creature-remake-v1/starved-rat and old-whisker. Review all four at
  art/concepts/rat-remake-final-pairs-v1/inspector.html; exact built-in prompts,
  output/reference hashes retained. Both pairs owner-approved 2026-12-03; Claude conversion/model/play review
  remains. Old Whisker remains ash-grey female leader; glow separate, whiskers omitted.
  Approved Common/Great Rat sources unchanged. docs/remaining-rat-remake-sources.md.

- #356 Great Rat side/top sources, owner-approved 2026-12-03, are supplied at
  art/source/creature-remake-v1/great-rat (exact built-in prompts/hashes retained).
  Review art/concepts/great-rat-remake-v1/inspector.html. Both approved; Claude
  conversion/model review next. Common rat approved sources remain unchanged.
  Read docs/great-rat-remake-source.md for lineage and alignment caveats.

- #356 common rat primary side source was owner-approved on 2026-12-03:
  art/source/creature-remake-v1/rat/body-side.png, exact built-in prompt/hash in
  generation.json; review art/concepts/rat-remake-v1/inspector.html. Written-only
  original, left-facing profile, four feet down, continuous tail, no whiskers.
  Matching body-top.png also approved 2026-12-03; Claude conversion/model review next.
  Source-only, existing models/rules untouched. docs/rat-remake-source.md.

- **Donor reveal (built 2026-12-03):** `docs/past-city-donor-reveal.md`: H05 the rear
  wing (`past_rear_wing`, the ledger, Decimus, the coerced donor) and H06 (small flow vs
  amplified renewal). Check `tools/past_city_check.gd`. H07 onward not built.

- **Past city art laundry list (2026-12-03, #357):** `docs/past-city-art-laundry-list.md`,
  people, props and map states for chapters 1–3, for ChatGPT. Keeper/H07 art waits.

- **H07 "The limit" (proposal, 2026-12-03):** `docs/past-city-the-limit.md`: the pulse,
  the Keepers' instrument and chamber, a second count (connections). Not built.

- **Story endings outline (2026-12-03):** `docs/story-endings-outline.md`. Endings come
  from mission outcomes, relic use and a few decisive acts; candidates include the
  owner's last descent to the sleeping god. Story missions in the past are one
  attempt each (done / abandoned / beaten). Not built.

- **Past city chapter 2 (built 2026-12-03):** `docs/past-city-chapter-two.md`
  designs H03–H06 (First losses, the donor reveal, the lasting Sanctuary gift).
  Built: `scripts/past_city.gd` (gift, one-attempt missions, chapters), areas
  `past_breach`/`past_clinic`; check `tools/past_city_check.gd`. H05–H06 not built.
- #348 adds four original source paintings in `art/source/surveyors-builders-v1`:
  Surveyors’ climb before/after securing a rope, Hob and Wenna builder concepts.
  Whole transparent three-quarter subjects; built-in prompts/immutable hashes
  and secured-state edit lineage retained. Gallery:
  `art/concepts/surveyors-builders-v1/inspector.html`; handoff:
  `docs/surveyors-climb-and-builders.md`. Owner source review remains. Author
  one climb foundation plus rope; paintings are not registered state meshes.
  Builders need rigged production if walking/following, not frozen-pose sculpts.
  Appearances/proportions are proposals. No live rules, models, portraits,
  placement or saves changed. Claude coordinates later conversion after review.
- #350 Batch 1 adds 12 unchanged painted square albedos/candidate materials in
  `art/textures/painted-batch1-v1`: Mines 3, Jail 4, Fortress 4, Execution ceiling 1.
  512px mipmapped imports; opaque linear-mipmapped repeating StandardMaterial3D.
  No theme/UV bindings changed. Prompts/hashes/trials/seam diagnostics:
  `art/source/painted-batch1-v1/generation.json`; gallery:
  `art/concepts/painted-batch1-v1/inspector.html`; handoff:
  `docs/painted-surfaces-batch1.md`. Claude repairs derived seams and jointly
  matches variant edges, then binds full-face walls and runs the live audit.
  Sources are not seamless-certified; retain all older textures and masters.
- #350 Batch 2 supplies fifteen unchanged square surface paintings in
  `art/textures/painted-batch2-v1`, 512px mipmapped imports and opaque smooth
  material candidates. Review `art/concepts/painted-batch2-v1/inspector.html`;
  exact built-in prompts/hashes are in `art/source/painted-batch2-v1`.
  Hollows/Grove, Galleries (paired channelled wall), Reservoir, City and water.
  Additional water materials reuse the unchanged existing shader/motion defaults;
  its nearest sampling remains. No themes/live scenes changed. Claude repairs
  seams on derived siblings, jointly matches Galleries borders and preserves
  Reservoir tide-line height, then integrates. See `docs/painted-surfaces-batch2.md`.
  62 source, 98 headless, 128 native/30 captures, 13 browser and 10 catalogue
  checks pass. Physical iPhone and owner art review remain.
- #352 selected trio approved by owner: Thrall/Noble v3 and Warden v4.
  Turnarounds/models remain separate review; older holds are historical.
  Past-era attire undecided. Owner black high-collared sample retained unchanged
  locally in `build/art-references/court-attire` with provenance, not redistributed.


- #352 Warden new direction commissioned: withered, sunken hunger and lost
  compassion with a recognisable human face; worn Court officer dress and clasp
  gesture. New proposal `art/source/court-warden-v4`, review
  `art/concepts/court-warden-v4/inspector.html`; exact prompt/hashes retained.
  This supersedes the design-work hold for this commission, not owner concept or
  model approval. Earlier Wardens retained. Read `docs/court-warden-withered.md`.
  Thrall/Noble unchanged; no live changes.

- #352 latest Thrall/Noble face review: `art/concepts/court-vampires-v3/inspector.html`.
  Two anatomical facial obscuring edits; v2 body/clothing concepts stay approved,
  v3 faces await review. Warden remains held; owner wants his more human-like
  face to distinguish him. No Warden revision generated. V1/v2 PNGs unchanged.
  Prompts/hashes in `art/source/court-vampires-v3`; read
  `docs/court-vampires-obscured-faces.md`. No model/live changes.

- #352 A1 revised review is `art/concepts/court-vampires-v2/inspector.html`:
  centuries of decay and imperfect regeneration, rotted clothing, surviving rank
  markers. Owner found v1 too perfect; v1 PNGs remain byte-identical comparisons.
  Exact prompts/reference/output hashes in `art/source/court-vampires-v2`.
  500–800 years is a supported working range, not a fixed date. Owner approved Thrall and Noble v2 concepts; hold further Warden design pending
  owner direction. Turnaround/model approval remains pending. Read `docs/court-vampires-imperfect-renewal.md`.
  No live bindings/rules changed. Phone-size native Mobile previews pass.

- #352 A1 concept trio: original whole three-quarter Court Thrall,
  Blood-starved Noble and Pale Warden paintings in `art/source/court-vampires-v1`.
  Review `art/concepts/court-vampires-v1/inspector.html`; exact prompts, hashes,
  retained initials and lineage included. Owner concept approval is pending;
  turnarounds/models/sounds and live assignment are not supplied or approved.
  Transparent cutouts composited cleanly in browser/native Mobile phone-size
  review; source body alpha peaks at 254, not a runtime material/mask contract.
  Read `docs/court-vampire-concepts.md` before reconstruction. No game changes.
- Current artisan proposal v6 follows owner workwear feedback: white hip panel,
  no shoulder drape, arms free, blue collar on anatomical right (viewer left).
  art/source/living-city-characters-v6 and matching concept gallery. Blue skin
  and tools retained; older sources kept, no live/model changes. Review pending.

- Artisan v5 explores owner-favoured Court clothing structure: white inner silk,
  blue anatomical right-shoulder mantle/hip panel, simpler gold and work tools.
  Blue skin retained. art/source/living-city-characters-v5 with matching review
  gallery; new derivative awaits review. Earlier sources kept, no live changes.
  docs/living-city-character-concepts.md.

- Living-era Court representative first concept: art/source/living-court-representative-v1
  and matching concept gallery. Exploratory human male envoy, right-shoulder
  mantle, richer silk/botanical gold; owner will supply samples next. Not Warden,
  named ruler or final uniform. No runtime/model/story changes. Exact PNG/prompt/
  reference hash retained. docs/living-city-character-concepts.md.

- Mother/child current source is art/source/living-city-family-v2: implements
  owner-approved white dress/light-blue anatomical left-shoulder drape. Matching
  concept gallery; v1 retained. No runtime/model approval. Exact edit prompt,
  PNG/reference hashes retained. docs/living-city-character-concepts.md.

- Living-city family source proposal: mother holding responsive child after
  sanctuary treatment, soft blue silk/ivory left shoulder and modest botanical
  ornament. art/source/living-city-family-v1; matching concept gallery. Exact
  PNG/prompt/reference hashes retained, no runtime/model/story-rule changes.
  Human family appearance awaits review. docs/living-city-character-concepts.md.

- Living-city character v4 completes approved Attendant necklace removal and
  revises artisan to blue skin/refined elven features with slightly more ivory.
  Owner convention: women drape on anatomical LEFT shoulder, men RIGHT; never
  confuse with screen sides or mirror art. Current sources/review:
  art/source/living-city-characters-v4 and matching art/concepts folder. Artisan
  review pending, older art kept. docs/living-city-character-concepts.md.

- Human Attendant v3: owner requested uncovered face/head, retained blue silk
  and botanical belt/arm/neck embellishments closer to supplied dress sample.
  New source proposal art/source/living-city-characters-v3; review matching
  art/concepts folder. Awaiting owner review; v1/v2 and worker unchanged.
  Original PNG/prompts/reference hashes retained; supplied reference archived
  locally, not publicly redistributed. docs/living-city-character-concepts.md.

- Living-city character v2 explores owner-requested silk/elegance/fragility and
  longevity wealth, with drapes but no laurels/definitively Roman motifs. Two
  source-only proposals in art/source/living-city-characters-v2; review
  art/concepts/living-city-characters-v2/inspector.html. Human Attendant uses eye
  filigree/radial ornament, dark-elf worker eye pigment/smaller circle. V1 kept;
  no live changes. Simplify the generated modern-looking adjustment tool before
  production. docs/living-city-character-concepts.md. Owner review pending.

- Living-city character follow-up: two original full-figure ivory/blue concepts
  in art/source/living-city-characters-v1; review
  art/concepts/living-city-characters-v1/inspector.html. Owner specified human
  Attendant and dark-elf maintenance worker. Appearance/clothing await review;
  early reversed-pairing renders are retained only as edit inputs. No names,
  portrait/model/live assignments changed. Read docs/living-city-character-concepts.md.

- Living-city overview follow-up: original opaque 1672 × 941 painting in
  art/source/living-city-overview-v1, exact prompt/hashes in generation.json;
  review art/concepts/living-city-overview-v1/inspector.html. Extends selected C
  into a seven-site bird's-eye neighbourhood; optional markers are review-only.
  Owner accepted painting on 2026-12-02; reconcile ruined geography and actual
  safe-area/hitbox framing before live binding. No runtime changes. Read
  docs/living-city-overview-art.md.

- Living-city follow-up to #352/#355: three unchanged scenic alternatives in
  art/source/living-city-elf-v2; comparison art/concepts/living-city-elf-v2/inspector.html.
  Owner clarified long-standing dark-elf inhabitants subsequently colonised by
  humans; reduce Roman emphasis, retain sunshine/stone/water/flowers/nature.
  Owner selected C, The occupied civic heart, on 2026-12-02; A/B remain alternatives.
  Past attire and dark-elf/Keeper relationship
  remain open. Earlier view retained; no live replacement. Read
  docs/living-city-elf-views.md.


- #352 A2–A5 source delivery: `art/concepts/court-city-v1/inspector.html` reviews
  31 paintings: 12 surface masters/material candidates, seven trap-state views,
  six dressing props, three finds, closed/open archway and separate living-city
  view. Exact built-in prompts/hashes in `art/source/court-city-v1`; surfaces in
  `art/textures/court-city-v1` import at 512px with opaque mipmapped materials.
  No live bindings/models. Claude repairs derived seams, reuses shared state
  masters, measures panel 0.35m wall projection/apertures and standardises the
  finds/arch marks. Owner review remains. Read `docs/court-city-source-art.md`.
  Eight owner restoration references retained unchanged locally in
  `build/art-references/imperfect-restoration` with index/hash ledger; not public art.

- **Approved story, 2026-12-02:** `docs/approved-relic-story.md` is the current
  narrative handoff (#305/#122); it supersedes conflicting earlier portal/relic
  proposals. Connected relic, donor amplification/corruption, three flawed factions,
  past-city recovery/reveal and fixed burial lead to the present sanctuary finale.
  Only the inner sanctuary is temporally imprisoned. Mechanics/endings still need
  scoped design; do not silently rewrite live healing, travel or saves.

- Regional architectural source batch adds three original built-in image_gen
  paintings in `art/source/regional-architecture-v1`: collapsed City roof,
  corroded waterworks valve and silt-choked culvert. Single whole objects in
  three-quarter views with unchanged alpha; exact prompts/hashes and a retained
  unselected valve framing trial are recorded. Review
  `art/concepts/regional-architecture-v1/inspector.html`; handoff
  `docs/regional-architecture-sources.md`. Owner approved all three selected
  2D sources on 2026-12-01; converted with #343's ruined City set (below). The unselected
  valve trial is not approved. No model, placement, interaction,
  lore, save or equipment changes. City equipment icons still wait for a list.

- Texture resolution (owner, 2026-12-02, #350): **painted everywhere**. Walls,
  floors and ceilings target about 170–260 texture px per metre with smooth
  filtering (512 px imports, full-face wall UVs); props use painted textures
  or vertex colour plus grain. Audit tool `tools/texture_audit/audit.gd` and
  report `docs/texture-sharpness-audit.md`. ChatGPT's surface brief is
  `docs/painted-surfaces-brief.md`. Don't add new 64/128 px sharp surfaces.

- **Creature remake (owner, 2026-12-02, #356):** 3D creatures must be derived consistently and
  truthfully: approved painting -> shape -> colours from that painting -> rig. Rats, then goblins,
  then spiders go first (current ones are recoloured CC0 bases). Painting rules (one creature,
  holding nothing, painted from the side that shows most, second view for the hidden side, props
  painted separately) and the roster: `docs/creature-remake-brief.md`. ChatGPT paints, owner
  approves, Claude converts.
  Conversion route built (Claude, 2026-12-02): `tools/creatures_v2`. Each creature is a JSON spec
  (`specs/`), run with `run.py`. The steps are shape, views, atlas, build, measure and compare.
  The compare step writes a review page beside each painting. Biped, quadruped and eight-leg
  family rigs and clips (live clip names, planted-foot IK baked away, floor guard) are in
  `families/`. It rebuilds the Executioner identically, and every family passes on stand-in
  testbeds. See `docs/creatures-v2-pipeline.md`.
  Rat route ready (Claude, 2026-12-03): `rebuild.py` rebuilds thin parts (tails) from the painted
  outline; compare draws the rig over each painting; `check.gd` is the Godot check for any built
  creature; built scenes use `art/enemies/creatures-v2/actor.gd` (framing, fades, contact,
  deterministic clips). `new_spec.py rat|great-rat|starved-rat|old-whisker` makes a rat's spec
  from `templates/rat.json`; hookup table in the pipeline doc. Waiting for approved rat paintings.
  Goblin route ready (Claude, 2026-12-03): props painted on their own canvas `mount` on a bone
  (grip pixel, turn); new part kinds `rod` (hafts, beaters, bow string as geometry), `lathe` (helm,
  drum) and domed `plate` (shields); `"todo": true` props wait for paintings. Seven stand-in kits
  (`run.py --testbed biped --kits`) rebuild every prop within 1-5 mm through every role clip.
  `new_spec.py` makes all nine goblins' specs; hookup table in the pipeline doc. The Executioner's
  back is now ChatGPT's approved painted back (2026-12-03).
  Rats live (Claude, 2026-12-03): all four from approved side/top paintings in
  `art/enemies/remake-v1/<id>` (rat, great rat, starved rat, Old Whisker); bound in rat/great_rat/
  starved_rat.tres (the tutorial's first fight is now 3D), `mine_life.gd` MOUSE and elites.gd
  whisker. Old rat folders kept. Results and fixes: pipeline doc, "Rats: converted".
  Base goblin live (Claude, 2026-12-03): `art/enemies/remake-v1/goblin` from its approved front/
  back, knife and buckler paintings, bound in `data/enemies/goblin.tres`. Specs can set
  `prop_reserve` (shape keeps triangles for props) and builds over budget now fail (`max_tris`).
  Pipeline doc "Goblin: converted". The other eight goblins wait for paintings.
  Bipeds take a third painting, the left flank (`body-side.png`); `templates/goblin.json` shares
  it as the mirrored right, and `"occlusion": true` stops the arm's colours landing on the ribs.
  Measured on the testbed: pipeline doc "Side paintings for bipeds". The live goblin now uses its
  side for depth too (`shape.profile`): side match 80% -> 92%; pipeline doc "Goblin rebuilt ...".
  Goblin Archer live (Claude, 2026-12-03): `art/enemies/remake-v1/goblin-archer` from its four
  approved paintings, bound in `goblin_archer.tres`. Specs can set `"weights": "surface"` (bones
  reach along the mesh, blend only with neighbouring bones, and hands fused to the coat are parted
  from it); hand props now rest on the floor instead of sinking. Pipeline doc "Goblin Archer: converted".
  Goblins' atlases favour the front painting on the face, so a side painting's profile no longer
  shows as a second face (`prefer`, `face`, `normal_radius`, `smooth`; pipeline doc "No second face").
  Goblin Guard and Drummer live (Claude, 2026-12-03): `art/enemies/remake-v1/goblin-guard` (shield,
  cudgel) and `goblin-drummer` (drum, two beaters), bound in `goblin_guard.tres`/`goblin_drummer.tres`.
  Lathe parts take a tilted painting (`tilt_px`, `y`, `max_hw`); brace keeps the shield facing
  forward, drum brings the beaters down on the skin. Pipeline doc "Goblin Guard and Goblin Drummer".

- The Executioner in 3D (Claude, 2026-12-02): his own skinned model from the approved #339
  painting, `art/enemies/executioner-v1` (TripoSG shape, axe rebuilt, colours from the painting,
  own rig and clips incl. four wind-ups/blows and pinned), live in `headsman.tres`; combat_screen
  picks `wind-up-<kind>`/`heavy-<kind>`/`pinned`. Tools/check `tools/executioner_3d/`;
  see `docs/executioner-3d.md`.

- Galleries waterworks in 3D (Claude, 2026-12-02): `art/dressing/waterworks-3d-v1` dripping
  channel (ambient drip, still in still mode) and silted lamp (mine lantern tipped in a silt
  mound), used by `galleries.gd`. Built by `tools/galleries_props_3d/build.py`; check
  `tools/galleries_props_3d/check.gd`; see `docs/galleries-waterworks-3d.md`.

- City wall carvings in 3D (Claude, 2026-12-02): `art/dressing/city-carvings-v1` relief
  fragment, lamp niche and inscription band are height-field stone from their #139 paintings
  (`tools/city_carvings_3d/textures.py` then `build.py`), used by `city_dressing.gd`;
  check `tools/city_carvings_3d/check.gd`; see `docs/city-carvings-3d.md`.

- Goblin props in 3D (Claude, 2026-12-02): `art/dressing/goblin-camp-v1` hanging trophies,
  litter and marked stone replace the last flat goblin pieces (Dressing.MODELS, Landmarks
  GOBLIN_MARK). Built by `tools/goblin_props_3d/build.py`; check `tools/goblin_props_3d/check.gd`;
  see `docs/goblin-camp-props-3d.md`.

- Buried City ruins in 3D (Claude, 2026-12-02): `art/props/buried-city-v1` has
  nine TripoSG props from #343's ruined City and #345's roof/valve/culvert
  paintings. City shut/opened doors (`city-doorway.tscn`: the frame fills the
  2 m cell, the leaf is fitted to its measured aperture on one hinge, `state`)
  and fallen-stone streets use them via `themes/buried-city.tres`;
  `city_dressing.gd` adds boundary stones, doorsteps, fallen roofs and one
  plaza fountain; Galleries rooms get the valve/culvert (`galleries.gd`
  `ROOM_WALL_PIECES`). Looks only. Finisher/scenes/check:
  `tools/city_props_3d/`; see `docs/buried-city-props-3d.md`.
- Supply/blood art batch adds three original item pictures (Climbing spike,
  Bottled Echo and Gravewax) in `art/items/supplies-v2`: fitted 128/direct64
  exports, icon-path-only resource changes. Built-in masters/prompts/hashes:
  `art/source/supplies-blood-v1`. Two edited blood albedos and opaque periodic
  materials are in `art/textures/execution-blood-v1`; raw PNG edges still differ,
  so use the supplied materials rather than plain repeat. Four filtered samples,
  mipmaps and shared seam blending; no ALPHA. Original #339 sources remain.
  Unbound while arena composition is held. Gallery:
  `art/concepts/supplies-blood-v1/inspector.html`; handoff:
  `docs/supplies-and-execution-blood-art.md`. New art/material approval and
  physical iPhone review remain. No item rule, arena, model or save changes.

- #339 adds source-only sharper Jail/Execution art: six character revisions,
  five modular props, two blood-stained albedo candidates and three alpha decals.
  Review art/concepts/jail-execution-sharp-v2/inspector.html; immutable built-in
  image_gen PNGs/prompts/hashes are in art/source/jail-execution-sharp-v2.
  Owner source approval is recorded; Claude's coordinated conversion remains. Do not build
  parallel duplicates. Seamless wall/floor tiles made from them (Claude, 2026-12-02):
  `art/textures/execution-blood-v1` (`docs/execution-blood-tiles.md`), live as the Execution
  Halls' own theme `themes/execution-halls.tres` (Main `EXECUTION_THEME`).
  No model/runtime/rule changes. Read docs/jail-execution-sharp-art.md.
  Owner feedback adds an approved diseased/undead Shackled revision and approved
  grey-green undead skin study in art/source/jail-execution-sharp-v3. The
  Executioner is the owner's confirmed name/Jail special-boss role (formerly
  Headsman). The Caged replaces passive Caged Witness: approved hostile skeletal
  undead, standing/reaching under the tall cage. New skin tones and selected
  source artwork are approved; no model/gameplay approval is implied.
  148 source checks, 15 headless gallery checks and 10 catalogue tests pass.
  Props converted (Claude, 2026-12-01): five static 3D props in
  `art/props/execution-halls-v1` (block, gallows, pike fixture, tool rack, 1 m
  modular blood gutter; 2,400–3,000 tris, one opaque shared Wood/Iron/Stone draw,
  painted blood in vertex colour projected from each painting's fitted view).
  Not placed: arena composition is held for the owner. Finisher/check:
  `tools/execution_props/`; see `docs/execution-halls-props-3d.md`.

- #341 supplies two original whole three-quarter source paintings in
  art/source/story-props-3d-v1: lower-water-gate.png (ancient floor grate, not
  a wall gate) and wounded-keeper-seated.png (living dark elf, portrait-matched,
  crossed wound hand and right-side arrow case). Exact prompts/unmodified PNG
  hashes/earlier iterations retained. Review: art/concepts/story-props-3d-v1/inspector.html;
  handoff: docs/story-prop-sources.md. Paintings only; Claude converts/cleans/binds.
  No runtime state/rule/portrait changes. New source/model review remains.
  Converted and live (Claude, 2026-12-02): `art/props/story-props-3d-v1`
  lower-water-gate (shape authored in Blender, `tools/story_props_3d/build_gate.py`,
  because TripoSG shattered it), static seated keeper (TripoSG, plain matte
  surface) and #343's goblin stash (one scene, closed/empty models, container
  `state` API). Bound in quest_lower_gate/quest_keeper/chest_goblin_stash; Damp
  Caves still swap in the wet stash. See `docs/story-props-3d.md`.

- #343 adds eight source proposals in art/source/stash-city-v1: closed/searched
  goblin stash (simple solid leather/straps and fixed bone), and six City
  structures (frame/lintel, door leaf, step, fallen masonry, dry fountain,
  boundary stone). Exact built-in prompts and immutable hashes retained.
  Review: art/concepts/stash-city-v1/inspector.html; docs/stash-city-source-art.md.
  No models or live bindings. Frame/leaf/step need a shared measured aperture;
  stash states need one common model, not independent matched reconstructions.
  Owner explicitly says WAIT for a specific City item list before equipment
  icons; none generated or bound. Claude coordinates later conversion.
  Owner then requested more damage/burial: six siblings in art/source/city-ruined-v2,
  comparison art/concepts/city-ruined-v2/inspector.html. All eight earlier PNGs
  remain byte-identical; cleaner City sources are retained for possible later
  story reuse. Read docs/city-ruined-variants.md; registry selects ruined sources
  via tools/stash_city_art/register_ruined.py after the initial register.py.

- #334 supplies nine original single-object source paintings for regional
  dressing in `art/source/regional-dressing-v1`: Hollows cup/bole/pendant lobe,
  Jail ration bowl/headrest/blanket, waterworks ceramic elbow/fish trap/mooring
  post. Exact prompts, unchanged PNG hashes and proposed mount/envelope/budget
  fields are in `generation.json`; proposed sizes are not image measurements.
  Offline gallery: `art/concepts/regional-dressing-v1/inspector.html`.
  Read `docs/regional-dressing-sources.md` for the library audit and local 3D
  handoff. Source proposals only: no GLBs, live rules or placements supplied.
  No owner style/model approval implied. Preserve source alpha; use #333's
  explicit object-mask correction for local reconstruction before cleanup.
  Converted (Claude, 2026-12-01): nine static 3D props in
  `art/dressing/regional-variety-v1` (1,100–1,800 tris, one opaque draw each,
  painting-sampled vertex colour under shared Fungus/Clay/Wicker/Wood/Iron/Cloth
  micro-texture; the hanging lobe has a ceiling origin). They join #332's
  pools in `static_dressing_variety.gd` (`dress(..., ceiling)` from Main's
  `_wall_height()`). Finisher `tools/regional_dressing/finish_meshes.py`, check
  `tools/regional_dressing/check.gd`; see `docs/regional-dressing-3d.md`.

- #332 adds nine original single-object paintings and cleaned local TripoSG
  props in `art/dressing/static-variety-v1`: two logs, stump, three rocks,
  collapsed crate, split barrel and dented bucket. Physical UVs/opaque vertex
  paint, shared materials, metric floor, 1–2 surfaces, 1300–2000 triangles.
  `static_dressing_variety.gd` adds at most six seeded wall-edge props, excluding
  interactions, sites, water, fights, slopes and existing furniture/machinery.
  No game RNG/map/save changes. Generator now explicitly inverts LoadImage's
  background mask; BiRefNet unchanged. Sources/prompts: `art/source/static-dressing-v1`;
  raw trials/Blender masters/native review: `build/local-static-dressing-v1`.
  Native 4,677 checks/53 captures and 73 pipeline checks pass after syncing main.
  See `docs/static-dressing-variety.md`. Physical iPhone/owner style review remains.

- #325 supplies five original painted regional equipment pictures in
  `art/items/area-equipment-v1`: rootwood_maul, spore_veil, jailers_cudgel,
  sluice_hammer and headsmans_axe. Exact built-in imagegen prompts/immutable
  masters are in `art/source/area-equipment-v1`; fitted 128/direct64 exports
  follow the existing hard-alpha/padding/64-colour contract. Claude's new
  base definitions landed in 52e6370b during delivery; PR #327 now binds the
  five icon fields directly, preserving all nonvisual fields. `bindings.json`
  and `tools/art/build_area_equipment.py --wire <bases.json>` reproduce the
  icon-only change. Native private gear snapshot: 113 checks/22 captures,
  plus 91 headless checks, all pass. Docs: `docs/area-equipment-art.md`;
  local evidence: `build/local-area-equipment-v1/inspector.html`.
- #320 supplies six proportion-review sheets in
  `art/concepts/hollows-grove-turnarounds-v1/inspector.html`, derived from
  #306's approved plates, including masculine Flower Knight v2. Prompts,
  reference/output hashes and proposed heights are retained. Painted scale
  markers remain approximate; the separate metric diagram/table governs
  proposed size. Owner approved the proportions on 2026-11-29. Six original
  rigged actors in `art/enemies/hollows-grove-v1` and three static anonymous
  props in `art/dressing/hollows-remains-v1` follow the brief. 24fps authored
  clips, separate bound weapons/shield, cached explicit fades, exact still,
  mood-only glow, union framing and +Z metric floor. Ordinary animation
  envelopes fit 2m; Knight declares 3.2m lair envelope. Twelve native SVGs
  and ten original sound candidates remain unbound. Native Mobile/phone-size
  captures, separate local masters and gallery: `build/local-hollows-grove-v1`.
  No live bindings/rules/saves changed; Claude integrates. Physical iPhone
  and owner model/style/listening review remain. Read
  `docs/hollows-grove-models.md` and the library READMEs/catalogues.
- #328's art entry point is `art/README.md` -> `docs/art-library/index.html`.
  Offline Current/Conversion/Ready/Concepts/Archive views link canonical scenes,
  known source paintings, model references and retained variants. Rebuild with
  `tools/art_library/build_catalogue.py`; curated IDs/approvals/aliases/next
  steps are in its `registry.json`. Static bindings and directory references
  are evidence, not proof of placement or obsolescence. Keep enemy sprite
  fallbacks, masters and provenance. Only nine stale source `.png.import`
  sidecars were removed under an existing `.gdignore`; hashes/retained-source
  ledger and 118 retained duplicate groups are in the cleanup report. Pending
  deliveries #324/#327 are merged and live (2026-11-30); not commissioned again.
  Read `docs/art-library.md` before reorganising or deleting art.

- #304 playable completion keeps the owner's confirmed **Glow and toll** rules
  (2026-11-29), including hidden health while sick; the alternative 20-relief /
  4-damage draft PR #321 is superseded. `PartyState.effective_light_band/fraction`
  aligns map, combat, spotting, patrols and ambience with real borrowed light.
  Spatial light updates before step costs and during field movement; fungal
  fuel saving does not freeze Holy light. Unit-by-unit effects keep bulk time
  and single steps consistent. Combat antidotes cure spore sickness as well
  as venom. Pack says `Glow · no burn`, Status wraps on phones, area names
  survive continue. Native/full-file/paired-travel and logic regressions:
  `tools/hollows_live_slice_check.gd`, `tools/hollows_slice_check.gd`; actual
  Windows export metadata is read-only `--verify-hollows`. Private gallery/
  fresh and sick launchers: `build/local-hollows-playable-v1`. See
  `docs/hollows-playable-slice.md`. No creature model or encounter/drop changes.

- #317 gives the Jail its own cold stone/dirty-straw finish in `themes/jail.tres`
  and `jail_dressing.gd`. Eleven original solid physical-UV models and ten
  scenes in `art/props/jail-production-v1` supply cell closed/open/broken,
  shackles, key-present/empty desk, straw, belongings and confiscated storage;
  anonymous remains reuse retained CC0 bones. Existing key puzzle/held/open
  flags select the desk/cell before ready, preserving pickup and save state.
  Native: 183 checks / 24 captures; 1,988 placement checks over 16 Jails;
  area-network checks and actual Windows export restore pass. Private review,
  play save and separate masters: `build/local-jail-production-v1`.
  Every new Jail now has its key puzzle (#318, 2026-11-28): `Puzzles.place`
  `ensure` carves a small dead-end cell into rock when none fits.
  Execution Halls: owner now wants substantial visible blood, referencing
  Diablo 1's Butcher's hall, superseding earlier restrained gutters. Hold
  final arena/boss composition for upcoming owner concepts. Contracts and
  status: `docs/jail-and-execution-direction.md`. Physical iPhone review remains.

- #315's Fortress pass adds fifteen solid physical-UV models and registered
  scenes in `art/props/fortress-production-v1`: fitted door/gate states,
  paired Jail/Galleries frames over retained CC0 stairs, and occupied room
  furniture. `fortress_occupation.gd` places shallow banners in fights and
  wall furniture in clear cells; furnished room names use existing discovery
  with saved seen state. King hall banners/braziers use the existing victory
  flag; fight stage/guards/hoard rules remain. The lower gate records its
  same-day `gate_stair` replacement (also repairs old converted saves), so
  returning does not regenerate the Fortress. No save schema change.
  See `docs/fortress-production-pass.md`; local review/private play and
  separate Blender masters: `build/local-fortress-production-v1`.
  Native assets/Main: 323 checks / 29 captures; seeded placement: 2,691 checks
  / 20 maps; all 220 quest-site floors and area-network checks pass. Actual
  Windows export restores barred/victory saves with asserted bindings and
  clean logs. Physical iPhone and owner style/play review remain.

- #313 integrates approved Cavern elevation into real Main: `cavern_terrain.gd`
  preserves seeded topology/quest progress while assigning level room/site/
  door/stair groups and 0.2m ramps (up to 2.4m down). DungeonMap's optional
  metric fields and world/edge/profile methods serve Party, actors, props,
  paths, field reach and saves; ordinary floors stay flat. `elevated_geometry.gd`
  supplies actual ledge/bridge support and tall two-sided rock; scoped Cavern
  dressing avoids quest/fight rooms. Full `rest_approach.gd` reserves the whole
  shelter, navigable floor and furniture, binding the existing Refuge/Overlook
  controls and canonical saved refuge cell. Cached old Rest layouts remain
  intact until a new expedition; legacy Cavern heights derive without replacing
  events/loot/exploration. See `docs/cavern-live-elevation.md`.
  Native Main: 3,280 checks / 10 captures; terrain: 29,778 / 30 maps; existing
  quest suite: 220 floors, area-network/Damp-rest and prototype regressions pass.
  Actual Windows export continues private Cavern and spent-refuge saves with
  asserted runtime height/asset/state; `--verify-cavern` is read-only metadata,
  private launcher `--exported` omits --path. Gallery/private play launchers:
  `build/local-cavern-live-v1/inspector.html`. Physical iPhone review remains.

- #302 H/I completes the requested Damp Caves art/design delivery in PR #303:
  four approved concepts and original 24fps rigged creatures in
  `art/enemies/damp-creatures-v1`, eight map/bestiary SVGs and twenty new CC0-derived
  sounds in `audio/damp-caves-v1`. Newt/Mother share clip roles; crawler adds
  grab/hold/release, swarm spread/regroup/burn. Fixed floor/+Z/2m tile,
  1726–2362 triangles, 24–25 bones, 2–3 skin draws plus contact plane. Use the
  wrappers' play/sample/set_motion/set_opacity/framing_bounds; normal bodies
  never write ALPHA, cached fades are explicit. Framing unions all clip bounds
  for cross-fades. Submerge is visual compression under caller water, no rules.
  Local galleries/masters: `build/local-damp-creatures-v1/inspector.html` and
  `build/local-damp-audio-v1/inspector.html`. Audio uses Effects, existing ambience
  −10dB once, explicit loops/no normalization; 117 previous files/music remain
  byte-identical. Sources/recipes/approved concept prompts/hashes are retained.
  Read `docs/damp-caves.md` and asset READMEs/catalogues. Live theme/creature/audio
  assignment remains Claude's; owner style/listening and physical iPhone review
  remain. N4 arrival painting is an unapproved presentation proposal, not a
  mandatory production gate or existing area-introduction feature.

- `docs/damp-caves.md` – #302 first production batch from Claude's floor-two
  brief: A1–A4 surface library in `art/textures/damp-caves-v1`, with original
  albedos, 512px mipmapped imports and opaque wet materials. The wall variant
  is a static ShaderMaterial blending shared base rock at its borders; never
  cast it as StandardMaterial3D or write ALPHA. Four G layout candidates are
  in `docs/damp-caves-layout.md` / JSON, with the owner-corrected Damp Caves
  junction, dry bypasses, protected quest/lair placement and creature proposals.
  Native 87 checks and 50 layout checks pass. Local review/editable inputs:
  `build/local-damp-caves-v1/inspector.html`. Live theme/hookup remains Claude's;
  B/N1–N3 for this junction now adds `art/features/damp-passages-v1`: paired
  Cavern shaft/ascent and Hollows crawl/return, restored curtain/siltfall states,
  3D glyph signs and six SVGs in `art/ui/area-routes-v1`. 274 native checks pass;
  review/masters: `build/local-damp-passages-v1`. Follow its floor-apron contracts
  (onward supplies ground; return retains caller floor), −Z forward, ceiling
  cap tag and immediate set_state/static set_motion. Metadata is art guidance,
  not world IDs. C/D now adds `art/dressing/damp-dressing-v1`: 45 original
  solid models, 21 dry mine counterparts, 29 old-id dispositions, fresh/resolved
  stash/dead-lamp/Three Knocks scenes, still-safe drip/ripple and fungal exit-room
  mushrooms/mold. +Z wall-front, roof origin and y=0 floor/edge mounts; don't
  retain sprite-centre offsets. One opaque draw per selected GLB, 32–3064 tris;
  effects use separate opaque water material. `state` closed/empty aliases and
  set_state/set_searched remain; set_motion defaults still and reaches child
  drips. Glow is opt-in mood only. Native 947 checks/106 captures pass; local
  gallery/masters: `build/local-damp-dressing-v1`. E/F now adds six composed
  landmarks and five interactive appearance sets in `art/props/damp-sites-v1`:
  satchel, pearls, seep, ledge and blind fish. 455 native checks/65 captures pass;
  review/masters: `build/local-damp-sites-v1`. Most landmarks require 3×3 cells;
  drowned drift is 1×3. Seep mounts to actual rock; ledge requires a caller floor
  cut and explicit slipped/passed outcome (rejects empty). Only the small fish
  viewing water is transparent; bodies stay opaque. Motion defaults still.
  Reuses retained bones/rails/pack plus a recorded CC0 Kio Kurashi minecart.
  E/F README/catalogue has footprint/budget/state/source contracts. H sound and
  I concepts/approved models remain outstanding. Preserve fungal assets; no
  live game rules, placements, event definitions or numeric floor bindings changed.
- #311 adds an isolated playable Cavern study in
  `scenes/prototypes/cavern_walk.tscn`: 27 grid cells, upper bridge, two slopes,
  a lower ledge 2.4m down and a reconnecting loop. Prototype DungeonMap/Party
  subclasses under `scripts/prototypes` supply explicit reciprocal links and
  continuous floor/camera height; adjacent ledges need a declared connection.
  Shared Brass map/menu and mouse/keyboard/touch controls use real safe areas
  and Retina scaling. No Main, campaign map/save/rule or original art edits.
  `docs/cavern-elevation-prototype.md` records the boundary before adoption.
  11,420 native checks / 24 captures pass on a private desktop; local gallery
  and opt-in launcher: `build/local-cavern-walk-v1`. Owner played it and accepted
  the prototype as a success; use it as the production direction. Tested device
  was unspecified. Physical iPhone feel/performance, production ledge shapes
  and campaign height integration remain.

- #308's Cavern/Rest kit is in `art/props/cavern-rest-v1`: 22 original solid
  exports, 30 scenes, new opaque physical rock/surface materials and candidate
  theme; three unchanged source albedos/512px mipmapped imports in
  `art/textures/cavern-v1`. Read `docs/cavern-and-rest-area.md`. Tall narrow rift
  identity follows the title-menu reference; walkable slopes/prototype are later.
  Compact one-cell `refuge-marker` is bound via `refuge_scouts.prop` only; all rest/
  route/Overlook rules stay authoritative. Full approach needs reserved 4x4 room
  and 5.3m roof; large rift/columns need bespoke void/roof handling, not default
  2.4m ceilings. 864 native checks / 132 captures pass. Local review/masters:
  `build/local-cavern-rest-v1/inspector.html`. Claude's Damp Caves integration
  handoff is `docs/damp-caves-hookup-for-claude.md` (PR #303); current core/city
  edits remain untouched. Physical iPhone/live/exported placement remain.

- #306's selected Fungal Hollows/Grove concepts are in
  `art/concepts/fungal-hollows-grove-v1/inspector.html`; exact prompts/hashes and
  approvals are retained. Owner accepted the set and masculine Flower Knight v2.
  Read `docs/fungal-hollows-grove-concepts.md` for roles; regional reward armour
  is an idea only. Rejected optional unlockable-character study is excluded.
  No models, live rules or Heartrot resource replacements in this concept task.
- `docs/quartermaster-character-and-planning.md` – #296 adds original static
  Quartermaster Garran at the existing `cave` camp site. `quartermaster_screen.gd`
  uses shared FieldMenu/reliquary brass for standing-issue upgrades, scout routes
  and repeatable dialogue. Existing CampState prices, unlocks and save fields
  remain; route selection is free and Main pays only after preparation Enter,
  rechecking eligibility/funds. Pack/stash gold both count. Original PNGs,
  prompts and provenance: `art/camp/quartermaster-v1`. Local native review:
  `build/local-quartermaster-v1/inspector.html`; 205 native UI checks plus
  existing camp/issue regressions pass. Physical iPhone/owner review remain.

- #297 fixes refined-creature translucency: normal v2/v3 coat, skin, details
  and membrane shaders are fully opaque; only `set_opacity` below 1.0 selects
  cached/preloaded `*-fade.gdshader` siblings. Full opacity restores the original
  shader. Do not write ALPHA in the normal material or raise Details priority
  to force eyes visible: that also draws hidden claws over the body. Native
  occlusion/reference and real combat/phone checks pass. No geometry changes;
  review: `build/local-creature-opaque`, `docs/rat-predatory-revision.md`.

- `docs/rat-predatory-revision.md` – #294's review follow-up in
  `art/enemies/creatures-predatory-v3`: longer tapered rat heads, smaller
  rear-set ears, tucked legs, matte fur/red eyes, low great rat and visible
  bristles/incisors. Surface priority keeps fur from hiding eyes/nose.
  Grounded bat wings/tint/tag clearance improve readability; 36 samples
  verify approved airborne bat skin unchanged. Same rigs/clips/APIs and
  draw budgets; triangle counts are lower. Local masters and #293 comparison:
  `build/local-creatures-predatory-v3/inspector.html`. Native 1,196 checks
  include both rendered eyes at four sizes; owner/physical iPhone review remains.

- `docs/field-kit-silhouette-and-menu.md` – #290's fully fitted twelve-pocket
  pack, generic equipment silhouette and clickable book spine in
  `art/ui/field-kit-v3`. `KitBag.fitted_art` is Pack-only; trade keeps its
  existing painting/registration. Small phones have stable Pack/Equipment/Status
  tabs; selected tabs/portraits get a thicker brass edge. Use actual screen-transform pixels for touch
  sizing, including inspection and confirmation actions. Menu/Escape opens
  `PauseMenu`, pauses the tree, and uses the
  existing Settings/save authority; Settings processes above it while paused.
  Preserve nested Back, contextual briefs, selected recipients and the guided
  tutorial knife drop. Drop now requires a separate permanent confirmation;
  Escape/Keep item cancel, and the tutorial spotlight allows both actions via
  `spotlight_action_group`. Review: `build/local-field-kit-v3/inspector.html`.
  Native matrix/gesture/tutorial checks pass; owner/physical iPhone review remains.

- `docs/rat-bat-refinement.md` – #292's six adversarial-review fixes in
  `art/enemies/creatures-refined-v2`: rounded CC0 rat/great-rat derivatives,
  articulated 13-bone cave bat, fitted Old Whisker and separate fur/skin/wing
  surfaces. Live enemy/ambient bindings use these; old libraries and the
  starved-rat sprite remain. Grounded bat hurt/fall stay on the floor.
  `scripts/creature_framing.gd` fits first-person field combat above controls
  using pose envelopes, preserves taller neighbours and restores exploration;
  tactical/stage cameras and game rules retain authority. Local editable masters,
  before/after and native phone review: `build/local-creatures-refined-v2`.
  1,132 skin/framing checks plus enemy-model, wildlife and smoothing checks pass;
  physical iPhone performance and owner style review remain.

- `docs/tutorial-campfire-and-bodies-3d.md` – #285's live tutorial hearth and
  two static anonymous clothed travellers. True floor-registered GLBs replace
  Main's default opening sprites; body_scenes also serves lost-body recovery.
  Existing search/loot/cell rules and light budget remain. Fire set_motion and
  live effects preference give exact still mode. Local editable masters/native
  phone review: `build/local-tutorial-3d-v1/inspector.html`. Public generic recruit
  and mine geometry only; no private Mixamo/base-body or named likenesses.
  #287 adds a worn solid wall torch: Dressing.MODELS maps burnt-sconce and
  goblin-torch-lit to `art/dressing/wall-torch-3d-v1`, with existing anchors,
  floor ranges and mood-only light. Native four-wall / still checks pass.

- `docs/companion-polish-and-regional-equipment.md` – #218/#220's new private
  editable seat-fit jacket copies in `build/local-companion-polish-v1` clear
  the fixed stool over all 1,221 source chair frames. Original body skin,
  rig/Actions and v2 masters remain unchanged; only reversible waist visibility
  changes with the shorter cut. Source animation/contact limits remain #218.
  #194/#195's four live-shape regional adaptations are in
  `art/items/regional-equipment-v2`, with old/new and all-22 disposition review
  in `art/concepts/regional-equipment-v2/inspector.html`. Only icon URIs change.

- `docs/puzzle-props-and-elite-leaders.md` – #281/#282's production door/bar/
  lock, lever and key fittings (`art/props/puzzle-fittings-v1`) and five named
  leader wrappers (`art/enemies/named-leaders-v1`). Puzzle factory mounts and
  state APIs are live on `codex/puzzle-props-and-elite-looks`; Elites.types
  privately binds only the leader model for both patrol and combat. Existing
  gate/skeleton, animated source GLBs, rigs, clips, followers and game rules
  remain unchanged. Review/local detail masters:
  `build/local-puzzles-elites-v1/inspector.html`. Native pose/phone and real
  puzzle/elite flow checks pass; owner and physical iPhone review remain.

- `docs/mine-polish-and-loot-chests.md` – #278/#279's refined supports,
  lanterns, miners' shrine, workings and rails in `art/dressing/mine-refined-v2`,
  now bound through Dressing/two event art paths. Common/silver/embellished gold
  hinged chests are in `art/props/loot-chests-v2`; `art/props/chests-v1` wrappers
  match the live tier dispatcher. New surfaces use physical grain UVs and
  vertex colours with `art/materials/worked-props-v2`, not palette-point UVs.
  Review: `art/concepts/mine-polish-v2/inspector.html`. Old libraries remain.

- `docs/refined-spider-webs.md` – #274 restores the earlier detailed silk
  painting on fixed bowed meshes in `art/features/web-silk-v2`, with registered
  intact/torn states and a real central aperture. Cave/fungal themes use these;
  LevelBuilder/Party still own passage state, clearing and traversal. Review:
  `art/concepts/web-silk-v2/inspector.html`. Older assets/corner webs remain.

- `docs/player-tent-and-brass.md` – #271/#272: approved first-person tent
  painting and cot/chest input in `scripts/tent_interior.gd`, using existing
  CampState Rest/stash authority. Paper is reserved for later statistics.
  `art/ui/reliquary-brass-v1/style.gd` supplies the shared live menu frames;
  use UiTheme/FieldKit or Brass.apply for new actions. Button chrome is now
  StyleBoxTexture: duplicate as StyleBox, not StyleBoxFlat. Rarity/status and
  physical inventory art keep their own meanings. Equipment sits inside the
  roll's cloth, and briefs put stats under the name without a second picture.
  Native review: `art/concepts/interface/tent-brass-v1/inspector.html`.

- `docs/rat-and-shrine-landmarks-3d.md` – #252/#251's first CC0 3D rat
  pilot (`art/enemies/rat-3d-v1`, 270 triangles, 21 bones, six short clips)
  and the three registered fresh/resolved shrine/well/cache scenes in
  `art/props/shrine-events-3d-v1`. Local native review, editable masters and
  actual board/phone captures: `build/local-rat-landmarks-v1/inspector.html`.
  Rat uses play/sample/set_motion, +Z front and a fixed metric floor origin;
  CombatScreen's current Sprite-only dispatch needs a model-aware adapter
  before live assignment. Events and story builder still use old art.
  Owner review/hookup and wider party/enemy work in #251 remain open.
  Delivery branch: codex/rat-landmarks-3d. Named portraits stay deferred.

- `docs/combat-roster-3d.md` describes #251's remaining board art, including
  great rat, four goblin roles, queen, Broodmother and four party figures.
  Native review and Blender masters are in `build/local-combat-roster-v1`.
  The branch `codex/combat-roster-3d` builds on #255. Use the metric floor
  origin, +Z front and per-scene visual height for the eventual model-aware
  combat hookup. The current sprites and gameplay bindings are preserved.

- `docs/spiders-and-goblin-3d.md` describes #255's three shared-rig spider
  variants and reusable goblin base in `art/enemies/field-creatures-3d-v1`.
  The goblin has separate hand-bound knife and buckler meshes. Local review is
  `build/local-spiders-goblin-v1/inspector.html`. Live pose dispatch remains
  part of #251. Use the owner's #253 private-desktop launcher for GPU checks.

- `docs/fortress-and-waterworks-3d.md` – #246's ten reusable 3D scenes in
  `art/props/fortress-waterworks-3d-v1`: intact/broken palisade, watch post,
  overhead walkway, empty hanging cage, bracket, throne/platform, sluice,
  chain-hoisted flow gate, hollow pipe and gutter. Machinery has registered
  closed/open/empty states, interrupted-motion handling, immediate restored
  states and still mode. Fixed envelopes keep raised gates below the ceiling;
  the cage belongs in a side alcove. Local editable masters/native/browser
  review are in `build/local-fortress-waterworks-v1`. CC0 chair source and
  original licence are retained; other geometry uses the previous mine helpers.
  Delivery is on codex/fortress-waterworks-3d. Live placement and all fortress,
  flood, quest, travel and save authority remain separate.

- `docs/traps-sites-and-mist-3d.md` – #244/#247's Calming herbs icon, seven
  3D trap/idol/pool scenes and first-person mist. Herb resource and Ambience
  are wired on codex/traps-sites-mist-3d; event prop hookup remains pending.
  Scenes are under `art/props/traps-sites-3d-v1`, with immediate ready/alternate/
  resolved states and optional pool motion. Dart ports retain real wall mounting.
  Select art from actual outcomes rather than assuming every cleared trap fired.
  `art/effects/exploration-mist-v1` uses three low world-registered sheets,
  existing fog alpha, light bands and Settings flashes for exact still mode.
  No visibility/encounter/traversal rules change. Local gallery, native controls
  and editable masters are in `build/local-traps-sites-mist-v1`.

- `docs/transitions-blockers-and-regional-materials.md` – #250/#225's ten 3D
  feature scenes and three regional KayKit materials. Features in
  `art/features/transitions-3d-v1` use the LevelBuilder floor-centre/-Z
  convention, true recessed descents, registered intact/torn webs and a
  ceiling-tagged root-climb cap. Ground aprons accept per-instance theme floors.
  `art/materials/regional-props-v1` gives unchanged original KayKit UVs/meshes
  fungal, scorched and waterlogged atlases/world grain, one shared material
  per selected region. Do not use these atlases on authored palette-point UVs.
  Local native/browser review and editable masters are in
  `build/local-transitions-regional-v1`. Delivery branch is
  codex/transitions-blockers-regional-3d. Theme/dresser hookup remains pending;
  travel, passage state, collision, floor assignment and RNG stay caller-owned.

- `docs/cave-formations-and-growth-3d.md` – #243's fourteen 3D decor scenes
  under `art/dressing/cave-growth-3d-v1`: eight mineral/rubble pieces, three
  root mounts and three fungal forms. Metric floor/wall/ceiling envelopes
  and conservative budgets are in catalog.json. Fungal cap glow is optional,
  off by default, with a slow pulse and exact still mode through set_motion.
  Local native/browser review and editable masters are in
  `build/local-cave-growth-v1`. Rubble reuses the existing verified CC0 source.
  Other forms use authored geometry and the previous mesh helpers, whose
  default exports reproduce unchanged. Delivery branch is codex/cave-growth-3d.
  Live dressing/theme hookup remains pending.

- `docs/containers-rest-workings-3d.md` – #242's eight new 3D recipes under
  `art/props/expedition-3d-v1`: hinged chest/strongbox, searched pack, two cold
  rest sites, picked-clean workings and intact/bent rails. Containers preserve
  closed/open/empty, with interrupted-motion handling and immediate still mode.
  Local gallery and editable Blender pieces are in
  `build/local-expedition-props-v1`. Three pinned CC0 originals are retained
  under `art/third-party/kaykit-containers-rest-v1`. The builder imports the
  preceding mine prop mesh helpers and extends their shared palette. Existing
  mine exports reproduce unchanged. Delivery branch is
  codex/containers-rest-workings-3d. Live event/dressing hookup remains pending.

- `docs/mine-props-3d.md` – #241's worn 3D support frame and repaired sibling,
  standing/hanging lanterns and the carved miners' shrine, with fresh/used
  states and optional glow/still mode. New reusable scenes are under
  `art/dressing/mine-3d-v1`. Local native/browser review and editable masters
  are in `build/local-mine-props-v1`. Ten selected CC0 lantern/candle source
  files, licences and pinned blob records are retained under
  `art/third-party/kaykit-mine-props-v1`. Static geometry uses one shared
  palette and existing cave grain. Hookup uses existing Dressing placement,
  shrine wall anchors, closed/empty state and set_motion. Live scene bindings
  remain a separate integration step. Delivery branch is codex/mine-props-3d.

- View from above switched off (2026-11-21, owner playtest): (#248, setting
  `view_above`, its switch hidden) works only from `Main.overhead_from_floor`,
  now `OVERHEAD_OFF` (999) so never; checks that
  test the board on early floors set it to 1. `tools/early_floor_view_check.gd`.
- Model animation smoothing (2026-11-21, Claude): `scripts/anim_tidy.gd`
  (cross-fades, repeated blows restart, bone flips evened at load), used by
  every model actor. `tools/animation_audit.gd`, `tools/animation_smooth_check.gd`.
- Live 3D hookup (2026-11-08, Claude): `scripts/dressing.gd` `MODELS` /
  `MODELS_BY_PATH` place #239/#241/#243 decor in place of matching 2D pieces;
  six events use the #241/#242 props. `tools/models_3d_check.gd`.
- `docs/bone-decor-library.md` – #239's CC0 KayKit loose bones, skull,
  ribcage and two static skeleton studies from the shared Drive Assets folder.
  Four reusable recipes are in `art/dressing/bone-decor-v1`; the selected
  originals, licences and official-blob verification are in
  `art/third-party/kaykit-bones-v1`. Muted shared256 atlases reuse the
  cave props' world-space grain. Native light/angle comparison:
  `build/local-bone-decor-v1/inspector.html`. The complete skeleton studies
  have owner-requested smaller skulls/jaws matching the current character
  head proportions (17.9% of standing height). Source clothing and broad limbs
  retain the pack's style for review. Room placement
  and story/encounter assignments remain caller-owned.

- `docs/blender-base-contract.md` – #210's true female/male editable Blender
  masters, separate65/49-bone fit/rest contracts, preserved source Actions/slots,
  source catalogue and neutral/animation/export guide. Models, textures, exports
  and captures stay LOCAL in `build/local-blender-kit-v1`; reusable tools are in
  `tools/blender_kit`. #215 now verifies the owner's planned per-body Mixamo
  downloads; legacy-clip retargets are temporary fitting references only.
  No face or live-game change.
- `docs/blender-expedition-garments.md` – #211–#213's editable tunic/belt,
  trousers and left/right boots on both preserved rigs. Local masters, eight
  rigged exports and138 actual renders:
  `build/local-blender-kit-v1/garments-v1/review/inspector.html`.
  Reversible per-piece body masks retain opening boundary faces; GLB full-kit
  masks are baked review candidates, not live removable wardrobes. Source skin
  pixels/rest/Actions remain intact. Chair sit-down and ground-seated idle
  are separate stress-test clips, not an approved continuous transition.
- `docs/blender-wardrobe-review.md` – #214's isolated native Mobile wardrobe
  controls, disjoint reversible body regions, pause/scrub/frame steps, actual
  desktop/phone captures and native96/192 cards. Local launcher and gallery:
  `build/local-blender-kit-v1/assembly-v1/START_REVIEW.cmd` and
  `review/inspector.html`. Two editable Blender copies and complete skinned GLBs
  stay local. This is the retained earlier fitting review. Current delivery:
  `docs/current-wardrobe-review.md` / `assembly-v2/review/inspector.html` uses
  per-body idle/walk/sit/seated/stand-up/Dying, exact reversible coverage and
  native phone review. Male sleeve/boot fit repairs affect only its new copy.
  #214/#215 have a reviewable current candidate but remain open; calm female
  idle, contacts, registration/loops and final animation polish are tracked
  in #218 without waiving the original acceptance criteria. Source heads are
  unchanged and likeness/style acceptance is separate.
- `docs/mixamo-animation-requests.md` – #215's prepared per-body intake and
  owner-requested private Drive pack (`3D Objects/Animations/Animation Requests - Depths`).
  Each body folder contains the exact source FBX, instructions and Downloads.
  This explicitly authorized two private model copies; all other art remains
  local/out of Git. Request Idle, in-place Walking, Stand To Sit and **Sitting**
  (chair hold). Current owner batch:27 uploads, all60fps with matching body
  lengths/hierarchy. `docs/received-animation-library.md` catalogs both packs
  and individuals; eight source-world converted motions pass body/export/native
  samples. The new male Sitting Idle is a chair asset; older namesakes differ.
  Female talking crosses a leg and is now a labelled seated garment stress test
  in assembly-v2; quiet sitting and final placement/contact/loop polish are #218,
  not a gate on inspecting the current kit. Earlier reviews stay intact.
  The owner's subsequent female sit-down/stand-up pair is separately checked in
  `docs/female-chair-transition-review.md`: similar chair endpoints, explicit
  placement alignment needed, quiet hold still missing. No source/master edits.
  Shared presentation-only
  normalization gives about1.70m/1.80m against fixed rest-sole references; never
  apply it to source FBXs/bind rigs or conceal animated contact defects.
- `docs/female-chair-hold-review.md` – #218's owner-chosen female chair hold
  (Sitting.fbx) and `assembly-v3`: the wardrobe review with that hold plus a
  "chair sequence" (sit-down → hold → stand-up) whose clips the reviewer
  aligns sideways at each join (`wardrobe_actor.gd` `align_sequence`); the
  floor and source curves never move. Build: `prepare_wardrobe_v3.py`,
  `package_wardrobe_v3.py`. assembly-v2 is unchanged. `assembly-v4`
  (`prepare_wardrobe_v4.py`/`package_wardrobe_v4.py`) adds a corrected female
  sit-down whose hands ease out of her left thigh (`hand_lift.py`, source clip
  kept). Judge hand/leg contact from renders: automatic inside tests proved
  unreliable on these meshes (see the doc). `assembly-v6`
  (`prepare_wardrobe_v6.py`) rests her hands on her knees from late in the
  sit-down through the hold and early stand-up.
- `docs/male-tpose-rebind.md` – #221: the male rebound in his T-pose
  (`male-tpose-v1`, `rebind_male_tpose.py`), clothing rebuilt on it and all
  male clips reconverted; `assembly-v5` = v4 + this male. Original male
  master, garments-v1 and assemblies v1–v4 untouched.
- `DESIGN.md` – living design direction and proposed first playable scope.
- `docs/descent-completion-art.md` – #166/#167/#168/#178/#190 library handoff:
  matched Reservoir surfaces, opaque water inset/wet stairs, vision and ending
  cards, fire backdrop, 216 layered brew appearances, journal/mastery/combat/map
  symbols and 26 enemy silhouettes. Review: `art/concepts/descent-completion-v1/inspector.html`.
  The Overlook composition is owner-approved (2026-10-31): an earned pause after
  a major theme area, with present companions doing quiet activities, story,
  stash access and a view toward the next region. Preserve the selected layout
  during terrain/site/occupant separation; approval is recorded beside the art.
  No live bindings changed; #181 named companion
  portraits are deferred for owner research. Preserve controller-owned flood,
  identification, knowledge and expedition rules on hookup.
- `docs/overlook-production-art.md` – #190's separated Overlook production set
  in `art/camp/overlook-v1/scene.tscn`: clean terrain, six independent site groups,
  five existing-design companion activities, local fire/lamp glow, distant haze
  and exact still mode. Native mouse/touch/keyboard and phone safe-area review:
  `art/concepts/overlook-v1/inspector.html`. `target_activated` reports a selection;
  story, travel, storage and present-party mapping stay caller-owned. No live
  camp/rules replaced. Corin checks a pack in place of a service-rejected sword
  drawing. Named portrait work remains separate; never invent missing occupants.
- `docs/cave-descent-and-quests.md` – proposed twelve-floor cave campaign and 48 activity concepts (#125), including quest packages, camp projects and story persistence. Read alongside #122/#123; floor count, lore and new mechanics are not approved or implemented.
- `docs/boons-curses-and-gambling-review.md` – #134 audit of the #133 shrine system, costs/odds/durations, research and proposed improvements; recorded probes in `docs/boons-curses-review-data.json`. Reward bugs are #136/#137; #135 trinkets were in progress during review. Recommendations do not change live rules.
- `docs/free-3d-assets.md` – owner direction (2026-11-03): start 3D work
  from free assets, **favouring CC0** (KayKit, Kenney, Poly Haven,
  ambientCG). Plain-language licence guide; Quaternius is now its own QAL
  licence (not CC0: keep its files out of this public repo). Record source,
  licence and changes for every asset. #224 (adopted 2026-11-03): KayKit
  props on floor 1 (`scripts/kaykit_pilot.gd`, on by default; Main
  `kaykit_pilot` false or `-- --no-kaykit` leaves them out), with one shared
  recoloured texture plus the walls' grain. CC0 files and record in `art/third-party/`,
  recolour `tools/art/build_kaykit_pilot.py`, `tools/kaykit_pilot_check.gd`.
  `project.godot` turns off Blender import: `.blend` masters under build/
  broke every headless import.
- `docs/local-3d-generation.md` – local image-to-3D shapes (2026-11-30): TripoSG
  in ComfyUI on the owner's AMD RX 9070 XT (`C:\AI\ComfyUI_windows_portable`,
  outside the repo; TRELLIS.2 needs NVIDIA). Shape only, MIT. Workflow/launcher/
  headless `generate.py` in `tools/triposg`; output to `build/local-triposg`.
  Never use its Hunyuan3D-2.1 Paint texturer (licence excludes EU/UK/S. Korea).
  Generated meshes are starting sculpts: scale, decimate, UV and record provenance.
  Cleanup scripts: `tools/triposg/blender` (firepit/goblin-stash examples in the doc).
  **Painting source concepts for 3D generation (owner, 2026-11-30, #330):**
  exactly one whole, uncropped object or character in a single three-quarter
  view, centred with clear margins, on a genuinely transparent alpha background
  (`transparent_background=true`). No background/scenery, ground plane, added
  plinth, cast shadow, scale figures/silhouettes, extra characters, labels,
  measurements or additional front/side/back views. Keep the complete silhouette
  inside the canvas. Use the reusable prompt in `docs/local-3d-generation.md`.
  Leave out flames, glow, smoke, mist and water (they become solid noise; add them
  later as effects) and keep rope, cords, fringes, torn cloth and hair simple or
  out (they shatter at the ~3,000-triangle props budget). Solid things work best:
  rocks, crates, barrels, chests, stonework, bones, furniture. Save beside the other
  sources in `art/source/` and note that it's meant for 3D generation. Existing
  multi-view sheets remain retained references; new generation inputs follow
  this single-object contract.
- `docs/animation-library.md` – shared list of every character animation clip
  (source, frames, per-body status). Clips stay local; update the list when
  adding, testing or dropping one.
- `AGENTS.md` / `CLAUDE.md` – shared assistant instructions and entry point.
- `NOTES.md` – handoff history between assistants.
- `project.godot` – Godot project settings. Prefer changing settings in the
  editor; if editing by hand, keep changes minimal.
- `.godot/` – Godot's local cache; ignored by git, never commit it.
- `scenes/main.tscn` – entry scene; everything else is built in code by
  `scripts/main.gd` while we're prototyping.
- `scripts/main.gd` – runs a site: opens on the deepest floor at the
  survivor's start ('S'; floor 1 when `use_debug_layout`), generates and
  caches each floor, moves between floors via the yes/no prompt
  (`Arrival`: OPENING / FROM_ABOVE / FROM_BELOW),
  builds lighting, UI,
  touch pad, and the input actions (`move_forward`, `move_back`,
  `turn_left`, `turn_right`).
- `scripts/party.gd` – first-person party: grid cell, facing, step/turn tweens;
  opens closed passages and bumps on blocked ones.
- `scripts/level_builder.gd` – turns a map plus an EnvironmentTheme into 3D
  geometry; theme scenes replace the placeholder shapes when assigned.
- `scripts/environment_theme.gd` + `themes/*.tres` – per-environment look,
  wording and sound for passages and ways up/down (cave: webs, roots, pit,
  hanging roots; stone: doors, stairs), plus ambience, footsteps, bump and
  open sounds. Picked via `environment_theme` on Main.
  Six standalone deeper-cave wall families (#126) are available in
  `art/textures/descent-walls-v1`; sources, previews and integration notes:
  `docs/descent-wall-library.md`. The fungal family is now live on floor two
  (`themes/fungal-caverns.tres`); the other five remain unassigned.
  `docs/fungal-caverns.md` records matched surfaces, sparse theme-specific
  growth, still mode, full-face wall UVs and restore handling. The optional
  `EnvironmentTheme.dressing_script` keeps other themes on the original dresser.
  Matching floors/ceilings for all six families and twenty remaining dressing
  entries (#139) are ready in `docs/descent-surfaces-and-dressing.md`; optional
  glow is separate and mood only. Preserve live themes/wall files; new placement
  and later floor/lore assignment remain separate work.
  #166's shallow/deep water surfaces and registered sluice ready/open scene are
  ready for Claude's live hookup: `docs/drowned-water-and-sluice.md`.
  The water is visual only, with world-space phase and a still toggle; preserve
  existing flood/drain flags, dry ledges and the sluice-to-stair transition.
  #166 wet-wall siblings and three independent waterworks dressing scenes are
  ready in `docs/waterworks-art.md`: sparse channelled/drain tile, wall gutter,
  broken pipe and floor-mounted dead lamp. Use full-face wall UVs and real wall
  anchors; drips are static. No live theme/placement or flood rules changed.
  #166's wounded keeper has three expression-specific Unique portrait rigs and
  a static map-reading pose in `docs/wounded-keeper-art.md`. Use clean plates
  with their own full eye/mouth replacements; never animate over flat fallbacks.
  The event/dialogue hookup and owner review remain pending; preserve the
  independent elf catalog and existing story resources.
  Roots, collapsed royal cache scenery and a miners' shrine with fresh/resolved
  states (#132/#133) are ready in `art/dressing/landmarks-v1`;
  `docs/landmark-art.md` records mounts and the shrine's required wall anchor.
  The new cairn glyph is live on the map; these scenes await placement.
  #168's Reservoir finish is live (2026-11-03): `Galleries.theme_from` gives
  floor 6 the reservoir-v1 wall/floor/ceiling; `Galleries.dress_reservoir`
  mounts water-edge insets on walls beside deep water (one in three) and,
  once diverted, the wet stairs beside the flow gate (looks only; no floor
  7). Story cards: lower gate, galleries drained, reservoir ending; the
  vision painting and the fireside backdrop (fire keeper, miner's thanks).
  `tools/descent_finish_check.gd`.
  #178/#166/#167 symbols and finish (2026-11-03): `Quality.add_mastery`
  puts a mastery notch (one/two/full, or the smith's mark while a temper is
  due) on Pack and trade tiles; combat REACH/BIRTH intents, `Foe.tasted`
  (tastes-blood mark) and off-balance marks; `CombatFx.splash` tints a thrown
  brew's shatter (`Brews.liquid_colour`); the map inks #167's deep-water
  glyph; the bestiary page shows silhouettes and learned-fact marks
  (`Bestiary.thumbnail`/`marks`). Floor 5 gets `Galleries.dress_galleries`
  (channels, pipes, dry-floor lamps). `ConversationPage.expression` swaps the
  first speaker to an animated, talking PortraitView for that page (the
  keeper's defiant face). `tools/symbols_check.gd`.
  #168 ancient stonework has a separate optional eight-second mineral pulse
  and a fixed wall scene: `docs/descent-production-art.md`. Default is still;
  pass effects preferences explicitly. Existing vision/quest hookup is separate.
  Since 2026-12-01 its `Stone` is a 3D TripoSG mass with the painting projected
  on its front (`stonework.glb`, 1,500 tris); the pulse stays a separate sprite.
  #168's chain-hoisted flow gate has registered closed/open art and a fixed
  wall scene in `docs/shepherd-and-flow-gate.md`. Existing drain/quest rules
  remain unchanged; connect `state="empty"` and the real wall anchor on hookup.
- `scripts/companion.gd` + `data/companions/*.tres` – hero definitions
  (Companion resource: identity, health, effects over time). The game
  plays with copies, never the .tres itself.
- `scripts/party_state.gd` – the party: up to 3 heroes, time elapsed
  (1 unit per step), completes timed effects on floor changes. Owned by
  main.gd (`_party_state`); starts with `starting_hero` (Mara).
- `scripts/portrait_set.gd` + `data/portraits/*.tres` – a character's
  layered portrait (aligned 192x192 layers, condition overlays, blink/talk
  frames). Companion.portrait_set points at one.
  `data/portraits/catalog.json` separates reusable body-template families from
  unique hero rigs (`rig_kind`/`rig_family`/`face_id`); facial drawings are never
  shared across heads. Complete native eye/mouth separation and paused inspection:
  `docs/portrait-rig-families.md`; preserve `frames-pixel-v3` clean/neutral
  components and `frames-pixel-v4` animation on re-export (#124).
  V2 left baked features visible; v3 animation was too flat. Timing is unchanged.
  The first two unique dark elf rigs (#131), their separate lighting and one
  combat pose family are ready in `docs/results-and-rivals-art.md`; their
  catalogue stays separate from human/recruit exporters and has no story assignment.
  The ordinary elf man/woman complete #131 in `art/portraits/elves-v1` and
  `data/portraits/elves-v1`, with fitted native animation, separate lighting and
  a swordswoman's three combat poses. Handoff: `docs/elves-and-sound-art.md`.
  These Unique rigs have no character/encounter assignment yet.
  #163 adds three concept-faithful Fixer recruit rigs with red brocade coats,
  separate lighting and individually tilted native animation: `docs/fixer-portraits.md`.
  The combined recruit catalog has twelve faces; these three own their full
  busts (`Unique` art rigs), distinct from the nine reusable plain-body faces.
  Owner approved all three revised designs on 2026-10-27; preserve this visual direction.
- `scripts/portrait_view.gd` – draws a PortraitSet; blink(), talk(), hurt(),
  set_condition().
- `scripts/party_card.gd` – HUD card per party slot (portrait, name, health
  bar, condition icons); main.gd builds three bottom-left. With F3 open,
  H hurts and J heals the first hero, to see the cards react.
- `scripts/supplies.gd` – lantern oil (burn scales with level, light
  bands, waste-free refills) and supply counts; owned by PartyState.
- `scripts/supply_item.gd` + `data/items/*.tres` – supply definitions
  (refill lantern / feed party / heal one, amounts, durations, use time).
  Tools/treatments and the four back-slot items use `art/items/field-kit-v1`;
  eleven specific boon/bane glyphs are in `art/ui/boons-v2` (#138).
  Sources, builder bindings and native/display-size review: `docs/field-kit-art.md`.
  Seven salvage/smith-material items (#196/#202) now use `art/items/salvage-v1`:
  five distinct animal materials, black ore and goblin-forged scrap. Native128
  icons and directly exported compact64 siblings, hard alpha and64-colour budget.
  Exact sources, binding invariants and real Pack/loot/merchant phone review:
  `docs/salvage-and-material-icons.md`. Only icon URIs and obsolete picture notes
  changed; preserve resource identities, prices, stacks, effects and smith rules.
- `scripts/injury.gd` + `data/injuries/*.tres` – lasting injuries (max
  health penalty, extra step time, portrait overlay names). Companion holds
  `injuries` and `dressed`; F3 + K injures the first hero for testing.
- `scripts/strain.gd` – strain rules and tuning numbers (states,
  effectiveness, per-time gains, event spikes, panic chance). Companion has
  `strain` and `hunger`; F3 + L adds strain for testing.
- `scripts/enemy_type.gd` + `data/enemies/*.tres` – enemy numbers, `tactic`
  (BASIC / DARTING / WEB_AND_VENOM / CUNNING, rules in combat_state.gd),
  `intro` hint, and the art scene (Node3D with AnimatedSprite3D "Sprite":
  idle/attack/hurt).
  #141's eleven new monster art families (46 drawings, special state poses,
  separate FX/symbols) are in `art/enemies/monsters-v1`; four live definitions
  and their builder are connected. `docs/new-monster-art.md` covers the remaining
  state/FX integration, pose-aware tag bounds and bat mounting/clearance.
  New deeper-creature concept requests #150–#152 follow the owner's 2026-10-22
  direction: dark/gritty throughout, increasingly grotesque and disconnected
  from reality toward the final floor. Read `docs/enemy-art-direction.md`
  before generating them. Preserve phone readability and existing production
  budgets; concept paintings do not assign lore, floors or a final boss.
  Ten current draft sheets and three retained earlier variants are ready in
  `art/concepts/descent-horror-v1/inspector.html`; handoff, selection ledger and
  presentation proposals: `docs/descent-horror-concepts.md`. Owner feedback
  prompted a single-clapper Bell and broad folded-vault Sleeper revision; compare
  Revised/Previous in the gallery. Underhound is selected first for production
  by Codex at the owner's request (2026-10-25): `docs/underhound-production.md`.
  The native128/32-colour family is in `art/enemies/underhound-v1`;
  `docs/underhound-poses.md` records fixed registration, exact source prompts,
  paused stepping and twelve real combat UI captures at desktop/phone sizes.
  Owner accepted the idle on 2026-10-25 ("This will work"); `approval.json` pins
  its pixels/source as the reference for attack/hurt. Both new poses are authored
  and checked; owner liked the hounds, then requested an open-maw attack instead
  of the projecting strip (2026-10-25). Idle/hurt stay unchanged and pinned;
  revised attack review remains open. No aliases or EnemyType assignment.
  Preserve the approved idle and shared transform; the hurt paw lifts without
  snapping the whole sprite down. Other choices
  and revised review remain open; no encounter assignments.
  #166 now supplies a complete six-state sibling `art/enemies/underhound-v2`
  (old idle/attack/hurt pixels unchanged) and five-state `borrowed-pack-v1`.
  `docs/descent-production-art.md` records source registration, paused review,
  actual combat checks and required LUNGER/HYDRA presentation mappings. Old
  exporter/family remain untouched. No live EnemyType or rule changes.
  #166 Marrow Shepherd (native192, six poses) and unfinished hound (native128,
  three poses) are ready in `docs/shepherd-and-flow-gate.md`. Shared32-colour
  kinship palette, conservative checked world scales and source registration.
  Reset/review placeholder EnemyType tint/scale and map SHEPHERD presentation
  during hookup. Cradle occupants illustrate birth, not persistent charge layers.
  Five further reference-led sovereign/creature studies (#153) are in
  `art/concepts/reference-creatures-v1/inspector.html`; prompts/provenance and
  review notes: `docs/reference-creature-concepts.md`. Supplied references and
  generated masters are retained separately. These remain exploratory concepts.
  The owner-approved crown-free gothic vampire queen concept (#154) is separate:
  `art/concepts/vampire-queen-v1/README.md`. Its selected painting and exact edit
  lineage are preserved; no story role or runtime portrait is assigned.
  A reference-led gothic mage concept (#160) is in
  `art/concepts/gothic-mage-v1/README.md`, with its exact built-in ImageGen prompt
  and supplied reference retained separately. Owner review is pending; no class
  rules, story identity or runtime portrait is assigned.
- `scripts/combat_state.gd` – combat rules without visuals (turn order,
  attack/defend/item/retreat, enemy attacks, results); testable directly.
- `scripts/combat_screen.gd` – combat UI: turn text, log, tappable enemy
  tags, action panel. main.gd `_start_combat()` spawns foes, hides the
  movement pad, and handles victory/retreat/defeat. Encounter groups by
  depth are `ENCOUNTER_GROUPS` in main.gd.
- `scripts/room_event.gd`, `event_choice.gd`, `event_outcome.gd` +
  `data/events/*.tres` – room events (#16). Add an event by writing a new
  .tres (kind 2 chest / 3 trap / 4 strange object / 5 rest spot, clue,
  choices, depth range); `room_events.gd` loads every file in the folder.
- `scripts/room_events.gd` – picks events per cell by kind and depth,
  resolves choices; `scripts/event_screen.gd` shows them.
  #142 connects dedicated defiled-shrine, fouled-well and buried-cache state
  pairs, plus nine designs across twelve trinket definitions. Catalogue/review
  and exact source prompts: `docs/events-and-trinkets-art.md`. Preserve shared
  icons for cursed/cleansed pairs and Claude's existing shrine wall anchor.
- `scripts/expedition.gd` – one expedition's record (start snapshot plus
  counters) and its gained/lost lines; `Ending` RETURNED / WIPED /
  REACHED_BOTTOM.
- `scripts/results_screen.gd` – end-of-expedition screen. main.gd
  `_end_expedition()` shows it; `_start_new_expedition()` is the placeholder
  camp stop and re-entry from floor 1.
  Spoils/results art (#130), paired cave-mouth backgrounds and arrival sheets
  are connected; handoff and paused art review: `docs/results-and-rivals-art.md`.
- `scripts/title_screen.gd` + `scenes/title.tscn` – title screen (#18) built
  from ChatGPT's title study: Begin expedition, Settings (disabled until
  settings exist), Quit (desktop only). Uses art/fonts roles.
  "Skip the tutorial" (2026-11-21) starts a new game at camp after the
  commander's first talk (`SaveGame.skip_opening`, main `_skip_opening`).
- `scripts/preparation_screen.gd` – party, condition, lantern and pack before
  expeditions 2+ (the opening skips it). `scripts/safe_area.gd` – shared
  notch/home-bar insets for every screen.
- `scripts/opening_generator.gd` – the opening escape's bodies room and
  branching maze (#30, #56). main.gd's "Opening escape" section runs it as floor
  0: bleeding, health floor, daylight exit, bodies (`body_scenes`), hints.
  `play_opening` on Main turns it off (tests that aren't about the opening
  should); `data/enemies/starved_rat.tres` / `small_spider.tres` are its
  gentler enemies.
- `scripts/dialogue_lines.gd` + `data/dialogue/*.tres` – a hero's lines by
  situation (Companion.dialogue); `scripts/dialogue_box.gd` shows them above
  the cards. main.gd `_say(situation)` picks and shows one (#57). Add lines
  or situations in the .tres without code.
- `scripts/equipment.gd` + `data/gear/*.tres` – weapons (#58). Companion
  `weapon` sets attack range/accuracy; PartyState.equip()/drop(); carried gear
  is `Supplies.gear`. RoomEvent outcomes can give `gear`.
  #194/#195's complete 22-design early-region equipment art review is in
  `art/concepts/early-equipment-v1/inspector.html`: sixteen new masters, six
  retained designs, individual candidate128 exports, size/silhouette checks and
  exact prompts. Read `docs/early-equipment-art-review.md` for the earlier reuse
  audit. The 2026-11-22 live-shape follow-up and all-22 dispositions are in
  `docs/companion-polish-and-regional-equipment.md`; unused alternatives remain
  ignored by Godot and do not create new #192/#193 bases or gameplay rules.
  #196's seven borrowed base pictures now have dedicated128/64 exports and
  optional per-base icon bindings, including existing generated-item restore:
  `docs/equipment-icon-cleanup.md`; review `art/concepts/equipment-live-v1/inspector.html`.
  Shared templates, all rolls and previous22-design candidates are preserved.
- Light sources (#59): `Supplies.source` is LANTERN, TORCH (held, burns
  `torch_left`, `torch_burnt_out` signal) or NONE; `has_lantern`. Torch
  supply effect LIGHT_TORCH; CombatState.hero_throw_torch() scares a foe off.
  Party.step_check can refuse a step (the opening's too-dark gate).
- Opening polish (#69): `DungeonMap.solid` cells block movement and
  `Party.interacted` fires when walked into (bodies, fire, chests);
  `DungeonMap.set_symbol()` edits a cell (niches, sealing the way to
  daylight; rebuild the level after); `walking_path()`. Tutorial cards are
  main.gd `_show_hint(text, key, mode, inside)` with modes act / pack / ok;
  `Party.paused` is the card's hold, separate from `locked`. Opening steps
  are state-driven in `_refresh_tutorial_hint()`. `Foe.glancing` (0-1
  damage, never falls, no health shown); `CombatScreen.only_action`
  ("throw") and `hero_acted` signal. `Companion.bleeding` shows an icon.
  `Supplies.torch_burns` false stops torches burning down.
- Bleeding feedback (#71): main.gd `_bleed_pulse()` (red edge flash + heartbeat,
  `audio/placeholder/heartbeat.wav`) and `_update_wound_dim()` (a vignette
  shader under the HUD); `screen_flashes` export disables the flash.
- Enemy intentions (#60): `CombatState.Intent`, `Foe.intent`, `plan(foe)`
  (call again after changing a foe from outside), `intent_text()`;
  `enemy_act()` carries out the shown intent, then plans the next one.
- Campsite (#40): `scripts/camp_state.gd` (day, `stash` as a Supplies,
  `recovering`, rest/treat/restock; `day_passed` re-seeds the cave in
  main.gd) and `scripts/camp_screen.gd` (`art/camp/cohesive-v5` terrain/tent/fire,
  independent site scenes/local lights + layout.json; one activity per site).
  CampState `site_presence` / `set_site_present()` controls availability;
  absent keys default present for older saves. New story starts use #80's
  `begin_arrivals()`: unloading merchant opens after the first post-tutorial
  expedition return; smith appears after the first camp rest. Since #238
  (2026-11-17) they're earned: the merchant after the first report, the
  nurse after the merchant's bitter-moss quest (`healing_moss`, floor 2;
  `Story.on_return`), the smith after a return from floor 2
  (`CampState.smith_after_floor`, `record_depth`); his iron seam is on
  floor 3. Older saves keep `ARRIVAL_DAY`; `CampScreen.guide_target()` points at the fire, then the
  mine path, on days 1–2; the Pack opens at camp; the smith's talk plays at
  his site. `tools/first_days_check.gd`.
  `Injury.recovery_days`.
  `tools/camp_check.gd` drives every place (args: desk|phone, screenshot dir).
  #286's cohesive exterior/earth pad and grounded hearth/figures retain the
  approved tent interior and service rules. Pack shares exploration's fixed
  top-right safe-area anchor; minimap is below it. #289 replaces only large
  stash gold pictures with `art/items/currency-v2/gold.png` (512px import).
  Sources/prompts/checks: `docs/camp-cohesion-and-currency.md`; native review:
  `build/local-camp-cohesion-v5/inspector.html`.
  Higher-resolution camp/items, shared seal, focused live interface cleanup and
  portrait animation handoff: `docs/visual-refinement.md` (#112/#120).
- Recruitment (#41): `scripts/recruits.gd` (roles, traits, names; `make(rng)`),
  CampState `candidates` / `hire` / `dismiss` / `leave_behind` / `rejoin`;
  Companion `guard_factor`, `toughness`, `strength`, `weakness`, `founder`.
  Placeholder portraits: `tools/art/build_recruit_silhouettes.py` (Pillow).
  `tools/recruit_check.gd` covers the fire, staying behind, a wipe and torches.
- Gold (#42): `Supplies.gold` (stash has its own); `SupplyItem.price` and
  effect TREASURE; `Equipment.price`; `EnemyType.purse`; `EventOutcome.gold`
  (RoomEvents `gold_found`); CampState buy/sell/buy_gear/buy_lantern,
  `MERCHANT_STOCK`, `SMITH_STOCK`, contracts (`post_contract`, `count_kill`,
  `collect_contract`), charity torches. `tools/gold_check.gd` covers it.
- Rows (#72): `Companion.row` / `reach` / `has_reach()`, `Equipment.reach`,
  `EnemyType.row` / `reach_back`; CombatState `can_hit`, `targets_for`,
  `foe_can_reach`, `hero_move`. `tools/rows_check.gd`; `tools/balance_sim.gd`.
- Saving (#45): `scripts/save_game.gd` (one slot; `pack_object`/`unpack_into`
  store resources by path and generated objects by script variables).
  main.gd `_save_now()` / `_restore()` / `_camp_loop()`; heroes are packed
  once in "people" and referenced by index. Runs with `--script` use
  `user://test_save.dat`. New runtime state must be added to both functions.
  `tools/save_check.gd`.
- Coin flip (#77): `scripts/coin_flip.gd` overlay, `await coin.flip(title,
  heads, tails, chance, note)`; EventChoice `coin_flip` (outcomes[0] heads,
  [1] tails); CombatState Intent.KILLING_BLOW, `prepare_killing_blow`,
  `killing_blow_odds`, `coin`; Companion.luck, PartyState.luck().
  `tools/coin_check.gd`.
- Goblin fortress (#44): `scripts/fortress.gd` (hall + gates on floor 4,
  `DungeonMap.marks`), `themes/fortress.tres`, main.gd `_apply_theme`,
  `_gate_fight`/`_break_gates`/`_queen_fight`/`_queen_defeated`,
  `_fight_kind`; CampState `gate_broken`/`queen_defeated`/`bounty_paid`;
  EnemyType tactics ARCHER/GUARD/QUEEN, `summons`, placeholder `tint` and
  `sprite_scale`; CombatState `foe_joined`, guard wall, rage.
  `tools/fortress_check.gd`. Since #257 (2026-11-11) the boss is the Goblin
  King (`data/enemies/goblin_king.tres`, 3D model only). His hall is fought
  on the overhead board when it's on (no Retreat, never loses the trail;
  `_field_lost`), else on the dark stage. On the board he starts before his
  throne (`FortressDressing.king_cell`, main `_throne_spots`), guards in
  front, lit and framed by the camera, and walks up to swing; internal names stay "queen" (`QUEEN`, `queen_defeated`,
  `queen_claim`, Tactic.QUEEN, Intent.CLEAVER) so saves keep working, and
  `goblin_queen.tres` stays for old saves. His rules are still the Queen's.
- Scouts' refuge (2026-11-01): `scripts/refuge.gd` places a rest spot ('R')
  with `data/events/refuge_scouts.tres` (campfire prop) beside floor 3's stairs
  down; `DungeonMap.marks["refuge"]`. EventOutcome `recover` heals everyone
  to full with `rest`. An underground camp: never call `Progression.reset`.
  `tools/refuge_check.gd`; the bot's `BOT_NO_REFUGE=1` leaves it out.
- Playtest fixes (2026-11-03, #230/#226): visible quests' package sites are
  `map.marks["quests"]` (amber cairn once seen, until done; once-only site
  tips); cleared blockages are `marks["cleared"]` (no torn web). Elites
  only come from kinds already beaten (`CombatState.beaten`).
- Magic (#170, 2026-11-02): `scripts/spells.gd` (prayers: Mend, Holy light,
  Bind, Watchful eye; CASTS per trip, refilled in `Progression.reset`;
  miscasts when Shaken/Panicking). Companion `spells` (from tomes, kept) and
  `casts`; SupplyItem effects TOME (`spell`) and CANDLE; `Supplies.glow_left`
  (`kindle`), `PartyState.watch_left`, `Minimap.sensed`; CombatState
  `hero_cast`/`is_bound`; Cast in map fights and the Pack's Status tab.
  `tools/magic_check.gd`. Art: #216.
- Gear by area (owner, 2026-11-29): `data/equipment/bases.json` "areas" gives
  each area its region, signature pieces (a quarter of finds) and exclusions;
  `GearModel.region_for`/`random_find(..., area)`. New bases: rootwood maul,
  spore veil (`Boon.spore_sickness`), jailer's cudgel, sluice hammer, the
  Headsman's axe (lair trophy, `Areas.LAIRS[..]["trophy"]`). Proposal and as-built:
  `docs/equipment-areas-proposal.md`; `tools/area_gear_check.gd`,
  `tools/balance/area_probe.py`.
- Identification (#223, 2026-11-03): Equipment `identified`; GearModel
  `conceal` (found pieces with modifiers: GearGen.drop, lair prizes),
  `known` (what shows: no modifiers or curse; numbers, cards, resale) and
  `identify`. Smith: CampState `identify`/`IDENTIFY_PRICE`, SmithScreen
  Identify menu. Touchstone (SupplyItem effect IDENTIFY; PartyState
  `touchstone`, `unidentified`) and the Discern prayer. `tools/identify_check.gd`.
- Bodies after a wipe (#180, 2026-11-18): only main heroes wake at camp;
  others lie on their floor (`CampState.lost_bodies`, `carried`, `pick_up`,
  `bring_home`, `drop_carried`; main.gd `_leave_the_bodies`, `_place_bodies`,
  `_pick_up_body`, map `marks["bodies"]`). Named companions roll two
  strengths; `Equipment.named_for` is named-only gear. `tools/lost_bodies_check.gd`.
- Floor puzzles (#275, 2026-11-21): `scripts/puzzles.gd` (place/solve;
  one-way doors, lever gates with nests from floor 3, keys; floors 1-4),
  `scripts/puzzle_props.gd` (looks), main `_work_puzzle`, `map.marks["puzzles"]`.
  Every floor is proved solvable from both staircases; `tools/puzzles_check.gd`.
  `ensure` kinds (the Jail's key) get a 3x2 cell cut from solid rock
  (`_carved_room`) when no dead end fits; `tools/jail_key_check.gd`.
- Named elite packs (#277, 2026-11-22): `scripts/elites.gd` (PACKS, pick,
  empower, glow), main `_choose_elite`/`_spawn_elite`/`_patrol`/`_elite_won`,
  `map.marks["elite"]`, `_fight_kind == "elite"`; random elites are off
  (`CombatState.RANDOM_ELITES`). `tools/named_elites_check.gd`.
- Chest tiers (2026-11-22): `scripts/chest_tiers.gd` (common/silver/gold,
  `map.marks["chest_tiers"]`, LOOT, art `art/props/chests-v1/<tier>.tscn`
  when ChatGPT's lands), main `_open_tiered`/`_drop_chest`. Silver behind
  puzzles and in lairs; gold for named elites and the King. `tools/chest_tiers_check.gd`.
  Real common chests are `data/events/chest_common.tres` (ChatGPT's art); the
  old containers (pack, tool rack, workings, cache, stash, strongbox) keep their
  own loot families below a chest (`ChestTiers.CONTAINERS`, never gear).
- Area network (2026-11-26, #300): `scripts/areas.gd` (AREAS graph, depth tier,
  main/side exits, safe Rest Area, boss lairs), main `_area`/`_go_to_area`/
  `_exit_destination`/`_exit_to`; `_floors` keys are old floor numbers on the
  main path, ids elsewhere. Boss thresholds `_threshold`. Damp Caves water
  (`Galleries.flood(...,2)`, `puddles`) and creatures (pale newt, blind crawler,
  leech swarm, the Drowned Mother); `CampState.rest_secured`; Sapper =
  `PartyState.sapper()` (disarms on a 90% coin flip, jams set traps, rubble;
  Scouts spot traps; haggling is Rook's Haggler trait, `CampState.has_haggler`); tent Records.
  `tools/area_network_check.gd`, `tools/damp_and_rest_check.gd`.
- Formations (#305, 2026-11-26): `scripts/formations.gd` (of/current/
  describe; pure/pair/mixed), `Companion.set_out`, PartyState
  `set_out_formation`/`formation`/`formation_guard`/`maps_rooms`/`pathfinders`/
  `tunnel_crew`/`formation_finds` (calm and oil through steady_members/oil_rate);
  main `_note_formation`, `_map_room`; shown at the fire and preparation.
  `tools/formations_check.gd`. DESIGN.md "Formations and formation gates".
  Challenge families (#305): `scripts/challenges.gd` AREAS (leans, hint,
  content/blocked/closed/puzzles/lights/spores/wander) feeds
  `FloorGenerator.generate(..., area)` (same walls and dice), Puzzles chances,
  `WallLights.place(share)`, `Wanderers.arrive_on(pace)`; `PartyState.area`
  (spores via steady_members), Scout wading `wade_share`; arrival card and
  side-exit prompt use the hint; `CampState.areas_seen` feeds "Suits:" at the
  fire/preparation. `tools/challenges_check.gd`.
  Scout gate (2026-12-01): GATES "climb" (cavern, pure:Scout; `home`: climb
  home once open; `cache`: a tier's loot once via Main `_open_tiered`).
  `tools/scout_climb_check.gd`.
  Formation gates (#305): `scripts/gates.gd` GATES (formation, area, wording,
  time; bridge in "reservoir" for now, portal unplaced), `Gates.place` (main,
  before wall lights; `marks["formation_gates"]` cell -> id, solid),
  `build_prop`/`approach`; main `_notice_gate`/`_work_gate`/`_open_gate`;
  CampState `gates_seen`/`gates_open`; fire "Can open:". `tools/gates_check.gd`.
  Buried City (2026-11-26): Areas "city" (depth 7, parent reservoir,
  `gate: bridge`), `scripts/city_generator.gd` (streets/houses, via
  `_make_layout`), CITY_THEME (`themes/buried-city.tres`: #139's
  buried-city walls/floor/ceiling, stone doors/steps/sounds;
  `scripts/city_dressing.gd`: cave-v2 reliefs/lamp niches/inscription bands,
  denser along streets, plus 3D rubble/bones), ENCOUNTER_GROUPS["city"], Wanderers 7;
  `Gates.leads`/`landing` (cross from `_work_gate`; `_exit_to` lands beside
  the bridge). `tools/city_check.gd`. Its creatures (2026-11-27):
  `data/enemies/choir_of_one.tres` (new Tactic CHOIR, Intent KEEN:
  `KEEN_STRAIN` to every hero, then a back-row cut), `unfolding.tres`
  (CURLER, reach_back), `hollow_interval.tres` (DRAINER), plus the Marrow
  Shepherd; main CHOIR/UNFOLDING/HOLLOW/SHEPHERD, ENCOUNTER_GROUPS["city"].
  Stand-in models (lamp-eater, rock beetle, breach hound) until ChatGPT's;
  brief in `docs/area-production-briefs.md` section 13.
  `tools/city_creatures_check.gd`.
- Damp Caves art live (2026-11-26, PR #303 merged): `themes/damp-caves.tres`
  (Areas theme "damp": limestone/silt/ceiling, wet steps/bump/ambience, root
  curtain and siltfall passages, water-cut shaft); `Areas.EXIT_ART`/
  `RETURN_ART` + main `_mark_way_art` (`marks["descent_art"]`/`["ascent_art"]`,
  LevelBuilder uses them) for the Cavern shaft/rope and Hollows crawl; newt,
  crawler, leeches use `art/enemies/damp-creatures-v1`, the Drowned Mother is
  `Elites.LEADER_MODELS["drowned"]`; `Sounds.creature` newt/crawler/leeches/
  mother. `tools/damp_art_check.gd`. Second pass (2026-11-27):
  `scripts/damp_dressing.gd` (theme dresser; Hollows exit room alone gets
  exit-mushrooms/mold), base `Dressing.MODELS` maps the Mines' last flat pieces
  to the dry `mine-*` 3D counterparts; `Landmarks.place(..., area)` gives the
  Damp Caves only their own composed scenes (`room3` 3x3 against a whole wall,
  or a drift; `_far_wall`) plus the wet lost cache; five events
  `data/events/damp_*.tres` (RoomEvent `areas`, `needs_wall`; satchel, pearls,
  seep, slick ledge with `marks["floor_cut"]` and `_ledge_state`, blind fish);
  main `DAMP_PROPS` swaps the goblin stash/dead lamp to wet props there.
  `tools/damp_sites_check.gd`. Three Knocks uses the 3D fall; `_empty_prop`
  shows it dug away only once the `three_knocks` flag `miner_at_camp` is set
  (dug out by the party, or by the crew after a return), never just resolved.
  Fungal Hollows all 3D (2026-11-28): `Dressing.MODELS_BY_PATH` maps the
  fungal dresser's last flat pieces (moss curtain plain/lit, cracks-rubble,
  puddle, gravel) to damp-dressing-v1; `fungal_dressing.gd` puts a 3D
  `drip.tscn` (fall_distance = wall height - 0.04) by flowstone instead of the
  flat drip. `tools/hollows_art_check.gd`. #304 "Glow and toll" (2026-11-28):
  `scripts/hollows.gd` (glowing rooms `marks["glow_pockets"]`, Main
  `_update_lantern` -> borrowed light + `PartyState.in_glow` burns no oil;
  `fungal_dressing._dress_glow` light + caps; spore sickness `Companion.spore_sick`
  ticked in PartyState, cured by antidote/rest/Mend, hides health while it lasts
  (`Companion.health_hidden`/`health_shown`: card "?" and murky bar, Pack,
  threshold, camp); `EventOutcome.sickness`;
  `hollows_calming_caps.tres`, `trap_puffball.tres`, props `art/props/hollows-v1`;
  Challenges `calm` replaces `spores`). `tools/hollows_check.gd`.
  Hollows creatures live (#320, 2026-11-30): `data/enemies/shelfbound`,
  `fallen_explorer`, `root_brute`, `hollow_sentinel`, `flower_knight` with
  `art/enemies/hollows-grove-v1` models and cries. Tactics RISER (downed at 1
  health once, `Intent.RISE` next turn to 40%; blunt/fire kill for good),
  SPORER (struck up close, 34%: `SPORE_SICKNESS`), BRUTE, SENTINEL (SWEEP the
  front row, BRACE every third turn), KNIGHT (shield after the first blow,
  THRUST at the back row, BLOOM once at half: everyone spore sick). Enum
  values appended (saves store numbers). Grove: `LAIRS["heartrot"]` keeps its
  id, boss is the Knight; `"groups": "hollows"`, `"wall_height": 3.2`
  (Main `_wall_height()`). Fairy lights in `mine_life.gd`; rooted remains in
  `fungal_dressing._dress_remains`; `FoeView.model_pose` tries "wind_up"
  spellings and `MODEL_ALIASES`. `tools/hollows_creatures_check.gd`.
- The Sealed Temple (2026-12-02): Quests "temple_way" (flags `TEMPLE_FINDS`
  preservation/boundary/routing, then portal_open), started on first City arrival
  (main `_go_to_area`). Areas undercroft/keepers_watch/infirmary/temple are City side
  exits (themes "undercroft"/"keep"/"infirmary"/"temple" borrow Jail/Cavern/City looks
  in `_apply_theme`); temple is lair "warden", sealed until `_temple_unsealed()`.
  `QuestPackage.area` places a package only in that area (`Packages.active(camp,
  depth, area, main)`): undercroft_ledgers, keepers_controls, infirmary_routing.
  GATES["portal"] area "temple"; `_open_gate` resolves the quest. EnemyType Tactic
  VAMPIRE (court_thrall, blood_noble, pale_warden; ENCOUNTER_GROUPS["undercroft"]).
  `CampState.acolyte_wanted` keeps an Acolyte by the fire. `tools/city_temple_check.gd`.
  Blood (owner, 2026-12-02): vampires target bleeding heroes past guards
  (`Companion.smells_of_blood`, gravewax hides it), bite harder (`BLOOD_FRENZY_DAMAGE`)
  and leave a bleed; in the Undercroft an open wound stirs wanderers (main
  `_smelt_blood`). Undercroft: `Spikes.MOST_IN`, Challenges "undercroft" (traps),
  `EventOutcome.bleed`, traps `trap_undercroft_wire`/`_slots`.
  ChatGPT art request: `docs/ruined-city-and-past-art-brief.md` (#352).
- The past city, first slice (2026-12-02, `docs/past-city-crossing-design.md`): the
  portal `leads` to area `past` (safe Square; its stair up opens the city map,
  `scripts/past_city_screen.gd`), missions `past_cellars` (errand `past_errand`,
  package `past_delivery`) and `past_ward` (patrol); `scripts/past_city.gd` and
  `CampState.past`; Main `_past_arrival`/`_open_past_map`/`_past_site`; a wipe in the
  past calls `_carried_out` (owner's rule B) instead of ending the expedition.
  Challenges `rooms` caps a floor's rooms. `tools/past_city_check.gd`.
- Shoves and spikes (2026-12-01): `EnemyType.shoves` (brutes, Executioner),
  `CombatState.Intent.SHOVE`/`_shove` (marked tile; `outcome["shove"]` = direction,
  Main `_shove_party`: back a cell keeping facing, or slam into rock/spikes);
  `scripts/spikes.gd` (`marks["spikes"]` {cell: [dirs]}, fortress/jail/execution;
  Main `_spiked`, bump in `_on_party_bumped_wall`). Bleeding: Companion
  `bleed_left`/`waxed`/`start_bleeding`/`stop_bleeding` (ticks in advance_time;
  dressing, Mend, rest stop it). Items: SupplyItem ANCHOR/ECHO/WAX (14–16;
  `PartyState.anchored`, `CombatState.hero_throw_echo`/`steadfast`, Main
  `_echo_ahead`), prayer `sin_eating` (`Spells.sin_bearer`/`sin_eat`).
  `tools/push_and_items_check.gd`.
  Executioner fight (owner playtest, 2026-12-02): `EnemyType.windups`,
  `CombatState.WINDUPS` (step left/right/back or Brace; `Foe.extra_marks`,
  `marks()`, sweeps hit his own: `_cleave`), walking into a foe shoves it
  (`unit_shove(dir)`, `CombatScreen.field_shove`, `Intent.PINNED`, `spiked`),
  lair arena only (Main `_arena_fight`/`_field_hold`), sidesteps `step_left`/
  `step_right` (Q/E, pad). `tools/execution_fight_check.gd`;
  `docs/jail-and-execution-direction.md`.
- Safeguards (#188, 2026-12-01): `docs/safeguards-audit.md`. A retreat keeps
  only the starting group's survivors (`CombatState.base_types`/`survivors`,
  Main `_after_retreat`; set fights/lairs/elites/opening excluded); wanderers'
  purses ×0.34 (`Main.WANDER_PURSE`); chest gold doubled (`ChestTiers.LOOT`).
  `tools/safeguards_check.gd`.
- Rest Area camp (#189, 2026-12-01): CampState `rest_camp` (BARE/FUNDED/
  ESTABLISHED), `fund_rest_camp`, `builders` (escort dicts, saved),
  `set_out_builders`/`builders_after_fight`/`builders_arrived`/`builders_home`,
  `rehire_builders`; `route_open(3)` needs it established. Bare fire is
  `Refuge.BARE` (`data/events/refuge_bare.tres`); Overlook "mine" offers the
  way home. `CombatState.escort`/`_hit_escort`; `PartyState.rested` heals
  them; Main `_refresh_escort`/`_builders_after_fight`. Garran's Routes tab
  funds/rehires. `tools/rest_camp_check.gd`.
- Quest sites (2026-11-24): `marks["sites"]` (every package's Rect2i),
  `DungeonMap.in_story_site()` keeps other placements out; `_missing_quest_site`
  checks the package events too and `_restore` rebuilds a floor missing one;
  F3 shows "Quest sites: ... OK/MISSING". `tools/quest_sites_check.gd`.
- Wall lights (2026-11-23/24): `scripts/wall_lights.gd` (used by walking into
  their wall, `_on_party_bumped_wall`; spare torches lean at the wall's foot;
  decorative lanterns are broken, `Dressing.break_lantern`; old lanterns lit
  for `BURN`, whose light counts as the party's:
  `Party.borrowed_light`, `PartyState.near_light`), main `_add_wall_lights`/
  `_wall_light`, `map.marks["wall_lights"]`. Dripping halls' clear pool:
  `_stock_dripping_hall`. Quest sites: amber disc + corner-map edge pointer.
  `tools/playtest_nov23b_check.gd`. Rows change on the go by tapping a
  card's front/back tag (`PartyCard.row_tapped`, main `_swap_row`). Monster
  spawns have no map mark.
- Quartermaster's issue (2026-11-22): `CampState.ISSUE`/`issue_level`; returns
  top the pack up to it (`top_up_torches`), raised on the mine path for gold
  and mine materials. `tools/quartermaster_check.gd`. Floors are 35x35 with
  smaller rooms. Out of light: glow to the next square only; the map shows
  only the explored room/hallway you're in and the way-up room
  (`Minimap.dark`/`dark_cells`, `DungeonMap.area_around`); dark steps map only
  the square stood on. `tools/darkness_check.gd`. Panic bolt 8% a step; calming relief
  (`change_strain(x, true)`) always ends panic.
  Music `PLACE_VOLUME` (camp/cave 0.85; underground swells to 1.1 in the dark,
  `Music.dark`). Ways down glow (`LevelBuilder._add_descent_glow`). Chest:
  double-click takes, Take all between the packs, "Put back".
  Traps passed by (`EventChoice.bypass`) stay set (`marks["set_traps"]`).
  The king's lost cache always holds a buried cache (`_stock_lost_cache`). No party arrow in the dark. HUD Torch
  button (`scripts/torch_button.gd`, = `_quick_torch`/T). Containers offer
  finds in the chest screen (`RoomEvents.hold_loot`, `_offer_finds`).
  Preparation has Back to camp (`decided` signal). Opening knife drop is
  guided (`scripts/spotlight.gd`, `PackScreen.guide_target`).
- Settings (#52): `scripts/settings.gd` (static values, `apply()`, audio
  buses Master/Music/Effects; test runs use test_settings.cfg) and
  `scripts/settings_screen.gd`. New sound players should set `bus`.
  Quest log and Settings share `scripts/field_menu.gd` (#165): responsive frame,
  persistent header/Close, safe areas, modal focus and Escape handling.
  `docs/journal-and-settings.md` covers journal list/paper details, compact
  navigation, immediate preferences, credits and actual caller checks.
  Preserve `open(camp)` / `open()` / `closed`; callers use `set_safe_area()`.
- Main heroes (#83): `Companion.main_hero`, `is_unconscious()`,
  `is_with_party()`. Secured route (#79): CampState `floor2_reached`,
  `route_open()`, `buy_route()`; CampScreen `cave_chosen(start_depth)`.
  Room props (#46): `RoomEvent.prop`, main.gd `_add_room_props()`.
  Dedicated snare/dart/bell pairs and dead-lamp store (#158/#159) are connected:
  `docs/traps-and-dead-lamps.md`. Optional prop-local `mount_in_cell()` anchors
  separate dart ports to actual rock and keeps traps inside their cells.
  `tools/batch_check.gd`.
- Conversations (#122/#228): `scripts/conversation_screen.gd` plays
  `data/conversations/*.tres`: speaker right of centre, their bubble top-left,
  narration pages as a plain caption, your hero's bubble at the bottom (kept,
  greyed, while they answer). Replies: short `label`, spoken `said`/`said_by`
  (per hero name), `accepts` marks taking a quest. `tools/conversation_check.gd`.
- Starting heroes (#95): `scripts/hero_select.gd` (HEROES list),
  `data/companions/{mara,corin,alwen}.tres`, Companion `trait_id`,
  `trait_name`, `trait_text`, `backstory`, `pronouns`; SaveGame
  `new_game_hero`; PartyState `has_trait`, `field_bind`.
- Stats, levels, XP (#47): `scripts/progression.gd` (thresholds, floor
  limits, talents, advance/auto_advance); Companion `uses_stats`, stat_str/
  dex/vit/res, aim_base, speed_base, hp_bonus, damage_max_mod, level, xp,
  talents, `refresh_stats()`, `damage_reduction()`, `effective_initiative()`;
  CampState `xp_left`, `best_level`, `advance()`; main.gd `_award_fight_xp`,
  `_grant_xp`. EnemyType `threat`. Armour (#93): Equipment `slot`, `armour`,
  `initiative_penalty`, `force`, `light`; Companion `body`.
  `tools/progression_check.gd`.
- `scripts/chest_screen.gd` + `scripts/merchant_screen.gd` share
  `scripts/kit_exchange.gd`: canvas loot/stock left, physical backpack right,
  pinned inspection and explicit Take/Leave/Buy/Sell. Chest drag and Take All,
  real capacity/overflow, current merchant stock/prices, unloading and charity
  remain. Escape clears inspection, then closes. Handoff and review:
  `docs/loot-and-merchant-kit.md` (#155). `took`/`closed` remain the chest API.
- `scripts/pack_screen.gd` + `scripts/kit_bag.gd` – live combined Field kit:
  portrait rail far left, Equipment/Status beside it, larger shared backpack right.
  Hover/tap item cards contain descriptions and contextual actions below; long
  text scrolls. Drag medicine/gear to portraits or the selected hero area; gear
  also fits its matching slot and returns to the bag. Optional PartyState
  recipient targets single-hero medicine; omitted retains automatic targeting.
  Food/light stay shared. Gear/curses, costs, stacks/capacity/pages remain model
  controlled. Open with backpack or I/B. Current handoff/checks:
  `docs/contextual-field-kit.md` (#191); earlier `docs/combined-kit-live.md`.
  `KitBag.pocket_focus` is Pack-only; preserve the default trade framing.
- `scripts/battle_stage.gd` – authored combat mist surge and low drifting bank
  (#129), viewport-fitted camera quad and static/plain fade when effects are off.
  Preserved source/prompt, exporter and real-renderer review: `docs/combat-fog.md`.
- `audio/placeholder/` – generated placeholder sounds (see its README for
  licence); rebuilt by `tools/make_placeholder_audio.py`.
- `scripts/sounds.gd` + `audio/dark-v1/` – thirty finished CC0-derived effects
  and ambience layers (#96/#99), exact source credits/processing in its catalogue
  and CREDITS.md. Hits/misses/coins use an independent presentation RNG; one-shots
  free themselves. Camp owns its visibility-bound ambience; Main swaps a distant
  drum bed on floor 3 and restarts cave ambience after camp. Separate stems/torch
  loop are available. Review and integration: `docs/elves-and-sound-art.md`.
  Current music/softened footsteps remain; broader #54 stays open.
  #167/#54 adds four wanderer warnings, three wading steps, sluice/drain,
  Galleries ambience and the original72s deeper-cave score candidate, with live
  hooks and independent Music/Effects controls: `docs/galleries-sound-and-music.md`.
  Review `art/concepts/galleries-audio-v1/inspector.html`; existing music/foley
  remain. The new score awaits owner listening review.
  #217's 46 field sounds (`audio/field-v1`, ChatGPT; credits in its CREDITS.md)
  are live (2026-11-03): the four themes use the soft stone steps, their own
  beds (place bed now always on Effects), wall bump and web/stone-door
  passages; `Sounds` keys for prayers (`Sounds.prayer`), creature cries
  (`Sounds.creature` family + _hurt/_death, one per blow), Pack items
  (`Sounds.for_item`), brews, traps (`EventScreen._trap_sound`), stairs,
  level-ups, map notice/heavy-blow and the smith's temper.
  `tools/field_sound_check.gd`. Owner listening/mix review remains.
- `scripts/dungeon_map.gd` – grid data (`is_wall`), cell contents
  (`Content` enum, `content_at`, `enter`), and explored cells. Layout text
  uses ',' for room floor and '.' for corridor floor (rooms are found from
  ','; a fight fills its room via `encounter_zones`), and letters for
  contents: E encounter, C chest, T trap, O strange object,
  R rest spot, > way down, < way up (also the start if there's no S), plus
  D closed passage and B blocked passage (`Door` enum). Contents trigger once, except
  stairs (`REPEATABLE`).
- `scripts/floor_generator.gd` – seeded room-and-corridor floor generator.
  Set `floor_seed` on the Main node to replay a floor (the seed is printed at
  startup); `use_debug_layout` switches to the hand-drawn map.
- `scripts/minimap.gd` – draws the map: explored cells, passages, discovered
  contents, and the party arrow. Corner mode follows the party and emits
  `pressed` when tapped; `full_view` draws the whole explored floor scaled
  to fit (used by the full-screen map in main.gd, opened by tapping the
  minimap or pressing M/Tab, closed by tapping anywhere, M/Tab or Escape).
- `*.uid` files are generated by Godot; commit them alongside their scripts.

## Task tracking

Work is tracked as GitHub Issues: https://github.com/jonathanvarro/Depths/issues
Board (Todo / In Progress / Done): https://github.com/users/jonathanvarro/projects/2

- Milestones set the order: 1 · Explorable dungeon → 2 · Party and combat →
  3 · First playable expedition → 4 · Camp and campaign loop → 5 · Depth and
  polish → 6 · Later. Finish a milestone before starting the next unless the
  owner says otherwise.
- Labels: `exploration`, `party`, `combat`, `ui`, `platform`, `camp`, `art`
  (needs art, usually ChatGPT), `audio`, and `decision needed` (ask the
  owner; don't decide for them).
- When working on an issue, mention it in commit messages (e.g. `Refs #3`, or
  `Closes #3` when every "Done when" box is met).
- Move an issue to In Progress on the board when starting it and Done when
  closed (closing with `Closes #N` moves it automatically).
- New work that comes up goes in a new issue, not into an unrelated one.

## How we work

Multiple AI assistants (Claude and ChatGPT) work on this repo, one at a time,
with the owner handing off between them. They cannot see each other's
conversations, so this repo is the only shared memory.

1. **Read first.** Before changing anything, read this file and `NOTES.md`.
   `NOTES.md` is where Claude and ChatGPT coordinate: its newest entries say
   what the last assistant did, what's next and what to watch out for.
   Decisions agreed with the owner go in the GitHub issue as well, so they
   aren't lost in a chat the other assistant can't see. For 3D models or
   animation, also read `docs/animation-library.md` and keep it current.
2. **One assistant at a time.** Don't assume the working tree is untouched
   since the last session — check `git status` and `git log` first.
3. **Small, focused changes.** Do the task asked; don't refactor unrelated code.
4. **Automatically commit and push completed tasks.** After completing a
   requested task, run appropriate checks, then automatically commit and push
   your own changes. Leave unrelated changes untouched. Stop and explain if
   checks fail, ownership of changes is unclear, or pushing requires resolving
   conflicts. Never force-push.
5. **Leave a handoff note.** At the end of a task, add an entry to the top of
   `NOTES.md` (see the format there).
6. **Keep checks out of the owner's way (2026-11-09).** Automated tests must
   not steal focus, minimize active apps or open previews over the owner's
   work. Use headless Godot for imports and checks that do not need rendered
   images. For Windows GPU captures, use `tools/testing/background_godot.py`
   to run on an isolated desktop that is never displayed; see
   `docs/background-asset-checks.md`. Hiding a launcher console alone is not
   enough. Never fall back to the active desktop if isolation fails, and do
   not use fullscreen, always-on-top or forced-focus calls in checks. Open
   interactive previews on the visible desktop only when the owner requests
   them. Normal game/editor operation is unchanged.

## Conventions

<!-- TODO: Add code style, naming rules, things to avoid, etc. -->
- Owner is learning GitHub and programming: explain non-obvious changes in
  plain language.
