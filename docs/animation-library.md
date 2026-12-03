# Animation library

The shared list of every character animation clip the project has, so Claude,
ChatGPT and the owner can see what exists without opening `.fbx` / `.blend`
files. **Update this file whenever you add, test, rename or drop a clip.** It
holds information about the files only; the clips themselves stay local and
out of git (see `docs/blender-expedition-kit-tasks.md`).

## Where the files live

### The Executioner (2026-12-02)

`art/enemies/executioner-v1/executioner.glb`: his own 21-bone rig (19 body bones plus the axe and
root). The clips were authored in `tools/executioner_3d/rig.py`, with no recorded or downloaded
motion. All run at 24 fps:

- idle 48 (loop);
- walk 24 (loop);
- attack 18;
- heavy, plus heavy-left/-right/-back/-brace, 18 each;
- wind-up, plus wind-up-left/-right/-back/-brace, 24 each (held);
- hurt 12;
- recover 24 (held);
- pinned 24 (held);
- fall 26 (holds).

Blows land at frame 7. The hands hold the axe through IK, baked into the exported keys. Status
and details: `docs/executioner-3d.md`. The same clips now also live in
`tools/creatures_v2/roles/executioner.py`, now his source: the fall was fixed there on 2026-12-02 (the axe
and feet stay above the floor).

### Creature families for the remake (2026-12-02, #356)

Authored once per family in `tools/creatures_v2/families/` and fitted to each member, at 24 fps,
with the live clip names. Feet are planted through IK (baked on export). They have been tried
only on testbed stand-ins so far; no live model uses them yet. Status: untested on real
creatures.

| Family | Clips (frames) | Held |
|---|---|---|
| Biped (goblins) | idle 48, walk 24, attack 18, hurt 12, fall 26; by role: brace 24, draw 24, drum 24, snare 18, heavy 18, wind-up 24, recover 24, horn 24, rally (held), plant 18 | wind-up, recover, rally (the captain's rest pose between actions, as the live captain) |
| Quadruped (rats) | idle 48, walk 24, run 16, attack 18, hurt 12, fall 24 | — |
| Eight legs (spiders) | idle 48, walk 24, attack 18, hurt 12, fall 24; by role: web 18, venom 18, call 24 | — |

Blows land at frame 7, matching `actor.gd` STATIC_TIME. Details: `docs/creatures-v2-pipeline.md`.
Quadruped tail (2026-12-03): a rebuilt floor-lying tail bends up off the floor bone by bone where a
pose would push it in (build log "bent tails up"); the fall no longer swings the tail up.

### Fungal Hollows / Grove (2026-11-29, #320)

`art/enemies/hollows-grove-v1` adds six original rigs and authored clips from
the owner-approved proportions. Shelfbound, Fallen Explorer and Hollow
Sentinel have 17 bones, Root Brute 16, masculine Flower Knight 23, Fairy Light
5. No private body, external anatomy, recording or downloaded motion.

All clips run at 24 fps. H1-H5 common: idle 48 frames (2s), attack 18 (.75s),
hurt 12 (.5s), fall 24 (1s), walk 24 (1s), run 16 (2/3s).
Shelfbound adds rise 24; Explorer spore_puff 24; Brute wind_up 36, slam/recover
24; Sentinel brace 36, sweep 24; Knight guard 36, thrust/bloom/stagger 24.
Idle/walk/run/wind_up/brace/guard loop; fall holds, rise/normal reactions
return idle, slam leads into recover then idle. Rise is the reverse fall
construction with the same floor registration, not an automatic revive rule.

Fairy is ambient only: idle/drift 48-frame loops, flee/vanish 24. Vanish curls
and hides at its end; another pose restores the Model. No attack/hurt/fall.
Sampling uses seconds; exact still freezes optional mood-glow phase too.
Separate bound equipment supports independent visibility/replacement.

Three rooted remains are baked static poses, no rigs/Actions. Editable
masters: `build/local-hollows-grove-v1/masters`; native Mobile/phone-size
gallery in its `inspector.html`. Rebuild/validation: `tools/hollows_grove`.
Actual imported skin/joints/floor/loops/envelopes and material states are
checked. Physical iPhone and final owner model/listening review remain.
No live encounter, actor assignment, gameplay or save changes. Full handoff:
`docs/hollows-grove-models.md` and the asset READMEs/catalogues.

### Damp Caves creatures (2026-11-26, #302 I)

`art/enemies/damp-creatures-v1` supplies four original skinned GLBs and native
presentation wrappers, following explicit owner approval of all four concept
sheets. Pale Newt and Drowned Mother share 24-bone rig/clip roles, with separate
proportions/scar/attached leeches; Blind Crawler has 24 bones, Leech Swarm 25.
These are original authored clips, using existing project mesh, rig/export and
per-key floor-fitting helpers. No private body or external motion inputs.

All clips are 24 fps. Common: idle 48 frames (2s), attack 18 (.75s), hurt 12
(.5s), fall 24 (1s), walk 24 (1s), run 16 (2/3s). Newt/Mother: rear, submerge,
emerge 24 frames. Crawler: grab/release 24, hold 36 (1.5s). Swarm: spread,
regroup, burn 24. Idle/walk/run and crawler hold loop. Grab completes into hold;
release/emerge return idle; fall/submerge hold their terminal frame. Explicit
sampling takes seconds; exact still mode uses fixed readable poses.

Separate editable Blender masters: `build/local-damp-creatures-v1/masters`.
Native review: its `inspector.html`. `tools/damp_caves/build_creatures.py` and
`prepare_creatures.py` regenerate exports/wrappers; actual imported skin,
connected limb joints, floor registration, clip seams, framing and pose/fade
state checks are in `tools/damp_caves/creatures_check.gd`. No live enemy or
ambient assignments yet. Submerge is visual compression beneath caller water,
not an untargetability/visibility rule. Full contract: asset README/catalogue
and `docs/damp-caves.md`.

### Predatory rat / grounded bat follow-up (2026-11-25, #294)

`art/enemies/creatures-predatory-v3` retains the rats' 21 bones, six source
clip roles/durations and exact still API. Shape changes tuck the leg skin and
lower the body without moving the rig; derived floor corrections are rebuilt.
The bat retains all 13 bones and nine clips/durations. Only grounded wing folds
and the swoop's landing blend differ. Native skin comparison at 36 samples of
idle/attack/hurt/fall verifies the approved airborne poses unchanged to 0.00001m.
Ambient flying bats retain v2. Previous files and masters are untouched.

Separate local masters: `build/local-creatures-predatory-v3/masters`.
`tools/creature_refinement/build.py --predatory` makes this sibling library;
omitting the flag retains the preceding build. Source/contract/review:
`docs/rat-predatory-revision.md`. No new external/private animation inputs.

### Refined rat, great rat and cave bat (2026-11-25, #292)

`art/enemies/creatures-refined-v2` is the live rat/great-rat/bat and ambient
wildlife library. The CC0 rats retain the 21-bone source rig and six existing
clip roles/durations (idle, attack, hurt, fall, walk, run at 24fps), with new
geometry/weights and fresh floor corrections on the derived exports. Old
Whisker uses the same great-rat clips with fitted head details and ash colour.
Earlier source files, masters and libraries are unchanged.

The original Depths cave bat now has 13 bones (root/head/jaw and five per
side). At 24fps: idle, landed, fall, fall-ground are 24 frames; attack, swoop,
bite are 18; hurt and hurt-ground are 12. Grounded hurt/fall prevent a landed
bat jumping into the air on impact; swoop/bite/grounded hurt return to landed.
Held loops close, folds share membrane station weights, outer floor origin
stays fixed and still mode retains its exact sample. `play/sample/set_motion`
and combat intents remain the presentation contract.

Editable masters: `build/local-creatures-refined-v2/masters`. Reproducible
builder, native skin sampling, phone framing and review tools are in
`tools/creature_refinement`; 1,132 checks pass. Original source/clip ancestry,
licences, mobile budgets and review limits: `docs/rat-bat-refinement.md`.
No private human or Mixamo files were used. Physical iPhone/owner review remains.

### Tutorial static travellers and hearth (2026-11-22, #285)

`docs/tutorial-campfire-and-bodies-3d.md`: two anonymous public-geometry resting
poses, baked static GLBs with no skeletons or Actions. These are not combat
dying clips or named-companion bodies. The hearth uses four low mesh flames,
per-instance shader phase and restrained light warmth, with exact still mode.
Editable masters and native review stay in `build/local-tutorial-3d-v1`.

### Companion seat-fit garment follow-up (2026-11-22, #218/#220)

`build/local-companion-polish-v1` reuses all six original motions per body and
the same 65/49-bone fits. No Action keys, root curves, timing, slots or rest
bones change. Revised jacket cut/weights and waist visibility clear the fixed
43 cm stool at all 1,221 integer chair-sequence source frames. Export/reimport,
lineage, native outfit/input and phone-shape checks pass. Separate editable
copies and media stay private/local. Source gait/death/hand/foot limitations
and loop/in-place choices remain #218; this is garment polish rather than a
new animation library. See [the handoff](companion-polish-and-regional-equipment.md).

### Named elite wrappers (#282, 2026-11-22)

`art/enemies/named-leaders-v1` reuses the original great-rat, webspinner,
goblin-brute, hollow-miner and breach-hound GLBs byte-for-byte. No clips or
bones were added or retargeted. Original authored rigid details follow existing
bones, fitted at source idle t=0. All inherited clips were sampled at start,
middle and end in native Godot, including held poses, fall and still mode;
bone following, pre-ready requests and caller transforms passed. Source
hashes are in the new catalogue. See
[puzzle-props-and-elite-leaders.md](puzzle-props-and-elite-leaders.md) for the
real patrol/combat captures and local detail masters. Per-body human statuses
below are unaffected.

### Mine atmosphere reuse (#266, 2026-11-21)

`scripts/mine_life.gd` samples the existing rat **run** and cave bat **idle**
at small wildlife scale during exploration on floors 1–2. Independent outer
paths supply cosmetic travel; source rigs and Actions are unchanged. A
28-grain MultiMesh supplies procedural ceiling dust. Motion-off removes all
three. Native phone-size playback and expiry checked; see
[mine-life.md](mine-life.md). No new human clips or retargeting.

### CC0 rat pilot exception (#252 / #251, 2026-11-09)

`art/enemies/rat-3d-v1/rat.glb` is a public CC0-derived animated rat, separate
from the private Blender/Mixamo body kit below. Original br-n518 archives and
licence declaration are retained in `art/third-party/oga-rat-v1`; editable
adapted master is local in `build/local-rat-landmarks-v1/masters/rat-adapted.blend`.
The original 21-bone hierarchy is preserved. Native Mobile source/export samples,
floor correction, actual loop endpoints and phone-board review are checked;
owner acceptance and live dispatch remain pending. No per-body human status changes.

| Clip | Frames @24fps | Seconds | Loop / travel | Status |
|---|---|---:|---|---|
| rat idle | 0–16 | 0.667 | loop / in place | source-derived; native checked |
| rat attack | 0–16 | 0.667 | once / fixed outer root | source-derived; native checked |
| rat hurt | 0–10 | 0.417 | once / fixed outer root | authored from idle; native checked |
| rat fall | 0–16 | 0.667 | once / fixed outer root | source death + internal height repair; native checked |
| rat walk / run | 0–16 each | 0.667 each | loop / in place | source-derived + closing frame; native checked |

These are review candidates, not owner-approved replacements. Exact samples,
sources and API: [rat-and-shrine-landmarks-3d.md](rat-and-shrine-landmarks-3d.md).

The [fortress goblin review](fortress-goblins-3d.md) (#257, 2026-11-11)
contains common goblin idle/attack/hurt/fall, guard brace and the archer's
revised draw/attack, all at 24 fps. The follow-up archer uses a 58th bone
for the string midpoint. The tips stay on the bow, and both clips release
at frame 8. Reduced motion holds the draw at frame 6. The King uses an independent 15-bone rig
with idle (48 frames), planted weight shift (32), attack (34), hurt (15)
and fall (32). Fixed staff and hand anchors, held still poses and the
separate staff release were checked in Godot.

The [Gate Captain and Goblin Brute](goblin-elites-3d.md) extend that family
with separate heavy strikes (contact at frame 7), held wind-up loops and
either a horn rally or a maul recovery. At 24 fps, both have frames 0–36 for
idle, 0–17 for attack, 0–18 for heavy, 0–12 for hurt and 0–26 for fall.
Held poses run 0–24, and the Captain's horn action runs 0–17.

The [six early creature models](early-creatures-3d.md) use original rigs
with 24 fps clips. All have idle (0–24), attack (0–18), hurt (0–12), and
fall (0–24). Bat landed, beetle curled, miner grab and bloat swell are held
loops (0–24). Bat swoop and bite, lamp-eater drain and breach-hound lunge
are action clips (0–18).

The [3D combat roster](combat-roster-3d.md) (#251, 2026-11-11) adds eleven
board candidates. The clips are 24 fps and stored in
`art/enemies/combat-roster-3d-v1`, with frame counts in its catalog.
The Floor 4 readability pass broadens the lead figures' clothing silhouettes.
The four party models retain the same rig joints and authored clips.

| Roster additions | Clips in addition to idle, attack, hurt and fall |
|---|---|
| Great rat | Walk and run loops |
| Goblin archer, guard, drummer and trapper | Draw, brace, drum and snare, respectively |
| Goblin Queen | Enraged |
| Broodmother | Walk loop, call, web and venom |
| Mara, Corin, Sister Alwen and generic recruit | Walk loop and defend. Alwen also has cast |

The party kit uses an original 15-bone rig. The enemy rigs derive from the
recorded CC0 sources. These clips have no dependency on the private library.

The CC0-derived 3D enemy library (#255) stores game clips in
`art/enemies/field-creatures-3d-v1`. These use the verified spider and goblin
sources listed in [the asset handoff](spiders-and-goblin-3d.md). The editable
adaptations stay in `build/local-spiders-goblin-v1/masters`.

| Rig | Clips at 24 fps | Review |
|---|---|---|
| Spider family, 45 bones | Idle and walk loop over frames 0–16. Attack, fall, web and venom use 0–16. Hurt uses 0–10. | Evaluated Blender and Godot samples checked |
| Goblin, 57 bones | Idle loops over 0–48. Attack uses 0–18, hurt 0–12, fall 0–25. | Baked poses and hand attachments checked in Godot |

The separate CC0 scenery library (#239, 2026-11-06) samples Death_A_Pose and
Sit_Floor_Pose from KayKit Skeletons 1.0's Skeleton_Minion.glb into static
floor and seated scenery. The original pack and its included Actions are
retained under art/third-party/kaykit-bones-v1/skeletons. Source lineage,
geometry and review details are in [bone-decor-library.md](bone-decor-library.md).
The owner's head correction (2026-11-06) is applied to derived skull/jaw
geometry in rest space before both pose samples. Original Actions and rig
are preserved. These are static scenery exports, not new character clips.

- **Originals:** `G:/My Drive/3D Objects/Animations/Mixamo_Originals/`, as
  downloaded from Mixamo. Never edit or rename these; work on copies.
- **Working copies:** `build/local-blender-kit-v1/source/clips/` (git-ignored),
  copied during #210. `audit_sources.py` / `audit_clips.py` inspect the copies;
  hashes are in `clip-sources.json` and `kit-manifest.json` beside them.
- **Base bodies:** `G:/My Drive/3D Objects/` — `Base Female Mesh.blend`,
  `Base Male Mesh.blend`, and the rigged `Base Female - Dying.fbx` /
  `Base Male - Dying.fbx`.
- **New per-body uploads:**27 files in
  `build/local-blender-kit-v1/animation-requests-v1/received-v1/`, with separate
  female/male and individual/locomotion namespaces. Current catalogue and
  body/native checks: [received-animation-library.md](received-animation-library.md).

### Padded jacket review · #220 (2026-11-03)

`build/local-padded-jacket-v2/` uses assembly-v6's six existing Actions per
body, including the current female chair hand-rest Actions and all approved male
T-pose conversions. No clip is added, renamed, retimed or edited. Reopened
Action key/handle/slot hashes, source body/UV/weights and rest rig agree exactly
with the pinned source masters. The Tunic/Jacket switch reuses the skeleton
and preserves its exact paused pose. Native motion/sequence/coverage and
phone-size checks are documented in [padded-jacket-production.md](padded-jacket-production.md).
This verifies the garment's export and switching; source contact/loop and
owner animation acceptance remain separate under #214/#215/#218. Those issues
stay open and existing clip statuses are not promoted.

## What every clip shares (measured 2026-11-01)

From #210's audit (`tools/blender_kit/audit_clips.py`, output
`build/local-blender-kit-v1/clip-audit.json`), Blender 5.2.3:

- 60 frames per second, one Action each, no mesh inside (skeleton only).
- The same 49-bone Mixamo skeleton (`mixamorig:Hips`, `mixamorig:Head` …),
  with49 names shared by both bases; the female base also has16 extra
  ring/pinky joints.
- **Male body:** bone lengths match exactly (ratio1.0), but its current
  lowered-arm rest pose differs from the clip rigs. Matching lengths do not
  establish a compatible rest basis or prove which download character was used.
- **Female body:** shared names, different proportions (bone lengths
  0.5–1.43× the male's). Expect clips to need retargeting, not a straight
  copy, before they look right on her.
- Matching names alone don't prove a clip works. The audit marks every
  pairing "measured, not approved". #210 also actually assigned Idle, Walking
  and Sitting Idle: both fits need rest-space retargeting (#215). Source-motion
  verification is not final garment/clip acceptance.

## Status words

| Word | Meaning |
|---|---|
| untested | Downloaded and audited; nobody has watched it on this body yet |
| works | Watched in Blender on this body, front/side/back, no obvious breakage |
| needs fix | Plays but something is wrong; say what in Notes |
| source-verified | Reopen/source/export deformation agrees; full multi-angle garment playback and owner acceptance remain separate |
| approved | Owner has accepted it for the game |
| dropped | Not going to be used; say why in Notes |

When you change a status, put the date and who in Notes, e.g.
`2026-11-02 Claude: feet slide on female`.

## Clips

Seconds = (last frame − first frame) / 60. "Loops?" and "In place?" (whether
Mixamo's *In Place* box was ticked, so the hips don't travel) are left as `?`
until someone checks; please fill them in when you do.

### Moving

| Clip file | Frames | Seconds | Loops? | In place? | Male | Female | Notes |
|---|---|---|---|---|---|---|---|
| Walking.fbx | 1–53 | 0.87 | ? | ? | needs fix | needs fix | 2026-11-01 ChatGPT #210: direct assignment gives wrong limb axes on both fits; retarget in #215 (local transfer-validation.json). |
| Female Walk.fbx | 1–70 | 1.15 | ? | ? | untested | untested | |
| Start Walking.fbx | 1–177 | 2.93 | ? | ? | untested | untested | |
| Injured Walking.fbx | 1–61 | 1.00 | ? | ? | untested | untested | |
| Jogging.fbx | 1–154 | 2.55 | ? | ? | untested | untested | |
| Running.fbx | 1–43 | 0.70 | ? | ? | untested | untested | |
| Standard Run.fbx | 1–44 | 0.72 | ? | ? | untested | untested | |
| Injured Run.fbx | 1–38 | 0.62 | ? | ? | untested | untested | |
| Jump.fbx | 1–131 | 2.17 | ? | ? | untested | untested | |
| Jumping Down.fbx | 1–151 | 2.50 | ? | ? | untested | untested | |
| Jumping Down (1).fbx | 1–231 | 3.83 | ? | ? | untested | untested | A different, longer clip from `Jumping Down.fbx`, not a duplicate |
| Pushing.fbx | 1–161 | 2.67 | ? | ? | untested | untested | |

### Standing, idle and social

| Clip file | Frames | Seconds | Loops? | In place? | Male | Female | Notes |
|---|---|---|---|---|---|---|---|
| Idle.fbx | 1–241 | 4.00 | ? | ? | needs fix | needs fix | 2026-11-01 ChatGPT #210: direct assignment gives wrong limb axes on both fits; retarget in #215 (local transfer-validation.json). |
| Unarmed Idle.fbx | 1–115 | 1.90 | ? | ? | untested | untested | |
| Look Over Shoulder.fbx | 1–227 | 3.77 | ? | ? | untested | untested | |
| Standing Greeting.fbx | 1–306 | 5.08 | ? | ? | untested | untested | |
| Talking.fbx | 1–310 | 5.15 | ? | ? | untested | untested | |

### Sitting and resting

| Clip file | Frames | Seconds | Loops? | In place? | Male | Female | Notes |
|---|---|---|---|---|---|---|---|
| Stand To Sit.fbx | 1–135 | 2.23 | ? | ? | untested | untested | |
| Sitting.fbx | 1–421 | 7.00 | ? | ? | untested | untested | 2026-11-02 ChatGPT: source start pose inspected against Stand To Sit end; hips/feet height differs0.00113 source units, sampled axes <2.48°. Chosen for per-body chair-hold requests; actual body playback remains untested. |
| Sitting Idle.fbx | 1–616 | 10.25 | ? | ? | needs fix | needs fix | 2026-11-01 ChatGPT #210: direct assignment gives wrong limb axes on both fits; retarget in #215 (local transfer-validation.json). |
| Sitting Talking.fbx | 1–2644 | 44.05 | ? | ? | untested | untested | Very long; largest file (5.6 MB) |
| Situp To Idle.fbx | 1–265 | 4.40 | ? | ? | untested | untested | |

### Combat and actions

| Clip file | Frames | Seconds | Loops? | In place? | Male | Female | Notes |
|---|---|---|---|---|---|---|---|
| Punching.fbx | 1–76 | 1.25 | ? | ? | untested | untested | |
| Swinging.fbx | 1–147 | 2.43 | ? | ? | untested | untested | |
| Body Block.fbx | 1–207 | 3.43 | ? | ? | untested | untested | |
| Shooting Arrow.fbx | 1–301 | 5.00 | ? | ? | untested | untested | |
| Throwing.fbx | 1–168 | 2.78 | ? | ? | untested | untested | |
| Throw Object.fbx | 1–293 | 4.87 | ? | ? | untested | untested | A different clip from `Throwing.fbx` |
| Sheath A Great Sword 1.fbx | 1–45 | 0.73 | ? | ? | untested | untested | |

### Hurt and dying

| Clip file | Frames | Seconds | Loops? | In place? | Male | Female | Notes |
|---|---|---|---|---|---|---|---|
| Hit To Body.fbx | 1–70 | 1.15 | ? | ? | untested | untested | |
| Standing Death Right 02.fbx | 1–141 | 2.33 | ? | ? | untested | untested | |
| *Dying* (inside `Base … - Dying.fbx`) | 1–261 | 4.33 | No: standing → fallen | No: source body travels | source-verified | source-verified | 2026-11-01 ChatGPT #210: each own Action/OBSlot survives reopen; source/GLB deformation matches at six frames incl. between keys; Godot import/motion passes. Full garment/multi-angle motion acceptance remains pending. |

### Single poses (2 frames, not motion)

| Clip file | Frames | Male | Female | Notes |
|---|---|---|---|---|
| Male Standing Pose.fbx | 1–2 | untested | untested | |
| Male Laying Pose.fbx | 1–2 | untested | untested | |
| Female Sitting Pose.fbx | 1–2 | untested | untested | |

### Other

- `Base Female Mesh.blend` and `Base Male Mesh.blend` each hold an Action
  named `mixamo.com`, frames 1–998 (16.6 s). What it is hasn't been recorded
  yet; it is not an approved alternate clip. The male reference has no
  armature/modifier, so its orphaned Action is not working male motion.
- #210 preserved true source masters and measured the direct-copy gap; see
  [the base contract](blender-base-contract.md). #215 retargets the existing
  supplied clips; #214 performs complete garment/motion acceptance. The
  owner now prefers per-body re-downloads (see the plan below), which would
  replace most of #215's retargeting.

## Plan: download each clip on its own body (owner decision, 2026-11-02)

Instead of hand-retargeting `Mixamo_Originals` onto each body, the owner will
re-download the clips from Mixamo with each base body loaded. Mixamo fits an
animation to whichever character is loaded, so each clip arrives already
matching that body's skeleton and rest pose. Evidence it works: each base's
own Dying clip was downloaded that way and already passes #210's checks.

- **Upload:** `Base Female - Dying.fbx` / `Base Male - Dying.fbx`, the same
  files #210 built the masters from ([base contract](blender-base-contract.md)).
  If Mixamo offers to re-rig the body, **stop**: a new skeleton would no
  longer match the masters or clothing fitted to them.
- **Download settings:** FBX, Without Skin, 60 fps. Note whether *In Place*
  was ticked.
- **Current folders:** `3D Objects/Animations/Animation Requests - Depths/`
  in private Drive now has `Base Female` / `Base Male`, each with the verified
  upload FBX, instructions and a `Downloads` child. Owner explicitly requested
  these private copies on2026-11-02. Earlier `Mixamo_Female` / `Mixamo_Male`
  paths remain valid intake alternatives. `Mixamo_Originals` stays untouched.
- **Order:** Idle, Walking (In Place), Stand To Sit and **Sitting** (chair hold)
  on both bodies. The supplied Sitting start closely matches the chair
  transition; Sitting Idle is a different ground pose. This refinement follows
  the owner's delegated preparation request; see
  [the request pack and source-pose evidence](mixamo-animation-requests.md).
- **Checking:** an assistant audits the new folders, confirms the skeleton
  and rest pose match the master exactly, watches them play, and adds Male /
  Female statuses here. If a per-body download still doesn't match, fall
  back to #215's retargeting for that clip.

This doesn't scale to many body shapes (each needs every clip again); if the
game later has several builds, Godot's import-time retargeting can share one
set. For two bodies, re-downloading is simpler.

The two ready upload files retain exact source bytes, bind rigs and body fits.
Display normalization is a separate shared parent scale/ground reference;
it does not change the FBXs. The owner has now returned27 files, including two
ten-clip locomotion packs. Eight selected motions have exact world-pose
conversion and sampled Blender/native review; a quiet female matching chair
hold and final sequence/contact acceptance remain open. The older flat-cache
"eight missing" report is historical preflight, not the current library state.

## New per-body batch (2026-11-02)

All27 uploads are 60fps, with 65 female /49 male joints and body-matched bone
lengths/hierarchy. Mixamo rebased their rest orientations, so direct Action
assignment is still unsuitable. Eight selected candidates use source-world
matrix conversion into the unchanged target rest rig; source travel/timing are
preserved. This is not owner approval, loop approval or live integration.

| Pack role | Female file · frames | Male file · frames | Current status |
|---|---|---|---|
| Idle | idle.fbx ·1–501 | idle.fbx ·1–501 | Both converted; sampled body/GLB/native review passes |
| Walk | walking.fbx ·1–58 | walking.fbx ·1–63 | Both converted/reviewed; traveling, not in-place |
| Run | running.fbx ·1–43 | standard run.fbx ·1–44 | Source/bind audited; body playback pending |
| Jump | jump.fbx ·1–101 | jump.fbx ·1–131 | Source/bind audited; body playback pending |
| Strafe left | left strafe.fbx ·1–41 | left strafe.fbx ·1–41 | Source/bind audited; body playback pending |
| Strafe right | right strafe.fbx ·1–41 | right strafe.fbx ·1–41 | Source/bind audited; body playback pending |
| Walk strafe left | left strafe walk.fbx ·1–56 | left strafe walking.fbx ·1–63 | Source/bind audited; body playback pending |
| Walk strafe right | right strafe walk.fbx ·1–56 | right strafe walking.fbx ·1–63 | Source/bind audited; body playback pending |
| Turn left | left turn.fbx ·1–71 | left turn 90.fbx ·1–57 | Source/bind audited; body playback pending |
| Turn right | right turn.fbx ·1–71 | right turn 90.fbx ·1–57 | Source/bind audited; body playback pending |

| Body | Individual file | Frames / seconds | Current status |
|---|---|---|---|
| Female | Standing Idle.fbx |1–361 /6.00s| Source/bind audited; body playback pending |
| Female | Stand To Sit.fbx |1–135 /2.23s| Converted; sampled body/GLB/native review passes |
| Female | Sitting Talking.fbx |1–2699 /44.97s| Converted/reviewed conversation pose; crosses a leg, not the missing quiet chair hold |
| Male | Neutral Idle.fbx |1–526 /8.75s| Source/bind audited; body playback pending |
| Male | Stand To Sit.fbx |1–135 /2.23s| Converted; sampled body/GLB/native review passes |
| Male | Sit To Stand.fbx |1–136 /2.25s| Converted and independently checked on the body in assembly-v2; native stand-up matrix passes |
| Male | Sitting Idle.fbx |1–258 /4.28s| Converted/reviewed chair idle; different asset from the older 616-frame ground pose |

Seconds are(last−first)/60; filenames and hashes are preserved in the local
manifest. All loops and final sit/hold continuity remain unapproved. Male
sit/hold needs explicit clip-placement alignment; female needs the matching
quiet hold. Earlier fitting masters/reviewer stay unchanged.

**Current assembled delivery:** [assembly-v2](current-wardrobe-review.md) uses
the chosen body-specific idle/walk, chair transitions, female seated talking /
male chair idle, and both original Dying Actions. All six per-body Actions have
reopen/fit, independent export and real native motion/angle/coverage checks.
Female conversation is an explicit seated stress test, sufficient to inspect
the kit; a calm hold is still unavailable. #214/#215 remain open, with final
contact/registration/loop/quiet-idle polish tracked in #218 without waiving their
acceptance criteria.

## Female chair follow-up (2026-11-02)

The owner added `Sit To Stand.fbx` (1–136, 2.250s) and re-uploaded
`Stand To Sit.fbx` (1–135, 2.233s), both on her 65-joint body at 60fps.
[Separate intake review](female-chair-transition-review.md): both transitions
are converted and sampled body/independent-export/native checked. The earlier
27-file batch and candidate masters remain unchanged. The new sit-down's three
audited poses match the earlier version, despite different file bytes.

Sit-down end and stand-up start have similar posture but different root
placement (about 1.074 source units); explicit placement alignment and full
sequence/contact checks remain. A quiet matching seated hold is still missing;
Sitting Talking remains a conversation pose. No loops or final continuity are
approved; the assembled candidate is now delivered and remaining polish is #218.
This is one additional motion plus a retained
re-upload version, not two new locomotion packs.

## Female chair hold (2026-11-02, Claude, #218)

The owner uploaded female `Sitting.fbx` and `Sitting Idle.fbx`;
[hold review](female-chair-hold-review.md). Both are 60fps, 65 joints, matched
to her body, uncrossed and loop cleanly; converted into a separate
`female_hold.blend` and rendered. No export/Godot check or assembly-v2
hookup at first. **Owner chose Sitting (2026-11-02)**; it is now in
`assembly-v3` with an aligned sit-down → hold → stand-up chair sequence for
both bodies (see the hold review). `assembly-v4` adds a corrected copy of the
female Stand To Sit (`received.female.sit_down.handlift`) whose left hand
eases out of her left thigh, and right fingertips off it, over frames
42–110; the source clip is unchanged.

`assembly-v5` (#221, 2026-11-03) rebinds the male in his T-pose; every male
clip, including Dying, is converted onto the new rest (see
[the rebind doc](male-tpose-rebind.md)).

`assembly-v6` (#218, 2026-11-03) raises the female hands to rest on her
knees from late in the sit-down, through the hold and early stand-up
(`*.handrest` copies; sources unchanged).

| Body | Clip | Frames | Status | Notes |
|---|---|---|---|---|
| Female | Sitting.fbx | 1–421 / 7.00s | in assembly-v3; export/Godot checks pass | Owner's chosen hold, now the female *Seated* motion and middle of the aligned chair sequence: same seat height and legs as the sit-down end; ends 0.002 from stand-up placement. Looks around, arms shift; lower body still. |
| Female | Sitting Idle.fbx | 1–179 / 2.97s | not in use | Retained stiller alternative (~1° motion) but sits ~0.1 higher, knees ~18° and hands 24–39° off the transitions; needs a blend. |

## Garment fitting references (2026-11-02, ChatGPT)

#211–#213 include temporary retargeted **copies** of four legacy clips in
`build/local-blender-kit-v1/garments-v1/{female,male}_garments.blend`. This does
not change the raw-clip statuses above or supersede the per-body download plan.
These are garment stress tests, not approved animation choices; #215 stays open.

| Legacy source | Local Action on each fit | Candidate status / findings |
|---|---|---|
| Idle.fbx | fit.female.idle / fit.male.idle | Source/export-verified; actual front/side/back start/middle/end captures. Rest-space axis error corrected. |
| Walking.fbx | fit.female.walk / fit.male.walk | Source/export-verified; between-key checks and12 real gait samples per fit. Source lateral travel retained; loop/in-place acceptance remains open. |
| Stand To Sit.fbx | fit.female.sit_down / fit.male.sit_down | Source/export-verified; ends at chair height. Seat/hand contact is not finalized. |
| Sitting Idle.fbx | fit.female.seated / fit.male.seated | Source/export-verified; a reclined ground sit, **not** a continuous hold for Stand To Sit. |
| Each body's original Dying | Original Action / OBSlot retained | Rechecked with garments and independent Blender/Godot exports; no source motion edits. |

All candidate copies retain60fps, full original durations and explicit saved
Action slots. Additional female ring/pinky joints retain their rest-relative
pose under the animated parent. Target-only vertical toe-height reconciliation
is recorded; no foot locking, source-root editing or contact IK. Read
[the garment handoff](blender-expedition-garments.md) for exact lineage,
local captures and limits. Other supplied clips remain untested.

#214's [native wardrobe review](blender-wardrobe-review.md) (2026-11-02) checks
these same candidate Actions with reversible clothing, full restored-body
deformation, three sampled times/angles, native96/192 cards and recorded
ground-envelope/hips positions. This adds presentation evidence, not new clips
or approval: #215's per-body downloads and matching sit/hold acceptance remain
open, and the raw-clip statuses above are unchanged.

## Adding a clip

1. Download from Mixamo as **FBX**, **Without Skin**, at 60 fps, once with
   each base body loaded (see the plan above). Write down whether *In Place*
   was ticked.
2. Save each copy to that body's folder (`Mixamo_Female/` or `Mixamo_Male/`)
   with Mixamo's name.
3. Add a row above (frames and seconds can come from re-running
   `tools/blender_kit/audit_clips.py`, or from Blender's timeline).
4. Mention the new clip in your `NOTES.md` handoff entry.

Mixamo's terms allow its clips in games, but not redistributing the raw files
on their own; another reason they stay out of git.
