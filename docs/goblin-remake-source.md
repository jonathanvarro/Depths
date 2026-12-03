# Base goblin source set (#356)

[Review all four paintings](../art/concepts/goblin-remake-v1/inspector.html).
Sources: `art/source/creature-remake-v1/goblin/body-front.png`,
`body-back.png`, `knife.png`, `buckler.png`.
Exact built-in prompts, unchanged PNG/output hashes, dimensions, alpha measurements
and front-to-back reference lineage are retained in generation.json.

User explicitly requested this goblin painting set while Claude processes rats.
**All four source paintings were owner-approved on 2026-12-03.** Converted and live the same day
(Claude): `art/enemies/remake-v1/goblin`, bound in `data/enemies/goblin.tres`; see
`docs/creatures-v2-pipeline.md`, "Goblin: converted". Owner model/play review remains.
Front and props were made from the written notes only. Back uses this original
new front as reference. No deleted lineup sheet, signed reference or third-party
image was used.

Body: wiry olive-green adult goblin, broad pointed ears, hooked nose, bare head,
sparse short hair, worn leather waistcoat, oatmeal chest wrap, simple waist panels/
knee trousers, close forearm/ankle wraps and bare feet. Front/back neutral stance,
feet planted, empty open hands clear of torso. Knife and buckler are separate,
so neither needs cutting out of body geometry. Guard's helm/full shield and
other role kits remain distinct later sources.

Knife: broad flat side with blade up, crude functional asymmetrical iron blade,
short guard, wrapped grip and pommel. Buckler: small round plank face, iron rim
and boss. Rear shield grip/thickness and knife's unseen side still require
deliberate construction and palette sampling; do not pretend a front painting
certifies unseen geometry. Fit both rigid props to the actual hands, measure
grip centres and check wrist/hand/torso clearance in idle/attack/hurt/fall.
Do not infer metric blade/shield sizes from canvas proportions.

For Claude after approval: use creatures_v2's biped route and separate rigid
carried parts, preserve current combat rules/clip names and opaque normal
materials. Current brief's 1.26 m height, 3,000–4,500 triangle budget and one
draw are later model targets. Exact front/back head, ear, hand, belt/hem and
foot registration needs actual projection/model comparison; paintings alone
do not certify it. Existing models remain fallbacks. New front/back anatomy
is proposed as family base, not an automatic approval of every later role.

Verification: 16 checks cover four exact generated copies, RGBA, near-transparent
corners and complete core silhouettes. Reference hashes retained. Low nonzero
alpha and tight margins may remain; inspect explicit object mask around fingers,
ears and prop edges. No bitmap edits/resizing, model/rig generation or native
gameplay checks performed. Source/review Godot-ignored. Files supplied directly
in shared working copy, uncommitted for coordinated conversion/handoff.
