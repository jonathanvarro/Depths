# Court vampires: imperfect renewal revision (#352 A1)

**Owner review, 2026-12-02:** Thrall and Noble v2 concepts are approved. The
Warden direction is not accepted; hold further Warden revisions until the owner
has considered it. This approves concepts only, not turnarounds or models.

[Review v2](../art/concepts/court-vampires-v2/inspector.html) ·
[Earlier trio, retained unchanged](../art/concepts/court-vampires-v1/inspector.html) ·
[Exact built-in prompts and hashes](../art/source/court-vampires-v2/generation.json).

Owner feedback: the present-day Court survivors looked too perfect, especially
their clothing. The owner considers a 500–800 year gap reasonable; no precise
year is fixed. Their sustaining power restores them incorrectly. New skin over
collapsed structure, asymmetric regrowth and failing repairs should coexist with
ancient decay. Surviving objects and posture carry rank; complete fresh outfits
and immaculate heroic beauty do not. This supersedes the initial immaculate
Warden direction for present-day concepts. Thrall and Noble are approved concepts; the Warden remains on hold. None are
approved models or a decision about historical counterparts.

| Character | Visible revision |
| --- | --- |
| Thrall | collapsed ribs, bent elongated neck, unequal arms, pale repair patches on dry skin, sparse linen remnants and split corroded bronze collar |
| Noble | excess folds of regrown tissue over one chest/neck/arm, crooked hungry jaw, fragments of oxblood finery, rings, one broken boot |
| Warden | commanding posture, damaged breastplate with a broad missing side, absent shoulder plate and greave, asymmetric face/neck/hand repairs, pale mantle scraps |

Each PNG is one whole three-quarter character on genuine transparent alpha.
No scale figures, scenery, or detached parts. The independently fitted paintings
are not metric height comparisons. Broad fragments keep the clothing readable;
later reconstruction must simplify fragile holes/hems and inspect hidden anatomy.
The Warden's supported eye area differs from the intended prompt detail; use the
actual painting for concept review rather than assuming every requested feature
was realised. Do not infer specific injury mechanics from these appearance studies.

All v1 outputs remain byte-identical. V2 outputs are also unmodified imagegen PNGs;
no bitmap paint, resize or alpha rewrite. Manifest records exact prompts, original
reference path/hash, mood-reference paths/hashes and generated output hashes.
Owner attachments are visual references, not assets copied into the public repo.
The original v1 character prompts and their approvals remain separate. Generated
alpha is not certification of an opaque runtime material or reconstruction mask;
use #333's mask correction and existing opaque-body/cached-fade rules later.

Source intake: 22 checks on first run, 28 on hash verification. Gallery: 10 checks
including light/dark/checker views and widths 1278/844/390. Native Godot 4.7.2
Mobile: 7 checks / four captures (1278×590 and 1334×750, dark/light), clean stderr,
private desktop never foreground. Physical iPhone and owner art review remain.
Local evidence: `build/local-court-vampires-v2`. Reproduce with
`tools/court_vampires/package_v2.py`, `check_gallery_v2.cjs` and the existing
`native.gd` on the private desktop, passing the v2 source and output directories.

No models, turnarounds, sounds, live creature bindings, rules or saves changed.
Next: develop Thrall/Noble turnarounds when commissioned; hold Warden design.
Metric proportions and models still require their own review.
