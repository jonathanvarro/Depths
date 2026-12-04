# Handoff Notes

Newest entry at the top. Each assistant adds one at the end of a task.

Format:

```
## 2026-12-03 – Claude (merged ChatGPT's open PRs and source deliveries)
- Did: committed the uncommitted Trapper/Brute/Gate Captain/King/King v2/Skarn/small spider sources (5e47b17b), then merged PRs #347, #349, #351, #353, #354 and #355 into main. Conflicts were only in AGENTS.md/NOTES.md/art/README.md (both sides kept), `tools/art_library/registry.json` (merged by entry id) and the generated art catalogue (rebuilt; 10 catalogue tests pass). Headless import, batch_check and models_3d_check pass.
- Watch out: #347 adds a second, unbound set of blood materials in `art/textures/execution-blood-v1` beside the live stained tiles; pick one when the arena is composed. Small-spider and donor-reveal edits in progress in the working copy were left alone.

## YYYY-MM-DD – <who: Claude / ChatGPT / owner>
- Did: what changed
- Next: what should happen next
- Watch out: anything broken, unfinished, or surprising
```

---

## 2026-12-03 – Claude (parking: past city state and ChatGPT art list, #305/#352)
- Parking note (owner is out of usage). Past city state:
  - Built: crossing, chapter 1 (errand), chapter 2 (H03, H04), chapter 3's H05–H06 (donor reveal). Gifts, one-attempt missions, rule B. Check: `tools/past_city_check.gd`.
  - Designed, not built: H07 `docs/past-city-the-limit.md`, waiting on five owner decisions (pulse text-only, Keeper name/ancestry, the three choices, harsh abandon, the "connections" count).
  - Endings outline: `docs/story-endings-outline.md`.
- Open names: Father [name] (the game says "the clinic's people") and the Keeper.
- ChatGPT art list: `docs/past-city-art-laundry-list.md` (people P1–P7, props R1–R6, map states M2–M3), GitHub issue #357.
- Not playtested by hand: chapters 2–3. A save made on the Square doesn't reopen the city map on load (walk into the archway).

## 2026-12-03 – Claude (H07 "The limit" designed, #305/#122)
- Did: the owner asked to "Design H07". `docs/past-city-the-limit.md` (proposal, nothing built):
  - The pulse: connected basins go cold and warm together; gifted heroes feel it (text only, no penalty).
  - The Keeper (name open) asks for help. Mission `past_watch`: the boundary instrument (connections, not donors, wake the god) and the Keepers' own renewal chamber.
  - Choice: cut a connection / move the patients / make the Keepers give up their chamber. Abandoned or beaten: the Keepers cut a site themselves, harshly.
  - A second count, connections (awakening), kept separate from renewals (donors); faction standings in words. Chapter 4 (siege) starts after it.
  - Five decisions for the owner at the end. The Keeper's ancestry is left open (the story doc now separates the dark-elf founders from the Keepers).
- Next: owner's decisions, then build.
- Watch out: other sessions' uncommitted files were left out.

## 2026-12-03 – Claude (donor reveal built, H05–H06, #305/#122)
- Did: built `docs/past-city-donor-reveal.md` with the owner's approval (section "Built" there).
  - H05 "Behind the Sanctuary" (area `past_rear_wing`, package `past_rolls`): Decimus on the rolls, the coerced donor (Brennus if rescued in H03, else Gaius), the ledger counting the party's own renewals, a blood-starved noble. Choices: free (Court hostile), expose (the clinic's people), buy release (100 gold), promise the breach.
  - H06: once H05 resolves (any outcome), the attendant says her piece; the Sanctuary offers amplified renewal (cost written on it) or the Keepers' small flow (half health, free).
- Checks: `tools/past_city_check.gd` 81 passes; full suite (see the commit).
- Next: owner playtest; then H07 (the limit) and chapter 4. Father [name] still needs a name (the game says "the clinic's people").
- Watch out: `past["court"]` and the renewal count are recorded but not used yet (H08/H09, Decimus's fate). Other sessions' uncommitted rat-remake files were left out.

## 2026-12-03 – ChatGPT (small tutorial spider sources, #356)
- Did: recorded Skarn approval; original high-front/underside/side spider paintings. Corrected initial side angle and retained trial. Exact built-in prompts/original hashes in `art/source/creature-remake-v1/small-spider`; review `art/concepts/small-spider-remake-v1/inspector.html`. 12 source checks pass; spider brief includes side coverage.
- Next: owner approval, then Claude octopod conversion, painted leg reconstruction, three-view shape/colour and planted-tip/play checks. `docs/small-spider-remake-source.md`.
- Watch out: eight walking legs plus short mouthparts, not ten walking limbs. Side leg overlap needs authored paths; dimensions differ. No models/live rules changed; concurrent work untouched.

## 2026-12-03 – Claude (Goblin Guard and Drummer converted, base goblin rebuilt, #356)
- Did: converted the Guard and the Drummer from all their approved paintings and put them in the game (`goblin_guard.tres`, `goblin_drummer.tres`). Rebuilt the base goblin with surface weights. See `docs/creatures-v2-pipeline.md`, "Goblin Guard and Goblin Drummer: converted".
  - Guard: seed 5 (front 93.4%, back 90.1%, side 94.3%), 4,246 triangles; shield 0.50 m, cudgel 0.55 m.
  - Drummer: seed 2024 (92.4/89.0/90.3), 4,249 triangles; drum 0.40 m, two 0.38 m beaters from one painting.
  - `check.gd` 44 each; the base goblin 41. animation_smooth, clip_reset, enemy_models, framing, fortress, monsters, map_fights, encounter_save, named_elites and rows pass.
  - Lathe parts now take a tilted painting (`tilt_px`, `y`, `max_hw`): the drum was painted from above.
  - `families/biped.py`: brace turns the wrist so the shield faces forward; drum raises the hands to the skin and rolls the wrists so the beaters strike it.
- Next: owner look and play. Trapper, Brute, Gate Captain, King and Skarn sources are arriving from ChatGPT; convert each once approved.
- Watch out: the briefs give no prop sizes, so I chose them (recorded in each spec's `_px_per_m`). The drummer's forearms crumple a little when raised. ChatGPT's newer source files and their AGENTS/NOTES blocks are left out of this commit.

## 2026-12-03 – ChatGPT (Skarn sources, #356)
- Did: recorded King clothing-v2 set approval; painted Skarn empty-handed front/back/side and separate heavy cleaver. Exact built-in prompts and unchanged PNG/output/reference hashes in `art/source/creature-remake-v1/skarn`. Review `art/concepts/skarn-remake-v1/inspector.html`; 16 source checks pass.
- Next: owner approval, then Claude conversion/rig/weapon fitting, three-view shape and heavy/wind-up/recover/play checks. `docs/skarn-remake-source.md`.
- Watch out: right spiked shoulder stays right; front cloth/teeth not duplicated onto rear. Tight complete margins; side torso turn needs alignment. No live/model changes; concurrent work untouched.

## 2026-12-03 – ChatGPT (King clothing revision, #356)
- Did: revised King front/back/side with broad oxblood mantle, long tabard and iron clasp. Retained original bodies unchanged; reused original staff directly. Exact built-in prompts and original PNG/output/reference hashes in `art/source/creature-remake-v1/goblin-king-v2`; review `art/concepts/goblin-king-remake-v2/inspector.html`. 12 new body + 4 reused-staff source checks pass.
- Next: owner visual approval, then Claude models mantle/tabard silhouette and checks actual dim-light gameplay. `docs/goblin-king-clothing-v2-source.md`.
- Watch out: source edges tight but complete; align side pose/dimensions and one coherent circlet break across views. No live/model changes; concurrent work untouched.

## 2026-12-03 – ChatGPT (Goblin King sources, #356)
- Did: original empty-handed King front/back/side and separate horned-skull staff. Exact built-in prompts and unchanged PNG/output/reference hashes in `art/source/creature-remake-v1/goblin-king`. Review `art/concepts/goblin-king-remake-v1/inspector.html`; 16 source checks pass.
- Next: owner approval, then Claude conversion/rig/staff fitting, three-view shape and plant/play checks. `docs/goblin-king-remake-source.md`.
- Watch out: front/staff margins very tight but uncropped; side dimensions differ and torso turns slightly. Align views, preserve hunch, author skull/horn depth and floor contact. No live/model changes; concurrent work untouched.

## 2026-12-03 – Claude (no second face from the side painting, #356)
- Did: the owner saw a second, partial face beside the archer's face from three-quarters. Each triangle chose front or side painting on its own, so the side painting's profile eye and mouth landed on the cheek and hood. The archer and the base goblin are rebuilt with new atlas options: `normal_radius`, `prefer`, `face`, `occlusion_below` and `smooth`. See `docs/creatures-v2-pipeline.md`, "No second face from the side painting".
  - Same shapes and match scores; `check.gd` 44 / 41; animation_smooth, clip_reset, enemy_models, framing and fortress pass.
  - The Executioner is byte-identical; the biped sides+occlusion testbed passes.
- Next: owner look. Every new goblin gets these options from `templates/goblin.json`.
- Watch out: the far sides of the face (turned 65°+) still use the side painting. If a profile feature shows there, raise `face.prefer.front`.

## 2026-12-03 – Claude (donor reveal designed, H05–H06, #305/#122)
- Did: the owner asked to "Design H05–H06". `docs/past-city-donor-reveal.md` (proposal, nothing built):
  - Willing donor Decimus the stallholder (his wife Livia asks); coerced donor Brennus from H03 (or a refugee boy).
  - H05 rear wing: the donor rolls, the ledger with the party's own renewals, a blood-starved noble; free / expose to Father [name] / bargain.
  - H06: the Keepers' small flow (free, half), amplified renewal (cost shown), or lodging. The renewal count feeds H08/H09 and the endings.
  - Supersedes the chapter 2 doc's first H05–H06 sketch. Five decisions for the owner at the end.
- Next: owner's decisions, then build.
- Watch out: other sessions' rat-remake files were uncommitted in the working copy; left out.

## 2026-12-03 – ChatGPT (Gate Captain sources, #356)
- Did: recorded Brute approval; painted Captain empty-handed front/back/side and separate brass horn/cleaver. Exact built-in prompts and unchanged PNG/output/reference hashes in `art/source/creature-remake-v1/gate-captain`. Review `art/concepts/gate-captain-remake-v1/inspector.html`; 20 source checks pass.
- Next: owner approval, then Claude conversion, prop/rig fitting and three-view/horn/heavy/rally checks. `docs/gate-captain-remake-source.md`.
- Watch out: shoulder plates stay anatomical left; crest/feet complete but close margins. Side torso has slight turn to reconcile. No live/model changes; concurrent work untouched.

## 2026-12-03 – ChatGPT (Goblin Brute sources, #356)
- Did: recorded Trapper approval; painted Brute empty-handed front/back/side and separate stone-headed maul. Exact built-in prompts and unchanged PNG/output/reference hashes in `art/source/creature-remake-v1/goblin-brute`. Review `art/concepts/goblin-brute-remake-v1/inspector.html`; 16 source checks pass.
- Next: owner approval, then Claude conversion/rig/maul fitting, three-view comparison and wind-up/heavy/recover checks. `docs/goblin-brute-remake-source.md`.
- Watch out: single iron shoulder cap stays anatomical right; hands/maul ends uncropped but tight margins. No live/model changes; concurrent Claude work untouched.

## 2026-12-03 – ChatGPT (Goblin Trapper sources, #356)
- Did: original empty-handed front/back/side Trapper, separate bundled snare and hooked utility knife. Exact built-in prompts and unchanged PNG/output/reference hashes in `art/source/creature-remake-v1/goblin-trapper`. Review `art/concepts/goblin-trapper-remake-v1/inspector.html`; 20 source checks pass.
- Next: owner source approval, then Claude conversion/rig/prop fitting, three-view shape comparison and play checks. `docs/goblin-trapper-remake-source.md`.
- Watch out: preserve snare coil opening with authored geometry; placeholder plate fills holes. Reconcile pouch placement across body views. No live/model changes; concurrent work untouched.

## 2026-12-03 – Claude (Goblin Archer converted, #356)
- Did: converted the archer from its approved front/back/side/bow paintings and put him in the game (`data/enemies/goblin_archer.tres`). See `docs/creatures-v2-pipeline.md`, "Goblin Archer: converted".
  - Seed 5 with the side-painting depth: front 92.1%, back 88.9%, side 92.6%; 3,879 of 4,000 triangles; `check.gd` 44 with no failures; the game checks pass.
  - The bow is upright at full draw, with the string as geometry.
  - `build.py` `"weights": "surface"`: bones reach along the mesh and blend only with neighbouring bones. Hands fused to the coat are parted from it, so the draw no longer tears the coat (stretched edges 268 -> 71).
  - `props_rest_on_floor` (on by default): a hand prop turns to rest on the floor instead of sinking through it (the bow in `fall`).
  - The Executioner rebuilds byte-identically; the biped testbed with kits and the quadruped testbed pass.
- Next: owner look and play. Rebuild the base goblin with surface weights (its attack still shows shards). The guard (side painting now approved) and the drummer (approved) are ready to convert.
- Watch out: a coat flap still follows the right hand a little in `attack`. ChatGPT's guard and drummer files and their notes are left out of this commit.

## 2026-12-03 – ChatGPT (Guard side source, #356)
- Did: recorded all five selected Drummer paintings as approved; painted Guard's matching left-facing `body-side.png`. Saved exact built-in prompt/unchanged PNG and hashes; existing Guard gallery updated. Four new source checks pass; earlier PNGs unchanged.
- Next: owner approves Guard side, Claude uses all three views for shape/colours and model review. `docs/goblin-guard-remake-source.md`.
- Watch out: original Guard front/back/props remain approved, new side separate; Drummer's initial strap trial remains unselected. No model/live changes; concurrent work untouched.

## 2026-12-03 – Claude (goblin rebuilt with its side painting, #356)
- Did: the owner approved the side paintings. The live goblin is rebuilt with its side for depth and colour. See `docs/creatures-v2-pipeline.md`, "Goblin rebuilt with its side painting".
  - `shape.py` `shape.profile`: each height's front-to-back extent follows the side painting. Side match went from 80–83% to 90–92% on every seed; seed 5 picked (front 92.7%, back 91.0%, side 91.6%).
  - 3,720 of 3,800 triangles; `check.gd` 41; the game checks pass.
  - `atlas.py`: fixed a packing loop that never ended once three full-height paintings left little room.
  - `templates/goblin.json` gives every new goblin the profile.
- Next: owner look and play. Then the archer (front/back/side/bow approved) and the guard (needs a side painting). The drummer's paintings wait for approval.
- Watch out: ChatGPT's guard, archer and drummer files and their notes are left out of this commit; its side-view standard (brief, `docs/goblin-side-sources.md`, notes) is in.

## 2026-12-03 – ChatGPT (Goblin Drummer sources, #356)
- Did: original front/back/side empty-handed Drummer, separate drum and beater; corrected side baldric routing, retained unselected trial. Exact built-in prompts and unchanged output/reference hashes in `art/source/creature-remake-v1/goblin-drummer`. Review `art/concepts/goblin-drummer-remake-v1/inspector.html`; 20 selected-source checks pass.
- Next: owner approval, then Claude conversion/rig/prop fitting, three-view comparison and drum/play checks. `docs/goblin-drummer-remake-source.md`.
- Watch out: one beater painting supports two rigid hand instances; drum/baldric fit and unseen geometry need authored completion. Preserve source alpha; explicit reconstruction masks exclude edge haze. No live changes; concurrent Claude work untouched.

## 2026-12-03 – Claude (side paintings for bipeds, #356)
- Did: the owner found the goblin rough from the side. Made the pipeline ready for a third, side painting. See `docs/creatures-v2-pipeline.md`, "Side paintings for bipeds".
  - `build.py` `"occlusion": true`: a face takes the painting that can actually see it.
  - `templates/goblin.json`: left flank from `body-side.png`; the right flank reuses it mirrored.
  - Testbed: flat-lit stand-ins, colours that change front to back, a colour-error score, variants `sides` / `mirror` / `occlusion`.
  - Measured: sides with occlusion cut the error where no painting faces squarely by about 30%; sides without occlusion make it worse.
- Next: ChatGPT paints `body-side.png` (left flank, face to the canvas's left, same pose) for the goblin, guard and archer. Then I rebuild the goblin from the shape step with the template's regions and convert the guard and archer.
- Watch out:
  - ChatGPT's edit to `docs/creature-remake-brief.md` (side view now standard) and its guard/archer files are uncommitted and left out.
  - TripoSG still makes the shape from the front painting alone; the side helps choose the seed and colours the sides, but doesn't shape them directly.

## 2026-12-03 – ChatGPT (goblin side source standard, #356)
- Did: recorded Archer front/back/bow approval; added base and Archer `body-side.png` proposals with exact original prompts/output/reference hashes. Existing PNGs unchanged. Existing galleries updated; 8 new source checks pass. Goblin brief/roster now require front/back/side.
- Next: owner approves new profiles, Claude uses them for shape depth and colours, then compares actual side renders. `docs/goblin-side-sources.md`.
- Watch out: drawings need multiview alignment, not just extra texture projection; preserve source alpha and exclude edge haze from reconstruction. No live model changes; concurrent work untouched.

## 2026-12-03 – ChatGPT (Goblin Archer paintings, #356)
- Did: recorded Guard source approval with unchanged PNG hashes; painted original Archer front/back and separate crooked stringless bow. Sources/prompts/hashes in `art/source/creature-remake-v1/goblin-archer`; review `art/concepts/goblin-archer-remake-v1/inspector.html`. 12 source checks pass.
- Next: owner approval, then Claude biped conversion, separate bow/string fitting and draw/play checks. `docs/goblin-archer-remake-source.md`.
- Watch out: complete tips/feet have closer margins than requested; preserve originals and use explicit reconstruction masks for alpha-edge haze. No live/model changes; concurrent Claude work untouched.

## 2026-12-03 – Claude (base goblin converted and live, #356)
- Did: the base goblin built from the owner-approved front/back, knife and buckler paintings by the creatures_v2 route; live in `data/enemies/goblin.tres`. See `docs/creatures-v2-pipeline.md`, "Goblin: converted".
  - 3,655 of 3,800 triangles; overlap 91% front / 89% back; `check.gd` 41; the game checks pass.
  - Knife scaled from a 0.10 m grip (0.31 m long) and turned to point forward, edge down; buckler 0.28 m.
  - `prop_reserve` keeps triangles for props in the shape step; builds over budget now fail (the Executioner sets `max_tris` 9,200 and still rebuilds identically).
- Next: owner look and play. The Goblin Guard paintings (ChatGPT) wait for approval; then the guard spec (`new_spec.py goblin-guard`).
- Watch out:
  - Commits ChatGPT's rat and base goblin source notes/files (now approved).
  - ChatGPT's Goblin Guard files and notes are unapproved and left out.
  - ComfyUI may still be running in the background.

## 2026-12-03 – ChatGPT (Goblin Guard paintings, #356)
- Did: original helmeted empty-handed front/back plus separate round shield and iron-capped cudgel. Saved unchanged PNGs, exact built-in prompts and reference/output hashes in `art/source/creature-remake-v1/goblin-guard`; review `art/concepts/goblin-guard-remake-v1/inspector.html`. 16 source checks pass.
- Next: owner source approval, then Claude conversion/rig/prop fitting and model/play review. Handoff `docs/goblin-guard-remake-source.md`.
- Watch out: complete crest has tight top margin; explicit reconstruction mask must exclude alpha-edge haze. No models, live bindings or rules changed; concurrent Claude work untouched.

## 2026-12-03 – Claude (rats converted and live, #356)
- Did: all four rats built from the owner-approved paintings by the creatures_v2 route. See `docs/creatures-v2-pipeline.md`, "Rats: converted".
  - Live: `data/enemies/rat.tres`, `great_rat.tres`, `starved_rat.tres` (gains a 3D model: the tutorial's first fight), `scripts/mine_life.gd` MOUSE, `scripts/elites.gd` whisker.
  - Each inside budget; overlap 84.5–91%; `check.gd` 46 each, and the game checks pass.
  - Fixes from real paintings: `rebuild.py` traces and cuts TripoSG's own tail wherever it lies (the starved rat had two tails), and uses separate across/up pixel scales (a tail sat too high). `shape.py` reserves the tail's triangles.
- Next: owner look and play (and a real iPhone). The goblins come next, from ChatGPT's paintings.
- Watch out:
  - TripoSG sees only the side painting and guesses width; seeds were picked by the top overlap (rat 123, starved 5, others 42).
  - ComfyUI may still be running in the background from this session.
  - ChatGPT's goblin source files and its AGENTS/NOTES lines are uncommitted and left out of this commit.

## 2026-12-03 – ChatGPT (base goblin source set, #356)
- Did: original empty-handed front/back goblin, separate knife and buckler. Front/props from written notes, rear uses new original front. Exact PNGs/prompts/output and reference hashes retained in art/source/creature-remake-v1/goblin; review art/concepts/goblin-remake-v1/inspector.html. 16 source copy/alpha/core-framing checks pass.
- Next: owner approval, then Claude biped conversion, rigid prop fitting and actual front/back/native/play checks. No models/live rules changed; rat processing remains Claude's. docs/goblin-remake-source.md.

## 2026-12-03 – Claude (past city chapter 2 built, #305/#122)
- Did: built chapter 2 to `docs/past-city-chapter-two.md` and the owner's answers (section "Built" there).
  - `scripts/past_city.gd`: lasting gift (`give_gift`, grows with renewals), story missions one attempt each (`MISSIONS`, `mission_in`, `objective_met`, `abandon`, `beaten`, `settle`), chapters (`advance_chapter`), H03 escort and triage, the chapter-dependent city map.
  - Areas `past_breach` (H03) and `past_clinic` (H04); packages `past_defenders`, `past_junction`; quests `past_defence`, `past_clinic`.
  - Main: barred story stairs on the Square, the leave prompt on the way up, `_past_after_event` (defenders follow), escort in fights (`CombatState.escort` gets a `role`), gift/triage rows, fresh patrol floors, the mother at the first Sanctuary visit.
- Checks: `tools/past_city_check.gd` 61 passes (both chapters, every outcome); full suite (see the commit).
- Next: owner playtest; then H05–H06 (rear wing, ledger, informed Sanctuary choice). H05's willing donor still needs writing (not the mother).
- Watch out: the medicine errand is now one attempt too. Restoring a save on the Square still doesn't open the map by itself (walk into the archway). ChatGPT's rat files and NOTES/AGENTS lines were uncommitted; left out.

## 2026-12-03 – owner / ChatGPT (rat source wave complete)
- Owner approved Starved Rat and Old Whisker side/top pairs. All four rat source sets are now approved; PNG hashes unchanged, source approvals recorded. Claude conversion/cross-view/model/native/play review remains. Per #356, establish successful rat wave before goblins; first goblin source set will be front/back plus separate knife/buckler.

## 2026-12-03 – ChatGPT (Starved Rat and Old Whisker source pairs, #356)
- Did: four original side/top paintings; Starved Rat wasted brown, Old Whisker aged ash-grey female leader. Each top referenced its own side. Exact prompts/PNG/reference hashes in art/source/creature-remake-v1/starved-rat and old-whisker. Shared review art/concepts/rat-remake-final-pairs-v1/inspector.html. 20 source/hash/alpha/core-framing checks pass; Common/Great Rat hashes unchanged.
- Next: owner approval of both pairs, then Claude conversion/alignment/model/play checks. No model/runtime changes. docs/remaining-rat-remake-sources.md.

## 2026-12-03 – owner / ChatGPT (Great Rat source pair approved)
- Owner approved Great Rat side and top; manifest/review/handoff updated, PNG hashes unchanged. Claude conversion/model/play review remains. Next source set is Starved Rat side/top, then Old Whisker.

## 2026-12-03 – ChatGPT (Great Rat side/top sources, #356)
- Did: heavier Great Rat side variation using approved common rat family; matching overhead uses new side as reference. Original PNGs/prompts/reference hashes in art/source/creature-remake-v1/great-rat; review art/concepts/great-rat-remake-v1/inspector.html. Exact copies, RGBA/corner alpha/core framing and unchanged common-rat hashes verified.
- Next: owner approval of both, then Claude conversion and actual cross-view checks. No model/runtime changes. docs/great-rat-remake-source.md.

## 2026-12-03 – Claude (past city answers and endings outline, #305/#122)
- Did: recorded the owner's answers in `docs/past-city-chapter-two.md`:
  - Lasting gifts grow with use, also after the reveal.
  - Healing stays available between missions because the patrol is a side mission; the gift is per story mission.
  - **Story missions are one attempt:** done, abandoned (climb back up: people lost, finds kept, no treatment) or beaten (carried out). The built errand will change to this too.
  - The mother stays separate from the donor rolls. The patrol stays. Faction leader: "Father [name]" (Claude's pick over "The Shepherd", which clashes with the Marrow Shepherd), name to choose.
- New `docs/story-endings-outline.md`: endings in three layers (mission outcomes, relic use, a few decisive acts), four candidate endings and the owner's new one, a last descent to the sleeping god the elves first found.
- Next: build chapter 2 when the owner asks. Nothing built yet.
- Watch out: ChatGPT's rat files and their NOTES/AGENTS lines were still uncommitted; left out of this commit.

## 2026-12-03 – owner / ChatGPT (common rat source pair approved)
- Owner accepted matching top view; both common rat paintings approved, PNG hashes unchanged. Source manifest/gallery/handoff updated. Claude conversion and actual model/play approval remain; next source artwork is Great Rat side view.

## 2026-12-03 – Claude (past city chapter 2 designed, #305/#122)
- Did: the owner asked to "Design chapter 2". `docs/past-city-chapter-two.md` (proposal, nothing built) covers H03–H06:
  - A lasting Sanctuary gift: +2 max health to one hero, once per story mission (placeholder).
  - Chapter 2 "First losses": H03 outer ward (escort defenders back, then a triage choice) and H04 the public clinic (connect it, fund ordinary medicine, or look closer).
  - Chapter 3's start: the mother gone from the fountain, then H05 the rear wing (donor rolls, a willing and a coerced donor, a ledger of the party's own treatments, a blood-starved noble) and H06 the first informed Sanctuary choice.
  - It reconciles ChatGPT's compact rules and opening chapter with the built slice; six decisions for the owner at the end.
- Next: owner's decisions, then build chapter 2 as one scoped task.
- Watch out: ChatGPT's rat files and their NOTES/AGENTS lines were in the working copy, uncommitted; left out of this commit.

## 2026-12-03 – ChatGPT (matching common rat top source, #356)
- Did: body-top.png based on the approved side, direct overhead with head up/tail down. Exact original PNG, built-in prompt and side reference hash retained. Original copy/hash, RGBA/corner alpha and full core silhouette checked; approved side hash unchanged. Both paintings in art/concepts/rat-remake-v1/inspector.html.
- Next: owner top approval, then Claude conversion and actual cross-view alignment checks. No model/runtime changes or native model tests; sources remain directly in shared working copy.

## 2026-12-03 – Claude (goblin route prepared, #356)
- Did: everything wave 2 (goblins) needs before the paintings exist. See `docs/creatures-v2-pipeline.md`, "Props painted on their own canvas" and "Goblins: hookup".
  - Props painted on their own canvas: a `mount` places each on its bone by its grip pixel.
  - New prop shapes: `rod` (grips, hafts, beaters, staff, the bow string as real geometry), `lathe` (helm, drum) and domed `plate` (buckler, round shield).
  - `compare` leaves mounted props out of the body comparison.
  - The biped family holds `rally`, the captain's rest pose, as the live captain does.
  - Seven stand-in kits, one per goblin role (`run.py --testbed biped --kits`): every prop rebuilt within 1–5 mm of its true size, nothing under the floor in any clip, Godot check passes, role-clip captures in `build/local-creatures-v2/testbed-biped-<kit>/native`.
  - `new_spec.py goblin|goblin-guard|goblin-archer|goblin-drummer|goblin-trapper|goblin-brute|gate-captain|goblin-king|skarn` writes each spec from `templates/goblin.json`. Props start `"todo": true` with their bone and part kinds set, and are skipped until their paintings are approved.
  - The Executioner rebuilds byte-identically after these changes.
- Next: approved goblin paintings from ChatGPT (front, back, one per prop), then fill each spec's TODOs.
- Watch out:
  - "weapon" props don't say which weapon until the paintings do.
  - A plate fills holes in its outline (a noose loop would come out solid).
  - ChatGPT's rat files, NOTES entry and AGENTS.md line are still uncommitted, waiting for owner approval; left out of this commit.

## 2026-12-03 – owner / ChatGPT (rat side approval)
- Owner approved the common rat side painting. Source bytes/hash unchanged; approval recorded in source manifest, review and handoff. Matching top view remains next; no model conversion performed.

## 2026-12-03 – Claude (Executioner's painted back, #339/#356)
- Did: the owner approved ChatGPT's painted back (`art/source/executioner-back-v1`), and it now replaces the blurred, darkened front copy on his back.
  - Fit measured against his axe-free back outline (84%).
  - Only colours and texture coordinates changed. The rebuild is 0.0 m from the previous model, so the shape, axe, rig, fixed fall and clips are unchanged.
  - Checks: Executioner 52, creature 62.
  - Captures from front, back and side (`build/local-creatures-v2/executioner/native`).
  - See `docs/executioner-3d.md`, "Painted back".
- Also:
  - `compare` accepts a per-region `min_overlap` with a reason; his back is 74% with the axe in view, because the painting leaves the axe out on purpose.
  - `tools/creatures_v2/check.gd` now captures from behind and from the side, with a lamp that moves with the camera. Before this, tall creatures came out black.
- Next: goblin route prep (wave 2).
- Watch out: ChatGPT's rat painting files, its NOTES entry and its AGENTS.md line are in the working copy, uncommitted, waiting for owner approval. I left them out of this commit.

## 2026-12-03 – ChatGPT (common rat primary source, #356)
- Did: original written-description-only left-facing body-side.png in art/source/creature-remake-v1/rat, exact built-in prompt/output hash retained. Review art/concepts/rat-remake-v1/inspector.html. Exact copy, RGBA, near-transparent corners and complete core framing checked; low nonzero alpha quantisation noted. docs/rat-remake-source.md.
- Next: owner approval, then matched top painting. No model generation before approval; existing model/pipeline work untouched. Files supplied directly in shared working copy, uncommitted for coordinated handoff.

## 2026-12-03 – Claude (live creatures checked for clip carry-over)
- Did: the owner OK'd fixing the shared live actor for bones that don't reset between clips. Tested first: the live models were never affected, so the shared actor (`combat-roster-3d-v1/actor.gd`) is unchanged.
  - Godot's importer keeps every bone track: 27 of 27 in the live rat's idle.
  - Only a `.glb` loaded straight at runtime loses unchanging tracks (11 of 27 in the testbed rat's idle). That is how `tools/creatures_v2/check.gd` loads testbeds.
  - Changing the shared actor would have fixed nothing and could have changed every live creature's cross-fades.
- Added `tools/clip_reset_check.gd`: every 3D scene in `art/enemies`, every clip, then idle, compared bone by bone with a fresh idle. 52 models / 343 clip changes, 0 failures. `-- --report` lists affected clips without failing.
- Next: unchanged (rat paintings).
- Watch out: nothing new.

## 2026-12-03 – Claude (rat route prepared, #356)
- Did: everything wave 1 (rats) needs before the paintings exist. See `docs/creatures-v2-pipeline.md`.
  - `tools/creatures_v2/rebuild.py` (new step between atlas and build): a thin part TripoSG mangles, such as a rat's tail, is rebuilt as a tapered tube. The path is a few points in painting pixels; the thickness is read from the painting's outline; the depth comes from the raw mesh. Its bones (tail1–3) are fitted along it.
  - The quadruped's `TRUNK` fits the rest of the skeleton to the body without the tail. `rig.set` corrects single joints.
  - The floor guard bends a floor-lying tail up instead of lifting the whole rat.
  - compare's review page now draws the rig over each painting.
  - `tools/creatures_v2/check.gd`: Godot check for any built creature, with optional hidden-desktop captures.
  - `art/enemies/creatures-v2/actor.gd`: runtime for built scenes (per-pose framing, fades and contact shade for the ambient mouse, tag gap).
  - `templates/rat.json` + `new_spec.py` make the four rats' specs; there's a hookup table in the doc.
- Checks:
  - Rat testbed (lumpy raw tail, true thin painted tail): tail within 9.7 mm and ×0.93 of the true thickness, 97% overlap, 47 Godot checks.
  - A template-made rat ran every step, and its written scene passed as the game loads it (46 checks).
  - Biped/spider testbeds still pass.
  - The Executioner still rebuilds byte-for-byte (0.0 m); 62 Godot checks on him.
- Next: owner-approved rat paintings (ChatGPT paints `body-side.png` + `body-top.png` per rat), then TripoSG, `new_spec.py`, fill the TODOs (raw, tail path), run, review, hook up.
- Watch out:
  - The check found that clips don't reset bones they never move (idle after a fall stayed on its side). This only happens when a `.glb` is loaded straight at runtime, as the check does for testbeds: Godot's loader drops tracks that never change. The new actor mixes deterministically, so it is safe either way. (Corrected 2026-12-03: live imported models keep every track and were never affected; see the entry above.)
  - Untracked `art/source/executioner-back-v1` and `art/concepts/executioner-back-v1` appeared during this task; they aren't mine and weren't committed.

## 2026-12-02 – Claude (the Executioner's fall fixed)
- Did: the owner asked to fix the fall the pipeline check found.
  - The Executioner is now built by `tools/creatures_v2` (`specs/executioner.json` writes to `art/enemies/executioner-v1`). `tools/executioner_3d/rig.py` is marked superseded.
  - In `roles/executioner.py`, his knees bend as his hips drop, and the axe tips over in an arc and lands flat. Before, it dipped 0.73 m through the floor and his body 14 cm.
  - The floor guard is on for him. It also lifted feet that sank 1–6 cm in walk, attack, the back and brace wind-ups and heavy blows, and pinned.
  - All 17 clips stay above the floor; the lowest point is −4 mm.
- Checks: pipeline measure/compare pass (83.7% overlap). `tools/executioner_3d/check.gd`: 52 checks, 0 failures. Hidden-desktop captures are in `build/local-executioner-v1/native-fallfix`.
- Watch out: the atlas, .tres and .tscn are unchanged; only the glb and catalog changed.

## 2026-12-02 – Claude (creature pipeline v2, #356)
- Did: built `tools/creatures_v2`, the shared route from approved paintings to a game model. See `docs/creatures-v2-pipeline.md`.
  - One JSON spec per creature, run with `run.py`.
  - Steps: shape cleanup ops; painting-to-shape fit; colour atlas with painted-out props and derived hidden sides; props rebuilt from their own paintings (plate/tube, one hand or two-hand IK); family rig, weights and clips; measure (floor, ceiling, loops, grips, point-for-point against another glb); compare (silhouette overlap and a review page per painting); `sheet.py` contact sheets.
  - Biped/quadruped/octopod families with the live clip names, planted feet through IK and a floor guard.
  - Proof: `specs/executioner.json` rebuilds the live Executioner identically (pixel-identical atlas, 0.0 m vertex difference over 51 frames). All three families pass on stand-in testbeds (fit within 3 px, motion checks clean).
- Next: ChatGPT paints wave 1 (rats); after the owner approves, Claude writes `specs/<rat>.json` and runs it. Still to add then: rebuilding thin parts (tails, spider legs) to the painted outline, and a Godot check per family.
- Watch out:
  - the measure step found an existing defect: in the live Executioner's `fall`, the dropped axe dips up to 0.73 m under the floor (frames 6–15). Not fixed, pending the owner;
  - outputs of real creatures go to `art/enemies/...` only when the spec's `out` says so. Testbeds and the Executioner reproduction stay in `build/local-creatures-v2`.

## 2026-12-02 – Claude (goblin lineup sheet deleted)
- Did: at the owner's request, deleted `art/concepts/fortress-goblins-v1/fortress-lineup.png`, the 2026-11-11 sheet generated from the signed references. The README and generation record note the deletion (hash kept). Rebuilt the art library catalogue, which also picks up the sets added since its last build.
- Watch out: the current Goblin King painting (`art/source/fortress-king-v1`) used that sheet as one of its inputs. The King is redone from a new original painting in wave 2 of #356.

## 2026-12-02 – Claude (creature remake: issue #356, signed references deleted)
- Did:
  - opened #356 to track the three waves (rats, goblins, spiders);
  - the owner is fine with straight-on or side views in place of three-quarter;
  - at the owner's request, deleted the signed November goblin references: 1 and 2 (© Ev Ganin) and 4 (an artist's monogram), from `build/local-fortress-goblin-direction-v1/references`. Hashes are kept in `art/concepts/fortress-goblins-v1/generation.json`; 3 and 5 had no visible signature and remain.
- Next: ChatGPT paints wave 1 (rats) per `docs/creature-remake-brief.md`.
- Watch out: the 2026-11-11 lineup sheet was generated from those references, and its guard and archer follow them closely. Never use it as an image input; it remains in the repo for now.

## 2026-12-02 – Claude (creature remake brief: rats, goblins, spiders)
- Did: the owner wants 3D creatures made consistently and truthfully from approved paintings, with rats, spiders and goblins first. Wrote `docs/creature-remake-brief.md`:
  - why the current ones look rough (recoloured CC0 base meshes, not made from paintings);
  - the roster in three waves (rats, then goblins, then spiders, including the tutorial creatures and the named leaders Old Whisker, Skarn and the Pale Spinner);
  - painting rules learned from the Executioner (holding nothing; carried objects painted separately; painted from the side that shows most, plus a second view);
  - a fill-in prompt;
  - the conversion route and a check against the painting.
- Next: **ChatGPT** paints wave 1, the four rats, two paintings each, into `art/source/creature-remake-v1/<id>/`. The owner approves them, then Claude converts. No models change until then.
- Watch out: two references in the 2026-11-11 goblin lineup carry another artist's signature. New goblin paintings follow the written notes only.

## 2026-12-02 – Claude (the Executioner's own 3D model)
- Did: built the Executioner from his approved painting (`art/enemies/executioner-v1`).
  - TripoSG shape, with the fused axe cut off.
  - The axe is rebuilt from the painting as its own part.
  - Colours come from the painting, with the axe painted out.
  - He has his own rig and clips: idle, walk, attack, hurt, recover, fall, a held stance and blow for each of the four wind-ups, and pinned on the spikes.
  - He replaces the goblin-brute stand-in in `headsman.tres`, and combat_screen picks his wind-up, blow and pinned poses.
  - Tools: `tools/executioner_3d/`. Docs: `docs/executioner-3d.md`.
- Checks:
  - `tools/executioner_3d/check.gd`: 52 pass, with native captures (`build/local-executioner-v1/native`).
  - `tools/execution_fight_check.gd`: 50 pass, natively, with the new model in the real arena.
  - named_elites, fortress, hollows_creatures, safeguards, push_and_items and animation_smooth pass.
- Next: owner looks and plays the fight. A painted back view would sharpen him from behind. The arena prop layout still waits on the owner.
- Watch out:
  - His back faces use a blurred, darker copy of the front painting.
  - The weights are distance-based; check the skirt in walk and the crouch poses on a phone.
  - The art library registry doesn't list this set yet, nor the goblin, carving or Galleries sets.

## 2026-12-02 – Claude (Galleries waterworks in 3D)
- Did: the Galleries' flat dripping channels and silted lamps are 3D (`art/dressing/waterworks-3d-v1`): a stone conduit with iron straps and a spout (existing drip effect, paused in still mode) and the mine lantern tipped in a silt mound. Built in Blender (`tools/galleries_props_3d/build.py`); `galleries.gd` uses them, same placement.
- Checks: `tools/galleries_props_3d/check.gd` 23 pass with native captures (`build/local-galleries-props-v1/captures`); symbols, descent_finish, area_network pass.
- Next: owner looks. Last flat scenery: the Reservoir's painted water-edge insets (needs an owner call). Then creature models, starting with the Executioner.
- Watch out: the art library registry doesn't list this set, the carvings or the goblin props yet.

## 2026-12-02 – Claude (City wall carvings in 3D)
- Did: the Buried City/Infirmary/past city's flat wall carvings (relief fragment, lamp niche, inscription band) are now shallow 3D stone in `art/dressing/city-carvings-v1`, built as height fields from their own paintings (`tools/city_carvings_3d/textures.py`, then Blender `build.py`); `city_dressing.gd` uses them. Same placement and odds.
- Checks: `tools/city_carvings_3d/check.gd` 36 pass with native captures (`build/local-city-carvings-v1/captures`); city, city_temple, past_city and city_props_3d checks pass.
- Next: owner looks. Remaining flat scenery: Galleries channels/silted lamps, Reservoir water edges; then the Executioner's own model.
- Watch out: the art library registry doesn't list this set or the goblin props yet. The temple's ward-niche painting has a master too but isn't placed anywhere.

## 2026-12-02 – Claude (goblin trophies, litter and marked stone in 3D)
- Did: owner's playtest note 1. The Fortress/Jail/Execution Halls' last flat goblin pieces are 3D models in `art/dressing/goblin-camp-v1`: hanging trophies (stick, cords, KayKit bones and skull, smoke-darkened), floor litter (pot shards, rag, grit, bones) and the marked stone (red hand projected on its face). Authored in Blender (`tools/goblin_props_3d/build.py`), bound via Dressing.MODELS, Landmarks and Main's outskirts list. Wall daubs stay flat paint but now filter smoothly.
- Checks: `tools/goblin_props_3d/check.gd` 40 pass with native captures (`build/local-goblin-props-v1/captures`); dressing, models_3d, fortress, jail_key, area_network, named_elites pass.
- Next: owner looks; remaining playtest notes: torch flame, rubble texture, goblin animations, torture chambers. Other flat scenery still live: City wall reliefs/niches/inscriptions, Galleries channels/lamps, Reservoir water edges.
- Watch out: the art library registry (`tools/art_library/registry.json`) doesn't list the new set yet.
## 2026-12-02 – ChatGPT (artisan working-clothes revision)
- V6 implements white hip panel, removes shoulder drape to free both arms, and adds compact anatomical right-side blue collar. Blue skin, face and tools retained. Exact PNG/edit prompt/reference hash in art/source/living-city-characters-v6; matching review gallery. Copy/alpha/core framing verified. Owner review pending; older sources retained, no live/model changes.

## 2026-12-02 – ChatGPT (artisan white-base revision)
- Owner favours the Court white-base/blue overlayer and hip-panel structure. V5 adapts it to artisan with simpler fittings, blue skin and working accessories preserved. Source/prompt/two reference hashes in art/source/living-city-characters-v5; matching gallery. Exact copy/alpha/core framing verified; owner review pending. Earlier sources retained, no runtime/model changes.

## 2026-12-02 – ChatGPT (living-era Court representative first concept)
- Did: exploratory human male envoy in richer sapphire/ivory silk and botanical gold, anatomical right-shoulder mantle. Original PNG/prompt/reference hash and matching gallery in living-court-representative-v1. Copy/alpha/core framing verified. No named role, Warden identity, uniform, runtime or model change.
- Next: owner samples and review before refinement.

## 2026-12-02 – ChatGPT (approved family palette correction)
- Owner accepted mother/child with white dress and light-blue drape. V2 implements this colour correction, retaining faces, child and pose; anatomical left shoulder. Exact original PNG/edit prompt/reference hash retained, copy/alpha/core framing verified, v1 preserved. Current gallery art/concepts/living-city-family-v2/inspector.html. No runtime/model/story-rule changes.

## 2026-12-02 – ChatGPT (living-city mother and child)
- Did: original connected mother/child concept for ordinary post-treatment interaction. Softer silk palette, restrained ornament, anatomical left-shoulder drape. Source PNG/prompt/hash in art/source/living-city-family-v1; matching offline gallery. Copy/alpha/core framing and reference hash verified; no model/native gameplay test claimed.
- Next: owner appearance review; future portrait/model/contact work coordinated with Claude. No names, live bindings, treatment rules or story outcomes changed.

## 2026-12-02 – ChatGPT (corrected pair and shoulder convention)
- Did: v4 completes approved Attendant necklace removal and revises artisan with blue skin, refined mature elven features and a little more ivory while keeping blue dominant. Worker fitting key replaces modern adjustable wrench. Owner convention recorded: women anatomical left shoulder, men right. Exact PNG/edit prompts/reference hashes retained; copy/alpha/core framing verified.
- Next: artisan appearance review. Earlier art retained, no runtime/model/rig change. Current gallery art/concepts/living-city-characters-v4/inspector.html.

## 2026-12-02 – owner / ChatGPT (Attendant approval and artisan correction)
- Owner approved the Attendant design with necklace removed; original v3 PNG retained unchanged and still needs that derived edit. Artisan should have blue-toned skin and conventionally attractive elven features; v2 grey-brown appearance misses the direction. Palette reversal was intentional for role distinction; shoulder-side change carries no established cultural meaning.

## 2026-12-02 – ChatGPT (Attendant leafwork revision)
- Did: v3 removes head/face jewellery, retains blue silk and adds gold belt, climbing arm ornament, light leaf collar and selective botanical embroidery per owner sample. Immutable source/edit prompt/reference hashes in art/source/living-city-characters-v3; matching concept gallery. Owner sample retained locally unchanged. Exact copy/alpha/core framing checked.
- Next: owner review. Earlier versions and worker retained; no runtime or model change.

## 2026-12-02 – ChatGPT (silk and adornment character drafts)
- Did: two revised full-figure concepts after owner requested elegance, silk, fragility and longevity wealth, excluding laurels/Roman motifs. Human Attendant with mask/circular head ornament; dark-elf artisan with eye pigment and smaller circle. Immutable PNGs/prompts/hashes: art/source/living-city-characters-v2; gallery in matching art/concepts folder. Original copy/alpha/core framing verified, v1 retained.
- Next: owner concept review; modern-looking worker adjustment tool needs redesign before production. Thin jewellery/cloth remain model work. No live assignments or rules changed.

## 2026-12-02 – ChatGPT (living-city character concepts)
- Did: human Sanctuary Attendant and dark-elf maintenance worker per owner pairing, in proposed ivory/blue civic clothing with everyday wear. Full-body source PNGs, exact prompts/hashes and edit inputs retained; offline gallery has dark/light/checker backgrounds. docs/living-city-character-concepts.md.
- Checks: 12 source/hash/alpha/framing, 9 gallery and 6 native Mobile source checks/4 phone-size captures pass; private desktop, never foreground, clean stderr. Physical iPhone remains.
- Next: owner appearance/costume review, then coordinated portrait/model production with Claude. No names, live assignments, rules or approved-portrait replacements.

## 2026-12-02 – owner / ChatGPT (overview approval)
- Owner accepted the living-city overview painting and associated its atmosphere with Ureh from Diablo: The Kingdom of Shadow. Recorded as an atmosphere reference, not imported lore or geography. Painting approval is recorded in manifest, gallery and catalogue; live alignment remains separate.

## 2026-12-02 – ChatGPT (living-city overview painting)
- Did: one original bird's-eye neighbourhood painting using selected C, with seven proposed destinations and a clean image/optional review overlay. Exact source/prompt/hashes retained in art/source/living-city-overview-v1; handoff docs/living-city-overview-art.md.
- Checks: original PNG/hash verified, 7 gallery checks and 3 native Mobile image checks/2 phone-size captures pass; private desktop stayed off foreground with clean stderr. Physical iPhone/live interaction review remains.
- Next: owner composition review, then reconcile ruined geography, phone framing and actual interaction anchors with Claude. No live binding or rules changed; older paintings retained.

## 2026-12-02 – owner / ChatGPT (living-city selection)
- Owner selected C, The occupied civic heart, as the living-city architectural direction. Approval recorded in manifest, gallery, catalogue and story notes; A, B and earlier view retained unchanged. Past attire, measured layout and Keeper relationship remain open. No live replacement.

## 2026-12-02 – ChatGPT (living-city architectural alternatives, #352/#355)
- Did: three original scenic alternatives with dark-elf foundations and later human alterations; retained earlier Roman view unchanged. Sources/prompts/hashes: `art/source/living-city-elf-v2`; review `art/concepts/living-city-elf-v2/inspector.html`. Recorded the owner's cultural clarification in approved story notes.
- Checks: 16 source/hash, 7 gallery and 9 native source checks/6 phone-size captures pass. Native private desktop stayed off foreground, stderr empty. No live changes.
- Next: owner selects or combines directions. Past attire, precise geography and dark-elf/Keeper relationship remain open. `docs/living-city-elf-views.md`.

## 2026-12-02 – ChatGPT (Undercroft → finds → districts → archway/view, #352)
- Did: all 31 source paintings in owner-requested order, exact built-in prompts/unchanged PNG hashes and offline gallery. Twelve 512px surface import/material candidates; seven trap-state sources, six dressing props, three finds, closed/open arch and separate inviting living-city view. All eight supplied restoration references saved locally unchanged with provenance.
- Checks: 160 source/hash verification, 72 headless material, 96 native material/24 captures, 93 native source/62 phone-size captures and 17 gallery checks pass. Private desktops stayed off foreground, native stderr clean; owner and physical iPhone review remain.
- Next: Claude joint state construction, measured mounts/aperture, canonical emblem, sharper sprung blades, derived seam repair and live integration. Sources do not certify production geometry or tiling. Past attire/geography remain proposals. No gameplay/models/live bindings changed. `docs/court-city-source-art.md`.

## 2026-12-02 – Claude (Executioner follow-up: shove by walking, cleaving, no wall rule)
- Did: owner's notes on the fight. No Shove button: walking into a foe on the map (any movement key) is the shove and the party's action (before, it only bumped). His wind-ups no longer avoid walls: positioning is the player's job. His sweep hits any of his own goblins standing on a marked tile.
- Checks: `tools/execution_fight_check.gd` 50 pass with native captures; push_and_items, map_fights, safeguards, area_network, fortress, named_elites pass.
- Next: owner plays it again; remaining playtest notes in `docs/jail-and-execution-direction.md`.

## 2026-12-02 – Claude (the Executioner's fight: wind-ups, Shove, arena, sidesteps)
- Did: from the owner's playtest. His heavy blow is now one of four wind-ups (step left, step right, back away, or Brace), the swept tiles marked red and the answer named; Shove (new field action) drives the foe ahead back a cell, and onto a spiked wall pins it for two turns taking double damage (works on any foe); in a lair the boss fights only inside the arena and goes back to his post if you leave; Q/E and pad buttons sidestep; the danger edge is a wide fading red glow. Renamed "The Headsman" to "Executioner" (file id unchanged). Details: `docs/jail-and-execution-direction.md`.
- Checks: `tools/execution_fight_check.gd` 44 pass (native captures in `build/local-execution-fight-v1`); push_and_items, map_fights, area_network, safeguards, rows, fortress, hollows_creatures, city_temple, named_elites, early_floor_view, quest_sites, jail_key and the Halls' live check pass. Private Execution save rebuilt.
- Next: owner plays it again. Remaining playtest notes: 3D ceiling dressings, torch flame, rubble texture, goblin animations, torture chambers along the approach.
- Watch out: the pad is now four columns. Old journal entries under "The Headsman" stay as they were. AGENTS.md has a line for it under "Shoves and spikes".
## 2026-12-02 – Owner (selected Court trio approval, #352 A1)
- Approved Thrall/Noble v3 and Warden v4 as workable concepts. No turnaround/model approval implied. Past attire undecided; black high-collared sample saved unchanged locally in `build/art-references/court-attire` with hash/provenance, not public production art.

## 2026-12-02 – ChatGPT (withered Warden concept, #352 A1)
- Did: new human-like Warden proposal: sunken hungry face, sparse grey hair, wasted coherent anatomy, worn/repaired Court dress, corroded armour and a hand at the surviving clasp. Earlier Wardens retained unchanged. Exact built-in prompt/reference/output hashes and gallery supplied.
- Review: owner commissioned this new direction, not approved the resulting painting. Former duties/dormancy/dialogue remain proposals. Thrall/Noble unchanged, no live models/rules/saves.
- Checks: source/hash verification, 10 gallery checks and 5 native Mobile checks / four phone-size dark-light captures pass; clean stderr/private desktop. Owner art and physical iPhone review remain. `docs/court-warden-withered.md`.

## 2026-12-02 – ChatGPT (Thrall/Noble obscured faces, #352 A1)
- Did: two new full-body three-quarter edits with hollow eye recesses and facial structure erased by wrong renewal, keeping v2 body/clothing direction. Earlier PNGs retained unchanged; exact prompts/reference/output hashes and comparison gallery supplied.
- Review: v2 body/clothing approval remains; v3 face approval pending. Warden stays held, with a more human-like face as the owner's intended distinction. No Warden revision or live change.
- Checks: source/hash verification, 10 gallery and 6 native Mobile checks / four phone-size dark-light captures pass, clean stderr/private desktop. See `docs/court-vampires-obscured-faces.md`.

## 2026-12-02 – Owner (Court concept review, #352 A1)
- Approved the v2 Thrall and Noble concepts. Warden direction needs further thought; hold further Warden revisions. No turnaround/model/gameplay approval implied. Source PNGs unchanged.

## 2026-12-02 – ChatGPT (Court imperfect renewal revision, #352 A1)
- Did: repainted the three present-day Court survivors with asymmetric failed renewal and centuries of deterioration. Thrall: wasted crooked frame, split collar; Noble: excessive regrowth and finery scraps; Warden: missing corroded armour and poorly restored flesh. V1 paintings remain byte-identical. Transparent single-character three-quarter v2 sources/prompts/hashes and comparison gallery supplied.
- Checks: 28 source/hash verification, 10 browser and 7 native Mobile checks / four dark-light phone-size captures pass; private desktop, clean stderr. Owner art and physical iPhone review remain.
- Next: owner feedback before turnarounds/model approval. 500–800 years is a supported working range, not a precise canonical date. Read `docs/court-vampires-imperfect-renewal.md`. No gameplay or live bindings changed.

## 2026-12-02 – ChatGPT (Court vampire concept trio, #352 A1)
- Did: original transparent full-body three-quarter Court Thrall, Blood-starved Noble and Pale Warden paintings, with retained initials, exact prompts/hashes and review gallery. Shared bronze/linen/oxblood Court culture; hunched servant, starving courtier and upright officer silhouettes. No live bindings.
- Checks: 22 first-intake source checks, 10 Edge gallery checks, 7 native Mobile checks / 4 dark-light phone-size captures. Native private desktop stayed off foreground, stderr clean. Source alpha composited correctly; do not treat near-opaque generated bodies as production material or reconstruction mask certification.
- Next: owner concept review, then approved turnarounds and metric scale before models/animations/audio. Read `docs/court-vampire-concepts.md`. No approval inferred from generation prompt wording.

## 2026-12-02 – Claude (Execution Halls playtest: soft mist, veiled blood)
- Did: owner played the private Execution save and loved the look and music. Fixed their two quick points: the exploration mist (`art/effects/exploration-mist-v1/mist.gdshader`) now reads the depth texture and fades over its last 0.45 m before walls, steps, props and floor, so its sheets no longer cut hard light lines (every area); floor blood decals draw under the mist again (`render_priority = -1`). `tools/execution_blood/live_check.gd` 143 checks pass with native captures.
- Next: the owner's remaining notes are listed in `docs/jail-and-execution-direction.md` ("Owner playtest"): 3D ceiling dressings, torch flame, rubble texture, goblin animations, boss-fight proposals (bigger fading danger border, combat area, varied wind-up answers, push into spikes) and torture chambers along the approach.
- Watch out: the mist depth read costs a little on phones; check on a real iPhone.

## 2026-12-02 – Claude (the past city: crossing the portal, first slice)
- Did: owner chose rule B (carried out) and approved the other recommendations, then "build it". The opened archway now leads to the living city's Square (area `past`, safe). Its map (`past_city_screen.gd`) offers the Sanctuary (free, heals everything incl. injuries), a lodging house (12g, injuries stay), a stall (same gold), the errand "Medicine for the Lower Ward" (under-streets, guarded door, +40g) and a repeatable outer-ward patrol, plus the archway home. Beaten in the past: the watch carries those who were standing to the Sanctuary, the mission is failed and its finds lost (`_carried_out`). The Warden stays gone once the portal is open. Saved in `CampState.past`. `tools/past_city_check.gd`.
- Next: owner playtest; ChatGPT art (#352, including the painted city map); then chapter 2 and the donor reveal (H03–H06), designed first.
- Watch out: the city map is a list until its painting arrives. Missions use borrowed City/Jail looks and City creatures. The Square counts as lit (like a Hollows glow pocket): no oil burns there.
## 2026-12-02 – ChatGPT (painted surfaces Batch 2, #350)
- Did: fifteen original square paintings, 512px import/material candidates and a raw-repeat gallery for Hollows/Grove, Galleries, Reservoir, City and deep/shallow water. Exact built-in prompts, unchanged output/reference hashes retained. Water candidates reuse the unchanged existing shader and motion defaults. No live bindings or older art changed.
- Checks: 62 source, 98 headless, 128 native Mobile/30 captures, 13 browser and 10 catalogue checks pass. Private desktop remained off foreground; native stderr clean.
- Next: Claude repairs derived seams (City vertical joins strongest), matches Galleries base/variant edges jointly and verifies Reservoir tide-line joins; integrate themes/full-face UVs, review water sampling and run final density audit. Owner art and physical iPhone review remain. Read `docs/painted-surfaces-batch2.md`.

## 2026-12-02 – ChatGPT (compact portal rules and opening chapter, #305/#122)
- Did: wrote `docs/past-city-expedition-rules.md` and `docs/past-city-opening-chapter.md`, linked from Claude's crossing proposal and the approved story. Builds on the recorded carried-out rescue choice; recommends finite one-per-story-mission-cycle renewal, no rescue stat bonus, entry-gear retention, incapacitation in past-city combat, surface roster changes and normal surface level resets. All new details are proposals.
- Opening: four overview sites, attendant/mother-and-baby/civic worker, optional first renewal, one lower-channels rescue mission, and success/withdrawal/defeat outcomes. It establishes benefit and relationships before later donor discovery. Defers repeatable patrols, new market economy and later chapters.
- Next: review compact contract (especially permanent death and recovery/loss rules), then scope implementation. No runtime, assets, character stats or save schema changed.
- Watch out: existing one-time Acolyte opening and carried-out decision are approved; suggested +2 HP, service costs, recipient rules and fail-forward bookkeeping are not. Do not conflate this chapter design with a playable build or start later chapters from it.

## 2026-12-02 – Claude (Execution Halls blood decals; enemy painted grain, #339/#350)
- Did: the three approved blood decals are live in the Execution Halls: `scripts/execution_dressing.gd` (theme dresser) lays pools across the arena, drag trails down the approach (tails into the arena) and wall smears, as alpha quads (runtime copies by `tools/execution_blood/make_decals.py`). Floor blood draws after the low mist. Looks only. Also: enemy, leader, rat and party-figure palettes now use the 512 px painted grain (062b5e4b). Docs: `docs/execution-blood-tiles.md`, `docs/texture-sharpness-audit.md`.
- Checks: `tools/execution_blood/live_check.gd` 143 checks with native captures; area_network, enemy_models, named_elites, named_cast pass.
- Next: arena props (block, gallows, racks) still wait for the owner's layout. Please add to AGENTS.md: "Flat-colour props and creatures use `art/materials/painted-grain-v1/grain.png` (512 px, smooth) as detail grain; Execution blood decals: `scripts/execution_dressing.gd`."
- Watch out: decals are plain quads, not Godot Decal nodes (Mobile renderer). Old `grain-floor1.png` is unused by live materials but kept.

## 2026-12-02 – Claude (vampires and blood; past-city crossing design; art request)
- Did: the Court's vampires smell blood. They go for a bleeding hero past any guard, bite +2 harder for it, and every bite that lands leaves a bleed. Gravewax hides the scent (`Companion.smells_of_blood`). The Undercroft is now trap ground: 14 spiked wall faces (`Spikes.MOST_IN`), more trap rooms (Challenges "undercroft"), and two bleeding traps (razor wire, slotted floor; new `EventOutcome.bleed`). Bleeding there can stir its vampires from afar (main `_smelt_blood`). `tools/city_temple_check.gd` covers it.
- Did: `docs/past-city-crossing-design.md`, a proposal for crossing the portal (city map, missions, Sanctuary vs lodging recovery, chapters, failure rules, saves, first slice) with five owner decisions. `docs/ruined-city-and-past-art-brief.md`, the art request for ChatGPT (vampires, Undercroft traps/surfaces, finds, district surfaces, archway; past-city concepts only).
- Next: owner decisions on the crossing design, then build its first slice; ChatGPT works the art brief.
- Watch out: trap/vampire numbers are first guesses. The past-city design is not approved; don't build later chapters from it yet.
## 2026-12-02 – ChatGPT (painted surfaces Batch 1, #350)
- Did: all 12 source paintings: Mines wall/floor/ceiling; Jail wall/worn/floor/ceiling; Fortress wall/timber/floor/ceiling; Execution vault lining. Unchanged square built-in PNGs and candidate StandardMaterial3D in art/textures/painted-batch1-v1; imports limited to512, mipmapped, linear, opaque, repeating. Old art retained. Exact prompts/hashes/reference and variant lineage plus two initial wall trials in art/source/painted-batch1-v1.
- Review: art/concepts/painted-batch1-v1/inspector.html; docs/painted-surfaces-batch1.md. No bitmap edits or theme/UV/gameplay/save changes. New art review remains.
- Validation: 53 source checks, 72 headless Godot, 96 native /24 neutral-warm captures, 12 headless gallery checks; catalogue regressions pass. Native private desktop never displayed/foreground; evidence build/local-painted-batch1-v1. All paintings/repeats visually inspected.
- Next (Claude): minimum-error-cut repair on derived runtime siblings; JOINTLY preserve base/variant borders (not byte-matched by imagegen), repeat-test both axes and alternating tiles; full-face wall UVs2m×2.4m and floor/ceiling2m×2m; density audit. Do not mark raw sources seamless. #350 remains open for integration, Batch2 and other work.

## 2026-12-02 – Claude (the ruined city's quest: The Sealed Temple, beat map R02–R05)
- Did: arriving in the Buried City starts "The Sealed Temple" (its line is added under the arrival card). Four new City side areas: the Court's Undercroft (vampires), the Keepers' Watch and the Public Infirmary each hold one guarded find (preservation ledgers, boundary controls, routing records; `QuestPackage.area` places them). With all three, the Temple Precinct unseals: a lair with the Pale Warden, and the existing three-Acolyte portal gate, now placed there. Opening it resolves the quest; the portal shows the living city but can't be entered yet. New Court vampires (tactic VAMPIRE: bites that land heal it, light dazzles it, the Warden calls a thrall when badly hurt). An Acolyte always waits by the fire while the quest is open (DESIGN promised it). New `tools/city_temple_check.gd`.
- Next: owner playtest; art for the districts, the vampires (fallen-explorer stand-in for all three) and the temple; the past-city rules before the portal can be crossed; Vael/wizard camp reactions to the finds.
- Watch out: the districts borrow the Jail, Cavern and City looks. Packages with `area` go only to that area; existing depth-ranged packages are unchanged (main path only). The #350 painted-grain edits in the tree belong to another session and were left out of this commit.

## 2026-12-02 – ChatGPT (past-city cultural direction, #305/#122)
- Did: recorded the owner's accepted Roman-influenced fantasy direction in `docs/approved-relic-story.md`: warm stone/bronze civic renewal, public treatment spaces and mosaics over older dark Keeper foundations, with richer Court styling. Antiquity-inspired clothing and longevity obstructing succession guide future characters.
- Next: develop individual city/NPC concepts from this direction, coordinated with existing retained City assets and the painted-surface brief.
- Watch out: working cultural direction only, not individual art/model approval or replacement commission. Keep the inhabited past desirable and the deepest origins uncertain; Ma'habre/Don't Starve are atmosphere references. Left other active gameplay/material/design edits untouched.

## 2026-12-02 – Claude (painted grain for flat-colour props, #350)
- Did: new seamless 512 px grain `art/materials/painted-grain-v1/grain.png` (`tools/art/build_painted_grain.py`), smooth filtering + mipmaps, about 256 px/m at the existing 2 m world repeat. It replaces the 64 px sharp KayKit grain in every flat-colour prop library (cave growth, mine, fortress/waterworks, traps/sites, shrines, expedition, transitions, bone decor, KayKit pilot). Audit records `grain_px_per_m`; section added to `docs/texture-sharpness-audit.md`.
- Checks: kaykit_pilot_check, models_3d_check, area_network_check pass; native audit re-run clean. `tools/bone_decor/check.gd` expectation updated (it runs only in its own review project).
- Next: enemy palettes still use the old grain (later enemy pass). Walls/floors wait on ChatGPT's batch 1. Please add to AGENTS.md (left alone: another edit was in progress): "Flat-colour props use `art/materials/painted-grain-v1/grain.png` (512 px, smooth) as their detail grain; don't point new props at the old 64 px grain."
- Watch out: old grain `art/third-party/kaykit-dungeon-remastered/grain-floor1.png` is still used by enemies; don't delete it.

## 2026-12-02 – Claude (painted everywhere: decision, brief, Execution ceiling, #350)
- Owner decided: every area gets the painted 512 px look (about 170–260 px/m, smooth filtering). Tracked in #350.
- Did: brief for ChatGPT `docs/painted-surfaces-brief.md`. Batch 1: Mines, Jail, Fortress, Execution vault ceiling. Batch 2: Hollows/Grove, Galleries, Reservoir, City, water. The Execution Halls ceiling is now darkened stained masonry (`art/textures/execution-blood-v1/vault-ceiling.tres`, 256 px/m) until the painted vault arrives; `area_network_check` checks it.
- Next: **ChatGPT** paints batch 1 per the brief (new folders, unmodified PNGs, 512 px imports, full-face wall scale 2 m × 2.4 m). Claude: convert flat-swatch props to vertex colour + grain; hook up the surface sets as they land; re-run the audit.
- Watch out: don't edit or delete the old 64/128 px textures; other things may still reference them.

## 2026-12-02 – ChatGPT (approved severance rule, #305/#122)
- Did: recorded the owner's explicit approval: lasting gains remain, sacrifices remain, severance stops future support without rewriting the past. Clarified completed repair/stat gains versus ongoing renewal versus dependent life in `docs/approved-relic-story.md`; linked the clarification into DESIGN and the playable map.
- Also preserved: owner direction on tempting surviving-character permanent buffs, initially hidden personal costs (mother/baby example need not become a rescue), escalating donor/companion costs and proposed bounded mission progression. Numerical values, sacrifice/consent rules and defeat-to-overview mechanics remain open.
- Next: design renewal opportunities and the portal defeat/recovery contract before implementing them.
- Watch out: severance does not cure dependence, refund donor losses, resurrect sacrifices or strip completed upgrades. No live mechanics, character stats, saves or assets changed.

## 2026-12-02 – Claude (texture sharpness audit)
- Did: `tools/texture_audit/audit.gd` measures texture pixels per metre (or vertex-colour points per metre) for every surface the real level builds, in all 12 areas, plus wall/long-view captures on the hidden desktop. Report: `docs/texture-sharpness-audit.md`.
- Found: three tiers of walls and floors. The Mines and Jail are at 12 px/m (64 px sharp, box-atlas walls) and the Fortress at 25. The deeper-cave family (Hollows, Grove, Galleries, Reservoir, City) is at about 60 px/m sharp. The painted 512 px set (Damp, Cavern, Rest, Execution) is at 170–256 px/m smooth. The Execution Halls ceiling is still the Jail's 64 px one. Flat-swatch props match the old tier.
- Next: owner picks the target (recommended: the painted 512 px look). Then ChatGPT paints 512 px sets for Mines/Jail/Fortress first, then the deeper-cave family; Claude converts flat-swatch props to vertex colour + grain and fixes the Execution ceiling.
- Watch out: no game files changed by the audit.

## 2026-12-02 – ChatGPT (playable story beat map, #305/#122)
- Did: added `docs/playable-story-beat-map.md`, linked from the approved story and DESIGN. Maps present descent, ruined-city investigations, living-city recovery/reveal/siege, fixed burial and present sanctuary finale to player activities, evidence and consequences. Includes proposed overview states, recurring roles and cross-expedition continuity requirements.
- Next: owner review; settle recovery and portal expedition contracts, then scope implementation tasks. H01–H07 is a suggested paper-design slice of benefit, donor discovery and informed reuse.
- Watch out: this is a proposed delivery map, not new approved mechanics or built quests. Preserve optional side routes, full-Acolyte once-only opening/any-party later access, fixed fall, meaningful sanctuary survivors, underground level continuity and surface level-1 departures. No runtime, assets or saves changed.

## 2026-12-02 – Claude (Execution Halls theme, #339)
- Did: `themes/execution-halls.tres` gives the Execution Halls their own look: blood-stained masonry walls (one tile per wall face) and flagstone floor from `art/textures/execution-blood-v1`, the Jail ceiling, stone stairs. It keeps the Fortress hall doors and barred gate with new wording. Main `EXECUTION_THEME` is picked when `_area == "execution"`.
- Validation: `area_network_check` passes with a new theme check; `tools/execution_blood/live_check.gd` native first-person captures (`build/local-execution-blood-v1/live`).
- Next: owner look in game; decals (pool, dragged stain, smear) need a Mobile-safe overlay; arena composition still waits for the owner.
- Watch out: the default dresser still runs there, and no arena props are placed.
## 2026-12-02 – ChatGPT (Surveyors’ climb and builders, #348)
- Did: four original built-in image_gen paintings in art/source/surveyors-builders-v1: old-peg climb, secured-rope reference, Hob and Wenna. Whole transparent three-quarter subjects; exact prompts/immutable hashes/reference lineage retained. Source-only gallery: art/concepts/surveyors-builders-v1/inspector.html; handoff: docs/surveyors-climb-and-builders.md. New artwork awaits owner review.
- Climb: one cracked rock foundation with six pegs (two broken), survey marks and upper ring; secured variant adds rope. Author ONE measured foundation plus rope, not independent state reconstructions. Gate rules, saved state and real Cavern wall/roof/floor remain authoritative.
- Builders: proposed distinct adult worker appearances (stockier rust/ochre Hob, leaner slate-blue Wenna). No backstory, class, stats, portrait sets or live escort assignment. If following/walking, coordinate rigged character production after approval; a fixed sculpt is only a foundation.
- Validation: 35 source/hash/alpha/framing checks, 10 isolated headless gallery checks and 10 catalogue regressions pass. All four paintings inspected on dark/light previews; no visible owner browser/profile used. No Godot tests needed for ignored source art.
- Next: owner source review, then coordinated Claude conversion. Existing main gameplay edits, #347 supply/blood work and #339 seamless tiles are untouched; no duplicate model or material production.

## 2026-12-02 – Claude (seamless Execution Halls blood tiles, #339)
- Did: made seamless runtime tiles of #339's blood-stained masonry and flagstones in `art/textures/execution-blood-v1` (PNG + opaque repeating materials). `tools/execution_blood/make_seamless.py` joins each edge pair along a minimum-error cut (mostly along mortar joints) and evens out the edge brightness. Seam steps went from 1.5–2.2 to 0.8–1.1. Sources unchanged. Doc `docs/execution-blood-tiles.md`; registry notes updated.
- Validation: `tools/execution_blood/check.gd` 14/0 headless; native Mobile tiled wall/floor captures on the hidden desktop (`build/local-execution-blood-v1/native`).
- Next: an Execution Halls theme using them (they still borrow the Fortress look); decals need a Mobile-safe overlay approach. Arena layout still waits for the owner.
- Watch out: not bound anywhere yet.

## 2026-12-02 – ChatGPT (approved relic and past-city story, #305/#122)
- Did: recorded the owner's approved direction in `docs/approved-relic-story.md`, linked it from DESIGN/AGENTS and marked the earlier `portal-and-past-city.md` proposal superseded where different. Preserved faction motives, donor amplification/corruption, Keeper longevity, Vael/wizard contrast, recovery-before-reveal, fixed burial/individual survivors, inner-sanctuary temporal prison and present finale.
- Next: weave revelations into playable quests, recovery, NPC relationships and changing city overview states; scope implementation separately.
- Watch out: approval is narrative direction, not implemented mechanics. Names, exact extraction costs, portal expedition/death rules, survivor accounting and final encounters/endings remain open. Third faction is shared-access advocacy, not an approved awakening cult; relic is connected to the god, not simply the whole sleeper. No runtime/assets/save changes.

## 2026-12-02 – Claude (Buried City ruins and waterworks pieces in 3D, #343/#345)
- Did: converted the six ruined City paintings (#343) and #345's roof, valve and culvert into `art/props/buried-city-v1` (local TripoSG, Blender finisher `tools/city_props_3d/finish_meshes.py`, scenes from `write_scenes.py`). Bound them: Buried City shut/opened doors and fallen-stone streets (`themes/buried-city.tres`); boundary stones, doorsteps, fallen roofs and one plaza fountain per floor (`scripts/city_dressing.gd`); valve and culvert against Galleries room walls (`scripts/galleries.gd` `ROOM_WALL_PIECES`). The doorway frame fills the 2 m cell and the door leaf is fitted to its ray-measured aperture on one hinge line (`doorway.gd`, `state` closed/open). Registry updated (8 new prop rows, 9 sources marked converted); doc `docs/buried-city-props-3d.md`.
- Validation: `tools/city_props_3d/check.gd` headless 703/0; native Mobile on the hidden desktop 731/0, 29 captures (`build/local-city-v1/native`). `city_check`, `city_creatures_check`, `descent_finish_check` pass.
- Next: owner review of the models and placement. Cleaner City sources stay unconverted for later story use. City equipment icons still wait for the owner's list (#343).
- Watch out: looks only; door, blockage and travel rules are unchanged, and the painted silt doesn't narrow passages. city_check's "resources still in use at exit" is music still playing when the test quits.

## 2026-12-02 – Claude (owner review of the story props)
- Did: recorded the owner's review: the lower water gate and goblin stash 3D models are approved; the seated keeper stays as an interim static figure. Registry approvals and `docs/story-props-3d.md` updated.
- Next: #346: if the keeper ever moves around, make a rigged keeper model animated into the seated/lying pose (keep the sculpt as fallback).
- Watch out: nothing new.
## 2026-12-02 – ChatGPT (supply icons and Execution blood materials)
- Did: three original built-in image_gen supply pictures in art/items/supplies-v2 (128/direct64). Climbing spike, Bottled Echo and Gravewax resources change only their icon texture paths; descriptions, values, timings and all nonvisual fields verified unchanged. Original borrowed images retained. New art awaits owner review.
- Blood: two built-in edits retain #339's heavy oxblood staining and original PNGs. New raw albedos still have differing edges; art/textures/execution-blood-v1 supplies opaque periodic ShaderMaterials (four gradient-filtered samples, 12% seam bands, mipmaps). Use the materials, not plain repeating PNGs. Native repeats and lit corner expose softened/blended joints. No ALPHA, emission, animation or runtime assignment; final arena composition remains held.
- Provenance/review: art/source/supplies-blood-v1/generation.json; art/concepts/supplies-blood-v1/inspector.html; docs/supplies-and-execution-blood-art.md. PNG masters unchanged. Selected native captures retained in gallery; full evidence in build/local-supplies-blood-v1.
- Validation: 33 package/hash/field checks (39 with wiring), 42 headless Godot, 71 native / 21 captures, 10 headless gallery and 10 catalogue tests. GPU one-sided boundary probes agree within one encoded colour step on both axes; untreated controls show larger jumps. Private desktop exit 0, never foreground; owner saves untouched. No physical iPhone test.
- Next: owner source/material review, then Claude's coordinated material integration when arena layout is approved. City equipment still waits for its item list; no parallel model or gameplay work.

## 2026-12-02 – Claude (story props in 3D: water gate, wounded keeper, goblin stash, #341/#343)
- Did: converted #341's lower water gate and seated keeper and #343's closed/searched goblin stash into `art/props/story-props-3d-v1` and bound them: `quest_lower_gate.tres` (and `tools/story/build_packages.gd`), `quest_keeper.tres` (replacing the borrowed fallen traveller), `chest_goblin_stash.tres`. The stash is one scene with both models and the container `state` API, so looted stashes show searched; `Main.DAMP_PROPS` maps the new path to the wet stash too. TripoSG shattered the gate (160–300 separate shells over four seeds and octree 9), so its shape is authored in Blender from bevelled blocks (`tools/story_props_3d/build_gate.py`) with per-piece colours measured from the painting. Keeper uses a new plain matte surface (`plain.tres`). Old scenes retained. Registry updated; doc `docs/story-props-3d.md`.
- Validation: `tools/story_props_3d/check.gd` headless 54/0; native Mobile on the hidden desktop 71/0 with 17 captures (`build/local-story-props-v1/native`). `damp_sites_check`, `quest_sites_check`, `event_prep_check` pass.
- Next: owner review of the three models (the gate's carved meander pattern isn't modelled). #343's City structures still need a measured door aperture before conversion; #343 stays open for City icons.
- Watch out: the keeper's package cell has no wall beside it, so she sits mid-cell facing the entrance (+Z); not rigged.

## 2026-12-01 – ChatGPT (architectural source approval, PR #345)
- Owner approved the collapsed City roof, corroded waterworks valve and silt-choked culvert 2D sources. Recorded approval in manifest, catalogue, gallery and handoff. Selected PNG hashes remain unchanged; the unselected valve trial is not approved.
- Next: coordinated Claude conversion; model, placement and gameplay review remain separate. City equipment icons still wait for a specific list (#343).

## 2026-12-01 – ChatGPT (City and waterworks architectural sources)

Owner selected another 2D batch. Added three original built-in image_gen
paintings for outstanding production-brief directions: collapsed City roof,
corroded valve assembly and silt-choked culvert. One complete three-quarter
object per alpha PNG. Source proposals only; approval and Claude conversion
remain. No live models, placements, interactions, routes, equipment or saves
changed. City icon stage still waits for a specific item list (#343).

Exact prompts, paths/hashes, selected metadata and retained unselected valve
framing trial: `art/source/regional-architecture-v1/generation.json`.
Offline gallery: `art/concepts/regional-architecture-v1/inspector.html`.
Handoff: `docs/regional-architecture-sources.md`. Existing sources preserved.
27 source checks, 9 isolated headless gallery checks and 10 catalogue tests pass;
all three selected paintings inspected on light/dark backgrounds.

## 2026-12-01 – Claude (Execution Halls props in 3D, #339)
- Did: converted #339's five approved prop paintings with local TripoSG + `tools/execution_props/finish_meshes.py` into `art/props/execution-halls-v1`: execution block, gallows (stretched 20% taller so the noose clears a 2.4 m room), pike fixture, tool rack, and a 1 m modular blood gutter (exact length, flat centred ends). One opaque shared Wood/Iron/Stone draw each, 2,396–3,000 tris, painted blood carried in vertex colour. New: colour is projected from each painting's fitted viewpoint (turn/elevation matching the painted outline), which fixed red smearing over the gutter's stone rim; no smoothing pass for hard-edged pieces. Registry rows added (action `place_when_arena_approved`), source rows marked converted. Doc: `docs/execution-halls-props-3d.md`.
- Validation: `tools/execution_props/check.gd` headless 62/0; native Mobile on the hidden desktop 83/0 with 21 captures (`build/local-execution-props-v1/native`, with raws, masters and clay renders). Catalogue tests 10/10.
- Next: owner review of the models; placement once the Execution Halls arena is decided. The six #339 characters need a rigging/animation plan agreed between Claude and ChatGPT; the blood wall/floor textures need seam repair.
- Watch out: in Bash, `export APPDATA=<private dir>` for Godot checks also hides Python's user site-packages (Pillow) in the same shell; set it only on the Godot command.

## 2026-12-01 – Claude (shoves, spiked walls, bleeding and the four ideas-list items, #182–#186)
- Did: brutes (goblin brute, root brute, Executioner) shove: a marked-tile move that drives the party back a cell on the board (or slams it into the wall: rock bruises, spikes cut and bleed) and throws the front hero back on the stage. Spiked walls (`scripts/spikes.gd`) in the Fortress, Jail and Execution Halls. A general bleed on Companion (dressing/Mend/rest stop it). New items: climbing spike, bottled echo, gravewax (all at the merchant) and the Sin-eating prayer (tome, floor 2). New `tools/push_and_items_check.gd` (26 checks); full suite run.
- Next: owner playtest; art for spikes, the three items (stand-in icons reuse the pick, brew flask and votive candle) and a shove gesture (uses "heavy" for now).
- Watch out: SupplyItem effects are 14–16 (enum append; the summary's old note that CALM was 14 was wrong: it's 13). Floors built before this have no spikes until a new expedition rebuilds them.

## 2026-12-01 – Claude (the Pathfinders' gate: the surveyors' climb, #305)
- Did: `Gates.GATES["climb"]` in the Cavern: three Scouts climb it once (20 time) for a silver-tier cache; afterwards any party can climb home from it (ends the expedition). Gate props now stand at `map.floor_y` (the Cavern's heights). Stand-in look only (dark crack, pegs, rope). New `tools/scout_climb_check.gd`; gates/area-network/challenges/formations/cavern-terrain checks pass.
- Next: art for the climb (a real crack-and-pegs wall piece); owner playtest.
- Watch out: the portal story outline is `docs/portal-and-past-city.md`, awaiting owner answers.

## 2026-12-01 – Claude (safeguards audit, #188)
- Did: audited the #188 checklist against the live game: `docs/safeguards-audit.md`. One real loophole fixed: retreating reset a fight (fresh or full-strength group), while kills before the retreat still paid purses, mastery, contract counts and journal kills. Now the room keeps only the starting group's survivors (summons and fled foes dropped); if none survive, it's clear. Owner decision: wanderers' purses ×0.34, chest gold doubled (common 6+4/floor, silver 20+10, gilded 60+24). Everything else was already safe (reasons in the doc). New `tools/safeguards_check.gd`.
- Next: owner playtest; when the brainstorm items (spike, Echo, Gravewax, strain prayer) are built, follow the rules at the end of the audit.
- Watch out: after a retreat, the remembered room counts as a set group, so a Scout no longer "hears it first" (they know you're there). Lairs, elites, gates, the King and the opening still reset as before.

## 2026-12-01 – Claude (Rest Area camp quest, #189)
- Did: the Rest Area is bare until established: meagre fire (`data/events/refuge_bare.tres`), no store, no scouts' route; the Overlook's Mine target offers the way back to camp. Garran's Routes tab funds the camp (120 gold, coal ×3, spider silk ×2); builders Hob and Wenna follow the next expedition (HUD line above the cards), can be struck by blows aimed at the back row or reaching (35%), heal on any rest, and establish the camp on reaching the Rest Area. A death ends the escort (rehire 40 gold); a wipe loses them. New `tools/rest_camp_check.gd`; batch, damp_and_rest and the native cavern_live fixture updated for the new rule.
- Next: owner playtest of the escort and the numbers. Builders have no art yet (text only); a later art task could add two worker figures following and a built-up Overlook.
- Watch out: older saves with `rest_secured` lose the Rest Area route until the camp is built (owner wanted the quest). `tools/cavern_live_check.gd` (native fixture, not in run_checks) now sets the camp established and leaves the Overlook by "onward"; it wasn't rerun here.

## 2026-12-01 – ChatGPT (ruined City siblings; originals retained, #343 / PR #344)
- Owner direction: make the City assets visibly damaged/partly buried, and explicitly KEEP the cleaner originals because they may be reused later in the story. No particular future story assignment inferred. Equipment icons still wait for the specific item list.
- Did: six built-in image_gen sibling edits in art/source/city-ruined-v2 with missing mass, collapse, rot, eroded motifs and attached dry sediment. Original PNGs/prompts/reference/output hashes retained. Comparison gallery: art/concepts/city-ruined-v2/inspector.html; handoff: docs/city-ruined-variants.md. Registry now selects the ruined source proposals and links cleaner alternatives. All eight prior stash-city PNGs remain unchanged; no files deleted, moved, renamed or overwritten. No model/live/rule changes.
- Next: source review and one coordinated Claude conversion pass, retaining both appearance families. Frame/leaf/step still need metric fitting; sediment does not imply changed collision, digging or traversal. Rebuild current source selection with register_ruined.py after the initial register.py. Tiny pitting belongs in materials, broad missing mass in geometry.
- Validation: 65 ruined-source/preservation checks, 75 earlier-source checks, 12 isolated headless comparison-gallery checks and 10 catalogue regressions pass. Six new masters and light-background gallery visually inspected. Captures: build/local-city-ruined-v2; no visible browser or owner profile used. All eight earlier PNG hashes match, with no original source-folder diff.

## 2026-12-01 – ChatGPT (stash repaint and City structural sources, #343)
- Did: built-in image_gen painted eight whole-object transparent three-quarter sources in art/source/stash-city-v1: stash closed/searched plus City doorway frame/lintel, separate door leaf, doorstep, fallen masonry, dry fountain and boundary stone. Exact prompts, reference/output hashes and original PNG bytes retained. Stash simplifies frayed leather/cords into broad solid folds/straps and a bone fixed to its post. City follows existing limestone/buff-plaster colours and a shared stepped geometric motif. Gallery: art/concepts/stash-city-v1/inspector.html; handoff: docs/stash-city-source-art.md.
- Owner decision: City equipment icons must WAIT for a specific item list (explicit answer during this task). None generated; no gear definitions, stats, bindings or modifier ideas invented. #343 stays open for this pending stage.
- Registry: stash moves to model_from_source; six distinct City source records added. No 3D models, live placements, rules or save changes. Existing carvings, surfaces, stash originals/raw trial and prior PRs #340/#342 remain separate and unchanged.
- Validation: 75 source/reference/hash/alpha/framing checks, 12 isolated headless Edge gallery checks and 10 catalogue regressions pass. All eight paintings visually inspected; private captures: build/local-stash-city-v1. No visible browser or owner profile used.
- Next: owner source review and one coordinated Claude conversion pass. Stash paintings are appearance references for one common model; frame/leaf/step are not a registered metric kit and must share a measured clear aperture/hinge axis. Preserve actual passage/save/search authority. City icons resume only after the item list arrives; no further prompt is needed meanwhile.

## 2026-12-01 – Claude (owner decisions on the open design issues)
- Did: recorded the owner's answers in DESIGN.md "Owner decisions — 2026-12-01" and commented them on #305, #201, #181, #197–#200, #222, #182, #183, #186, #188 and #189. Highlights: Scout gate = hidden climb; Soldier gate beyond the portal; portal in the heart of the ruined city, opened by a quest (city/outskirts dungeons, then the temple); beyond it a populated past version of the city where humans (dark arts, vampirism), dark elves and a third faction fight over the relic. Vessa/Orren/Iven approved, Sael held for the end game. Portraits for Branna/Nessa/Maelin go to ChatGPT; Rook reuses fixer-a. End-game spells = blood magic paid in companions' health; spell-granting only on specific unique items. Climbing spike, Bottled Echo (hit scares, miss lures), Gravewax (bleeding only), an Acolyte strain-transfer prayer (darker name; Sin-eating suggested). Underground camps: meagre rest until established by an invest-then-escort-two-builders quest.
- Next: ChatGPT: portraits #197–#199. Claude: #188 safeguard audit; #189 underground camp quest; the four item/prayer ideas; the Scout hidden-climb gate.
- Watch out: the owner mentioned "the dark elf knight concept" for Sael; no such concept was found in the repo (only the #131 dark elf man/woman portraits and the spearman), so it is being confirmed with the owner.

## 2026-12-01 – ChatGPT (owner-approved Jail character feedback, #339 / PR #340)
- Decision: owner approves selected source art, diseased/undead Shackled skin, cadaverous grey-green Executioner skin and The Caged's new hostile skeletal direction. The Executioner is the confirmed name and Jail special boss, replacing Headsman as the current display name. The existing Execution Halls lair remains off the Jail; no route move requested.
- Did: three built-in image_gen revisions in art/source/jail-execution-sharp-v3; exact prompts/reference/output hashes retained. The Caged now stands hunched and reaches beneath the spiked head cage; skull replaces living face, stool removed. The passive witness/conversation proposal is superseded. Selected sixteen-piece gallery and registry updated; older sources retained unchanged and linked. No models/live enemy rules or bindings changed.
- Next: one coordinated conversion/rigging/integration pass with Claude using these approved sources, including live names/copy. Keep The Caged hostile; do not restore the prisoner conversation proposal. Current runtime Executioner placeholder is a goblin; appearance approval does not define new undead combat rules. False King's story role remains open. Blood tile seam repair still required before runtime tiling.
- Validation: 148 source checks, 15 headless gallery checks and 10 catalogue regressions pass. Review: art/concepts/jail-execution-sharp-v2/inspector.html; handoff: docs/jail-execution-sharp-art.md. Owner model review/physical iPhone remain later.

## 2026-12-01 – ChatGPT (sharper Jail/Execution source art, #339)
- Did: six character revisions restore long tapered metal and spikes; five modular Execution props (block, gallows, pikes, rack, gutter), two opaque blood/stone albedo candidates and three alpha decals. Built-in image_gen originals/prompts/reference and output hashes in art/source/jail-execution-sharp-v2. Six accepted older plates retained unchanged. Gallery: art/concepts/jail-execution-sharp-v2/inspector.html; handoff: docs/jail-execution-sharp-art.md. Added sixteen truthful source-stage catalogue records. No models, live bindings, rules or arena layout changed.
- Next: owner source/style review, then one coordinated Claude conversion pass; character anatomy/rig/held props require the existing animation contracts. Preserve long spike silhouettes with solid deliberate geometry; check cage, rope loop, rack separation and gutter cavity. Keep normal bodies opaque. Avoid duplicate parallel modelling (#337/#338 decision).
- Validation: 145 immutable source/reference/alpha/framing checks, 15 isolated headless Edge gallery checks and 10 catalogue regressions pass. Captures: build/local-execution-art-v2. No visible browser or owner profile used; no runtime tests needed for source-only delivery.
- Watch out: wall/floor masters are not certified seamless; repeat previews expose boundary masonry/stain discontinuities. Repair before runtime tiling or use bounded panels. Alpha decals stay 2D, not model-generation inputs; choose Mobile-supported receiving materials. New visual sources await owner review; Witness/False King identity/hostility and final arena/boss rules remain undecided. Floor water-grate and living wounded elf art in Claude's note below are separate work, untouched here.

## 2026-12-01 – ChatGPT (two story-prop source paintings, #341)
- Did: built-in image_gen painted art/source/story-props-3d-v1/lower-water-gate.png and wounded-keeper-seated.png, whole/three-quarter/transparent sources for Claude's local TripoSG conversion. Gate is a room-floor grate in carved stone, with no water. Keeper matches the approved map-reading portrait, seated with left hand across to right ribs, right hand on thigh and arrow case on her right side. Compact hair/fur and clear margins; exact prompts, input/output hashes and earlier iterations retained. Gallery: art/concepts/story-props-3d-v1/inspector.html; handoff: docs/story-prop-sources.md.
- Registry: lower gate moves from repaint_then_model to model_from_source. Keeper has a distinct source record (no alias to the borrowed corpse scene). No models, live bindings, rules or existing portrait PNGs changed. Owner source/model review remains.
- Validation: 28 immutable source/reference/alpha/framing checks, 10 isolated headless gallery checks and 10 catalogue regressions pass. Captures: build/local-story-prop-sources-v1; no visible browser or owner profile. No runtime tests needed for paintings.
- Next: Claude converts/cleans/binds both; #341's two painting checkboxes completed, conversion checkbox left open. Gate needs real bar/cavity separation and caller-owned open/replaced states; keeper is a living static seated prop, not a fallen traveller or animated recruit. Existing quest/save/stair authority stays unchanged. Goblin stash repaint remains separate.

## 2026-12-01 – Claude (source painting prompts #341; registry for the bindings)
- Did: posted #341 (art) with two #330-standard painting prompts for ChatGPT: a free-standing ancient floor water grate in a low stone kerb (no water, few thick bars) for `quest_lower_gate`, and the wounded dark-elf keeper seated against a wall (matching `art/portraits/wounded-keeper-v1/map-reading/resting.png`) for `quest_keeper`. Neither existing picture can be a 3D source: the keeper's are 192px busts cut at the waist; the gate billboard is a small wall fitting with water. Sources go in `art/source/story-props-3d-v1/`. Registry: iron seam, Lamp-eaters' lamp (now `lamp-store-3d.tscn`), travellers A/B -> done; lower gate -> repaint_then_model (#341). Catalogue rebuilt, tests 10/10.
- Validation (headless, private APPDATA): story, quest_sites, galleries, damp_sites, damp_and_rest and area_network checks all `fails=0`. The first run printed GLB load errors for the #332/#334 dressing: this checkout's `.godot` import cache was stale; `--headless --import` fixed it (rerun clean apart from Godot's harmless "resources still in use at exit").
- Next: ChatGPT paints #341; Claude converts and binds both. Goblin stash still waits for its repaint.
- Watch out: registry rows are keyed by an existing scene's canonical group; a row whose scene is another row's alias (e.g. the painted fallen-a) is silently dropped, so the keeper has no row of its own until her model exists (noted on Traveller A).

## 2026-12-01 – Claude (3D bindings: iron seam, left-behind bodies, Lamp-eaters' lamp)
- Did: `quest_iron_seam` now uses the Cavern kit's 3D seam (`art/props/cavern-rest-v1/iron-seam.tscn`, wall-mounted; its site always has rock behind; Main's empty state shows `worked`). `quest_left_behind_fallen`/`_packs` use the 3D opening bodies like the tutorial. `territory_lamp_eaters` uses new `art/props/traps-lamps-v1/lamp-store-3d.tscn` (the Damp kit's lamp store, dry `mine` variant); Main.DAMP_PROPS still swaps it to the wet one in the Damp Caves. Builders (`tools/story/build_packages.gd`, `build_territories.gd`) updated so rebuilds keep these. Headless load/state probe passes; no full suite run.
- Not swapped, needs new art: the lower water gate (its site is mid-room and becomes the stair, so the 3D wall flow-gate doesn't fit; wants a floor water-grate model) and the keeper quest's wounded elf (a living sitting woman; the dead-traveller models are the wrong identity).
- Next: run tools/story and galleries/damp checks; update the art registry entries (iron seam, lamp, travellers -> done; lower gate/keeper -> new art).

## 2026-12-01 – Claude (owner decision: one regional dressing set)
- Decision (owner): the nine #334 regional props were built twice in parallel (Claude's PR #337, merged; ChatGPT's PR #338 / issue #336). The owner chose to keep #337's set: `art/dressing/regional-variety-v1`, placed through #332's pools in `scripts/static_dressing_variety.gd`. PR #338 and issue #336 are closed; branch `codex/regional-dressing-production` and `build/local-regional-production-v1` are kept for reference, nothing deleted.
- Possible ports from #338 if wanted later: its mooring post's separate iron-collar surface, and its 2 m headroom rule for ceiling pieces (#337's lobe hangs from 2.4 m with ~0.35 m body, so clearance is ~2.05 m).
- Watch out: before producing an asset batch, check open issues/PRs for the same work (#336 was opened while #337 was being built).

## 2026-12-01 – Claude (regional dressing: nine 3D models from #334, on #335)
- Did: reviewed PR #335's sources (all nine meet the single-object standard; 65 source checks pass; tight margins on the drain elbow/cup fungus; one stale stonework line fixed). Merged main into a build branch from it, then generated all nine with TripoSG and finished them in Blender (`tools/regional_dressing/finish_meshes.py`, adapted from #332's): envelope fit, flat floor contact or ceiling pad, budgets, physical UVs and vertex colour sampled from each painting. Three new shared shaders (fungus, clay, wicker); `presentation.gd`, nine scenes. `static_dressing_variety.gd` adds each region's three to its #332 pool; the lobe hangs at Main's `_wall_height()`. Docs: `docs/regional-dressing-3d.md`; registry/catalogue updated (queue 36).
- Validation: `tools/regional_dressing/check.gd` headless 100/0, native on the hidden desktop 137/0 with 37 captures; `tools/static_variety/check.gd` 5,274/0 (all 18 types, mount heights); catalogue tests 10/10.
- Watch out: the cup fungus is shallower than its painting with every seed tried. Owner style review and physical iPhone check remain.

## 2026-12-01 – ChatGPT (regional dressing source paintings, #334)
- Did: nine original built-in image_gen sources, one whole object/three-quarter view/transparent background each: Hollows veined cup, split fungal bole and pendant lobe; Jail ration bowl, wooden headrest and folded blanket; waterworks ceramic drain elbow, wicker fish trap and mooring post. Unchanged PNG masters, exact prompts/hashes and proposed sizes/mounts/triangle ceilings in `art/source/regional-dressing-v1`. Review: `art/concepts/regional-dressing-v1/inspector.html`; audit/handoff: `docs/regional-dressing-sources.md`. Added nine source-stage conversion entries and a reconstruct/clean/review action to the library.
- Next: Claude's local image-to-3D production stage: confirm explicit object-alpha polarity (#333), reconstruct, repair cavities, simplify, assign physical UV/shared opaque materials, floor/ceiling registration, native phone review, then regional placement. These are new source proposals, not approved models or live props. Preserve source masters and raw/editable outputs; no animation changes.
- Validation: 65 source hash/alpha/resolution/framing/stage checks and 12 headless gallery checks pass, including all nine images, three regional filters, light/dark alpha previews and desktop/phone overflow checks. Gallery captures: `build/local-regional-dressing-v1`. No owner browser profile or visible window used.
- Watch out: cup/bowl/pipe/trap openings need reconstruction review; keep wicker weave, fungal veins/pores and cloth stitching in surface detail. Ceiling lobe hangs below its attachment origin. Source-only delivery leaves all gameplay/save bindings and ongoing ancient-stonework work intact. Existing #333 generic dressing delivery remains separate.

## 2026-12-01 – Claude (review fixes on PR #333)
- Did: merged current main into the branch (NOTES kept both sides; art catalogue rebuilt from the merged registry, 10/10 tests). `static_dressing_variety.gd` now shuffles every eligible cell with the presentation dice before taking six, so props spread over the floor instead of the first rows scanned, and skips `marks["bodies"]` cells. `generate.py` pads a transparent source with a clear margin only when its top-left pixel is opaque (the node pack can otherwise re-flip the mask); none of the nine #332 sources is affected, recorded in `provenance.json` `recipe_revisions`.
- Validation: `tools/static_variety/check.gd` headless 4,626/0 (new: bodies excluded, spread over the lower half); `check_pipeline.py` 73/0; padding unit test; a real crate generation through the transparent path.

## 2026-12-01 – ChatGPT (static dressing variety, #332)
- Did: nine original transparent three-quarter source paintings and cleaned local TripoSG props: two logs, stump, rounded/upright/slab rocks, collapsed crate, split barrel and dented bucket. Sources/prompts/hashes retained in `art/source/static-dressing-v1`; solid floor-registered GLBs/scenes under `art/dressing/static-variety-v1`. Shared physical-grain materials, 1300–2000 triangles, 1–2 draws. Raw trials and editable masters stay local.
- Integration: sparse seeded wall-edge variety after existing dressers, at most six per supported area. Keeps interactions, sites, fights, floor cuts, water, slopes and furniture/machinery footprints clear; Main's Cavern grounding runs once. No gameplay RNG/map/save schema changes. Synced main including live Hollows models. Refreshed library and removed stale pending labels for merged #324/#327.
- Validation: 4,624 headless checks before sync; 4,677 native checks / 53 captures after sync, 73 pipeline checks and 10 catalogue regressions pass. Private desktop never displayed and test never foreground; owner saves/settings untouched. Review: `build/local-static-dressing-v1/inspector.html`; contract: `docs/static-dressing-variety.md`.
- Watch out: LoadImage's background mask made over-half-canvas subjects reconstruct negative mass; terminal generator now explicitly inverts it before TripoSG. BiRefNet unchanged; whole batch regenerated, original raw trials retained. Physical iPhone and owner style/play review remain. Next art: Goblin stash, ancient stonework, adapt Lamp-eaters' lamp; existing seam/gate need binding review, not duplicate models.

## 2026-12-01 – Claude (ancient stonework live in 3D)
- Did: `art/props/ancient-stonework-v1/scene.tscn` now uses `stonework.glb` (TripoSG mass + projected painting, 1,500 tris, opaque) as `Stone`; the `Pulse` sprite is unchanged except moved to the model's centre (y 0.876) and just in front of the face (z 0.13). So floor 6's "Old stonework" quest shows it with no rule or binding change. `check_descent_library.gd` now checks floor/height/opaque/budget/pulse-in-front instead of the old 192px texture. Art registry entry cleared from the queue and the catalogue rebuilt (it was also stale since #324/#327: +14 entries, file sizes).
- Validation: descent library 49/0; galleries_check passes (stonework placed, vision plays); `check_ancient_stonework.gd` on the hidden desktop 14/0 with refreshed captures; art catalogue tests 10/0.
- Watch out: Godot extracted the GLB's texture to `stonework_stonework-face.png`; keep it next to the model. `stone.png` is retained (not referenced).

## 2026-12-01 – Claude (ancient stonework: 3D mass + projected painting)
- Did: art library task `prop.ancient-stonework`. TripoSG on the front-view `stonework-master.png` (BiRefNet; its alpha is unusable) made a good slab/ring/hollow but soft carving, so the mesh carries only the mass (1.11 × 0.24 × 1.75 m, 1,500 tris) and the painting is projected straight onto the front; rim faces get rock texture mapped by depth, the back plain stone. Review files in `build/local-ancient-stonework-v1` (nothing live changed). New reusable `tools/triposg/mask.py` (BiRefNet outline + bounding box from ComfyUI) and `tools/triposg/blender/project_front.py`. Doc: "Ancient stonework" in `docs/local-3d-generation.md`.
- Next: owner review; then a Godot scene that keeps the existing pulse (`pulse.gd`/`pulse.png`) as a separate overlay aligned to the 3D face, a wall-anchor fit check, and the `quest_stonework.tres` prop binding.

## 2026-12-01 – Claude (TripoSG creature tests, newt gills, #332 prompts)
- Did: more TripoSG tests, each recorded in `docs/local-3d-generation.md` (renders in `build/local-triposg/`). Drowned Mother: body/legs/tail good; gills mostly didn't form (crumbs and a crater) and the back leeches melted into the skin. Leech Swarm: puddle left out and distinct ringed tubes, but mouths/tail tips became lattice noise. A single leech cut from that sheet was too small and blurry (a plain blocky tube). The Pale Newt's front view made a short tailless body but clean gill stalks; those gills were cut out, fitted by head length/direction, snapped onto the cleaned newt's neck and enlarged: `build/local-pale-newt-v1/pale-newt-gills.glb`, 2,048 tris (body 1,649 + gills 399), review only, scripts beside it.
- Did: added `.gdignore` to my review folders (`build/local-triposg`, `-firepit-v1`, `-goblin-stash-v1`, `-idol-niche-v1`, `-pale-newt-v1`) and removed the `.import` files Godot had made there. Other older build folders without one were left alone.
- Did: posted nine source-painting prompts on #332 (logs, stump, rocks, crate, barrel, bucket) with the tests' lessons built in: rounded rock forms, thick blunt planks, no splinters/strips/glow, object filling a 1024px+ canvas, smooth shading rather than dithering, and target sizes for scaling (not to be drawn).
- Next: ChatGPT paints the nine #332 sources into `art/source/`; then Claude generates, cleans, scales, reviews and places them.
- Watch out: on 2026-11-30 my commit b14107c8 accidentally finished an in-progress merge of `codex/regional-five-icons` (PR #327) in this shared working copy and left conflict markers in NOTES.md (fixed in 0a36f4a0). The owner chose to keep #327 merged; no separate merge is needed. Check `git status`/`.git/MERGE_HEAD` before staging here.

## 2026-11-30 – Claude (art catalogue merged; Hollows sprite fallbacks)
- Did: merged ChatGPT's PR #329 (art library catalogue; it removed only nine .png.import files under a .gdignore). Gave the five Hollows creatures their own sprite fallbacks, rendered from their models (`art/enemies/hollows-grove-v1/sprites`, `tools/art/render_hollows_fallbacks.gd` + `build_hollows_fallbacks.py`), in place of the borrowed hollow-miner/brute/guard sprites.
- Not done: creature outlines on the map. The owner's 2026-11-23 playtest rule is that monster spawns have no map mark, so the `-map.svg` contours (Damp and Hollows) stay unused unless the owner changes that.
- Watch out: the fallbacks are still poses (one frame each), like the painted families.

## 2026-11-30 – Claude (Hollows creatures live, #320 hookup)
- Did: merged PR #327 (area equipment icons) and PR #324 (Hollows/Grove models). Wired the creatures in with the owner's approved rules: Shelfbound rises once at 40% unless a blunt blow or fire felled it; Fallen Explorer bursts spores (30 units) on a third of close blows (not reach); Root Brute on the brute rhythm (its wind_up/slam clips); Hollow Sentinel sweeps the whole front row (1 lighter) and braces every third turn; the Flower Knight replaces the Heartrot (shield halves blows after the first each round, spear thrust at the back row, one bloom at half health that makes everyone spore sick). Knight tuned by the probe to 44 health, 4-6, armour 1 (fresh 32%, mastered sword 84%, maul/cleaver/spear/mace 92-98%). The Hollows/Grove pool is now mostly their own creatures; the Grove's roof is 3.2 m so the 2.5 m Knight fits. Fairy lights drift and vanish in the Hollows (mine_life.gd); rooted remains in Hollows rooms; new cries; bestiary uses the SVG contours.
- Next: owner playtest of the Hollows and the Knight. Map contours (the `-map.svg`s) aren't used yet: the map shows no creature icons today.
- Watch out: heartrot.tres stays for old saves (lair id is still "heartrot"). Old saves keep their Grove/Hollows maps until a new day. The probe doesn't model the Knight's back-row thrust or bloom.

## 2026-11-30 – Claude (Pale Newt: gills removed, cleaned)
- Did: new `tools/triposg/blender/remove_thin.py` (deletes faces thinner than a threshold inside a box, untangles and closes the holes, relaxes the seam); `smooth_patch.py` gained `facing=all` and `iters`. Newt: gills removed, closed mesh, 1.8 m, 1,999 tris in `build/local-pale-newt-v1` (review only). Steps and lessons in `docs/local-3d-generation.md`.
- Next: owner review; if used, it's a sculpt to rig/model from (the live newt has 24 bones and separate gills).
- Watch out: a small dip on top of the back of the head.
- Then tried the Blind Crawler (three-quarter view cropped from its sheet): best creature yet; armour, both claws, legs, fan tail and even the thin round antennae came out. Top plates a bit lumpy. Recorded in the doc; not cleaned up.

## 2026-11-30 – ChatGPT (five regional equipment pictures, #325)
- Did: original Rootwood maul, Spore veil, Jailer's cudgel, Sluice hammer and The Headsman's axe drawings; immutable masters/exact prompts/hashes in `art/source/area-equipment-v1`, fitted 128px and direct 64px exports in `art/items/area-equipment-v1`. Distinct weapon heads and empty silk shoulder wrap follow the pending descriptions. Portable gallery in `art/concepts/area-equipment-v1`; docs: `docs/area-equipment-art.md`.
- Validation: 91 headless checks, 113 native checks / 22 actual Pack/loot/slot captures at 1278x590 and 844x390; zero failures, clean logs. Private copied gear scripts/data, icon-only serialized/RNG comparisons across every quality, old-instance icon recovery and source-base hash assertion. Private desktop stayed undisplayed; owner saves/settings untouched. Local review: `build/local-area-equipment-v1/inspector.html`.
- Integration: Claude committed the five bases in 52e6370b during art delivery. Synced that committed change, retained both assistants' notes and applied exactly five icon fields to `bases.json` on this branch. No shared working-copy edits. The applier refuses missing IDs and preserves all nonvisual fields. Refs #193; physical iPhone and owner style review remain. PR #327 contains the art and direct bindings; merge is separate.

## 2026-11-30 – ChatGPT (single-object source-concept contract, #330)
- Decision: owner requires newly generated 3D-source concepts to show exactly one whole uncropped object/character, one three-quarter view, no background and no scale figures. AGENTS.md now requires genuine alpha transparency (`transparent_background=true`), complete silhouette/margins, and no scenery, ground plane, added plinth, cast shadow, reference silhouettes, extra characters, labels/measurements or additional view panels.
- Did: updated `docs/local-3d-generation.md` with the same standard and a reusable prompt. Existing no-flames/glow/smoke/mist/water and simple cords/fringes/torn-cloth guidance remains. Its multi-view-sheet section is explicitly for reusing old references, not new generation commissions.
- Validation/scope: documentation consistency and diff checks only; no image, mesh, model setting or runtime code changed. Existing approved paintings/sheets and provenance are retained. Use this prompt standard for future 3D-generation source concepts.

## 2026-11-30 – Claude (old workings: rock failed; concept-sheet guidance)
- Did: TripoSG on `art/source/backlog96-v1/old-workings.png`: pickaxe and basket good, the faceted rock a maze of thin ridges. Same with fp32/bf16, another seed, 50 steps, depth 7, a smoothed picture, and coarse remeshing, so it's the picture, not AMD precision. `generate.py` gained `--precision` and `--suffix`. Docs: fourth example and how to use multi-view concept sheets (crop one view; thin parts and poses).
- Then tried the Pale Newt (three-quarter view cropped from its sheet): body, head, open mouth, legs, toes and tail good; the feathery gills shredded. Recorded in the doc.

## 2026-11-30 – ChatGPT (art catalogue and conservative cleanup, #328)
- Did: `art/README.md` now leads to offline `docs/art-library/index.html`, with Current/Conversion/Ready/Concepts/Archive views, search, region/category/status/next-step filters, URL persistence and queue export. Rebuildable Python registry/index groups 489 world scenes into 427 object entries through explicit replacements, wrappers and model/fallback pairs. The first seven curated prop tasks distinguish source work from existing-model hookup; seven Hollows/Grove groups (#324) and five finished equipment pictures (#327) are explicitly pending deliveries, not live assets or new modelling commissions. Other material remains searchable as kits/review entries.
- Cleanup: removed only nine generated `.png.import` sidecars (8,994 bytes) under the already ignored events-trinkets source folder, after source/ignore/path/name/UID consumer checks. Recoverable hashes/retained masters are in `tools/art_library/removed-metadata.json`. Every visual/master/licence/provenance file remains; 118 duplicate visual groups are retained with consumer evidence and a shortlist in `docs/art-library/cleanup-report.md`. Runtime paths and game behaviour are unchanged.
- Validation: ten regression scenarios guard dynamic-reference ambiguity, comments, Dressing substitutions, enemy sprite fallbacks, unbound model status, metadata consumers/changed hashes and duplicate retention. Headless browser checks cover filters, pagination, URL reload, references, queue download and desktop/narrow layouts; no owner browser profile or visible UI. Local captures: `build/local-art-library-v1`. Maintenance/status limits: `docs/art-library.md`.
- Next: merge catalogue separately; refresh pending records when #324/#327 merge. Use Next step to isolate the two source-preparation tasks or four binding reviews; the thirty automatic review candidates are not approved commissions. Keep sources and fallback art; no visual deletion is justified by a missing literal path alone. Shared untracked `tools/area_gear_check.gd.uid` was untouched.
## 2026-11-30 – Claude (idol niche: generated, idol split out)
- Did: TripoSG on `art/source/backlog96-v1/idol-niche.png` (best result yet: deep alcove, clean seated idol). `clean.py` gained `split=box split_tris split_name`: moves the largest connected chunk inside a box to its own object with its own budget and fills the seam holes on both sides. Niche 1,900 + idol 1,000 tris in `build/local-idol-niche-v1` (review only). Firepit default run re-checked unchanged. Docs: third example in `docs/local-3d-generation.md`.
- Watch out: niche edges a bit jagged at 1,900 tris. The idol's chest bump (painting highlight) was removed with the new `tools/triposg/blender/smooth_patch.py` (8 vertices).

## 2026-11-30 – Claude (goblin stash cleanup; scripts generalised)
- Did: `strip.py` can keep every piece above a vertex count; `clean.py` takes options (size, voxel, mound, piece, name), with defaults that reproduce the firepit exactly (re-checked). Goblin stash cleaned to 2,900 tris in `build/local-goblin-stash-v1` (review only): stones, rocks and staff good; the bundle's frayed flaps and cords break into shards at this budget, and remeshing doesn't fix it. Lesson recorded in `docs/local-3d-generation.md`.
- Next: hand cleanup of the bundle if the owner wants it; otherwise paint thin cords/fringes out of source pictures before generating.

## 2026-11-30 – Claude (cleaning up a generated firepit)
- Did: owner's TripoSG firepit (459K faces) cleaned in headless Blender: flames and ember noise removed, 1 m across on the floor, 2,900 tris, stone/wood/ash materials, UVs. Kept for review only (owner) in `build/local-firepit-v1`. Steps and lessons are in `docs/local-3d-generation.md` ("Cleaning up a generated prop"); reusable scripts in `tools/triposg/blender/` (strip, clean, wood, render), checked to reproduce the same result.
- Next: textures and a scene only if the owner wants it live.
- Watch out: TripoSG makes flames/glow/mist solid and noisy; cut and replace such parts rather than decimating them.

## 2026-11-30 – Claude (local 3D shape generation: TripoSG on the owner's AMD PC)
- Did: owner asked for a local TRELLIS.2; it needs NVIDIA 24 GB + Linux and the PC has an AMD RX 9070 XT (16 GB), so with the owner's OK we set up TripoSG instead: ComfyUI v0.46 Windows portable for AMD (ROCm 7.2.1) + ComfyUI-3D-rocm at `C:\AI\ComfyUI_windows_portable` (outside the repo), TripoSG and BiRefNet weights (both MIT). Shape only. Repo: `docs/local-3d-generation.md`, `tools/triposg/` (shape-only ComfyUI workflow, `start_comfyui.cmd`, headless `generate.py`). Test: goblin-stash painting -> 354K-face mesh in 17 s; renders in `build/local-triposg`.
- Next: owner tries it on real prop pictures; any generated asset still goes through Blender (scale, decimate to budget, UVs, shared materials) and gets a provenance record.
- Watch out: never use the node pack's Hunyuan3D-2.1 Paint texturer for Depths (Tencent licence excludes the EU/UK/South Korea, including its output). The working copy's uncommitted #193 "equipment by area: built" changes were left untouched and uncommitted.

## 2026-11-29 – Claude (equipment by area: built, #193)
- Did: owner approved all five proposals in `docs/equipment-areas-proposal.md` (its "Built" section lists where). Gear regions and pools by area (`bases.json` "areas"; `GearModel.region_for`, `random_find(..., area)`; drops/chests/lair prizes pass `_area`); five new bases (rootwood maul and spore veil in the Hollows, jailer's cudgel, sluice hammer, the Headsman's axe as a once-only lair trophy); spider silk tempers Hollows pieces; armour for crawler 1, beetle 2, Unfolding 1, Shepherd 1; Drowned Mother x4 and two leech swarms; Headsman 55 health, 5-8. `tools/area_gear_check.gd`; area probe rerun on live numbers.
- Next: ChatGPT icons for the five new pieces (they borrow templates' icons); owner playtest of the two bosses.
- Watch out: an area's own pieces never come from its plain pool, only as its quarter-share signature; the smith doesn't sell them.
## 2026-11-29 – ChatGPT (Hollows/Grove production models, #320)
- Decision: owner accepted all six turnaround proportions: "Yes, these proportions are great." Approval recorded in the manifest and issue. Original #306 paintings and all six turnaround PNGs remain unchanged; the earlier pending-review note below is superseded.
- Did: six original skinned actors in art/enemies/hollows-grove-v1, +Z metric floor, accepted body heights, 24fps common/special clips, separate bound weapons/shield, opaque physical-UV grain/wear surfaces, cached explicit fade siblings, exact still/mood-glow, stable union framing and no Light3D/collision. Triangle counts H1-H6: 2780 / 2678 / 2668 / 2600 / 4136 / 1364; 2-4 skin draws, 5-23 bones, plus optional two-triangle contact. Ordinary poses including equipment fit 2m; Knight declares 3.2m square lair envelope with at least 2.75m clear roof. Three anonymous static remains (628/292/508 tris, one opaque draw each), twelve native contours, ten original non-looping reaction-sound candidates. No private bodies, downloaded anatomy, external motion or third-party audio.
- Validation: 7,985 actual imported-skin/material/state/joint/floor/envelope/loop/budget/phone checks, zero failures, 101 native Mobile/D3D12 captures. Both 1278x590 and 844x390, all clip poses, static remains and native small contours. Private desktop/profile only; launcher reports no foreground activation. Nine GLB hashes, twelve SVGs, ten PCM16 WAVs (no clipping) and six approved concept/turnaround hashes validate. Initial native iterations exposed reach outside a tile; final poses/registration were corrected, not bounds checks weakened. Import/native logs clean.
- Next/handoff: docs/hollows-grove-models.md and asset READMEs/catalogues. Local native inspector/audio controls and separate editable masters: build/local-hollows-grove-v1/inspector.html and masters/. Tools: tools/hollows_grove (build/prepare/audio/check/package). Claude owns EnemyType/encounter, Heartrot replacement/save-safe naming, arena reservation, ambient and dressing assignment, icon selection and Sounds.creature/gain after review. No live bindings/rules/saves changed. Optional pack/ambient Shelfbound variants and reward armour are not added.
- Watch out: physical iPhone performance and owner model/style/listening review remain; desktop phone-sized captures are not a device test. Fairy is ambient, caller supplies hover/travel, no combat sounds or useful light. Glow is opt-in mood only and does not alter #304's agreed Glow and toll. Shared main's unrelated quartermaster/test edits were left untouched; implementation stays in the isolated #320 branch.

## 2026-11-29 – ChatGPT (Hollows/Grove turnarounds, #320 first stage)
- Did: six four-view sheets derived from the approved #306 plates, including masculine Flower Knight v2; generic adult comparisons, source comparisons and a separate shared metric scale diagram. Built-in imagegen only, exact prompts and initial/selected hashes retained. Original approved plates unchanged. Gallery: art/concepts/hollows-grove-turnarounds-v1/inspector.html; handoff: docs/hollows-grove-turnarounds.md.
- Validation: all six PNGs decoded; approved source hashes checked against their manifest; selected copies byte-identical to generated output; SVG parses and gallery links resolve. All six inspected, H1-H5 scale-marker revisions inspected. No runtime assets, clips, gameplay or save edits; concept directory excluded from Godot imports.
- Next: owner checks turnaround proportions as explicitly required by the models brief, then H1-H6 modelling/rigging and three rooted-remains props, icons and native phone/desktop validation. #320 remains open. The brief now acknowledges the owner's already-selected and built #304 Glow and toll rules; creature glow still mood-only.
- Watch out: painted guides remain approximate (especially Brute/Knight adult comparison) and some views retain perspective; the separate metric diagram/table defines proposed height. Resolve unseen attachments coherently in 3D, not by reproducing inconsistent strands. Work is isolated in build/hollows-turnarounds-checkout on codex/hollows-grove-turnarounds-320; shared main's quartermaster merge found at task start was left to its owner (main advanced independently).

## 2026-11-29 – Claude (equipment after the area network: proposal, #193)
- Did: the #193 model and the owner's decisions were already built; what it predates is the area network. `docs/equipment-areas-proposal.md` proposes gear regions by area (the Hollows get their own pool and spider silk; the City becomes region 4), a few signature pieces per area, armour for four newer creatures, and tunings for two bosses. New `tools/balance/area_probe.py` (reuses equipment_probe's formulas; fights in `data/equipment/area_bosses.json`, which the game doesn't read) found: the Drowned Mother 98–100% even with a knife (proposed x4 health and a second leech: weak gear 49%), the Heartrot healthy (fresh 39%, several 75–94% routes), the Headsman nearly impossible (0–50%; proposed 55 health and 5–8: three counters at 85–95% once mastered). Report: `docs/equipment-model/area-probe-report.md`.
- Next: owner decisions (five, listed in the doc); then `GearModel.region_of` by area, the approved bases, enemy numbers, probes and suite.
- Watch out: running equipment_probe.py rewrites its own report/examples (left unchanged here).

## 2026-11-29 – Claude (merged PRs #299 Garran and #301 junctions)
- Did: owner asked to merge both. #299: camp screen takes Garran's desk; main keeps the preparation screen's suited areas and pays scouts only on Enter; carried into the desk: route titles and the departure button by area name, "the priest" (was nurse), and nights left for those staying behind. `quartermaster_ui_check` used the old `SAVE.set_path` (renamed `set_save_path` by #323): fixed; 205 checks pass. #301: docs only, with a DESIGN.md status line that the network has since been built. Suite fixes: batch/recruit/story checks now read Garran's desk; condition_check really lowers the oil (#323 holds the tip back when other light covers you); chest_tiers_check fixes the dice (an old pack can loose a rat 1 in 8, so it was flaky before this).
- Also renamed `SAVE.set_path` to `set_save_path` in twelve native review fixtures outside the suite (tools/art, combat_roster, creature_refinement, field_kit_v3, tent_brass).

## 2026-11-29 – Claude (tidying: last Damp Caves sounds; issue status)
- Did: the four unused #302 sounds are live (#310): `step-splash` on a Damp Caves puddle step (`marks["shallow"]`, in place of the usual footstep) and the three drips as an occasional distant drip on about 12% of Damp Caves steps (`Sounds.now_and_then`, presentation dice only; `DRIP_CHANCE` in main). damp_art_check now fails if any file in `audio/damp-caves-v1` goes unused. Closed #310 and #304 (decided and built); #305's first slice ticked, its open items (bonus sizes, Scout/Soldier gates, gate placement, the portal) stay open there.
- Next: owner decisions on PRs #299 and #301.

## 2026-11-29 – ChatGPT (Hollows playable completion, #304)
- Decision: owner explicitly chose to keep Claude's Glow and toll rules, including hidden health, over this chat's 20-relief/4-damage alternative. Draft PR #321 is superseded. Preserve 30 party relief, 60/50 sickness, 1 nonlethal health per 10 time, Acolyte half-duration and 0.85/0.9 calm. Claude's uncommitted health-hiding change is retained unchanged in substance in the isolated branch; the shared working copy remains untouched.
- Did: shared effective light now reaches combat accuracy, map/tactical view, trap spotting, patrols, ambience and warnings; real movement refreshes it before time charges and inside field combat. Borrowed light saves fuel without freezing Holy light. Time/effects/sickness interleave per unit, so bulk time matches single steps. Combat antidotes recognise sickness, clear both conditions on one patient and spend once. Pack visibly says Glow/no burn, health stays ?, Status text wraps, and continue uses area names. Existing caps/puffball resources, event allocation, finite flags, odds, torch costs, topology, model/audio and loot assignments remain.
- Validation/review: dedicated native Main checks cover light boundaries at 0 oil, actual step fuel, field movement, combat accuracy, prayer expiry, real file reload, paired Damp return, legacy floors, cancel/eat/consumed-bed persistence and selected antidotes; actual landscape phone captures. Dedicated logic/file tests cover batching, mixed cures, next-tick phase and legacy defaults. Existing Hollows, challenge, formation and save regressions pass their assertions (older headless fixtures still emit teardown resource warnings, retained in reports). Actual Windows export continues a private sick save with read-only --verify-hollows metadata. Reports/captures/START_HOLLOWS.cmd and START_SICK.cmd are packaged by tools/package_hollows_slice.py under build/local-hollows-playable-v1; see docs/hollows-playable-slice.md. Native checks use the undisplayed private desktop and isolated APPDATA/LOCALAPPDATA; owner saves/settings stay untouched.
- Next: owner playtest of the chosen balance, then approved #320 creature production/integration and encounter/reward tuning. Physical iPhone performance remains unverified. The two review saves are explicit generated-map fixtures with one accessible calming encounter, not a generation guarantee or a new-day migration of cached maps.
- Found/fixed #322 during actual-export preparation: a preloaded Script's `Save.set_path` collided with native `Resource.set_path`; the requested fixture path was not used. Renamed to `set_save_path` and updated all callers. Explicit selected-path/on-disk/Script-path assertions now cover it; default/private profiles kept owner saves safe. CLI --save and save format remain unchanged.
- Final evidence: 39 native Main checks/10 captures, 24 isolated logic/file checks, and 122 passing assertions across Hollows/challenges/formations/system-save/encounter-save/save regressions. Real Windows runtime reports Hollows, four saved glow pockets, Bright borrowed light and 30 sickness with health hidden; native/executable logs are clean. Some older headless fixtures still emit teardown warnings, retained in validation.json.

## 2026-11-29 – Claude (spore sickness hides health, #304)
- Did: owner asked that spore sickness also hide how much health a hero has, for ambiguity and hesitation. `Companion.health_hidden()` (sick and alive) and `health_shown()` ("?" or "12/20"); the party card shows "?" and a full-length murky bar (`COLOR_HEALTH_CLOUDED`, no low-health colour or wounded mark), and the Pack summary, boss threshold warning and camp tiles use `health_shown()`. Fight damage numbers still float (they show a change, not what's left). hollows_check covers it and captures `hollows_sick_card.png`.
- Watch out: anything new that prints a hero's health should use `health_shown()`.

## 2026-11-28 – Claude (Fungal Hollows "Glow and toll", #304)
- Did: owner chose option A of three (Glow and toll / lighter / spore debt). `scripts/hollows.gd`: about a third of the Hollows' and Grove's rooms are glowing rooms (`marks["glow_pockets"]`, placed on new maps only); in one, Main `_update_lantern` counts it as borrowed light and `PartyState.in_glow` stops the lantern/torch burning; `fungal_dressing._dress_glow` adds one soft OmniLight and glowing caps/shelf fungus per room (appended after the old dressing dice). Calmer air: Challenges `calm` 0.85/0.9 replaces the first pass's `spores` (which made nerves fray faster, against the owner's #304 direction). Spore sickness: `Companion.spore_sick`/`sick_clock`, ticked in PartyState.advance_time (1 health per 10 time, never below 1); cured by antidote (now usable outside fights when someone is sick), rest, Mend. `EventOutcome.sickness` (halved with a living Mage). Events: `hollows_calming_caps.tres` (strange object: everyone -30 strain, 60 sickness, label warns) and `trap_puffball.tres` (weight 10, the commonest trap there; step through may burst; torch burns safely; sprung sickens the lead 50). Props are wrappers over #243 fungal pieces in `art/props/hollows-v1`. Card icon (venom drop) and Status line. `tools/hollows_check.gd` (33 checks); challenges_check updated. DESIGN.md section added.
- Next: owner playtest and tuning; the Explorer's spore puff (#320 models) can reuse `Hollows.sicken`.
- Watch out: Hollows/Grove maps already in a save have no glowing rooms until a new day reseeds the cave. Wall lanterns still burn oil as before (only glowing rooms stop it).

## 2026-11-28 – Claude (Jail key puzzle always fits, #318)
- Did: about half of new Jails had no locked cell: their layouts are all loops (no dead-end room) or their dead ends hold stairs/sites. `Puzzles.place` takes `ensure` (main passes ["key"] for the Jail only); a missing side-room kind gets `_carved_room`: a doorway plus a 3x2 cell cut from solid rock beside a room or corridor (touching nothing else, so the floor around is unchanged), then the usual `_side_room` (locked door, silver chest, keys far off) and `solve()`. It runs after the dice, so floors with puzzles that fit already come out exactly as before; saved Jails are cached and never regenerated. `tools/jail_key_check.gd` (60 of 60 maps; 29 carved; solvable, keys reachable with doors shut, true dead end). ChatGPT's `tools/jail_production/placement_check.gd`: 1,981 checks, 0 failures, keys in 16/16 (was 7). Hidden-desktop captures show the cell grille on carved cells.
- Next: owner look in game.
- Watch out: Jails already in a save keep whatever they had (no key puzzle stays none) until a new day reseeds the cave.

## 2026-11-28 – Claude (Hollows and Grove models brief)
- Did: owner asked for the brief. `docs/hollows-grove-models-brief.md`: turnarounds faithful to #306's approved plates first, then the 3D contract (as damp-creatures-v1; humanoid rigs up to 40 bones, weapons as separate meshes, mood-only glow), roster H1 Shelfbound (`rise`), H2 Fallen Explorer (`spore_puff`), H3 Root Brute (`wind_up`/`slam`/`recover`), H4 Hollow Sentinel (`brace`/`sweep`), H5 Flower Knight v2 replacing the Heartrot (`guard`/`thrust`/`bloom`/`stagger`), H6 fairy light as ambient, not an enemy; three rooted-remains dressing pieces; optional named-pack leader. Linked from `docs/area-production-briefs.md` sections 11 and 12.
- Next: ChatGPT's turnarounds for owner check, then models; Claude hooks them up (integration notes at the end of the brief).
- Watch out: roles in the roster are suggestions; #304's poison/light rules are still the owner's.

## 2026-11-28 – ChatGPT (Jail production; bloodier Execution Halls direction, #317)
- Did: owner confirmed Jail, then Execution Halls, with further concepts coming. Eleven original solid models/ten scenes in `art/props/jail-production-v1`: iron cell closed/open/broken, wall shackles closed/open, jailer's desk with keys/empty, straw pallet, belongings, confiscated storage and clearable fallen masonry/bars. Existing CC0 small bones supply anonymous remains. Physical UVs/vertex colours/opaque shared worked-prop materials; separate editable local masters. New Jail-only cold-stone theme tints retained paintings without editing sources; sparse wall dresser excludes quest/interaction cells and keeps furniture out of fights. No new lights/characters/recruits/quests/rewards or animation clips.
- Hookup: optional area argument in PuzzleProps.build chooses a grille and jailer's desk only for the Jail's key puzzle; set_open adapts saved held/open state before ready. Keys disappear while the ledger/desk remain, on pickup and reload. Action copy matches the desk. Other areas/puzzle types retain their props/rules. Cell opening stays immediate and still-safe. Existing boss warning/paired return and save schema remain. Found the existing key-chance=1.0 still fails to fit a puzzle in some layouts: 7/16 maps contain one; generation guarantee is separately tracked as #318.
- Validation: 183 native Mobile/D3D12 checks / 24 actual asset/live/landscape-phone captures, clean logs; 1,988 checks over sixteen real Jail maps, all five dressing families, actual rendered walking/floor/roof clearance, exclusions, stable placement and retained puzzle solvability. Actual locked/pickup/held/open file reload, return travel and Execution threshold tested. Area-network checks pass. Windows export asserts real Jail theme, held key, empty desk and open grille on a private desktop. Owner saves/settings/cache/active display untouched.
- Direction/next: Execution Halls should have a fair amount of visible blood, intensity reference the Butcher's hall in Diablo 1. Stained stone, pooling and repeated use replace the earlier brief's "dark and implied" gutters. Owner will provide concepts shortly; final arena/boss composition remains pending those. No Execution art/rules changed. Guide: `docs/jail-and-execution-direction.md`; review/private-save START_JAIL.cmd and masters: `build/local-jail-production-v1/inspector.html`. Owner style/play and physical iPhone performance review remain.

## 2026-11-28 – Claude (Fungal Hollows all 3D; checks after PR #316)
- Did: merged main (ChatGPT's Fortress pass, PR #316; NOTES conflict only). dressing_check now looks inside the Fortress's furnished rooms and counts banners as goblin marks; landmarks_check skips the Fortress's room landmarks. Owner asked to hook up the Hollows art: no production art exists yet (PR #307 is concepts only), so the Hollows' remaining flat pieces now use the Damp Caves kit's 3D versions (`Dressing.MODELS_BY_PATH`: moss-curtain, moss-curtain-lit with its slow pulse, cracks-rubble, puddle-small, floor-gravel -> wet-gravel) and the flat drip effect by flowstone is a 3D `drip.tscn` falling to this floor (phase from the cell, not the dressing dice). `tools/hollows_art_check.gd` (0 of 335 pieces flat over four floors).
- Next: the Hollows/Grove production models from #307's approved concepts (ChatGPT); the #304 light/strain/poison identity rules await the owner.
- Watch out: wall fungus and floor mushrooms are still the #243 3D pieces; the fungal surfaces are unchanged.

## 2026-11-27 – Claude (the Buried City's look; checks after PR #314)
- Did: merged main (ChatGPT's live Cavern elevation and Rest Area, PR #314; NOTES conflict only, both kept). Three older checks still expected the old floor 3: dressing_check (columns sit inside rock; goblin-daub counts as a goblin mark), environment_3d_check (no KayKit on the Cavern's slopes) and models_3d_check (fungus now checked in the Hollows). KayKit's floor-2 skin is now waterlogged (floor 2 is the Damp Caves). Then the owner asked for the city's look: `themes/buried-city.tres` from #139's buried-city wall (`descent-walls-v1/buried-city`), floor and ceiling (`descent-surfaces-v1/buried-city-*`), with the stone theme's doors, steps and sounds (Stone door / Fallen stone wording); `scripts/city_dressing.gd` places the city-family carvings (relief-fragment, empty-lamp-niche, inscription-band from `art/dressing/cave-v2`, catalogue heights) more often along streets than in houses, and 3D rubble and bones at the edges. main CITY_THEME (STONE_THEME const removed, it was only the city's stand-in). city_check covers it and captures two street views.
- Next: owner look in game; 3D carvings, house doors and fallen stone (brief section 13) from ChatGPT; the city's lore.
- Watch out: the carvings are the library's 2D pieces (fixed, not billboards) until 3D ones exist; no meaning is assigned to them.
## 2026-11-28 – ChatGPT (Fortress production pass, #315)
- Did: followed the owner's next main-path request after #314. Fifteen original solid GLBs/registered scenes in `art/props/fortress-production-v1`, retaining worked-prop physical UVs/vertex colours/materials and separate editable Blender masters. Replaces the four painted hall/gate features, pairs distinct Jail grate/shackles and Galleries radial culvert with existing CC0 stone stairs. Adds bunks, rack, drum, mess table, latrine, banners and lit/cold braziers. No new downloaded/private source, bitmap, clip or gameplay lights. New Fortress-only `fortress_occupation.gd` uses actual wall mounts and stable independent selection, keeps furniture outside fights/quests/interactions, and names furnished rooms through existing discovery. Shallow banners alone in fight rooms. King's hall gets banners and braziers with immediate saved torn/cold aftermath; existing throne/structures, fight stage/guards/warning/golden hoard and optional progression remain.
- Fixed: opening the lower water gate left its same-day replacement `gate_stair` unrecorded, so a later return could regenerate the Fortress. The conversion now records the completed site's footprint and map name; repair recognizes old converted stairs with the original `lower_gate` package record. No destructive relocation or save version bump. Native actual round trips retain the map and destinations with King's gates still barred.
- Validation: 323 native Mobile/D3D12 checks / 29 actual asset/live/phone captures, zero failures and clean native logs; 2,691 checks / 20 real generated maps cover live asset variety, actual mesh bounds/travel/roof/quest/fight clearance, deterministic rebuilds, discovery retention and markers outside quest sites. Actual new/legacy save loads, paired returns, broken gates, real victory handler/hoard and restored aftermath tested. Existing quest-site suite passes all 220 floors; area-network checks pass. Windows export verification accompanies the delivery guide. Tests use private saves/profile/desktop, never the owner's game or active screen.
- Review/next: `docs/fortress-production-pass.md`; local `build/local-fortress-production-v1/inspector.html`, separate masters and private-save START_BARRED.cmd / START_VICTORY.cmd. Physical iPhone and owner style/play review remain. Existing art/rasters/audio/animation sources and engine version unchanged. Main's concurrent Claude edits are left intact.

## 2026-11-27 – Claude (Three Knocks prop follows the outcome)
- Did: owner asked. `quest_three_knocks.tres` uses `art/dressing/damp-dressing-v1/three-knocks.tscn`; `_empty_prop` overrides its state: "empty" (dug away) only when `Quests` flag `miner_at_camp` is set (the dig-out outcomes set it at once; "Mark it for a camp crew" sets it after the next return via Story), otherwise "closed" (the fall stays, even after the event resolved). damp_sites_check covers both.
- Next: owner playtest.
- Watch out: the chalked king's mark after "mark it for a crew" has no art; the fall just stays.

## 2026-11-27 – ChatGPT (live Cavern elevation and full Rest Area, #313)
- Did: owner explicitly asked to integrate the accepted prototype. Isolated branch `codex/cavern-live-elevation` merges the approved art/prototype with current committed Damp Caves/City work. DungeonMap now saves optional metric elevations/full landings/version plus world/surface/step/legal-edge helpers. CavernTerrain derives level room/site/door/stair groups from the existing seeded layout, then 0.2m changes capped at 2.4m, with a level timber span where it fits. Preserves content, RNG, quests, loot and used/explored records. Party follows the real ramp surface at the study's Cavern speed; groups/field foes/props/bodies/chests/lights/puzzle fittings/water/tactical marks use local ground. Legal edges govern pathfinding, pack approach/sight and field melee/reach. New geometry uses actual supported ledges/bridges, tall two-sided rock and sparse existing Cavern art; normal maps keep their old flat geometry/speed.
- Rest: new safe layouts reserve the complete 3D shelter/tent/planning/supplies/hearth/lookout site with adequate roof space and continuous floor. Navigable camp space surrounds solid furniture; entering or approaching furnishings opens the existing Overlook, rest/stash/present-party rules and canonical refuge state. Saved used appearance banks/stops fire. Actual paired Cavern/Rest/fortress paths and quartermaster route authority remain. No invented NPC/service. Legacy cached Rest layouts deliberately retain their compact prop until a new expedition, avoiding relocation or loss of progress; legacy Cavern saves derive heights in place.
- Validation: 3,280 native Main checks / 10 captures, zero failures, 268 actual motion samples, clean logs; every rendered landing/connector supports its profile, actual slope/pack movement, mixed-model field combat/checkpoint resume, legacy/new file loads, camp entrance/furniture/stash/used-fire restore, return trips and landscape phones. 29,778 terrain checks across 30 maps; quest-site suite all 220 floors; area-network and Damp/rest checks plus original prototype regression pass. Exported self-contained Windows exe (4.7.2 Mobile/D3D12) asserts real continued Cavern terrain (305 cells, player/floor −2.4m) and spent full-refuge binding using private saves. GPU checks/private exe runs never take foreground. No owner save/settings touched. Corrected support gap at the refuge entrance, outward wall visibility, shortest ramp grade and a fixture autosave overwriting the intended Cavern export input.
- Review/handoff: `docs/cavern-live-elevation.md`; local `build/local-cavern-live-v1/inspector.html`, START_CAVERN.cmd / START_REST.cmd play copies of review saves through the real export. `tools/package_cavern_live.py` asserts native/export evidence and packages them. Private desktop launcher supports `--exported`; Main `--verify-cavern` only emits binding metadata for actual export checks. Existing engine version, presets, original art files, audio gains and game rules retained. Full scene's marker slots remain reserved, not characters. Physical iPhone comfort/performance and owner review of the integrated floor remain.

## 2026-11-27 – Claude (the Buried City's creatures)
- Did: owner asked to start the city's own creatures. Three from the approved descent concepts (#151/#152): Choir of One (new `EnemyType.Tactic.CHOIR` appended last, `CombatState.Intent.KEEN` appended last with `KEEN_STRAIN` 5 to every standing hero; alternates KEEN and a back-row ATTACK; screen shows the screech mark until its own), Unfolding (CURLER + reach_back), Hollow Interval (DRAINER); the Marrow Shepherd (already live art, never placed before) joins them. `ENCOUNTER_GROUPS["city"]` now draws from these (one Underhound group remains). Stand-in models: lamp-eater, rock beetle, breach hound (intros say so). Art brief: `docs/area-production-briefs.md` section 13 (creatures with clips, surfaces, dressing). `tools/city_creatures_check.gd`; city_check updated.
- Next: ChatGPT models for the three; owner review of numbers; the city's look and lore.
- Watch out: a field fight plans twice at the start, so the Choir may open with its cut rather than its keen; it alternates from there.

## 2026-11-27 – Claude (Damp Caves art hookup, second pass)
- Did: owner asked for the second pass. Dressing: `scripts/damp_dressing.gd` (the damp theme's `dressing_script`): wet wall/roof/edge/floor pieces from damp-dressing-v1, fights' rooms and water left clear, drips follow the effects setting; the room holding the Hollows exit (even a fight room) gets exit-mushrooms/floor-mold/wall-mold and nowhere else does. Base `Dressing.MODELS` now maps cracks-rubble, chalk marks, web-strand, rat-nest, puddles, floor-gravel, tracks-drag, floor-crack and old-scorch to the dry `mine-*` 3D pieces (floors 1-4). Landmarks: KINDS sump/weeping_wall/rimstone_stair/bone_silt/drowned_drift (`areas: ["damp"]`, `scene`), `place(..., area)`; in the damp area only those plus the lost cache, built from the composed scene (`_build_damp_scene`, local -Z to the wall found by `_far_wall`; drift along the corridor). Events: five `data/events/damp_*.tres`, kind 4, depth 2, `areas ["damp"]` (new RoomEvent `areas`, `needs_wall`; `RoomEvents.pick(kind, depth, area)`). The slick ledge sets `marks["floor_cut"]` (LevelBuilder skips that floor tile) and resolves to "slipped" (outcome flag) or "passed" (`_ledge_state`). `DAMP_PROPS` swaps the goblin stash and the dead lamp to wet props in the damp area. `tools/damp_sites_check.gd` (20 checks, captures).
- Next: owner playtest/visual review (renders are dark at lantern light); event numbers are first guesses. Three Knocks still uses its old prop: its "used" art shows a dig-out, which would be wrong after "mark it for a crew"; hook it up with the outcome deciding. The layout candidates/water rules still need owner review. Then the Buried City's creatures.
- Watch out: landmark scenes are cosmetic (the sump's water is looks only).

## 2026-11-26 – Claude (Damp Caves art hookup, first pass)
- Did: owner said the Damp Caves art is ready; merged PR #303 (NOTES conflict only: both kept). `themes/damp-caves.tres` (limestone walls/variant, silt floor, seeping ceiling, wall_face_uv, wet steps/bump, damp ambience, root curtain intact/opened as the closed passage, siltfall as rubble, water-cut shaft as the default way down, root climb up to the Mines); Areas "damp" theme "damp", main DAMP_THEME. Per-way art: `Areas.EXIT_ART`/`RETURN_ART`, main `_mark_way_art` (run on every `_build_level`, so old saved floors get it), LevelBuilder reads `marks["descent_art"]` (cell -> path) and `marks["ascent_art"]`. Creatures: pale_newt/blind_crawler/leech_swarm `model` -> damp-creatures-v1; `Elites.LEADER_MODELS["drowned"]`; `Sounds.creature` maps them (by path or shown name, so a leader copy works) to newt/crawler/leeches/mother hurt/death. Heroes' "web" line only for web-themed closed passages. `tools/damp_art_check.gd` (16 checks, five captures).
- Next: second pass: `art/dressing/damp-dressing-v1` (dresser), the six landmarks, the five event props (satchel, pearls, seep, slick ledge, blind fish: new events, my rules/text), drips; the layout candidates and water rules need owner review. Then the Buried City's creatures.
- Watch out: the Damp Caves still use the cave dresser (mine pieces). Owner listening/style review and physical iPhone check remain.

## 2026-11-26 – Claude (the Buried City, first pass)
- Did: owner asked to start the Buried City. Areas "city" (depth 7, parent reservoir, theme "city" -> STONE_THEME, groups "city", `gate: "bridge"`). `scripts/city_generator.gd`: 35x35 street grid (LINES 2/9/16/23/30), fallen segments kept only if every crossing still joins, threshold plaza with '<' at the bottom, one house per block with a doorway (SHUT_CHANCE 'D'), contents from the last depth row plus Challenges' city bias, choked streets 'B' only where the city stays joined without them; no '>'. Gates: bridge `leads: "city"`; once open, walking into it asks "Cross" and goes FROM_ABOVE; `Gates.landing` makes `_exit_to("city")` land beside the bridge. Challenges "city": Scout, blocked 0.14, lights 0.3. ENCOUNTER_GROUPS["city"] (underhounds, borrowed, lamp-eaters, hounds, miners: placeholder). Wanderers 7. `tools/city_check.gd`; gates_check now expects the crossing prompt.
- Next: owner on lore/story role, the city's own creatures, look and landmarks, quests, what lies deeper.
- Watch out: `_depth` 7 uses the last row of depth tables (events, content weights); `encounter_pool` treats a named pool's cap as depth 3.
## 2026-11-27 – ChatGPT (Cavern prototype accepted, #311 / PR #312)
- Decision: owner played the prototype and said, "I've played the prototype and I think that looks great - it's a success." Recorded in `docs/cavern-elevation-prototype.md` and AGENTS. The slope/bridge/reconnecting-route experiment is accepted as the basis for production Cavern integration.
- Next: agree on authored versus generated elevation layouts, then adapt production positioning, traversal/pathfinding and compatible persistence before wiring elevated campaign floors. No new implementation or merge was performed while recording this approval.
- Watch out: owner did not specify the tested device. Do not turn this into physical iPhone performance/comfort approval, final production-art acceptance, or a claim that campaign elevation is already integrated. Documentation only; existing native checks remain applicable without rerunning the engine.

## 2026-11-27 – ChatGPT (playable Cavern elevation study, #311)
- Did: owner asked to proceed next after the Cavern/Rest art. Isolated `codex/cavern-elevation-prototype` builds on PR #309 with `scenes/prototypes/cavern_walk.tscn`, an authored 27-cell walking loop: timber bridge, upper/lower landings 2.4m apart, two continuous slopes and two approach tails. `scripts/prototypes` contains a DungeonMap subclass with explicit reciprocal links, real Party-derived height-aware movement, explored route map and standalone scene. Landings stay flat for turns; the camera follows the exact rendered ramp surface in either direction, including backing down. Adjacent western ledges never allow stepping across the drop. Reuses existing Cavern/mine/brass art, adds two batched floor surfaces and supporting sides, physical UVs and a real Rest threshold opening. No new source model/image/clip or existing campaign script/resource changes.
- Validation: final native Godot 4.7.2 Mobile/D3D12 run passed 11,420 checks / 24 captures, zero failures, 908 actual motion samples, clean logs. Real full-loop/reverse/backward movement; floor support rays and nine body/eye scenery sweeps (caught and moved two obstructing lantern plinths); bounded topology/drop refusal; in-viewport GUI mouse/touch dispatch; keyboard turns; mid-step pause/resume; Escape/map priority; actual scene reload. Desktop plus 1278x590/844x390/667x375/2556x1179 safe-area layouts and Retina scaling; supplied timber vertex colours fixed white bridge surfaces and metre UVs fixed stretched cliffs. Private desktop/profile, test_was_foreground=false. No owner saves/settings or screen interaction. Physical iPhone performance/comfort unverified.
- Next: owner can inspect `build/local-cavern-walk-v1/inspector.html` or choose `START_WALK.cmd` beside it; no visible preview was auto-launched. Review movement/height/readability before adopting the approach in production. Guide/contracts: `docs/cavern-elevation-prototype.md`; rebuild gallery/launcher with `tools/package_cavern_walk.py`. PR depends on #309's art branch; Claude's current Damp Caves/City working tree remains untouched.
- Watch out: this proves a standalone authored height adapter, not campaign-wide elevation support. Main's actors/props/combat/water/dressing, save persistence and graph/pathfinding must be adapted before live use; stacked cells need a separate layer decision. Rest threshold is the study endpoint, with no route/service unlock. Current rock strips are movement-review geometry; final irregular ledge silhouettes and full Rest Area placement remain. The unrelated auto-generated `tools/gates_check.gd.uid` is left uncommitted for Claude.

## 2026-11-26 – ChatGPT (Cavern identity / Rest Area approach, #308)
- Did: isolated `codex/cavern-rest-area-art` delivers 22 original physical-UV GLBs, 30 registered scenes, three original unchanged albedos with 512px mipmapped imports, four surface materials and a candidate Cavern theme. Owner clarified a tall narrow title-menu-like rift, superseding the earlier broad/open-hall wording; playable elevation prototype is explicitly later. New geology/ledge/goblin/ore/passage pieces reuse original worked-prop helpers; four landmark compositions reuse retained structures/bones. Rest kit adds grounded tent/earth pegs/bedding, map table, supply crate and bench, bankable hearth and sheltered 4x4-cell approach/lookout. Separate editable masters remain local. `data/events/refuge_scouts.tres` changes only prop URI to the compact one-cell 3D marker; rest/loot/cost/route/service and approved Overlook remain unchanged.
- Validation: 864 native Godot 4.7.2 Mobile/D3D12 checks / 132 captures, zero failures and clean logs. Actual imported counts/bounds/hashes/UVs/colours, direct/pre-ready/legacy/invalid states, passage clearance and descent landing/return-floor contracts, one rift support surface (caught/fixed coplanar floor fighting), nested fire still/banked visibility, original retained hashes, bounded mipmaps and desktop/1278x590/844x390 framing. Actual Main prop factory and restored-empty adapter verify the new refuge binding without starting its save/game loop. Private desktop/profile; no owner save/settings/foreground changes. Gallery/masters: `build/local-cavern-rest-v1/inspector.html`; full contracts/source/status: `docs/cavern-and-rest-area.md` and asset README/catalogue.
- Next: Claude owns the Damp Caves live hookup (owner explicitly allowed that action); concrete file/state/route/check handoff in `docs/damp-caves-hookup-for-claude.md`, using PR #303. Then select Cavern theme/small props and reserve room/roof geometry for the full refuge/rift. No current core exploration/city files were touched. Physical iPhone and owner style review, live seeded placement and exported-game hookup remain.
- Watch out: compact refuge marker is safe for one cell; full approach requires a 4x4 room plus wall thickness and 5.3m roof clearance. Tall rift is visual composition only, foreground route level y=0, far tiers unreachable scenery, no controller/collision/map layers. Never put tall pieces through current 2.4m roofs. Descents supply 2m landing, returns retain caller floor. New physical materials are scoped; don't override retained palette-point assets. Existing Hearth is the only alpha/light effect; hidden fire stops. Generic state aliases do not assign quest/loot outcomes. The separately generated `tools/gates_check.gd.uid` was left uncommitted for Claude.

## 2026-11-26 – Claude (formation gates, first pass, #305)
- Did: owner asked to start the formation gates; placement isn't decided ("a later game idea such as from the black reservoir to the buried city"). `scripts/gates.gd`: GATES data (bridge: pure:Fixer, area "reservoir"; portal: pure:Mage, area "" = unplaced). `Gates.place` puts each on a room cell against a wall (open opposite side), solid, never cutting the floor; `marks["formation_gates"]`. main.gd: `_notice_gate` (within 2 cells: the "seen" line, `CampState.gates_seen`), `_work_gate` (walk into it: shut line, the ask for the right formation, or "beyond" once open), `_open_gate` (time, `CampState.gates_open`, rebuild prop, save). LevelBuilder skips the floor tile on a gate cell. Stand-in look: black shaft, plank bridge running from the open side to the wall (`Gates.approach`). Fire's bonus line adds "Can open: the chasm in the Black Reservoir." for a Tunnel Crew once seen. Tent record "Formation gates opened". `tools/gates_check.gd` (18 checks; chasm/bridge captures).
- Next: owner decides where gates sit and what lies beyond; the Buried City area; portal placement and the Acolyte guarantee; real art for chasm/bridge/archway.
- Watch out: LevelBuilder's cell centre is `cell * CELL_SIZE` (no half-cell offset). Crossing the bridge only shows a message for now (the cell stays solid).

## 2026-11-26 – ChatGPT (Fungal Hollows / Grove concepts, #306)
- Did: seven concept plates in `art/concepts/fungal-hollows-grove-v1`: neutral/curious fairy light, shelf-fungus skeleton, aggressive root brute, rooted-remains decor, armoured fungal elite, fallen explorer and the Grove's Flower Knight secret boss. Owner endorsed the set, requested masculine knight proportions, and explicitly accepted v2. Selected v2 and superseded v1 remain source-identical; exact built-in image prompts/input roles/source paths/hashes/approval and numbered inspector are retained. #4 remains a special regional armour idea with no image. A subsequent optional unlockable-character study was rejected and excluded.
- Next: return to the main-path sequence: Damp Caves live integration/playtest, then Cavern art and the Rest Area. The selected Hollows/Grove direction is ready for later production planning; no models requested in this detour. Handoff: `docs/fungal-hollows-grove-concepts.md`.
- Watch out: generated names are working labels. No live enemies, companion/recruitment, stats, drops, poison/light/strain rules or models changed. Existing Heartrot resources stay untouched; reconcile their placeholder identity/moves with the male Flower Knight in later integration. .gdignore excludes concept images from live imports. Original user references are not vendored; optional rejected character is not in the library. Main/Claude and the Damp Caves branch remain untouched.

## 2026-11-26 – Claude (area challenge families, #305)
- Did: owner asked to start the challenge families. `scripts/challenges.gd` gives each area what it leans on (classes), an arrival hint and weights: room content bias, rubble/shut-passage chances, puzzle chances, wall-light share, spores (strain ×, cancelled by a standing Acolyte) and wanderer pace. `FloorGenerator.generate` takes the area (same walls and same dice, so seeds keep their shape; contents and passages differ). main.gd: `_make_layout` passes `_area` (not with `use_debug_layout`), Puzzles chances, `WallLights.place(..., share)`, `Wanderers.arrive_on(..., pace)`, `PartyState.area` (set on arrival and restore), `_wade` uses `Challenges.wade_share` (a Scout: no time, half strain), arrival message "Area · hint" plus a warning when no class it leans on is with the party, side-exit prompt adds the hint. `CampState.areas_seen` (old saves backfilled from floors_reached) feeds "Suits:" on the fire's bonus line and the preparation screen. `tools/challenges_check.gd` (22 checks, fire capture at 1278x590).
- Next: owner playtest and tuning; class/formation-specific challenges and formation gates later (#305).
- Watch out: every area's layouts' contents changed (walls didn't), so floors regenerated today differ from yesterday's for the same seed. `Puzzles.solve` now treats rubble ('B') as shut: a one-way door plus the Mines' extra rubble had left floor 1's first story site reachable only by forcing rubble (quest_sites_check seed 7195). The Mines keep the usual puzzle odds for the same reason.

## 2026-11-26 – Claude (formations, first slice, #305)
- Did: owner asked for the first slice. `scripts/formations.gd` names a party's formation: pure (Shield Wall, Pathfinders, Tunnel Crew, Vigil), pair (Spearhead, Lookouts, Work Gang, Chantry) or mixed (Survey Party), with blind spots per missing class. Set on leaving camp (`PartyState.set_out_formation`, `Companion.set_out`); only standing heroes who set out count, so a fall steps it down and getting up restores it (main `_note_formation` says so on the next step). Effects: CombatState `_gear_guard` + `formation_guard`; strain via `steady_members` (now run each time step) and `Formations.CALM`; oil via `oil_rate`; `_hears_first`/`_sensed_cells` for Pathfinders; `_map_room` for Pathfinders/Lookouts; `_work_puzzle` lets a Tunnel Crew force key doors and lever gates; RoomEvents treasure finds + `formation_finds` (replaces the dead FIXER_TREASURE). Fire shows it under the recruits with a "Together:" preview; preparation screen under the party cards. `tools/formations_check.gd` (captures fire/prep with a shots dir).
- Next: owner playtest and tuning; area challenge families and formation gates later (#305).
- Watch out: saves made mid-trip before this have no `set_out`, so no formation until the next trip. A Vigil's extra prayer can put casts above `Spells.CASTS`.

## 2026-11-26 – Claude (formations design, #305)
- Did: talked the party-formation idea through with the owner and recorded it: DESIGN.md "Formations and formation gates" and issue #305. Formations named at the fire (pure/pair/mixed tiers, bonus and blind spot shown, set on leaving camp, stepping down on a fall); areas lean on challenge families; formation gates (Sapper bridge, Acolyte temple portal, possible Scout/Soldier gates) seen early and opened later; the temple portal is main story and opens the final act, with Acolytes guaranteed at the fire once its quest unlocks. Design only; nothing built.
- Next: first slice when the owner asks: formations at the fire, the four pure abilities, the step-down rule.
- Watch out: bonus sizes, names, the Scout/Soldier gates, gate placement and what lies beyond the portal are still open.

## 2026-11-26 – Claude (Scout spots, Sapper disarms, Rook haggles)
- Did: owner: spotting traps is the Scout's alone, the two classes complement each other. `PartyState.sees_traps` no longer counts the Sapper. A Sapper with the party turns a trap's disarm choice (kind 3, not `bypass`, two outcomes) into a coin flip at `EventScreen.SAPPER_DISARM` 0.9 (+ luck, cap 0.95): heads the first outcome, tails the second; the choice is labelled "(Sapper)". Haggling is now a named trait: `NamedCast.CAST["rook"]["trait"]` (Haggler), `NamedCast.apply_trait` (also on load for older saves), `CampState.has_haggler`, price_for/sell_price use HAGGLER_DISCOUNT 0.9 / HAGGLER_SALE 1.25. Checks: roles, damp_and_rest.
- Next: owner playtest.
- Watch out: Sapper disarm relies on trap events putting the safe outcome first; keep that order in new trap .tres files.

## 2026-11-26 – Claude (Damp Caves rules, Rest Area route, Sapper, records, Jail cell)
- Did: owner asked to progress these while art is made. Damp Caves: `Galleries.flood(..., 2)` deep stretches to wade (FLOODED_SHARE 2: 0.15) and `Galleries.puddles` shallow room puddles (`marks["shallow"]`, looks only, `shallow_surface`); new `data/enemies/pale_newt.tres` (DARTING, back row), `blind_crawler.tres` (GRABBER), `leech_swarm.tres` (venom, no web, fears fire), stand-in models from rat/beetle/spider until their art (brief section I); they join `ENCOUNTER_GROUPS[2]` in place of three goblin bands; the Fungal Hollows draw from `ENCOUNTER_GROUPS["hollows"]` (`encounter_pool` takes an area pool key). Named pack "drowned" (the Drowned Mother, floor 2; `Elites.types` keeps the base model when no leader model exists). Rest Area: `CampState.rest_secured` (set on first arrival, with a message) opens the floor-3 route, which arrives at the Rest Area; route buttons name the area. Sapper (Fixer id): `PartyState.sapper()`: sees traps, jams set traps on the way past, clears rubble; haggling, extra treasure and the extra recruit are gone (price_for/sell_price/candidate_count are plain). Tent: a Records target on the table papers (`TentInterior` "records", `CampState.records()`, `expeditions_made`). Jail: `Puzzles.place(..., chances)` always gives it a key puzzle (cell door, jailer's keys wording). `tools/damp_and_rest_check.gd`.
- Next: owner playtest; art drops in later (stand-in creature models, Damp Caves look).
- Watch out: older saves keep a floor-3 route only once the Rest Area is reached again.

## 2026-11-26 – Claude (branching area network, boss thresholds, ambushes in the cave)
- Did: owner asked to build the area network (#300) ahead of the art. `scripts/areas.gd`: each area's name, depth tier, parent, main and side exits, look, safe/lair flags; `Areas.add_side_exits` adds a '>' per side exit in a far room (`map.marks["exits"]` cell -> area, `exit_names` for the full map); `Areas.lair_layout` builds a small arena. main.gd: `_area`, `_go_to_area(id, arrival, from_area)` (`_go_to_floor(depth)` maps old floor numbers to the main path), `_exit_destination`/`_exit_to`, ways up go to the parent's matching exit. Main-path areas keep their old floor numbers as `_floors` keys (saves keep loading; `area` saved, old saves fall back by depth); side areas use their id (and their own seed). Story packages only on the main path; the Rest Area (between Cavern and fortress) holds the refuge and no fights or wanderers; the Cavern lost the refuge; side areas borrow looks (Hollows/Grove fungal, Jail/Execution fortress). Boss lairs: Execution Halls (placeholder `data/enemies/headsman.tres`) off the Jail, Grove (`heartrot.tres`) off the Fungal Hollows; their way in warns with "Go in / Back away" and the party's condition (`_threshold`, also the King's hall and package lairs); the boss's gilded hoard is won once (`elites_looted` "lair:<id>"). Lost bodies are kept by area key. Quest-site guards and event ambushes are now fought in the cave (field fight) instead of the dark stage when the overhead view is off; lairs, the gate and the King keep their stage. Throne Room is still the King's hall inside the fortress. `tools/area_network_check.gd`.
- Next: Damp Caves rules, Rest Area as a destination, smaller items (owner, same day).
- Watch out: `_depth` is the area's tier, shared by side areas; use `_area` for anything specific to one place.
## 2026-11-26 – ChatGPT (Damp Caves approved creatures and sound, #302 H/I)
- Did: owner approved Pale Newt, Blind Crawler, Leech Swarm and Drowned Mother concepts for modelling. Unchanged concept sheets/prompts/hashes/approval retained in `art/concepts/damp-creatures-v1`. Four original rigged models/native wrappers in `art/enemies/damp-creatures-v1`, eight original map/bestiary SVGs and twenty sounds in `audio/damp-caves-v1`. 1726–2362 triangles, 24–25 bones, 2–3 skin draws plus contact; 36 authored 24fps clips with the requested extra poses. Existing mesh/rig/floor-fitting helpers reused; no downloaded anatomy, private base or external motion. Separate editable masters remain local. Audio derives from retained verified CC0 recordings plus original shaped noise; sources/recipes/exact members/hashes retained. All 117 earlier audio files/music stay byte-identical.
- Validation: 3966 native Godot 4.7.2 Mobile/D3D12 creature checks / 85 captures, zero failures and clean logs. Actual imported skin/bone/draw bounds, connected limb joints through all poses, floor/tile/framing/loop seams, fixed cross-fade envelope, exact still, explicit cached fade restoration, terminal/grab states and desktop/three phone shapes. Fixed floating Mother parasites and disconnected rearing limbs found during actual visual review. Audio: 326 PCM/provenance/rebuild + 165 native decode/play/loop/finish/stop/bus checks, zero failures; 5,784,156 PCM bytes. Silent native playback on isolated desktop/profile; no owner saves/settings/foreground changes. Review galleries: `build/local-damp-creatures-v1/inspector.html` and `build/local-damp-audio-v1/inspector.html` (no autoplay).
- Next: requested A–I art/design deliverables are present in PR #303. Owner model-style/listening/device review and Claude's live theme/dresser/events/enemy/tactics/ambient/audio hookup remain. G's water/encounter numbers are proposals; no complete playable-floor claim. N4 arrival painting is explicitly a proposal pending interaction design: possible first-discovery orientation with an immediately dismissible vista/name and a small notice on revisits. The old reference described combat-panel arrivals, not an existing area-introduction feature; no painting or new flow produced.
- Watch out: wrappers use +Z/metric floor, seconds for sample, unioned clip framing and truly opaque normal skin; only explicit fades use alpha. Grab completes into hold; fall/submerge hold their last frame. Submerge visually compresses under caller water; no targeting/visibility immunity or map glow/body light. Use existing −10dB ambience gain once, Effects bus and explicit WAV imports, no normalize/trim/lossy compression. Text-only EOL normalization is permitted when checking retained water HTML licence evidence; archive/recording bytes remain exact. No live enemy, encounter, loot, water, travel, save or music assignments changed. Main working copy's concurrent Claude changes remain untouched.

## 2026-11-26 – ChatGPT (Damp Caves landmarks and interactive appearances, #302 E/F)
- Did: six full landmark scenes in `art/props/damp-sites-v1`: sump, continuous weeping wall, drowned drift/cart, rimstone stair, bone silt and wet royal cache. Five event appearance sets: sunken satchel fresh/emptied, cave pearls fresh/gathered, seep fresh/used, slick ledge ready/slipped/passed and blind fish fresh/fished. Fourteen new solid exports reuse original helpers; existing pack/rails/dressing/verified bones are referenced. Cart derives from Kio Kurashi's CC0 model with unchanged original GLB, licence/source/hashes/changes retained in `art/third-party/kiokurashi-minecart-v1`. A small builder-import refactor preserves all 45 C/D model hashes exactly. No external animation clips/private source.
- Validation: 455 native Mobile/D3D12 checks, 65 captures, zero failures/clean logs; desktop/1278×590/844×390 metric rooms, detail exports and neutral overviews. Actual bounds/hashes, state restoration and aliases, complete phone framing, whole-scene budgets, physical-material assignment, isolated fish-water alpha, underwater fish clearance/swim reset, real ledge drop/support and four-wall seep anchoring/missing-wall recovery. Private desktop/isolated profile, no owner save or foreground changes. Review/masters: `build/local-damp-sites-v1/inspector.html`; contracts and status in asset README/catalogue and `docs/damp-caves.md`.
- Next: Claude hooks up actual room placement, event texts/choices/outcomes/rewards and water/collision rules. Remaining Damp Caves art production: H sound and I concepts for approval, then models. Owner style review and physical iPhone review remain.
- Watch out: no live assignments/events changed. Most landmark footprints are 3×3 cells; drowned drift is 1×3. Seep needs a real rock anchor; missing anchor hides it. Ledge supplies a recessed 2m tile and requires caller floor omission; generic empty is rejected, actual slipped/passed must be supplied. Other water stays cosmetic. Only fish-viewing water uses alpha; solid bodies remain opaque. Apply motion/visibility preferences; still resets processing/poses. Preserve buried-cache quest placement and don't invent NPC/searchable-body identities.

## 2026-11-26 – ChatGPT (Damp Caves dressing and early flat-prop conversions, #302 C/D)
- Did: `art/dressing/damp-dressing-v1` adds 45 original solid GLBs, 21 shared-geometry dry mine counterparts and 29 old-id dispositions. Wet fluted minerals, seep/crack/moss/niche, straws/stalactite/roots, rimstone/boulder/debris, puddles/silt/prints/gravel; early chalk/web/nest/scorch and root/cache landmark props; fresh/resolved goblin stash, dead lamp store and Three Knocks. Separate room-scale mushrooms/mold cue the Fungal Hollows exit (#304). Reuses original worked-prop helpers/shared albedo and retains existing mine/bone/growth/mist libraries. No character clips or private/downloaded source. Editable separate-piece Blender masters stay local.
- Validation: 947 native Mobile/D3D12 checks/106 captures, clean logs, private desktop and isolated profile. Actual hashes/bounds, one-draw/32–3064-triangle budget, roof/floor/wall registration, complete phone framing, every disposition, shared dry/wet materials, direct/early/invalid/interrupted event state handling, nested water material isolation, real floor landing and exact still resets. Desktop/1278×590/844×390 room examples and neutral/torch per-model views. Review: `build/local-damp-dressing-v1/inspector.html`; full contracts/catalogue/README and `docs/damp-caves.md`.
- Next: Claude's live theme/dresser/event hookup; E/F full landmark compositions and five event state kits, H sound, I concepts for approval then models. Shared wet lost-cache/rimstone/flowstone components are ready but do not constitute the complete E batch. Owner style/device review remains.
- Watch out: no old live bindings changed. Use +Z wall faces, roof origins and floor y=0, not sprite-centre offsets/scales. Keep fungi localized near the Hollows exit; glow is mood only. Drip and pulse default still; pass effects preference and stop hidden effects. `set_motion` reaches nested drip, whose separate opaque material must not be overridden by the parent's rock material. Event `state` retains closed/empty aliases; Three Knocks used art is not proof of rescue or a new travel exit. No collision/RNG/quest/water/poison/travel authority in the art.

## 2026-11-26 – ChatGPT (Fungal Hollows identity and exit-room cue, #304)
- Did: recorded the owner's direction/proposal in `docs/area-production-briefs.md`: mushrooms/mold in the Damp Caves exit room; Fungal Hollows puts less pressure on light cost and strain, with faint glowing fungi, strain relief at a cost such as poison, and numerous poison traps. Added the room-scale cue to pending C/layout handoffs; the completed crawl only has local fungi so far.
- Next: agree functional glow coverage/fuel savings, strain-relief cost/availability, poison warnings/cures and distinct trap/monster/tool roles. Lit pockets/darker links, finite toxic harvests, existing venom/antidotes and deliberate clearing fire are discussion candidates, not assigned mechanics or stats. See #304.
- Watch out: current decorative glow is mood-only. Useful light/fuel savings need explicit gameplay support. No live rules or assets changed in this clarification; do not silently move the current Damp Caves bitter-moss site or priest quest. Preserve the main Damp Caves' wet-rock identity and existing near-site discovery.

## 2026-11-26 – ChatGPT (Damp Caves paired exits and passages, #302)
- Did: B1–B4 and N1–N3 for the two junction links in `art/features/damp-passages-v1`: Cavern water-cut shaft/rope return, Fungal Hollows crawl/return, fibrous wet root curtain intact/opened and limestone/siltfall blocked/cleared. Registered immediate states, exact static set_motion, −Z floor-centre mount; raised route glyphs match six original SVGs in `art/ui/area-routes-v1`. Reused original geometry helpers and the surface batch's limestone albedo; no private or downloaded source. Separate editable Blender masters remain local.
- Validation: 274 native Mobile/D3D12 checks and 65 actual views, including neutral/torch, both phone shapes, real N–S/E–W LevelBuilder placements, opaque state/budget/bounds, restore-before-ready, actual open swap, 1.85m centre clearance, shaft/crawl floor contracts, canopy hide/restore and 16/24/32px glyph display. Clean native logs. Gallery/masters: `build/local-damp-passages-v1/inspector.html`; full contracts/budgets: asset README/catalogue and `docs/damp-caves.md`.
- Next: C/D dressing, drips, remaining flat props and three-knocks; E/F landmarks/events; H sound; I concepts then approved models. Claude retains live graph/theme/quest/combat hookup. Physical iPhone and owner visual review remain.
- Watch out: onward shaft supplies an OPEN apron; onward crawl supplies a full floor; both returns retain the builder's existing floor (no duplicate apron). Return cap joins ceiling group. `destination_hint` and `paired_asset` are art hints, not assigned world IDs; canonical interaction_label must be shown before commitment. Glyph signs contain no font meshes or flat billboards. The opaque static material adds albedo-derived relief, no extra normal texture/light/alpha. Existing way-up/down glow and all rules remain caller-owned.

## 2026-11-26 – ChatGPT (Damp Caves first production batch, #302)
- Did: brief A1–A4: original wet limestone wall + alternate, silt floor and quieter calcite ceiling in `art/textures/damp-caves-v1`, with bounded 512px mipmapped imports and low-specular opaque materials. A static two-albedo variant blends back to the base at tile borders to soften hard joins. Exact prompts, source paths/hashes and costs retained. Four complete G reference sections plus water/creature/encounter proposals are in `docs/damp-caves-layout.md` and JSON; only the Damp Caves junction defines the two world exits, to Cavern and Fungal Hollows.
- Validation: 87 actual Mobile/D3D12 checks and 10 captures, including 1278×590/844×390, repeat/grazing/mine comparison and framebuffer proof of variant-border matching. 50 proposal-layout checks cover room bounds, connectivity, deep-water-free exit routes and a patrol-loop bypass. Private desktop, no owner save/focus touched. Review/editable inputs: `build/local-damp-caves-v1/inspector.html`. Handoff/status: `docs/damp-caves.md`.
- Next: B passage sets plus shared-network N1–N3 distinct destination/return exits, signs and map glyphs, then C/D dressing/leftovers and E/F landmarks/events; H sound and I creature concepts/models remain. Creature concept approval precedes models under the brief. G water rules/group weights need review, not silent live application. Claude does live theme/dresser/quest/combat hookup afterwards.
- Watch out: no live theme or numerical floor assignment changed. Keep fungal files for the side area. Shallow visual wetness is not `map.water`; existing Galleries wading has gameplay effects. The variant is ShaderMaterial, normal cave surfaces never write ALPHA. Repeating geological motifs, owner art review and physical iPhone performance remain open. Do not call this a finished floor or balanced encounter delivery.

## 2026-11-26 – Claude (area production briefs)
- Did: owner asked for production lists for every area of the new network (#300/#301). `docs/area-production-briefs.md`: shared network pieces (exits per destination, exit signs, map glyphs, arrival cards, boss-lair threshold kit, ambience, network design) and per-area P1/P2/P3 lists for the Abandoned Mines, Damp Caves (junction), Cavern, Rest Area, Goblin Fortress (three exits), Throne Room, Jail, Execution Halls, Drowned Galleries, Black Reservoir, Fungal Hollows and Grove, including every live 2D leftover found by an inventory of dressing, props, features and enemies. The Damp Caves brief now points to it.
- Next: ChatGPT production; Claude builds the area network and hooks art up.
- Watch out: the network is design only; the game still travels by depth +1/-1.
## 2026-11-25 – ChatGPT (Quartermaster Garran and planning, #296)
- Did: original static portrait and grounded map-table station beside the mine; the existing cave target now opens Garran's Supplies / Routes / Talk desk in reliquary brass. Allowance tiers, prices, materials, two-visit scout unlocks, save fields and party rules remain CampState-owned. Repeatable dialogue explains them. Both pack and stash gold are shown/used, retaining Claude's latest economy and lost-pack commits.
- Did: route choice is a free plan; Main pays on preparation Enter and rechecks availability/funds. Back costs nothing, including repeated equipment/preparation visits. No new supply/route mechanics, quest flags or animation/companion likeness work.
- Validation: 205 native UI checks at four landscape sizes Normal/Larger, actual mouse/touch, 44px targets, resource shortages, all four issue tiers, save persistence and real Main Back/failed-fee/split-purse Enter. Existing quartermaster and native phone camp regressions pass. Original art prompts/hashes/references: `art/camp/quartermaster-v1/generation-manifest.json`; local gallery: `build/local-quartermaster-v1/inspector.html`; handoff: `docs/quartermaster-character-and-planning.md`.
- Next: owner visual and physical iPhone review. Rat occlusion fix #298 is already merged on main; older running/exported binaries need rebuilding to contain it.
- Watch out: keep `cave` as the site/guide key; do not bill again in CampScreen. The static service character is not an animated named-companion rig. Source PNGs stay unchanged; import size limits control runtime memory. Tests never touch the owner's save or active desktop.
## 2026-11-25 – ChatGPT (owner junction map and naming correction, #300)
- Did: recorded the concrete area network in DESIGN. Mines has one exit to Damp Caves; Damp Caves branches to Cavern (renamed Goblin Outskirts) and the fungal side route, now working-named Fungal Hollows. The latter leads to the exceptionally difficult Grove; Cavern leads to Rest Area then Fortress. Fortress independently leads to Throne Room quest boss, Jail -> exceptionally difficult Execution Halls, or Drowned Galleries -> Black Reservoir.
- Did: recorded the surface camp -> Rest Area route as the player/quartermaster project and retained the approved rest-area art direction. Owner endorsed clear boss warnings/withdrawal, meaningful optional rewards, independent onward access and visually distinct cave regions.
- Next: settle branch return/rejoin behavior, rest-route unlock/costs, danger/rewards and area numbering before implementation. Fungal Hollows is the proposed name selected for the owner's rename request; Cavern is the explicit owner name.
- Watch out: documentation only; no live floor IDs, themes, quests, saves or art paths renamed. Earlier linear/12-floor diagrams do not define this network. Main has active unrelated game edits, kept out of this branch.

## 2026-11-25 – ChatGPT (floor-junction clarification, #300)
- Did: recorded the owner's proposal: retain optional authored lairs/quest areas within floors and add floor junctions with two or more exits to distinct areas/floors. The illustrated stack showed current theme order, not an agreed future travel topology. Updated DESIGN and marked the older twelve-floor proposal accordingly.
- Next: agree a small first junction, its destinations and whether branches return or rejoin. Exact region assignment, branch length, gating and difficulty/rewards remain open. Issue #300 tracks this design separately.
- Watch out: proposal only; current travel is depth +1/-1 with depth-keyed caches and generic up/down arrival. Any implementation needs distinct area IDs and paired exit anchors plus save/quest/map/scout handling. No game files changed; active main edits were left untouched.

## 2026-11-25 – ChatGPT (rat feet showing through body, #297)
- Did: normal refined v2/v3 coat/skin/details/membrane shaders no longer write ALPHA, so they use real opaque depth. Removed v3's Details priority workaround. `set_opacity` selects explicitly preloaded/cached fade shader siblings only below full opacity and restores the exact solid shader at 1.0; materials retain their instances/parameters. No meshes, rigs, clips, light budgets, encounter visibility or gameplay changes.
- Validation: 63 native occlusion/fade checks compare actual surface visibility against an opaque material reference over rat/great-rat idle/attack/hurt at front/oblique/side angles. Reconstructed old sorting leaks 3,790 body pixels; corrected masks match the opaque reference. All 1,196 native real-combat/phone checks pass, including visible eyes and grounded bat tags. Captures: `build/local-creature-opaque`; handoff: `docs/rat-predatory-revision.md`.
- Next: integrate the fix and continue the separately isolated quartermaster character/interface (#296); its original portrait is saved in `build/quartermaster-checkout/art/camp/quartermaster-v1`.
- Watch out: ALPHA=1 still triggers transparency sorting. Never force an entire detail surface above fur to expose eyes; claws on that surface then show through the body. Keep the rendered occlusion regression. Owner's unrelated camp/economy changes remain uncommitted in main and were not included here.

## 2026-11-25 – Claude (quest sites found by exploring; Damp Caves brief)
- Did: owner asked that the first quest's site be found, not pointed to. The corner-map edge pointer is removed; a quest site goes on the map only once the party is within `QUEST_NEAR_STEPS` (12) walking steps (`_notice_quest_sites`, `marks["quests_near"]`), with a short message. Arrival tip `quest_site_near`. Wrote `docs/damp-caves-production-brief.md`: everything to produce for floor 2's new Damp Caves theme (surfaces, passages, dressing, the remaining 2D leftovers on floors 1-2, landmarks, events, layout designs, sound, optional creatures).
- Next: ChatGPT production push on the Damp Caves brief (owner, 2026-11-26); Claude hooks it up after.
- Watch out: nothing.

## 2026-11-25 – Claude (class and nurse renames)
- Did: owner chose new player-facing names. Classes show via `Classes.label()` / `LABELS`: Melee -> Soldier, Mage -> Acolyte, Fixer -> Sapper (Scout unchanged); ids, data `role` values, rules and saves keep the old names. The camp nurse is "the priest" in all player text (camp label, tips, results, conversations, quest text, item descriptions); ids like `nurse_arrival`, `nurse_met`, `merchant_nurse`, `_nurse()` and the "treatment" site stay. Sister Alwen's backstory now says field priest.
- Next: the Sapper's perks (better prices, more treasure) could become sapper-like later (traps, charges); not changed.
- Watch out: new player-facing text should use the new names; internal ids stay old.

## 2026-11-25 – Claude (Named packs in the journal; floor 1 variety)
- Did: no message on a repeat named-pack kill. Journal Monsters page starts with "Named packs" by floor (`QuestLog._build_monsters`/`_draw_named`, `Tick` box): "Unknown" until seen (`CampState.elites_seen`, recorded when a pack is noticed), ticked once its hoard is taken (`elites_looted`). Floor 1 room events 13 -> 19: dart trap, hollow floor, cold camp, defiled shrine and strongbox now from floor 1, plus new `data/events/chest_ore_cart.tres` (derailed cart, rails-broken prop, floors 1-2). Checks in `tools/named_elites_check.gd`.
- Next: owner decision on class display names (Soldier/Scout/Acolyte/Sapper, nurse as priest) - names only, keep internal ids.
- Watch out: `encounter_save_check` failed once in a full run and passed four reruns.

## 2026-11-25 – Claude (named packs return, hoard once)
- Did: owner decision: named elite packs keep returning on later days, but the gold hoard is won once per pack (`CampState.elites_looted`, checked in main `_elite_won`; later kills give only XP and purses). `tools/named_elites_check.gd`.
- Next: owner playtest.
- Watch out: saves from before this have an empty list, so each pack drops one more hoard.

## 2026-11-25 – Claude (Rook's face, results tips, stash gold at camp)
- Did: (1) Rook's still `portrait` now matches his `fixer-a` rig (`NamedCast.CAST`); loading a save re-applies every named companion's faces (`SaveGame.unpack_into`). (2) Old Whisker returning on a later day is by design (#277: "beaten for that floor's day"); left as is pending the owner's call. (3) Results: every chip has a hover tip in numbers (`ResultsScreen.injury_tip` for injuries); a wipe leads with where the party fell and who wakes (`_who_wakes`), without the quartermaster line. (4) Camp spending uses the pack's and the tent stash's gold, pack first: `CampState.can_afford`/`pay` (merchant, smith, nurse, trainer, routes, forge, identify, temper, issue); merchant/smith/camp screens show and check `_purse()`. `batch_check` now opens Settings via the pause menu (#291 moved it).
- Next: owner playtest.
- Watch out: another session merged #291/#295 into main while this was in progress; everything was re-imported and the suite run on top of it.

## 2026-11-25 – ChatGPT (owner/Claude rat revisions, #294)
- Did: sibling `creatures-predatory-v3` gives rat/great rat longer tapered heads, smaller rear-set ears, tucked leg skin, lower silhouettes, matte fur and narrow red eyes; great rat has prominent incisors/bristle fans and Old Whisker follows. Fixed a real material-order defect: transparent fur drew over eyes/nose despite valid skin geometry; Details now renders later with normal depth checking. Grounded bat wings remain broader, ground-only albedo is slightly lifted, and its tag gap is 0.34m. Approved airborne bat skin, first-person camera logic, rigs/clip roles/APIs and rules remain; ambient bats retain v2. Previous files/masters are retained.
- Validation: native 1,196 checks pass, including actual rendered left/right eyes at desktop/phone sizes, grounded tag clearance, 36 unchanged airborne bat samples, budgets, all clip skins/loops/still, four shapes Normal/Larger, mixed enemies and camera restoration. Wildlife and animation smoothing checks pass. Rat/great rat are 2,792/2,810 triangles, below the prior 2,876/2,918; bat stays 1,226 and draw counts remain 3/3/4. Separate editable masters/#293 comparison: `build/local-creatures-predatory-v3/inspector.html`; source/limits: `docs/rat-predatory-revision.md`.
- Next: owner-authorized merge; verified with the now-merged Field kit #291. Owner visual and physical iPhone review remain.
- Watch out: geometry-only checks missed the hidden eyes; retain the framebuffer-projected rendered-eye assertions. UI stretch makes `unproject_position` unsuitable for direct screenshot pixel indexing; the test uses camera projection normalized to the captured framebuffer. Red eye marks add no light or visibility changes.

## 2026-11-25 – ChatGPT (owner-authorized outstanding merge: Field kit #291)
- Did: reconciled #291 with current main, retaining both Field kit and rat/quest handoffs. Game code merged automatically; updated the tutorial confirmation fixture to use current `_guided_pack_target` after Claude expanded guidance to equip/light/relight. The owner explicitly requested merging outstanding work including #291.
- Validation: reconciled branch passes all 824 native Field kit layout/menu/card checks and the complete phone tutorial (fails=0), including guided equip, permanent Drop/Keep item spotlight, light/relight, chest, fights, commander and camp. Tests used isolated profiles/private desktops; owner's save/input are untouched.
- Next: merge #291 and synchronize main; rat follow-up #294 is being integrated separately. Final visual and physical iPhone review remain.
- Watch out: `_guided_drop_target` is obsolete; use `_guided_pack_target`. Keep the new Drop confirmation and both confirmation buttons inside the spotlight, while retaining mandatory tutorial progress.

## 2026-11-25 – Claude (merged #293; rat revision requested, #294)
- Did: owner reviewed #293's before/after captures with me and chose to merge it: the first-person framing (grounded creatures above the controls) and the flying cave bat are clear improvements. The rat is mixed and the great rat (and Old Whisker on it) reads cute rather than threatening, so #294 asks ChatGPT to revise both: longer snout, smaller set-back ears, legs under the body, menacing eyes, rougher fur, a low predatory great rat with tusks and readable bristles; also lift a landed bat's tag clear. Full suite passes after the merge.
- Next: ChatGPT: #294 (keep rig, clips, origin, budgets and API).
- Watch out: #291 (Field kit layout) is still open and touches the Pack screen we changed on 2026-11-22/24; expect conflicts there.

## 2026-11-25 – ChatGPT (rat/bat review: all six refinements, #292)
- Did: `codex/rat-bat-refinement` adds `art/enemies/creatures-refined-v2` and live model/ambient bindings: rounded CC0 rat and great rat with muzzle/paws/curved tail, shoulder mass/low bristles; original articulated 13-bone bat with curved wings, jaw/feet and grounded hurt/fall; fitted Old Whisker whiskers/scars/ash coat. Separate vertex-colour fur/skin/membrane shaders and restrained contact ink. `CreatureFraming` fits first-person field poses above controls, includes taller neighbours and restores the exact exploration camera; tags follow pose height. Game rules/numbers, sprite fallback, tutorial starved rat, older libraries and private assets remain unchanged. Latest main merged cleanly into this branch, retaining Claude's export/quest fixes.
- Validation: 1,132 native skin/floor/tile/loops/still/material/framing checks (four desktop/phone shapes, Normal/Larger, mixed foes, board/exploration restore) pass. Existing enemy-model/board/stage/sprite checks, mine wildlife and animation smoothing pass. Gallery and separate editable masters: `E:/GitHub/Depths/build/local-creatures-refined-v2/inspector.html`. Native checks use the private desktop; no owner save is touched. Provenance/build/limits: `docs/rat-bat-refinement.md`.
- Next: PR review and owner style/physical iPhone review; branch is not merged into main by this task.
- Watch out: revised rats have 2,876/2,918 triangles and three skinned surfaces; bat 1,226/four. Desktop Mobile-renderer checks do not establish physical phone performance. Whisker adds 144 rigid triangles. `framing_bounds`, `set_opacity` and grounded reaction routing are presentation APIs, not game-state authority.

## 2026-11-24 – Claude (ROOT CAUSE: quest sites missing in the exported game)
- Did: the owner's exe kept building floor 1 without the survey site. Cause: Godot's export converts text resources to binary, and the converted QuestPackage files came out with empty `rows`, `unless_flags` and `needs_flags` (all PackedStringArray; compared all 241 data files, only packages were affected). In the exe every story package had no room plan, so nothing could ever be placed ("1296 spots" = a 0x0 plan). The editor, headless checks and recordings read the .tres directly, so they all passed. Fix: `[editor] export/convert_text_resources_to_binary=false` in project.godot. Verified by exporting and replaying a copy of the owner's save in the exe (`-- --save=... --continue`): floor 1 now has the site. `tools/quest_sites_check.gd` checks the setting.
- Next: owner playtest of quest 1 in the new exe.
- Watch out: if binary conversion is ever turned back on, check a real export's data, not just the editor.

## 2026-11-24 – Claude (quest site self-repair, rest once, no day count, chip tips)
- Did: the owner's F3 showed "left_behind MISSING" on a floor that had the survey room carved, bodies and packs in place, but an empty `map.packages`/`marks["sites"]`; their session's log had 40 "didn't fit" warnings for that floor. Not reproduced (same seed and save place fine in the editor and in an exported probe), so: `_repair_site_records` rebuilds a floor's site record from where the package's events lie (run by `_missing_quest_site`); after all layouts fail, the story sites are placed alone on the first layout; every oddity goes to `user://quest_sites.log` (`_note_site_trouble`) with day, seed and floor, and Packages' warning now says how many spots it tried. `-- --save=<file>` points any build at another save and `-- --continue` continues it (to replay a player's save copy in the exported game). Camp: rest shows ~2.9 s, no day number; `_status` is gold only; nurse/roster/treat text counts nights; arrival messages drop the day. `CampState.rested`/`can_rest` (cleared by `leave_behind`): one rest between trips unless nobody is fit to go; the tent's cot greys out (`TentInterior.set_rest_allowed`). Every event result chip has a hover tip from its summary note (rest spots: what resting does).
- Next: if quest_sites.log ever gets a line, read it with the save.
- Watch out: tooltips don't show on touch; chips still show their icon and number there.

## 2026-11-24 – Claude (quest-site safeguards)
- Did: owner asked for firm guarantees that an active quest's site exists and isn't overwritten. (1) `_go_to_floor` tries up to `STORY_SITE_TRIES` (40) layouts, then `push_error`s. (2) `marks["sites"]` records every package's site (hidden ones too); `DungeonMap.story_sites()`/`in_story_site(cell, margin)` keep landmarks, wall lights and the named pack's start out of them (landmark rooms already excluded the lost cache and dripping pool). (3) `_missing_quest_site` also requires each active package's events to be on the map; `_restore` rebuilds the current floor from the way in when its site is missing. (4) F3 overlay: "Quest sites: left_behind OK at (x, y)" / MISSING / "none wanted here" (`_quest_site_report`). `tools/quest_sites_check.gd`: 220 floors over every story package and seed set, plus the missing/rebuild/restore paths.
- Next: owner playtest with F3 to confirm the site in their own runs.
- Watch out: nothing found broken in generation; the owner's saves all held the site.

## 2026-11-24 – Claude (panic cooldown, rest screen, quest 1 recordings)
- Did: `Party.PANIC_COOLDOWN` (8 steps, the bolt's run included; `panic_rest`, `bolts_now()`). Camp rest shows a night veil with the new day and a soft chime (`CampScreen._show_rest`, "prayer_mend" as a stand-in sound). Recorded quest 1 end to end (Godot `--write-movie`, scratch script) from a new game and from the owner's day-5 save; the site spawned and the quest completed both times. Video kept locally in `build/videos/`.
- Next: quest-site safeguards (owner asked, same day).
- Watch out: Vael's report is given from the campfire's Talk button, not the mine path.

## 2026-11-24 – Claude (guided equip/light, dismissed heroes wait by the fire)
- Did: (1) the opening's equip, light and relight Pack steps are guided like the knife drop: `_guided_step()` gives [item, action] for the current hint (equip / drop / use), `_guided_pack_target()` feeds the Spotlight, and the Pack can't close until the step is done (`_guiding_pack`). `tools/opening_playthrough.gd` checks all four. (2) `CampState.dismiss` puts the hero (gear and all) back by the fire with `Companion.dismissed = true`; they can be invited back, and `_send_dismissed_away` drops them on `leave_behind` (heading down) and on `rest`. `hire` clears the flag on the party's copy (`add_member` duplicates). `tools/recruit_check.gd`.
- Next: owner playtest.
- Watch out: nothing new.

## 2026-11-24 – Claude (playtest: wall lights on purpose, no monster marks, rows on the go)
- Did: (1)/(2) wall lights are used only by walking into their wall (`Party.bumped` -> main `_on_party_bumped_wall`); stepping into the cell just shows the once-only tip `wall_light_bump`. Decorative hanging lanterns are broken (`Dressing.break_lantern`: glass hidden, swung 0.32 rad, unlit; applied in `Dressing._put`); lightable ones and the drift's burning one are mended. Spare torches are now a pair of fresh torches leaning against the foot of the wall (`WallLights.spare_torch_prop`, built like the held torch), not a bracket. (3) Monster spawns no longer get a map mark (`Minimap.marker_for(1)` is null; found traps keep theirs). (4) Tapping a card's front/back tag swaps that hero's row while exploring (`PartyCard.row_tapped`, main `_swap_row`; in a fight it says to use Move); arrival tip `row_tap`. (5) Owner's save (day 2, floor 1): the survey site is the room at x 3-7, y 19-22, bodies at (4,20); the screenshot sent was of an earlier day's floor (the cave changes daily). The king's lost cache had settled inside that room: `Landmarks._spots` now skips rooms holding a quest site. `tools/playtest_nov23b_check.gd`.
- Also (same day, second message): torches can be lit in a fight (`torch.tres` `usable_in_combat`; takes the hero's turn like any item). Wall-mounted event props (`prop_on_wall`: coal seam, tool rack, shrines...) are re-picked in `_assign_events` when their cell has no wall. The Field issue button counts the tent stash's gold too, pays pack-first, refreshes and says so (`_issue_note`), and shows `CampState.issue_shortfall` when it can't be bought. Old Whisker: two great rats + two rats; Whisker gets a third mark (Swift) and 1.8x leader health (`PACKS` `leader_marks`/`leader_health`).
- Next: owner playtest.
- Watch out: a saved game restores `map.explored` as of the last autosave (floor arrival), so a continued floor's map starts mostly blank.

## 2026-11-24 – ChatGPT (Field kit adversarial-review refinements, #290 / PR #291)
- Did: Implemented all six requested review recommendations: phone inspection text and 44-pixel actions, readable stack counts, separate permanent Drop confirmation with Keep item/Escape cancellation, explicit recipient, stronger selected portraits/tabs, a smaller faded torso with grouped square equipment targets, stable compact Pack/Equipment/Status tabs, and a labelled Menu with quieter secondary controls. Multi-page controls share the compact tab row to retain full pack/44-pixel pockets. PNG paintings unchanged; only the original vector body was refined.
- Validation: Actual Main/stretch/native matrix expanded to 824 checks; inventory gestures 553, damage briefs 176, and guided tutorial confirmation are checked on private desktops. Updated older logical-unit assertions to actual pixels. Gallery: `build/local-field-kit-v3/inspector.html`; input/provenance handoff: `docs/field-kit-silhouette-and-menu.md`.
- Next: Review PR #291; physical iPhone and owner visual acceptance remain. No automatic merge.
- Watch out: Drop's first click never disposes. Confirmation is selection/recipient-bound. `spotlight_action_group` lets the forced tutorial step expose both Confirm and Keep item; Escape cancels its confirmation while the existing tutorial continues to require eventual knife disposal. Phone pinned cards may cover their source, while desktop hover keeps it reachable.

## 2026-11-24 – ChatGPT (Field kit layout and pause menu, #290)
- Did: Replaced the cropped Pack painting with a complete twelve-pocket bag, added a neutral equipment body diagram with centred square targets, inset the portraits, moved the journal to a physical book spine at the right, centred gear/X, and moved Pack Save & exit into a real Esc/gear pause menu (Continue / Options / Save & exit). Small phones share the main pane with Gear/Pack; screen-transform sizing keeps 44-pixel controls. Trade and all inventory/save rules stay with existing controllers. Source PNGs and exact built-in imagegen prompts are retained in `art/ui/field-kit-v3`.
- Validation: Native Mobile 510 checks; existing inventory gestures 553 and briefs 176; drag policies 11; full phone tutorial completes with zero failures. Tests use private desktops, isolated APPDATA and a private save. Fixed the new canvas's medicine drop forwarding and Options/Escape input ordering. Headless import clean. Gallery: `build/local-field-kit-v3/inspector.html`; handoff: `docs/field-kit-silhouette-and-menu.md`.
- Next: Owner visual review and physical iPhone check. Delivery branch `codex/field-kit-silhouette-menu`; not merged automatically.
- Watch out: Escape dismisses an open item brief first; another Escape opens the menu. Options must remain on the layer above PauseMenu and process while paused. Full pack registration is opt-in: do not change trade's art coordinates to match it.

## 2026-11-23 – Claude (playtest: quest pointer, stacks, panic bolt, wall lights, clear pools)
- Did: (1) Quest site cairns now sit on a bright amber disc (the tinted ink read as one more brown landmark), show in the dark too, and the corner map has an amber disc-and-point on its edge toward an off-map open site (`Minimap._draw_quest_pointer`); one-time arrival tip `quest_site_pointer`. (2) Monster materials stack higher: rat pelt/bat wing/spider silk/goblin scrap 8, beetle shell 5, hound hide 4. (3) Panic bolt: `Party._bolt` spins over `BOLT_TURN_TIME` (0.2 s a quarter turn) before running; main adds four fast heartbeats and a black blink (`_panic_blink`, off with screen flashes). (4)/(5) `scripts/wall_lights.gd`: per new floor layout, 1-2 spare torches in brackets and 2-3 old miners' lanterns (`map.marks["wall_lights"]`). Walking onto a torch's cell takes it (pack room permitting); a lantern asks to be lit, eases strain by 3, and burns for 200 time units, lighting its room or ~9 cells of corridor. Standing in that light: `Party.borrowed_light` (map works, cells revealed) and `PartyState.near_light` (strain as in bright light). Art: burnt-sconce torch + small gleam; lantern-hanging + OmniLight. (6) Dripping halls hold a clear, safe pool two in three (`_stock_dripping_hall`, `marks["dripping_pool"]`, `data/events/object_dripping_pool.tres`). `tools/playtest_nov23b_check.gd`.
- Next: owner playtest (are 1-2 torches / 2-3 lanterns a floor the right amount? is 200 the right burn?).
- Watch out: older saved floors have no wall lights until the cave is re-seeded (next day). Dressing leaves wall-light cells alone.

## 2026-11-23 – Claude (playtest: set traps, drink/eat sounds, way-up light, lost cache, calming)
- Did: (1) `EventChoice.bypass` marks a trap's cheap choice (step over / edge along / step around; both hollow-floor choices); a trap passed that way goes in `map.marks["set_traps"]` and springs (`_spring_trap`) when walked onto again, once. (2) Draughts/antidotes use `brew_drink`, food and herbs `pack_eat`; `Sounds.item_volume` plays eating +4 dB and drinking -1 dB (the eat recording is very quiet). (3) The way up glows too (`ASCENT_GLOW`, pale). (4) The king's lost cache landmark always gets a buried cache (`_stock_lost_cache`, `marks["lost_cache"]`). (5) `Companion.change_strain(amount, calming)`: deliberate relief (eating, rest, calming herbs, event/shrine relief, sleep brew, combat steadying, the gate) never leaves a hero Panicking; a calming boon (Quiet heart) also lifts 10 strain at once. (6) Panic bolt 0.08. (7) Verified on a copy of the owner's save: floor 1 rebuilds with the survey site, reachable, and searching sets `found`. `tools/playtest_nov23_check.gd`.
- Next: owner playtest.
- Watch out: light alone (a lantern's per-step relief) is not "calming", so darkness panic still needs a real remedy.

## 2026-11-23 – Claude (boon tips, music levels, chest controls, glowing pit)
- Did: shrine boon chips on the event screen carry a hover description (`changes[i]["tip"]`, set in RoomEvents for boons). Music: camp 0.85, cave 0.85 (`Music.PLACE_VOLUME`); out of light, underground places (`UNDERGROUND`) swell to 1.1 (`Music.dark`, set in `_update_lantern`, eased over 2 s). Chest screen: `KitExchange.double_click_moves` (chest only) takes on double-click; Take all is now a labelled button between the contents and the pack (in the workspace row, hidden for stash/merchant/smith as before); the pack side says "Put back" instead of "Leave". Way down: `LevelBuilder._add_descent_glow` adds a warm OmniLight and an additive radial patch at every STAIRS_DOWN cell (steady; no motion).
- Next: owner check of the glow brightness and the music levels by ear.
- Watch out: tests holding an exchange tile across a take must not compare it to null afterwards (it's freed when the screen re-renders).

## 2026-11-23 – Claude (no profit from the camp's issue)
- Did: owner asked that players can't profit from camp supplies. Gold: already impossible (CampState.sell only buys TREASURE; supplies can't be sold). Items: the return top-up (`CampState.top_up_torches`) now counts the stash too, so issued torches/rations stored in the tent can't be piled up trip after trip (same rule as charity torches, #86). `tools/quartermaster_check.gd` covers both. Merged ChatGPT's #288 earlier today.
- Next: if the owner still wants it, issue items could become separate, plainer, unsellable "camp" versions (owner's suggestion); not needed for the exploit as things stand.
- Watch out: nothing.

## 2026-11-22 – Claude (owner playtest round: tutorial, torch button, tent, containers)
- Did: (1) tutorial cards hide while an event screen or prompt is up and come back after (`_layout_hint` `waiting`). (2) The opening's knife drop is guided: `scripts/spotlight.gd` dims all but the next control (`PackScreen.guide_target`: the knife, then its Drop), the Pack can't close until it's dropped, and the card adds "Anything you drop is left behind for good". (3) HUD Torch button beside Pack (`scripts/torch_button.gd`: count, light-left bar for torch or lantern; press = `_quick_torch`, also allowed during the opening's light card). (4) The tent alone sizes its panel to the painting, centred over the camp (`CampScreen._place_activity`). (5) Preparation has Back to camp (and Escape): main loops on `cave_chosen` until `PreparationScreen.decided(true)`; nothing about the trip is settled before Enter (leave_behind is undone with rejoin). (6) Container events (kind CHEST, outside the opening) hold their finds (`RoomEvents.hold_loot` -> result `held`) and the tier loot (`_open_tiered(..., into)`) and offer them in the chest screen (`_offer_finds`): hover cards, Take, drag, Take all; what's left stays behind; gold goes straight in. (7) No party arrow on the dark map. (8) Exchange screens (stash, merchant, chest) keep a fixed item-card strip height (`KitExchange.DETAIL_HEIGHT`). (9) Quest 1: the owner's saved floor 1 (an older copy) had no site; a descent from that save rebuilds it with the site (verified on a copy). Visible quests' sites now show their amber cairn on the map from arrival (and widen the full map to include it).
- Next: owner playtest. Leftovers in a container are lost when closed; they could stay inside for a later visit.
- Watch out: tests that open a container through `_run_event` now get its finds in `_chest`, not the pack. `main_hero_down_check` failed once on a random roll and passed four reruns.

## 2026-11-22 – ChatGPT (cohesive camp and sharp gold, #286/#289)
- Did: repainted terrain with an earth tent pad, weathered the tent exterior to match it, and made a grounded recruitment hearth with low seats and food on a stump table. Re-registered the existing anonymous ambient figures; candidate/service visibility is unchanged. Preserved the approved tent interior. Pack now has the same top-right safe-area anchor/size in camp and exploration, with the map below it. Camp effects follow Settings when opened and after Settings closes. Replaced the stash's enlarged 20px gold symbol with a sharp 512px-import coin painting; gold values/transfers and compact HUD glyphs remain. Built-in ImageGen prompts and exact output hashes are in the asset manifests; `docs/camp-cohesion-and-currency.md` records the handoff.
- Next: owner review of the combined art delivery. Native captures/gallery: `build/local-camp-cohesion-v5/inspector.html`.
- Watch out: imported camp textures are capped at 1024px, so site.gd scales from actual imported dimensions to preserve contacts. No physical iPhone run. Other station portraits/art retain highres-v4 and the same arrival/story rules.

## 2026-11-22 – ChatGPT (tutorial hearth and fallen companions, #285)
- Did: created a true 3D dying hearth and two anonymous fully clothed static bodies, brown supine/slate prone. Public original recruit/mine geometry only; no private body/Mixamo or named likenesses. Main's art defaults use them, with fire following live effects preferences and exact still mode. Also replaced the burnt/lit wall torch dressing with a solid worn iron/wood model (#287), preserving mounts and mood-light budget. Native 22-check phone review, 35 torch checks, complete opening playthrough and recovery assertions pass. Sources, local masters and captures: `docs/tutorial-campfire-and-bodies-3d.md`.
- Next: owner review; campsite cohesion/grounding and consistent Pack position requested while this batch was being checked are a separate follow-up.
- Watch out: `body_scenes` is shared with anonymous lost-body recovery. Existing story-package references to the old paintings stay unchanged. No physical iPhone check or new death animation.

## 2026-11-22 – Claude (softer darkness, less bolting, quieter camp music)
- Did: owner found panic plus a blank map too punishing. In the dark the map now keeps the explored part of the room or hallway you're in and of the room with the way up (`Minimap.dark_cells`, new `DungeonMap.area_around`: a room, or connected corridor floor up to passages), with a caption "Too dark: only this place and the way up"; landmarks/quest cairns outside it hide; openings into hidden parts are dashed. Panic bolt chance 0.15 -> 0.12 per step. Camp music 10% quieter (`Music.PLACE_VOLUME`, `volume_for`). Checks: darkness_check (partial map), batch_check (camp volume).
- Next: owner playtest of how the dark map and bolting feel.
- Watch out: "the exit" is read as the way up (the way back to camp); the way down isn't shown in the dark.

## 2026-11-22 – Claude (merged ChatGPT's five open PRs)
- Did: owner asked to merge all open PRs: #265 ranged/focus icons, #267 mine life (bats, mice, dust), #276 finer passage webs, #270 skill-tree/menu concepts, #273 player tent and brass menus. Code merged cleanly; only NOTES/AGENTS/DESIGN/animation-library conflicted, resolved by keeping both sides. Five checks then failed only because of intended changes, so they were updated (not loosened): back/recruit read #273's new brief (stats under the name, "Equipped: ..." instead of an arrow); gold opens the stash through the tent's chest; environment_3d accepts #274's `web-silk-v2` webs; mine_life uses the renamed `view_above` setting, turns the board on with `overhead_from_floor = 1`, and takes the suite's `desk <dir>` args. Added the missing `.gdignore` to the gothic-buttons and skill-tree concept folders.
- Next: owner playtest of floors 1-4 (#119) with the new menus; owner review of the 3D art issues (#246/#247/#250/#252/#255); #275/#277 can close after play. ChatGPT's treatment bundle (`art/props/treatment-supplies-v1`) is still unused.
- Watch out: older codex branches without PRs (camp-story-arrivals, fortress-treatment-art, mining-finds-trainer-art, regional-equipment-icons, prayer-art-stool, padded-expedition-jacket-draft) are already on main in substance or deliberately left out; don't merge them blindly.

## 2026-11-22 – Claude (owner playtest: missing quest site, lantern, bigger floors, issue, darkness)

- Did: (1) A floor kept from earlier the same day is rebuilt on arrival if an active story quest's site is missing from it (`main._missing_quest_site`); the owner's floor 1 had no survey site while its way down stayed shut. `tools/quest_site_check.gd`. (2) Skip the tutorial no longer hands over a lantern (the escape doesn't either). (3) `FloorGenerator`: 35x35 (was 31), up to 13 rooms of 3-5 (was 9 of 3-6), loop chance 0.7: about 40% more floor, slightly less doubling back. (4) Quartermaster's issue: `CampState.ISSUE` / `issue_level` / `raise_issue`; every return tops up to the issue (baseline 3 torches; Field 30g: 4 torches + ration; Full 60g + 3 coal; Expedition 100g + 2 copper ore). Bought on the mine path panel. `top_up_torches` keeps its name and return value. `tools/quartermaster_check.gd`. (5) Out of light: `Party.set_light(0)` is a faint glow that dies past the next square, `Minimap.dark` shows "Too dark to read the map" (corner and full map), and walking in the dark marks only the square you stand on (`Party._reveal`). `tools/darkness_check.gd`.
- Next: owner plays; tune issue prices and the dark glow on a real screen (captures are dim by nature).
- Watch out: bigger floors change every seed's layout; tests that need a feature search seeds rather than fixing one.

## 2026-11-22 – ChatGPT (companion seat-fit polish and regional equipment)

- Did: owner requested these, then merge. New private editable jacket copies
  have a cutaway hem and revised low cloth weights; fixed stool/floor and all
  source animation remain intact. Waist visibility also restores correctly
  with trousers off. New local review: `build/local-companion-polish-v1/review/inspector.html`.
  Imported the previously unmerged #220 production tools; earlier assets stay
  untouched. Four built-in ImageGen adaptations now match the live sleeveless
  quilted coat, studded jerkin, short scale shirt and round goblin shield.
  Only icon references change; all 22 old regional candidates have dispositions.
- Checked: 1,221 source chair frames have no garment/seat-volume intersections;
  972 independent export/reimport, 5,128 lineage, 6,488 native wardrobe, 4,082
  headless and 123 focused native contact checks pass. Regional icons: 98
  native checks/24 Pack-loot-merchant captures; gear-model/gear/save regressions
  report fails=0. All GPU checks use private desktops without taking focus.
- Handoff/rebuild/source prompts: `docs/companion-polish-and-regional-equipment.md`.
  Source walk/death/hand/foot limitations and loop choices remain #218; no
  private character media enters Git or replaces live game companion bindings.
  Owner visual and physical iPhone review remain. Active main-checkout design
  edits are excluded from the merge.

## 2026-11-22 – ChatGPT (puzzle fittings, then five elite leader looks)

- Did: #281/#282 on `codex/puzzle-props-and-elite-looks`. Replaced simple live
  puzzle fittings with uneven plank doors, the correct-face bolt, lock plates,
  a chained lever and open-bow key, sharing the refined mine materials. Kept
  the existing chain gate and seated skeleton. Added Old Whisker, Pale Spinner,
  Skarn, Hollow Foreman and Gristle wrappers with distinct palettes and original
  bone-mounted details; original animated GLBs/rigs/clips are untouched.
  Elites.types privately overrides only the leader model for patrol and combat;
  normal followers, sprite setting fallback and all rules remain intact.
- Checks: 73 puzzle art, 678 leader pose/fit and 60 live patrol/combat/fallback
  checks passed. Existing puzzle check covered 1,200 floors and saved states;
  named-elite check covered selection, marks, patrol/retreat and gilded hoards;
  both report fails=0. Private GPU desktops never took focus. Handoff/source
  record: `docs/puzzle-props-and-elite-leaders.md`. Local gallery, 81 actual
  captures and editable masters: `build/local-puzzles-elites-v1/inspector.html`.
- Next: review/merge this branch, then owner visual and physical iPhone review.
- Watch out: no new animation Actions; retain inherited actor API/held poses.
  Source spider uses 8x4 palette UVs (the variant material's scale/offset is
  intentional). Existing combat action panel partly covers short foes at
  adjacent range on small screens; this batch does not change global UI.
  Earlier mine-polish builder now has a main guard for safe helper import;
  its CLI export body is unchanged. Unrelated main-checkout edits were left alone.

## 2026-11-22 – Claude (chest art hooked up; old containers keep their own loot)

- Did: merged ChatGPT's `codex/mine-polish-and-loot-chests` into main (fast-forward; PR #280's work). New `data/events/chest_common.tres` ("A chest", weight 5, every floor) uses `art/props/chests-v1/common.tscn` and is now the commonest kind-2 event. Silver/gold hoard events point at their own chest scenes. Owner: the old containers stay, with their own loot families and lower quality than a chest: `ChestTiers.CONTAINERS` (by event file name) gives a pack supplies, a tool rack tools, workings/seams ore, a buried cache valuables, a goblin stash scrap (two from floor 3), never gear; the strongbox's coin flip is its whole prize. A real common chest adds 3 + 2 x floor gold and a 35% gear find (`LOOT["common"]`, `GearGen.drop` chance override). Ladder: container < common < silver < gold. `tools/chest_tiers_check.gd` covers it.
- Next: owner plays; tune `CONTAINERS` chances and `LOOT` numbers.
- Watch out: chests face their default +Z, not the way the party came in. Other events still use only their own contents.

## 2026-11-22 – ChatGPT (mine shape/material pass and three loot chest types, #278/#279)

- Did: refined eight mine scenes (supports, standing/hanging lanterns, miners' shrine, old workings and rails) with hewn/chipped shapes, joinery/repairs, worn metal and metre-scaled directional grain. Dressing and two event art paths now use the new family. Added common/silver/embellished gold chests with distinct profiles/fittings and registered closed/open/empty lid states. `art/props/chests-v1/{common,silver,gold}.tscn` wrappers match Claude's chest-tier dispatcher; silver/gold now select their own models. Review/source/rebuild notes: `docs/mine-polish-and-loot-chests.md` and `art/concepts/mine-polish-v2/inspector.html`.
- Next: review/merge PR #280 (`codex/mine-polish-and-loot-chests`). Physical iPhone performance remains. Chest rarity/reward assignment stays with the game dispatcher. After merging the tier code, all 260 art checks, 12 tier-gameplay checks and the gallery checks pass.
- Watch out: new meshes use physical UVs/UV2 and vertex colours with separate shared material families, not palette-point UVs. Keep old atlases off them. Verified CC0 originals and earlier libraries remain intact; editable Blender masters stay local. Active game-design edits in the main checkout were left untouched.

## 2026-11-22 – Claude (chest tiers: common, silver, gold)

- Did: owner request (ChatGPT is making the chest art in parallel). `scripts/chest_tiers.gd`: a chest's tier is `map.marks["chest_tiers"][cell]` (absent = common). Common keeps its event's contents and the old chance of a find; silver adds a certain one-modifier find, 10 + 5 x floor gold and a 35% trinket; gold a two-modifier find plus a second find, 30 + 12 x floor gold and a 70% trinket (`ChestTiers.LOOT`, main `_open_tiered`). Silver: the chest behind every lever/key puzzle (`puzzle["chest"]`, event `data/events/chest_silver_hoard.tres`) and a lair's hoard. Gold: a named elite pack's hoard and the Goblin King's (on top of his unique trinket). Hoards are real chests left where the fight ended (`main._drop_chest`). `tools/chest_tiers_check.gd`.
- For ChatGPT's art: put the scenes at `art/props/chests-v1/common.tscn`, `silver.tscn`, `gold.tscn` (floor-centred, front +Z like the other props, with a `state` property taking "closed" / "empty" as `expedition-3d-v1/chest.tscn` does). Silver and gold are picked up automatically; until then they're the expedition chest with a silver or gold glint. Common chests still use each event's own prop (strongbox, pack, workings); swapping those to the common chest is a one-line follow-up.
- Next: owner plays; tune `ChestTiers.LOOT` if hoards feel too rich or thin.
- Watch out: hoard events have min_depth 99 so they never come up as ordinary chests.

## 2026-11-22 – Claude (named elite packs, #277)

- Did: owner request. Random elites in ordinary fights are off (`CombatState.RANDOM_ELITES`). Instead `scripts/elites.gd` gives each floor a chance (25/40/50%) of one named pack, chosen when the floor is built (main `_choose_elite`, seed +59, kinds already beaten only) and kept in `map.marks["elite"]`. It patrols between rooms on the map with a coloured glow (`Roamers.Group.named/patrol`, main `_spawn_elite`, `_patrol`), noticing and closing in like other groups. Fights are `_fight_kind == "elite"`: `Elites.empower` names the leader, gives it both marks and +30% health, followers one mark. Victory: `_elite_won` (tier-2 find + gold) and the pack stays beaten for that floor's day; running leaves it patrolling. `tools/named_elites_check.gd`.
- Next: owner plays; balance (the bot report predates this); own looks for the leaders.
- Watch out: CombatState.ELITE_CHANCE/MAX_ELITES are now unused by the game.

## 2026-11-21 – Claude (floor puzzles, #275)

- Did: owner request. `scripts/puzzles.gd` lays up to three puzzles into floors 1-4 after packages and the refuge (main `_go_to_floor`, seed +43): a one-way door on a loop (barred on the side nearer the stairs; `bolt` is the cell it opens from), a lever and chain gate shutting a dead-end side room (a nest fight behind it from floor 3), and a key with a dead explorer far away opening a locked side room. Each side room gets a chest. `Puzzles.solve` replays the floor from both staircases and any puzzle that would break solvability is dropped. State lives in `map.marks["puzzles"]` (saved with the map); shut doors, levers and key spots are `map.solid`, worked in main `_work_puzzle` from `_on_party_interacted`. Looks: `scripts/puzzle_props.gd` (built shapes; the gate is #246's flow-gate). `tools/puzzles_check.gd` (1,200 floors solvable, each puzzle played, save/restore; with a shots dir it captures each piece).
- Next: owner plays; real 3D door/lever/key art could replace the built shapes; floors 5+ need the solver to know about water first.
- Watch out: quest sites (with a margin), their events/fights, the refuge and the fortress hall/gates are kept clear of puzzles.

## 2026-11-22 – ChatGPT (refined passage spider webs, #274)

- Did: restored the original fine-silk painting at full resolution on gently bowed, two-sided meshes, replacing the sparse 3D wheel in cave/fungal themes. Registered torn silk keeps frayed side/top anchors and a real clear centre. Earlier art and corner dressing remain intact. Source pixels are unchanged and hash-pinned; one texture is shared by both states. See `docs/refined-spider-webs.md` and `art/concepts/web-silk-v2/inspector.html`.
- Next: review/merge `codex/refined-spider-webs`; physical iPhone performance remains to check. Native Mobile checks pass on the private desktop without foreground activation.
- Watch out: Party/LevelBuilder still own tearing, passage state, restore and clearing. No travel, strain, timing, collision, saves or character-animation rules changed. Claude's active puzzle work in the main checkout was left untouched.

## 2026-11-21 – Claude (view from above switched off)

- Did: owner: keep the view from above off on all floors and in all fights for now. `Main.overhead_from_floor` defaults to `OVERHEAD_OFF` (999), so the View button, V and the board camera never come up; the Settings switch is commented out in settings_screen.gd. All the code stays; board checks still set `overhead_from_floor = 1`.
- Next: to bring it back, set `overhead_from_floor` (e.g. 4) and restore the Settings line.
- Watch out: fights on the map still happen, seen through the party's eyes.

## 2026-11-21 – ChatGPT (live tent, brass menus and fitted item briefs, #271/#272)

- Did: owner-approved tent painting is live through `tent_interior.gd`: cot Rest, chest Store, hover/focus outline and brief press feedback. Existing CampState/stash rules remain authoritative; paper is reserved for later statistics. Shared Field kit/UiTheme and menu overrides now use the approved Reliquary brass nine-slice family, including title, camp, inventory/trade, settings/journal, hero selection, events/results and combat help. The title list scrolls on short windows. Equipment icons fit the cloth inside the roll; briefs remove the duplicate image/replacement prose and keep damage/accuracy or defence in a fixed row beneath the name. See `docs/player-tent-and-brass.md` and its review gallery.
- Next: review/merge the delivery branch. Native checks use the #253 private desktop; physical iPhone review remains. The table is ready for future statistics content.
- Watch out: button/panel chrome now uses StyleBoxTexture; duplicate as StyleBox rather than casting to StyleBoxFlat. Keep rarity, conditions and physical inventory glyphs distinct from menu chrome. Tent painting approval and its pixel hash are pinned in `art/camp/player-tent-v1/approval.json`; generation prompt/provenance is retained. Claude's active camp edits in the main checkout were not overwritten.

## 2026-11-21 – Claude (first person by default)

- Did: owner chose first person on floor 4 too. The view-from-above setting is now `view_above`, default off (renamed from `tactical_view` so saved "on" values are left behind). It still only works from floor 4; with it off, the King's hall is fought on the dark stage. Checks that test the board turn it on and restore off.
- Next: nothing.
- Watch out: use the "view_above" key, not "tactical_view".

## 2026-11-21 – Claude (first floors through the party's eyes)

- Did: owner playtest: exploring from above made the early floors less fun. Floors 1-3 now stay first person for exploring and fights; the View button and V only work from floor 4 (`Main.overhead_from_floor`, `_overhead_allowed`, `_overhead_on`). The setting is kept and labelled "View from above, floor 4 on (V)". Board checks (tactical, enemy_models, framing, readability) set `overhead_from_floor = 1` so they still test the board on early floors. `tools/early_floor_view_check.gd`.
- Next: owner decides whether floor 4 should start from above (the setting still defaults on) or in first person.
- Watch out: with the setting on, arriving on floor 4 lifts the view; the King's hall is fought on the board.

## 2026-11-21 – Claude (battle music ends with the fight)

- Did: owner report: the battle music kept playing after fights. main.gd asked for the place's music while `_in_combat` was still true, so `_play_place_music` skipped it. It now runs after `_in_combat = false`, with a slower 4s sine fade (`Music.AFTER_FIGHT`, `play_with_fade`). A change mid-fade (a fight right after a fight) kills the running fade first. main_hero_down_check asserts the cave music is back.
- Next: owner listens.
- Watch out: nothing.

## 2026-11-21 – Claude (title menu fits the window)

- Did: owner report: Quit fell off the bottom of the title screen (five buttons since Skip the tutorial). `title_screen.gd _apply_margins` now gives way on the top margin, then the button gaps, so every button fits the 648-high base view. `tools/title_fit_check.gd` (needs the renderer for real sizes: run through background_godot.py).
- Next: nothing.
- Watch out: headless runs report a square viewport, so the check only means something with a real window size.

## 2026-11-21 – Claude (recruitment fire lineup)

- Did: owner request. The fire shows recruits as condensed cards on the left and the party lineup on the right: Front and Back rows, three places each, with face, name and health. Click a recruit (or drag their card) then a place: an open place hires them into that row (`CampState.hire_into`), an occupied one swaps them (`CampState.swap`: the member goes back to wait by the fire; the founder stays). Click a member then a place to move rows (trading places with whoever is there); a picked member gets Dismiss. Invite still works. Cards/tiles are PanelContainers with a see-through overlay button (`_overlay`) so they size from their contents. recruit_check/camp_check updated; desktop and phone captures checked.
- Next: owner tries it.
- Watch out: rows set here are the starting rows for fights (Companion.row).

## 2026-11-21 – ChatGPT (approved brass and full-width skill paths, #268/#269)

- Did: owner selected Reliquary brass ("works great"); recorded in `DESIGN.md` and the button study's `selection.json`. Skill concept now has horizontal class training above personal paths across the width, with no reserved description column. Inventory-style cards appear beside the source on hover/focus, pin on click/tap and dismiss on leaving an unpinned preview, outside click, Close or Escape. Long content scrolls; the selected source remains reachable. Updated captures and `validation.json`.
- Next: review the revised skill concept in PR #270; adapt the approved brass frames to Godot with fixed corner widths during live menu hookup.
- Watch out: this is still the presentation concept; rank counts, new traits and unlocks are not approved gameplay. Four landscape sizes, 36 source/card placements, keyboard, hover, pinning, emulated touch and long-text/safe-margin checks pass in headless Chrome. Physical iPhone validation remains.

## 2026-11-21 – Claude (smoother 3D model animation)

- Did: owner request. `scripts/anim_tidy.gd`, called by the three model actor scripts (combat-roster, field-creatures, rat): moves now cross-fade (0.14s; hurt 0.06s) instead of snapping, a repeated one-shot (two attacks in a row) starts over, and bone flips are spread over neighbouring keys along the shortest turn. The flips were in the shared goblin `fall` (spine and left leg turning 100-144 degrees in one frame, on all eight goblin-base models). Still mode is unchanged (exact frames). Loop seams were already clean. `tools/animation_audit.gd` lists each clip's biggest step; `tools/animation_smooth_check.gd`.
- Next: owner looks at it in play; if a strike now feels soft, lower `BLEND`.
- Watch out: the fix is applied at load to the imported clips, not in the .glb/Blender sources; a re-export keeps the flips in the files but the helper still evens them out.

## 2026-11-21 – ChatGPT (small mine life, #266)

- Did: added occasional tiny bats, scurrying mice and falling ceiling dust to lit exploration on floors 1–2, through `Ambience.mine_life`. Reuses the existing rat run and cave-bat flight at small scale; source models/materials stay intact. One short effect at a time, independent cosmetic RNG, empty reachable cells and overhead revealed-cell checks. Hides during combat, opening, camp, menus and weak light; screen flashes/moving effects off clears it immediately. See `docs/mine-life.md`.
- Next: merge the branch after review; tune frequency during play if desired. Native phone-size captures stay local under `build/local-mine-life-v1/phone`; physical iPhone review remains.
- Watch out: cosmetic only: no loot, targets, collision, sound, encounter changes or saved wildlife. Keep the feature on the first two floors until later regions get their own atmosphere. Claude's current working-copy edits were left untouched in the main checkout.

## 2026-11-21 – ChatGPT (skill layout and gothic menu concepts, #268/#269)

- Did: selectable `art/concepts/interface/skill-tree-v1/inspector.html`: shared class-training seals above larger personal traits, portrait selection, hover/pinned inspection and phone tap cards. Corin/Branna show the same Melee training with different personal paths; Mara/Alwen include Scout/Mage alternatives. Three gothic button studies in `art/concepts/interface/gothic-buttons-v1/inspector.html` each show flat-left, double-beveled and flat-right placement variants. Nine scalable original frames, source generator and review captures included. See `docs/skill-tree-concept.md`.
- Next: owner reviews the layout and chooses a button treatment before any live UI hookup. Reliquary brass is the suggested gothic option; iron is quieter. Keep production corner widths fixed when adapting to Godot.
- Watch out: concepts only. Current skills remain permanent and expedition levels temporary. New rank counts, bonuses, critical mechanics, Branna traits, extra personal slots and story unlocks are proposals. No live screens, rules, saves or character resources changed. Chrome review fits both skill sections at landscape-phone sizes; physical iPhone review remains.

## 2026-11-21 – Claude (Skip the tutorial on the title)

- Did: owner request. The title has "Skip the tutorial": it opens the hero screen, then starts a new game at camp after the commander's first talk, as the escape leaves it (the hero has the fallen companion's weapon, starting supplies and the same partial camp). `SaveGame.skip_opening`, main `_skip_opening`. `tools/skip_opening_check.gd`.
- Next: nothing.
- Watch out: it replaces any existing save, like New game.

## 2026-11-18 – Claude (bodies after a wipe; named vs random, #180)

- Did: owner rule 2026-11-18. A full wipe wakes only the main hero at camp; every other companion's body stays on the floor they fell on (`CampState.lost_bodies`, with worn kit). Entering that floor lays them in far room cells (`main._place_bodies`, `map.marks["bodies"]` cell -> name, solid) with the opening's body props, and the floor message names them. Walking into one carries it (`CampState.carried`); a normal return hands carried bodies to the nurse (`bring_home` -> `fallen`, revive as before); a wipe while carrying drops them on that floor. Saved as `lost_bodies` / `carried`. Named companions now roll two strengths (random recruits one), and `Equipment.named_for` makes gear only that named companion can use (`Classes.refuses`); no such item is authored yet.
- Next: owner picks signature gear per named companion if wanted; the map could show where a body lies once seen.
- Watch out: the cave re-seeds each day, so a body's cell moves with the new layout (it stays on its floor). `tools/lost_bodies_check.gd`.

## 2026-11-18 – ChatGPT (Floor 4 merges and ranged/focus icons, #260)

- Merged #261 (Overlook and trainer), #262 (named animated portraits) and
  #264 (six early 3D enemies and Bitter Moss). Handoff-note conflicts retain
  both sides. The Bitter Moss and Floor 3 iron quests stay current.
- Added generated sling, short-bow, prayer-wand and oak-staff icons at
  128 and 64 px. Equipment resources and base catalogue use the new images.
  Prompts, hashes, export checks and preview in `docs/ranged-focus-icons.md`.
- Checked the real purchase flow and Pack inspection at 1278 × 590 on the
  private desktop. Seven equipment, story, camp and save regressions passed.

## 2026-11-18 – ChatGPT (remaining early enemies and Bitter Moss, #251/#238)

- Added original low-poly models for the cave bat, rock beetle, hollow
  miner, gas-bloat, lamp-eater and breach hound. They keep each enemy's
  existing rules and alternate painted scene.
- Bitter Moss now has a dedicated fresh and scraped 3D prop in the real
  Floor 2 quest. See `docs/early-creatures-3d.md` for the model and prop review.
## 2026-11-18 – ChatGPT (named companion portrait layers, #197–#199)

- Added unique animated PortraitSets for Branna, Nessa and dirty-blonde
  Maelin. Face-specific clean plates and matching neutral patches reproduce
  the approved busts. Each rig has separate condition and lighting layers.
- Review paused frames at 192 or 96 pixels through the named-cast gallery.
  Named recruits and older named saves use their own fitted rigs.

## 2026-11-12 – ChatGPT (named companion likenesses, #197–#199)

- Owner approved Branna, Nessa and Maelin's dirty-blonde revision. Use
  `maelin-v3.png` for her rig. The gallery shows the approved likeness
  and both earlier studies at 192 and 96 pixels.
- All three are ready for facial layers. The Rook face assignment remains
  open. See `docs/named-cast.md`.
## 2026-11-12 – ChatGPT (camp art hookup, #190 / #238 / #240)

- Did: connected the Overlook to the Floor 3 scouts' refuge. The fire uses
  the existing once-per-expedition rest, the chests open the persistent
  stash, and both paths return to exploration. The scene shows only
  supported appearances for the actual party and respects reduced motion.
- Added: trainer shelter and portrait after a successful Floor 3 return.
  Bulwark, Steady hands and Steel nerves cost 12 gold each. The King bounty
  unlocks Iron hide for 24 gold. The Bitter Moss nurse quest and Floor 3
  iron quest are preserved from main.
- Review: the private chair trial lifts the side and rear hem without
  changing the rigs, clips or fixed stool. See `docs/camp-art-hookup.md`.
  Named portrait animation is waiting on likeness and reuse sign-off.
## 2026-11-18 – Claude (full suite after the 11-17 batch)

- Full suite: 70 of 73 passed first time. Fixed the three: `merchant_nurse` replies now use summary labels with a line per starting hero (builder updated, rebuilt); held_light_check sets first person (the default view is now above, #248); small_items_check counts the four new smith weapons in the forge's fine stock. All three pass now.

## 2026-11-18 – ChatGPT (goblin models and view toggle, #251)

- Resolved the model branch against the view toggle. The Captain's dark
  stage switches to first person before applying its lighting and cull mask.

## 2026-11-17 – ChatGPT (Gate Captain and Goblin Brute, #251)

- Built two rigged goblin models with distinct equipment and combat poses.
  The Captain has a brass horn rally and a raised cleaver warning.
  The Brute raises a two-handed maul and lowers it when recovering.
- The Brute uses the model on the overhead board. The Captain's lair retains
  its dark stage and uses the Captain model with 3D enemies enabled. The
  earlier paintings remain available through the 3D-enemy setting.
- Rebuild, editable masters and local review in `docs/goblin-elites-3d.md`.
## 2026-11-18 – Claude (the named cast and bringing back the dead, #180/#201)

- Owner decisions (2026-11-17): resume the named cast, with random recruits still filling gaps; the nurse can revive a fallen companion only if their body was recovered, for a price and a lasting scar.
- Did:
  - `scripts/named_cast.gd`: Branna (Melee; after the commander's report), Rook (Fixer, Fixer-a rig; after meeting the merchant), Nessa (Scout; first floor-2 return), Maelin (Mage; after the bitter moss). They come to the fire once each (`CampState.named_met`) and wait there; the daily rotation skips them. `Companion.named_id`. Faces: the #197–#199 likenesses copied to `art/portraits/named-cast-v1` as still portraits (no blink/talk rig yet); Rook uses fixer-a (not yet reserved from the random pool).
  - Resurrection: a companion who falls while the party gets home is carried out (`CampState.carry_home`, main's return loop; not on a wipe). At the nurse: "Bring X back" for 40 gold; they lose 3 maximum health for good, wake shaken, and wait by the fire. `fallen` is saved.
  - Checks: new `tools/named_cast_check.gd`; save_check hires a random recruit (named ones have still portraits).
- Open: wiped parties' bodies can't yet be recovered on a later trip; named portraits need eye/mouth rigs (ChatGPT, #197–#200); named companions use their class's voice lines.

## 2026-11-18 – Claude (any armour weight for anyone, #192)

- Owner decision (2026-11-17): anyone may wear heavy armour, with penalties; Melee shrug off part of it.
- Did: `Classes.refuses` no longer locks body armour (the back slot keeps its rules). `Classes.ARMOUR_DRAG` / `armour_drag`: heavy costs a Scout or Fixer 1 more initiative, a Mage 1 for medium and 2 for heavy; a Melee 1 less for heavy. `Companion.effective_initiative` applies it. bases.json "classes" body lists now allow all weights. Class descriptions updated. gear_check covers it. There is no dodge stat in the game, so the penalty is initiative only.

## 2026-11-18 – Claude (slings, bows, staff and wand, #260)

- Owner decisions (2026-11-17): ranged weapon items that learn mastery; spells don't gain their own mastery, the staff or wand does.
- Did:
  - New weapons (bases.json + data/gear): Leather sling (2–3, reach, no Strength), Short bow (region 2, 2–4), Prayer wand (1–2, reach, focus), Oak staff (1–3, melee, focus). Alwen's Split walking staff is now a base and a focus. All sold by the smith.
  - `Equipment.focus`; `Spells.focus_power` (+1 at the focus's mastery 3, +2 at 6): Mend +2 per step, Holy light +10, Watchful eye +20, Bind +1 turn at 6. Casting in a fight credits the focus like a hit (mastery stays combat-only).
  - New Scout and Fixer recruits carry a sling item, Mages a wand (the built-in `reach` stays for old saves).
  - Placeholder icons drawn in `art/items/ranged-focus-v1` (sling, short bow, wand; oak staff from starter-v1). Proper icons requested on #260.
  - magic_check covers focus power, cast credit and recruit kit; gear_check counts the new bases.
- Bot (5/hero): no stuck runs.

## 2026-11-18 – Claude (strategic / exploration view toggle, #248)

- Owner decision (2026-11-17): a toggle between the strategic (overhead) view and the exploration (first-person) view, left to the player.
- Did:
  - The overhead view (`tactical_view.gd`) now also runs while exploring (`enter(main, null)`): light-limited shroud, ceilings hidden, room groups out of the light hidden, tap a tile beside the party to step. `enter` can be called again while up to switch between a fight and exploring; `refresh_level` re-hides a new floor's ceilings.
  - main: View button beside Pack ("Above"/"Eyes") and the V key (`_toggle_view`); `_wants_overhead` / `_apply_view` on floor changes, fight ends, Settings close. The setting `tactical_view` is the same choice, now labelled "View from above (V)". The opening, camp and the dark stage stay first person. Field fights follow the choice, also mid-fight. The hand-held light hides while viewing from above.
  - Default stays "above" (the board fights the owner chose); first person is one press away.
  - tactical_check covers V both ways and exploring from above after a fight; enemy_models_check drops to first person before checking the climb roots.

## 2026-11-17 – Claude (camp services earned through quests, #238/#123)

- Owner decisions (2026-11-17): nurse and smith tied to quests; floor-3 ore quest; nurse quest with moss from floor 2.
- Did:
  - New quest `healing_moss` ("Bitter Moss", the merchant, floor 2): `merchant_nurse` talk at his stall once he trades; package `healing_moss` (a moss patch on floor 2); on the next return the nurse is there (`Story.on_return`) and introduces herself at her tent (`nurse_arrival`; camp_screen plays treatment talk at its own site).
  - The smith arrives after a return from floor 2 (`CampState.smith_after_floor`, set in `begin_arrivals`; `record_depth`), with `smith_arrival`, then his iron errand; the iron seam package moved to floor 3 (Hask's line too).
  - New stories no longer use `ARRIVAL_DAY`; older saves with a pending day still get it.
  - Builder: `tools/story/build_camp_services.gd`. first_days_check and story_check updated; bot listens at the nurse's tent.
- Bot (5/hero): moss done by day 2–4, iron by day 5–7, no stuck runs.

## 2026-11-17 – Claude (#118 Mage voice and light lines; #117 floor-4 landmark; #51 closed)

- #118: Mages had borrowed the Brawler's lines; `data/dialogue/recruit_mage.tres` gives them their own (ROLES "voice" key; a Mage hired earlier with the Brawler's lines takes the new ones). Every recruit voice gains torch_out / torch_lit / dark, so a recruit leading the party speaks for the light. Mage description/perk now describes prayers (was "spells, once they exist"). reactions_check covers all of it.
- #117: new floor-4 landmark "The goblins' cages" (dead end: two hanging cages on brackets, bones, goblin mark, a torch; fortress-waterworks 3D pieces). Floor 4 had only the trophy crossing. main.gd now places landmarks before the fortress dressing, whose cages skip landmark cells (landmarks_check). The landmarks already use the 3D decor through Dressing.MODELS.
- Left on both issues: the owner's playtest questions (whom would you hate to lose; which places you recognise).
- #51 closed by the owner.

## 2026-11-12 – Claude (#219 owner decisions: bracing, shields, buckler; #260 opened)

- Owner decisions (2026-11-12): King difficulty stays; braced blows teach armour/shield half (food and light still drain while you stall); back-row armour stays as is; shields learn only from blows their guard stops; the smith sells a buckler.
- Did:
  - `CombatState._credit_blow` / `_shield_blocks` / `BRACED_MASTERY` (0.5): armour and shield credit from a landed blow, halved while bracing; the shield only when the blow comes from the front (the same test as its guard).
  - `data/gear/buckler.tres` (bases.json buckler now `live`), in `SMITH_STOCK`; the smith's "coming once there are rules" shield line is gone.
  - mastery_check: braced half; a blow from behind teaches armour but not the shield.
  - Opened #260: back row melee with long weapons already works (spear), but ranged weapons and spells should grow with use (sling is built into the hero today).
- Bot remeasure (10/hero, BOT_MASTERY): armour pace about as before (the bot rarely braces). The bot still never buys or wears a shield.

## 2026-11-12 – Claude (King's blow timing, camp buttons, bot findings, #257/#169/#119)

- Did:
  - `EnemyType.strike_delay` (#257): on a 3D model's attack, CombatScreen waits this long before the hit, sound and damage show. The King's is 0.75 s (his clip lands at frame 18 of 34). fortress_check asserts it.
  - Camp clearing buttons (Pack, Save & exit, Settings) are font 14, a bit wider: readable on phones.
  - The results screen's floating "+12 XP" in the audit was the capture tool's timing (it opened results a second after a won fight), not a game bug.
  - Bot: `damage_bosses` splits the gate/King fights out of floor 4's damage. Floor 4 without them costs 10–15 health a visit (floor 3: 6–10); ~70% of floor 4's damage is the boss fights. Owner keeps the King's difficulty as is (2026-11-12).
  - `docs/balance-report-2026-11.md` corrected: the "level cap by day 4" finding was wrong. Levels reset every departure (#172), so that's the designed pace.

## 2026-11-12 – ChatGPT (PR #259 merge resolution)

- Did: brought the latest interface fixes into the Floor 4 art branch and
  kept both sets of handoff notes below.
- Checked: headless import, fortress and enemy models, plus the camp
  regression on the private desktop at 1278 × 590. All assertions passed.
  The camp fixture logged a missing item metadata warning during the stash check.

## 2026-11-11 – ChatGPT (Discern, board figures and the King's dark stage)

- Did: bound Discern's new split-seal picture and the four delivered prayer
  item icons. Broadened the lead figures and removed the hanging climb roots
  from the overhead view. The King's dark-stage view now has local lighting,
  flank positions for his guards, and no cave walls cutting through his model.
- Reviewed: three neutral named-cast likenesses and the proposed Fixer-a reuse
  for Rook (#197–#200). Rechecked equipment and field sound, verified the
  two jacket fits and fixed-seat review, and updated the horror concept ledger.
  The public CC0 stool and its sources are available; the private models stay
  in the local review.
- Next: [Floor 4 art handoff](docs/floor-four-art-finish.md) lists the open
  visual decisions, contact work and listening review.

## 2026-11-11 – Claude (interface fixes applied, #169/#51)

- Did: owner approved all eight audit fixes; applied them (details in `docs/interface-audit.md`, after board `docs/interface-audit-v1/after.jpg`).
  - Camp fire/tent/nurse/cave panel now lives in screen space (`CampScreen._place_activity`), scales with Text size, scrolls.
  - `UiTheme` gained `TEXT/MUTED/AMBER/EDGE`, `overlay_colour()`, `GOOD/BAD`, `chip()`; old near-duplicate colours and panel recipes replaced in the screen scripts and main.gd's hint card.
  - Results hero rows in a panel; Preparation framed (no Close: the party has already left camp); quest log empty note centred with wider paper margins; Settings puts Text size first; trade strip slim with a hint when empty.
- Checks: full suite failed 0; camp/first_days/batch rerun after the last preparation tweak.
- Watch out: the floating "+12 XP" on Results still drifts outside the new panel (animation). The camp clearing's own buttons (Pack, Save & exit) are still small on phones; not part of the eight.

## 2026-11-11 – Claude (interface audit for owner approval, #169/#51; 3D status; #253 follow-up)

- Did: audited every screen at desktop/phone, Normal/Larger: `docs/interface-audit.md` + `docs/interface-audit-v1/board.jpg`, captured by `tools/ui_audit_capture.gd` (hidden desktop; not in the suite). Eight findings; the worst is camp fire/tent/nurse/cave text at ~8 px on phones, unaffected by Text size. Nothing applied: #169 asks for owner approval first.
- 3D sets (#225/#246/#247/#250/#252/#255/#251): already live via b27dd96 and PR #258; posted status on each. Only owner review remains, plus 3D art for twelve foes in #251.
- `background_godot.py` now runs Godot in a kill-on-close job: the console build's child game process survived a timeout before.
- Next: owner approves/edits the audit fixes; then apply 1, then 2–3 via UiTheme, then 4–8.

## 2026-11-11 – Claude (check screenshots on a hidden desktop, closes #253)

- Did: PR #254 (the hidden-desktop launcher) was already merged. The last gap was `tools/run_checks.sh --shots`, which still opened an off-screen but real window. It now runs each check through `tools/testing/background_godot.py`. Tried with teardown/fortress: passes, real screenshots, `test_was_foreground` false. Plain `run_checks.sh` stays headless.

## 2026-11-11 – Claude (stray TextureRect at exit, #249)

- Did: the leftover was `ConversationScreen._portrait`, a TextureRect kept only for tools to read and never put in the scene, so nothing freed it. The screen now frees it when it goes (`_notification` PREDELETE). Shutdown no longer reports the CanvasItem RID or the 2 leaked objects.
- New `tools/teardown_check.gd` (in the suite): frees Main after floor 2 and fails if any stray node is left; it failed before the fix.
- Watch out: headless, `tools/exploration_mist_check.gd` stops after the floor seed without printing its result (it isn't in the suite; it wants a real renderer). The remaining exit lines (NavMeshGeometryParser RIDs, a Thread, static strings) are Godot's own and appear for every script run.

## 2026-11-11 – Claude (committed the #234 survey-site follow-up)

- Did: committed an uncommitted #234 follow-up another assistant left on 2026-11-07 (owner asked to clear it). It matches the issue's spec: the survey party's site is named on the map only once seen, and stays on floor 1 until the report is given to Vael. story_check: fails 0. Their note follows.

Checked the existing #230/#234 quest/map implementation and package generator.
Those Left Behind now keeps its floor-1 package eligible through evidence
collection until the commander resolves the quest. Its named amber map site and
discoveries entry appear only after exploration; removed the automatic reveal
and the inaccurate claim that Vael marked the route. Entry announcements remain.
The evidence choice names Vael explicitly, and its result identifies both clues
and directs the player back to him. The generator source matches the resources.
No quest IDs, flags, report dialogue or save format changed. Existing explored
cells remain explored on reload. Cached terrain is retained; the resolved site's
marker disappears, and subsequent generated floors omit the package.
Updated tools/story_check.gd for unseen/seen names, entry, evidence wording,
persistence through the find and removal after reporting, alongside its existing
400-seed placement/reachability and story/save checks.

## 2026-11-11 – Claude (the Goblin King waits at his throne, #257)

- Owner choice: on the board the King's fight starts with him on the tile before his throne, his two guards the cells nearest him on the party's side.
  - `FortressDressing.throne_seat` / `king_cell` are shared with the dressing; main uses `_throne_spots`.
- **Seeing him:** his throne's fires light his tile and the ones round it (tactical `visible_cells`), and a warm light rides on him. The camera rises and centres to frame the party and the King together (`_board_transform`).
- **Rules on the board only:**
  - no long reach: he walks up, guards first (combat_state `foe_in_range`);
  - he only raises his staff once beside you, so no mark on your tile from across the hall.

  The dark stage is unchanged.
- **Bug fixed:** a guard he called could appear on the party's own tile (main `place_foe` now excludes it; the bot likewise).
- **Bot** mirrors the throne start. 90-campaign batches, campaigns that beat him:
  - dark stage 73/88;
  - board, before 45/84;
  - board from the throne 66/87 and 63/85.

  No stalls.
- fortress_check covers the throne start, the guards between, his light and the called guard; capture `build/shots_king/fortress_desk_queen.png`.

## 2026-11-11 – ChatGPT (mining and fortress art integration, #256 / #257)

- Did: integrated `55391bf`, `e00686e` and `9bcec03` into the current game.
  The floor 1–2 tool rack and coal seam use their own fresh/searched models,
  and coal, mattock, miner's sledge and generated light mace use dedicated
  icons. The live archer releases the bowstring during Shoot, and the Goblin
  King has his own bestiary silhouette. The previous Queen entry still loads.
- Checked: mining and fortress rules, regional icons, live Shoot dispatch and
  the journal's ID and name lookups. Rendered mining states at landscape phone
  sizes and ran the live enemy-model checks through the private-desktop
  launcher. All assertions passed. Some fixtures logged Godot resource
  cleanup diagnostics on exit.
  Rechecked fortress progression, journal lookup, bowstring timing and the
  native encounter after incorporating the overhead-board update.
- Next: bind the delivered trainer shelter/portrait and nurse pickup when their
  quests and arrival rules are ready (#240 / #238). The King’s dark-stage
  readability and a dedicated Discern tome icon remain open.

## 2026-11-11 – Claude (the Goblin King's fight moves to the overhead board, #257)

- Owner choice: the King's hall is fought on the board (main `_start_combat`: `_fight_kind` "queen" now takes the board like ambushes). With the board off it stays on the dark stage.
  - No way out: no Retreat button on the board, and `_field_lost` never lets the King or his guards lose the trail.
  - His called guards appear beside the party, as joins already did on the board.
- The bot fights him on the board too, never fleeing. 90-campaign batches, dark stage → board:
  - campaigns that beat him: 73/88 → 45/84;
  - wipes against him: 80 → 131;
  - rounds in a winning fight: median 11–13 → 22–30.

  On the board the party has one action a round against three foes. **Tuning is the owner's call** (asked on #257).
- fortress_check reads the board's buttons; enemy_models_check covers the board King (capture `build/shots_king/models_desk_king_board.png`).
- **Seen, not fixed:** the party figure on the board (Mara here) reads as dark spidery limbs from the steep overhead camera; the same in ordinary fights.

## 2026-11-11 – Claude (armour and shield mastery thresholds lowered, #219)

- Did: owner chose to lower only the armour and shield thresholds. They now
  use `armour_levels` in `data/equipment/mastery.json` (4/10/18/28/40/54,
  a third of the weapon thresholds); weapons are unchanged.
  `GearModel.level_rows(item)` picks the table. On load, `ensure_instance`
  re-applies armour/shields, so saved points take their new level's growth.
  mastery_check covers it.
- Result (bot, 90 campaigns): armour reaches mastery 3 in 21–32 fights
  (weapons 27–30) and mastery 6 in 38–120. 32 worn pieces reached
  mastery 6 by campaign end, up from 3.
- Next: the other #219 proposals (back-row credit, bracing/prolonging,
  shield-only-when-it-guards) are left for later owner review. The owner
  thinks shields are only partly implemented and may be revisited, perhaps
  as back equipment. Back-slot cloaks never learn (only shields do).

## 2026-11-11 – Claude (mastery pace remeasured, #219)

- Did: the campaign bot still gave the removed mastery bonuses (+1 armour
  per fight taken part in, +3 per worn item on coming home); removed, so it
  now matches the game. `BOT_MASTERY=1` prints mastery pace (fights, days and
  trips to each level, per slot and row; points per fight by fight length).
  Measurement-only switches: `BOT_SHIELDS=1` (everyone carries a buckler),
  `BOT_STALL=1` (brace against the last foe to farm armour). Small fix: the
  Borrowed Pack's many bites now teach a shield too (mastery_check covers it).
- Findings (90 campaigns each, posted on #219): weapons reach mastery 3 in
  about 25–30 fights (4–5 days), 6 in 72–90 (12–15 days), about 3× slower
  than the pace the owner approved on 2026-10-31. Armour is 2–3× slower than
  weapons and almost never reaches 6. Back-row armour/shields learn at about
  half the front's rate (81–86% of fights teach nothing). Per-fight caps
  are hit in 1–5% of fights, so longer fights teach more, and bracing
  against one goblin fills the armour cap in about 5 rounds.
- Next: owner decisions on #219 (pace, back row, prolonging). No rules changed.

## 2026-11-11 – Claude (Goblin King replaces the Queen, fortress goblins in 3D, #257; bot fight stalls, #245)

- **Merged** ChatGPT's `codex/fortress-goblins-3d` (notes and animation-library conflicts: both sides kept).
- **Goblin King** (`data/enemies/goblin_king.tres`) is the floor-4 boss: main `QUEEN` points at him.
  - Same numbers and rules as the Queen (calls guards, bellows, enrages, coin blow). The owner's King-specific rules are still open.
  - He has no painting, so he is his 3D model everywhere, the dark stage included. There he's dim and half hidden behind his painted guards (capture: `build/shots_king/models_desk_king.png`); owner review pending.
  - His call and bellow play his staff "plant" clip (combat_screen `_action_pose`).
  - The victory card is ChatGPT's King card.
  - Every player-facing line is now about the King: rumours, quest ("The King's Claim"), hall prompt, gate, intents, commander's bounty, Corin's reply.
  - Internal names stay "queen" (`queen_defeated`, `queen_claim`, Tactic.QUEEN, Intent.CLEAVER), so saves are unaffected. `goblin_queen.tres` stays for old saves.
- **Goblin, guard and archer** have their 3D models (board/map fights). The guard braces and the archer draws with their own clips.
- **#245 (bot only):** in a map fight the bot only waited when nothing was in reach, so a foe two tiles off with a ranged or far move (web-spinner, trapper) stalled it forever. The bot now closes in. It never steps into a blow that would land there, and it ignores marks from foes that can't reach (a goblin stuck behind its trapper in a corridor).
  - A real fight can't stall this way: snares and webs never stop the party moving, and stepping or walking away is always possible.
  - 450 bot campaigns, no stalls.
  - Bot extras: `BOT_SEED=hero:seed` plays one campaign; `BOT_TRACE=1` prints the last rounds of a stalled fight, and a stall now records the fight's state.
  - Note: a single seed doesn't replay the same campaign it had in a batch (state carries over between campaigns).
- **Observed:** a foe stuck behind another still shows a marked tile it could never hit (misleading on the board, not a stall).
- environment_3d_check's trap test tries a few seeded rolls (stepping round a snare can spring it; it failed about 1 in 4).

## 2026-11-11 – ChatGPT (Goblin King combat motions and victory art, #257)

- Did: added attack, recoil and fall to the King's existing idle and plant.
  Still mode holds the important frames, and the staff drops separately.
  A 640 × 360 victory card with the dropped staff and broken circlet is
  included. The first-person and simulated-board review passed 691 Mobile
  checks, with 108 captures. See `docs/fortress-goblins-3d.md`.
- Next: the live encounter swap, its combat cue timing and story text.
  Preserve completed fortress saves and the lower water gate. The current
  game still uses the Queen. The archer bowstring remains a separate polish.

## 2026-11-11 – ChatGPT (first 3D fortress goblin and King pass, #257)

- Did: revised common goblin, crested shield guard and hooded archer; built the
  King's original hunch rig, crown and skull staff. King idle and plant hold
  the staff grip. Review, editable masters and 93 Mobile captures are in
  `build/local-fortress-goblins-3d-v1`; 603 checks pass.
- Next: review the lineup and King footprint, finish the King's combat
  poses and the archer's bowstring, then handle live encounter/quest hookup.
- Watch out: `codex/fortress-goblins-3d` uses #251's roster as its base. The
  fixtures leave the live Queen encounter alone. See
  `docs/fortress-goblins-3d.md`.

## 2026-11-11 – Claude (fortress structures placed; the opening's daylight mouth, #246, #250)

- `scripts/fortress_dressing.gd` (called from main `_add_fortress_dressing`) places #246's 3D pieces on floor 4:
  - the throne at the hall cell farthest from every gate, facing the nearest;
  - a watch post in a hall corner;
  - two palisades along the hall walls ("empty" = broken once `gate_broken`);
  - two wall brackets;
  - an overhead walkway across the hall's middle (ceiling);
  - up to two empty hanging cages in dead-end side passages.

  Nothing goes on a gate, beside one, or on the throne's cell. Looks only; seeded.
- The opening's exit uses the 3D daylight mouth (`transitions-3d-v1/daylight-mouth.tscn`).
- Foes that join mid-fight on the dark stage (`_place_extra_foe`) use the sprite scene, like the rest of the stage.
- environment_3d_check covers the fortress pieces (none on a gate; palisades follow the gate).

## 2026-11-11 – Claude (3D combat models, environment props and audio integrated: #251, #252, #246, #247, #250, #225, #217)

- **Merged** the delivery branches (only notes and docs conflicted; both sides kept):
  - background-asset-checks (#253);
  - rat-landmarks-3d (#252);
  - combat-roster-3d, which includes spiders-goblin-3d (#251/#255);
  - fortress-goblin-direction;
  - fortress-waterworks-3d (#246);
  - traps-sites-mist-3d (#247/#244: herb icon and first-person mist, already wired on the branch);
  - transitions-blockers-regional-3d (#250/#225).

  The other assistant's uncommitted #234 work was set aside and restored unchanged; it is still uncommitted.
- **Model-aware combat** (`scripts/foe_view.gd`): `CombatScreen` plays poses, held state poses, gestures and falls through FoeView, for sprites (the "Sprite" AnimatedSprite3D) or models (play/sample/set_motion). Models stand on their tile, face the party, take no sprite scale or tint, and fall and lie still before leaving the board. Light visibility and the tag height (`visual_height`) are unchanged.
  - `_action_pose` uses the model's own clip where there is one: web, venom bite, drum, snare, call, brace, draw.
  - The dark stage (lairs, gate, queen, opening, or the board off) keeps the painted sprites: it is framed for them.
- **Enemies:** `EnemyType.model` and `view_scene()`, with the Settings "enemy_models" ("3D enemies") switch; `scene` stays the sprite fallback. Models on: rat (pilot; scene given `visual_height` 0.47), great rat, spider, web-spinner, venom spider, goblin drummer, goblin trapper, Broodmother. Plain goblins, the archer, the guard and the queen wait for #257 (Goblin King direction).
- **Party figure:** the board's ring holds the lead hero's figure (Mara, Corin, Alwen, or the recruit). It walks, strikes or shoots, braces, casts, flinches and falls with the party.
- **Environment:**
  - **Events with 3D props:** traps (tripwire, bell, snare, dart plate, hollow floor), idol (now `prop_on_wall`), pool, defiled shrine, fouled well, buried cache, sluice, flow gate. Builders updated: build_shrines, build_traps.
  - **Prop states follow the outcome** (`EventScreen` result "choice"/"fired"; main `_empty_prop(cell, state)`, kept in `map.marks["prop_state"]`): fired = empty, stepped round = closed, disarmed = open.
  - **Themes:** cave/fungal webs intact/torn, root barrier, root climb (and the cave ledge); stone and fortress 3D flights. Galleries use the 3D pipe and gutter. KayKit props now also on floors 2–6 in fungal/scorched/waterlogged skins (sparser).
  - **Not placed yet:** the opening's daylight mouth, and the palisade, watch post, walkway, cage and throne (they need reserved fortress space).
- **Audio #217:** all live already (roots sound on root passages).
- **Checks:** new `enemy_models_check` and `environment_3d_check`.
  - `run_checks.sh` now resets test settings before each check (a fixture had left flashes off, which broke the opening's bleeding dim), and skips non-suite capture fixtures (no "fails=").
  - tactical_check clears a spider's web before testing a tapped strike.

## 2026-11-11 – ChatGPT (fortress goblin direction and the Goblin King)

- Did: recorded the owner's choice of references 1 and 2 for the fortress
  goblins and 5 for the Goblin King, the planned successor to the Queen in
  the optional floor-four fight. The guard, archer and King concept sheet and
  exact prompt are in `art/concepts/fortress-goblins-v1`.
- Next: use the sheet for the guard/archer refresh and the King's production
  model. The Queen is still the live boss. The King needs encounter and story
  integration and compatibility checks for already-completed fortress saves.
- Watch out: references 3 and 4 are deferred. Original attachments are in
  the ignored `build/local-fortress-goblin-direction-v1/references` folder.

## 2026-11-10 – Claude (floor 1: rarer landmarks, a tool rack, coal to sell)

- **Floor-1 review (owner):**
  - a 31×31 floor with up to 9 rectangular rooms, about 260 open tiles, stairs about 36 steps from arrival;
  - 2.4 fights, 3.5 finds, 0.6 traps, 0.8 objects and 0.7 rests per floor;
  - about 5 webs and 1–2 rubble blockages;
  - its special areas were the Those Left Behind site, the dark seam and three landmarks, with the cache and the dripping hall on almost every floor.
- **More, rarer landmarks** (`landmarks.gd`): four new kinds, built from the 3D pieces, each weighing 1 against the default 3:
  - the collapsed shaft (a dead end, with a grey light from above);
  - the timbered drift (a new "drift" spot: 3 straight corridor cells with frames, rails and lanterns, one lit);
  - the flooded sump (a room; water is looks only);
  - the old cave-in (floors 1–2: rubble and a half-buried skeleton).

  Kinds are now drawn in weighted order. Over 30 floors no kind is on more than 14, and the new ones on 4 to 8. Also fixed: the old working face's 3D rails now run along the drift.
- **Tool rack** (`chest_tool_rack`, floors 1–2, built by `tools/story/build_mine_finds.gd`): "Take what's still good" gives a Mattock (3–6, −10% to hit, pierce), a Miner's sledge (2–5, smash) or the Miner's pick tool. The shelf gives 2 coal.
- **Coal** (`data/items/coal.tres`, treasure, 2 gold): from the rack's shelf and the new **coal seam** (`chest_coal_seam`, floors 1–2). A pick gets 4 coal plus a copper ore; by hand, 1–2. The merchant buys it.
- **Art:** both events borrow the 3D old-workings prop, and the items borrow icons; requested in #256.
- **Checks:** new `tools/mine_finds_check.gd`. landmarks_check now requires only the common kinds; the rare ones are covered over 30 floors.

## 2026-11-09 – Claude (opening caves dressed in 3D; spider exchanges; T for a torch; first quest's bodies fixed)

- **The first quest couldn't be finished by walking in (owner playtest).** Stepping onto the fallen party wakes the rats guarding the room, and the fight took that step, so the search never opened while you stood on the bodies. Main now opens an untriggered event under the party when a fight is won.
  - New `tools/quest_walk_check.gd` walks it for real; story_check opens the event directly, so it missed this.
  - The bot reaches floor 2 every run, but it opens events its own way, so it can't catch this kind of bug.
- **The opening spider:** the torch is suggested after `SPIDER_EXCHANGES` (3) swings, or once Mara is at `SPIDER_HINT_HEALTH` (9) or less, whichever comes first (`_suggest_throw`). It used to be after the first swing. The forced throw at `FORCE_THROW_HEALTH` (4) stays. The opening playthrough checks the timing.
- **Opening caves:** `Dressing.dress_opening` adds a sparse, natural 3D cave from main's opening branch: stalactites, hanging and wall roots, flowstone, stalagmites, rubble, scattered bones, floor roots, the odd damaged support and corner webs. It stays clear of solid cells (the bodies, the fire) and their neighbours, and of contents.
- **T, a quick torch** (`quick_torch`, main `_quick_torch`): lights one from the pack outside fights. It won't replace a torch with more than a quarter left. torch_check presses it.
- **Watch out:** the other assistant's uncommitted work (AGENTS.md, a docs file, `tools/testing/`, and #234 files) was left alone; only this change's main.gd hunks were committed.

## 2026-11-09 – ChatGPT (automated checks stay off the active desktop, #253)

- Did: recorded the owner's preference in AGENTS.md and added
  tools/testing/background_godot.py. Imports/logic use headless mode; Windows
  GPU screenshot checks launch on a temporary desktop that is never displayed.
  The helper has logs, timeout/cleanup and no foreground fallback. It does not
  move, minimize or activate other apps or change normal game window settings.
- Checks: a real Mobile/D3D12 cube render survived a window resize and saved
  a nonblank capture on the private desktop; foreground stayed unchanged.
  The full rat/landmark review also passes 951 native checks there. Local
  results: build/local-background-check-v1. Usage: docs/background-asset-checks.md.
- Next: use this helper for unattended native captures. Open visible interactive
  previews only on the owner's request. Do not rely on Start-Process Hidden
  alone: it hides the console but not Godot's own game window.
- Watch out: restricted sandboxes can deny CreateDesktop; use normal approved
  Windows execution or stop the visual run, never fall back to the active
  desktop. No fullscreen/topmost or live desktop keyboard input in checks.

## 2026-11-11 – ChatGPT (3D combat roster through the Goblin Fortress, #251)

- Did: added the great rat, archer, guard, drummer, trapper, Goblin Queen,
  Broodmother, Mara, Corin, Sister Alwen and generic recruit. All are rigged
  with idle/attack/hurt/fall plus role-specific motions. The Queen carries the
  split red skirt, uneven crown and heavy cleaver from the current sprite.
  Assets and guides are on `codex/combat-roster-3d` over #255. Review and
  editable masters are in `build/local-combat-roster-v1`.
- Next: owner visual review and model-aware integration. The preview shows
  a single leader and a three-figure token. The leader was clearer at phone
  size. Keep the light shroud, enemy intents, Sprite fallback and existing
  party identities. The current models have fixed kit for review and do not
  replace companion portraits or use the private animation library.
- Watch out: the focused captures insert scenes in memory only. See
  `docs/combat-roster-3d.md` for source/rebuild and validation. Physical iPhone
  checks remain pending.

## 2026-11-10 – ChatGPT (3D spider family and goblin base, #255 / #251)

- Built the ordinary, web-spinner and venom spiders on one CC0 source rig,
  then a clothed goblin base with separate hand-bound knife and buckler.
  Fixed floor origins, still mode and paused samples are shared. Original
  sources and declarations are pinned in `art/third-party/oga-creatures-v1`.
- Passed 2,884 native and 156 game-view checks with 312 captures. Both GPU
  runs used the private background desktop and kept foreground focus intact.
- Review at `E:/GitHub/Depths/build/local-spiders-goblin-v1/inspector.html`.
  The rebuild guide and model API are in `docs/spiders-and-goblin-3d.md`.
  `codex/spiders-goblin-3d` delivers the art. Live model-aware combat dispatch
  remains open under #251. The game fixture has the existing #249 exit warning.

## 2026-11-09 – Claude (light rules the overhead board, #248)

- **Owner, 2026-11-09:** light should still matter at the strategic level. Darkness shows the tiles beside the party and 2 straight ahead; a torch keeps the normal camera and shows 2 tiles.
- **Built (`tactical_view.gd`):** `SIGHT` by `Supplies.light_band()`, in tiles all round / straight ahead:
  - OUT 1 / 2;
  - DIM 1.5 / 2 (diagonals included);
  - STEADY (a torch or a mid lantern) 2 / 3;
  - BRIGHT (a full lantern or a candle's glow) 3 / 4.

  `visible_cells()` blocks the light with walls (`_clear_line`). A black MultiMesh shroud covers unseen tiles within 7 of the party. `CAMERA` sets the camera's height and distance back by band: 5.5 m in the dark up to 9 m bright.
- **Unseen foes** are hidden (`node.visible`), and their tags too: `combat_screen.gd` tag visibility now follows `foe.node.visible`. They give no outlines or rings, can't be picked by tapping, and the party's own tile still glows red if one is about to strike.
- **Check:** tactical_check covers dark, torch and bright (light band, neighbours seen, diagonal shrouded, hidden foe and tag, camera height), with screenshots.

## 2026-11-09 – ChatGPT (rat pilot, then shrine/well/cache, #252 / #251)

- Did: delivered one isolated 3D rat candidate (270 triangles, original
  21-bone CC0 rig, 128px muted hide) with idle/attack/hurt/fall and optional
  in-place walk/run. Corrected source fall height; closed walk/run cycles;
  hurt shares the evaluated idle endpoint. Original archives/declaration are
  pinned unchanged. Three worn 3D event landmarks have permanent bases and
  registered untouched/resolved groups: defiled shrine, fouled well and buried
  cache. Prior art, data, combat/event rules and named portraits stay intact.
- Checks: 951 native Mobile checks and 150 isolated captures; 37 live fixture
  checks and 20 captures use the real tactical camera, HUD and event mounts
  through runtime-only candidate insertion. Exact skin envelopes/loop seams,
  pause/still mode, phone controls, UVs/budgets and state restore checked.
  Source/artifact and browser review are packaged alongside the native review.
- Next: open E:/GitHub/Depths/build/local-rat-landmarks-v1/inspector.html or
  START_REVIEW.cmd. Editable local masters sit beside the review. Handoff:
  docs/rat-and-shrine-landmarks-3d.md. Owner review and live assignment remain;
  #251's wider party/enemy library is not complete. Branch codex/rat-landmarks-3d.
- Watch out: do not simply replace EnemyType.scene: combat still dispatches
  through AnimatedSprite3D Sprite. Add model-aware poses/fall/fade/facing and
  review first-person framing while keeping feet on the floor. Shrine needs
  its real wall anchor at floor height; update build_shrines.gd with event
  bindings on hookup. The existing full-game shutdown warning (#249) remains;
  focused new-asset review finishes cleanly. Physical iPhone not tested.

## 2026-11-09 – Claude (tactical view, round 2: tap the board; ambushes on it, #248)

- **Owner, after playing the prototype (2026-11-08):** "Keep it, go further".
- **Tap the board** (`TacticalView._unhandled_input`, `cell_at`, `act_on`), only while the party's action is awaited:
  - a free tile beside the party steps there (`Party._try_step`, facing kept);
  - a foe beside you turns to it (free) and Strikes;
  - a foe along an open line is Shot if anyone can;
  - any other foe is selected, so its intent shows.

  Pale outlines mark the tiles the party can step to.
- **Event ambushes** (`_fight_kind == ""`, no map group) are fought on the board too when the view is on, facing open ground. Lairs, the gate and the queen keep the dark stage: the Broodmother plans differently on the board, which needs its own balancing.
- **Checks:** tactical_check covers tile picking, a tapped step, a tapped strike and an ambush on the board. framing_check and readability_check run with the view off, since they test the first-person fight, and switch it back on when they finish (settings are saved to test_settings.cfg).
- **Next:** see #248 (enemy tokens or 3D models; lairs, gate and queen on the board; more tile tactics).

## 2026-11-09 – ChatGPT (stairs/transitions, blockers and regional skins, #250/#225)

- Did. Completed the selected batches in order. Ten reusable scenes in
  art/features/transitions-3d-v1 cover stone/timber stairs up/down, a recessed
  cave ledge, root climb, daylight mouth/vista, intact/torn silk and dense
  roots. Two pinned official CC0 stair originals and their licence are kept;
  the other forms use authored geometry and the unchanged mine helpers.
- Materials. art/materials/regional-props-v1 supplies fungal, scorched and
  waterlogged shared atlases/world grain for the existing KayKit props.
  Original meshes, UVs, scales, floor-1 atlas and adopted pilot are preserved.
  One material per selected region; no added glow, particles or world light.
- Checks. Godot 4.7.2 Mobile passes 323 checks with 105 actual native captures,
  including both light modes, eye-height/overhead views, phone shapes, real
  LevelBuilder floor omission and both corridor rotations. Actual regional
  vertex/index/UV signatures match. Source/export/runtime hashes are checked.
  Browser review passes 16 checks for every view/light combination, filters,
  touch targets and overflow. Native error log is clean.
- Next. Review E:/GitHub/Depths/build/local-transitions-regional-v1/inspector.html
  or START_REVIEW.cmd there. Editable per-piece Blender masters stay local.
  Handoff/rebuild: docs/transitions-blockers-and-regional-materials.md.
  Delivery branch codex/transitions-blockers-regional-3d; live hookup and
  owner visual acceptance remain pending.
- Watch out. Features use floor centre and -Z, unlike the +Z wall-prop art.
  Descents require the existing omitted floor tile; do not cover the recess.
  Root cap joins the ceiling group for overhead hiding/restoration. Regional
  atlases fit original KayKit gradient UVs, not authored palette-point UVs.
  No theme, live placement, travel, arrival, collision, RNG, passage or saved
  state changed. Physical iPhone performance remains untested.

## 2026-11-08 – Claude (tactical view prototype: fights seen from above, #248)

- **Owner:** keep first-person exploration, and try fights on a top-down board.
- **Built:** `scripts/tactical_view.gd`, a Node3D on Main.
  - `enter(main, state)` is called after `_begin_field_fight` when `Settings.tactical_view` is on (the default; a Display toggle). It tweens a second camera from the party's eyes to 8 m above and 3.4 m behind, turned with the party. It hides ceilings (the `ceiling` group from LevelBuilder, now tagged) and high dressing, thins the fog, raises ambient light and adds a soft light overhead.
  - On the board: a party ring with a facing arrow; red tiles a foe will strike next (`foe_in_range`, `marked_cell`); orange outlines for its reach; gold rings under foes the party can hit (`can_hit`).
  - `exit()` (from `_end_field_fight`) tweens back and restores everything. `_lift_field_foes` stands foes on their tiles while the view is up.
- **Not covered:** dark-stage fights (event ambushes); moving is still the relative pad; no tap-to-move. Next steps wait on the owner's decision (#248).
- **Check:** `tools/tactical_check.gd` (lift, ceilings, marks, return, the setting off; desk and phone screenshots).
- **Watch out:** only this change's main.gd hunks were committed. The other assistant's uncommitted #234 edits in main.gd and other files stay in the working copy.

## 2026-11-08 – ChatGPT (herbs, traps, idol/pool and exploration mist, #244/#247)

- Did. Followed the owner's order. Calming herbs now has a distinct leaf/flax
  bundle at native128/compact64, using the field-kit fitter and only changing
  its resource icon URI. Exact built-in ImageGen master/prompt/hash lineage is
  preserved. Seven 3D scenes and twenty GLBs provide tripwire, bell alarm,
  snare, dart slab/real-wall ports, hollow floor/pit, idol niche and still pool.
  Ready/alternate/resolved states share roots; the pool has gentle optional
  motion and exact still mode. No event resources/rules were changed.
- Mist. Owner clarified first-person dungeon view. Ambience now instantiates
  art/effects/exploration-mist-v1, three world-registered sheets below y0.5m,
  reusing existing authored fog alpha. Existing light bands and floor-1
  attenuation control brightness/opacity; Settings flashes freezes phase.
  Existing combat/opening/camp/ending gates remain. No TIME-based shader,
  volumetrics, extra world light, collision or gameplay visibility change.
- Checks. Isolated Godot 4.7.2 Mobile passes 387 checks and captures 154 native
  views, including twelve motion samples. Live Pack passes15 with three actual
  desktop/phone captures; live Main/Ambience passes7 with a dungeon capture.
  Browser passes38. Packaging checks source/model/builder/helper/runtime hashes.
  Isolated/Pack logs are clean; full Main teardown reports one TextureRect and
  one Object orphan warning, tracked in #249. Physical iPhone untested.
- Next. Review E:/GitHub/Depths/build/local-traps-sites-mist-v1/inspector.html
  or START_REVIEW.cmd. Editable masters remain beside the review. Handoff is
  docs/traps-sites-and-mist-3d.md. Delivery branch codex/traps-sites-mist-3d
  preserves the concurrent gameplay work; herb/mist bindings take effect when
  merged. Claude can connect the event scenes through the existing interfaces.
- Watch out. Do not assume a consumed event means a trap fired or idol fell.
  Choose ready/disarmed/sprung or present/removed/toppled from actual outcomes.
  Pit dark inset does not excavate geometry or change movement. Pool art does
  not mark a cell flooded or declare the water safe. Damage, rewards, costs,
  lore, traversal, floor assignment and saved state remain caller-owned.

## 2026-11-08 – Claude (ChatGPT's 3D props and decor merged and hooked up: #239, #241, #242, #243)

- **Merged** `codex/cave-growth-3d` (which carries #241 and #242) and `codex/bone-decor-library`. Only the NOTES and AGENTS conflicts needed fixing; both sides were kept. Not merged: `codex/prayer-art-stool` (#216 prayer icons and a stool reference) and the padded-jacket branches (#220, wardrobe).
- **Events** now point at the 3D scenes: strongbox, old workings, dry alcove, cold camp, abandoned pack (`art/props/expedition-3d-v1`) and the miners' shrine (`art/dressing/mine-3d-v1`, also in `tools/story/build_shrines.gd`). Main's `state`/`set_motion` handling works unchanged. `build_backlog96_art.py` now skips events already bound to a `-3d-v1` prop, so rerunning it can't undo them. The 3D `chest.tscn` has no event yet.
- **Dressing** (`dressing.gd`): `MODELS` swaps matching 2D cut-outs for 3D scenes by id, and adds new ones.
  - Swaps: supports (1 in 3 damaged), rails along local Z (1 in 4 broken), stalactites and stalagmites, flowstone, wall fungus to shelf fungus, mushrooms.
  - New: wall/hanging/floor roots (floors 1–3), rubble, fungal mats (2–3), scattered bones (1–4), small remains (2–4), unlit or occasionally lit lanterns (floor 1, glow follows the effects setting), and a rare skeleton in a room corner (floors 2+).
  - Pieces carry their id in meta `dressing_id`. `fungal_dressing.gd` uses `MODELS_BY_PATH`, and its fungus glows (mood only).
- **Check:** new `tools/models_3d_check.gd` (event props and their empty state; decor per floor; screenshots).
- **Watch out:** the other assistant's uncommitted #234 work was set aside with git stash during the merge and restored unchanged. It is still uncommitted.

## 2026-11-08 – ChatGPT (3D fortress structures and waterworks, #246)

- Did. Built ten reusable scenes and sixteen GLBs under
  art/props/fortress-waterworks-3d-v1. Fortress includes an intact/broken
  palisade, watch post, overhead walkway, empty cage, wall bracket and raised
  throne. Waterworks includes a wheel-operated sluice, chain-hoisted gate,
  hollow broken pipe and open gutter. Palette, grain and faceted budgets
  continue the earlier 3D batches. Existing painted families are preserved.
- Sources. Throne uses one pinned official CC0 KayKit chair, rotated and
  fitted beneath authored backing, repairs, red cloth and platform. Exact
  original and licence bytes plus hashes are retained. Other meshes use
  authored geometry and the unchanged mine helpers. Editable Blender masters
  remain local under build/local-fortress-waterworks-v1/masters.
- Checks. Godot 4.7.2 Mobile passes 381 checks; browser passes 32. There are
  106 actual captures including both mounted rooms, phone shapes, intact/
  broken, closed/open/resolved and paused mechanical poses. Checks cover
  imported bounds/UVs/budgets, raised ceiling clearance, outflow wall coverage,
  fixed registration, interrupted motion, immediate restore and still mode.
- Next. Review E:/GitHub/Depths/build/local-fortress-waterworks-v1/inspector.html
  or run START_REVIEW.cmd there. Handoff and rebuild are in
  docs/fortress-and-waterworks-3d.md. Delivery is on
  codex/fortress-waterworks-3d; owner visual review and live hookup remain.
- Watch out. Gates reveal an opaque outflow throat, not a new walkable route.
  Their state never drains the map or resolves quests. Chains have no rope
  simulation. Cage must stay out of the travel/sightline in an edge alcove;
  walkway is scenery. Fortress, flood, stair, quest, save and effects
  preference remain controller-owned. Physical iPhone is untested.

## 2026-11-08 – Claude (panic middle ground and Calming herbs, #236 follow-up)

- **Owner, 2026-11-08:** the event-only panic was over-tuned (too easy). The middle ground is that some panic builds over a trip, and items keep it in check.
- **strain.gd:**
  - TIME, MISSING_HEALTH and PER_INJURY are back at half their old rates (0.04 / 0.12 / 0.04).
  - The shocks are a little stronger: STRUCK 4, TRAP 15, WEB_BARE 8, FORCED 12, BANE 18.
- **Calming herbs** (`data/items/calming_herbs.tres`, new effect CALM): everyone's strain drops by 20, using 2 time. The merchant sells them for 8 gold and they turn up among finds. The Pack button says "Share". The icon borrows the antidote vial for now; art request #244.
- **The lasting option** is the existing Bone charm trinket: strain builds 25% slower.
- **Bot** (10 campaigns per hero; it now buys 2 herbs and uses them once anyone is Shaken): queen 26/30, wipes 42. Before #236 it was 20/30 and 70; event-only, 30/30 and 38.
  - Two bot map fights stalled for 200 rounds (#245): bot or game, still to find out.
- **Watch out:** another assistant's uncommitted #234 work (first-quest site, main.gd/minimap.gd and story_check) was in the working copy. It was left as it was, and its NOTES entry was not committed by this change.

## 2026-11-08 – ChatGPT (3D cave formations, roots and fungi, #243)

- Did. Built the owner's two batches in order. Fourteen metric scenes in
  art/dressing/cave-growth-3d-v1 cover low/tall/broken/clustered stalagmites,
  hanging mineral forms, shallow draped flowstone, rubble, wall/ceiling/floor
  roots, mushrooms, shelf fungus and a low fungal mat. Caps have optional
  mood emission, off by default, with a slow pulse and exact still mode.
- Sources. Rubble reuses the existing verified CC0 KayKit source. Other forms
  use authored geometry and the preceding mine exporter. Roots have curved,
  irregular branching paths and transported cross-sections. Original painted
  cave/root/fungal designs supply scale and material direction. Source and
  tool/export lineage are recorded in the new catalog and CREDITS.md.
- Checks. Godot 4.7.2 Mobile passes 311 checks for actual bounds, UVs, budgets,
  mounts, headroom, no added lights/collision, glow/still behavior and phone
  controls. Browser passes 21 checks. There are 107 native captures, including
  both mounted room compositions. The extended mesh exporter reproduces the
  preceding mine models/catalog unchanged with its default arguments.
- Next. Review E:/GitHub/Depths/build/local-cave-growth-v1/inspector.html.
  START_REVIEW.cmd opens the native controls. Editable local masters retain
  separate pieces. Handoff and rebuild steps are in
  docs/cave-formations-and-growth-3d.md. Claude can connect catalog mounts to
  the existing sparse dressers and effects preference.
- Watch out. These are decor scenes. Passage roots, hazards, gameplay light,
  theme/floor assignment and persistence stay controller-owned. Current live
  dressing still uses the earlier art. Delivery is on codex/cave-growth-3d.

## 2026-11-08 – ChatGPT (3D containers, rest sites and workings, #242)

- Did. Built the owner's three batches in order. Eight recipes and sixteen
  GLBs are in art/props/expedition-3d-v1. Chest/strongbox have hinged lids,
  closed/open/empty states and visible decorative contents. Searched pack,
  dry alcove, cold camp and old workings have matched fresh/used states.
  Two-metre rails have an intact and bent/broken sibling.
- Sources. Three selected CC0 Dungeon Remastered originals match official
  pinned blobs. The wooden chest keeps its source hinge. Bed geometry is
  lowered and warped with authored rumpled blankets. Strongbox, pack, fire
  remains, workings and rails use authored geometry and prior mesh helpers.
  Original bytes and changes are recorded under
  art/third-party/kaykit-containers-rest-v1.
- Checks. Godot 4.7.2 Mobile passes 574 checks, including actual GLB dimensions,
  UVs, budgets, state registration, interrupted lid motion and phone controls.
  Source/artifact verification and 24 browser checks pass. There are 102 native
  captures. The preceding mine builder was rerun after making its helpers
  importable. Its existing model/catalog outputs reproduce unchanged.
- Next. Review E:/GitHub/Depths/build/local-expedition-props-v1/inspector.html.
  START_REVIEW.cmd opens native state/motion controls. Handoff and rebuild
  steps are in docs/containers-rest-workings-3d.md. Claude can connect the new
  scenes through current event/dressing paths and builders.
- Watch out. Decorative contents represent an open container and do not
  enumerate real loot. Rest rewards, state persistence, collision and movement
  rules stay controller-owned. Live bindings still use the earlier art.
  Work is isolated on codex/containers-rest-workings-3d.

## 2026-11-07 – ChatGPT (3D supports, lanterns and miners' shrine, #241)

- Did. Built reusable 3D scenes in art/dressing/mine-3d-v1. Worn and repaired
  frames, standing and wall-hung lanterns, and a rough shrine with a carved
  wooden miner and pick. The shrine's empty state removes the cloth and ore,
  empties its cup and leaves candle stubs and ash. Lantern and candle glow
  have a subtle animation, exact still mode and set_motion compatibility.
- Sources. Ten selected KayKit CC0 lantern/candle originals match the pinned
  official Git blobs. Source bytes and provenance are in
  art/third-party/kaykit-mine-props-v1. Framing, stonework, carving and other
  offerings use authored geometry. Local Blender masters retain separate pieces.
- Checks. Native Godot 4.7.2 Mobile passes 172 checks covering actual GLB
  bounds/UVs/triangle counts, open passage rays, state registration, glow
  behavior and phone controls. The browser passes 30 checks. Review has
  52 native captures, including a mounted corridor and phone screens.
- Next. Review E:/GitHub/Depths/build/local-mine-props-v1/inspector.html.
  START_REVIEW.cmd opens the interactive native review. Claude can bind
  scenes through existing dressing and wall-mounted event paths. Handoff
  and rebuild steps are in docs/mine-props-3d.md.
- Watch out. The new scenes add no world light or collision. Supply and event
  rules stay caller-owned. Current live bindings use the earlier library.
  Delivery is isolated on codex/mine-props-3d to preserve shared-main edits.

## 2026-11-06 – Claude (levels and skills split, #233; panic from events, #236)

- **Levels (#233):** automatic. `Progression.advance` gives +2 health and +2% to hit (`Companion.refresh_stats`). `choices()` returns nothing, and main says "X reaches level N" after a fight. The camp tent's Training only reports.
- **Skills (#233):** `Progression.SKILLS` is the catalogue. They are stored in `Companion.talents` and kept for good: `reset` no longer clears them, and old saves keep their picks. They are learned four ways:
  - **deeds:** `Companion.deeds` counters through `Progression.note_deed`. Hooks: combat_state (hits, felled, opened, fought_hurt, braced, struck), party_state (healed, dressed), main (webs) and companion (shocks, any strain gain ≥ `SHOCK_DEED`);
  - **manuals:** TOME items with `skill` (`data/items/manual_*.tres`, in TREASURE);
  - **quest rewards:** `Story.REWARDS`, through `after_talk(camp, id, hero)`;
  - **a camp trainer:** #240 (needs art and an arrival point).

  `Companion.learned_skill` is announced by main `_on_skill_learned`. The Pack's Status tab lists skills and the three nearest deeds.
- **Panic (#236):** `strain.gd` TIME, MISSING_HEALTH and PER_INJURY are now 0. New shocks:
  - STRUCK, every blow in a fight;
  - TRAP, on a sprung trap;
  - WEB_BARE, tearing a web without a lit torch;
  - FORCED, a new "Force it" choice on blocked passages with no tool or Fixer (also costs 2 health and double time);
  - BANE, a curse from an event.
- **Balance (bot, 10 campaigns per hero):** queen wins 30/30 (was 20/30), wipes 38 (was 70). Easier: permanent skills pile up and nerves fray less. Tune the deed counts and shock sizes after the owner plays it.
- **Checks:** progression, expedition_loop, spoils, roles and refuge checks were updated for the new rules.

## 2026-11-06 – ChatGPT (skeleton head proportions, #239)

- Did. Reduced and narrowed the complete skeletons' skulls and jaws together,
  with a shared rest-space correction before sampling the two scenery poses.
  Compared current human masters locally. Resulting head height is 17.9% of
  the normalized 1.65 m standing height. Neck joins are adjusted above the collar.
- Checks. Rebuilt both static models and inspected native front, side, high
  and three-quarter views for neck/jaw alignment and floor contact. Native
  Mobile, source/artifact and browser checks pass. Updated local preview at
  E:/GitHub/Depths/build/local-bone-decor-v1/inspector.html.
- Next. Owner review and placement selection. Heavy source clothing and broad
  limbs still give these complete skeletons a stylized silhouette.
- Watch out. New metric bounds are in the catalog and docs/bone-decor-library.md.
  Delivery continues on codex/bone-decor-library. Original source rig, Actions,
  licences and hashes remain intact.

## 2026-11-06 – ChatGPT (CC0 bone scenery, #239)

- Did. Verified the owner's two KayKit Drive uploads against the official
  release blobs. Retained 13 selected originals, both CC0 licences and exact
  provenance under art/third-party/kaykit-bones-v1. Added six static models,
  two muted shared atlases and four reusable scenes in art/dressing/bone-decor-v1.
- Checks. Godot 4.7.2 Mobile passed 139 checks, source/artifact verification
  passed 100, and the browser gallery passed 17 including phone sizes.
  The local light/angle review has 33 native captures at
  E:/GitHub/Depths/build/local-bone-decor-v1/inspector.html.
- Next. Review the decor and choose placements. The complete fallen/seated
  skeletons retain KayKit's oversized heads and clothing as style studies.
- Watch out. Scene materials use the existing cave grain. Full skeleton poses
  are baked static scenery. Their source Actions are preserved and catalogued.
  Shared main has ongoing gameplay edits, so this delivery is isolated on
  codex/bone-decor-library. Handoff and rebuild steps are in
  docs/bone-decor-library.md.

## 2026-11-06 – Claude (playtest 2: first quest, floor 2 gate, merchant, guide, Pack hint; #232, #234, #235, #237)

- **Pack hint (#232):** the tutorial card moves left of the Pack's item card (or above it) so its buttons stay visible. Main `_layout_hint` follows `_pack._details`. The opening playthrough checks it.
- **First quest (#234):** `QUEST_SITE_NAMES` names Those Left Behind's site "Where the survey party fell". On floor 1 its room is revealed on the map from arrival, named on the full map and first under Discoveries. Walking in announces it, and a tip says Vael marked it.
  - A test over 40 seeds found the site was always placed and reachable. The problem was finding it.
- **Camp guide (#235):** "Start here" points at your tent until it's opened (`CampState.tent_seen`), then "Find company" at the fire, then "Into the mine".
- **Floor 2 gate and merchant (#237):** `Story.way_down_open`: floor 1's stairs refuse while Those Left Behind is active, with a message. The bot obeys it too.
  - Reporting to Vael brings the merchant, unloading. Walking up plays `merchant_arrival` (the quartermaster sent him), then the stall opens (flag `story/merchant_met`).
  - The nurse and smith still arrive on day 3, pending the owner's choice on #238 (proposal posted).
- **Waiting on the owner:** #233 (levels vs skills), #236 (panic from choices), #238 (nurse and smith timing).
- **Watch out:** the `minimap.gd` draw code already has a local `width`, so don't reuse that name inside its loops.

## 2026-11-04 – Claude (spoils on the party cards, #231)

- **No spoils screen:** a won fight no longer stops on a "Spoils" box. Each party card shows:
  - a thin gold XP bar under health and strain;
  - "+N XP" rising off the portrait (`PartyCard.show_xp_gain`);
  - a level-up arrow on the portrait's corner while a level is owed.

  Gold rises off the lead's card with a coin (`show_gold`). The floor note and contract go in the message line (main `_show_spoils`).
- **Fix:** the card's "L1+" mark used old thresholds (80/220/440). It now uses `Progression.ready_to_advance`.
- **Kept:** `spoils_screen.gd` and its arrival art (slash, smash, pierce, fire) aren't shown any more. The node is still built and `tools/art/check_results_art.gd` still expects it, so remove both together if it's dropped for good.
- **Checks:** `tools/spoils_check.gd` was rewritten for the cards.

## 2026-11-04 – Claude (every story talk in the new layout, Refs #228)

- **Talks rewritten** (commander report, galleries and reservoir; keeper; smith's offer, arrow and delivery; miner): an opening narration page where there was one, short summary buttons, and a spoken line for Mara, Corin and Sister Alwen on every reply that is said aloud. Action replies such as "Keep the feather" stay unspoken.
- **Accept marks:** `ConversationReply.accepts` is now a quest ID, and the gold "Accept: <title>" names that quest. It is used for: Those Left Behind, The Way Down (his report), The Dry Passage, Iron for the Apprentice and The Black Fletching.
- **Hero pages:** `ConversationPage.text_by` gives each hero's own words on "hero" pages (the fire after the keeper, the stonework vision).
- **Checks:** `conversation_check` now walks every talk: pages link up, no quoted labels, a line for each hero, and accepts that name real quests. symbols_check and story_check step past narration pages.
- **Watch out:** the talks were regenerated by a script, so the .tres sub-resource IDs changed (`r0_0`, `p0`, ...). Nothing refers to them by ID.

## 2026-11-04 – Claude (owner review of assembly-v6, #218)
- Did: Owner reviewed v6's hands-on-knees fix: about 80% corrected, good enough for now. Recorded in docs/female-chair-hold-review.md and #218.
- Next: Hand/thigh polish is parked. #218 stays open for the other items (male hand contacts, a real chair, loops, style approval).
- Watch out: nothing new.

## 2026-11-03 – Claude (the commander's first scene restaged, #228)

- **Layout** (`conversation_screen.gd`, so every conversation gets it):
  - the person you talk to stands just right of centre (`NPC_CENTRE`);
  - their words go in a speech bubble left of centre near the top, with a small tail pointing at them;
  - narration pages (`speaker = "narrator"`) use the same spot as a plain caption: no name, no tail, muted text;
  - your hero's words go in a bubble near the bottom, pointing at the party cards. It stays on screen, greyed, while the other side answers; their bubble greys while you speak.
- **Replies:** `ConversationReply.said_by` (keyed by hero name: "Mara", "Corin", "Sister Alwen") and `said` give the spoken line; the button shows the short `label`. A quoted label with no `said` is spoken as written, so the older conversations still work. `accepts = true` marks a button in gold with "Accept: <quest title>".
- **Beat:** after you pick a spoken reply, your line shows lit for 0.8–2.5 s (a click, tap, Enter or Escape skips it) before the answer. `--script` runs skip it.
- **The scene:** `commander_first.tres` now opens with a narration page, then his question. Its four replies have summary buttons and a line for each starting hero; "I'll find them" accepts Those Left Behind.
- **Checks:** new `tools/conversation_check.gd` plays it as all three heroes and measures placement (desk and phone sizes). story_check and `opening_playthrough.gd` were updated for the narration page and new labels.
- **Next:** the owner playtests the new build. The other commander and keeper conversations already use the layout; they could get per-hero lines and narration pages too.
- **Faster checks:** `Packages.library()` now reads the packages folder once and keeps the list. territory_check went from about 6 minutes, past the suite's 5-minute limit, to 4 seconds, and floor generation reads one folder fewer.
- **Watch out:** the bubble width is set in `_place()` from the portrait's position and set again a frame later; without the second pass the first bubble stayed too tall.

## 2026-11-03 – Claude (playtest fixes: camp and screens, #227, #229)

- **Centred screens:** the results screen keeps a column of at most 900 px with title, text, chips and button centred, and short endings sit mid-screen. The expedition screen's party and pack form a centred block with the button below.
- **Tent:** three centred buttons, Rest / Store / Back. The explanation moved to Rest's tooltip and the day line is gone. Training shows only while someone is still owed a level.
- **First days:** `begin_arrivals` hides the merchant, the nurse and the smith until day 3 (`CampState.ARRIVAL_DAY`, `traders_arrival_day`). The caravan no longer has an "unloading" step on new stories.
- **Guide:** `CampScreen.guide_target()` shows an amber "▼ Start here" over the fire while alone, then "▼ Into the mine", on days 1–2 until the party has been down that day.
- **Smith:** his errand waits until Those Left Behind is resolved, and his talk plays when you walk up to him (then his wares open). It no longer shows at the fire.
- **Pack at camp:** a Pack button sits beside Save & exit (I/B too). The Pack sits just above the camp in the canvas and won't open over a place's own screen.
- **Trades** (`kit_exchange.gd`, so merchant, smith, chest and stash):
  - right-click does a tile's action at once;
  - hover tooltips give the name, properties, description, price and right-click action;
  - pack tiles show their sale price, with the stack count moved to the top corner.
- **Checks:** new `tools/first_days_check.gd`; camp_check (the tent) and story_check (the smith) were updated.
- **Next:** #228, the commander's first scene (narration apart, speech bubbles, per-hero replies).
- **Watch out:** the trades' hover text uses the plain tooltip. The Pack's richer hover card (#191) could replace it later.

## 2026-11-03 – Claude (playtest fixes: floor 1 and floor 2, #230, #226)

- **Floor 1:** room contents are now 3 fights, 3 chests, 1 trap, 1 strange object and 1 rest spot (were 2 fights and 2 rests).
- **The first quest:** `Packages.place` now records each placed package's area (`sites`). Main stores the visible quests' sites in `map.marks["quests"]`.
  - The map draws the cairn in amber at a site once any of it is seen, until the site has nothing left to do (`Minimap.quest_open` ← main `_quest_site_open`).
  - Stepping into the site shows a once-only tip (`QUEST_SITE_HINTS`); finding the evidence shows a tip saying to report to Vael at the mine path.
- **Blocked passages:** the prompt says "Clear it / Leave it" (not Go / Stay). A cleared blockage leaves an open way, not the theme's torn web (`map.marks["cleared"]`, LevelBuilder), and rustles with the blocked sound.
- **Torches:** a fresh torch can replace a burning one; the stub is thrown away. It's refused only while the current one is untouched.
- **Floor 2 (#226):** the web/venom spider + goblin pairs moved to floor 3. Elites now come only from kinds the party has already beaten (`CombatState.beaten`, from the journal's kills; the bot keeps its own `beaten`). The bot's `BOT_NO_SPIDER_GOBLIN` knob is gone.
- **Checks:** torch, elites, boons and story checks cover these.
- **Next:** camp and screens (#227–#229).
- **Watch out:** the site marker reuses the landmark cairn, tinted; a dedicated quest glyph would be a small art request.

## 2026-11-03 – Claude (owner playtest notes filed)

- **Did:** filed the owner's first playtest notes as issues (no code changed):
  - #227: centre the results, expedition and tent screens; the tent becomes Rest / Store / Back with no day line.
  - #228: restage the commander's first scene: narration apart, speech bubbles, per-hero spoken replies, accept marked.
  - #229: camp days 1–2 without traders; campfire prompt, then the mine-path marker; the smith's quest after quest 1, at his site; Pack at camp; merchant like the field kit.
  - #230: floor 1 has too many rest spots and too few fights; the first quest was hard to finish; the vine prompt and leftover webs; relight a torch early.
  - #231 (later): XP and level-ups over the portraits.
  - Comments on #226 (elite goblins met before plain ones) and #225 (owner loves the KayKit boxes and barrels).
- **Next:** the owner picks an order; #226's floor 2 fix is still waiting on that plan.
- **Watch out:** #230's quest problem isn't diagnosed yet: check whether `left_behind` fitted, is marked, and whether search and report are clear.

## 2026-11-03 – Claude (floor 2 balance study #226; journal flare/brace marks; roots sound; docs tidy)

- **Floor 2 study:** the bot now logs every fight wipe (`BOT_WIPES=1`): floor, group, health, party size, level, strain, light, elites at the start, tasted blood and rounds. Floor 2 wipes come mostly from wanderers and map fights. The deadliest groups are web or venom spider + goblin. Tasting blood shows up in nearly every wipe but doesn't cause them (test A barely helps). Moving the spider + goblin pairs to floor 3 (test B) cut floor-2 wipes by about 37% and raised queen wins to 20/20/15. Proposal on #226, **not applied**: waiting for the owner. Test knobs: `BOT_NO_SPIDER_GOBLIN=1`, `BOT_TASTE_FROM=3`; `CombatState.taste_from` defaults to 1, the live rule.
- **Leftovers:**
  - Journal pages gain the flare mark (blinds it / only squints / no harm / drinks the light) after a kill, and the brace mark as soon as a big blow (heavy, killing blow, cleaver, long lunge) has been seen.
  - Tangled-roots blocked passages now rustle with `passage-roots` (new `EnvironmentTheme.blocked_sound`, set on the cave and fungal themes).
  - `docs/equipment-model/.gdignore` stops Godot importing the examples CSV as translations (the stray `.import` and `.translation` files are gone).
- **Checks:** symbols_check and field_sound_check cover the new marks and the roots. Full suite passes.

## 2026-11-03 – Claude (identification polish: Status tab, bot reads before selling, #223)

- **Done:**
  - The Pack's Status tab no longer gives away a worn unidentified piece. The numbers line and the effects list are worked out with the plain piece swapped in (`_as_known`); max health stays true.
  - The playtest bot judges finds on what shows (`GearModel.known`).
  - At camp the bot now reads unidentified spare weapons and armour at the smith when it can afford the fee plus a 15-gold reserve. It then wears a spare if it's now known to be better and not cursed, and sells the rest. It never sold gear before.
- **Bot (30 per hero):** queen wins Mara/Corin/Alwen 13/19/14 (usual range). Spare pieces sold about 2.4–3 per campaign; identified only 0.1–0.3. Most unidentified finds look like upgrades on their plain numbers alone and are worn at once, and gold at camp is usually tight.
- **Checks:** identify_check covers the Status tab. Full suite passes.

## 2026-11-03 – Claude (symbols, waterworks and the keeper's face; #166, #167, #178 closed)

- **Done (items 5 and 6 of the owner's list):**
  - Mastery marks on Pack and trade tiles: one notch, two, full, or the smith's mark while a temper is due.
  - The Underhound's long lunge and the Shepherd's birthing have their own intent icons. A foe that tastes blood shows that mark instead of the plain Savage one. The Borrowed Pack shows "off balance".
  - A thrown brew splashes in its liquid's colour.
  - The map inks the deep-water glyph.
  - Bestiary pages show the monster's silhouette, plus marks only for facts already learned (fire, thrown torch, back row, venom).
  - Floor 5 has the waterworks dressing: channels and pipes on walls, dead lamps only on dry floor against walls.
  - The keeper's talk keeps her still map-reading pose, then shows her animated defiant face, talking, on the second page (new `ConversationPage.expression`).
- **Checks:** new `tools/symbols_check.gd` with desktop and phone captures. The Pack's mastery mark is 22 px so it reads on the large tiles. Full suite passes.
- **Not done:** the bestiary's flare/brace marks (no fact behind them yet).

## 2026-11-03 – Claude (Black Reservoir finish and the story pictures, #168 closed)

- **Done (items 3 and 4 of the owner's list):** floor 6 now uses its own reservoir-v1 surfaces (one wall, so the waterline lines up). About one wall in three beside deep water shows ChatGPT's black-water edge. After the flow gate diverts the water, the wet stairs stand beside the gate; they're for looks only, with no floor 7. Story cards: the lower gate (slice 1 ending), the galleries draining, and the reservoir's end. The stonework vision shows its painting, and the two camp-fire talks (fire keeper, miner's thanks) use the fireside backdrop.
- **Checks:** new `tools/descent_finish_check.gd` (desktop and phone captures of floor 6 and a card). Full suite passes.
- **Still open:** item 5 (small symbols: mastery marks, journal marks, combat intentions, the map's deep-water glyph, which #167 still needs) and item 6 (waterworks dressing, the keeper's animated portrait).

## 2026-11-03 – Claude (ChatGPT's work committed; #217 field sounds merged and live)

- **Done (owner's request while ChatGPT is out):**
  - Committed ChatGPT's finished 2026-11-01 work unchanged (5b9c223): #196 equipment icons and the #167/#54 Galleries sound hookup. It was held back only by the #204 crash, now fixed; its own checks (108 and 39) and the full suite passed first.
  - Merged `codex/audio-backlog-217` (551fcfc). Conflicts were resolved by keeping both NOTES sides, taking the branch's evidence hash and combining the music README.
  - Connected all 46 field sounds. Themes: four soft stone steps, per-theme beds, bump, web tear and stone door; the place bed now plays on Effects everywhere. Hooks: a creature's hurt or death cry (one per blow, six families mapped by enemy file name), each prayer and the falter, eating, bandaging, oil, tomes and candles, drinking or throwing a brew, each trap's own sound, stairs on an accepted move, level-up, map notice, a new heavy-blow mark and the smith's temper. `passage-roots` is registered but unused, because no theme has root passages yet.
- **Checks:** new `tools/field_sound_check.gd`. batch_check and ChatGPT's check_galleries_audio now expect the bed on Effects (the intended #217 change). Full suite passes.
- **Next:** owner listening review on headphones and phone speakers (#217 stays open for that), then 3 and 4 of the owner's list: Reservoir surfaces and the story pictures.

## 2026-11-03 – Claude (KayKit props adopted on floor 1, #224 closed)

- **Done:** the owner adopted the floor 1 KayKit props with the grain, as they are; look and feel will be evaluated later. Main `kaykit_pilot` now defaults to on; untick it or start with `-- --no-kaykit` to leave the props out. Full suite passes with them on.
- **Next:** #225, the owner's reuse idea: the same models re-skinned per theme (moss on the fungal floor, scorched in the fortress) by building a new shared texture and grain. Not started.

## 2026-11-03 – Claude (grain layer on the KayKit pilot, #224)

- **Done:** owner asked for a grain layer. The pilot's shared material now multiplies `grain-floor1.png` (floor 1's wall texture, light and dark only) over every piece in world space, at the walls' 64 pixels to a 2 m cell. The colours are lifted 12% to compensate. Tune with `GRAIN` in `tools/art/build_kaykit_pilot.py`. Models and UVs are unchanged. New captures are in `art/concepts/kaykit-pilot-v1/`; the earlier smooth ones are kept as `*-on-smooth.png`, with a close-up in `crates-smooth-vs-grain.png`.
- **Checks:** kaykit_pilot_check (which now checks the grain), dressing_check and visual_check pass. The pilot is still off by default.

## 2026-11-03 – Claude (CC0 3D pilot: KayKit props on floor 1, #224)

- **Done:** owner said yes to the pilot. Downloaded KayKit Dungeon Remastered 1.0 (CC0; licence re-checked on itch.io, in the download and on the Godot Asset Library) and copied ten store models unchanged into `art/third-party/kaykit-dungeon-remastered/`, with hashes and the record in `CREDITS.md`. The recolour tool snaps the shared texture to floor 1's own 32 colours. `scripts/kaykit_pilot.gd` puts small stacks against room walls on floor 1. It is **off by default**: turn it on with Main `kaykit_pilot` or `Depths.exe -- --kaykit-pilot`. Captures are in `art/concepts/kaykit-pilot-v1/`; results are in `docs/free-3d-assets.md`.
- **Also fixed:** headless `--import` had stopped importing any new file, because the Blender masters under build/ fail without Blender and cancel the whole pass. `project.godot` now has `filesystem/import/blender/enabled=false`; the game never loads `.blend`.
- **Watch out:** the material is per floor, never static (a static render resource is what crashed quits in #204). The owner decides adopt, adjust or keep generating on #224.

## 2026-11-03 – Claude (free 3D asset shortlist, CC0 first)

- **Done:** owner direction: start 3D work from free assets rather than generating, and favour CC0. `docs/free-3d-assets.md` has a plain-language licence guide and a shortlist, each licence checked on its own page today. CC0: KayKit (best pilot: one recolourable gradient texture), Kenney (stand-ins), Poly Haven and ambientCG (surfaces). Quaternius has switched to its own QAL licence, which bars redistributing the files, so keep them local; its free animation library is the backup if Mixamo goes away. Pilot issue #224 (floor 1 dressing with KayKit).
- **Watch out:** the repo is **public**, so only CC0 files may be committed. Record every asset's source, licence link and date, hash and changes.

## 2026-11-03 – Claude (mastery adds a capped resale bonus)

- **Done:** owner direction: mastery should make gear worth more, but not become a gold farm. Each mastery level now adds 10% to the sale price, stopping at +30% at mastery 3. The values live in `data/equipment/mastery.json` "resale"; the rule is `GearModel.mastery_value()`, used by `CampState.sale_price()`. Buying prices are unchanged. The item card shows the bonus. DESIGN.md has it under "Mastery and value".
- **Checks:** identify_check covers the bonus and its cap; the full suite passes.

## 2026-11-03 – Claude (identification of found gear, #223)

- **Done:** found weapons, armour and back pieces with properties now arrive unidentified. Their type, quality and border show; their properties and any curse don't, though worn pieces work in full. There are three ways to identify: the smith (10 gold for magic, 20 for rare, worn or carried), a single-use touchstone (merchant at 12 gold, also in chests) and a new Mage prayer, Discern (from a tome; one cast reads everything). Unidentified pieces sell as plain ones. Decisions are in DESIGN.md "Identification" and on #223.
- **Also fixed:** gear prices crept up on every mastery level or temper. 15 of 24 bases have no price in bases.json, so `apply()` multiplied the item's current price again. It now uses the base's own .tres price.
- **Checks:** new `tools/identify_check.gd`; camp_check covers the smith's Identify button at desktop and phone size. Full suite passes. Bot (30 per hero), queen wins Mara/Corin/Alwen: old code 11/17/9, new 10/10/11, gold from selling about the same. The same code swings about 5 per hero between runs, so this is within noise.
- **Watch out:** the touchstone borrows the black-ore icon until #216 delivers its own art. While worn, the hero's Status numbers still include a hidden property's effect.

## 2026-11-03 – Claude (cleanup: two outdated checks, missing .uid files)

- **Done:** `gear_check` now reads the Pack card's title, where #191 moved the quality name. `small_items_check` accepts a cursed rare piece as well as a magic one, since #192 curses any piece with modifiers. Both failed on clean HEAD too: test-only fixes, no game change. Committed the `.uid` files for spells, classes, magic_check and refuge_check.
- **Suite:** all checks pass.
- **Watch out:** the working tree still holds ChatGPT's uncommitted #167 Galleries audio hookup and #196 equipment icons, which overlap the files on branch `codex/audio-backlog-217`. Not touched.

## 2026-11-03 – Claude (female hands on her knees, assembly-v6, #218)
- Did: Owner screenshot showed her hands still inside her thighs (side view). They were buried from late sit-down through the whole hold and early stand-up. hand_lift.py gained a fixed direction; prepare_wardrobe_v6.py raises both hands straight up (left 0.25, right 0.22) with the same lift on both sides of each join. assembly-v6 passes all checks; docs/female-chair-hold-review.md has the details.
- Next: Owner reviews assembly-v6 (START_REVIEW.cmd). Male hand contacts and a real chair are still unchecked.
- Watch out: amounts were chosen from renders, not an automatic test. Earlier assemblies are untouched.
## 2026-11-03 – ChatGPT (finished swappable padded jacket, #220)
- Did: Finished separate female-v1 / male-tpose-v1 jacket fits in the isolated `codex/padded-jacket-production` branch. Worn original 512px canvas, continuous hip hem/side splits, padded sleeves/collar, front overlap, three wooden toggles, stitched elbow repair and fitted alternative belt. Local `build/local-padded-jacket-v2/review/inspector.html` compares Tunic/Jacket; START_REVIEW.cmd swaps them on the same skeleton with reversible coverage, paused stepping and a close-up. Editable masters, whole-wardrobe and jacket-only GLBs remain local/ignored. Handoff: docs/padded-jacket-production.md.
- Checks: 2,528 construction, 972 independent export/reimport, 5,128 reopened lineage/component, 6,488 native, 4,082 headless, 671 artifact and 162 browser checks pass. 328 actual native / 14 Blender captures. Adopted Claude's checked assembly-v6 snapshot during the pass; original body/UV/weights/garments/rest and every Action key/handle/slot are unchanged. Final jacket outfits are 6,922 / 5,680 visible triangles and 16 surfaces per fit. Source masters, old draft, previous assemblies and main's work/index were not changed.
- Next: Owner reviews the finished garment in #220. Claude can use the exact-fit jacket-only components and outfit metadata on later wardrobe hookup; no live equipment/rules changed. The pushed branch carries this handoff and generic tools only; no merge into main during concurrent work.
- Watch out: #214/#215/#218 remain open. Garment checks do not approve source foot/seat/hand contacts, loops or physical-iPhone performance. The reviewer retains original travel and stops at real clip endpoints. Blender's legacy male object names remain *.male.v1 for tooling, but the male component's base_fit_id is male-tpose-v1; do not use the retired lowered-arm bind.

## 2026-11-03 – Claude (owner approved the male T-pose, #221)
- Did: Owner reviewed assembly-v5 ("That looks great"). Recorded in docs/male-tpose-rebind.md and closed #221.
- Next: male-tpose-v1 is now the male base for new Blender work; #218's female sit-down polish stays open.
- Watch out: physical-iPhone performance is still unchecked.

## 2026-11-03 – ChatGPT (field sound and deeper-cave music assets, #217/#167/#54)
- Did: Isolated codex/audio-backlog-217 in build/audio-backlog-checkout so main/Claude's model work and existing dirty hooks stay untouched. Added46 named field effects/ambience: four quiet stone steps, four40s place loops, bump/web/roots/door, six prayers, six creature families' hurt/death, map notice/heavy-warning, four traps, brew drink/shatter, level/stairs, four Pack actions and smith strike. Included the earlier11 Galleries assets/original72s Below the Sluice candidate, original recipes and CC0 credits/evidence. Listening hub: build/audio-backlog-checkout/art/concepts/field-audio-v1/inspector.html; handoff: docs/field-sound-and-music.md. No live script/theme hook or approved track/level changed.
- Next: Claude connects catalogued Effects/Music keys, themes and success-only calls while preserving gameplay timing, save state and independent presentation RNG. Owner listens to the26.69s sampler, individual effects and complete score on headphones/phone speakers. #217/#54/#167 stay open for their live hookup/mix/music-listening/non-audio criteria; no automatic completion claimed.
- Watch out:755 source/licence/format/endpoint/headroom/import/preservation/deterministic checks,516 actual Godot4.7.2 Mobile asset/playback/bus checks and149 browser checks pass.57 runtime assets total28.60MiB decoded PCM before compression/overhead; active ambience remains single-owned.46 field WAVs rebuild byte-identically;11 Galleries WAVs and126 earlier audio assets/metadata remain unchanged. Corrected one old queen-source licence evidence blob by restoring exact retained capture bytes (Git had normalized21 CRLFs despite its recorded raw hash; existing -text rule now preserves it). Sources are CC0-derived material recordings plus original procedural layers, not new field/animal recordings, spoken/cloned voices or external AI audio. Master muted in native fixture; no Main/player-settings/save/RNG use. Models, root dirty files and other assistants' work preserved.

## 2026-11-02 – ChatGPT (equipment engagement corrections, #219)
- Did: Removed return-home and participation mastery, plus miss/kill bonuses. Successful strikes and landed incoming blows earn mastery with existing threat scaling/caps; HP lost is not rewarded. Removed uncompensated drawback substitution for new rolls; saved drawbacks still work. Recorded owner proposals for equipment-source identity, smith family slots, simple stat/growth comparisons and saved per-level growth-range rolls in docs/equipment-engagement-review.md.
- Next: Playtest mastery pace after removing bonuses; develop family stock and comparison/growth-range prototypes separately. Existing fixed growth is unchanged; damage-based credit remains an option to test. Compensated drawbacks still need a design.
- Watch out: mastery_check and gear_model_check pass (fails=0; 4500 general finds +500 two-property rolls, legacy drawback and save roundtrip). Main-based mastery fixture retains existing shutdown resource warnings, exits 0. Checks used a private build-local APPDATA folder; first restricted run could not write its test save, rerun succeeded privately. Prior equipment/audio/Blender changes are preserved and excluded.

## 2026-11-03 – Claude (male T-pose rebind, assembly-v5, #221)
- Did: Owner asked to make the male's T-pose his real rest/bind pose and redo his clothing/clip conversions. New local male-tpose-v1 master (rebind_male_tpose.py: minimal per-bone turns to his download rest, mesh baked, pose applied as rest; weights/names/lengths unchanged; Dying rebaked). Clothing rebuilt with the unchanged garment builder (build_male_tpose_garments.py). assembly-v5 = v4 + rebound male, all male clips converted afresh. Checks: conversions <0.000003; body vs v4 mean 0.002, max ~0.075 at 4 shoulder verts; 778 Blender, 3273 native, 1404 headless, 514 artifact pass. Doc: docs/male-tpose-rebind.md.
- Next: Owner reviews assembly-v5 (START_REVIEW.cmd). #218 polish continues on top of v5.
- Watch out: display_normalization.json gained a male-tpose-v1 entry, so v2-v4's stored copies no longer match it byte-for-byte. prepare_current_wardrobe.py gained default-preserving GARMENTS/NO_CACHE hooks. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-03 – Claude (owner review of v4 hand lift, #218)
- Did: Owner rechecked the strengthened v4 sit-down: "much improved", still "a little rough" with "some pass through still". Recorded in docs/female-chair-hold-review.md and on #218.
- Next: Owner decides whether to keep refining (needs moment/angle or a screenshot of the remaining pass-through) or accept v4 for now. A hand-placed animator pass with hand IK targets on the knees is the cleaner long-term option.
- Watch out: Docs only. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-03 – Claude (stronger hand lift in assembly-v4, #218)
- Did: Owner's review showed the first v4 lift (0.11, "thigh axis toward hand") changed almost nothing: at ~frame 69 her whole left hand is inside her left thigh. hand_lift.py now pushes toward the outer top of each thigh (her side + up from the hips, perpendicular to the thigh bone). v4 rebuilt with left 0.25 and right-fingertip 0.08 lifts, frames 42-110. Speeds match the source; frames outside the window and chair-sequence joins identical to v3. 780 Blender, 3273 native, 1404 headless, 514 artifact checks pass. v3/v4 Godot front capture: assembly-v4/review/godot-sitdown-middle-v3-vs-v4.png.
- Next: Owner rechecks v4 sit-down (front). Still open in #218: stand-up/hold and male hand contacts, real chair contact, loops, style approval.
- Watch out: The previous NOTES entry's 0.11 lift is superseded. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-02 – Claude (left hand lifted out of the knee, assembly-v4, #218)
- Did: Owner located the clipping: sit-down, front view, left arm through left leg. Renders showed her left hand buried in her left knee ~frames 57-89. Built assembly-v4 = v3 with the female sit-down swapped for received.female.sit_down.handlift (tools/blender_kit/hand_lift.py): left hand eases out from the thigh 42-58, fully lifted 0.11 source units 58-90, back by 110; direction smoothed over +-20 frames; two-bone solve keeps elbow side and hand rotation. Frames outside 42-110 identical, only left arm moves, chair-sequence joins identical to v3. 780 Blender export/reimport, 3273 native, 1404 headless, 514 artifact checks pass. Before/after: assembly-v4/review-hand-lift-before-after.png.
- Next: Owner reviews assembly-v4 (START_REVIEW.cmd, sit-down, front). Still open in #218: same check on stand-up/hold and the male, contact against a real chair, loops, style approval.
- Watch out: Automatic hand-in-leg measurements were unreliable (coverage groups outrank bone groups in the body's weights; open trousers; non-closed low-poly legs). Earlier numbers on #218 were wrong and are superseded. Peak hand speed in the lifted window is 1.33x the source. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-02 – Claude (arm-leg measurement corrected, #218)
- Did: The owner chose "lift the hands". Before applying it, found my earlier arm-through-leg numbers were wrong: a faulty inside test counted a tunic-sleeve point 0.1-0.2 away from the trousers. A corrected test (point must lie behind the nearest surface) finds no hand/finger point inside trousers or thighs in sit-down/hold/stand-up; only the sleeve touches the trousers by ~0.006 source units. Corrected docs/female-chair-hold-review.md and posted a correction on #218. Added tools/blender_kit/hand_lift.py (corrected test, smoothed two-bone hand lift into a `.handlift` Action copy), not yet applied.
- Next: Owner says which motion, moment and view (clothes on/off) showed the arm through the leg; measure there, then apply hand_lift in a new assembly-v4 if it is a hand/arm contact.
- Watch out: No model/animation changed; assembly-v3 untouched. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-02 – Claude (owner review of chair sequence, #218)
- Did: Owner reviewed assembly-v3's chair sequence: smooth, no jump/pop at joins, clothing looks great; no crossfade needed for now. They saw her arm pass through her leg: measured fingertips 1-5 points inside the trousers while seated (~0.015 source units, ~6 mm) and the left hand ~0.05 (~2 cm) into the thigh around stand-up frame 105. Recorded in docs/female-chair-hold-review.md and on #218; measurements/renders in assembly-v3/review/arm-leg-*.
- Next: Owner picks a fix: slimmer trousers over knee/thigh tops in this copy, or a small hand-lift correction layer over the clips. Then contact against a real chair, loops and final style approval.
- Watch out: Docs only; no model or animation changed. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-02 – Claude (assembly-v3 chair sequence, #218)
- Did: Built assembly-v3: the current wardrobe review with the female seated motion swapped to the chosen Sitting hold, plus a "Chair sequence" review motion (sit-down -> seated -> stand-up) for both bodies. The Godot actor aligns each clip's hips sideways at the joins (never vertically, so the floor stays fixed; source curves untouched). Joins: female shift 1.073 then +0.0006, male 0.906 then ~0, height gaps <=0.0013 source units, hips residual 0. 778 Blender export/reimport, 3273 native Mobile, 1404 headless and 514 artifact checks pass; 215 captures incl. 16 at the joins. Gallery: build/local-blender-kit-v1/assembly-v3/review/inspector.html; write-up: docs/female-chair-hold-review.md.
- Next: Owner reviews the sequence. Still open in #218: crossfade for the small hand snap at joins, contact review against a real chair prop, walk/idle loop decisions, owner style approval.
- Watch out: Shared reviewer tools (wardrobe_actor/review/check, package/validate, prepare_current_wardrobe) gained optional, default-preserving sequence/hold support, so assembly-v2's stored copies of the .gd files no longer match the tools byte-for-byte (v2 itself unchanged). Playwright isn't installed here, so the gallery was checked in the built-in browser instead of check_wardrobe_gallery.cjs. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-02 – Claude (female hold chosen, #218)
- Did: Owner chose Sitting.fbx as the female chair hold; recorded in docs/female-chair-hold-review.md, docs/animation-library.md and on #218. Sitting Idle is kept as an unused alternative.
- Next: Export/reimport and Godot native checks on received.female.hold_sitting (local female-hold-intake-v1/female_hold.blend), then add it to the wardrobe review between Stand To Sit and Sit To Stand with explicit placement.
- Watch out: Docs-only change. Other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-02 – Claude (female chair hold, #218)
- Did: Audited the owner's new female Sitting.fbx and Sitting Idle.fbx against her Stand To Sit end / Sit To Stand start: both 60fps, 65 joints, matched lengths, uncrossed, clean loops. Sitting (7s) matches seat height and legs and ends 0.002 from the stand-up placement; it looks around/shifts arms. Sitting Idle (3s) is near-still but sits ~0.1 higher with knees/hands off. Converted both into a separate local female-hold-intake-v1/female_hold.blend with 16 renders and a comparison sheet. Tool: tools/blender_kit/review_female_hold_intake.py; write-up: docs/female-chair-hold-review.md; findings commented on #218.
- Next: Owner picks a hold (Sitting recommended). Then GLB export/reimport and Godot native checks, add it to assembly-v2, define sit-down -> hold -> stand-up placement (sit-down still ~1.07 off) and review contacts.
- Watch out: No export/native check yet, so "untested in engine". No chair prop in renders. assembly-v2, earlier intakes and Drive files untouched; other uncommitted equipment/audio/AGENTS/NOTES work excluded.

## 2026-11-02 – ChatGPT (current per-body wardrobe / #214 and #215 delivery)
- Did: Delivered assembly-v2 with editable female/male copies, reversible coverage, each body's pack idle/walk, chair sit-down/seated/stand-up and original Dying. Female Sitting Talking is explicitly the seated garment stress test; a calm idle is follow-up #218, not a gate on wardrobe inspection. Preserved earlier reviews and all source/base/garment masters. Reused exact verified Actions after hash/rig/skin checks, converted male stand-up, and independently reimported both six-motion GLBs. Corrected male forearm exposure with editable fitted sleeves and calf/trouser boot poke-through with shaft clearance/weights in the new copy only. Native playback keeps real seconds; matrix samples use each body's own endpoints, and timeline duration follows selected fits. Entry: build/local-blender-kit-v1/assembly-v2/review/inspector.html and ../START_REVIEW.cmd; handoff: docs/current-wardrobe-review.md.
- Next: #214/#215 have a current reviewable candidate but remain open; #209 receives the progress handoff. Owner can review kit/style separately. #218 tracks calm female chair idle, explicit root placement/blending, source floor/seat/hand contacts, loops and any named in-place derivative without waiving original acceptance criteria. Automatic approval review rejected a closing commit because those criteria remain incomplete and the owner had not authorized closure; commit progress with Refs only. No live 3D replacement is implied.
- Watch out: 3323 reopened fit,780 independent export/reimport,2853 native Mobile,1392 headless,460 integrity and125 browser checks pass; 181 actual captures include24 native96/192 cards, seven pose sheets and two actual-frame gait GIFs. Final reports are beside the gallery. Full kits4198/3038 triangles,11 visible surfaces,7 materials; original65/49 joints/fingers, skin pixels and source timings preserved. Existing Dying still intersects the fixed floor by ~0.023/0.021m; non-dying sampled gaps ~0.005–0.015m. Quiet female hold, seamless sequences/loops and physical-iPhone performance are not approved. All assets remain local/private, source curves/floor untouched, prior dirty equipment/audio/game/notes work preserved and excluded.

## 2026-11-02 – ChatGPT (female chair transition follow-up)
- Did: Read the two new Drive uploads into a separate ignored female-chair-intake-v1 folder, preserving the earlier 27-file batch. Both female transitions match all 65 joints/lengths at 60fps; converted two candidate Actions without changing body/rest/UV/weights, source curves or earlier masters. Re-uploaded sit-down has different bytes but identical start/middle/end world poses. New sit-down/stand-up endpoint posture is similar; raw hips placement differs by about 1.074 source units. Review: build/local-blender-kit-v1/animation-requests-v1/female-chair-intake-v1/review/inspector.html; handoff: docs/female-chair-transition-review.md.
- Next: Obtain a quiet female chair hold matching these endpoints; transitions do not replace that hold, and Sitting Talking remains a crossed-leg conversation pose. Then complete #214's combined wardrobe/sequence/contact review using chosen pack idle/walk plus sit/hold/stand-up. #214/#215 remain open; older interactive reviewer stays unchanged.
- Watch out: 158 independent export/reimport, 8517 actual native Mobile, 92 source/candidate integrity checks pass; 18 actual Blender captures and a native import render supplied. Generic native checker also passes the prior two-body/five-motion case (14417 checks). Source-world joint errors below 0.000012 source units; no in-place conversion, root alignment, new custom animation or final loop/continuity approval. All assets remain local/private. No Drive writes, live bindings, new faces or physical-iPhone claim. Prior dirty game/equipment/audio/notes work preserved and excluded.

## 2026-11-02 – ChatGPT (received locomotion packs and #215 candidates)
- Did: Materialized all27 uploaded FBXs unchanged (13 female/14 male; two ten-clip packs plus seven individual idles/seated clips), with original paths, Drive IDs/sizes and SHA-256 identities local. All are60fps with matching65/49-joint labels/parents/body lengths; Mixamo rebased rest orientations by up to38.77°/41.31°. Converted eight selected motions using full source-world joint matrices on unchanged target rest rigs, preserving all frames/fingers/root travel with no limb scaling or toe/floor correction. Candidate masters/exports and review: build/local-blender-kit-v1/animation-requests-v1/received-v1/candidates-v1/review/inspector.html. Shared catalogue: docs/animation-library.md; handoff: docs/received-animation-library.md.
- Next: Recommend each pack's idle/walk pair as the baseline;19 other clips remain source-audited for later body review. Male uploaded Sitting Idle is a chair asset (not the older ground namesake). Female Sitting Talking crosses a leg/gestures; retain for conversation and obtain one quiet matching female chair hold. #215/#214 stay open for that hold plus placement/contact/loop/sequence acceptance. Male hold needs explicit placement alignment (~0.906 source-unit hips offset); no raw seamless chaining or live binding claimed. Older masters and normalized interactive #214 reviewer remain unchanged.
- Watch out: Source-vs-target joint errors <0.00002 source units, sampled axis error0;2961 Blender fit,492 independent GLB,14417 native Mobile,220 integrity and80 gallery checks pass.138 actual Blender renders/two real-frame GIFs/six contact sheets/native imports supplied. Both pack walks travel (female3.448/male3.101 source units per cycle), so they are not in-place; no derivative motion or timing edits added. All27 new/39 prior source hashes and original masters remain unchanged. Runtime clean; editor retains known preference safe-save warning. Connector temporary downloads required approved local networking; full byte counts/hashes verified, signed links transient. No Drive source changes, public asset upload, new faces or physical-iPhone claim. Prior dirty equipment/audio/AGENTS/NOTES/UIDs preserved and excluded.

## 2026-11-02 – ChatGPT (normalization and #215 Mixamo request pack)
- Did: Chose compatible body variants instead of destructive resculpt/re-rigging:49 shared labels/parents, extra female finger chains and6% height variation remain. Added one presentation factor0.4434186272 and fixed rest-sole origins, with actual native body bounds at1.7003m/1.8000m; source mesh/bind/Actions/upload bytes remain unchanged. Prepared private Drive Animation Requests - Depths under3D Objects/Animations, separate Base Female/Base Male folders, each exact source FBX, READ ME and Downloads, plus a root START HERE. Owner explicitly authorized these two private source copies; no permissions/public sharing changed. Handoff: docs/mixamo-animation-requests.md; observed URLs/IDs and metadata: ignored animation-requests-v1/drive-handoff.json.
- Next: Owner obtains Idle, Walking (In Place), Stand To Sit and **Sitting** once per body, saving eight FBXs in the corresponding Drive Downloads folders. Actual source-pose audit shows Sitting closely matches the chair-transition end (<2.48° tested axes,0.00113 source-unit hips/feet height); old Sitting Idle is a separate ground pose. #215 and #214 remain In Progress pending returned files, actual binding/playback/contact/continuity and independent exports. No auto-download or invented final animation approval. Face layout/style remains future art, with both current heads retained.
- Watch out:2599 native Mobile,1354 headless,395 artifact and115 gallery checks pass after normalization; existing163 actual captures/24 native cards refreshed. All39 source hashes and masters remain unchanged. New auditor has four positive/negative bind probes; current status is awaiting_downloads,0 incoming/8 missing; unreadable paths are reported as access errors, never cloud absence. Drive connector readback verifies both model sizes/parents, instructions and empty return folders; source identity hashes are local. Display/world gaps are now metric, with original-unit gaps/hips retained, and source contact defects remain visible. Private models, manifests and captures stay out of Git. Concurrent sound-audit commit and prior dirty equipment/audio/AGENTS/NOTES work are preserved and excluded.

## 2026-11-02 – Claude (sound audit)
- Did: Audited the game's sounds at the owner's request and opened #217 (audio, on the board). Footsteps, the floor 1-4 background loops, the wall bump and passage-opening sounds are still audio/placeholder files in the four themes. Prayers, monster cries, map notice/danger cues, traps, brews, level-ups, stairs, Pack actions and the smith's temper have no sound of their own (prayers borrow "block").
- Next: ChatGPT delivers #217's files; Claude hooks them into sounds.gd and the themes. The owner still has to listen to "Below the Sluice" (#167).
- Watch out: No code changed. A fresh Windows build (build/windows/Depths.exe) was exported today from the working tree, including the other assistant's uncommitted icon/audio work.

## 2026-11-02 – ChatGPT (#214 native editable wardrobe review)
- Did: Added an isolated Godot4.7.2 Mobile review with both supplied fits, five independent garment toggles, body/view/angle selectors, native pause/touch seek/frame steps, foldable tools and source details. Local launcher: build/local-blender-kit-v1/assembly-v1/START_REVIEW.cmd; gallery: review/inspector.html; handoff: docs/blender-wardrobe-review.md. Two editable review .blend copies remain byte-identical to the garment masters. New self-contained GLBs preserve all source body faces in six/five disjoint coverage regions on the original65/49-joint rigs. No32-body duplication or cumulative cutting; all32 selections match Blender, including restored-body motion.
- Next: #214 stays In Progress for #215's final body-specific animation verification. The designated Mixamo_Female/Mixamo_Male folders were not present on read; legacy fitting clips remain explicitly temporary. Chair-height sit-down and reclined ground idle are not a continuous sequence. Final portrait/style/likeness acceptance and live hookup remain separate; source heads/pixels are unchanged. Parent #209 receives a candidate handoff, not a claim that the dependency is complete.
- Watch out:684 independent Blender preparation/export,2595 native Mobile,1352 headless,394 artifact and115 browser checks pass, plus an actual launcher run.163 real Godot captures include24 native96/192 cards and24 gait frames; two GIFs/six contact sheets retain actual pixels. Native envelope/hips samples expose contact limits: female walk−0.0353, male ground sit−0.1031, original dying−0.0514/−0.0481 source units below the fixed reference floor. Rest sole clearance0.002; no root/floor/IK concealment. No physical-iPhone benchmark or invented face/motion approval. Runtime logs are clean; restricted editor retains its known preference safe-save warning. All supplied/derived art remains LOCAL and source39 files/masters unchanged. Concurrent magic/gameplay and earlier dirty equipment/audio/AGENTS/NOTES work are preserved and excluded.

## 2026-11-02 – Claude (magic: the first prayers)
- Did: Owner decided magic (#170): prayers first, end-game spells borrowed from the thing below, items may grant spells; a few casts per trip restored by items; Mage only; tomes; miscasts. Built scripts/spells.gd: Mend, Holy light, Bind, Watchful eye; 3 casts a trip (refilled in Progression.reset), votive candles give one back, tomes (treasure finds) teach the rest, Shaken/Panicking casters fail 15%/30%. Cast in map fights and the Pack's Status tab; Watchful eye marks monster groups on the minimap. tools/magic_check.gd; the bot Mends and reads tomes (queen 11/19/14, unchanged within noise). Art request #216.
- Next: Owner playtest. Borrowed end-game spells and spell-granting items are later work. Tomes are rare (about one every two campaigns in the bot); tune if Alwen's kit feels thin.
- Watch out: gold_check's chest valuable may now be a tome or candle (check widened). gear_check's Pack-quality failure belongs to the other assistant's uncommitted work. Their uncommitted equipment/audio and AGENTS/NOTES/main.gd edits were left out; only this task's main.gd and AGENTS.md lines are committed.

## 2026-11-02 – ChatGPT (editable expedition garments, #211–#213)
- Did: Built actual local female/male Blender tunic/belt, trousers and separate left/right mid-calf boots on #210's unchanged rigs. Ten editable garment/detail meshes per fit, restrained shared materials, finished thickness, source-seat-fitted split gores, continuous crotch weights and tapered boot interfaces. Local review: build/local-blender-kit-v1/garments-v1/review/inspector.html; handoff: docs/blender-expedition-garments.md. All32 removal combinations preserve the original body; corrected mask opening gaps, hem miter spikes and cuff penetration found during visual review. Eight rigged GLBs,138 actual renders, two real-frame gait GIFs, native Godot captures and source hashes remain local.
- Next: #214 interactive Godot wardrobe/96–192 portrait acceptance and owner visual review. #215 stays open for the owner's newer per-body Mixamo downloads; four legacy-clip retargets are only temporary garment stress tests. The supplied Stand To Sit ends at chair height while Sitting Idle is a reclined ground sit: do not join them as an approved continuous transition. Shared animation list updated without overriding the download plan.
- Watch out:2961 Blender,492 independent GLB,14417 native Mobile skin/material/motion,227 artifact and94 browser checks pass, plus55 saved-working-copy export comparisons. Source39 files, base geometry/UVs/weights/rest and original Dying Actions/slots remain unchanged. Female skin texture pixels are unchanged; only a redundant opaque-image alpha connection is removed in garment copies to fix depth sorting. Full-kit GLB body masks are static; use full source bodies and garment-only exports for later removable assembly. No contact IK/cloth simulation, physical-iPhone benchmark, owner style approval or live rules/bindings. Known editor preference safe-save warning persists; standalone runtime exits cleanly. Other assistants' commits and prior dirty equipment/audio/AGENTS/NOTES work are preserved and excluded.

## 2026-11-02 – Claude (fights on the map, exit crash, floor 4)
- Did: Owner chose fights on the map (#171): the Settings trial switch is gone and a saved "off" is ignored (settings.gd); the battle-stage code stays, set aside. Fixed #204: brews.gd kept drawn icons in Engine metadata past the renderer's shutdown, so every quit crashed (the game too, and headless checks with Main); `_hold()` now drops them when the root leaves the tree. Eased floor 4: DEPTH_SCALE 1.25 -> 1.15, ELITE_CHANCE 0.22 -> 0.18. Bot queen wins 12/21/13 (was 11/11/5), floor-4 wipes 62 -> 42. Closed #172-#177/#179 (and #173: mastery was built in 4ba3dd3).
- Next: Owner playtest of the Windows build. Magic (#170) needs the owner's choices; ChatGPT's research doc was never delivered.
- Watch out: gear_check's "the Pack names the quality" fails on the other assistant's uncommitted gear_model.gd/bases.json work, not this commit. Their uncommitted equipment/audio/AGENTS/NOTES changes were left out.

## 2026-11-02 – Claude (per-body animation downloads)
- Did: Recorded the owner's decision to re-download Mixamo clips with each base body loaded instead of hand-retargeting: plan in docs/animation-library.md ("Plan: download each clip on its own body") and a comment on #215. Upload the Dying FBXs #210's masters came from; save to Animations/Mixamo_Female/ and Mixamo_Male/; Mixamo_Originals stays untouched.
- Next: Owner downloads #215's four clips (Idle, Walking, Stand To Sit, Sitting Idle) on both bodies. Then an assistant checks that bones/rest match each master exactly, plays them, and updates the list. #215 becomes verification; retargeting is only the fallback.
- Watch out: If Mixamo offers to re-rig a body, stop: a new skeleton breaks the master/garment fit. Other uncommitted equipment/audio/AGENTS/NOTES changes in the working tree were left out of this commit.

## 2026-11-01 – ChatGPT (editable Blender base masters)
- Did: Completed #210 with both true supplied Dying FBXs in local female_base.blend / male_base.blend, neutral/rest modelling, preserved source Actions/OBSlot,39 source hashes,65/49-bone fit audit, shared collection/material/mask/export contract and beginner workflow. Review: build/local-blender-kit-v1/review/inspector.html; handoff: docs/blender-base-contract.md; reusable tools: tools/blender_kit. Recovered the unchanged female packed texture after checking both UV maps; no new faces, clothing or live binding.
- Next: #211–#213 fit garments against the separate masters. #215 retargets the supplied idle/walk/seated clips before #214's full motion matrix; direct assignment was actually tested and is unsuitable on both fits. Shared clip statuses are updated in docs/animation-library.md, distinguishing source verification from owner/garment acceptance.
- Watch out:92 Blender reopen/source/GLB checks,54 actual transfer diagnostics,5323 native Mobile import/skin/material/motion checks and25 browser checks pass;12 actual pose renders,39 unchanged original files and working-copy export are verified. Raw source scale/proportions/feet offsets remain explicit, not aesthetically normalized. The standalone editor import has its known preference safe-save warning; runtime is clean. All supplied/derived art remains LOCAL in ignored output, with no external asset upload. Prior equipment/audio changes, #204 and other assistants' work remain untouched and excluded.

## 2026-11-01 – Claude (animation library list)
- Did: Added docs/animation-library.md, the shared list of all 34 Mixamo clips plus the Dying clip in the rigged bases: frames, seconds, grouping and a male/female status column each. Numbers come from #210's existing audit (build/local-blender-kit-v1/clip-audit.json); nothing in tools/blender_kit or the local kit was touched. AGENTS.md "Read first" now says NOTES.md is where assistants coordinate and points 3D work at the list.
- Next: Whoever tests a clip on a body updates its status there. "Loops?" and "In place?" are still `?` for every clip.
- Watch out: All clips match the male skeleton's bone lengths exactly; the female's differ (0.5-1.43x), so expect retargeting. Another assistant's #210 work and uncommitted equipment/audio changes were in the working tree at the time and were left out of this commit.

## 2026-11-01 – ChatGPT (Blender clothing production task handoff)
- Did: Created #209 parent kit brief and five linked Todo tasks: #210 male/female Blender masters and rig contract, #211 tunic/belt, #212 trousers, #213 boots, #214 assembly/animation/export/Godot review. Agent entry point: docs/blender-expedition-kit-tasks.md. No modelling or agent dispatch performed.
- Next: The next agent starts #210, then creates the garments against its shared fit contract and completes #214's assembled review. First upper garment is a simple tunic; padded jacket follows after that fit works. Actual editable .blend masters and both real body fits are required.
- Watch out: Owner deferred face painting/features; supplied sources and all derived art/exports/captures remain LOCAL in ignored output. Current G:/My Drive/3D Objects/Base Female - Dying.fbx and Base Male - Dying.fbx were not audited here because the metadata read was denied; do not infer missing files or substitute #206's earlier female-only source. Preserve rig/rest/Actions/slots and existing2D/live rules. Task completion delivers reviewable candidates, not owner style approval. Other equipment/audio/gameplay changes and notes excluded.

## 2026-11-01 – Claude (floor 2 eased)
- Did: On floors 1-2 a full party can now meet any group, lone monsters included (Main.EASY_DEPTH in encounter_pool). Floor 2 lost its +5% depth bonus (DEPTH_SCALE) and its elite chance halved to 6%. Bot: floor-2 wipes 105 -> 85 across 90 campaigns; queen 11/11/5 of 30, within run-to-run noise of earlier runs. elites_check updated to the new numbers. Details: DESIGN.md "Floor 2 eased".
- Next: Floor 4 is now the main drain (42-50 health a visit). A playtest by the owner should say whether the curve feels right before more tuning.
- Watch out: Bot runs of 30 campaigns swing by about +-8 queen wins per hero between runs; compare floor wipe counts, which move less. Known failure: gear_check "the Pack names the quality" (ChatGPT's).

## 2026-11-01 – ChatGPT (local supplied-FBX companion trial)
- Did: #206 expands the supplied rigged FBX into one fitted expedition outfit, copper/silver-crop appearances and standing/sit-down/seated-idle/stand-up clips while retaining the source idle. Reusable tools: tools/fbx_companion_trial; private local gallery: build/local-fbx-trial/review/inspector.html; handoff: docs/fbx-companion-trial.md. Local native model exports, actual66-frame motion GIF and native192/96 portraits are included beside the review.
- Next: Owner reviews source-model style, shared outfit fit and seated motion before extending the cast. Variations share one face/body shape; named likeness and live portrait/camp/equipment binding remain separate.
- Watch out: Supplied FBX/PNG, derived models, baked meshes and all captures remain LOCAL in ignored build output; only generic tools/template and this handoff are committed. Source body uses8 influences/vertex, hair4; rest-space scale/bind reconciliation, joined shell offsets, covered-body masking and full65-bone mapping are required.313 Mobile/311 headless,194 local-source/capture and18 Chrome checks pass; native exports reload without script/intermediate dependencies. Source bytes are preserved. About2,600/2,624 triangles,4/5 surfaces; no physical iPhone profile, cloth simulation, foot IK or full face animation. Restricted shader-cache/editor-preference warnings recorded. Other equipment/audio/gameplay work and notes are excluded.

## 2026-11-01 – Claude (the scouts' refuge on floor 3)
- Did: The owner chose a floor-3 rest stop. scripts/refuge.gd places a rest spot beside floor 3's stairs down with data/events/refuge_scouts.tres (campfire prop). Making camp (60 time, once a trip) heals everyone to full (new EventOutcome.recover), eases strain, and leaves lamp oil and a torch; levels are kept (an underground camp). The bot rests there when hurt (BOT_NO_REFUGE=1 leaves it out). Queen wins went from 5/9/5 to 5/14/6 of 30, and the gate breaks about a week sooner. New tools/refuge_check.gd. wanderers_check now answers Mara's hear-first question (she's a Scout since #179).
- Next: The owner reviews the refuge's numbers (first guesses) and whether floor-2 wipes need easing. Stash access, saving there and the Overlook art remain separate.
- Watch out: Known failure: gear_check "the Pack names the quality" (ChatGPT's). The refuge is a once-per-floor-cache rest spot, so a second trip on the same day finds it already used.

## 2026-11-01 – Claude (difficulty tuning after the expedition loop)
- Did: Faster levels (Progression.THRESHOLDS 10/28/56, was 25/70/140). A scouts' route now brings the skipped floors' levels (Progression.route_xp; main.gd offers the choices on arrival). The campaign bot now loses worn gear on a wipe (#174) and takes the deepest affordable route; BOT_KEEP_LEVELS=1 skips the level reset, for comparison. Queen wins went from 0/5/2 to 5/9/5 of 30 (Mara/Corin/Alwen). Details and what's left: DESIGN.md "Tuning after the loop". batch_check now answers the level-up prompts the earlier fights earn; expedition_loop_check covers route_xp.
- Next: The owner decides whether to soften the reset's cost further (a floor-3 rest before the fortress, a cheaper/sooner floor-4 route, or a gentler floor 4). The named cast (#180) is paused while visuals are evaluated.
- Watch out: Two visits still open a route (the owner's rule); one visit made no difference in the bot. ROUTE_AFTER was briefly 1 during testing and is back to 2. Known failure: gear_check "the Pack names the quality" (ChatGPT's). Running the bot alongside the suite makes gold_check and wanderers_check fail; they pass alone.

## 2026-11-01 – ChatGPT (one low-poly character style study)
- Did: #205 follows #203 with one original Rook-inspired shaped low-poly head/body, three fitted outfits, shield/cape/pack, blended cloth joints, standing/seated/reading pose clips and paused idle/blink. Isolated project: tools/character_lowpoly; actual captures/native96/native192 cards, script-free all-variant native model and three portable skinned GLBs: art/concepts/character-lowpoly-v1/inspector.html. Handoff: docs/lowpoly-character-study.md.
- Next: Owner reviews face, proportions, faceting and wardrobe style before extending to named cast. No likeness approval or live integration assumed; named portraits and existing illustrations remain separate.
- Watch out:719 Mobile/688 headless,104 packaged-source and33 Chrome gallery checks pass; independent native load/skin/pose passes. Native default2,642 visible triangles/five single-surface meshes; portable GLBs use additional palette surfaces after runtime GLB import lost vertex-colour material enablement. Reimported colour/skin/poses checked. One body size, fixed fingers, rigid armour, simple weighted cape/no collision, static pose clips and no physical iPhone benchmark. Restricted editor preferences/shader-cache warnings recorded. Concurrent equipment/audio/gameplay changes and other handoff entries excluded.

## 2026-11-01 – ChatGPT (equipment icons, water sound and music)
- Did: #196's seven borrowed equipment pictures now have distinct native128/direct64 icons: four new worn ImageGen variants and three reused designs. Optional per-base art refreshes existing carried/worn/stashed generated items without changing rolls or shared templates. Review: art/concepts/equipment-live-v1/inspector.html; prompts and handoff: docs/equipment-icon-cleanup.md. #167/#54 adds four distant warnings, three weighted water steps, sluice/drain,24s wet ambience and the original72s score candidate Below the Sluice, with live hooks and independent Effects/Music routing. Listening gallery: art/concepts/galleries-audio-v1/inspector.html; credits/recipes: docs/galleries-sound-and-music.md.
- Next: Owner listening review, especially phone speakers and the new deeper-cave score; physical iPhone art/audio inspection remains separate. #167's optional floor4 gate-stair and remaining visual hookup/review remain; broader #54 music/footstep selection remains open. #194/#195's22-design global finish/shape decision is separate.
- Watch out:57 export/data,108 headless/120 Mobile-renderer equipment checks and12 actual UI captures; gear-model checks pass. Mastery assertions report fails=0 but the process crashes with Windows0xC0000005, reproduced on unchanged2328f0b; commit/push paused under AGENTS.md, tracked in #204.44 audio format/level,35 endpoint/distinctness,39 actual controller/event checks and39 browser checks pass;126 prior files verified unchanged (text EOL normalized). Source hashes/licences retained. The focused native audio fixture exits cleanly; headless dependency shutdown retains resources; editor import emits its known preference safe-save warning. No player files touched; no sound wait/time cost, flood, save or gear rule change. Other chat's #203 trial and unrelated CSV import/classes UID remain untouched.

## 2026-11-01 – ChatGPT (modular 3D trial)
- Did: #203 supplies an isolated Godot4.7.2 review in tools/character_3d_trial: two distinct original procedural head studies, shared16-bone/rest body, three outfits, shield/cape/pack, standing/seated/reading, portrait/full-body/front/back and rudimentary blink/talk. Actual Mobile captures/native192/native96 cards, static native scene snapshots, hashes and gallery: art/concepts/character-3d-trial-v1/inspector.html. Report/limits: docs/modular-character-3d-trial.md.
- Next: Owner reviews the reusable wardrobe approach separately from primitive face/style quality. An authored skinned body/face trial is the next decision if selected; accepted2D portraits and #181/#197-#201 remain unchanged.
- Watch out: Rigid-part technical blockout, not production skinning or approved likenesses; joint seams, rigid cape and approximate hand/prop/seating fit remain. One body shape only, no live integration or physical iPhone benchmark. 1943 Mobile/1884 headless,104 source and34 browser checks pass; sandbox shader-cache creation warning is recorded (exit0). Other agent salvage/gameplay and unrelated UID/import files untouched.

## 2026-11-01 – ChatGPT (seven inventory material icons)
- Did: Created seven individual ImageGen masters and bound their native128 icons to rat pelt, spider silk, bat wing, breach-hound hide, beetle shell, black ore and goblin-forged scrap (#196/#202). Added directly exported64px siblings, source prompts/hashes/registration, dark/parchment/greyscale comparisons and12 actual Pack/loot/merchant captures at desktop/phone Normal/Larger. Review: `art/concepts/salvage-v1/inspector.html`; handoff: `docs/salvage-and-material-icons.md`. 102 export/invariant,38 headless,50 Mobile-renderer and75 browser checks pass.
- Next: #196's equipment-base pictures remain separate; reconcile/reuse selected #194/#195 art before drawing duplicates. Companion visual-system brainstorming and named portraits were untouched. Physical iPhone inspection remains separate.
- Watch out: Only seven icon URIs and obsolete `Placeholder picture.` sentences changed in item data; all other text/fields and shared original pictures are verified unchanged. No drop, stack, price, effect, tempering, inventory or save rules changed. Captures use copied resources and no Main/player files. Restricted editor refresh emitted its preference safe-save warning; isolated fixture logs are clean. Unrelated generated classes UID and equipment CSV import remain excluded.

## 2026-10-31 – ChatGPT (Overlook production)
- Did: Completed #190's five-part production pass in `art/camp/overlook-v1`: clean landscape, six separate site groups, five existing-design companion activities, restrained fire/lamp/haze effects with exact still mode, and native mouse/touch/keyboard targets checked at desktop/phone sizes with safe areas and Larger text. Review: `art/concepts/overlook-v1/inspector.html`; API/mounts/limits: `docs/overlook-production-art.md`. Thirteen built-in ImageGen outputs, exact prompts/reference hashes and originals retained. 39 export, 160 headless, 183 Mobile-renderer/19 capture and 145 browser checks pass; the older combined gallery passes 155 checks and links to the new review. Runtime texture budget is 11.42 MiB before engine overhead/reused fog/fonts.
- Next: Claude connects current-party appearance IDs and the `target_activated` signal to existing story, stash and travel systems; owner can review the assembled scene. Wider recruit body coverage and physical iPhone performance remain separate work. Named companion portraits/roster tasks remain outside this delivery.
- Watch out: Sword-sharpening output was rejected by the image service (violence); Corin instead checks a small pack. No rejected drawing is claimed. The scene starts with no assumed occupants and rejects duplicates/>3; absent furnishings hide dependent people/lights. No live camp, recovery, wear/repair, time costs, travel/storage rules or saves changed. Original selected composition is unchanged. Restricted editor cache refresh emitted a safe-save warning; isolated fixtures are clean and never open player files. Concurrent Claude/gameplay/design and other-chat notes were preserved and excluded.

## 2026-10-31 – ChatGPT (named companion tasks)
- Did: Created #197 branna, #198 nessa, #199 maelin, #200 rook portrait/reuse tasks and #201 for the broader named roster, regional introductions and Vessa/Orren/Iven/Sael proposals. Linked all to #180/#181; first four are selected for development, not final likeness/biography approval. Rook audits the approved male Fixer rig first.
- Next: Develop/review the written identity and introduction briefs, then selected neutral portraits and fitted native192 rigs. Use the broader plan as input to docs/named-cast.md; no new story canon, trait values or recruitment assignment was made.
- Watch out: No art/gameplay changes or Claude session launched. Existing keeper/commander and alternative starting-hero rules remain; local-only references stay private. Concurrent Overlook layers, equipment/gameplay changes and Claude's handoff are untouched.

## 2026-10-31 – ChatGPT (Overlook approval)
- Did: Recorded the owner's explicit selection of the Overlook composition for #190, pinned the unchanged source/export in `art/concepts/descent-completion-v1/overlook-approval.json`, and updated the design, gallery and handoff. Underground refuges provide an earned pause after a major theme area, present-companion activities (sharpening, warming, reading, strategizing, relaxing), story, stash access and a glimpse of the next zone.
- Next: Preserve this composition while authoring independent terrain, site, occupant and optional light layers; leave room for only the current party and coherent empty states. Named companion portraits still await owner research.
- Watch out: Approval selects the composition, not completed production layers or live mechanics. No wear/repair upkeep, healing, buffs, time costs, travel/stash rules or new cast assigned. Existing Claude playtest/design/handoff changes were preserved and excluded from this commit.

## 2026-10-31 – Claude (expedition loop and the four classes)
- Did (DESIGN.md "The expedition loop and classes — built 2026-10-31"):
  - **#172:** `Progression.reset()` runs on each departure from camp (`main._camp_loop`, and the bot); thresholds 25/70/140; no floor limits. `main._offer_level_ups()` asks after a won fight. `Companion.raised` and `base_guard_factor` let a reset undo attribute points and Bulwark.
  - **#174:** `main._lose_worn_gear()` and `GearModel.fallback_kit()`.
  - **#175:** `scripts/brews.gd`, five `data/items/brew_*.tres` (`SupplyItem.Effect.BREW`, `brew`). The looks live on `Supplies.brew_looks`/`brews_known`. Icons use ChatGPT's `art/items/brews-v1/compose.gd`. Throw buttons are in the fight's Item menu (`CombatState.hero_throw_brew`, `put_to_sleep`).
  - **#176:** `scripts/bestiary.gd`, `CampState.bestiary`, `CombatState.seen_moves`; a Monsters button in `quest_log.gd`.
  - **#177:** `CombatState._taste_blood()` runs in `enemy_act`.
  - **#179:** `scripts/classes.gd` holds the class skills, the old-role mapping and wearing rules (`Classes.refuses`). Companion `has_talent` counts class skills. The main heroes' `.tres` roles are changed, saves migrate in `_restore`, the Fixer clears rubble, and the Brawler's pack slots and the Warden's calm are retired.
  - **Tests:** a new `tools/expedition_loop_check.gd`, and old-role checks updated.
- Next:
  - The named cast (#180): needs the owner's resurrection rules.
  - Mage spells (#170).
  - The journal could use ChatGPT's `art/ui/expedition-v1` frame and silhouettes.
- Watch out:
  - Brew items are shared resources renamed in place, and `Brews.item()` holds them in `Engine` meta so they aren't reloaded plain.
  - Level-ups use the yes/no prompt (`_choose`); any check that expects no prompt after a win must answer it first.
  - XP is still the full amount for everyone; "a pair half each" in DESIGN waits for the owner.
  - The bot's fight block was broken by phase 3's mastery edit (it failed to parse on 2026-10-31); fixed. Its new numbers are in DESIGN: the queen falls far less often now. Tune before the next playtest.

## 2026-10-31 – Claude (playtest fixes, equipment phases 3 and 4)
- Did:
  - **Equipment phase 2:** `scripts/gear_model.gd`; items roll from `data/equipment`; older gear converts once.
  - **Salvage:** five `data/items` salvage pieces, with `drop`/`drop_chance` on beasts.
  - **Gear resale** 50%.
  - **The smith on the exchange:** `scripts/smith_screen.gd`, `CampState.smith_wares()`, `sell_gear(at_smith)`.
  - **Windows release crash** on a new game: a Settings `_layout_body` null-viewport guard.
  - **Tests:** the opening test presses the Pack's new verbs (Light, Drink); a new main_hero_down_check.
  - **Equipment phase 3:** mastery credit in fights (`CombatState._credit`, `main._award_mastery`), a little more on a safe return, practised-hands catch-up; enemy `armour`/`family`, blunt ignores 1, blades +1 to the unarmoured, shields guard the front; the smith's tempering at mastery 3 and 6 (`CampState.temper`, own region's material). `tools/mastery_check.gd`.
  - **Equipment phase 4:** `GearModel.card_lines()` adds mastery progress, growth, the next level's gain, modifiers and tempering to the Pack card and the exchange cards.
- Next: the expedition loop (#172 levels reset, #174 wipe kit, #175 brews, #176 journal, #177 killers), then classes (#179) and the cast (#180).
- Watch out:
  - gear_check's "Pack names the quality" fails since #191's item cards changed the inspection text. That one is ChatGPT's to update.
  - `_smith_list()` in camp_screen is the old list, kept unused for now.
  - Running a build with `-- --begin` deletes the player's save (it starts a new game).

## 2026-10-31 – ChatGPT (remaining artwork library)
- Did: Started all requested remaining art batches except #181 named companion portraits. Added seventeen individual ImageGen masters with exact prompts/hashes: Reservoir wall/floor/ceiling, opaque water inset/wet stairs, vision/three ending cards/fire backdrop, six modular brew shapes and the connected Overlook camp concept. Added 28 native glyphs, six splash frames, a journal frame/26 actual-enemy silhouettes and an export-safe brew compositor with 216 distinct appearances. Review: `art/concepts/descent-completion-v1/inspector.html`; hookup and limits: `docs/descent-completion-art.md`. 69 source, 810 headless/817 renderer and 153 browser checks pass; seven actual Mobile captures and desktop/phone review frames retained.
- Next: Owner reviews the Overlook composition before separate terrain/sites/state layers. Claude can connect the independent Reservoir/story/brew/symbol libraries, preserving existing controller rules. Named companion portraits wait for owner research. #167 audio and optional deep smith ore/gate-stair variant remain outstanding; issues stay open for review/hookup.
- Watch out: No live themes, flood/stair rules, item/effect mapping, discovery facts, saves or named cast changed. The Overlook painting has baked sites and cannot yet hide unavailable ones; normalized anchors/state intentions are proposals only. Restricted editor import refreshed assets but emitted an editor-preference safe-save warning; isolated resource/render/browser fixtures are clean and use no player files. Concurrent Claude gameplay/settings/smith and opening-playthrough changes remain untouched.

## 2026-10-31 – ChatGPT (handworked finish)
- Did: Recorded owner feedback that the equipment designs are liked but too symmetrical/clean. Added two comparative ImageGen edits (Riveted Mining Coat and Garrison Spear), preserving originals and exact prompts/source hashes. Review: `art/concepts/equipment-handworked-v1/inspector.html`; guidance in `docs/early-equipment-art-review.md`. Validated candidate padding, alpha, palette and unchanged originals.
- Next: Use restrained handwork/material irregularity in subsequent refinement; the coat is the stronger end, not a requirement for damage/patches everywhere. These are two samples, not a completed 22-item finish pass.
- Watch out: Falchion edit was rejected by the image service (violence category); original retained, no replacement claimed. No deterioration rules or live bindings changed. Unrelated opening-playthrough changes remain untouched.

## 2026-10-31 – ChatGPT (equipment artwork)
- Did: Created the complete 22-design Cave & Mine / Goblin Territory shape-review set for #194/#195: sixteen new individual ImageGen masters and six safely retained designs. Each has a 128px candidate, preserved source/prompt/hash and advisory stable-ID comparison. Regional contact sheets and an interactive gallery compare native/64/32px, greyscale, silhouettes, dark/parchment and the existing backpack proportions. Review: `art/concepts/early-equipment-v1/inspector.html`; handoff/audit: `docs/early-equipment-art-review.md`. Export and browser checks pass.
- Next: Owner selects/refines ordinary base shapes; then promote selected icons, explicitly reconcile working names with Claude's #192/#193 stable IDs, bind and check real Pack/merchant/loot. Both art issues remain In Progress because selection/live review is pending.
- Watch out: All new exports are candidates under `.gdignore`, no live bindings or item rules changed. Existing sources/icons stay intact; copied visible pixels are preserved. Satchel tool loops are not prominent in the retained design; several existing IDs have materially different names/shapes, recorded per item. Concurrent equipment-model/gameplay changes are left untouched.

## 2026-10-31 – ChatGPT
- Did: Tabled eleven proposed equipment bases each for Cave & Mine and Goblin Territory in docs/early-region-equipment-art.md; created #194/#195 art requests with the full tables, visual cues, concept-first review and current inventory export requirements. Each includes slash/impact/reach, ranged/staff, heavy/medium/light armour and shield/cape/pack choices. Both are Todo in milestone 5.
- Next: Artist audits reusable existing art, reviews ordinary-base silhouettes, then produces selected icons. Claude reconciles proposed names with stable data/equipment IDs and #192/#193; exact stats/class eligibility are not art decisions.
- Watch out: No art/runtime changes or new live base IDs. No item wear; no extra shield slot or guaranteed trap immunity. Current data/equipment migrations and probe edits belong to concurrent work and are excluded from this handoff commit.

## 2026-10-31 – ChatGPT
- Did: Recorded the owner's explicit no-item-wear decision in DESIGN.md, the equipment model and #192/#193. Shield durability means protection/survivability; no use-driven deterioration, durability depletion, breakage or repair upkeep. Cracked/bent remain starting-quality descriptors.
- Next: Keep this constraint in equipment tables, UI and implementation. Stat/quality improvements are separate from wear; no condition meter is needed.
- Watch out: Documentation/tasks only; no gameplay, balance-table or probe changes.

## 2026-10-31 – ChatGPT
- Did: Recorded the owner's equipment families in DESIGN.md, the model handoff and #192/#193: slash/impact plus back-row reach; heavy/medium/light body armour; competing shield (combat durability), cape (exploration/dodge/traps) and satchel/backpack (capacity) back-slot families.
- Next: Claude expands the tables/probe and proposes weights, roll pools and tradeoffs. Current #193 numbers and generic pierce-versus-beasts rule remain proposals; existing class eligibility needs explicit treatment.
- Watch out: Documentation/task refinement only, no table/probe/runtime changes. Durability does not yet define breakage/condition; reach retains rear vulnerability and cape bonuses must preserve Scout value.

## 2026-10-31 – Claude (equipment model)
- Did: #193 (owner prioritised).
  - **Spec:** `docs/equipment-model.md`.
  - **Six tables:** `docs/equipment-model/` (bases, rolls, modifiers, mastery, region_marches, generated examples json/csv).
  - **Probe:** `python tools/balance/equipment_probe.py`, seed 193. It reads the enemy .tres and DEPTH_SCALE, checks normalisation and validity, reproduces the #193 examples, and writes probe-report.md.
  - **Worked region:** the Goblin Marches; the queen boss has several viable loadouts.
  - **Tuning so far:** mastery thresholds doubled after the first run.
- Next: owner review of the decisions listed in the spec; then runtime integration via #192/#173.
- Watch out: nothing live changed. Enemy armour and strike types are proposals; the boss sim is simplified (a lower bound).

## 2026-10-31 – ChatGPT
- Did: Created #193 for Claude to develop the equipment formulas, six linked balance tables, reproducible seeded probe and one-region worked model. Linked it from parent #192; mastery integration remains #173. The task preserves example coefficients/calculations as provisional, with roll validity, regional/boss viability, mastery credit, save identity and anti-grind checks.
- Next: Claude produces the model and reports supported recommendations before integrating selected rules through #192/#173. Task is Todo, milestone 5.
- Watch out: This is a GitHub handoff, not a launched Claude session. No gameplay/assets changed; unrelated roamers/map-fights UID files remain untracked.

## 2026-10-31 – ChatGPT
- Did: Recorded equipment as the central cross-expedition progression direction in DESIGN.md; created #192 for regional base loot, rolled starting quality/stats, mastery growth and modifiers. Updated #173 to reflect combat-use/received-hit mastery, replacing its earlier blanket exclusion of hits/swings. Boss preparation should combine suitable gear, mastery and regional counters.
- Next: Specify one region's gear/enemy/boss balance, roll budgets, mastery credit and smith role; reconcile starting quality with the existing rarity names before implementation.
- Watch out: No gameplay/assets changed. Exact values, acquisition credit/anti-farming, repairability, growth-roll timing and swap catch-up remain open. Existing generated roamers/map-fights UID files are unrelated and remain untracked.

## 2026-10-31 – ChatGPT
- Did: Simplified live Field kit (#191): larger backpack, far-left portrait selection, full selected identity once, and hover/tap item cards with contextual actions below the brief. Long descriptions scroll; cards leave their source reachable and stay hidden during drags. Added selected-hero draught/dressing/holy-water targeting through optional PartyState recipients, preserving default callers and shared food/light effects. Extended Claude's committed gear dragging to medicine, portraits and the hero area with stale/foreign-payload guards. Review: `art/concepts/interface/pack-context-v1/inspector.html`; handoff: `docs/contextual-field-kit.md`.
- Next: Owner reviews the updated layout; physical iPhone usability remains #66. Potion throwing would need its own gameplay implementation.
- Watch out: `479112d` was committed by Claude during this task; its gear rules are retained. Chest/merchant framing is unchanged. Context/Pack/Main/exchange and back/trinket/drag checks pass; existing Main teardown resource warnings remain. No player save/settings used by the new fixture. Unrelated generated roamers/map-fights UIDs are left out of this change.

## 2026-10-31 – Claude (drag and drop)
- Did: Pack drag and drop (owner request). Drag gear (or a valuable worn as a trinket) from the bag onto its slot to put it on; drag it from a slot back to the bag to take it off. It goes through the same `_perform("equip"/"wear"/"unequip")` and reasons as the buttons. Uses `set_drag_forwarding` on the bag tiles, slot buttons and slot boxes (empty slot buttons are disabled). Checked by `tools/pack_drag_check.gd`.
- Next: none required. Chest/merchant (kit_exchange) drag is unchanged.
- Watch out: the pack screen is shared Field kit work; the new functions sit just above `_quick_use`.

## 2026-10-31 – ChatGPT
- Did: Created #190 artwork task for bird's-eye underground base camps, starting with the ledge Overlook above the goblin hold; concept review precedes production/later camps. Created #189 to preserve fast-travel brainstorming: discover on foot, secure the approach, report at surface, contribute a route kit/provisioning crate/gold, then connect permanently. Both tasks are Todo in milestone 6 (Later).
- Next: Owner chooses travel funding/costs and storage/return/time rules in #189; artist develops the first camp concept under #190. Underground camp arrival keeps levels; a new surface departure starts at level 1 (#172).
- Watch out: Unlock costs, material economy, later camp locations/services and travel rules are proposals, not approved implementation. Existing scouts' per-trip paid routes need explicit migration. No game/art assets changed; concurrent field-combat and DESIGN.md changes remain untouched.

## 2026-10-31 – ChatGPT
- Did: Recorded the owner's expedition boundary decision in DESIGN.md and #172: underground camp arrival preserves the current expedition and levels; returning to the surface ends it, and the next departure starts at level 1, including fast travel to a deeper camp.
- Next: Apply this boundary when implementing expedition resets and underground camps. Camp healing/rest, supply access and travel costs are separate decisions.
- Watch out: Documentation/task clarification only; no camp, travel, XP, save or other gameplay code changed.

## 2026-10-31 – ChatGPT
- Did: Preserved the owner's House of Necrosis-inspired brainstorm as seven open design-review tasks: #182 equipment, #183 consumables, #184 enemy behaviours, #185 statuses, #186 magic, #187 encounter packages and #188 balance safeguards. All have decision-needed labels, milestone 6 (Later), cross-links and Todo status on project 2.
- Next: Owner reviews the first shortlist: Bottled Echo, Surveyor's Chain, Gravewax, Silt Listener, Goblin Tollkeeper and Lend Courage. These tasks preserve proposals; they do not approve implementation or names.
- Watch out: No gameplay or art changed. Existing #171 field-combat work and Claude's uncommitted handoff are preserved. Sources are linked in each issue; local-only concept images/records remain unpublished.

## 2026-10-31 – Claude (later)
- Did: #171 phase 2, the fight stays on the map.
  - **CombatState `field` mode:** foe cells, party_cell/facing, side_of, line_to, foe_in_range, unit_strike/shoot/brace, field_round_start/end, rear damage, marked tiles (`Foe.marked_cell`, dodged).
  - **CombatScreen `run_field()`:** one party action, then foes act or step via `field_hooks`. The attack visuals are split into `_show_attack()`.
  - **main.gd:** `_begin_field_fight`/`_end_field_fight`, foe placement, `_field_step_foe`, danger tiles plus a red edge, the pad raised above the panel. `_party.step_check` gates steps to the party's action.
- Next: phase 3 (phone layout, tuning, bot); then classes (#179).
- Watch out: set fights (gate, queen, lairs, quest fights) still use the stage. A field-fight step skips room content (traps, events) in that cell.

## 2026-10-31 – Claude
- Did: #171 phase 1, monsters on the map (`scripts/roamers.gd`; main.gd "Fights on the map" section).
  - Room fights stand in their rooms and notice by sight or room entry.
  - Noticed groups close in one cell per beat (step or the new Wait); beside the party, the fight begins on the stage.
  - Walking up to an unaware group means striking first; wanderers spawn out of sight and hunt.
  - `fights_on_map` false restores the old trigger; heard/landmarks/traps/wanderers checks use it.
  - Also recorded the party-as-one-unit decisions (DESIGN.md; #179 classes, #180 named cast, #181 art).
- Next: Phase 2: the fight stays in the corridor, with unit actions, direction-based rows, rear damage, marked danger tiles and moving mid-fight.
- Watch out: groups aren't saved; a load puts room groups back home and drops wanderers. The campaign bot doesn't know about map fights yet.

## 2026-10-30 – Claude
- Did: Connected #166/#168 art.
  - **Floor 5:** wet-plain/channelled walls, drowned masonry floor/ceiling, full-face UVs; floor 6 uses the same set, darker. Deep-water scene on every flooded cell, still when screen effects are off.
  - **Props on real walls:** the sluice, flow gate and stonework (its pulse also follows screen effects). Their packages now put the event cell against the back wall.
  - **Monsters:** Underhound v2, Borrowed Pack, Marrow Shepherd and unfinished hound, with placeholder tint/scale reset. Pose mapping: windup/lunge (LUNGER), off-balance (HYDRA, via the new `Foe.staggered`), tending/birthing (SHEPHERD), and `defeated` before the fade.
  - **The keeper:** speaks in a short talk with her map-reading portrait (`keeper_talk.tres`).
  - Also: recorded the owner's expedition-loop decisions (DESIGN.md "The expedition loop", #171-#177; art request #178). Tests now run headless via `tools/run_checks.sh` (da40753).
- Next: Claude starts the expedition loop (#171-#177). Still open from #166/#168: waterworks dressing placement, reservoir-specific surfaces, the vision still, the ending illustration, the stairs and intent icons. The keeper's animated PortraitView in conversations is not done (static fallback for now).
- Watch out: `Galleries.water_plane()` stays as the old placeholder; `water_surface()` is live. The fight shows a monster's own art only when the scene has the pose; otherwise it falls back to `attack`.

## 2026-10-29 – ChatGPT
- Did: Created #166's Marrow Shepherd six-pose native192 family and unfinished hound's three native128 poses, sharing a fixed32-colour palette, plus #168's registered chain-hoisted flow gate pair. Twelve built-in ImageGen masters, per-image exact prompts, originals and reference hashes retained. Review: art/concepts/shepherd-gate-v1/inspector.html; hookup: docs/shepherd-and-flow-gate.md.
- Next: Owner reviews the batch; Claude connects scene resources, SHEPHERD tending/birthing/defeated presentation and flow-gate resolved/wall placement. Reset/review old placeholder tint/scales. Existing combat/spawn/drain/quest/save timing stays authoritative. Intent/status symbols and remaining reservoir surfaces/open water/vision/ending/stairs remain separate.
- Watch out: 95 source, 39 headless, 173 boss renderer/24 captures, 92 hound renderer/12 captures, 13 gate renderer/10 captures and 82 browser checks pass. Final world heights1.06m /0.42m avoid clamped Larger-phone tag overlap; drawings stay192/128px. Cradle contents are illustrative, not every persistent summon-charge permutation. Open gate reuses closed surroundings exactly outside the aperture, with opaque water beyond. Hidden/off-screen rendering, no Main/player saves/disk preferences, no live definitions/rules/old assets changed. Full-party/multiple-foe Larger and physical iPhone remain separate. Unrelated tools/deep_monsters_check.gd.uid untouched.

## 2026-10-29 – ChatGPT
- Did: Completed the requested #166/#168 production batch: independent ancient stonework with separate optional eight-second pulse, six-state Underhound sibling (original idle/attack/hurt unchanged; new windup/lunge/defeated), and five-state Borrowed Pack. Eleven built-in ImageGen masters, exact prompts/reference lineage and registration edits retained. Review: art/concepts/descent-production-v1/inspector.html; handoff: docs/descent-production-art.md.
- Next: Claude connects the stonework event and LUNGER/HYDRA presentation states without changing rules, resets/reviews placeholder tints/scales, and handles preference/restore wiring. Owner praised generated drawings; exported full-family review is available. Marrow Shepherd/unfinished hound are next creatures; other floor-six art remains #168.
- Watch out: 93 source, 44 headless, 173 hound renderer/24 captures, 146 Pack renderer/20 captures, 14 stone renderer/8 captures and 83 browser checks pass. Hidden off-screen rendering, no focus stealing; isolated one-hero combat UI uses borrowed numbers only in memory. Old hound/approved pixels, definitions, live themes, quests, player saves/preferences unchanged. Off-balance is one transient limp-head drawing, not a persistent per-head layer system. Hound uses `windup`; current brute mapping uses `wind-up`. Full-party Larger/physical iPhone/live hookup remain separate. Unrelated deep_monsters_check.gd.uid remains untouched.

## 2026-10-28 – ChatGPT
- Did: Added #166 plain/channelled wet slate walls, dripping stone channel, broken iron pipe and silted unlit lamp as an independent native128/32-colour library. Built-in ImageGen masters/prompts/hashes retained; opaque periodic materials and fixed shaded prop scenes exported. Review: art/concepts/waterworks-v1/inspector.html; hookup: docs/waterworks-art.md.
- Next: Claude assigns the walls and sparse dressing to Drowned Galleries. Use full-face wall UVs, centre wall mounts in real faces, keep floor lamps on dry ledges/drained floor and preserve existing water/sluice/stair authority. Drain tile repetition is noticeable at full coverage; use mainly plain walls. Ancient stonework landmark and remaining monsters are separate #166 work.
- Watch out: 51 source, 26 headless scene, 47 renderer/18 capture and 32 browser checks pass. Actual review uses matched floor/ceiling, existing water/sluice, desktop and landscape phone shapes, close mounts and dim light. Static drops only; no emission, lights, particles, collision or interaction. Hidden off-screen rendering; no Main, player save/preferences/audio, existing themes or assets changed. Physical iPhone and live placement remain separate. Unrelated tools/deep_monsters_check.gd.uid left untouched.

## 2026-10-28 – ChatGPT
- Did: Created #166 wounded keeper art: neutral, pained and defiant native192 Unique dark elf rigs, each with fitted blink/talk drawings and separate lighting, plus a static map-reading pose and flat dialogue fallbacks. Hair/armour/wound/hand remain byte-identical across expressions. Four built-in ImageGen masters, exact prompts, OpenRaster components and registration hashes retained. Review: art/concepts/wounded-keeper-v1/inspector.html; handoff: docs/wounded-keeper-art.md.
- Next: Owner reviews the keeper. Claude connects the event/dialogue presentation; current RoomEvent has no portrait slot and ConversationScreen uses static NPC textures. The map-reading pose stays static. No name, story changes, recruitment assignment or in-world body prop supplied.
- Watch out: 186 source checks, 38 headless Godot checks, 52 renderer checks/14 captures and 46 browser checks pass. Rendering used a hidden off-screen Mobile process, without visible game windows. No Main, player saves/preferences, existing elf/recruit catalogs or runtime scripts changed. Physical iPhone and live encounter presentation remain separate. Do not place animation over resting.png: use the clean plate and expression-owned components.

## 2026-10-27 – ChatGPT
- Did: First #166 art delivery: native128 shallow/deep water tiles and native192 closed/open sluice, with materials/scenes, shared state registration, cheap world-space water motion and still mode. Four exact built-in ImageGen masters/prompts/provenance retained. Existing floor/water/event/quest rules are unchanged; this is a mounted asset library for Claude's queued hookup. Review: art/concepts/drowned-water-v1/inspector.html; integration details: docs/drowned-water-and-sluice.md.
- Next: Claude connects surfaces to existing flooded cells/drain flags and the sluice event/stair transition. Keep shallow water distinct from deep-water penalties and preserve dry ledges. Wet walls/dressing, keeper and monsters remain #166/#168 work. The 2m-wide wheel assembly fits the grid; update the existing clue's literal "taller than a man" wording or author a wider alcove before scaling it up.
- Watch out: 53 source checks, 18 headless scene checks, 36 renderer checks/16 actual captures, 12 motion frames and 79 browser checks pass, with clean logs/exit. Still-mode pixels are fixed; full opposite tile edges match after an explicit eight-pixel export blend. Pair artwork closely matches but is not pixel-identical outside the gate. Four native textures total 416 KiB RGBA. Headless checks by default; render captures used a hidden off-screen process. No Main, saves/preferences/audio or existing theme/asset files changed. Physical iPhone and live placement remain separate.

## 2026-10-27 – ChatGPT
- Did: Recorded the owner's approval of all three concept-faithful Fixer portrait designs (#163): "Yes, those are fantastic and much more distinctive." The accepted direction keeps the red coats, worn finery, silver hair streaks and knowing expressions. Updated the art handoff and shared instructions.
- Next: Preserve the accepted designs and their fitted facial registration during future exports; use versioned variants for requested visual changes. Physical iPhone testing remains #66.
- Watch out: Documentation only; no artwork, animation, resource or gameplay changes. Checked whitespace and the focused diff; prior renderer/source checks remain the applicable validation.

## 2026-10-27 – ChatGPT
- Did: #163 supplies three animated Fixer recruits and a connected fallback silhouette. After the owner supplied the earlier male/female concepts, replaced the plain-jerkin draft with concept-faithful red brocade coats, ochre waistcoats, silver hair streaks and knowing expressions; an older male variation completes three faces. Each Unique art rig keeps its full bust, fitted tilted eye/lip drawings, complete clean/neutral components, four conditions and separate light masks. Combined roster now has twelve faces; native sources, exact built-in ImageGen prompts, supplied concepts, editable stacks and superseded drafts retained. Review: art/concepts/fixer-v1/inspector.html; handoff: docs/fixer-portraits.md.
- Next: Owner reviews the revised likenesses/animation; physical iPhone remains #66. These are ordinary generated Fixer recruits with individual art rigs, not named story characters. The first plain-clothed studies are superseded and unwired. No worried/exhausted expressions or removable outfits are claimed.
- Watch out: 768 source checks preserve all 498 existing portrait PNGs/resources byte-for-byte; complete registered busts and neutral features reconstruct exactly. 476 Godot/18 captures, 136 registry, 2,389 original roster, 13 role-perk and 82+37 browser checks pass. Isolated art/registry exits cleanly; legacy role/Main teardown retains 1 CanvasItem RID/2 ObjectDB warnings. In-memory save roundtrip and private role-test save only; no player preferences changed. Shared roster exporter preserves later packs, elf catalogs stay independent, and the fixed old nine-face review is explicitly historical. Concurrent campaign/story changes and unrelated UID files are excluded.

## 2026-10-26 – ChatGPT
- Did: #165 cleans up the live Quest log and Settings using a shared Field kit modal frame. Journal groups open/completed entries with selected details on reused rough paper; compact views use list/detail navigation. Settings has compact Sound/Display sections, explicit On/Off, immediate text scaling, header credits and persistent Close. Main/title safe areas and title/Pack/camp opener focus are connected. Review: art/concepts/interface/journal-settings-v1/inspector.html; handoff: docs/journal-and-settings.md. Existing quest rules, preferences, credits and bitmap assets are unchanged.
- Next: Owner reviews the two menus; physical iPhone interaction/readability remains #66. Broader shared-screen review stays #51; preparation and other menus were not redesigned here.
- Watch out: 479 isolated UI checks pass with clean exit; 65 actual title/Pack/camp checks, 45 story and 26 batch/settings assertions pass; 36 captures and 45 browser checks retained. Main caller fixture reports 1 CanvasItem/2 ObjectDB instances at shutdown; old story/batch runners retain cleanup/resource warnings. Test settings backed up/restored and private fixture saves used. Fixed late minimum-size resize, touch opener focus, modal Tab/map shortcut conflict and reflow focus retention. Concurrent ration/tutorial commit and unrelated tools/roles_check.gd.uid were preserved.

## 2026-10-25 – ChatGPT
- Did: #158/#159 connect dedicated snare, dart plate, bell wire and dead-lamp rack ready/resolved pairs, plus separate wall ports: art/props/traps-lamps-v1. Updated/reran both story builders; event changes are art references only. Ten new built-in ImageGen masters/exact prompts are retained across this set and #150's requested open-maw Underhound attack. Idle/hurt are accepted and byte-unchanged; the old projecting attack remains superseded provenance. Reviews: art/concepts/traps-lamps-v1/inspector.html and art/concepts/underhound-poses-v1/inspector.html. Handoff: docs/traps-and-dead-lamps.md; docs/underhound-poses.md.
- Next: Owner reviews the props and revised open-maw bite. No new Underhound EnemyType, floor, stats or encounter assignment was made. Existing trap spotting, event choices and territory odds remain unchanged.
- Watch out: Props pass 74 source, 138 real Main and 34 browser checks, with 24 desktop/phone captures. Revised hound passes 42 source, 92 real combat and 31 browser checks; isolated combat renderer exits cleanly. Existing trap12/territory11 assertions pass (`fails=0`), but both legacy harnesses report shutdown leaks (1 CanvasItem/10 objects/4 resources); Main art fixture reports 2 CanvasItems/4 objects. Physical iPhone remains untested. Flat trap footprints/offsets were adjusted after visual review; all wall directions checked. Optional mount_in_cell hook in Main is two lines, used only by this art. Concurrent camp, pallid-elf and combat tuning changes were preserved.

## 2026-10-25 – ChatGPT
- Did: #162 visualizes the requested Pallid Elf lineage as an adult woman/man pair using built-in ImageGen: cool ivory skin, pale gold-white hair, dark eyes, long swept-back ears and worn charcoal gothic clothing. Preserved the unaltered 1536x1024 painting at art/concepts/pallid-elves-v1/pallid-elves-concept.png. Exact prompt, original output path, dimensions/hash and no-input-image provenance: art/source/pallid-elves-v1/generation.json; README shows the concept.
- Next: Owner reviews this exploratory direction. It can inform later character work if selected; no names, culture/history, faction, moral alignment, recruit eligibility or story/encounter roles are assigned. Keep this first study and use versioned siblings for changes.
- Watch out: Concept painting only, with baked lighting/fine texture/background; no runtime portrait, rig, sprites, code or existing elf replacements. PNG decode/dimensions, byte-identical source/copy SHA-256, prompt/provenance, folder .gdignore exclusions, local links and whitespace checked. Concurrent Underhound pose revisions and trap/lamp assets/scripts are untouched.

## 2026-10-25 – ChatGPT
- Did: At the owner's request kept only the ember mage concept (#160) and removed the two uncommitted ice-mage/necromancer PNGs from the project. Closed #161 as not planned and recorded the retention decision in art/concepts/gothic-mage-v1/README.md.
- Next: Keep the ember study for future consideration; no further mage concept or production work is requested.
- Watch out: Ember painting hash still matches its saved provenance; artwork, prompt and original reference remain unchanged. No companion manifest or runtime export was added. Checked documentation whitespace.

## 2026-10-25 – ChatGPT
- Did: #160 drafts a gothic mage from the owner's supplied red-haired reference using built-in ImageGen. Crimson/copper curls and confident expression carry into weathered black/burgundy robes, lace, tarnished clasps, a battered spellbook and ember casting. Unaltered 1024x1536 concept: art/concepts/gothic-mage-v1/mage-concept.png. Exact prompt, supplied reference, original paths/dimensions/hashes and provenance: art/source/gothic-mage-v1/generation.json.
- Next: Owner reviews this exploratory visual direction. No name, class rules, story role, faction, recruit eligibility or production portrait is assigned. Production would require native-size simplification, separate lighting and fitted animation.
- Watch out: Source/output decode, exact original-copy hashes, folder exclusions, documentation links and whitespace checked. Both folders have .gdignore; game assets/code are unchanged. The reference's screenshot controls were omitted. Reference creator/licence details were not supplied. Underhound artwork and other work remain unchanged.

## 2026-10-25 – ChatGPT
- Did: Added Underhound attack/hurt using built-in ImageGen and the owner-approved idle as identity/registration reference (#150). Preserved both unaltered masters/exact prompts, then exported distinct native128 drawings in the same 32-colour palette and fixed coordinate frame. Approved idle/master bytes remain unchanged. Three-pose paused/step/optional-ghost review and twelve actual combat captures: art/concepts/underhound-poses-v1/inspector.html. Handoff: docs/underhound-poses.md. The old idle builder now preserves/rebuilds the full family.
- Next: Owner reviews the two new poses alongside the accepted idle. Attack exposes the sliding tooth plate; hurt recoils and folds the near foreleg. No new EnemyType, balance, AI, floor, sound or encounter assignment is made; acceptance of the new drawings remains open.
- Watch out: 38 source, 92 real combat UI, 21 legacy idle and 31 browser checks pass; renderer exits cleanly. Asset-local extra tag headroom avoids the phone Larger label touching the shoulder. Fixture uses one Mara card and copied hound numbers only in memory, no Main/saves; full-party Larger layout and physical iPhone remain untested. Actual generated masters are 1254px square; the earlier 1280px note was a dimension-reporting error, not a changed source. Hurt's lifted paw raises its lowest pixel to y116; retain y120 origin without per-pose grounding. Concurrent Claude camp/playtest commits were preserved.

## 2026-10-25 – ChatGPT
- Did: Recorded the owner's Underhound idle acceptance ("This will work", #150). art/enemies/underhound-v1/approval.json pins native PNG/pixels and master hashes; catalogue, live review banner and handoff now reflect acceptance. Exporter checks the approved pixels before writing, so a rebuild cannot silently alter the reference. Artwork and earlier review captures are unchanged.
- Next: Attack/hurt may use this accepted identity, palette, scale and contact origin when requested. Full family review, combat UI clearance and encounter assignment remain pending.
- Watch out: Acceptance metadata/hash consistency and handoff links checked. No new art, poses, gameplay or encounter assignment was made; Claude's intervening playtest fixes remain untouched.

## 2026-10-25 – ChatGPT
- Did: Checkpoint 1 of Underhound production (#150): one new built-in ImageGen idle drawing using the selected concept for identity and current breach hound for pixel scale/framing. Preserved its unaltered 1280px master, exact prompt, reference roles/hashes and original path in art/source/underhound-v1. Exported art/enemies/underhound-v1/idle.png at native128, 32 colours, hard transparency, common (64,120) pivot/contact y120 and 0.8m body envelope. Added an idle-only preview scene with the current pose-bounds script, native128/64px dark/light review and six actual desktop/phone first-person art captures. Handoff/gallery: docs/underhound-idle.md and art/concepts/underhound-idle-v1/inspector.html.
- Next: Owner reviews this idle before attack/hurt (steps 2/3). The long head and shoulder arch read at 64px; lower counter-curving ribs remain subtle. Use this exact body, palette and registration as the reference for future poses. No attack/hurt aliases, EnemyType, stats, floor or encounter assignment were added; existing breach hounds are unchanged.
- Watch out: Source/reference integrity, native dimensions/palette/alpha/contact/margins and export hashes pass; 21 Godot scene/import/framing checks and 14 browser zoom/decode/layout checks pass with clean renderer exit. Fixture does not load Main, saves or combat rules. Normal Godot alpha-border padding can alter invisible imported RGB; the native PNG stays zero there and imported alpha stays hard. Physical iPhone and final combat HUD/tag clearance remain for later. Original generated pixels are retained separately from the mechanical downsample/registration/palette export; no CLI/API fallback was used.

## 2026-10-25 – ChatGPT
- Did: Completed the existing floor-two damp/fungal direction as a live Fungal Caverns visual set (refs #126/#128/#139): matched walls/floor/ceiling and pit ground, theme-selected sparse roots/moss/fungi/drips, deterministic placement outside encounters/events/arrivals/landmarks, and live still-mode handling. Added opt-in full-face wall UVs with unchanged box geometry; other themes keep their UVs. Restore selects the saved floor's theme before rebuilding, with no save-format change. Handoff/gallery: docs/fungal-caverns.md and art/concepts/fungal-caverns-v1/inspector.html. All reused raster inputs remain unchanged.
- Did: At the owner's request chose Underhound as the first deeper horror for production (#150), with a precise native128/32-colour/three-pose brief in docs/underhound-production.md. Updated the concept ledger, reproducible catalogue/gallery and review status. This selects the subject, not finished sprites or a new encounter; the other nine concepts remain pending and original paintings/prompts remain intact.
- Next: Owner reviews the actual environment and before/after phone view. Produce/review Underhound idle at native size, then registered attack/hurt using the same body scale. Do not automatically place it in the fungal environment. Other five surface families and remaining dressing integration stay open; physical iPhone review remains #66.
- Watch out: 221 isolated environment checks (48 maps, 2,173 pieces), 23 Main checks, 64 existing dressing/save/fortress assertions and clean editor import; 18 native captures, 26 gallery checks. Underhound source/selection integrity 149 checks and concept browser 101 checks pass. Isolated renderer exits cleanly; existing Main shutdown leaks remain (1 CanvasItem RID, 32 objects, 27 resources). Continue failed under simultaneous legacy renderer tests, then unchanged HEAD/current both passed alone; run fixed-delay legacy fixtures sequentially. Private saves/in-memory settings only. A new tracking issue could not be created because automatic approval review hit an account usage limit; recorded under the existing related issues instead, without bypassing that review. Current Claude changes/commits preserved.

## 2026-10-25 – Claude
- Did: #157 the queen's death now reads as a finished side quest, not the ending. The victory screen keeps its title and full illustration but drops "The fortress is broken" and ends with a line pointing deeper, worded by whether `lower_gate` has the `seen` flag (main.gd `_queen_defeated`). The text now uses `\n` instead of literal blank lines, which had opened large gaps and shrunk the illustration. The bounty note was shortened to fit and adds Vael asking about the way down. fortress_check.gd gained two #157 checks. Camp rumours (camp_screen.gd `_rumour`) no longer say "only the queen's hall remains", and they turn to the way down after her death. DESIGN.md's #44 section updated.
- Next: A proper Vael conversation after the queen (a data/conversations entry) would make his reaction a scene instead of a line; not done here.
- Watch out: Untracked tools/lairs_check.gd.uid and tools/story/build_lairs.gd.uid were left alone (not this task's).

## 2026-10-25 – ChatGPT
- Did: #155 brings chest loot, reward overflow and the live merchant into the approved Field kit: canvas stock/finds left, physical shared backpack right, pinned inspection and explicit Take/Leave/Buy/Sell. Shared kit_exchange presentation preserves drag, Take All, actual capacity/stacks/prices, lantern upgrade, unloading and emergency torches. Repeated identical spare gear now survives Leave/partial Take without being overwritten. Opening/full-pack tutorial copy and maintained harness selectors follow inspection. No new raster art; original Take All SVG only. Handoff/review: docs/loot-and-merchant-kit.md and art/concepts/interface/exchange-live-v1/inspector.html.
- Next: Owner reviews live loot/trade alongside Equipment. Physical iPhone reach/readability/performance remains #66; broader screen consistency remains #51. Smith and other camp services were not expanded in this task.
- Watch out: 310 isolated checks, 26 Main integration checks and 163 assertions across gold/camp/small-items/boons/quality/full opening pass; editor import passes. Desktop/phone/SE Normal/Larger captures retained. Isolated exchange exits cleanly; existing Main/full-game teardown leaks remain documented (Main: 1 CanvasItem RID, 33 objects, 27 resources). Test saves/settings isolated under build/exchange-review. Concurrent Claude mini-boss/lair, combat, condition and design changes remain untouched; only two tutorial-copy hunks in Main belong to this task.

## 2026-10-25 – ChatGPT
- Did: #156 brainstormed twelve optional mini-boss encounters in docs/mini-boss-encounter-ideas.md, spanning workings, goblins, water, fungal hollows, buried city and temple approaches. Each has a warning/place, tactical decision, approach/preparation, plausible reward/tradeoff and implementation boundary. Shortlist: Rat King for simplicity, Furnace Keeper for current gas/torch/row reuse, Graft for preserving medicine versus an easier fight. Connected ideas to existing #125/#134 direction without assigning unselected monster concepts or the vampire queen a role.
- Next: Owner selects favourites; finish/observe #145's existing Broodmother/captain lairs and #149's smaller trial before scheduling new ones. Prototype one selected encounter with readable counterplay, finite adds/resources, solo escape options and persistent outcome/reward flags. All names, later regions, tactics, items and lore remain proposals.
- Watch out: Brainstorm/documentation only: no encounter rates, HP, damage, packages, art, combat, quest or reward changes. #145 retains ownership of the existing two bosses, approved threshold/bypass/daily-completion rules, light party scaling and guaranteed item/gold/XP; these twelve are a concept library rather than twelve additions. Local water controls, objective victories, preserved bulbs and delayed attacks are new work, not existing capabilities. Checked twelve distinct entries, table structure and local links. Concurrent lair, kit-exchange, art, AGENTS/DESIGN and harness work left untouched.

## 2026-10-25 – ChatGPT
- Did: #154 follow-up preserves the seated vampire queen as a companion concept, with the owner's specific preference for its throne setting, candlelight and dark red drapery. Saved the unaltered generated painting as art/concepts/vampire-queen-v1/vampire-queen-seated-v2.png; README now displays it alongside the preserved earlier approved portrait. Exact built-in ImageGen prompt, input/source hashes and approval scope: art/source/vampire-queen-v1/seated-v2.json.
- Next: Reuse the throne/background composition as a concept reference if this character is developed. A standalone background layer would be a later extraction, not an existing deliverable.
- Watch out: Concept-only acceptance, not a change to the game's sensuality, lore, roles or runtime art. Image bytes/dimensions and documentation links checked; existing .gdignore exclusions retained. Earlier master and edit lineage are unchanged. Unrelated physical-kit exchange work left untouched.

## 2026-10-25 – ChatGPT
- Did: Integrated the approved combined kit into the live Godot Pack (#51/#48): Equipment/Status left, persistent physical shared bag right, portrait selection, current Weapon/Armour/Back/Trinket slots, image-only stack pages and reserved pinned inspection/action row. Reused approved bag/roll pixels with preserved source/prompt hashes; native empty-slot outlines only. Curses/founder restrictions, actual automatic supply targets, use costs, swaps and overflow remain tied to current model rules. Escape clears inspection then closes; stale actions cannot target a changed hero. Handoff/review: docs/combined-kit-live.md and art/concepts/interface/combined-live-v1/inspector.html. Combat fog was completed/pushed first in 1d8049f.
- Next: Owner reviews the actual live composition and fog. Physical iPhone interaction/performance remains #66; broader shared interface review remains #51. Earlier browser-study-only claims are marked historical. No further new character/item rules were chosen.
- Watch out: 321 isolated Pack/input/layout checks, 68 Main integration assertions and 37 fog checks pass, plus all six existing gear/back/trinket/quality/boon/recruitment harnesses and full opening playthrough. Fixture saves stay under ignored build/kit-review. Isolated Pack/fog logs clean; Main teardown reports 2 CanvasItem RIDs/34 ObjectDB instances/27 resources, and older game harnesses have shutdown leaks too (documented separately, not claimed fixed). Normal/Larger desktop/phone/SE review captures retained. Current concurrent Claude combat, tips, held-light, loot and balance edits/commits were preserved; only this interface and updated inspection-based harness selectors are included.

## 2026-10-25 – ChatGPT
- Did: #129's A9/A10 combat fog is authored and connected in BattleStage: ten rising/receding matte states, a low drifting bank, near-black stage and static plain-fade mode when screen effects are disabled. The viewport quad fits and follows resizing so mist is neither cropped nor left with exposed sides. Exact built-in ImageGen prompt/master and deterministic Godot exporter are preserved. Handoff: docs/combat-fog.md; actual combat captures: art/concepts/combat-fog-v1.
- Next: Continue the owner's requested combined live Equipment/Pack interface under #51/#48. #129's earlier atmospheric library/controllers remain separate; no new atmosphere rules are introduced by this fog.
- Watch out: Isolated Mobile-renderer fixture uses real CombatScreen/PartyCard/enemy assets without Main or saves; entry/exit, processing/still mode, enemy priority, resized edge coverage and atlas endpoints checked. Two textures total about 3.16 MiB RGBA before overhead. Physical iPhone untested. Earlier editor-cache sandbox errors were resolved with normal-cache import; final logs clean. Ongoing export_presets.cfg, campaign_playtest.gd and combat script/check changes belong to other work and are excluded.

## 2026-10-22 – ChatGPT
- Did: #154 preserves the owner's selected crown-free, more daring gothic vampire queen concept at art/concepts/vampire-queen-v1/vampire-queen.png. Its README records the accepted copper-red hair, confident sensual menace, black velvet/lace, burgundy, pearls, garnets and worn gold. Exact built-in ImageGen prompts, supplied reference, both superseded painting stages and SHA-256 hashes are retained in art/source/vampire-queen-v1/generation.json.
- Next: Use this as the approved visual concept if a future character role is chosen; production would need dedicated palette/size, separate lighting and fitted animation work. No role or production export is requested by this approval.
- Watch out: The earlier crown-bearing preview is superseded, retained only as source lineage. Selected 1024x1536 PNG copied byte-for-byte; source/reference integrity, dimensions, local documentation links and whitespace checked. Both folders have .gdignore. No game assets, code, rules, encounters or lore changed. Unrelated tools/small_items_check.gd.uid left untouched.

## 2026-10-22 – ChatGPT
- Did: #153 delivers five built-in ImageGen concept paintings reimagining the owner's supplied references: Veiled Sovereign, Thorn Regent, Cinder Eye, Pale Hollow and Ribbound Wraith (working labels only). Five 1024x1536 original masters, exact prompts, source references/roles/provenance and hashes are preserved. Review and reference comparison: art/concepts/reference-creatures-v1/inspector.html; handoff: docs/reference-creature-concepts.md. The preceding vampire queen remains a separate playful preview.
- Next: Owner reviews the five directions; no individual production selection or story assignment is assumed. Selected designs would need a dedicated small-format simplification and framing/pose pass.
- Watch out: Concept-only; both folders have .gdignore. No runtime artwork, stats, encounters, rigs, audio or lore changed. Source/master/reference copies decoded and hash-checked; 24 browser checks pass at desktop/landscape/390px widths. The Wraith's dorsal peak reaches the canvas edge and fine web/rib detail is not a production-ready silhouette. Reference creators/licences were not supplied and metadata records that provenance. Unrelated tools/small_items_check.gd.uid preserved.

## 2026-10-22 – ChatGPT
- Did: Owner liked the concept set and requested reimagining the Drowned Bell/Sleeper Beyond to remove unintended anatomical associations. Built-in ImageGen edits give the Bell one angular central striker within a broad flared hood, and replace the Sleeper finger with immense asymmetric folded plates/vault-like arches and a glimpse of membrane. Added two sibling sheets/masters/exact prompts; all eleven earlier masters and the other eight current sheets are preserved. Gallery now defaults to the revisions and offers a previous/revised comparison; direct concept links supported. Handoff and feedback ledger: docs/descent-horror-concepts.md; art/concepts/descent-horror-v1/inspector.html.
- Next: Owner reviews the revised silhouettes. #151/#152 record the updated single-clapper/folded-structure brief; the Sleeper's former finger requirement is superseded for this concept. Individual production choices, roles and lore stay open.
- Watch out: Concept-only changes; no runtime assets, rules, sound, imports or encounters. 146 source/copy/reference/revision-binding and 91 browser checks pass, including small-width comparisons. Exact painting pixels outside the edited subject are not claimed unchanged; all original images are retained. Source and review folders stay excluded from game imports. Unrelated tools/small_items_check.gd.uid left untouched.

## 2026-10-22 – ChatGPT
- Did: Drafted all ten deeper-horror concepts requested in #150–#152, using built-in ImageGen. Wrong animals: Underhound, Borrowed Pack, Marrow Shepherd. Impossible bodies: Drowned Bell, Unfolding, Choir of One, Weight. Near-objective presences: Open Door, Hollow Interval, Sleeper Beyond. Each 1536x1024 sheet includes a main painting, revealing state, omen/context and painted small-shape studies. One targeted Sleeper correction changes its claw-like first form to a blunt finger; all eleven unaltered masters/exact prompts/reference hashes are retained. Offline gallery: art/concepts/descent-horror-v1/inspector.html; comparison and handoff/selection ledger: docs/descent-horror-concepts.md.
- Next: Owner selects which concepts and features to retain. All ten choices remain pending; #150–#152 stay open for selection/review. Judge the strongest silhouettes before any native128 production or behaviour work. Open Door/Hollow Interval/Sleeper need contextual presentation prototypes if selected; no final-boss or relic identity was chosen.
- Watch out: Concept-only delivery; no runtime art, definitions, stats, encounters, animation rigs, sound or lore changes. 118 source/copy/reference/coverage and 76 browser checks pass; gallery reviewed at desktop/landscape-phone/390px widths. The stills do not prove upward droplet movement, orbit or voice distance. Hollow Interval can read as a flat shadow and its foreground post remains visible; Sleeper's architecture-first reveal needs occlusion/pacing review. Existing production budgets remain. Claude's cd52341 and unrelated tools/small_items_check.gd.uid preserved.

## 2026-10-22 – ChatGPT
- Did: Clarified the owner's direction for the newly requested monster concepts (#150–#152): dark and gritty throughout, increasingly grotesque and disconnected from reality as the party approaches the final floor/objective. Added a relative progression and practical 2D guidance to docs/enemy-art-direction.md, with links from DESIGN.md and AGENTS.md. Recognizable hounds bridge wrong animals, impossible bodies and near-objective presences; abstract designs retain disturbing physicality. The three request bodies carry the same clarification.
- Next: Start concept exploration with #150's Underhound, compare each batch with earlier stages, and review silhouettes/phone-size studies plus one revealing state or contextual cue before selecting production assets.
- Watch out: Documentation/request clarification only; no art regenerated, gameplay or resource files changed. Existing runtime canvas/palette/pose budgets remain. Creature names, exact floor assignments, origins, relic identity and final boss stay open. Checked documentation links and whitespace. Claude's 97de875 and unrelated tools/small_items_check.gd.uid were preserved.

## 2026-10-22 – ChatGPT
- Did: Completed the ordinary elf man/woman and swordswoman's idle/attack/hurt poses (#131), with five retained built-in ImageGen masters/exact prompts. Unique 192px rigs have full clean-character/neutral-feature separation, fitted blink/talk drawings and separate lighting; resting reconstructs byte-for-byte. Native128 combat uses a shared <=32-colour palette and (64,120) pivot. Added thirty finished CC0-derived/hybrid effects and ambience layers for #96/#99: dark contacts/misses/blocks, web/venom, coins/purchase/timed flip, chest, torch, stumble/fall, heartbeat, UI, camp fire/wind/murmur and fortress drums/gate/queen. Wired live cues and visibility/floor ambience; independent audio RNG leaves game dice alone. Handoff/credits: docs/elves-and-sound-art.md and audio/dark-v1/CREDITS.md. Reviews: art/concepts/elves-v1/inspector.html and art/concepts/sound-v1/inspector.html.
- Next: Owner reviews the elf drawings and listens to the new mix, especially phone speakers. Claude can assign ready elf PortraitSets/combat art when story roles exist; no identities, stats, hostility or recruit eligibility were added. Separate fire/wind/voices and torch crackle are ready optional stems. #131/#99 are complete; #96 retains later merchant progression and #54 retains broader movement/door recordings and music.
- Watch out: 189 elf source +49 native Godot, 340 sound source/deterministic rebuild +169 native Godot and 144 browser checks pass; nine actual portrait/combat captures plus responsive review captures. Asset fixtures do not load Main or touch saves; final asset import/render/audio logs clean. Existing coin11/fortress25 checks also pass with isolated project-local saves, but their shutdown reports one CanvasItem RID/two ObjectDB instances each; focused fixtures report none. About3.281 MiB RGBA elf canvases and13.317 MiB PCM for the full sound library before overhead; physical iPhone untested. Existing dark elf/human rigs, earlier samples, music and softened footsteps preserved. Audio is credited edited recordings plus original design layers, not an actor clone or a new recording session. Camp/one-shots use Effects; Main ambience retains Music routing. No save/rule changes.

## 2026-10-22 – ChatGPT
- Did: #142 follows the next-batch approval with three fresh/resolved event pairs (defiled shrine, fouled well, buried royal cache) and nine distinct trinket designs. Connected all three existing events and twelve trinket definitions; both story builders retain art. Runtime props: art/props/shrine-events-v1; 128px/64-colour icons plus compact64: art/items/trinkets-v1. Reused the exact forked seal on badge/crate, kept cursed/cleansed icons identical, and preserved all nonvisual resource fields and older artwork. Fifteen built-in ImageGen masters/exact prompts/hashes retained. Paused review: art/concepts/events-trinkets-v1/inspector.html; handoff: docs/events-and-trinkets-art.md.
- Next: Owner reviews the native/small icons and used states. Ordinary elf man/woman plus combat sprite remain in #131; finished sound replacements remain #96/#99. Claude's 639d014 landed during image generation and supplies all seven remaining monster behaviours/landmark placement and the shrine wall anchor; this art uses that existing anchor rather than changing Main or generators.
- Watch out: 390 source/export/binding/preservation/import, 84 Godot and 39 browser checks pass, with eighteen actual desktop/phone room/Pack captures and clean final import/render logs. The detached Main placement test never enters its scene lifecycle or touches saves. Generic empty means resolved, not a unique physical outcome: water stays murky, stone is not automatically cleansed/removed, worked-over crate promises no reward. Paired transforms/palettes are registered, but generated masonry is not pixel-identical outside edits. About 1.078 MiB RGBA runtime canvases including compact exports; physical iPhone untested. Original cave box-UV stretch persists. Initial sandbox editor-cache errors were resolved by the permitted normal-cache import retry. All concurrent Claude commits were preserved.

## 2026-10-21 – ChatGPT
- Did: #141 delivers all eleven requested monsters as 46 registered drawings, SpriteFrames and scenes in art/enemies/monsters-v1. Ordinary sprites are 128px; Broodmother is the deliberate 192px exception. The four already-implemented enemy resources and tools/story/build_monsters.gd now retain new scene references with white tint/unit scale; all nonvisual fields preserved. Added 12 native symbols (plus reused heavy-blow cue), four-frame gas burst, separate haze and six-frame light-drained pop. 23 built-in ImageGen masters/exact prompts/hashes and original SVG/FX sources retained, including a correction used only for the captain's rally horn. Review: art/concepts/monsters-v1/inspector.html; handoff: docs/new-monster-art.md.
- Next: Claude selects special state poses (bat landed, brute wind-up/recover, bloat swell/burst, miner grab), maps intent/status icons and FX triggers/settings, and builds the remaining seven definitions/encounters under #140. The ordinary idle/attack/hurt paths already work. Bat presentation mounts follow animation names; recheck Main's action-panel clearance after changing from hanging to landed. Helpers only update pose height/tag metadata; they never choose tactics or outcomes.
- Watch out: 484 source/export/preservation/binding, 288 actual Godot and 105 browser checks pass with 40 real combat-widget captures and clean final logs; no Main/save is loaded by the art fixture. One scale and <=32 shared colours per family, no cropped tips or opaque backgrounds. About 3.669 MiB RGBA runtime canvases before overhead; physical iPhone untested. Inspectors/captures explicitly select special poses/statuses and do not demonstrate live behaviour for the seven future monsters. Concurrent Claude #140 implementation baf13e3 preserved; unrelated generated tools/monsters_check.gd.uid left out.

## 2026-10-21 – ChatGPT
- Did: #139 completes the remaining dressing art with twenty entries/assemblies in art/dressing/cave-v2, plus twelve matching floors/ceilings for all six descent wall families in art/textures/descent-surfaces-v1. Each surface uses its wall's exact 32-colour palette. Mine fittings, remains, goblin fixtures, moss, damp mineral details and deeper ornaments have measured mounts; moss/floor fungus have separate registered eight-frame mood pulses. Existing roots/wall fungus and neutral mushrooms/drip art are reused. Twenty-eight built-in ImageGen masters (one rejected spike candidate), exact prompts/hashes and native SVG/FX sources retained. Handoff: docs/descent-surfaces-and-dressing.md; offline paused review: art/concepts/descent-finish-v1/inspector.html.
- Next: Claude integrates the new mounts into sparse seeded dressing and uses the matched surfaces when deeper environments are approved. #128 stays open for placement. The scratch/ink motif is a provisional matching pair, not a new canonical story clue; inscriptions/seal/niche labels assign no language, faction, magic or lore. Root curtains remain in landmarks-v1; wall fungus retains its existing ambient pulse.
- Watch out: 328 source/export/preservation, 293 actual Godot and 49 browser checks pass, with 32 real room captures and clean final import/render logs. No wall pixels/materials, live themes, LevelBuilder/dressing code, collisions, interaction, saves or party light/nerves changes. Ceiling planks are a fixed downward-facing plane 0.012m below the roof; drip assembly expects its root at 1.4m. Existing BoxMesh wall UV stretch/density remains visible in the captures; physical iPhone untested. About 3.066 MiB RGBA runtime canvases before overhead. Concurrent Claude equipment generation edits in DESIGN/scripts/companion/main/pack and campaign/gear tools were left untouched.

## 2026-10-21 – ChatGPT
- Did: #138 follows the owner's order: eight inventory illustrations (pick, folding spade, holy water, paper-wrapped antidote, satchel, frame pack, oilcloth cloak, wool cape), then eleven distinct boon/bane glyphs. Runtime 128px/64-colour and direct-source compact64 exports are in art/items/field-kit-v1; native 32px status glyphs in art/ui/boons-v2. All nineteen existing resources are connected; back-gear/shrine builders retain icons. Eight built-in ImageGen masters/exact prompts/hashes and original SVGs preserved. Review: art/concepts/field-kit-v1/inspector.html; handoff: docs/field-kit-art.md.
- Next: Owner reviews item silhouettes and small status symbols. Existing PartyCard uses each specific icon and retains its name/duration/effect tooltip; generic fallback art is preserved. Remaining event props, unique trinket artwork and ordinary elves stay queued separately. Physical iPhone recognition/readability remains to check.
- Watch out: 183 source/export/binding checks, 89 real Pack/PartyCard checks and 25 browser checks pass, with ten desktop/phone-shaped captures and clean final logs. Every nonvisual field in all nineteen resources is unchanged; no price/effect/capacity/duration/save changes. Resource script must precede its icon property. About 0.67 MiB RGBA texture canvases including compact exports. Concurrent Claude back-slot commit 01da368 and quality/interface/trinket changes were preserved; captures reflect the active worktree's UI, not ownership of those edits.

## 2026-10-21 – ChatGPT
- Did: #134 reviewed the live #133 boon/bane and gambling system against the owner's tradeoff goal. Saved docs/boons-curses-and-gambling-review.md with all eleven effects, actual shrine odds/costs, primary design sources, actor/information/duration/cure findings, specific bargain examples and an implementation order. The real-rule/event-screen probe tools/boon_tradeoff_review.gd plus recorded JSON proves nineteen observations, including 110/146 lantern tank times, 25%→40% Marked weighting, well healing order and two reward bugs. Linked review from AGENTS.md; created Todo follow-ups #136 (overflow dropped by EventScreen) and #137 (pick cache promises ore but loaded resource grants none).
- Next: Review the recommendations before tuning. Prioritize reward handoffs, clear pre-commit stakes/actor/duration/odds and touch-accessible effect details, then the full-flask price, well risk/reward and one explicit pact/rare shrine coin. Keep #77's rare coin and committed-flip rules, #133's duration categories and bundled mixed-pact costs. #135's owner-approved conditional trinkets already address some playstyle opportunities; finish/test those before expanding effect count.
- Watch out: Research only; no gameplay/data/balance changes. Nineteen probe observations pass with clean final Godot 4.7.2 logs; these include reproductions of undesirable behaviour, not design approval. Existing boons_check passes 37 assertions/fails=0 but reports headless shutdown leaks (1 CanvasItem RID, 12 objects, 5 resources). No new campaign simulation/physical iPhone test; earlier cautious-bot results do not establish whether gambling is compelling. Concurrent #135 trinket/script/DESIGN/playtest edits were left untouched; runtime file hashes record the changing audit environment. Save test fixture/logs stay under ignored build/boon-review. Update or archive dated observational expectations when fixes land.

## 2026-10-21 – ChatGPT
- Did: Completed #132's art: five root pieces, five crushed-cache/banner/debris pieces, and four paired shrine niche/offerings textures. All fourteen native 128px exports share 64 colours and ship with measured mount scenes/catalogue. Reused the canonical forked seal on the torn banner. Miners' shrine is an interactive event candidate per the owner's later comment, with registered closed/empty states and optional two-frame candle glow. Connected the native 32px cairn glyph on the real minimap/full map/Discoveries. Fifteen built-in ImageGen masters/exact prompts/hashes retained. Handoff: docs/landmark-art.md; native and mounted review: art/concepts/landmarks-v1/inspector.html.
- Next: Claude places sparse roots/cache as landmarks and anchors the miners' shrine event against a wall. Do not simply swap #133's current idol resource path: Main currently puts event props at cell centres. Bind the new scene in the event and its builder after wall placement exists. Existing state="empty" handling works. Defiled shrine, well and buried loot cache art remain separate from this scenery batch.
- Watch out: 160 source/export, 105 Godot and 35 browser checks pass; twelve real room/map captures at desktop/phone dimensions, clean final logs. Shrine states share crop/scale/pivots, glow stops when spent, and no colliders/light rules/outcomes/save changes were added. About 1.07 MiB RGBA texture canvases before overhead; physical iPhone untested. Concurrent Claude #133 commit 00af6b3, campaign-playtest edits and generated unrelated UIDs are preserved.

## 2026-10-21 – ChatGPT
- Did: Completed #130's art: paired 1280x720 return/wipe cave-mouth backdrops, reused 32px coin purse, native XP/advancement/light-map glyphs and four eight-frame arrival sheets. Connected the real results/spoils screens while retaining screen-flashes-off fade and all reward rules. Delivered #131's first dark elf pair as unique 192px rigs with complete native eye/mouth replacement, separate lighting and exact neutral reconstruction; one registered 128px/32-colour idle/attack/hurt spearman is ready for Claude. Seven built-in ImageGen masters/exact prompts/hashes preserved. Handoff: docs/results-and-rivals-art.md; offline paused review: art/concepts/results-v1/inspector.html. Owner approved Edric's appearance as a useful benchmark.
- Next: Owner reviews the new pair and results. Claude can assign the explicit dark-elves-v1 catalogue to story characters; no names, EnemyType, stats, hostility, recruitment or dialogue were chosen. Ordinary elf portraits/sprite remain the next part of #131; keep it open. Deeper-layer floor/ceiling surfaces and remaining dressing are still queued, not part of this delivery.
- Watch out: 180 source/native checks, 124 real results/victory checks, 51 portrait/combat checks and 24 browser checks pass, with desktop/phone captures and clean final import/render logs. Test scripts use ignored project-local fixture saves and no deletion. New portrait lighting is an authored upper-left contribution, not physical relighting; no condition overlays supplied. Native speaking/blink drawings were fitted to these exact faces through the #124 helpers, whose hashes are pinned. About11.3MiB combined RGBA texture data; physical iPhone untested. Concurrent Claude landmark commit9833d80 and its generated script UIDs are left untouched.

## 2026-10-20 – ChatGPT
- Did: Filled #128's first eleven wall/ceiling categories and all F1–F9 floor categories: 32 registered 128px/64-colour dressing textures/scenes, including structural support components, native chalk, two shallow puddles and a lit/unlit goblin torch. #129's A1–A8 now have 16 textures/ready SpriteFrames: wrapping fog/patches, three blinking glints, centre-clear darkness, dust, drip, smoke/embers, registered fungus emission and a passing shadow. 27 built-in ImageGen masters/candidates with exact prompts/hashes retained; effects are native procedural pixel drawings. Handoff: docs/cave-dressing-assets.md; pause/step inspector and overview: art/concepts/cave-dressing-v1.
- Next: Claude wires sparse seeded dressing placement and the light/nerves/settings controllers. The lit wall torch's light is mood only; eyes/shadows never report real enemies. First-slice art is already live in e454e3f. Remaining second-batch/later-layer and elf concepts stay in their briefs; physical iPhone review remains.
- Watch out: This is an asset library with isolated mounted-room fixtures, not live placement. No new colliders, interactions, resources/rewards, theme assignments or gameplay hooks. Wall pieces face local +Z; floor decals have a surface offset; corner web and timber components have explicit pivots/family offsets. Neutral fungus and additive glow share a 128px canvas. Closed glints are fully empty and darkness keeps its centre clear. Source/export/palette/alpha/wrap/component checks, 171 actual Godot checks/10 views and 24 browser checks/8 captures pass, with clean import/render logs. Full catalogue decodes to 10.852 MiB RGBA before overhead; max atlas 2560px. Concurrent Claude combat-stage commit 102f529 preserved; see the handoff for exact recipes and limits.

## 2026-10-20 – ChatGPT
- Did: #127 fills Claude's first-slice art requests (#96/#123): static neutral Edric/Hask portraits, opening cave-mouth backdrop, Three Knocks and iron seam with used states, lower water gate, three distinct starting/reward weapons plus ready iron-ore icon, journal/news SVGs. Wired existing story/equipment resources and their builders. Twelve built-in ImageGen masters/exact prompts/hashes retained; runtime overview and actual desktop/phone views: art/concepts/story-slice-v1. Handoff: docs/first-slice-art.md.
- Next: Owner reviews the new portraits and landmarks. Newly added #128 wall/ceiling/floor dressing and #129 atmosphere are the next art batch; Claude owns their placement/state integration. Existing animated hero/recruit rigs and live 3D held lights are preserved.
- Watch out: Two new NPCs are whole-face static 192px portraits, not interchangeable animation rigs. Iron sample remains a quest flag; icon is available without granting a new item. Used rubble means attended/marked, not an opened passage or guaranteed immediate rescue. Ten resource files retain exact nonvisual rules/dialogue compared with cce02b2; all12 source copies/exports,80 art checks/22 actual captures and40 story/save checks pass. Import and rendered logs clean. Headless story rules pass but its audio shutdown reports resources; real Mobile renderer is clean. Physical iPhone remains untested. Concurrent Claude #128/#129 documentation commits retained.

## 2026-10-19 – ChatGPT
- Did: #126 owner requested walls for the expanded cave. Generated six separate built-in ImageGen masters and exported a standalone128px/32-colour material library: worked cave, goblin hold, drowned masonry, fungal stone, buried city and sealed temple. Broad material identities match #125's connected families without deciding lore/floor count. Original masters/exact prompts/hashes, native/64px/repeat sheets and18 actual neutral/lantern/phone-shaped Godot views retained. Handoff: docs/descent-wall-library.md; runtime: art/textures/descent-walls-v1. Live themes and all original artwork remain unchanged.
- Next: Owner reviews six base surfaces; Claude can assign them to future theme wall/variant-wall slots. Matching floor/ceiling surfaces, damaged/plain variants, transition overlays and separate landmarks/inscriptions remain future assets. Keep seals, water level, roots and light effects independently placeable.
- Watch out: Sources copied byte-for-byte and guarded by hashes. Exports use BOX downsampling, a six-pixel wrap apron and32-colour no-dither quantization; opposite border pixels match, but this is not a proof of every geometric joint. Native/64px/4x4 and rendered views inspected. Godot4.7.2 import/render logs clean;43 checks/18 captures pass through existing LevelBuilder geometry. Existing box UV and floor/ceiling texel-scale mismatch remains; no UV/gameplay/save/theme assignment changed. Physical iPhone untested. Unrelated tools/event_prep_check.gd.uid left untouched.

## 2026-10-19 – ChatGPT
- Did: #125 brainstormed the expanded cave campaign in docs/cave-descent-and-quests.md: twelve proposed floors/six connected environment families, 48 named activities with origins, playable packages and rewards, three continuing story threads, four material families tied to camp projects, and earned route milestones. Linked it from DESIGN.md/AGENTS.md and reconciled the roadmap's former multi-site/queen-ending scope with the owner's #122/#123 direction. Validated twelve ordered floors, four distinct activities per floor, table structure and local document links. Documentation only.
- Next: Owner reviews floor count, preferred activities, relic/commander/rival lore and gathering scope. Suggested first slice: commander briefing, fallen-party recovery (#107), hidden Three Knocks package, one iron project after smith arrival, and a fortress service route. Actual quest log/package generation/queen ending changes remain under #122/#123; #119 playtest still matters.
- Watch out: All floor names, new NPC roles, materials, quests and later level ideas are proposals. Current generator is small and room events are mostly one-cell; multi-room packages need placement budgets and fallback routes. Persist quest IDs/outcomes across daily regeneration, pre-place eligible targets before same-day acceptance, and prevent repeated rewards. Existing tutorial floor 0 needs deliberate reconnection for body recovery. Commander identity, ambusher, relic and rival motives remain undecided; no gameplay or balance changed. Concurrent story/portrait commits retained.

## 2026-10-19 – ChatGPT
- Did: Addressed Claude's #124 review of v3 animation. Refined all 51 blink/talk drawings for twelve faces in frames-pixel-v4: original lip tissue/colour and beard texture around smaller shaded openings, subdued tooth hints, contracted painted lips and local lower-lip motion; curved tapered lashes/creases/native skin shading with original lower iris retained halfway through a blink. Corin's far lash ends before the side cheek, his beard stays detailed and his tooth gap remains dark. Resting portraits, v3 clean/neutral components and mattes, timing, card filtering and gameplay are unchanged. Fresh paused inspector, v3/v4 Mara comparison, native/enlarged/96px sheets, actual Godot 192/96 captures and runtime GIF retained. Handoff: docs/portrait-rig-families.md.
- Next: Owner reviews textured drawings v4 in the refreshed inspector; physical iPhone review remains. Live rebuild: refine_portrait_drawings.py --wire then build_portrait_registry.py. All four older exporters preserve v3 clean/neutral plus v4 animation; the v3 builder now protects frozen components. Style requires visual judgment, not just passing registration tests.
- Watch out: #124's recruit-round finding was a preview fallback: the nine recruit sets already declared two talk frames, using the two-shape runtime sequence. New sheets leave the unauthored third column blank and label it; unique heroes retain three distinct shapes. 658 native/source/visible-iris/mouth/profile/composition checks, 450 renderer/lifecycle, 118 rig ownership, 40 native/card capture and 37 browser checks/18 captures pass with clean engine logs. All 31 resource/export bindings validated. Earlier source artwork and Claude's review retained. Concurrent Claude story documentation excluded.

## 2026-10-19 – Claude
- Did: #122/#123 recorded the owner's new story direction in DESIGN.md (new "Story direction" section, Premise, superseded note on the multi-site campaign, note on the #44 queen objective, open decision 9) and AGENTS.md's project summary. The relic is the main goal and a plot device for now; the goblin queen becomes a side quest; the cave is the main setting, with deeper parts of it replacing later sites. Proposed flow: escape, then the knight commander questions the hero outside, his impatience mobilises more forces, major characters push the story, and dark elves arrive as rivals. Quests: visible ones from camp NPCs, hidden ones as packaged maze areas. Documentation only; no gameplay changed.
- Next: Owner decisions on #122 (relic, commander, ambush, dark elves) and #123 (quest log, missable quests, rewards). The built queen victory screen and "next site coming later" wording will need updating once the relic exists.
- Watch out: ChatGPT's uncommitted #121 portrait work (portraits data, art/portraits/*/frames-pixel-v4, tools/art) was left untouched and not included in this commit.

## 2026-10-19 – ChatGPT
- Did: #121 reopened after owner correctly identified duplicate resting eyes/lips beneath the v2 animation. Replaced the incomplete interior-mask approach with full facial components for twelve faces: clean character plates, exact neutral components and 51 blink/talk drawings (87 runtime PNGs total). Full eye/lip footprints remove outer lashes and resting corners; closed lids are connected and rounded mouths retract their corners. Original resting portraits reconstruct byte-for-byte, including Mara's underlayer. Unique/reusable families remain separate. Updated paused inspector adds a bare-face switch and visible v3 revision; before/after Mara, full held/enlarged reviews and actual Godot GIF/contact sheets retained. Handoff: docs/portrait-rig-families.md.
- Next: Owner reloads the inspector and reviews held/moving v3 drawings; physical iPhone review remains. Use build_portrait_components.py --wire then build_portrait_registry.py for future exports. All four original exporters retain complete character/neutral/animation bindings and reject changed original anatomy; archived v2 tool refuses to overwrite its immutable references.
- Watch out: The prior v2 entry/report's outside-small-mask checks did NOT prove full feature replacement; the owner found corners/lashes those masks missed. New checks: 658 pixel/source/neutral/composition/connected-lid regressions, 450 renderer/lifecycle, 118 rig ownership and 37 browser checks/18 captures pass with clean engine logs; all 31 resource/export bindings validated. Original source assets, static expressions, light/condition passes, timing, gameplay and saves are unchanged. Concurrent Claude campaign/combat/companion/starting-gear edits and queen-lab UID excluded.

## 2026-10-19 – ChatGPT
- Did: #121 owner chose precise edits to existing pixels. Authored/wired 51 native192px blink/talk drawings for all twelve animated faces, including the unique Mara/Corin/Alwen rigs and nine reusable faces. Patches start from their exact resting pixels; only fitted lid/lip masks change (25-137 pixels per frame), preserving surrounding anatomy, skin, stubble, corners and native palettes. Original v1 artwork and rejected generated candidates retained. Per-face source references/masks/recipes, new actual Godot GIF/contact sheets, before/after heroes and refreshed paused inspector recorded in docs/portrait-rig-families.md. Older exporters retain approved frames and reject changed resting sources until re-fitted.
- Next: Owner reviews repaired motion/held frames; physical iPhone testing remains. New faces need their own fitted landmarks. Eighteen static worried/exhausted sets and flat NPC images stay unchanged/unanimated; no broader portrait redesign was chosen.
- Watch out: 417 independent pixel checks prove zero changes outside the fitted masks and byte-identical resting source layers versus 3d1ee08. Only approved animation texture paths differ across 31 resources. 450 renderer/118 family/31 browser checks pass with clean logs; exporter binding compatibility checked for all 31 resources. No gameplay, timing, light/condition masks or save changes. Unrelated campaign-playtest/UID files left untouched.

## 2026-10-19 – ChatGPT
- Did: #121 owner spotted mismatched facial patches in paused frames and requested reusable/unique model separation. Added explicit rig_kind/rig_family/face_id to 30 live sets plus Mara's underlayer, a classified catalogue and art entry point: standard nine-head shared body/outfit kit versus unique Mara/Corin/Alwen. Original exporters retain metadata; existing paths and pixel bindings unchanged. Added self-contained paused inspector with frame buttons/arrows, neutral comparison, enlarged eye/mouth crops and changed-pixel overlay. Handoff: docs/portrait-rig-families.md; review: art/concepts/portrait-rigs-v1/inspector.html.
- Next: Precise visual repair remains OPEN under #121. Owner preference question pending: edit existing pixels precisely (recommended), or coordinated portrait/animation redraw. Do not describe the mismatch as fixed. The earlier #120 tests prove canvas/playback/lifecycle, not skin/anatomy continuity.
- Watch out: 118 Godot family/ownership checks, 31 browser checks/14 captures and unchanged-resource validation pass; import logs clean. Two new built-in ImageGen candidates drifted from the neutral faces and are REJECTED/unwired in art/source/portrait-frames-v2 with exact prompts. Original live facial pixels are intact. Flat NPCs/static worried/exhausted variants remain static. Unrelated active combat/encounter/save/party work left untouched.

## 2026-10-19 – ChatGPT
- Did: #112 sharpens the live camp from retained masters: 1600x900 terrain, registered 2.5x site/arrival/occupancy textures, 512px NPC portraits, original source colour/linear filtering; terrain/sites/local animated lights and #80 timings remain independent. All 32 live item resources now have direct-source 128px icons and distinctive names/descriptions; 164 explicit gameplay fields and all other non-visual resource contents are unchanged. Defined native forked-seal/currency SVGs from existing coin/signet language. Camp/Pack use quieter accessible controls and less repeated copy; Preparation uses card identity/conditions once. Updated combined physical browser study with current items, single identities and overflow paging. #120 makes speech syllabic with pauses/neutral return, holds/reopens blinks coherently, cancels hidden/replaced animations and keeps fallen portraits still; cosmetic RNG is separate. Full handoff/previews: docs/visual-refinement.md.
- Next: Owner reviews sharper camp/items and animation preview; combined Godot equipment/backpack integration remains #51/#48 and physical iPhone #66. The browser is still a fixture, not an approved starting party/inventory or real supply/time simulation.
- Watch out: Godot import, 163 item/101 arrival/40 live UI/450 portrait/129 browser checks and camp/gold/save/full opening regressions pass. 30 sets audited, 12 animated faces retain exact original 192px art/lighting; static worried/exhausted and flat NPC images remain static. Camp textures total 11.96 MiB RGBA, item textures 2.125 MiB before engine overhead. No source edits/upscaling/new raster generation or balance/save changes. Old literal-name/Use-caption tests corrected and rerun. One completed UI run had a native shutdown error; immediate identical repeat exited cleanly with no engine errors (recorded in handoff).

## 2026-10-18 – ChatGPT
- Did: #80 owner chose initial tent/fire/nurse, a visibly unloading merchant with trading closed, merchant trading on first post-tutorial expedition return, and smith after the first camp night. Implemented new-story entry/return/rest hooks, persisted unloading/due-day flags, model-level trade gates and a registered packed-wagon variant. Older established campaigns retain services. Existing starting gifts/emergency torches preserved. Fixed scaled camp button padding/width under the newly installed shared theme and hid partly obscured global controls during activities. Handoff/sources/exact built-in ImageGen request/15 live previews: docs/camp-arrivals.md.
- Next: Owner plays through the new partial camp and two transitions; physical iPhone/atmosphere review remains. More elaborate later arrivals, stock progression, threats or waiting penalties need separate decisions.
- Watch out: 101 focused checks/15 captures, Godot import and existing camp/save/gold/full opening checks pass with clean engine logs. Tutorial escape does not open trade. First rest brings smith even if taken before the first expedition; trading still waits for that return. Default/debug camp objects remain established unless begin_arrivals() is called. Original terrain/stall/scenes and 64-colour palette unchanged; one new transparent ImageGen master retained. Concurrent Claude music/title work excluded.

## 2026-10-18 – ChatGPT
- Did: #109 owner refinement combines equipment on the left and the approved physical backpack on the right in one browser view. Bag stays visible during Equipment/Status, hero switching and equip/unequip. Reserved bottom inspection row avoids covering either panel, highlights the destination slot and identifies the replaced item; explicit equip returns old gear immediately to the visible bag. Proposed portrait/loadout as the current fit; full-body paper doll remains a later option if more slots are approved. Handoff: docs/combined-equipment-and-pack.md; editable review: art/concepts/interface/pack-heroes-v4/combined-kit.html.
- Next: Owner reviews combined arrangement; live Godot integration remains #51/#48 and physical iPhone remains #66. This supersedes separate Pack/Heroes navigation in older studies, not their approved material direction.
- Watch out: 157 browser checks and 12 captures pass at desktop/two phone shapes/compact landscape, including complete equipment fit, 44px targets, no viewport overflow or details covering panels, persistent bag, replacement/hero targeting, mouse/touch/keyboard and unavailable actions. No new generated raster art; v3 shell masters/prompts reused intact. Shipping Godot screens unchanged. Inventory/health/light and example heroes remain isolated fixtures; twelve compartments are not a capacity rule and the browser does not simulate real supply effects or time.

## 2026-10-18 – ChatGPT
- Did: #109 revisits Pack/Equipment after owner chose a more physical backpack. Created two separate empty leather/canvas surfaces with built-in ImageGen, preserved original masters/exact prompts, and assembled an editable browser review using existing item art/fonts and current neutral Mara/Rogue. Image-only compartments, quantity badges, hover/touch inspection and explicit actions remain; Equipment opens by default with Status beside it and portraits switching heroes. The equipment roll shows only current Weapon/Body regions. Handoff: docs/physical-pack-and-equipment.md; review: art/concepts/interface/pack-heroes-v3/pack-heroes.html.
- Next: Owner reviews this material direction before live UI integration under #51/#48; physical iPhone review remains #66. The live Godot Pack remains unchanged.
- Watch out: 117 browser checks and 16 captures pass at desktop/two phone shapes/compact landscape; bounds, 44px targets, assets/fonts and demonstrated mouse/touch/keyboard/equip flows verified. Shell alpha retained; 768px exports are review art, not a new runtime palette standard. Twelve cells are illustrative, not a carry limit. Health/light/inventory are isolated fixtures, actions do not simulate the game's healing or clock; example companions and gear are not starting grants. Original v2 preserved. Camp production task separately completed and pushed in 0bff9e1.

## 2026-10-18 – ChatGPT
- Did: #108 now runs the approved connected camp as an empty terrain plate, six independently removable site scenes, separate recruits/recovery/contract dressing and gently animated local lantern/hearth lights. Added CampState.site_presence/set_site_present(); art, lights, labels and hit targets follow the same flags, including removal of an active service. Sources/exact nine built-in ImageGen requests, registered exports and actual animated/phone reviews preserved. Handoff: docs/layered-camp.md.
- Next: #80 must still decide arrival timing; story code can now set presence flags. Owner is revisiting Pack/Equipment, specifically a more physical backpack and revised visual style.
- Watch out: Missing presence keys default present, preserving old saves/current services; no new arrival dates or economy rules. Existing save-object serialization carries the flags. 258 focused checks/18 captures and existing camp/save/recruit/opening checks pass with clean engine logs; source/export/alpha/palette/alignment/rule-preservation checks pass. Still mode is exposed on CampScreen but adds no new settings option. Partial-camp capture is a demonstration, not the day-one story. Original v2 concept/v1 portraits retained; physical iPhone and ambience listening remain separate.

## 2026-10-18 – ChatGPT
- Did: Owner supplied a Darkest Dungeon town reference and identified that the current camp sites feel like floating buttons, with unconvincing spacing. Recorded that this is a composition problem beyond #89's small occupancy pass. Created #108 and one cohesive built-in ImageGen study: common uneven ground/paths, recruitment fire as social centre, merchant by approach, nurse on sheltered dry shelf, private tent in foreground, smith in a stony work area, cave reached through the actual rear rock face. Preserved original/exact prompt and 640px/64-colour + 1280px previews; handoff: docs/camp-composition-v2.md.
- Next: Develop production terrain/site/foreground/occupancy/light layers from the direction, then integrate and check the six targets and live states under #108. New arrangement may move the old anchors; retain service IDs/behaviour/availability and phone readability. Owner can review the composition study in this chat.
- Watch out: Concept only; live camp art/layout/controls remain unchanged. Painted figures/lighting in the study communicate atmosphere and must be separated before runtime integration. Keep real recruit count, arrival gating, nurse recovery cot and contract notice. Source/canvas/palette/2x/hash checks and visual review performed, not Godot/input/physical-iPhone validation. User's third-party reference was used only for spatial relationships and is not committed. No new buildings/services, inventory, arrival schedule or economy decisions.

## 2026-10-18 – ChatGPT
- Did: #46 used props for old workings, empty idol niche, disturbed pool, used dry alcove/cold camp, cut tripwire and collapsed hollow floor. Added dedicated closed/open-sprung iron strongbox and up/down stone stair artwork for stone/fortress themes. Eight event resources now use stateful siblings at unchanged original transforms/pivots; original textures preserved. Main reveals resolved traps even without Keen eyes, including immediately after triggering; unresolved traps still require that trait. Existing closed/empty state and map.triggered handle save/revisit persistence. Full handoff and overview: docs/room-prop-states.md; DESIGN.md's stale placeholder notes corrected.
- Next: Owner playtest in a real run/physical iPhone. #46's requested visual gaps are delivered; #96 still needs accepted live sound and later-site merchant portraits. Cave roots/pit and opening daylight remain unchanged.
- Watch out: Godot 4.7.2 import, 250 focused checks and 44 desktop/phone captures pass; existing fortress and full opening playthrough also pass with clean logs. Tests cover actual Main completion/Leave, hidden/spent traps, rebuilds, existing save serialization, unchanged inherited prop transforms and repeatable stairs. Ten built-in ImageGen masters/exact prompts preserved under art/source/room-states-v1; eleven native 128px exports/hash report, dark/light native/48px reviews and actual captures preserved. All eight event choices/outcomes and original prop PNGs verified unchanged. Down stairs include a theme-floor mesh and use lower front-facing art; pool/pit retain floor planes. No new trap damage, collision, rewards or save fields.

## 2026-10-18 – ChatGPT
- Did: Owner reviewed #50 as much improved and requested no legend, self-explanatory symbols, the same chest with a red X once searched, and looser lines suggesting drawing on the move. Removed legend; replaced six native map glyphs (SVG sources/generator and 32px PNGs), enlarged marks, preserved chest silhouette at full strength beneath the red cross, and removed its redundant searched caption. Added stable bowed strokes, shared jittered corners and faint charcoal retracing without changing route/discovery rules. Updated docs/hand-drawn-map-design.md; new normal/Larger desktop/phone previews in art/concepts/map/refinement-v2.
- Next: #50's owner review and requested refinement are complete; physical iPhone playtest remains. #96 still needs accepted live sound and later-site merchant progression; #89 atmosphere listening remains separate.
- Watch out: Godot 4.7.2 import and 48 focused checks pass with clean logs and 15 captures: red ink/chest identity, bounded joined stable curves, hidden-layout isolation, legend removal, safe Close control and touch/key/corner-map actions. Symbol overview is an explicitly revealed review fixture; generated floor captured separately. Existing triggered state drives the searched mark; leaving an unresolved event keeps it available. No generated raster masters or unrelated camp/combat/hero changes in this refinement.

## 2026-10-18 – ChatGPT
- Did: Campaign art for #99/#103/#105/#96/#50/#89: queen and rage phase, archer/guard plus great rat/webspinner/drummer; fortress materials, gate/doors/props/throne/victory; registered neutral Corin/Alwen portrait sets with blink/talk/conditions/separate light masks; broken starting-weapon icons and 12 feedback glyphs. Connected held lights/opening daylight, authored the parchment map renderer and fixed hero-choice scrolling/safe areas. Owner found camp empty: added recruit-count-driven seated silhouettes, meal, drying clothes and separate local fire warmth. Full paths, sources/exact prompts and previews: docs/campaign-art-pass.md; camp rationale: docs/camp-dressing-review.md.
- Next: Owner reviews #50 map preview; physical iPhone playtest and atmosphere listening. #99 fortress sounds and #96/#54 live sound replacements remain; later merchant progression awaits a second site. Visual portions of #89 are complete, but listening/additional player feedback are not.
- Watch out: 308 art/map checks and 58 captures pass; existing fortress/hero/visual/camp/opening checks pass with clean error logs. Visual test now fixes goblin intent to a normal swing, avoiding an unattended random coin prompt, and settles its fight before exit. Source/export hashes, document links and unchanged hero/enemy/gear gameplay values verified. Built-in ImageGen's 23 masters and exact prompts, two ORA portrait masters and original SVGs preserved. Camp still plays cave placeholder ambience; no listening-quality claim. Claude separated our shared main.gd hooks back out in eee5d51; this art commit owns those hooks and preserves his #100/#64 changes.

## 2026-10-18 – ChatGPT
- Did: Owner approved the usefulness of the first sound samples but asked for a darker, grittier, more serious tone, particularly a less cartoonish club impact. Added audio/samples-v2-dark with all six revised synth effects, the full 15.18s reel and a 3.55s club A/B (v1 then v2, whole-clip RMS matched). Club/shield now emphasize irregular dense contact and material friction over pitched ringing; coins are damped, chest raspier and fire less airy. Source/seeds/levels/hashes/timings in tools/audio/generate_sfx_dark.py and the new README/manifest.
- Next: Owner listens to the darker direction; refine selected timbres and make variations before live integration under #96/#54. Treat physical weight, worn materials and restrained resonance as the requested sound direction.
- Watch out: Eight WAVs pass Godot 4.7.2 lossless mono PCM16/44.1kHz/duration/no-loop checks with clean logs. Deterministic rebuild, exact reel segments, zero endpoints, no clipping and preserved v1 hashes verified. Comparison attenuates v2 by 3.781dB to equal whole-clip RMS; this is not a perceptual loudness calibration. Original set and live audio remain unchanged; subjective quality and phone listening still need the owner's ear. Claude's stats/armour work excluded.

## 2026-10-18 – Claude
- Did: #47/#93 from ChatGPT's research: four attributes driving health/accuracy/speed/damage/strain, levels 1-4 with talents and an attribute point chosen in the tent, XP per threat with per-floor campaign limits and gate/queen awards, recruits a level behind with catch-up, body armour (padded coat, leather jerkin), and the great rat, webspinner and goblin drummer.
- Next: owner playtest of a full run; art for the new monsters and the padded coat icon; later research stages (bat, beetle, venom spider, brute, trapper, mini-bosses).
- Watch out: Companions made in code (tests) keep fixed numbers unless `uses_stats` is set. New heroes need stats + aim_base/speed_base/hp_bonus. Old saves load with level 1 and default stats.

## 2026-10-18 – ChatGPT
- Did: Owner requested sound samples. Added six original procedural auditions for #96/#54 in audio/samples-v1: heartbeat, club impact, wooden shield block, coins settling in leather, chest opening and torch ignition/crackle. audition.wav is a 15.18s reel in that order; README has timings and individual files. NumPy source, seeds, format/level/hash manifest preserved in tools/audio/generate_sfx_samples.py; no recordings, external assets or AI audio service used.
- Next: Owner listens and selects timbres to refine; then make variations and decide live replacements. Sound completion boxes remain unticked. Camp ambience/music and recorded foley in #54 remain separate.
- Watch out: Samples only; no live audio references, buses, playback levels or existing placeholders changed. Seven WAVs pass Godot 4.7.2 lossless PCM16/mono/44.1kHz/duration/no-loop checks; rebuild hashes and exact reel segments verified, no clipping and zero endpoints. These are technical checks, not a listening-quality sign-off or a physical-phone audition. The coin pouch is not the timed coin-flip sound; torch demo is not a burning loop/burnout. Concurrent stats/armour/gameplay changes excluded.

## 2026-10-18 – ChatGPT
- Did: #96 visual pass: thin starved rat/pale small spider idle/attack/hurt; 8 party conditions and all 15 current intent glyphs wired to UI; registered contract/cot variants following real camp state; nine room-event prop references with searched pack/cairn states; authored crown/skull coin faces wired to the existing flip. Added held-lantern states/animation, opening daylight scene, 3 leather icons with shield/coat catalogue, rough blank map paper and 11 map markers. Original ImageGen masters/all 18 exact requests and editable SVGs preserved; exports, catalogues, phone/native review sheets and 50 Godot captures in art/concepts/backlog96-v1. Full handoff: docs/backlog96-art.md.
- Next: Claude can place the paired held torch/lantern in the navigation HUD and the daylight scene only at the opening exit; implement the map renderer in #50 and armour definitions/rules in #93. #96 still needs real sound (#54) and later merchant portraits once a second site exists; #99 fortress art is separate.
- Watch out: Godot 4.7.2 import, 185 art/state/renderer checks and existing opening/camp/coin checks pass with clean error logs. Phone safe-area and Larger UI captures reviewed; physical iPhone untested. Trap visibility follows the current #95 keen_eyes rule; this pass changes art references/presentation only. Main does not yet instantiate held lantern/daylight; those captures are placement previews. Concurrent starting-hero/research work and unrelated UIDs excluded.

## 2026-10-18 – Claude
- Did: #95 starting hero choice. Hero screen on New game (scripts/hero_select.gd), Corin and Sister Alwen (data, dialogue libraries, broken starting weapons, placeholder recruit faces), Mara as rogue; traits keen_eyes / grudge / field_medic; opening adapts (half health, pronouns, the hero's own broken weapon). tools/hero_check.gd; opening_playthrough.gd takes a hero (5th arg).
- Next: #97 research is in (owner): read it and settle stats/XP/monsters; #103 portraits.
- Watch out: `Depths.exe -- --begin` starts as Mara directly. Companion.pronouns is used for hint text; new heroes need it.

## 2026-10-18 – ChatGPT
- Did: #97 researched stats/monsters/XP against current code and eight original developer/rules sources. Added docs/stats-monsters-xp-research.md: five-attribute derivation, role/trait mapping, 18-entry staged catalogue with numbers/intents/drops/threat budgets, levels 1–4, repeat-learning limits, catch-up/wipe rules, armour candidates and owner decisions. Added tools/stats_research_probe.gd and raw JSON for 36,000 controlled live-combat trials; linked the report from DESIGN.md and marked the prior economy paper historical. Checked research arithmetic, local links, tables, Godot script parsing and simulation completion.
- Next: Owner chooses the attribute/growth model, repeat-XP limit, replacement policy, armour scope and monster subset. Claude can then implement under #47/#93/#48; #101 remains an idea, not approved by the report.
- Watch out: No shipping gameplay or enemy/gear resources changed. Candidate trials model numeric proxies, not new talents/Resolve/Wits/monster behaviours; armour trials omit speed costs. Fresh level-3 candidate queen wins 99.7%, but worn (75% HP, 35 strain) wins 70.2%. Measurements pin c987f29's pre-#95 Guide profile; the newly decided rogue/Corin/healer choices and their in-progress implementations need separate validation. Current weapon replacement can erase fallback damage traits; address deliberately in an approved stat migration. Concurrent gameplay/art work and unrelated UIDs were excluded.

## 2026-10-18 – Claude
- Did: unconscious main heroes (#83), the secured route to floor 2 (#79: after two floor-2 trips, 40g), visible room contents with ambushing enemies (#46), Settings (#52: volumes on Music/Effects buses, fullscreen, screen flashes, text size; title, Pack, camp).
- Next: decisions on #95 (choose a starting hero), #93 armour after #97 research; ChatGPT art #96/#99.
- Watch out: Text size scales the whole UI via content_scale_factor; check phone layouts at "Larger". Route price is a guess. Room props for idol/pool/rest/workings are placeholders.

## 2026-10-18 – ChatGPT
- Did: #102 explores the owner's bald male Brawler: thick neck/shoulders, battered nose, uneven features, stubble, missing front tooth and a relaxed confident grin; plain quilted starter clothing and neutral ambient material shading. Built-in ImageGen master/exact prompt are preserved in art/source/brawler-concept-v1. Transparent 192px/96px exports, enlarged portrait and dark/light comparisons are in art/concepts/portraits/brawler-concept-v1; canvas/alpha/48-colour/margin checks pass and both native sizes were visually reviewed.
- Next: Owner reviews the face and temperament. If selected, author a resting expression, registered components/blink/talk/conditions and coordinated outfit light masks before adding it to the live roster.
- Watch out: Static concept only; no existing portraits or live resources replaced, and no class/trait/fear/equipment/lore decisions implied. Claude's concurrent game changes are untouched. No runtime scripts changed, so checks were limited to the artwork/export contract.

## 2026-10-18 – Claude
- Did: #44 goblin fortress and queen with placeholder art: four floors (floor 3 outskirts signs and stakes, floor 4 fortress theme), the barred gate (guards' fight, stays broken across days), the queen's hall (warning, no retreat), goblin archer/guard/queen (summons, shield wall, rage, coin-flip cleaver), victory screen, 50g bounty, contracts stop, camp rumours. Tuned by simulation.
- Next: ChatGPT's #99 art (queen, archer, guard, fortress textures, gate) and #97 research; owner playtest of the full cave.
- Watch out: New enemies are tinted/scaled goblins until #99. The fortress hall is the farthest big room; areas only reachable through it stay shut until the gate breaks.

## 2026-10-18 – ChatGPT
- Did: #92 exports sixteen consistent 64px starter/copper-ore/lantern icons, wires seven live resources, and adds a 20px coin glyph. All 28 live item/gear icons reviewed at 64px/40px. #36 reauthors neutral Mara base/tunic, five registered blink/talk patches, four conditions and paired outfit light masks; original art preserved. PortraitSet/View now support independent neutral/warm/dim light without illuminating backgrounds/UI; all 27 recruit expression resources expose their existing masks through the same fields. #98 gives camp stock/sales actual thumbnails and visible affordability reasons, keyboard focus for Pack/chest, and a shared condition/inventory scroll so full-party details do not hide phone inventory. Full guide: docs/playable-art-pass.md; sources/exact built-in ImageGen prompts and editable Mara ORA preserved.
- Next: Owner can review the desktop/phone captures in art/concepts/inventory-64-v1 and mara-neutral-v1. Continue the unticked #96 backlog; held lantern/status/intent icons, camp variants, leather equipment and sound remain. Portrait illumination is explicit presentation, not automatically tied to fuel. Physical iPhone still needs testing.
- Watch out: Import, asset checks, 222 input/portrait checks, recruit kit 424 + roster 2,413 checks, camp 28, gold 24 and opening escape 30 checks pass. Combined review shutdown retains the unchanged SaveGame static script, independently reproduced with minimal Main/save cleanup and tracked as #100; standalone camp/gold/opening finish cleanly. No saving/gameplay/stat/price changes. Claude's concurrent commits and unrelated untracked script UIDs were preserved.

## 2026-10-18 – Claude
- Did: #77 coin flip: overlay with drawn coin and placeholder sound, a rare rigged strongbox event (floors 2+), goblins' rare killing blow decided by the coin (defending +20%), and the Lucky recruit strength (+10%).
- Next: decisions on #44 (goblin fortress), #83 (what unconscious means); ChatGPT's #97 research.
- Watch out: Coin art and sound are wanted (#96). The killing blow ignores a defender's guard on tails by design.

## 2026-10-18 – Claude
- Did: Owner's batch. Camp clarity (#85/#87/#88), stash-proof charity torches (#86), closed #43, full-party balance with size-aware groups (#49, tools/balance_sim.gd), any hero equips gear with before/after numbers (#67), front/back rows (#72), saving (#45: autosave on floors/camp/camp changes/close/pause, Save & exit in Pack and camp, Continue on the title; opening restarts on Continue). Research brief for ChatGPT on stats/monsters/XP (#97).
- Next: #97 research, #44 goblin fortress objective, #83 unconscious main heroes.
- Watch out: Anything new that must survive a reload needs adding to main.gd _save_now()/_restore(). Fights resumed after loading restart the enemies at full health.

## 2026-10-18 – Claude
- Did: Recruits now get ChatGPT's animated faces (#82, recruit-roster-v1 catalog, three per role, no duplicates among the fire, party and anyone at camp; silhouettes only if a role runs out). Fixed exports: export_presets.cfg now includes *.json, so the camp layout and the face catalog ship in Depths.exe (every exe since the camp was added lacked them).
- Next: rest of the owner's batch (camp clarity, #86, #43, #49, #67, #72).
- Watch out: Any new runtime JSON is exported via the *.json include filter; other non-resource files would need adding too.

## 2026-10-18 – Claude
- Did: Hooked up ChatGPT's treasure art (#90, #91): 14 new treasure items plus icons for the brooch (was "silver trinket") and coin purse; RoomEvents.TREASURE picks valuables by depth for EventOutcome.treasure; pack/stash/goblin stash/old workings use it. The opening's chest uses art/props/tutorial-chest-v1 (closed/empty).
- Next: Icons still missing for copper ore and the smith's four new weapons (#92). The coin-pile world scenes and chest.tscn wait for visible room contents (#46).
- Watch out: Values are my proposal (5-18g, rising with depth); tune by playtest.

## 2026-10-18 – ChatGPT
- Did: #91 adds the eight selected valuables: gold nuggets, silver ingot, pearl necklace, silver locket, military medal, small reliquary, fine cloth and sealed spice pouch. art/items/treasure-extra-v1 has centred 64px icons; art/props/treasure-extra-v1 has matching 128px illustrations with (64,120) contact. Its catalog.json combines all 22 treasure visual IDs, preserving the original fourteen entries/paths. docs/treasure-extra-art.md maps files/scope and links eight preserved built-in generated masters/exact prompts. Same alpha/nearest/32-colour export contract as #90; sixteen new textures total 640 KiB uncompressed RGBA. Godot 4.7.2 import and 131 checks pass with four desktop/phone dark/light renders at 64px/40px, visually reviewed.
- Next: Claude can use catalog icon paths for actual treasure definitions, using SupplyItem's TREASURE/price model and values from game data. New_ids identifies just this expansion; the combined catalog is art/items/treasure-extra-v1/catalog.json. Original #90 catalog and world props remain available. #92's remaining treasure/weapon icon integration is separate from this eight-item art request.
- Watch out: No prices, effects, loot grants, item definitions or live economy/merchant code changed; Claude's completed bbd21ce work was preserved. Medal/reliquary motifs establish no named faction, quest or magic. Locket is closed; fine cloth/spices do not add crafting/food rules. No world scale/pickup scene is assigned to these eight illustrations; use centred 64px icons for UI. Physical iPhone and actual loot assignment remain integration checks.

## 2026-10-18 – Claude
- Did: #42 gold per the owner's decisions. Prices on items/gear; treasure items (copper ore, silver trinket, old coin purse); coins in chest/rest events plus a new "Old workings" event; goblin purses; daily contracts paid at camp; merchant buy/sell and the 40g lantern; smith sells four new weapons plus the iron sword (now 3-5); stash gold; charity torches when broke and dark. The free daily top-up is gone (the free kit after the opening stays). Gold shows in the Pack, the camp and the results.
- Next: ChatGPT: icons for the treasure and new weapons (#92). Armour/shield rules before the smith sells them. Playtest the economy.
- Watch out: Gear can only be equipped by the lead hero in the Pack (recruits fight with their own stats). Iron sword buff (2-4 -> 3-5) also affects the opening; its play-through still passes.

## 2026-10-18 – ChatGPT
- Did: #90 treasure art supplies 14 transparent 64px icons: loose gold/heap, leather purse/cloth sack, three chest states, gold signet ring, amber pendant, silver brooch, garnet, emerald, amethyst and dented silver goblet. Twelve new 128px illustrations and four lit floor-centre pickup scenes live in art/props/treasure-v1. chest.tscn reuses the existing chest script and exact closed/empty textures, adding a registered open treasure drawing. art/items/treasure-v1/catalog.json maps every icon/illustration and available world scene/state; docs/treasure-art.md is the handoff. Preserved twelve built-in generated originals/exact prompts/reference hashes. Native palettes cap at 32 colours (48 for the treasure chest, with gold/red/green reserved). Export/import, hashes and 213 Godot checks pass; 20 desktop/phone inventory/cave captures reviewed, including 40px icons and dim light.
- Next: Claude can assign the catalog's icon paths to #42's actual currency/treasure definitions and room/goblin rewards. Choose the actual amount/value from game data, not the number of coins drawn. Four pickup scenes are ready for #46; chest set_state(closed/open/empty) uses open for treasure remaining. These are visuals, with no collision/collection logic. Recorded gold decisions in 4a861ca and all existing item/tutorial assets remain intact.
- Watch out: No prices, treasure values, drop quantities, stats, starting gold, item definitions or live currency/trading code changed. Jewelry art does not create wearable gear; chest icons do not imply carryable chests. Closed/empty texture paths intentionally point to tutorial-chest-v1. World illustrations keep 128px canvases and pivot (64,120); use centred 64px icons only for UI. Scenes use existing illumination and add no free light. Physical iPhone and actual loot/merchant integration remain implementation checks. New textures total 992 KiB uncompressed RGBA before overhead.

## 2026-10-17 – ChatGPT
- Did: #82 recruit artwork expands #84's shared body/jerkin to nine faces: three Warden, Scout and Brawler each, including seven new heads with mixed ages/genders/looks. art/portraits/recruit-roster-v1/catalog.json maps all nine (old two paths preserved) to flat fallbacks, neutral animated PortraitSets, static worried/exhausted expressions and separate upper-left light masks; every set has blood/dirt/bandage/pallor. All runtime layers stay 192px with origin (0,0). Preserved 28 built-in generated masters/atlases, exact prompts, 14 reference boards and seven editable 19-layer ORA stacks. Corrected generated head enlargement in four animation atlases by measured uniform registration before fixed-region extraction. Godot import and 2,413 checks pass with 24 desktop/phone captures; original kit regression also passes all 424 checks/24 captures. docs/recruit-roster.md and preview.tscn provide mapping and review.
- Next: Claude can replace #41's role silhouettes by choosing one catalog entry per recruit once, assigning hero.portrait and hero.portrait_set, and retaining its visual ID. Use explicit catalog paths: the two original resources remain in data/portraits/recruits-v1, seven new ones are in data/portraits/recruit-roster-v1. Existing PortraitView animates neutral sets without code changes. Optional lit_portrait_view.configure(id, emotion, catalog_entry) enables authored light presets for any roster entry; original two-argument kit calls still work.
- Watch out: Gameplay, recruit assignment, names/stats and Mara resources were not changed; Claude's completed #41 remains intact. Worried/exhausted expressions are static (empty blink/talk arrays). All nine share one validated clothed bust/socket, not the six proposed body families; other outfits/hair need fitting. Old Brawler scars are part of the base face, not injury rules. Authored masks support the supplied upper-left light/outfit only, not arbitrary physical relighting or automatic torch/fuel hookup. Mara migration #36 and physical iPhone verification remain separate.

## 2026-10-17 – Claude
- Did: #41 recruitment. Warden/Scout/Brawler recruits with one strength and one weakness (scripts/recruits.gd), three at the fire with one replaced each day, free hire, dismiss (not Mara), role silhouettes until #82. Heroes recovering with the nurse stay at camp and rejoin; a wipe now continues at camp (fallen and everything carried lost, stash/day/anyone at camp kept). Owner direction: torches first, lantern later as an upgrade: no camp lantern, starting/merchant supplies are 4 torches, one is lit at the cave mouth. Fixed portrait talk/blink tweens touching freed layers when party slots shift.
- Next: #42 gold (the lantern becomes something to buy); #82 portraits from ChatGPT.
- Watch out: Whether Mara can die in a wipe is still open (treated like anyone for now). Oil flasks are useless without a lantern; they're no longer handed out. Installed Pillow for the owner's Python (needed for art tools).

## 2026-10-17 – ChatGPT
- Did: #84 supplies the first reusable recruit portrait kit: distinct Warden/Scout heads on the same shared linen body/socket and padded jerkin; all layers 192px. data/portraits/recruits-v1 contains neutral animated and static worried/exhausted PortraitSets, each with blood/dirt/bandage/pallor. Optional lit_portrait_view.gd applies separate upper-left shadow/highlight masks above character/conditions for neutral/warm/dim review, without modifying existing PortraitView. catalog.json and docs/recruit-portrait-kit.md provide flat/animated mapping. Nine generated masters, exact prompts, registration boards, two editable ORA stacks, animation/condition boards and hashes preserved. Export/import and all 424 Godot checks pass with 24 desktop/phone captures and 192px/96px views.
- Next: Claude can assign the catalog's portrait_set plus flat fallback to Warden/Scout candidates during #41, retaining a stable art ID per recruit. Neutral resources animate in the current PortraitView; use the optional adapter only where separate authored light presets are desired. Expand toward #82's full roster after reviewing this shared-template proof.
- Watch out: Two faces only; #82 (three per role), Brawler and #36 Mara migration remain open. Worried/exhausted are deliberately static, with empty blink/talk arrays; no neutral animation should overwrite their emotion. All canvases/origins stay fixed. Light masks are validated only for the supplied head/outfit and upper-left direction; raw mirrored-right studies are source only. No names/stats, fears, live recruit wiring or recruitment rules changed. Physical iPhone remains untested. Claude's ongoing recruit/party/camp/code changes and silhouettes were left untouched.

## 2026-10-17 – Claude
- Did: #40 first campsite. CampState (day counter; rest = full health/strain, +1 day, cave re-seeded; nurse treats injuries -> hero out for Injury.recovery_days (deep wound 2, limp 1), optional; merchant tops the pack up to starting supplies once a day, free; tent stash) and CampScreen using ChatGPT's cave-camp-v1 clearing, site scenes, NPC portraits and layout.json. Flow: results -> camp -> cave path -> preparation -> floor 1. Removed the automatic camp heal. tools/camp_check.gd covers every place at desktop/phone sizes; opening play-through now passes through the camp.
- Next: Owner playtest of the camp; recruitment at the fire (#41); gold and the merchant/smith (#42).
- Watch out: Wipes still reload the game, so the stash only matters once #41/#45 exist. The smith shows stock only. When recruits exist, recovering heroes must stay at camp while others go (CampState.available()); the cave path only checks that someone is fit.

## 2026-10-17 – ChatGPT
- Did: #78 supplies the cave campsite art: 640x360 empty clearing, six separate 256x192 destination layers/ground-origin 2D scenes and 192px merchant/apprentice/nurse portraits in art/camp/cave-camp-v1. docs/campsite-art.md maps stable IDs, sources, contacts, neutral-lighting scope and integration. Preserved ten generated masters/exact prompts, palettes/hashes and native boards. Export/import checks and all 217 Godot checks pass, with 15 captures at desktop/two phone shapes. Fire reuses #63's flame resource; hidden/reduced-motion presentation is supported. Recorded the owner's disrupted royal deployment story while keeping its cause unresolved.
- Next: Claude's #40 can map each independent layer to its six existing camp anchors and use the portraits in service views. Follow current DESIGN.md #40 decisions for rest/day/treatment/services. Gate site art and its input together under the real camp availability model when #79/#80 is implemented.
- Watch out: Art/isolated review only; no live camp, stock, gold, service or arrival-day logic changed. The review shows all six areas and opens art-only views. NPCs are static neutral character plates, not layered blink/talk rigs or complete directional-lighting sets. Blue/ochre crown cloth and apprentice/nurse appearances are visual proposals; names/final heraldry are open. Physical iPhone remains untested. Claude's current campsite decisions and other work were preserved.

## 2026-10-17 – Claude
- Did: #65 measured the stair trick (same healing for 3 time instead of 21) and, per the owner's choice, made changing floors spend the time remaining on pending effects before finishing them (PartyState.remaining_effect_time()). Stairs now take 22 time against 21 for resting; resting still eases strain.
- Next: Milestone 3 is clear; milestone 4 starts with the campsite (#40).
- Watch out: The waiting happens on the first floor change after drinking; the arrival message mentions it.

## 2026-10-17 – ChatGPT
- Did: #75 supplies abandoned pack / searched pack, pale idol, still pool and cold campsite art. Five transparent 128px exports and reusable scenes are in art/props/cave-room-props-v1; full event/resource mapping and placement/state contract are in docs/cave-room-prop-art.md. Exact built-in image_gen prompts, source masters, palette/registration/hashes, dark/light boards and 20 normal/dim cave captures are preserved. Export checks and all 85 Godot 4.7.2 checks pass at desktop/landscape-phone sizes.
- Next: #46 should choose props by actual event resource identity and wire the pack's set_searched(bool) to a resolved search. Put the small idol on a niche support surface; keep the pool horizontal on the existing floor. Runtime scenes are ready; live placement remains separate.
- Watch out: Cold camp emits no light and is distinct from a lit/recruitment campsite. Pool is opaque water, not a descent pit. No loot, healing, time, collision or event mechanics changed; inspecting/leaving/prodding alone must not mark a pack searched. Source/review folders are excluded from runtime import. Physical iPhone and live placement/visibility still need integration checks. Claude's latest combat commit and notes were preserved.

## 2026-10-17 – Claude
- Did: #60 decisions recorded (DESIGN.md; follow-ups #72 rows, #73 decide before a fight, #74 light as a weapon) and the first combat pass: enemy intentions (action, not target) shown on each enemy's tag; goblin heavy blow (x2, fully blocked by Defend, never twice running); rats show "darting back" before fleeing; spiders may re-web. Retuned rat/spider/goblin to about 2/3/4-5 rounds for lone Mara.
- Next: Owner playtest of fight feel; rows (#72) once recruits (#41) exist.
- Watch out: Intents are planned at fight start; code that changes a foe afterwards (as the opening does for its spider) must call CombatState.plan(foe). Scratch tactics test updated for intents (not in repo).

## 2026-10-17 – ChatGPT
- Did: #70 supplies the requested opening art set: transparent 64px broken knife and damaged padded-armour icons, plus three registered 128px wooden chest states (closed / open with supplies / empty). The knife Equipment resource now uses its broken icon without stat changes. art/props/tutorial-chest-v1 includes state-selectable Godot scenes; docs/opening-tutorial-art.md has the full handoff. Generated masters/exact prompts, native/enlarged comparisons, shared chest palette/registration/hashes and 12 normal/dim cave captures are preserved. All five exports/imports and 51 Godot checks pass on desktop/landscape-phone shapes.
- Next: Replace Main._add_chest's placeholder using scene.tscn/set_state through the visible-contents work. Its existing opened=true means emptied, so select empty; use open explicitly for supplies remaining. Armour has no actual equipment definition yet and stays an art asset. Owner also requested abandoned packs, idol, pool and cold campsite remains as the next prop set.
- Watch out: Three static chest drawings, not a lid-opening animation; shared floor pivot (64,120), one scale and 32-colour maximum. No collider, light, loot or armour mechanics added. Open artwork illustrates the existing draught/dressing rewards rather than exact quantities. Source reference items unchanged; only the broken knife's icon path changes in existing game data. Physical iPhone/actual chest placement remain integration checks. Claude's #69/#71/combat work and its notes were preserved.

## 2026-10-17 – Claude
- Did: #71 bleeding feedback. Each bleed tick: red edge vignette flash (stronger at low health, strongest early on the first) plus a generated heartbeat (tools/make_placeholder_audio.py, heartbeat.wav), more and faster beats as health drops. Below half health while bleeding the edges stay dark between ticks; clears when bleeding stops. Main.screen_flashes turns the flash off (for #52). Play-through checks the ticks, the darkening and that it clears.
- Next: #60 combat design discussion.
- Watch out: The vignette sits under the HUD, so translucent buttons pick up a red tint during a flash. Regenerating placeholder audio leaves the older files byte-identical.

## 2026-10-17 – Claude
- Did: #69 opening polish from the owner's second playtest. Slower wake with lingering blinks; Mara starts 10/20, bleeding (card icon), empty-handed, only her card shown. Bodies/fire/chest are solid (walk into them). Hints are centred cards (act / pack-gated pause / ok pause). The opening maze has a first stretch closed by a second web; fights start after it. A chest after fight 1 (a niche cut beside her if possible, else the nearest dead end ahead; placeholder box) opens a new drag / tap / take-all chest window with a restorative draught + dressing, then a draught card. The torch doesn't burn down in the opening; she trips after fight 2 and relights the spare. The spider's blows glance (no health shown); the throw is taught after a swing and forced at 4 health. Daylight walls off side passages. Many new Mara lines. Camp restocks starting supplies.
- Next: ChatGPT: broken knife icon, broken armour, chest art (see #69). Owner playtest of the rebuilt exe.
- Watch out: The chest window is only used by the opening's chest so far; floor chests still use event choices. The opening no longer gives starting supplies until camp. Old scratch opening tests (step-based fights, burn-out) no longer apply; tools/opening_playthrough.gd is the scripted play-through (args: tag, screenshot dir, seed, optional "force").

## 2026-10-17 – ChatGPT
- Did: #68 generated rough wood/soot-darkened cloth torch art. art/items/pack-64-v1/torch.png is a transparent 64px icon connected to data/items/torch.tres; Pack supply rows now draw their existing optional icons in 40px slots (matching gear), so the torch and earlier supplies appear. art/props/torch-v1 supplies a neutral 128x256 body and reusable Node2D held.tscn with steady/dim/unlit states, sharing the campfire's six-frame/8fps flame resource unchanged. Master/exact prompt, export checks, GIF and desktop/phone cave/Pack captures are preserved in art/source/torch-v1 and art/concepts/torch-v1.
- Next: Claude can instance held.tscn and feed apply_supplies on Supplies.changed through #51/#59. Pack icon integration is live; held-art placement is a review example only, not added to Main/Party. README gives exact paths, canvas/root and source/fallback contracts. Keep world lighting with the existing party light.
- Watch out: No burn time, stock, throw/flee or movement changes. The real model drives dimming and removes held art after burnout/throw/fallback; animation itself consumes no resources. New body/icon textures total 144 KiB uncompressed, plus the shared existing flame texture. Asset checks/import pass; Godot model/UI/capture checks cover two viewport shapes. Phone means a Windows landscape preview, not a physical device test. Pack remains the current labelled-row implementation; the image-slot redesign is separate. Sample screenshot inventory is not a starting grant.

## 2026-10-17 – ChatGPT
- Did: #63 generated a simple maze campfire: neutral stone/log base plus six registered flame frames at 128px, 8 fps (0.75s loop), separate lit/unshaded layers, warm light pulse and a camera-facing Godot scene in art/features/campfire-v1. Sources/exact prompts are in art/source/campfire-v1; GIFs, frame sheet and cave/opening captures are in art/concepts/campfire-v1. Export checks pass; Godot imports cleanly, 8 scene/autoplay checks and 8 live-opening checks pass; 17 renderer captures at desktop/landscape-phone sizes include angled/distant/four-direction views and every flame frame. Corrected the initially dark base by rotating the complete prop and its slightly offset light together.
- Next: The scene is ready and already picked up by Claude's f7c522a Main.fire_scene_path hook in the opening room; no Main edits were needed. Additional maze locations/room-state integration stay with #46, and camp services with #40/#41/#43. README explains the floor pivot, animation, cold-firepit state and rebuild/check steps.
- Watch out: Visual-only asset; no recovery, rest, fuel or checkpoint mechanics added. Base uses 20 colours, all flames share 10; transparent nearest-filtered textures total 448 KiB uncompressed before engine overhead. Shadow-free light may spill through nearby walls, and the opening has Claude's separate room-fill light. Physical iPhone/multiple-light performance remains untested. Cave GIF holds light energy steady to show frame registration; the live scene pulses gently. Existing game scripts/events and Claude's concurrent work were preserved.

## 2026-10-17 – Claude
- Did: #58 + #59 torch tutorial, per the owner's flow on the issues. Equipment resource + data/gear (broken knife, iron sword); Companion.weapon drives attack; Pack has a Gear section with Equip/Drop and a light section for lantern/torch/none. Supplies.Source (lantern/torch/none), torch burn (50 time), light_torch/lose_torch; torch supply item; Throw torch in combat (target flees). Opening: no lantern, fire placeholder (emissive embers + flickering light), searchable bodies (data/events/opening_body_*.tres, min_depth 99 so never random), too-dark gate (Party.step_check/refused), state-driven tutorial hints (search -> equip -> drop -> light), burn-out hint, fight-3 spider bites first (no web) then throw hint, panic when the last light is gone, daylight 10 steps after the last fight. Camp gives a full lantern. New Mara lines (too_dark, search_body, torch_lit, torch_out, throw_torch). Clean dressing got ChatGPT's icon.
- Next: #60 combat discussion; campsite (#40).
- Watch out: Torch art is missing (no icon; the held torch uses the lantern light). The fire uses ChatGPT's art/features/campfire-v1/scene.tscn when present (it was uncommitted when I committed), placed in the room's far corner with a fill light mid-room; otherwise placeholder embers. Fixed-attack tests must clear Companion.weapon now.

## 2026-10-17 – ChatGPT
- Did: #62 simplified standard exploration navigation around the accepted Pack/hero study: backpack icon immediately right of portraits, Settings gear near the map, and one source-aware lantern/torch readout. Lantern shows reservoir/oil; torch shows remaining life/flame; band/percentage stays legible while only the cave darkens. Interactive source/review, six Lucide SVG exports with ISC notice, reused-art/font manifest and normal/low/empty captures are in art/concepts/interface/navigation-v2; guide is docs/exploration-hud-design.md. Browser checks: 419 passing assertions, no runtime errors across desktop, landscape phone, compact/small and narrow review shapes.
- Next: Claude can implement through #51/#52/#59 using actual Supplies.source, current oil/torch values, existing safe areas and input locks. Guide records the new compact HUD light exception to supplies-in-Pack-only, plus opening/no-map and torch fallback requirements. SVG exports can be promoted into the runtime UI library with their licence; the light meter should be a scalable Control.
- Watch out: Design only; no live game scripts/scenes changed. The browser uses a static cave capture and local demonstration data; settings do not write real preferences. Torch values were sampled from Claude's in-progress #59 and are not new tuning decisions; its exhausted-state review does not auto-fallback to a lantern. Actual opening/combat item restrictions and post-torch source changes must come from the live model. Map art is illustrative; Mara's baked lighting still needs #36. Physical iPhone remains untested. Claude's ongoing gear/torch/combat work was preserved.

## 2026-10-17 – Claude
- Did: #56 opening polish from the owner's playtest: opening_generator.gd is now a Prim's maze (about 130 junctions, 100 dead ends, a few loops) around the bodies room, with a web across the doorway; fights by distance walked (20/44/68 steps, a retreat brings it back 8 steps later); daylight after all 3 fights at <= 3 health (or 130 steps); wake-up pan with eyelids; slower movement (Party.move_time/turn_time) and a slower web push (Party.TEAR_TIME); blood/dirt portrait overlays (Companion.appearance) and strain held (Companion.strain_locked) until panic after fight 2 with a hint; "Barely survived" brief results (ResultsScreen.show_brief) then camp; small spider weakened to 3 health. #57 hero dialogue: DialogueLines resource + data/dialogue/mara.tres (12 situations), DialogueBox above the cards, main.gd `_say()` with cooldown and once-only lines, wired to opening beats and general events.
- Next: #58 tutorial weapon, #59 torch, #60 combat discussion.
- Watch out: Fight 3 is still ~7 rounds because panic cuts her hit chance and damage; that's for #60. Dialogue lines are first drafts for the owner to edit.

## 2026-10-17 – ChatGPT
- Did: #61 revised Pack to image-only slots with quantity badges and hover/focus or pinned click/touch details. Added an interactive Equipment/Status hero-window study: Equipment on open, portrait selection switches hero, active tab retained between heroes, explicit use/equip/unequip, Back/Escape and focus return. Source, self-contained review, reused-art/font manifest, 16 captures and validation are in art/concepts/interface/pack-heroes-v2; guide is docs/pack-and-hero-window-design.md. Browser checks pass: 146 assertions, no runtime errors at desktop, landscape phone, compact and narrow review widths. Bundled fonts use lossless WOFF container compression with OFL notices; existing TTFs unchanged.
- Next: Owner reviews the revised Pack and hero window; Claude can integrate through #48/#51 using real inventory/party data, Godot safe areas and existing input/opening restrictions. Current layout decisions are linked in DESIGN.md; the old Pack guide points to the revision.
- Watch out: Design study only; no live Pack/card/model changes. Twelve bag cells/six equipment categories are visual examples, not carrying/equipment rules. Hero II/III are example companions; demo stock is not a starting inventory grant. Browser actions change local counts/loadouts only; health/lantern readouts are fixed samples, not full supply simulation. Narrow stacking is review support, not portrait gameplay; physical phone remains untested. Mara still uses existing baked-lit art (#36). Claude's ongoing opening/camera/party changes were preserved.

## 2026-10-17 – Claude
- Did: #30 opening escape, per owner decisions recorded on the issue. opening_generator.gd: 4x3 bodies room + one winding one-tile hallway (178-225 tiles) with 2 webs and fights at 10/22/34. main.gd "Opening escape" section (floor 0): no minimap/map, Panicking without bolting, faces east with ChatGPT's fallen-a/fallen-b in view (loaded only if present; placeholder otherwise), bleeding 1 per 12 time, min health 2, daylight 4 tiles ahead once health <= 3 and >= 2 fights, just-in-time hints (keyboard vs touch wording), results note "alone", then expedition 2 at generated floor 1. Gentler starved_rat/small_spider data. Companion.min_health added. Simulated 400 escapes to tune; scripted full play-throughs on 4 seeds pass (2-3 fights, 29-42 steps, health never < 2). Updated older tests to set play_opening = false where they test deaths/endings.
- Next: Milestone 4 (campsite #40 etc.).
- Watch out: Bodies use ChatGPT's art/props/opening-bodies-v1 (#55) via `body_scenes`; missing files fall back to a placeholder shape. The bodies read darkly at the lantern's edge; worth a look in play.

## 2026-10-17 – ChatGPT
- Did: #55 supplies the fallen companions needed by #30. art/props/opening-bodies-v1 has two distinct transparent 128px oblique lying-body sprites, a shared 32-colour palette and ready floor-origin Node3D scenes fallen-a.tscn / fallen-b.tscn. One lit, fixed-Y Sprite3D per body; no collision, script or animation. Built-in image_gen studies/final masters/full prompts, deterministic exporter, registration/hashes and cave/phone/dim review captures preserved. Godot 4.7.2 import + 52 scene/material/orientation checks pass; image/palette/hash checks pass.
- Next: Claude can assign res://art/props/opening-bodies-v1/fallen-a.tscn to main.gd body_scene immediately, or choose A/B per index in _add_opening_dressing() to show both. README provides exact paths and scale/pivot/lighting guidance. Check actual initial facing, body yaw, HUD overlap and visibility while completing #30.
- Watch out: Assets only; Claude's current opening code, small enemy resources and main scene were left untouched. Root belongs at floor Y=0; child Sprite3D stays upright and camera-facing with a pre-drawn lying pose, not rotated flat. Shared contact (64,120), pixel_size 0.015625, sprite Y=0.875. Earlier top-down studies are source only; no relief mesh ships. Phone render is simulated; #30 remains open for the tutorial implementation.

## 2026-10-17 – ChatGPT
- Did: #39 refined the owner's selected Field kit direction into an isolated interactive Godot Pack preview at art/ui/pack-v1/preview.tscn, using the accepted Cinzel/Source Sans pairing. Includes four actual supplies, selection/details, lantern quantity/light/burn, recipients, explicit time costs, disabled reasons, feedback and Back/Escape/focus return. Opt-in styles are in art/ui/field-kit-v1; desktop/phone captures, provenance and docs/pack-screen-design.md preserve the design. Existing PartyState rules run on copied sample parties. Godot 4.7.2 import and 1087 layout/interaction assertions pass at desktop and two simulated phone sizes; captures reviewed.
- Next: Owner reviews the Pack; a separate implementation task can adapt scripts/pack_screen.gd, apply the shared roles to one room-choice panel, and connect the dressing icon. Title/type pairing and Field kit selection are now recorded in DESIGN.md and their guides for Claude.
- Watch out: Live Pack and gameplay unchanged; F6 on preview.tscn opens the sample. Clean dressing's 64px RGBA export is a prototype fallback only; data/items/dressing.tres still has no icon. Physical iPhone, expanded inventory/full-party presentation and localization need later checks. Existing portrait lighting still needs #36. Claude's title/preparation and opening-design work was preserved.

## 2026-10-17 – Claude
- Did: Owner playtested the Windows build and met no fights: encounters were one invisible tile per room, crossed by the direct climb on ~12% of floors. Per owner, a fight now fills its room: generated layouts mark room floor with ',' (corridors stay '.'), DungeonMap.room_around()/encounter_zones map every room cell to its fight, and main.gd starts the fight on entering any of them. The survivor's waking room never gets contents; retreat lands outside the fight's room. Direct climb now meets a fight on ~33% (deepest) / ~55% (middle) floors. Zone + all suites pass; rebuilt build/windows/Depths.exe.
- Next: #30 opening; contents still have no visuals (ask ChatGPT for chest/idol/pool/camp props and visible enemies if the owner wants them later).
- Watch out: Hand-drawn layouts using only '.' have no rooms, so their fights stay single-cell (fine for the debug map).

## 2026-10-17 – Claude
- Did: #19 Windows build. export_presets.cfg "Windows Desktop": single embedded-pck build/windows/Depths.exe (~130 MB, ~109 MB of it the engine), excludes art/source and tools. Copied the exe to a folder with no project and ran it: title and dungeon both start on D3D12 with no errors, and room events load (RoomEvents now errors if the folder is empty). Title screen accepts `-- --begin` to skip straight in, for checking builds. Steps in AGENTS.md "Building for Windows".
- Next: #20 iPhone export (needs a Mac), #30 opening.
- Watch out: Unsigned exe → SmartScreen warning for players. Not yet run on a second PC; no Windows icon set (application/icon empty; needs an .ico).

## 2026-10-17 – Claude
- Did: #18. Title screen (scenes/title.tscn, now the main scene) built from ChatGPT's title-v1 study and font roles: Begin expedition (loads main.tscn), Settings disabled ("coming later"), Quit desktop-only, safe-area margins, keyboard focus. Preparation screen (preparation_screen.gd) shown before expeditions 2+ after the placeholder camp stop: party cards, condition and injuries, lantern, pack with item icons, Enter the cave. Moved safe-area maths to scripts/safe_area.gd. Title/prep checks + all suites pass on desktop and simulated iPhone.
- Next: #30 opening escape; campsite. ChatGPT: clean dressing still has no pack icon (data/items/dressing.tres `icon`).
- Watch out: Fonts are applied only to title and preparation screens; a shared theme waits for the owner's typography decision. F5 now opens the title; F6 on main.tscn skips it.

## 2026-10-17 – ChatGPT
- Did: #38 created art/title/title-v1: generated text-free cave title backdrop, optional Godot preview scene, desktop/landscape-phone title captures and a type-role specimen. Proposed actual Cinzel 600 title/headings + Source Sans 3 400/600 body/actions, with unmodified official-distribution fonts, OFL notices, provenance/hashes and reusable FontVariation resources in art/fonts. Direction and integration limits are in docs/title-screen-and-typography.md, linked from DESIGN.md. Godot import and 168 font/glyph/layout/target checks pass.
- Next: Owner reviews title/type pairing; Claude can reuse the four art/fonts/*.tres roles when implementing #18 and a shared interface theme. Preserve the separate backdrop and live text; implement real title/settings/navigation separately. Validate fonts at actual phone size and against all localization strings before general adoption.
- Watch out: Main scene and existing UI fonts/flow unchanged; preview buttons are intentionally inert. Depths remains the working title; no Continue/save system implied. Phone capture is simulated, not physical-device validation. Use numeric wght tag 2003265652 in these FontVariation resources: string keys rendered the wrong weight in this project and were corrected before captures. Existing portrait-lighting migration remains #36.

## 2026-10-17 – ChatGPT
- Did: #37 brainstormed a shared navigation/menu language in docs/navigation-interface-design.md and linked it from DESIGN.md. Supplied two interactive in-chat alternatives: Field kit (floating exploration controls/dark panels) and Field journal (persistent tabs/paper windows), each with Pack/item selection/action window, map, Mara review, menu/Controls and hierarchical Back/Escape. Review stills, reused-art provenance and validation are in art/concepts/interface/navigation-v1; no live game scripts changed.
- Next: Owner compares directions; recommended starting point is Field kit's quiet exploration frame with parchment reserved for maps/documents. Theme exploration, Pack and one room-choice panel together after choosing; guide defines materials/type, reusable window roles, navigation vocabulary, focus return, input and phone checks.
- Watch out: These are code-authored browser concepts using existing project art, not final UI assets or a Godot implementation. All 8 variant/width combinations (1024/736/568/320) passed the visited-screen layout/navigation checks, including Back/Escape/focus and variant switching; no physical-phone test. The narrow stacked review is not portrait gameplay. Party review entry, generic item confirmation and styling remain proposals; samples do not add lore/balance rules. Mara's independent lighting migration remains #36.

## 2026-10-17 – Claude
- Did: #17 expedition outcomes. expedition.gd records each expedition (start snapshot + counters for floors, enemies, retreats, events, loot via RoomEvents.loot_found) and builds gained/lost lines; results_screen.gd shows them. Endings: floor-1 way up asks to leave (RETURNED); last hero falling in combat or outside it (WIPED, "Begin again" reloads); on expeditions 2+, entering the deepest floor's 'S' cell asks to end there (REACHED_BOTTOM). New expedition: placeholder camp stop (full health, strain -40, hunger 0, injuries kept), re-enter floor 1, floors cached. 17 outcome checks + all suites pass at desktop and iPhone sizes; verified restart with the real current scene.
- Next: #18 title screen and preparation, #30 opening, campsite (ChatGPT's design) replacing the placeholder camp stop.
- Watch out: "Reached the bottom" is a stand-in objective. Untracked art/concepts/interface/ is ChatGPT's; left alone.

## 2026-10-17 – Claude
- Did: #16 room events. Data-driven RoomEvent/EventChoice/EventOutcome resources in data/events (8 events: abandoned pack, goblin stash, tripwire, hollow floor, pale idol, still pool, dry alcove, old campsite); room_events.gd picks by kind and depth and resolves outcomes (health, delayed heal, strain, injury, oil, loot, rest, ambush); event_screen.gd shows clue, choices and an automatic "Leave it" (keeps it for later). Replaced the placeholder trap and rest prompt. Generator content mix now varies by depth (walls unchanged). 22 event checks + all earlier suites pass at desktop/iPhone sizes.
- Next: #30 opening escape, or Milestone 3's #17 outcomes.
- Watch out: Outcomes affect the party's first living hero ("whoever acted"); choosing who acts comes with recruits. Rewards are supplies only until gold/treasure exists. Left ChatGPT's uncommitted edits (DESIGN.md, NOTES.md, docs/*, portrait README) unstaged; my doc additions were staged on top of HEAD.

## 2026-10-17 – ChatGPT
- Did: #35 recorded the owner's requirement to separate portrait character art from lighting in docs/portrait-lighting.md; updated DESIGN.md, merchant guidance and Mara's prototype README to remove the assumption of permanently fixed lantern light. Audited the actual PortraitSet/View, PartyCard and Mara resource: character, tunic and expression drawings currently contain baked illumination; no independent lighting pass exists yet.
- Next: #36 tracks reauthoring a neutral aligned Mara master/tunic and neutral blink/talk patches, supplying coordinated shadow/highlight masks, then extending the renderer and verifying neutral/warm/dim composites with conditions/outfits at 192/96px. The guide gives the layer/registration contract, migration sequence and validation criteria for Claude and future art generation.
- Watch out: Design/production rule only; existing PNGs, live portraits and gameplay are unchanged. This is not a claim that lighting was extracted. Preserve local form/occlusion, keep light masks compatible with active expressions/clothing, and retain readable UI in darkness. Automatic lantern-to-portrait mapping remains undecided. Claude's encounter changes remain untouched.

## 2026-10-17 – ChatGPT
- Did: #34 recorded the owner's rough-paper, hero-drawn map direction in docs/hand-drawn-map-design.md, linked from DESIGN.md. Generated art/concepts/map/hero-map-v1.png with the built-in image tool; full prompt/provenance saved beside it. Proposed charcoal contours without visible cell squares, sparse rock hatching/notes, distinct discovery symbols, a quiet parchment centre and a simpler corner-map version. Checked image integrity/source-copy equality and local documentation links.
- Next: Owner reviews the visual direction; a later renderer task can build continuous outlines from explored grid data with stable small line variation, preserving reliable connections, scale, facing and discovery. Guide includes phone readability checks and implementation boundaries.
- Watch out: Concept/design only; scripts/minimap.gd and live UI are unchanged. Mockup is illustrative, not an actual seed or complete symbol set. Labels/Close must be real UI with safe-area/touch sizing; texture and handwriting must not obscure routes. Ongoing Claude encounter changes remain separate.

## 2026-10-17 – Claude
- Did: #15 distinct tactics. EnemyType gained `tactic` and `intro`; combat_state.gd implements darting rats (target weakest, may flee when hurt; all-fled = victory), web-and-venom spiders (opening web -25% next action, 2-turn non-stacking venom ticking at turn start via `events`, ignore defenders), cunning goblins (flank non-defenders, shield when hurt halving damage until their next turn). Combat screen shows intros, venom events, webbed/poisoned in the turn line, [shield] on tags, fades fleeing enemies. ENCOUNTER_GROUPS mix tactics by depth, capped at party size. 18 tactic checks + balance sims pass; all earlier suites pass; in-game fights verified with ChatGPT's new cave-simple-v1 sprites.
- Next: #16 room encounters (chests, traps, strange objects, rest spots with choices and clues) or #30 opening.
- Watch out: A full healthy party of three wins everything; tune when recruitment/equipment arrive. Spiders are the deadliest single enemy for lone Mara (74% win).

## 2026-10-17 – ChatGPT
- Did: #33 completed all nine simpler rat/spider/goblin sprites in art/enemies/cave-simple-v1, using the goblin study's style. Exact 128px transparent canvases, one shared <=32-colour palette per enemy, pivot (64,120), common pose scale and planted ground y=120. Added ready-made SpriteFrames/scenes; changed only the scene paths in data/enemies/{rat,spider,goblin}.tres to connect them to Claude's combat. Full prompts/raw sources in art/source/enemies-simple-v1; exporter, registration/hash report, native/2x sheets and six real combat captures included.
- Next: Claude can use these immediately; art/enemies/README.md and art/enemies/cave-simple-v1/README.md list exact paths and the Sprite/idle/attack/hurt contract. New enemy families should follow docs/enemy-art-direction.md. Continue #15 tactics independently; no art changes to combat rules or stats.
- Watch out: Detailed cave-v1 and the original study are preserved. Godot 4.7.2 import and 63 resource/real combat pose/fade checks pass; desktop and simulated landscape-phone captures reviewed. No full animation cycles or physical-iPhone validation. Claude's ongoing tactic/intro changes in EnemyType and enemy definitions are separate work and must remain untouched by this art commit.

## 2026-10-17 – Claude
- Did: #14 combat prototype using ChatGPT's enemy art and #13 layout study. Rules in combat_state.gd (initiative order, attack with light/strain-adjusted hit chance, defend halves damage and draws attacks, combat-only items, retreat trial, enemy injuries, 1 time per round); UI in combat_screen.gd (log, tappable enemy tags, action panel replacing the pad, gold turn marker on cards); EnemyType data for rat/spider/goblin. Lone-survivor balance: groups capped at party size; injury chances lowered. 13 rule checks, 6000 simulated fights, in-game win/retreat/defeat via buttons at desktop and iPhone sizes, and all earlier suites + ChatGPT's 51 art checks pass.
- Next: #15 distinct enemy tactics (and deeper-floor combinations); ChatGPT's simpler enemy redraw (art/source/enemies-simple-v1, uncommitted, left alone) can replace the sprites via EnemyType.scene.
- Watch out: Goblin is still ~31% lethal for lone wounded Mara; #30's opening should choose its encounters deliberately. No enemy death animation yet (fade out).

## 2026-10-17 – ChatGPT
- Did: #31 art handoff in art/expedition-v1/README.md: aligned 192px Mara blink/talk/condition layers assigned in her PortraitSet; cave-specific 64px surfaces and five transparent 256px feature scenes assigned in the cave theme; three 64px Pack icons assigned to items; nine registered rat/spider/goblin poses with ready-to-use scene/SpriteFrames resources. Added desktop/phone combat presentation studies for #13. Preserved generated masters and full prompts under art/source; deterministic export scripts and validation reports included. Godot import succeeds; 51 resource/live portrait checks pass.
- Next: #32 docs/enemy-art-direction.md records the owner's simpler-enemy direction, proposed 128px/32-colour/three-pose contract and reusable generation rules. Review art/enemies/style-study-v1/comparison.png: new goblin redraw uses 24 colours, exact 128px transparent canvas and pivot (64,120). After review, rebuild the complete enemy pose families to match; Claude can use the current art resources immediately while implementing #14 combat.
- Watch out: Detailed 256px enemies are preserved exploration/integration starters, not the final lower-detail style; the study does not replace them. Numeric style limits await owner review. Combat images are static; no combat logic/stats changed. Texture UV stretching, fine web readability and real-device phone checks remain production follow-up. Claude's strain commit is preserved; pallor now has actual art. Original Mara layers and approved item masters remain unchanged.

## 2026-10-17 – Claude
- Did: #12 strain per owner (time, darkness, lost health, injury, hunger -> panic, lost effectiveness). scripts/strain.gd holds rules/numbers; Companion gained strain + hunger; PartyState ticks them per time unit with the lantern band; rations reset hunger; rest relieves. Panic: party.gd bolts in a random open direction (15%/step). Card: strain bar, state-coloured border, darkening, pallor overlay (uses ChatGPT's new mara-animation-v1 art when its portrait set is committed), tremor. Messages on state changes. All suites pass (strain 20 checks; reran party, cards, injuries, supplies, opening, doors, map).
- Next: #14 combat (attack/defend/item; effectiveness() ready to use). #30 opening should set Mara's opening strain/panic deliberately.
- Watch out: Left ChatGPT's uncommitted art wiring (data/items/*.tres icons, data/portraits/mara.tres frames/overlays, themes/cave.tres, art/*, tools/art) untouched and unstaged.

## 2026-10-17 – ChatGPT
- Did: #29 created art/items/starter-v1: 12 new matching transparent weapon/protection/supply images plus a copy of the approved rough knife, 13 total. Added a labelled preview, full prompt/source manifest, asset map with SupplyItem.icon paths, and validation report. Visually checked all subjects and the preview; all source PNGs decode, have alpha 0–255, square 1254px canvases and exact source-copy hashes.
- Next: Claude can assign oil-flask, party-ration, restorative-draught and clean-dressing textures to the corresponding data/items resources; README lists exact res:// paths. Review in the actual phone inventory, simplify/clean pixel edges and choose optimized export sizes before finalizing the library.
- Watch out: Source art only; no supply/portrait code or item definitions changed. Antivenom/equipment art does not implement those systems. Native 128px icon standard is still unapproved; the preview is not a sprite atlas. Earlier knife variants are preserved.

## 2026-10-17 – Claude
- Did: Recorded owner decisions for #11, #12, #14, #15 (issue comments + DESIGN.md) and created #30 for the opening escape (bodies in the room, panicking Mara, brief tutorial climb). Built #11: Injury resources (deep wound -5 max health, limp +1 time/step), dressing item binds one injury until camp, Companion.treat_injuries() for camp, traps hurt and may injure (placeholder for #16), card icons and Pack listing. 19 checks pass.
- Next: #12 strain (time, darkness, lost health, injury, hunger -> panic and lost effectiveness). Hunger needs a small hunger clock that rations reset.
- Watch out: Portrait overlays "blood"/"bandage" are wired but Mara has no such art yet.

## 2026-10-17 – Claude
- Did: #10 supplies per owner's comment, numbers from ChatGPT's economy research (tunable). Time: 1/step. Lantern: 100 oil, burn 0.5-1.5/step scaling with level, light dims with oil, faint glow when out; messages when low/out. Items as SupplyItem resources (oil flask, ration, restorative draught) with delayed healing via Companion effects; rest spots ask, take 20 time, complete effects, once each (Stay keeps it). Pack screen with Use buttons and reasons when unusable. 25 checks pass (burn ~110 steps/tank, band changes, waste-free refills, healing over time, rest, reasons, in-game pack/lantern/rest) at desktop and iPhone sizes.
- Next: #11 injury (dressings belong there), #12 strain. Pack capacity (8 slots in research) not implemented.
- Watch out: "Outside combat only" isn't enforced yet because there's no combat; add the check in #14.

## 2026-10-17 – Claude
- Did: #9 portrait cards, following ChatGPT's portrait plan (DESIGN.md "Portrait system"). PortraitSet resource = aligned 192px layers in the plan's order + condition overlays + blink/talk frames; PortraitView stacks and animates them by swapping drawings (auto-blink, talk, hurt flash/shake, set_condition). data/portraits/mara.tres uses the mara-layered-v1 PNGs (base as body, tunic as clothing). Party cards bottom-left in the safe area: portrait, name, health bar with numbers, icons (wounded <=50%, healing in progress, down); empty slots faint. Companion now emits `changed` on health/effect changes so cards update and flash. F3 + H/J to hurt/heal for testing. 16 checks pass at desktop and iPhone-15 sizes.
- Next: Art: blink_frames/talk_frames and condition overlays for Mara (ChatGPT's next art pass) will animate without code changes. Then #10 supplies.
- Watch out: Portraits display at 96px (half of 192) with linear filtering; check readability on a real phone. Icons are drawn placeholders.

## 2026-10-17 – ChatGPT
- Did: Refined #28's knife into art/concepts/items/plain-knife-v2.png using the built-in image editor: slightly rougher steel, sparse rust freckles and shallow pitting, retaining a usable edge and the original design. Preserved v1 and recorded the full edit prompt/provenance. Visually checked wear and identity; verified PNG integrity and alpha transparency.
- Next: Owner reviews the rougher finish; use the preferred version for a native-size cleanup and actual inventory-slot check.
- Watch out: Cosmetic concept revision only. No durability/stat penalties, inventory implementation or approved pixel-resolution standard added; the earlier 64/128 comparison still depicts v1.

## 2026-10-17 – ChatGPT
- Did: Inspected #28's knife concept at 64/128 pixels with same-size enlarged views and selectable backgrounds in chat. Verified native display sizes and viewer layout at 736/320 review widths; recorded the comparison in the item-art README. Source art unchanged.
- Next: Owner reviews the comparison. Consider 128 x 128 working art plus simplified 64 x 64 compact icons, then validate in the actual phone inventory before adopting a standard.
- Watch out: These are resampled viewing previews, not hand-authored native icons or exported assets. CSS pixel size is not physical iPhone size. No resolution standard or game UI changed.

## 2026-10-17 – ChatGPT
- Did: #28 drafted a plain starter knife inventory visual with the built-in image tool. Saved art/concepts/items/plain-knife-v1.png and README with the full prompt/provenance. Visually inspected the iron/wood construction and pixel-art direction; verified PNG integrity and real alpha transparency.
- Next: Owner reviews the item style; clean the pixel/alpha edges and check an actual small inventory slot before choosing an export resolution or making more items.
- Watch out: Generated 1254 x 1254 concept only, not a final 64 x 64 icon or implemented inventory item. Faint alpha pixels extend into the margin. No knife stats, starting loadout or game scripts changed.

## 2026-10-17 – Claude
- Did: Owner decided the lone survivor starts on the deepest floor where the companions died and climbs out to camp. Generator now marks 'S' on the deepest floor in the room farthest from the way up (same spot a way down would use, so walls/contents are unchanged); main.gd opens there with `opening_message` and uses an Arrival enum (OPENING/FROM_ABOVE/FROM_BELOW). Debug layout still opens on floor 1. Tested 500 seeds x 6 checks, the opening in-game, and reran door/stairs, party and map tests.
- Next: #9 portrait cards. Owner to decide how the companions' deaths are shown and escape difficulty (open decision 4).
- Watch out: Escaping means climbing 3 generated floors; ChatGPT's economy research suggests the escape be short and gentle, so floors_in_site or opening floor size may need tuning.

## 2026-10-17 – ChatGPT
- Did: #27 recorded the personality/fear/recruit-variation discussion in docs/hero-personality-and-fear.md and linked it from DESIGN.md. Preserved outlooks, values/faults/boundaries, paladin/bandit cooperation, neutral-party trade-offs, pair trust, three proposed fear states and bounded recruit variation. Checked documentation links, consistency and whitespace.
- Next: Owner refines the smallest encounter reactions, fear effects and recruit variation rules before implementation; coordinate with #12/#14 and #25's proposed Resolve attribute.
- Watch out: Proposals only. No stats, saves, resource definitions or gameplay changed. Current one-survivor opening and health-only implementation remain intact; fear's floor-transition behaviour is undecided.

## 2026-10-17 – ChatGPT
- Did: Reconciled #25 research with the just-completed #8 lone-survivor/timed-effect decisions. Separated Mara's wounded opening escape from the later recruited trio, added a proposed first-camp recruitment allowance without double-spending the expedition reserve, and accounted for floor-change completion of timed remedies. Rechecked documentation and budget arithmetic.
- Next: Continue #9. Owner reviews opening placement, initial hiring/funding, loss rules and recovery safeguards before adopting economy values.
- Watch out: All new numbers remain proposals; Mara's implemented 14/20 HP and the confirmed timed-effect rules are unchanged. The 24g worked budget begins after initial hires, with a proposed 48g first-camp grant funding both hires and that reserve. No game scripts changed in this research follow-up.

## 2026-10-17 – Claude
- Did: #8 party data, per the owner's comment: one starting hero (companions died in the dungeon), three slots, state survives floors, timed effects complete on floor change. Added Companion resource (scripts/companion.gd), party_state.gd (3 slots, time per step, effects over time), and data/companions/mara.tres as the placeholder survivor (guide, 14/20 HP, uses ChatGPT's Mara portrait). main.gd owns the party; F3 debug shows party and time. 20 tests pass (effect maths incl. fractions and caps, slot limit, definition files never modified, step = 1 time unit, floor change completes healing).
- Next: #9 portrait cards HUD (portrait field already points at mara-base-192-v2.png). Ask owner where the lone survivor starts (recorded as open decision 4).
- Watch out: Health is the only stat; effects only support "health". Untracked docs/starter-cave-economy-research.md is ChatGPT's work in progress; left alone.

## 2026-10-17 – ChatGPT
- Did: #25 researched the starter cave's connected economy using original developer/designer sources. Added docs/starter-cave-economy-research.md with proposed attributes, shared XP awards/individual talents, three enemy families, basic equipment, supplies, delayed recovery, camp prices, finite rewards, recruitment, a worked budget and owner decisions; linked it from DESIGN.md. Incorporated the newly committed #26 stash/recruitment decisions. Checked arithmetic, reward-range sensitivity, generator probabilities, local links and documentation whitespace.
- Next: Owner reviews individual casualty/loss rules, finite cave persistence and recovery safeguards before adopting the numbers. Continue Milestone 2 at #8; use the report to inform later supplies/combat/encounter work.
- Watch out: Research/paper prototype only; no game mechanics or generator changes, combat simulation or player testing. Current placement has no guaranteed chest/rest. Finite loot cannot fund unlimited retreats/recruits without a recovery fallback or another income rule. Values depend on unresolved combat and actual route lengths; instant combat healing would change the existing outside-combat recovery direction.

## 2026-10-17 – ChatGPT
- Did: #26 recorded campfire recruitment, tent stash/preparation, stored items surviving a full party wipe, and continuation of the same campaign with new recruits. Updated DESIGN.md's persistence decisions and the campsite's activity descriptions and proposed post-wipe flow. Checked documentation consistency and whitespace.
- Next: Define recruitment availability/cost, carried-item outcomes, stash access between sites and a viable recovery path for an impoverished party before implementing #17/#18.
- Watch out: These are design decisions only. No save/inventory/recruitment code added. Do not infer free recruitment, loss of all carried gear, corpse recovery or a dungeon reset; those rules remain open.

## 2026-10-16 – ChatGPT
- Did: #24 recorded the cave-area nurse and village-sent apprentice blacksmith. Established very basic starting equipment and limited quality stock as owner direction; updated the campsite specification to six proposed destinations, with nurse in Treatment and a modest smith lean-to. Checked documentation consistency and whitespace. Included Godot's generated import settings for the earlier merchant v2 concept (Refs #23).
- Next: Choose a small starting equipment list and the two NPC designs. Recompose the clearing for six readable touch targets when the refuge is implemented.
- Watch out: Item examples and repairs/fitting are proposals; no durability, crafting, shop or treatment mechanics added. The original inline campsite study still has five areas. Existing audio/game changes are unrelated and excluded.

## 2026-10-16 – Claude
- Did: #7 placeholder audio, finishing Milestone 1. Sounds are synthesised by tools/make_placeholder_audio.py into audio/placeholder/ (no third-party licences; README explains). EnvironmentTheme gained a Sound group (ambience, footstep_sounds, bump_sound, open_sound); cave uses dripping-cave ambience and a web tear, stone uses a hum and door creak. main.gd plays looping ambience, footsteps through an AudioStreamRandomizer (3 variants, pitch varied), and bump/open effects; party.gd emits `stepped` and `bumped`. Verified in-game that each sound starts at the right moment, and analysed the files: no clipping, inaudible loop seam.
- Next: Milestone 2 (party and combat), starting with #8 party data.
- Watch out: I can't listen to audio; the owner should check the sounds feel right. Volumes are constants at the top of main.gd. No settings/mute option yet.

## 2026-10-16 – ChatGPT
- Did: Refined #23 after owner approval: the original merchant concept's middle figure is the starting build, with less gold/jewellery and wealth increasing location by location. Generated merchant-progression-v2.png from v1 and updated merchant/campsite/design documentation; v1 is preserved. Checked image integrity, links and documentation whitespace.
- Next: Use v2's left figure as the current starter reference. Plan the exact site-to-appearance stages and prepare aligned production portraits; Master Tallow remains a working name.
- Watch out: Character identity is approved, but the revised sheet is still concept art. No shop/progression code added; repeat camp visits and individual purchases are not defined as appearance triggers.

## 2026-10-16 – Claude
- Did: #6 phone layout check. Rendered the HUD, prompt and full map at iPhone SE, 15/16 and Pro Max screen shapes. Touch buttons measure 51–58pt (above Apple's 44pt). Fixed: HUD now lives in a safe-area Control (main.gd `_safe_area`, `_apply_safe_area`) using DisplayServer.get_display_safe_area() on mobile, so the notch/Dynamic Island and home bar can't cover the map or touch pad; `simulate_phone_safe_area` on Main fakes iPhone 15 insets for testing on Windows. Default font size raised to 20 (project.godot gui/theme/default_font_size) because 16 was ~9pt on an SE. Full-map backdrop made opaque.
- Next: #7 placeholder audio finishes Milestone 1.
- Watch out: Real-device safe-area behaviour is untested until the iOS export (#20). Untracked art/concepts/merchant/ belongs to ChatGPT's in-progress work; I left it alone.

## 2026-10-16 – ChatGPT
- Did: #23 recorded the owner's required recurring greedy merchant, following the party between rest locations and growing increasingly obese and gross. Added docs/merchant-design.md, integrated him into the campsite's supply awning, and generated/preserved art/concepts/merchant/merchant-progression-v1.png with full prompt/provenance. Visually reviewed the three-stage concept and checked documentation links/whitespace.
- Next: Owner reviews the identity and progression. Master Tallow, the red cap/gold tooth/moustache/rings, and three-stage structure are proposals. Resolve trading, rest-location coverage and progression triggers before implementation; prepare aligned portrait masters after art approval.
- Watch out: Generated flattened concept only; no shop, follower logic or appearance progression implemented. Name and supernatural backstory are not settled. No game scripts changed in this task.

## 2026-10-16 – Claude
- Did: #5 full-screen map. Tap/click the minimap (mouse or touch) or press M/Tab to open; tap anywhere, M/Tab or Escape closes. Shows the explored floor scaled to fit (zooms to explored area, at least 15 cells across), title with depth, and a legend using the environment theme's names. Party is locked while it's open; it won't open over a Go/Stay prompt. minimap.gd now has a `full_view` mode sharing all drawing code. Recoloured passage bars (webs pale blue-grey, roots near-black) so they read against the floor and don't look like encounters. Tested open/close by mouse, touch, and keys in-game.
- Next: Milestone 1 remaining: #6 HUD at phone resolution, #7 placeholder audio.
- Watch out: No pan/zoom on the full map; at 31x31 it fits a landscape phone, but much larger floors would need it.

## 2026-10-16 – ChatGPT
- Did: #22 designed the cave campsite as one clearing with highlighted, clickable/tappable activity areas. Added docs/campsite-design.md, linked it from DESIGN.md, and made an in-chat interactive pixel layout study with five destinations and activity/Back interaction. Checked the interaction and responsive layout before committing.
- Next: Owner reviews the composition and proposed services. Implement the refuge when scheduled, reusing preparation/results work (#18/#17) and resolving recovery, treatment and cave re-entry rules first.
- Watch out: Only the spatial tent/area interaction is owner-directed; the five-service arrangement is proposed. The study's action buttons explain potential flows and do not implement game state, rest, trading or recovery. No game scripts changed; exploration/party milestone order remains in place.

## 2026-10-16 – Claude
- Did: #3 and #4. Passages: 'D' closed (stepping in clears/opens it; party stays put that press) and 'B' blocked (bump + message). Ways up/down: '<' at the arrival point, '>' in the room farthest on foot; deepest floor (floors_in_site, default 3) has none. Taking either asks Go/Stay; floors are cached so revisits keep explored/opened/used state. New EnvironmentTheme resource (scripts/environment_theme.gd, themes/cave.tres + stone.tres) holds names, messages, placeholder colours, optional art scenes, and surface materials, following ChatGPT's DESIGN.md guidance. level_builder.gd now owns 3D geometry. Minimap draws passage bars and shows stairs once seen. Tested 500 seeds (reachable despite blocked passages, ~5 closed + ~1 blocked per floor, way down always reachable, deepest floor has none, walls unchanged) and an in-game run through web, roots, pit, descend, ascend.
- Next: #5 full-screen map. Art: assign closed/opened/blocked/descent/ascent scenes in themes/cave.tres. Floor 1's way up says "back to camp" until the campsite exists.
- Watch out: Blocked passages can't be unlocked yet (no keys/tools). Placeholders are plain shapes; the web is a translucent sheet. ChatGPT and Claude both worked in E:\GitHub\Depths at the same time today without conflict, but avoid editing the same files simultaneously.

## 2026-10-16 – ChatGPT
- Did: Safely transferred the documentation from retired OneDrive commit c40bb8ed778df488306a8cad0bf0a0df0d1495bd into E:\GitHub\Depths: the environment-specific door/stair section in DESIGN.md and its original handoff below. Preserved the newer working-copy note and existing implementation changes. Checked the documentation diff and whitespace before committing.
- Next: Continue #3/#4 using this visual guidance alongside the current door/stair implementation.
- Watch out: The retired copy was read only to recover this commit; E:\GitHub\Depths remains the single working copy. Script/theme work already in progress is outside this documentation transfer and must not be included in its commit.

## 2026-10-16 – ChatGPT (recovered from c40bb8e)
- Did: Recorded environment-specific door/stair presentation in DESIGN.md: cave webs, roots, dirt obstructions/mounds, pits, and natural passages can use the same barrier and floor-transition roles as built doors/stairs.
- Next: For #3/#4, keep gameplay state and destinations independent of appearance so site themes can be applied later; generic visuals are fine initially.
- Watch out: Owner says differences are mostly visual. This does not add mandatory tools, web-burning costs, one-way pits, or falling damage. Documentation only; did not touch Claude's door/stair implementation.

## 2026-10-16 – Claude
- Did: Made E:\GitHub\Depths the single working copy: it was 7 commits behind, so cleared its duplicate files (identical to GitHub) and fast-forwarded it. Recorded the location in AGENTS.md. Confirmed the game imports and runs from there.
- Next: Owner points Godot and ChatGPT at E:\GitHub\Depths and removes the OneDrive copy and the stray `new-game-project/` folder. Then #3 doors / #4 stairs.
- Watch out: Until `new-game-project/` is deleted it shows as untracked; don't commit it. Godot's project list only contained that empty project, so the owner hadn't yet seen the generator or contents in the editor.

## 2026-10-16 – ChatGPT
- Did: Recorded the owner's site-by-site campaign progression in DESIGN.md and the project summary: cave + campsite first, then dungeon/refuge combinations growing toward a castle and demon portal or similar. Revised the premise, deepest-objective wording, first-playable scope, and open questions so they no longer imply a single dungeon for the entire campaign.
- Next: Design the cave/camp recovery-and-return loop alongside the existing exploration work. Define site completion and persistent party state before implementing campaign travel.
- Watch out: Crypt/chapel, fortress/outpost, and the precise finale are illustrative ideas, not a required content list. Three cave floors, walking back to the entrance, minimal camp activities, and carrying all party history forward remain proposals. Documentation only; no game behaviour changed.

## 2026-10-16 – Claude
- Did: #2 room data model. dungeon_map.gd now has a `Content` enum, per-cell `contents` parsed from layout letters, and `enter(cell)` which returns content once (stairs repeat). Generator puts one random content in ~75% of non-start rooms, placed after corridors so existing seeds keep identical walls. Party emits `entered_cell` when a step finishes; main.gd shows a placeholder on-screen message and prints it. F3 toggles a debug overlay and fully revealed minimap with coloured content markers. Tested 500 seeds (connected, deterministic, walls unchanged vs before, contents never on start/walls), enter() rules, and an in-game run on the debug layout.
- Next: #3 doors and #4 stairs (generator should place '>' in a far room). Real encounter behaviour replaces the placeholder message in later issues (#14, #16).
- Watch out: Contents have no 3D visuals yet; they're only visible via the message and the map. Movement isn't blocked while something triggers.

## 2026-10-16 – ChatGPT
- Did: #21 added art/textures/stone-v1: two 64 x 64 wall variants, floor, ceiling, shared nearest-filtered rough materials, source atlas, actual in-game screenshot, and README. Applied them in scripts/main.gd with deterministic wall variation; recorded the material-library direction in DESIGN.md. Included the earlier owned automatic-commit policy update after verifying its ownership.
- Next: Owner reviews the set in F5; tune seam continuity and physical texel scale before expanding into other environment families.
- Watch out: Textures are generated prototypes; not guaranteed perfectly seamless. Default BoxMesh UVs differ from plane UVs. Godot 4.7.2 normal-access import and actual Windows Mobile-renderer capture passed; iPhone untested. Initial restricted checks had settings-directory errors, resolved by normal-access validation.

## 2026-10-16 – ChatGPT
- Did: Replaced the ask-before-commit rule in AGENTS.md with the owner's standing instruction to check, commit, and push completed tasks automatically, leaving unrelated changes untouched and never force-pushing. CLAUDE.md already imports AGENTS.md.
- Next: The assistant handling the already staged floor-generator work should finish that handoff before this policy change is committed separately.
- Watch out: At task start, unrelated work was already staged in AGENTS.md, NOTES.md, DESIGN.md, game scripts, and other files. This task's policy and handoff edits are unstaged; did not alter the existing index, commit, or push because shared files overlap with that staged work.

## 2026-10-16 – Claude
- Did: #1 procedural floor generator (scripts/floor_generator.gd): 31x31 floors of up to 9 rooms joined by L-shaped corridors plus occasional loops; seeded and deterministic. Tested 500 seeds: all fully connected and deterministic. Minimap now shows a 15x15 window around the party; only walls next to floor are drawn. Committed ChatGPT's portrait work separately. Recorded owner decisions from #6 (landscape only; set handheld orientation to sensor landscape), #10 (time per step, oil trade-off, delayed food/healing, supplies in backpack not HUD), and #13 (enemies in first-person) in DESIGN.md.
- Next: #2 room data model, then #3 doors and #4 stairs.
- Watch out: Owner leaves decisions as comments on issues; check them before starting. #6's HUD-at-phone-resolution check is still open. Godot for headless testing: E:\Red Noon\game\.tools\godot\Godot_v4.7.2-stable_win64_console.exe (owner's own copy location unknown).

## 2026-10-16 – ChatGPT
- Did: Recorded portrait-system direction in DESIGN.md: 192 x 192 working canvas, minimally clothed unhooded bases, fixed per-character pose, individual heads on reusable bodies, clothing layers, condition overlays/face variants, and simple blink/speech animation. Recorded the owner's six-template planning target (three female and three male builds), with build labels and a small validation step marked as proposals. Updated visual direction to the preferred simpler pixel environments.
- Next: Validate one reusable body with two character heads and one outfit, then properly separate the Mara master before expanding animation or template coverage.
- Watch out: Existing ORA remains a wardrobe prototype, not a completed separated animation master. No new art or game code produced in this documentation task. No commits or pushes made.

## 2026-10-16 – ChatGPT
- Did: Added art/concepts/portraits/mara-layered-v1 with a 192 x 192 OpenRaster wardrobe prototype, transparent base and tunic PNGs, neutral eye/mouth replacement patches, preview, and usage/provenance README. Visually checked the composite; clothing toggles independently. Built-in image tool generated the cutout and garment; local export packaged layers.
- Next: Separate hair/body/underlayer and reconstruct hidden pixels before producing final blink/speech frames or hood variants.
- Watch out: This is explicitly not a finished animation master: hair, face, body, and original underlayer remain combined in base.png. Neutral expression patches are editable selections, not animation. Existing v1/v2 portraits preserved. No game code changed or commits/pushes made.

## 2026-10-16 – ChatGPT
- Did: Created art/concepts/portraits/mara-base-192-v2.png at 192 x 192. Built-in image edit prompt: preserve Mara's identity and lighting, remove hood/cloak/equipment, use plain sleeveless underlayer, angle head and gaze slightly toward image right. Exported with nearest-neighbor resizing; v1 retained.
- Next: Review base pose before separating expression and outfit layers.
- Watch out: Flattened concept only, not a cleaned or layered animation master. No code changes, commits, or pushes.

## 2026-10-16 – Claude
- Did: Created GitHub Issues #1–#20 for the first playable, grouped into three milestones with area labels. Added a "Task tracking" section to AGENTS.md.
- Next: Owner grants the GitHub CLI `project` scope so a Project board can be created; then start #1 (procedural floor generator).
- Watch out: Issues labelled `decision needed` (#6, #10, #13) need the owner's call before implementation.

## 2026-10-16 – ChatGPT
- Did: Generated a neutral Mara portrait concept with the built-in image tool and exported art/concepts/portraits/mara-neutral-192-v1.png at exactly 192 x 192 using nearest-neighbor resizing. Prompt direction: frontal weathered female guide, charcoal hood, brown cloak, neutral closed mouth, upper-left lighting, restrained gritty pixel art.
- Next: Owner reviews resolution and character appearance before creating expression or clothing variants.
- Watch out: This is a flattened generated concept, not a hand-cleaned pixel master or separated layer file. No game code changed; nothing committed or pushed.

## 2026-10-16 – Claude
- Did: Built the first grid-movement prototype: placeholder 3D floor from a text layout, lantern-lit first-person party with forward/back/turn movement (W/S/A/D or arrows, held keys repeat), wall bump feedback, explored-cells minimap, and an on-screen touch pad. Verified by running Godot 4.7.2 with simulated inputs.
- Next: Owner playtests (F5). Then candidates: rooms with contents (doors, chests, stairs), or a procedural layout generator to replace the fixed LAYOUT.
- Watch out: Geometry is one mesh per cell — fine for small floors, but switch to MultiMesh or GridMap if floors get large. Strafing is deliberately not implemented.

## 2026-10-16 – Claude
- Did: Owner created the Godot 4.7 project (Mobile renderer). Committed it, restored the fuller .gitignore Godot had overwritten, enabled mouse-to-touch emulation, and updated AGENTS.md with run instructions.
- Next: Build the first scene: a grid-movement prototype (one room, directional moves, simple map). Movement rules are still open in DESIGN.md, so confirm with the owner first.
- Watch out: No main scene yet, so F5 asks to pick one. Phone orientation is undecided.

## 2026-10-16 – Claude
- Did: Recorded the owner's decision: Godot 4, targeting Windows and iPhone (AGENTS.md, DESIGN.md open decision 1). Added Godot .gitignore and .gitattributes (LF line endings). Connected the repo to github.com/jonathanvarro/Depths and pushed.
- Next: Create the Godot project (project.godot) in the repo root and decide touch controls and phone orientation.
- Watch out: iOS export requires a Mac with Xcode and an Apple developer account; Windows-only development can't produce an iPhone build. Repo lives in OneDrive, which can conflict with git.

## 2026-10-16 – ChatGPT
- Did: Added DESIGN.md to record the owner's design discussion, including the core loop, procedural grid exploration, floor scaling, party strain, combat, visual direction, and a proposed first playable. Updated AGENTS.md with a project summary and file guide.
- Next: Review the open decisions in DESIGN.md, especially movement/combat presentation, persistence between expeditions, and engine choice, before implementing a prototype.
- Watch out: Three companions, pixel art, and the three-floor prototype are proposals rather than final requirements. The owner likes Greed & Darkness's art but wants different movement and combat. Concept images are not in the repo. No commits or pushes were made; the repo had no commits at the start of this task.

## 2026-10-16 – Claude
- Did: Created AGENTS.md (shared project context), CLAUDE.md, and this file.
- Next: Owner fills in the "About the project" section of AGENTS.md.
- Watch out: Repo has no commits yet and no GitHub remote.
