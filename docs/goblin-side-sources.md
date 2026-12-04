# Goblin side-view standard (#356, owner 2026-12-03)

Owner reports rough model profiles and requests side source paintings for the
base goblin, Archer and future renders. Future goblin body sets now require
front/back/left-facing side, plus separate props. The roster and painting rules
in `creature-remake-brief.md` reflect this. Existing rat side/top convention and
spider-specific coverage remain appropriate; choose extra views for unshown
geometry when needed. Guard front/back/props remain approved; owner subsequently
commissioned a matching Guard side, supplied at
`art/source/creature-remake-v1/goblin-guard/body-side.png`, separately approved
on 2026-12-03. Its existing gallery and handoff include it.

## Side sources approved 2026-12-03

- `art/source/creature-remake-v1/goblin/body-side.png`
- `art/source/creature-remake-v1/goblin-archer/body-side.png`

Both are original built-in image_gen paintings referencing only their original
front. Each keeps empty hands, matching coarse clothing, neutral stance and a
left-facing profile. Base shows muzzle/ear/skull depth; Archer also shows hood
and cowl construction. No third-party inputs, models or runtime changes.

Exact prompts, unmodified output hashes and reference hashes are appended to
each existing generation.json. Existing approved PNGs are byte-identical.
Archer's original front/back/bow were approved in the owner's latest response;
new side paintings were separately approved on 2026-12-03. Review in existing galleries:
`art/concepts/goblin-remake-v1/inspector.html` and
`art/concepts/goblin-archer-remake-v1/inspector.html`.

Each new source passes exact-copy, RGBA, near-transparent-corner and complete
core-silhouette checks (8 additional checks total). Sources retain original
alpha; explicit reconstruction masks must exclude low-alpha edge haze. No
bitmap edits. Full-source margin around feet is tight but uncropped.

## Conversion use

Use the profile to constrain actual shape, especially nose/jaw, skull/hood,
neck, torso depth, hips, limb thickness and feet. Colour projection alone will
not repair rough geometry. Fit all three views together and compare side
renders against the painting before model review. These are generated views,
not guaranteed orthographically registered measurements: reconcile stance,
arm separation and cloth differences without stretching anatomy to fit.
Unseen/asymmetric details may need another side. New views do not automatically
approve a rebuilt model or change existing live assets.

Converted (Claude, 2026-12-03): the base goblin's side now sets the model's depth profile
(`shape.profile`) and colours both flanks; live in `art/enemies/remake-v1/goblin`. See
`docs/creatures-v2-pipeline.md`, "Goblin rebuilt with its side painting".
